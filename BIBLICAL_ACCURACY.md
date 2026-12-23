# Biblical accuracy policy

## Text
- King James Version. Edition: proposed 1769 standard text (awaiting J's confirmation). Canon: proposed 66 books (awaiting J's confirmation).
- Scripture text is stored in data files keyed by reference (`GEN 1:1`), one file set per translation. Game code and scenes refer only to keys.
- The KJV dataset (Phase 4) is built from two independent public-domain sources and checked against each other automatically; any mismatch blocks the build until resolved.

## Content labels
Every line of dialogue, narration, note and event carries exactly one label:

| Label | Meaning | Rule |
| --- | --- | --- |
| Scripture | Words or events the text records | Exact KJV wording; book, chapter and verse required |
| Historical context | How people lived, sourced from history or archaeology | Source noted; shown as history, never as scripture |
| Creative reconstruction | Added people, places, scenery, daily life that fit the period | Never changes an outcome, never puts words in a named figure's mouth, never receives revelation |
| Gameplay addition | Puzzles, encounters, test areas, UI | Never contradicts the text; no player powers that misrepresent God's acts |

## Fixed rules
- Never invent events as scripture or change scripture-defined outcomes.
- Named figures speak only KJV words; where the text gives none, they act without speaking or say short practical lines labelled Creative reconstruction.
- God is never drawn as a figure; his words appear only as scripture text.
- Where Christians disagree on interpretation, stay with the plain text and take no side.
- Combat only where the text records conflict, ending as written; none in Genesis 1-3.

## Validation (automated from Phase 4)
- Every dialogue/narration entry has a label; every Scripture entry has a valid reference that exists in the dataset and whose text matches exactly.
- How it runs: `python3 tools/content/build.py --check` (also on every pull request) and `roblox/tests/scripture.test.luau`. Both cover the episodes; the second also covers every line in the game, and any six words in a row that match a verse without its reference.
- Reports list any unlabelled or uncited content; the build fails on them.

## Human review
J approves all scripture text, reconstructions and reflection wording before an episode ships.
