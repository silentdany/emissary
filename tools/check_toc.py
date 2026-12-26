#!/usr/bin/env python3
"""Checks each add-on folder: the TOC lists every Lua file, and nothing else."""
import sys
from pathlib import Path

failed = False
for name in sys.argv[1:]:
    folder = Path(name)
    toc = folder / f"{folder.name}.toc"
    lines = [line.strip() for line in toc.read_text(encoding="utf-8").splitlines()]
    listed = {line.replace("\\", "/") for line in lines if line and not line.startswith("#")}
    present = {str(path.relative_to(folder)) for path in folder.rglob("*.lua")}
    for path in sorted(listed - present):
        print(f"{toc}: {path} does not exist")
        failed = True
    for path in sorted(present - listed):
        print(f"{toc}: {path} is not listed, the game will not load it")
        failed = True
    print(f"{toc}: {len(listed)} files")
sys.exit(failed)
