# Story content (scripture data and episode scripts)

Scripture words and story scripts live here as plain data, apart from game code, so the
translation can be swapped later and the Roblox build can load them.

| Path | What it is |
| --- | --- |
| `scripture/kjv/genesis-1-3.json` | KJV text of Genesis 1:1-3:24, keyed `"GEN 1:1"`, with its sources |
| `episodes/ep01.json` ... `ep03.json` | Episodes 1-3: scenes, beats, player role, reflection. Scripture beats hold only a ref, never words |
| `../tools/content/build.py` | Checks everything and generates the files below |
| `../roblox/src/shared/Scripture/KJV.luau` | Generated: verse text for Roblox (ReplicatedStorage.Shared.Scripture.KJV) |
| `../roblox/src/shared/Episodes/EpNN.luau` | Generated: each episode as Luau data |
| `../docs/episodes/genesis-1-3-script.md` | Generated: readable script with the KJV words filled in, for review |
| `../docs/research/genesis-period-guide.md` | Period-accuracy guide for Genesis, with sources |
| `../docs/episodes/genesis-1-3-build-list.md` | What the Roblox build needs for episodes 1-3: places, plants, creatures, UI, sound |

## Rules the checker enforces
- Every scripture beat points to a verse that exists in the data, and carries no words of its own.
- Each episode uses every verse in its range exactly once, in order (episodes 1-3 together use all 80 verses).
- Every other beat has text and one label: Historical context, Creative reconstruction or Gameplay addition.
- Each episode ends with a reflection labelled `Reflection` that cites the verses it rests on.

Run `python3 tools/content/build.py` after editing, and `python3 tools/content/build.py --check` to confirm the
generated files are current. `luau roblox/tests/content.test.luau` checks the generated Luau loads and fits together.

## How the KJV text was checked
Taken from one public-domain copy and compared verse by verse with a second, independent copy:
all 80 verses match after spacing clean-up. A third copy differs only in printing "LORD" as "Lord" and in two
commas, so it was not used. All three carry the 1769 standard text.

Licensing note: the KJV is public domain in most of the world. In the United Kingdom the Crown holds rights under
letters patent, administered by Cambridge University Press; short quotations are commonly allowed, but a full-text
release there may need permission. Worth checking before publishing in the UK.

## Working defaults (adopted 2026-12-18 under J's go-ahead to proceed; still for J's review)
These four were guesses in the first draft. On 2026-12-18 J asked Claude to carry on without waiting for
approval, so they are now the working defaults the build can use. They stay marked `guess: true` in the
episode files until J reviews them.
1. Player's role: unseen witness in Genesis 1 (no body, no power), then Adam in first-person view from Genesis 2:7, third person after the aprons (Genesis 3:7).
2. How God is shown: never drawn; his words as KJV text, his presence as light and wind.
3. KJV edition: 1769 standard text.
4. Adam and Eve before Genesis 3:7: first-person view and careful framing; no clothing shown.

## Decisions taken in this draft (for J's review)
| Decision | Why |
| --- | --- |
| Speech lines show the whole verse, with the speaker named | Cutting verses into spoken parts would mean storing scripture words inside game data. Whole verses stay exact and swap cleanly between translations |
| New label `Reflection` for the closing reflection | It is neither scripture nor a reconstruction; it is the game's own teaching words, so it gets its own label |
| The man and woman are not shown in episode 1 (Gen 1:26-30 is read over the land) | Keeps one first meeting, from inside Adam's life, in episode 2 |
| The fall plays as a scene; the player never presses a button to eat | The player cannot change the outcome, and a fake choice would be misleading |
| Original fruit for the two trees, not an apple | The text names no fruit |
| Camels appear where Genesis names them | Follow the text; the dating debate is noted in the research guide without taking a side |
