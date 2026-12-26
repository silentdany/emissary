"""Fetches the images of the game that our windows use, for tools/preview.lua.

They come from wago.tools (files and tables of one client build) and stay out of
the repository: they are Blizzard's.

    pip install pillow
    python3 tools/preview_art.py <art folder> [build]
    lua5.1 tools/preview.lua <art folder> > <art folder>/preview.html

Run it again once the pages are there: the icons of the rewards come from them.
"""
import csv, functools, io, pathlib, re, struct, sys, threading, urllib.request
from concurrent.futures import ThreadPoolExecutor

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
FOLDER = pathlib.Path(sys.argv[1])
BUILD = sys.argv[2] if len(sys.argv) > 2 else "1.60.1.71619"
CACHE = FOLDER / "cache" / BUILD
FONTS = {"friz.ttf": 615960, "morpheus.ttf": 615962}


def fetch(path, name):
    file = CACHE / name
    if not file.exists():
        request = urllib.request.Request("https://wago.tools" + path, headers={"User-Agent": "Mozilla/5.0"})
        # Two threads may want the same sheet: it appears whole or not at all.
        part = file.with_name(f"{name}.{threading.get_ident()}")
        part.write_bytes(urllib.request.urlopen(request, timeout=90).read())
        part.replace(file)
    return file


@functools.lru_cache(None)
def table(name):
    with open(fetch(f"/db2/{name}/csv?build={BUILD}", name + ".csv"), encoding="utf-8") as f:
        return list(csv.DictReader(f))


@functools.lru_cache(None)
def files():
    return {(r["FilePath"] + r["FileName"].rsplit(".", 1)[0]).lower(): r["ID"] for r in table("ManifestInterfaceData")}


@functools.lru_cache(None)
def texture(file_id):
    data = fetch(f"/api/casc/{file_id}?version={BUILD}", f"{file_id}.blp").read_bytes()
    if data[:4] == b"BLP2" and data[8] == 3:  # plain BGRA, unknown to Pillow
        width, height = struct.unpack_from("<II", data, 12)
        start = struct.unpack_from("<I", data, 20)[0]
        return Image.frombytes("RGBA", (width, height), data[start:start + width * height * 4], "raw", "BGRA")
    return Image.open(io.BytesIO(data)).convert("RGBA")


@functools.lru_cache(None)
def sheets():
    return {r["ID"]: r for r in table("UiTextureAtlas")}


def atlas(name):
    """The game gives an element one of its versions: Forever's own (set 1) first,
    then the largest. The name of a version means nothing to the game."""
    element = next((r["ID"] for r in table("UiTextureAtlasElement") if r["Name"].lower() == name.lower()), None)
    parts = [r for r in table("UiTextureAtlasMember") if r["UiTextureAtlasElementID"] == element]
    if not element or not parts:
        return None
    part = max(parts, key=lambda r: (int(sheets()[r["UiTextureAtlasID"]]["UiTextureAtlasSetID"]), int(r["Width"])))
    sheet = sheets()[part["UiTextureAtlasID"]]
    image = texture(sheet["FileDataID"])
    k = image.width / int(sheet["AtlasWidth"])
    return image.crop(tuple(round(int(part["Committed" + side]) * k) for side in ("Left", "Top", "Right", "Bottom")))


def wanted():
    """Every image of the code, as tools/client_api.lua wrote them, and the icons the preview adds."""
    text = sorted((ROOT / "spec/data").glob("client_*.lua"))[-1].read_text(encoding="utf-8")
    names = re.findall(r'\["((?:atlas:|Interface)[^"]+)"\] = "image"', text)
    names += re.findall(r'"(Interface[^"]+)"', (ROOT / "tools/preview.lua").read_text(encoding="utf-8"))
    icons = {n.rsplit("\\", 1)[-1]: n for n in files() if n.startswith("interface\\icons\\")}
    for page in FOLDER.glob("preview*.html"):
        shown = set(re.findall(r"/art/([^'/]+)\.png", page.read_text(encoding="utf-8")))
        names += [icons[n] for n in shown if n in icons and not (FOLDER / "art" / (n + ".png")).exists()]
    return sorted({n.replace("\\\\", "\\") for n in names})


def draw(name):
    out = FOLDER / "art" / (name.replace("atlas:", "").split("\\")[-1].lower() + ".png")
    if name.startswith("atlas:"):
        image = atlas(name[6:])
        if not image:
            out.unlink(missing_ok=True)
            return name
    elif name.lower() in files():
        image = texture(files()[name.lower()])
    else:
        return name
    image.save(out)


if __name__ == "__main__":
    for folder in (CACHE, FOLDER / "art"):
        folder.mkdir(parents=True, exist_ok=True)
    for name in ("ManifestInterfaceData", "UiTextureAtlasElement", "UiTextureAtlasMember", "UiTextureAtlas"):
        table(name)
    for name, font in FONTS.items():
        (FOLDER / name).write_bytes(fetch(f"/api/casc/{font}?version={BUILD}", name).read_bytes())
    names = [n for n in wanted() if not n.endswith("\\")]
    atlas("warboard-parchment").save(FOLDER / "parchment.png")
    with ThreadPoolExecutor(4) as pool:
        missing = [n for n in pool.map(draw, names) if n]
    print(len(names) - len(missing), "images in", FOLDER / "art")
    print("not in the client:", missing) if missing else None
