# Story content (scripture data and episode scripts)

Scripture words and story scripts live here as plain data, apart from game code, so the
translation can be swapped later and the Roblox build can load them.

| Path | What it is |
| --- | --- |
| `scripture/kjv/GEN.json`, `EXO.json`, `LEV.json`, `NUM.json`, `DEU.json`, `JOS.json`, `JDG.json`, `RUT.json`, `1SA.json`, `2SA.json`, `1CH.json`, `2CH.json`, `1KI.json`, `2KI.json`, `JOB.json`, `PSA.json`, `ISA.json`, `JER.json`, `LAM.json`, `JON.json`, `DAN.json`, `EST.json`, `EZR.json`, `NEH.json`, `MAT.json`, `MRK.json`, `LUK.json`, `JHN.json`, `ACT.json`, `ROM.json`, `1CO.json`, `GAL.json`, `EPH.json`, `COL.json`, `PHM.json`, `REV.json` | KJV text of whole books, keyed `"GEN 1:1"`, `"EXO 3:14"`, with sources. Add a book with `python3 tools/content/import_kjv.py HEB` (add the code to BOOKS first). A verse the three copies can't agree on (`JOS 19:2`, `ROM 16:5` and ten Psalm verse-1 texts where one copy glues on the psalm title) is kept under `unresolvedVerses` and the checker refuses to let an episode use it |
| `episodes/ep01.json` ... `ep67.json` | Episodes 1-67 (15, Job, is a side episode): scenes, beats, player role, reflection, verses left out on purpose. Scripture beats hold only a ref (one verse) or refs (a passage), never words |
| `../tools/content/build.py` | Checks everything and generates the files below |
| `../roblox/src/shared/Scripture/KJV.luau` | Generated: text of the verses the episodes use, for Roblox (ReplicatedStorage.Shared.Scripture.KJV) |
| `../roblox/src/shared/Episodes/EpNN.luau` | Generated: each episode as Luau data |
| `../docs/episodes/genesis-1-3-script.md`, `genesis-4-11-script.md`, `genesis-12-50-script.md`, `exodus-script.md`, `job-numbers-joshua-script.md`, `judges-ruth-script.md`, `samuel-script.md`, `kings-prophets-script.md`, `exile-return-script.md`, `gospels-script.md`, `acts-revelation-script.md` | Generated: readable scripts with the KJV words filled in, for review |
| `../docs/research/genesis-period-guide.md`, `exodus-period-guide.md`, `job-numbers-joshua-period-guide.md`, `judges-ruth-period-guide.md`, `samuel-period-guide.md`, `kings-prophets-period-guide.md`, `exile-return-period-guide.md`, `gospels-period-guide.md`, `acts-revelation-period-guide.md` | Period-accuracy guides, with sources |
| `../docs/episodes/genesis-1-3-build-list.md`, `genesis-4-11-build-list.md`, `genesis-12-50-build-list.md`, `exodus-build-list.md`, `job-numbers-joshua-build-list.md`, `judges-ruth-build-list.md`, `samuel-build-list.md`, `kings-prophets-build-list.md`, `exile-return-build-list.md`, `gospels-build-list.md`, `acts-revelation-build-list.md` | What the Roblox build needs for each group of episodes |

## Rules the checker enforces
- Every scripture beat points to a verse that exists in the data, and carries no words of its own.
- Each episode uses every verse in its range (one passage or a list of passages) exactly once, in order.
- Verses inside an episode's span that are left out on purpose are listed under `omitted` with a reason, so nothing is dropped silently.
- Every other beat has text and one label: Historical context, Creative reconstruction or Gameplay addition.
- Each episode ends with a reflection labelled `Reflection` that cites the verses it rests on.

Run `python3 tools/content/build.py` after editing, and `python3 tools/content/build.py --check` to confirm the
generated files are current. `luau roblox/tests/content.test.luau` checks the generated Luau loads and fits together.

## How the KJV text was checked
`tools/content/import_kjv.py` compares three independent public-domain copies of each book (all carry the 1769
standard text) and keeps a verse only when two of the three agree. One copy modernises spelling ("thoroughly" for the
KJV's "throughly", Gen 11:3; "today" for "to day", Exo 32:29), joins hyphenated names ("Bethel" for "Beth-el") and
prints LORD where the KJV has "Lord" or "GOD" (Gen 6:5 "And GOD saw"); the primary copy sometimes has a margin note
glued onto the end of a verse (for example Exo 17:16, 32:11), which is cut off. Anything else stops the import for a
person to decide. Genesis 1-3 is identical in all three.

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

## Episodes 4-6 working defaults (2026-12-19, for J's review)
5. Episode 4: the player is Abel for the shepherding and offering, then Cain from Gen 4:5. The killing is never played or shown. (The story outline's "added younger family member" is not used, because the text records no other child before Seth.)
6. Episode 5: the player is Japheth, one of the eight in the ark, and acts without speaking.
7. Episode 6: the player is an added, unnamed brick-maker with an added family.

## Episodes 7-14 working defaults (2026-12-19, for J's review)
8. Players: ep7 added herder; ep8 added servant, then Lot for the escape from Sodom; ep9 that servant as one of the two young men; ep10 added camel driver; ep11 added shepherd boy, then Jacob; ep12 added shepherd of Haran; ep13 Joseph (the outline's added servant could not be in Canaan for Genesis 37); ep14 added Egyptian clerk.
9. Left out for an all-ages audience and Roblox rules: Gen 19:4-11 (the men of Sodom at Lot's door) and 19:30-38 (Lot's daughters). Other gaps are scope only; every gap is listed in the episode file.
10. First combat: the night raid of Gen 14:15, non-gory, with a stealth route.
11. The three visitors (Gen 18) are hooded travellers; the game does not say which, if any, is the LORD. The wrestler at Peniel (Gen 32) is two dark shapes across the brook.

## Exodus episodes 16-22 working defaults (2026-12-19, for J's review)
12. One added Hebrew child is the player through Exodus, growing up across the episodes; Moses at the burning bush; Bezaleel's apprentice for the tabernacle.
13. Left out: Exo 4:24-26 (the inn and Zipporah), genealogies and repeated laws; every gap is listed in the episode files.
14. Second combat: Amalek at Rephidim (Exo 17), driven by Moses' raised hands, which the player cannot control.
15. Never shown: the death of the firstborn, drowning soldiers, the Levites' slaughter (Exo 32:27-28), offerings being killed, inside the holy place. Exo 24:10 shows only the sapphire-like pavement.

## Job, Numbers, Deuteronomy, Joshua episodes 15 and 23-27 working defaults (2026-12-20, for J's review)
16. Players: ep15 Job's oxen servant (the messenger of Job 1:15); ep23 Caleb while scouting, then an added young Israelite of Judah who grows up; ep24 one of Balaam's two servants (from Pethor, not a Moabite as the outline said); ep25-27 that youth's child, who is one of the two spies in ep26 and a grown man of war in ep27.
17. Left out: Job 3-19:22, 19:28-37, 40:6-41 (behemoth and leviathan, since drawing them would take a side on what they are); Num 15-19, 20:14-21:3, 25 (Peor); Deu 7-30:10, 31:9-33; Josh 1, 5:1-9 (circumcision), 7-9 (Achan's stoning, Ai), 10:16-43 (the kings hanged), 11-14:5, 15-23. Every gap is listed in the episode files.
18. Job 39:9-10 "unicorn" is drawn as a wild ox (a marked guess).
19. Third combat: Gibeon and Beth-horon (Josh 10), shield and staff, with a water-carrier option. The sun standing still (Josh 10:12-13) is shown plainly with no explanation of how.
20. Never shown: the angel of the LORD (ep24, only the ass sees him) or the face of the captain of the LORD's host (Josh 5:13-15); Moses' death or burial; the killing and burning at Jericho (Josh 6:21, 6:24), which are text only.

## Judges and Ruth episodes 28-31 working defaults (2026-12-21, for J's review)
21. Players (all added, unnamed): ep28 Deborah's runner; ep29 a young man of Abi-ezer, one of Gideon's ten servants and then one of the 300; ep30 a young Danite cousin of Samson; ep31 a young gleaner in Boaz's field.
22. Left out for all ages: Judg 1-3 (incl. Ehud and Eglon), 7:24-8:27, 8:29-12:15 (incl. Jephthah's vow), 16:1-3 (Gaza), 17-21. Listed in the episode files and summarised in the journal.
23. No player combat in episodes 28-31. Gideon's 300 only stand and blow trumpets (Judg 7:21). Jael's act, Samson's killings and his blinding are text only.
24. Ruth 3 (the threshing floor) is a quiet cutaway from a distance; the game adds no explanation of the custom.

## 1 and 2 Samuel episodes 32-37 working defaults (2026-12-21, for J's review)
25. Players: ep32 an added Levite child at Shiloh; ep33 Saul's servant (1 Sam 9:3); ep34 David; ep35 Jonathan's lad (1 Sam 20:35), later in David's band, then David for the night in Saul's camp; ep36 an added Levite musician; ep37 an added palace servant.
26. David and Bathsheba (2 Sam 11:2-25) is not shown: a one-line journal card states the sin, and Nathan's words in 2 Sam 12:9 name it. 2 Sam 12:11-12 and 12:26-31 are left out. Psalm 51 is placed after the child's death because its KJV title ties it to Nathan's visit (placement marked as added).
27. The Goliath episode ends at 1 Sam 17:50, before the beheading. The duel's outcome is fixed.
28. Left out for all ages or scope: 1 Sam 2:22-25, 4-7, 11-12, 13:16-14:52, 15:32-33, 18:17-30, 19, 21-23, 25, 27-2 Sam 4, 2 Sam 5:11-25. All listed in the files.

## Kings and prophets episodes 38-45 working defaults (2026-12-21, for J's review)
29. Players (all added): ep38 stonecutter; ep39 labourer of Ephraim who goes to Jerusalem with those who 'set their hearts to seek the LORD' (2 Chr 11:16); ep40 Obadiah's servant; ep41 a village girl who becomes Naaman's little maid (the link is a guess), then Naaman's servant; ep42 mariner, then a Ninevite; ep43 watchman; ep44 temple repair worker (Hilkiah finds the book, not the player); ep45 palace servant who tends the hearth when the roll is burned, helps pull Jeremiah out, and is carried to Babylon.
30. Left out for all ages: 1 Ki 18:28 (the prophets cutting themselves), 2 Ki 21 (child sacrifice), 2 Ki 23:4-20 (the purge), Jer 39:6-7 (Zedekiah's sons and eyes); the rest are scope gaps listed in the files.
31. Isaiah 6: the Lord on the throne is shown only as light, smoke and shaking doorposts; seraphims as winged light.
32. Lamentations 3:22-26 closes episode 45 without saying who wrote the book.

## Exile and return episodes 46-49 working defaults (2026-12-21, for J's review)
33. Players (all added): ep46 a captive student who watches Dura from the wall (he neither bows nor refuses, since the text records only the three); ep47 a palace scribe; ep48 one of Esther's chamberlains; ep49 a returning child, then a builder of the same family ninety years on.
34. The fourth figure in the furnace (Dan 3:25) is a shape of light, never named. The dream image's kingdoms (Dan 2) are not identified. Daniel 7-12 is not staged, because its meaning is disputed.
35. Esther: God is never named in the book, so ep48 shows no sign of him; the reflection points this out. Est 2:12-14 and 9:1-19 are left out.

## Gospels episodes 50-57 working defaults (2026-12-21, for J's review)
36. Jesus is shown as a person and speaks only Gospel words. J decided this on 2026-12-21 (decision card).
37. Players (all added except ep53): a Bethlehem shepherd boy; a Nazareth boy, later in the Jordan crowd; a hired servant of Zebedee (Mrk 1:20) in one of the "other little ships" (Mrk 4:36); the lad with the loaves (Jhn 6:9), who never speaks; a Bethany neighbour among the comforters (Jhn 11:19); a servant in the house of the upper room; an onlooker at the cross (Luk 23:48); a companion with the women at dawn.
38. Where the text names who was present (Zacharias, Gabriel, the temptation, the confession, the Transfiguration, the upper room, Emmaus, Jhn 21, the mountain in Galilee), the scene is a story picture, not a place the player walks into.
39. Parallel accounts are not merged: the cross follows Matthew, Luke and John in turn, and Easter morning is played twice ("As John tells it"). Verses that retell the same moment are listed under "omitted" as parallels, in the journal.
40. Left out: Mat 2:16-18 (the children of Bethlehem) for all ages; parts of the Sermon on the Mount and Luk 1:39-80 for length only. The scourging and mocking (Mat 27:26-31) are text over a closed gate; the cross is seen from far off with no blood or wounds.
41. Shown as written with no explanation, because churches differ: the rock and the keys (Mat 16:18-19), the bread and cup (Mat 26:26-28), the baptism, and the opened graves (Mat 27:52-53). The number of wise men and the time of their visit are not given.
42. Mat 27:25 is shown as the words of the crowd in that courtyard, with no comment, and never applied to a people.
43. The devil in the temptation is a voice and a shadow, never a figure.

## Acts to Revelation episodes 58-67 working defaults (2026-12-21, for J's review)
44. Players (all added): a pilgrim from Crete (the land is a guess); a Jerusalem believer scattered in Acts 8; one of Saul's companions (Acts 9:7), who hears but sees no one, and whose own faith the game leaves unsaid; one of Cornelius's two household servants (Acts 10:7); a member of the jailer's household (Acts 16:33); a sailor; a companion of Tychicus; an attendant who carries John's book to the seven churches; John's view in Revelation 4-22.
45. Left out for length only: Acts 3:11-26, 7:1-53, 13:5-16:8, 28:12-15, 28:17-29, and most of the letters. Rev 19:17-20:10 is not staged, because Christians read its order and meaning very differently and the battle is not for all ages; Rev 21:8 and 22:15 stay in the journal.
46. Revelation follows the text's order with no end-times timeline; measurements and numbers are given as written, with no conversion or meaning added.
47. Scrolls in ep64 come from Romans, 1 Corinthians, Ephesians and Galatians, marked as a Gameplay addition; the game does not claim those letters were in Colossae.
48. Acts 8:37 is shown as printed in the KJV, with no comment. ROM 16:5 is held back (no two copies agree) and not used.

## Decisions taken in this draft (for J's review)
| Decision | Why |
| --- | --- |
| Speech lines show the whole verse, with the speaker named | Cutting verses into spoken parts would mean storing scripture words inside game data. Whole verses stay exact and swap cleanly between translations |
| New label `Reflection` for the closing reflection | It is neither scripture nor a reconstruction; it is the game's own teaching words, so it gets its own label |
| The man and woman are not shown in episode 1 (Gen 1:26-30 is read over the land) | Keeps one first meeting, from inside Adam's life, in episode 2 |
| The fall plays as a scene; the player never presses a button to eat | The player cannot change the outcome, and a fake choice would be misleading |
| Original fruit for the two trees, not an apple | The text names no fruit |
| Camels appear where Genesis names them | Follow the text; the dating debate is noted in the research guide without taking a side |
