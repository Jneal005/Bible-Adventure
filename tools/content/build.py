#!/usr/bin/env python3
"""Check the episode scripts against the scripture data, then generate:

- roblox/src/shared/Scripture/KJV.luau    and KJVText/, the text of the verses the episodes use, keyed "GEN 1:1" (Roblox loads this)
- roblox/src/shared/Episodes/EpNN.luau    each episode as Luau data (refs only, no verse text)
- docs/episodes/<scriptDoc>               readable scripts for review (one per group of episodes), KJV words filled in

Scripture: every content/scripture/kjv/<BOOK>.json is loaded (import new books with tools/content/import_kjv.py).

Usage:
  python3 tools/content/build.py           check, then write the generated files
  python3 tools/content/build.py --check   check, and fail if a generated file is missing or out of date

Standard library only. Scripture words live only in content/scripture/; episode files hold refs.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SCRIPTURE_DIR = ROOT / "content/scripture/kjv"
EPISODES = sorted((ROOT / "content/episodes").glob("ep*.json"))
OUT_LUAU_SCRIPTURE = ROOT / "roblox/src/shared/Scripture/KJV.luau"
OUT_LUAU_EPISODES = ROOT / "roblox/src/shared/Episodes"
OUT_MD_DIR = ROOT / "docs/episodes"

LABELS = {"Scripture", "Historical context", "Creative reconstruction", "Gameplay addition"}
BEAT_TYPES = {"scripture", "setting", "action", "objective", "puzzle", "note"}
REF_RE = re.compile(r"^([1-3]?[A-Z]{2,3}) (\d+):(\d+)$")
RANGE_RE = re.compile(r"^([1-3]?[A-Z]{2,3}) (\d+):(\d+)-(\d+):(\d+)$")
BOOK_NAMES = {"GEN": "Genesis", "EXO": "Exodus", "LEV": "Leviticus", "NUM": "Numbers", "DEU": "Deuteronomy", "JOS": "Joshua", "JDG": "Judges", "RUT": "Ruth", "1SA": "1 Samuel", "2SA": "2 Samuel", "1KI": "1 Kings", "2KI": "2 Kings", "1CH": "1 Chronicles", "2CH": "2 Chronicles", "EZR": "Ezra", "NEH": "Nehemiah", "EST": "Esther", "DAN": "Daniel", "PSA": "Psalms", "ISA": "Isaiah", "JER": "Jeremiah", "LAM": "Lamentations", "JON": "Jonah", "MAT": "Matthew", "MRK": "Mark", "LUK": "Luke", "JHN": "John", "ACT": "Acts", "ROM": "Romans", "1CO": "1 Corinthians", "GAL": "Galatians", "EPH": "Ephesians", "COL": "Colossians", "PHM": "Philemon", "REV": "Revelation", "JOB": "Job"}


def book_names(text):
    """Spell out book codes in readable text: 'EXO 3:1-6' -> 'Exodus 3:1-6'."""
    return re.sub(r"\b([1-3]?[A-Z]{2,3})(?= \d)", lambda m: BOOK_NAMES.get(m.group(1), m.group(1)), text)


def parse_ref(ref):
    m = REF_RE.match(ref)
    if not m:
        raise ValueError(f"bad ref {ref!r}")
    return m.group(1), int(m.group(2)), int(m.group(3))


def normalise_range(rng):
    """Accept 'GEN 1:1-2:3', 'GEN 41:1-7' (same chapter) or a single verse 'GEN 4:1'."""
    m = re.match(r"^([1-3]?[A-Z]{2,3}) (\d+):(\d+)-(\d+)$", rng)
    if m:
        return f"{m.group(1)} {m.group(2)}:{m.group(3)}-{m.group(2)}:{m.group(4)}"
    m = REF_RE.match(rng)
    if m:
        return f"{rng}-{m.group(2)}:{m.group(3)}"
    return rng


def ranges_of(value):
    return value if isinstance(value, list) else [value]


def verses_in_range(rng, verses):
    rng = normalise_range(rng)
    m = RANGE_RE.match(rng)
    if not m:
        raise ValueError(f"bad range {rng!r}")
    book, c1, v1, c2, v2 = m.group(1), *map(int, m.groups()[1:])
    return [key for (c, v), key in book_index(verses).get(book, []) if (c1, v1) <= (c, v) <= (c2, v2)]


_INDEX = {}


def book_index(verses):
    """Each book's verses in order, as ((chapter, verse), key); built once for each verse table."""
    found = _INDEX.get(id(verses))
    if found is None or found[0] is not verses or found[1] != len(verses):
        books = {}
        for key in verses:
            b, c, v = parse_ref(key)
            books.setdefault(b, []).append(((c, v), key))
        for rows in books.values():
            rows.sort()
        found = (verses, len(verses), books)
        _INDEX[id(verses)] = found
    return found[2]


def human_ref(ref):
    b, c, v = parse_ref(ref)
    return f"{BOOK_NAMES.get(b, b)} {c}:{v}"


def validate(episode, verses, errors):
    name = episode.get("id", "?")
    seen = []
    for field in ("playerRole", "howGodIsShown"):
        item = episode.get(field, {})
        if item.get("label") not in LABELS or not item.get("text"):
            errors.append(f"{name}: {field} needs text and a valid label")
    for scene in episode["scenes"]:
        for i, beat in enumerate(scene["beats"]):
            where = f"{name}/{scene['id']}#{i}"
            t = beat.get("type")
            if t not in BEAT_TYPES:
                errors.append(f"{where}: unknown beat type {t!r}")
                continue
            if t == "scripture":
                if "text" in beat:
                    errors.append(f"{where}: scripture beats must not carry text (words come from the data)")
                if ("ref" in beat) == ("refs" in beat):
                    errors.append(f"{where}: give exactly one of ref (one verse) or refs (a range)")
                    continue
                if "ref" in beat:
                    ref = beat["ref"]
                    if ref not in verses:
                        errors.append(f"{where}: ref {ref!r} not in scripture data")
                    seen.append(ref)
                else:
                    try:
                        keys = verses_in_range(beat["refs"], verses)
                    except ValueError as e:
                        errors.append(f"{where}: {e}")
                        continue
                    if not keys:
                        errors.append(f"{where}: range {beat['refs']!r} matches no verses")
                    seen.extend(keys)
            else:
                if beat.get("label") not in LABELS - {"Scripture"}:
                    errors.append(f"{where}: needs a non-scripture label, got {beat.get('label')!r}")
                if not beat.get("text"):
                    errors.append(f"{where}: missing text")
    expected = [k for r in ranges_of(episode["range"]) for k in verses_in_range(r, verses)]
    for item in episode.get("omitted", []):
        if not item.get("refs") or not item.get("reason"):
            errors.append(f"{name}: each omitted entry needs refs and a reason")
    if seen != expected:
        missing = [k for k in expected if k not in seen]
        extra = [k for k in seen if k not in expected]
        dupes = sorted({k for k in seen if seen.count(k) > 1})
        errors.append(
            f"{name}: verses must cover {ranges_of(episode['range'])} once each, in order."
            f" missing={missing} extra={extra} duplicated={dupes}"
            + (" order differs" if not (missing or extra or dupes) else "")
        )
    refl = episode.get("reflection", {})
    if refl.get("label") != "Reflection" or not refl.get("text"):
        errors.append(f"{name}: reflection needs label 'Reflection' and text")
    for ref in refl.get("refs", []):
        if ref not in verses:
            errors.append(f"{name}: reflection ref {ref!r} not in scripture data")


def beat_verses(beat, verses):
    return [beat["ref"]] if "ref" in beat else verses_in_range(beat["refs"], verses)


def expand_for_roblox(ep, verses):
    """Copy of the episode where every range beat also lists its verse keys, so the game can step through them."""
    ep = json.loads(json.dumps(ep))
    for scene in ep["scenes"]:
        for beat in scene["beats"]:
            if beat["type"] == "scripture" and "refs" in beat:
                beat["verses"] = verses_in_range(beat["refs"], verses)
    return ep


def luau_str(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n") + '"'


def to_luau(value, indent=0):
    pad = "\t" * (indent + 1)
    end = "\t" * indent
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, (int, float)):
        return str(value)
    if isinstance(value, str):
        return luau_str(value)
    if isinstance(value, list):
        if not value:
            return "{}"
        return "{\n" + "".join(f"{pad}{to_luau(v, indent + 1)},\n" for v in value) + end + "}"
    if isinstance(value, dict):
        lines = []
        for k, v in value.items():
            key = k if re.match(r"^[A-Za-z_][A-Za-z0-9_]*$", k) else f"[{luau_str(k)}]"
            lines.append(f"{pad}{key} = {to_luau(v, indent + 1)},\n")
        return "{\n" + "".join(lines) + end + "}"
    raise TypeError(type(value))


HEADER = "--!strict\n-- GENERATED by tools/content/build.py from {src}. Do not edit by hand.\n"


PART_LIMIT = 150_000  # characters; Roblox refuses a script of 200,000 or more


def gen_scripture_luau(data):
    """The verses, in one file for each book (more for a long one), and a file that puts them together."""
    parts, sizes = {}, {}
    for ref, text in data["verses"].items():
        book = ref[:3]
        n, size = sizes.get(book, (1, 0))
        if size + len(text) + 24 > PART_LIMIT:
            n, size = n + 1, 0
        sizes[book] = (n, size + len(text) + 24)
        parts.setdefault(f"{book}{n}", {})[ref] = text
    head = HEADER.format(src="content/scripture/kjv/*.json")
    outputs = {}
    for name, verses in parts.items():
        outputs[OUT_LUAU_SCRIPTURE.parent / "KJVText" / f"{name}.luau"] = head + "\nreturn " + to_luau(verses) + " :: { [string]: string }\n"
    body = head + f"-- {data['translation']}, {data['coverage']}. Keys look like \"GEN 1:1\".\n"
    body += "-- The words are in KJVText, a part for each book, since Roblox limits how long a script may be.\n\n"
    body += "local KJV: { [string]: string } = {}\nfor _, part in {\n"
    body += "".join(f'\trequire("./KJVText/{name}") :: any,\n' for name in sorted(parts))
    body += "} do\n\tfor ref, text in part do\n\t\tKJV[ref] = text\n\tend\nend\n\nreturn KJV\n"
    outputs[OUT_LUAU_SCRIPTURE] = body
    return outputs


def gen_episode_luau(ep, src):
    body = HEADER.format(src=src)
    body += "-- Scripture beats carry a ref only; look the words up in Scripture/KJV.\n\n"
    body += "local Episode = " + to_luau(ep) + "\n\nreturn Episode\n"
    return body


def speaker_text(sp):
    if not sp:
        return ""
    return " / ".join(sp) if isinstance(sp, list) else sp


def gen_markdown(episodes, verses, data):
    first, last = episodes[0], episodes[-1]
    lo = normalise_range(ranges_of(first["range"])[0]).split("-")[0]
    hi = normalise_range(ranges_of(last["range"])[-1]).split("-")[1]
    span = book_names(f"{lo}-{hi}")
    out = [
        f"# Episodes {first['episode']}–{last['episode']} script, {span} (DRAFT for J's review)",
        "",
        "Generated by `tools/content/build.py` from `content/episodes/*.json` and "
        "`content/scripture/kjv/`. Edit those files, not this one.",
        "",
        f"Scripture: {data['translation']}, {data['edition']}",
        "",
        "How to read this: lines in **quote blocks** are KJV scripture, word for word, with the reference. "
        "Everything else carries its label: *Gameplay addition*, *Creative reconstruction* or *Historical context*. "
        "Lines marked **GUESS** are first-version choices waiting for J.",
        "",
    ]
    for ep in episodes:
        covers = book_names("; ".join(ranges_of(ep["range"])))
        out += [f"## Episode {ep['episode']}: {ep['title']}", "", f"Covers {covers}. Status: {ep['status']}.", ""]
        for item in ep.get("omitted", []):
            out += [f"**Left out on purpose** **GUESS**: {book_names(item['refs'])}. {item['reason']}", ""]
        for field, heading in (("playerRole", "Player's role"), ("howGodIsShown", "How God is shown")):
            item = ep[field]
            guess = " **GUESS**" if item.get("guess") else ""
            out += [f"**{heading}**{guess} (*{item['label']}*): {item['text']}", ""]
        for scene in ep["scenes"]:
            out += [f"### {scene['title']}", ""]
            for beat in scene["beats"]:
                if beat["type"] == "scripture":
                    sp = speaker_text(beat.get("speaker"))
                    who = f" — speaking: {sp}" if sp else ""
                    for k in beat_verses(beat, verses):
                        out += [f"> {verses[k]}", f"> — *{human_ref(k)}*{who}", ""]
                else:
                    out += [f"- **{beat['type'].capitalize()}** (*{beat['label']}*): {beat['text']}", ""]
        refl = ep["reflection"]
        out += ["### Reflection", "", refl["text"], "", "Verses it rests on: " + ", ".join(human_ref(r) for r in refl["refs"]) + ".", ""]
        if ep.get("addedDetail"):
            out += ["### Added detail in this episode", ""] + [f"- {d}" for d in ep["addedDetail"]] + [""]
    return "\n".join(out).rstrip() + "\n"


def main():
    check_only = "--check" in sys.argv
    files = sorted(SCRIPTURE_DIR.glob("*.json"))
    data = json.loads(files[0].read_text(encoding="utf-8"))
    verses = {}
    unresolved = set()
    for f in files:
        book = json.loads(f.read_text(encoding="utf-8"))
        verses.update(book["verses"])
        unresolved.update(book.get("unresolvedVerses", {}))
    data["verses"] = verses
    episodes = [json.loads(p.read_text(encoding="utf-8")) for p in EPISODES]
    errors = []
    for ep in episodes:
        validate(ep, verses, errors)
    used = {k for ep in episodes for s in ep["scenes"] for b in s["beats"] if b["type"] == "scripture" for k in beat_verses(b, verses)}
    for k in sorted(used & unresolved):
        errors.append(f"{k} is used by an episode but its KJV text is unresolved (see unresolvedVerses in its book file)")
    for ep in episodes:
        if not ep.get("scriptDoc"):
            errors.append(f"{ep.get('id')}: missing scriptDoc (which readable script it belongs in)")
    if errors:
        print("Content check FAILED:")
        for e in errors:
            print("  -", e)
        return 1

    shipped = dict(data, verses={k: v for k, v in verses.items() if k in used})
    shipped["coverage"] = f"only the {len(used)} verses used by the episodes"
    outputs = gen_scripture_luau(shipped)
    docs = {}
    for ep in episodes:
        docs.setdefault(ep["scriptDoc"], []).append(ep)
    for name, group in docs.items():
        outputs[OUT_MD_DIR / name] = gen_markdown(group, verses, data)
    for p, ep in zip(EPISODES, episodes):
        outputs[OUT_LUAU_EPISODES / f"Ep{ep['episode']:02d}.luau"] = gen_episode_luau(expand_for_roblox(ep, verses), f"content/episodes/{p.name}")

    stale = []
    for path, text in outputs.items():
        if check_only:
            if not path.exists() or path.read_text(encoding="utf-8") != text:
                stale.append(str(path.relative_to(ROOT)))
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text, encoding="utf-8")
    if stale:
        print("Generated files are out of date; run python3 tools/content/build.py:", *stale, sep="\n  ")
        return 1
    n = sum(1 for ep in episodes for sc in ep["scenes"] for b in sc["beats"])
    print(f"Content check passed: {len(episodes)} episodes, {n} beats, {len(used)} verses used, every range covered, all labelled.")
    if not check_only:
        print("Wrote", len(outputs), "generated files.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
