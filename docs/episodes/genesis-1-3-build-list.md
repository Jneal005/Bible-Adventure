# Genesis 1–3 build list (for the Roblox builder)

What episodes 1–3 need in Studio, taken from the script (`content/episodes/ep01-03.json`) and the period guide
(`docs/research/genesis-period-guide.md`). All art is original, in the flat bright cartoon style J approved.
Labels: **S** = the text names it (Scripture, with ref), **H** = Historical context, **G** = Gameplay addition.
Nothing here adds an event to the story.

## 1. Places (one Roblox place, separate zones)
| Zone | Used in | Must have | Label |
| --- | --- | --- | --- |
| The deep | Ep1 s0–s2 | Endless dark water, then lit sea; cloud layer above with 3 openings | S Gen 1:2, 1:6-8 |
| New land | Ep1 s3–s6 | Coast, hills, one hilltop lookout for day 4, meadows, a whale bay | S Gen 1:9-10; G layout |
| Bare land | Ep2 s1 | Dry ground, no clouds, low mist rising | S Gen 2:5-6 |
| The garden | Ep2–3 | Fruit groves, the midst with the two trees, fig trees, hiding thickets, open lawn | S Gen 2:8-9, 3:7-8 |
| The river | Ep2 s4–s5 | One river, a split into four heads, stepping stones, 4 lookouts, 3 dry plant beds + movable stones for channels | S Gen 2:10-14; G puzzle |
| East gate | Ep3 s8 | Edge of the garden to the east; cherubims and turning flaming sword (bright light, not enemies, no approach) | S Gen 3:24 |
| Outside | Ep3 s8 | Dry stony field with thorns and thistles, sunset sky | S Gen 3:18, 3:23 |

## 2. Plants
- **Two trees in the midst** (S Gen 2:9): original designs, clearly different from each other, fruit not an apple. Tree of knowledge needs a press-E prompt that only shows the journal page.
- **Fig trees** (S Gen 3:7; H): low, many-branched, big hand-sized three-to-five-lobed leaves, leaf pickup prompt.
- **Garden fruit trees** (H): date palm, pomegranate, olive, grapevine, almond, carob. Eat-freely prompt (S Gen 2:16).
- **Seed journal plants** (S Gen 1:11-12): one grass, one seed-bearing herb, one fruit tree with an openable fallen fruit showing seeds.
- **Thorns and thistles** (S Gen 3:18; H): spiny shrubs and thistle clumps that the player clears.
- Reeds, willows and poplars on the river (H).

## 3. Creatures (all friendly, plant-eating, no attacks: S Gen 1:30)
- Sea: fish, dolphins, **great whales** (S Gen 1:21).
- Birds: a flock to follow; storks, cranes, doves, hoopoes, eagles, sparrows (H).
- Land, in the three named groups (S Gen 1:24-25): cattle (aurochs, wild sheep and goats), creeping things (lizards, tortoise, hedgehog), beasts (lion, leopard, gazelle, ibex, onager, fox, hare) (H).
- **Naming line-up** (G, Ep2 s6): 10–12 of the above walk up one at a time; each needs an idle and a "come and look" animation.
- **The serpent** (S Gen 3:1, 3:14): original design, mostly hidden in branches; one "goes on its belly into the dust" animation.

## 4. People
- **Adam** = the player. First-person in Ep2 and Ep3 until the aprons, then third person (G).
- **The woman / Eve**: shown far off or shoulders-up, framed by plants and long hair before Gen 3:7 (G). Needs: fig-leaf apron look (S Gen 3:7) and coat of skins look (S Gen 3:21).
- Adam's third-person model: apron look, then coat of skins look.
- **God is never modelled.** His speech uses the dialogue box with the speaker "God" (Ep1) or "The LORD God" (Ep2–3), plus warm light at the screen edge and wind.

## 5. Player tools and UI
- **Witness camera** (Ep1, Ep2 s1): free-fly, no body, no light, no actions besides look and journal (G).
- **Journal** (G): pages unlock with verse text from `Scripture/KJV` by ref; pages: days 1–7, seed sketches, rivers, "The one command", animal names, "A promise to remember".
- **Dialogue box** (G): shows one whole verse, speaker name, and reference. Adam's replies in Ep3 are one fixed choice.
- **Name entry** (G): type or pick a name; typed names must go through Roblox text filtering.
- **Rest prompt** (G, Ep1 s7): the only prompt on day 7.
- **Digging stick** and **stamina bar** (G, H for the tool): Ep3 s8 only.
- **Day/night cycle** control (G): Ep1 day 1 and day 4.
- No weapons, no health bar, no combat in any of these episodes.

## 6. Sound (G, from the period guide)
Deep water drone; waves; wind; birdsong that builds day by day; whale calls; river; insects; evening wind through trees for Gen 3:8; one breath (Gen 2:7); dry wind and digging scrape outside the garden. Music: quiet and simple. All sounds need a free licence or original recording, logged in `ASSET_LICENSES.md`.

## 7. Suggested build order
1. Dialogue box + journal reading verses by ref (this unlocks testing every scene with placeholder art).
2. The garden + river zones (Ep2, the biggest playable space).
3. Ep3 scene flow (locked view, aprons, hide-and-come-out, east gate, tilling).
4. Ep1 witness camera and the changing world, day by day.
5. Creatures and sound pass.
