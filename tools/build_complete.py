#!/usr/bin/env python3
"""Rebuild content/VoiceOver-Mastery/VoiceOver-Mastery-complete.txt from the
individual files: README, every chapter in order, CONTENTS, then INDEX.
The chapter files are copied as they are."""

from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CONTENT = ROOT / "content" / "VoiceOver-Mastery"
OUT = CONTENT / "VoiceOver-Mastery-complete.txt"
BAR = "=" * 60

HEADER = f"""{BAR}
VOICEOVER MASTERY: THE COMPLETE APPLE GUIDE
A book in SRTS: Screen Reader Training Suite
COMPLETE TEXT, ALL CHAPTERS
Written November 2026
{BAR}

This file contains the README and every chapter, in order.
Search this file for a gesture, setting, or app name.
The same text also lives as individual files, listed in CONTENTS.txt.
"""


def block(label: str, relative: str, last: bool = False) -> str:
    text = (CONTENT / relative).read_text(encoding="utf-8")
    if not last:
        text = text.rstrip("\n") + "\n"
    return f"\n\n{BAR}\nBEGIN: {label}\nFILE: {relative}\n{BAR}\n\n{text}"


def contents_labels() -> dict[str, str]:
    """Labels come from CONTENTS.txt, which may shorten a chapter title."""
    lines = (CONTENT / "CONTENTS.txt").read_text(encoding="utf-8").split("\n")
    labels = {}
    for index, line in enumerate(lines[:-1]):
        match = re.match(r"^\s+File: (.+)$", lines[index + 1])
        if match and re.match(r"^[0-9]+\.[0-9]+ ", line):
            labels[match.group(1).strip()] = line.strip()
    return labels


def build() -> str:
    labels = contents_labels()
    pieces = [HEADER, block("README", "README.txt")]
    for folder in sorted(p for p in CONTENT.iterdir() if p.is_dir()):
        for path in sorted(folder.glob("*.txt")):
            relative = str(path.relative_to(CONTENT))
            if relative not in labels:
                raise SystemExit(f"{relative} is not listed in CONTENTS.txt")
            pieces.append(block(labels[relative], relative))
    pieces.append(block("CONTENTS", "CONTENTS.txt"))
    pieces.append(block("INDEX", "INDEX.txt", last=True))
    return "".join(pieces)


if __name__ == "__main__":
    OUT.write_text(build(), encoding="utf-8")
    print(f"wrote {OUT}")
