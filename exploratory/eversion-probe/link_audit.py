#!/usr/bin/env python3
"""Navigability audit: every relative file-link target must exist.
Skips links that appear inside deliberate strikethrough (~~...~~) marks."""
import os, re

root = os.path.join(os.path.dirname(__file__), "..", "..")
bad = []
checked = 0
for dirpath, dirs, files in os.walk(root):
    dirs[:] = [d for d in dirs if d not in {".git", ".lake", "__pycache__"}]
    for f in files:
        if not f.endswith(".md"):
            continue
        p = os.path.join(dirpath, f)
        for i, line in enumerate(open(p, encoding="utf-8", errors="replace"), 1):
            struck = line.count("~~") >= 2
            for m in re.finditer(r"\]\(([^)#]+?\.(?:md|py|json|png|svg|lean|txt|toml|yaml))\)", line):
                tgt = m.group(1).strip()
                if tgt.startswith(("http://", "https://", "mailto:", "#")):
                    continue
                if struck:
                    continue
                checked += 1
                if not os.path.exists(os.path.normpath(os.path.join(dirpath, tgt))):
                    bad.append((os.path.relpath(p, root), i, tgt))
print(f"relative file-links checked: {checked}")
print(f"BROKEN: {len(bad)}")
for p, i, t in bad[:40]:
    print(f"  {p}:{i}  ->  {t}")
