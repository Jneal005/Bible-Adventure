#!/usr/bin/env python3
"""Import one book of the KJV into content/scripture/kjv/<CODE>.json, checked across three public-domain copies.

Usage: python3 tools/content/import_kjv.py EXO
Needs network access to raw.githubusercontent.com. Standard library only.

Rule: two of three. The primary copy (thiagobodruk) is used when either other copy agrees with it (the
scrollmapper copy is compared ignoring its "Lord" for "LORD" and its en dashes). If the other two agree
against it, theirs is used. If the primary copy has a margin note glued on the end, it is cut off. Anything
else stops the script and lists the verses, so a person can decide.
"""
import json
import re
import sys
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
BOOKS = {  # code: (index in the 66-book order, file name used by aruljohn/Bible-kjv, English name)
    "GEN": (0, "Genesis", "Genesis"),
    "EXO": (1, "Exodus", "Exodus"),
    "LEV": (2, "Leviticus", "Leviticus"),
    "NUM": (3, "Numbers", "Numbers"),
    "DEU": (4, "Deuteronomy", "Deuteronomy"),
    "JOS": (5, "Joshua", "Joshua"),
    "JDG": (6, "Judges", "Judges"),
    "RUT": (7, "Ruth", "Ruth"),
    "1SA": (8, "1Samuel", "1 Samuel"),
    "2SA": (9, "2Samuel", "2 Samuel"),
    "1KI": (10, "1Kings", "1 Kings"),
    "2KI": (11, "2Kings", "2 Kings"),
    "1CH": (12, "1Chronicles", "1 Chronicles"),
    "2CH": (13, "2Chronicles", "2 Chronicles"),
    "EZR": (14, "Ezra", "Ezra"),
    "NEH": (15, "Nehemiah", "Nehemiah"),
    "EST": (16, "Esther", "Esther"),
    "PSA": (18, "Psalms", "Psalms"),
    "ISA": (22, "Isaiah", "Isaiah"),
    "JER": (23, "Jeremiah", "Jeremiah"),
    "LAM": (24, "Lamentations", "Lamentations"),
    "DAN": (26, "Daniel", "Daniel"),
    "JON": (31, "Jonah", "Jonah"),
    "MAT": (39, "Matthew", "Matthew"),
    "MRK": (40, "Mark", "Mark"),
    "LUK": (41, "Luke", "Luke"),
    "JHN": (42, "John", "John"),
    "ACT": (43, "Acts", "Acts"),
    "ROM": (44, "Romans", "Romans"),
    "1CO": (45, "1Corinthians", "1 Corinthians"),
    "GAL": (47, "Galatians", "Galatians"),
    "EPH": (48, "Ephesians", "Ephesians"),
    "COL": (50, "Colossians", "Colossians"),
    "PHM": (56, "Philemon", "Philemon"),
    "REV": (65, "Revelation", "Revelation"),
    "JOB": (17, "Job", "Job"),
}
URL_B = "https://raw.githubusercontent.com/thiagobodruk/bible/master/json/en_kjv.json"
URL_C = "https://raw.githubusercontent.com/scrollmapper/bible_databases/master/formats/json/KJV.json"
URL_A = "https://raw.githubusercontent.com/aruljohn/Bible-kjv/master/{}.json"
CACHE = Path("/tmp/kjv-sources")


def lig(t):
    """The primary copy prints the 1769 ligatures (Cæsar); copy A spells them out (Caesar). Same words."""
    return t.replace("\u00e6", "ae").replace("\u00c6", "Ae").replace("\u0153", "oe").replace("\u0152", "Oe")
# Verses where no two copies agree and no episode needs them yet: keep the primary text, but mark it unresolved.
# build.py refuses any episode that uses an unresolved verse, so a person must settle it first.
# PSA: one copy glues the psalm title onto verse 1 and another prints it in capitals, so these ten
# verse-1 texts get no two-of-three agreement. Held back until checked against a printed KJV.
UNRESOLVED_OK = {"JOS 19:2", "PSA 3:1", "PSA 8:1", "PSA 15:1", "PSA 70:1", "PSA 79:1", "PSA 85:1", "PSA 92:1",
                 "PSA 131:1", "PSA 132:1", "PSA 141:1",
                 "ROM 16:5"}  # ROM 16:5: Epaenetus / Epenetus / well-beloved, no two copies agree


def fetch(url, name):
    CACHE.mkdir(exist_ok=True)
    path = CACHE / name
    if not path.exists():
        with urllib.request.urlopen(url) as r:
            path.write_bytes(r.read())
    return json.loads(path.read_text(encoding="utf-8-sig"))


def clean(s):
    s = re.sub(r"\s+", " ", s)
    s = re.sub(r"\s+([,;:.?!)])", r"\1", s)
    s = re.sub(r"\(\s+", "(", s)
    return s.strip()


def main():
    code = sys.argv[1].upper()
    idx, a_name, english = BOOKS[code]
    b = fetch(URL_B, "b.json")[idx]["chapters"]
    c = fetch(URL_C, "c.json")["books"][idx]
    roman = re.sub(r"^(I{1,3}) ", lambda m: f"{len(m.group(1))} ", c["name"])  # "I Samuel" -> "1 Samuel"
    assert roman in (english, {"Revelation": "Revelation of John"}.get(english)), c["name"]
    a = fetch(URL_A.format(a_name), f"a-{a_name}.json")

    B = {f"{code} {ci + 1}:{vi + 1}": clean(t) for ci, ch in enumerate(b) for vi, t in enumerate(ch)}
    C = {f"{code} {ch['chapter']}:{v['verse']}": clean(v["text"].replace("\u2013", "-")) for ch in c["chapters"] for v in ch["verses"]}
    A = {f"{code} {int(ch['chapter'])}:{int(v['verse'])}": clean(v["text"]) for ch in a["chapters"] for v in ch["verses"]}
    if set(B) != set(C) or set(B) != set(A):
        sys.exit(f"verse lists differ: B-C={set(B) ^ set(C)} B-A={set(B) ^ set(A)}")
    text, notes, bad, unresolved = {}, [], [], []
    for k in B:
        if B[k].lower() == C[k].lower() or B[k] == A[k] or lig(B[k]) == A[k]:
            text[k] = B[k]  # primary agrees with at least one other copy
        elif A[k].lower() == C[k].lower():
            text[k] = A[k]  # the other two agree against the primary
            notes.append(k)
        elif B[k].lower().startswith(C[k].lower()) and len(C[k]) > 20:
            text[k] = B[k][: len(C[k])]  # primary has a margin note glued on the end; cut it off
            notes.append(k)
        elif k in UNRESOLVED_OK:
            text[k] = B[k]
            unresolved.append(k)
        else:
            bad.append(k)
    if bad:
        for k in bad:
            print(k, "\n  B", B[k], "\n  C", C[k], "\n  A", A[k])
        sys.exit(f"{len(bad)} verses need a person to decide")
    for k in notes:
        print("fixed from the other copies:", k, "->", text[k])
    B = text
    third = sum(1 for k in B if A[k] != B[k])
    out = {
        "translation": "KJV",
        "edition": "1769 standard text (Blayney), as carried by the public-domain sources below. GUESS: awaiting J's choice of 1769 vs 1611.",
        "license": "Public domain outside the United Kingdom. In the United Kingdom the KJV is held under Crown letters patent; see content/README.md.",
        "coverage": f"{english} ({len(B)} verses)",
        "sources": [
            {"name": "thiagobodruk/bible", "url": "https://github.com/thiagobodruk/bible/blob/master/json/en_kjv.json", "role": "primary text (spacing cleaned up)"},
            {"name": "scrollmapper/bible_databases", "url": "https://github.com/scrollmapper/bible_databases/blob/master/formats/json/KJV.json", "role": "tie-break: a verse is used when two of the three copies agree (ignoring this copy's Lord for LORD and en dashes); margin notes glued onto the primary text are cut off"},
            {"name": "aruljohn/Bible-kjv", "url": f"https://github.com/aruljohn/Bible-kjv/blob/master/{a_name}.json", "role": f"third copy: differs from the final text in {third} verses (it modernises spelling and capitals)"},
        ],
        "verifiedOn": "see git history",
        "verses": B,
    }
    if unresolved:
        out["unresolvedVerses"] = {k: {"primary": B[k], "tieBreak": C[k], "third": A[k]} for k in unresolved}
    path = ROOT / f"content/scripture/kjv/{code}.json"
    path.write_text(json.dumps(out, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{code}: {len(B)} verses written; {len(notes)} fixed from the other copies; third copy differs in {third}.")


if __name__ == "__main__":
    main()
