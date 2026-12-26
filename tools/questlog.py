#!/usr/bin/env python3
"""Reads what each quest pays in Forever from the pages of Forever Quest Log.

Their quest data are GPL-3.0 (https://foreverquestlog.com/data-sources/): the
credit is in Emissary/NOTICE.txt. Their robots.txt closes the JSON files to
programs and leaves the pages open, so we read pages, saved one by one:

  https://foreverquestlog.com/factions/<slug>/   ->  <folder>/<slug>.html
  python3 -I tools/questlog.py <folder> > points.tsv

One line for each quest that pays: slug, quest, points, side.
"""
import html
import pathlib
import re
import sys


def text(cell):
    return html.unescape(re.sub(r"<[^>]+>", "", cell)).strip()


def points(cell):
    """Their numbers are cut short in places: 499 is 500."""
    value = re.fullmatch(r"\+([\d,]+)", cell)
    if not value:
        return 0
    number = int(value[1].replace(",", ""))
    return number + 1 if number % 25 == 24 else number


def main(folder):
    for page in sorted(pathlib.Path(folder).glob("*.html")):
        met = set()
        for row in re.findall(r"<tr[^>]*>(.*?)</tr>", page.read_text(encoding="utf-8"), re.S):
            quest = re.search(r'/quests/(\d+)/"', row)
            cells = [text(cell) for cell in re.findall(r"<td[^>]*>(.*?)</td>", row, re.S)]
            if not quest or len(cells) != 5 or quest[1] in met:
                continue
            gain = points(cells[4])
            # What is no round number is a share, not a reward.
            if gain > 0 and (gain % 5 == 0 or gain == 1):
                met.add(quest[1])
                print(page.stem, quest[1], gain, cells[3], sep="\t")


if __name__ == "__main__":
    main(sys.argv[1])
