#!/usr/bin/env python3
"""Check the episode scripts against the scripture data, then generate:

- roblox/src/shared/Scripture/KJV.luau    text of the verses the episodes use, keyed "GEN 1:1" (Roblox loads this)
- roblox/src/shared/Episodes/EpNN.luau    each episode as Luau data (refs only, no verse text)
- docs/episodes/<scriptDoc>               readable scripts for review (one per group of episodes), KJV words filled in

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
SCRIPTURE = ROOT / "content/scripture/kjv/GEN.json"
EPISODES = sorted((ROOT / "content/episodes").glob("ep*.json"))
OUT_LUAU_SCRIPTURE = ROOT / "roblox/src/shared/Scripture/KJV.luau"
OUT_LUAU_EPISODES = ROOT / "roblox/src/shared/Episodes"
OUT_MD_DIR = ROOT / "docs/episodes"

LABELS = {"Scripture", "Historical context", "Creative reconstruction", "Gameplay addition"}
BEAT_TYPES = {"scripture", "setting", "action", "objective", "puzzle", "note"}
REF_RE = re.compile(r"^([1-3]?[A-Z]{2,3}) (\d+):(\d+)$")
RANGE_RE = re.compile(r"^([1-3]?[A-Z]{2,3}) (\d+):(\d+)-(\d+):(\d+)$")
BOOK_NAMES = {"GEN": "Genesis"}


def parse_ref(ref):
    m = REF_RE.match(ref)
    if not m:
        raise ValueError(f"bad ref {ref!r}")
    return m.group(1), int(m.group(2)), int(m.group(3))


def verses_in_range(rng, verses):
    m = RANGE_RE.match(rng)
    if not m:
        raise ValueError(f"bad range {rng!r}")
    book, c1, v1, c2, v2 = m.group(1), *map(int, m.groups()[1:])
    keys = []
    for key in verses:
        b, c, v = parse_ref(key)
        if b == book and (c1, v1) <= (c, v) <= (c2, v2):
            keys.append(key)
    return sorted(keys, key=lambda k: parse_ref(k)[1:])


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
                ref = beat.get("ref", "")
                if ref not in verses:
                    errors.append(f"{where}: ref {ref!r} not in scripture data")
                if "text" in beat:
                    errors.append(f"{where}: scripture beats must not carry text (words come from the data)")
                seen.append(ref)
            else:
                if beat.get("label") not in LABELS - {"Scripture"}:
                    errors.append(f"{where}: needs a non-scripture label, got {beat.get('label')!r}")
                if not beat.get("text"):
                    errors.append(f"{where}: missing text")
    expected = verses_in_range(episode["range"], verses)
    if seen != expected:
        missing = [k for k in expected if k not in seen]
        extra = [k for k in seen if k not in expected]
        dupes = sorted({k for k in seen if seen.count(k) > 1})
        errors.append(
            f"{name}: verses must cover {episode['range']} once each, in order."
            f" missing={missing} extra={extra} duplicated={dupes}"
            + (" order differs" if not (missing or extra or dupes) else "")
        )
    refl = episode.get("reflection", {})
    if refl.get("label") != "Reflection" or not refl.get("text"):
        errors.append(f"{name}: reflection needs label 'Reflection' and text")
    for ref in refl.get("refs", []):
        if ref not in verses:
            errors.append(f"{name}: reflection ref {ref!r} not in scripture data")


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


def gen_scripture_luau(data):
    body = HEADER.format(src="content/scripture/kjv/GEN.json")
    body += f"-- {data['translation']}, {data['coverage']}. Keys look like \"GEN 1:1\".\n\n"
    body += "local KJV: { [string]: string } = " + to_luau(data["verses"]) + "\n\nreturn KJV\n"
    return body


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
    span = f"{first['range'].split('-')[0]}-{last['range'].split('-')[1]}".replace("GEN ", "Genesis ")
    out = [
        f"# Episodes {first['episode']}–{last['episode']} script, {span} (DRAFT for J's review)",
        "",
        "Generated by `tools/content/build.py` from `content/episodes/*.json` and "
        "`content/scripture/kjv/GEN.json`. Edit those files, not this one.",
        "",
        f"Scripture: {data['translation']}, {data['edition']}",
        "",
        "How to read this: lines in **quote blocks** are KJV scripture, word for word, with the reference. "
        "Everything else carries its label: *Gameplay addition*, *Creative reconstruction* or *Historical context*. "
        "Lines marked **GUESS** are first-version choices waiting for J.",
        "",
    ]
    for ep in episodes:
        out += [f"## Episode {ep['episode']}: {ep['title']}", "", f"Covers {ep['range'].replace('GEN', 'Genesis')}. Status: {ep['status']}.", ""]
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
                    out += [f"> {verses[beat['ref']]}", f"> — *{human_ref(beat['ref'])}*{who}", ""]
                else:
                    out += [f"- **{beat['type'].capitalize()}** (*{beat['label']}*): {beat['text']}", ""]
        refl = ep["reflection"]
        out += ["### Reflection", "", refl["text"], "", "Verses it rests on: " + ", ".join(human_ref(r) for r in refl["refs"]) + ".", ""]
        if ep.get("addedDetail"):
            out += ["### Added detail in this episode", ""] + [f"- {d}" for d in ep["addedDetail"]] + [""]
    return "\n".join(out).rstrip() + "\n"


def main():
    check_only = "--check" in sys.argv
    data = json.loads(SCRIPTURE.read_text(encoding="utf-8"))
    verses = data["verses"]
    episodes = [json.loads(p.read_text(encoding="utf-8")) for p in EPISODES]
    errors = []
    for ep in episodes:
        validate(ep, verses, errors)
    used = {b["ref"] for ep in episodes for s in ep["scenes"] for b in s["beats"] if b["type"] == "scripture"}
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
    outputs = {OUT_LUAU_SCRIPTURE: gen_scripture_luau(shipped)}
    docs = {}
    for ep in episodes:
        docs.setdefault(ep["scriptDoc"], []).append(ep)
    for name, group in docs.items():
        outputs[OUT_MD_DIR / name] = gen_markdown(group, verses, data)
    for p, ep in zip(EPISODES, episodes):
        outputs[OUT_LUAU_EPISODES / f"Ep{ep['episode']:02d}.luau"] = gen_episode_luau(ep, f"content/episodes/{p.name}")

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
    n = sum(1 for ep in episodes for s in ep["scenes"] for b in s["beats"])
    print(f"Content check passed: {len(episodes)} episodes, {n} beats, {len(used)} verses used, every range covered, all labelled.")
    if not check_only:
        print("Wrote", len(outputs), "generated files.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
