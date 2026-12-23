# Phase 3 style sample (look approved by J, 2026-12-18)

One villager, one house and one olive tree, in a corner of the Roblox test area. It shows the look only: no event from scripture, and no named person. Setting: a village in Judah, about 700 BC. All shapes are original and made in code (`roblox/src/shared/StyleSample.luau`).

Rows marked "read" were checked on the page itself on 2026-12-18. The rest come from web search summaries: check them fully before this is used in an episode.

## What rests on a source (Historical context)
| Detail | Based on | Source |
| --- | --- | --- |
| Scarf wound round the head with a fringed end; short beard | The Lachish carvings (701 BC), which show people of Judah | [Biblical Archaeology Society, image details](https://library.biblicalarchaeology.org/images/bsbr050402600ljpg/), [Tyndale House](https://tyndale.cam.ac.uk/explore/articles/the-lachish-reliefs/) |
| Red and blue bands on cloth | Wool from Timna dyed with madder red and a plant blue, some with red and blue bands (late 11th to 10th century BC) | [Tel Aviv University](https://english.tau.ac.il/node/2142), [PLOS ONE study](https://pmc.ncbi.nlm.nih.gov/articles/PMC5489155) |
| Stone and mud brick walls | Iron Age houses in Israel | [Architecture of ancient Israel](https://en.wikipedia.org/wiki/Architecture_of_ancient_Israel), [Four-room house](https://en.wikipedia.org/wiki/Four-room_house) |
| Flat roof: beams, branches, then mud or plaster | Same | Same |
| Low wall around the roof | The "battlement" the law asks for on a new house | Deuteronomy 22:8 |

## The character maker's choices (Historical context)
| Choice | Based on | Source |
| --- | --- | --- |
| Woman: long plain dress, and a long shawl from the head down to the hem | How the Lachish carvings show the women of Judah | [Biblical Archaeology Society](https://library.biblicalarchaeology.org/images/bsbr050402600ljpg/), read |
| Man: wound scarf | One of the men in the same carvings | [Biblical Archaeology Society](https://library.biblicalarchaeology.org/images/bsbr050402600ljpg/), read |
| Man: short tunic, short beard, hanging ends on the scarf | Said of the same carvings in search summaries | **Not confirmed yet.** The [Tyndale House page](https://tyndale.cam.ac.uk/explore/articles/the-lachish-reliefs/) would not load on 2026-12-18 |
| Undyed, tan, brown and dark wool | Undyed wool was the most common cloth at Timna, and one piece had bands of natural black and orange-brown hair. The exact shades are ours | [Times of Israel](https://www.timesofisrael.com/where-solomon-mined-3000-year-old-fashion-collection-unearthed/), read |
| Red and pale red; blue and pale blue | Madder, and a plant blue (probably woad), found on wool at Timna, 13th to 10th centuries BC. The paler shades are ours | [PLOS ONE study](https://pmc.ncbi.nlm.nih.gov/articles/PMC5489155), [Tel Aviv University](https://english.tau.ac.il/node/2142), read |
| Yellow | Yellow cloth from Timna's Hathor Temple, 13th to 11th centuries BC. No dye is named | [PLOS ONE study](https://pmc.ncbi.nlm.nih.gov/articles/PMC5489155), read |

The carvings were made by Assyrians, so they show how Assyrian artists saw Judah. Purple is left out: it was found at Timna too ([study](https://pmc.ncbi.nlm.nih.gov/articles/PMC7842898)), but as a rare luxury.

## What is added (Creative reconstruction)
- The man himself, his face, greeting and colours.
- The short sleeves. One description of the carvings calls the men's shirts sleeveless.
- The length of the tunic, the leather belt, the sandals' straps, and the blue mantle over one shoulder.
- The house's size and front, the ladder, the window, the striped door hanging, the bench and the jar. Only the outside is made.
- The olive tree's exact shape.
- The character maker: the eight skin tones, the beardless man, the woven edge on the shawl, the girdle, and which colours go on which garment.
- The player's clothing: the same kind of tunic, scarf, belt and sandals as the villager, in the player's own colours. The knee length, colours and fit are ours.
- The well's ring of fieldstones, and the plainer olive trees.
- The tufts of dry grass, the small stones, and the villager's movements.
- The birdsong. The recording does not say which birds or country it is from.

## Not done yet
- The villager has no voice or walk.
- The sample villager and sample tree can be walked through. The house, the other trees, the well and the talking villager are solid.

## Tests
Step and dust (2026-12-18): 64/64 logic tests passed. Measured in play: the leg used to show up to 112 mm outside the long tunic at a walk and 136 mm at a run; now 0 mm at both. Dust came from running and landing on sand, and not from walking or from limestone. Not yet seen on screen.

Character maker (2026-12-18): 63/63 logic tests passed. Checked in play with real clicks: opening the first time, every row, turning, Done, C and the button, staying shut during a talk, the look lasting through a restart and a death, and being cast as someone and back.

Whole area and player clothing (2026-12-18): 60/60 logic tests passed. Checked in play: walking, running, jumping, staff, close-up view, coming back after death, talk, well, lifting a jar, and bumping into the villager, well and a tree.

Softer look (2026-12-18): 56/56 logic tests passed. The wave, the sound, and the fading signs, talk, message and help were checked in play. J's PC was fully busy with other programs: 31 frames per second with the new look and 37 with the old one, measured in turn. Still to measure on a quiet PC.

First version: 51/51 logic tests passed. Beside the sample in Studio on J's PC: 60 frames per second, slowest frame 28 ms. 23 outlines of Roblox's 31. No errors.
