#!/usr/bin/env python3
"""Check that every verse the game carries is word for word the verse in GEN.json.

Reads the Luau file the game really loads, not the generator's output, so a
hand edit to either side is caught. Also checks that every reference used
anywhere in the episodes is there.
"""
import json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
source = json.loads((ROOT / "content/scripture/kjv/GEN.json").read_text(encoding="utf-8"))["verses"]
luau = (ROOT / "roblox/src/shared/Scripture/KJV.luau").read_text(encoding="utf-8")
game = {ref: json.loads('"' + text + '"') for ref, text in re.findall(r'\["(GEN \d+:\d+)"\] = "((?:[^"\\]|\\.)*)"', luau)}
problems = [f"{ref} differs" for ref, text in game.items() if source.get(ref) != text]
order = list(source)


def expand(ref):
    """Every verse of "GEN 1:1", "GEN 1:1-5" or "GEN 1:1-2:3"."""
    m = re.fullmatch(r"(GEN) (\d+):(\d+)(?:-(?:(\d+):)?(\d+))?", ref)
    if not m:
        return [ref]
    first, last = f"GEN {m[2]}:{m[3]}", f"GEN {m[4] or m[2]}:{m[5] or m[3]}"
    if first not in source or last not in source:
        return [ref]
    return order[order.index(first): order.index(last) + 1]


def refs_in(node, key=None):
    if isinstance(node, dict):
        for k, v in node.items():
            if k != "omitted":  # left out on purpose, with a reason
                yield from refs_in(v, k)
    elif isinstance(node, list):
        for v in node:
            yield from refs_in(v, key)
    elif key in ("ref", "refs", "range"):
        yield from expand(node)


cited = set()
for path in sorted((ROOT / "content/episodes").glob("ep*.json")):
    cited |= set(refs_in(json.loads(path.read_text(encoding="utf-8"))))
problems += [f"{ref} is cited but not in the game" for ref in sorted(cited - set(game))]
if len(game) != len(re.findall(r'\["GEN ', luau)):
    problems.append("some verses could not be read")
print(f"{len(game)} verses in the game, {len(cited)} cited by the episodes, {len(problems)} problems")
print("\n".join(problems))
sys.exit(1 if problems else 0)
