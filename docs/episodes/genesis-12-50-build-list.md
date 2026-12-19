# Episodes 7–14 build list (for the Roblox builder)

What episodes 7–14 (Abraham to Joseph) need in Studio, from `content/episodes/ep07-14.json` and the period guide
(`docs/research/genesis-period-guide.md`, Part 2). All art original, flat bright cartoon style.
Labels: **S** = the text names it (with ref), **H** = Historical context, **C** = Creative reconstruction, **G** = Gameplay addition.

**New system this batch: scripture range beats.** Many beats now carry `refs` (a passage) instead of `ref`. The generated
Luau gives every such beat a `verses` list; the dialogue box steps through it one verse at a time with the same speaker.
**First combat:** episode 8 only (Gen 14:15). Non-gory: enemies are knocked down or flee; offer a stealth route.

## Reusable kit (build once, use in most episodes)
| Kit | Used in | Notes | Label |
| --- | --- | --- | --- |
| Tent camp | 7, 8, 9, 11, 12, 13 | Black goat-hair tents (poles, guy ropes, roll-up side curtains, inner curtain), fire pit, fold of thorn branches, well with stone rim | H |
| Flock AI | 7, 9, 11, 12, 13 | Sheep and goats that follow, stray, drink, get counted into a fold; colours include speckled/spotted/brown for ep12 | G, S Gen 30:32 |
| Caravan | 7, 10, 12, 13 | Donkeys and camels on a string; kneel to load; water and shade needs | S Gen 12:16, 24:10, H |
| Travel map | 7, 9, 10, 11, 12 | Open map with day/night, water points, river fords; no real-world route drawn | G |
| Altar of fieldstones | 7, 8, 12 | Built by the named figure, never by the player alone; smoke from far only | S Gen 12:7, 13:18, 22:9 |
| Night sky | 8, 13 | Dense starfield, star counter that gives up | S Gen 15:5, G |
| Named-figure switch | 8 (Lot), 11 (Jacob), 13 (Joseph) | Title card, new character, KJV-only lines | G |
| Range-beat dialogue | all | Step through `verses`; show reference each time | G |
| Cutaway | 14 | Short no-control scenes in Canaan | G |
| Egyptian town | 13, 14 | White-plastered mud brick, painted columns, gardens with pools and palms, granaries, Nile | H |

## Per episode
### 7. Get thee out (Gen 12:1-9; 13)
- Haran camp, break-camp task (tent down, load donkeys), caravan journey, river ford, Shechem oak area, altar, hill east of Beth-el, crowded well (no fighting), hilltop view of the green Jordan plain, Mamre with great trees. **Player:** added young herder.

### 8. Stars and strangers (Gen 14:12-16; 15:1-6; 17:1-8; 18; 19:1-3, 12-29)
- Night raid map: raiders' camp with wagons, captives, cover and shadows; staff, sling, short bronze blade; enemies knock-down/flee (S Gen 14:15, G).
- Mamre tent door, tree for guests, meal tasks with timer (water, fine meal to Sarah, butter, milk). Three hooded travellers, never close-up (S Gen 18:2, G).
- Hill overlooking the plain; plea counter 50→10 (S Gen 18:24-32).
- Sodom gate at evening, Lot's house; dawn escape chase; no-look-back camera rule; red glow behind; pillar of salt on the path; Zoar (small town) (S Gen 19, G). Gen 19:4-11 and 19:30-38 are left out.
- **Player:** added servant; Lot during the escape.

### 9. The mountain of the LORD (Gen 21:1-7; 22:1-19)
- Birth feast in camp; Isaac growing up (C). Three-day journey with a donkey and split wood; waiting place below the mountain; distant view of two figures climbing; smoke on the summit; ram in a thicket shown only as text (S Gen 22, G). Nothing of the binding shown. **Player:** one of the two young men.

### 10. Water for the camels (Gen 24)
- Ten camels with gifts, desert journey, well outside the city of Nahor at evening with women drawing water; Rebekah's pitcher trips with a counter (player only watches); Laban's house and yard; return journey; Isaac in a field at evening; Sarah's tent (S Gen 24). **Player:** added camel driver.

### 11. The ladder (Gen 25:27-34; 27:1-45; 28:10-22)
- Isaac's camp at Beer-sheba, lentil pottage pot, far pasture; tense-camp state. Stony hilltop at night, stone pillow; dream: huge ladder, angels as tall light shapes going up and down, bright light above (no figure); dawn pillar with oil (S Gen 28, G). **Player:** added shepherd boy, then Jacob.

### 12. Wrestling until dawn (Gen 29:1-30; 30:25-43; 31; 32; 33:1-17)
- Well in the field near Haran with a great stone; three waiting flocks; Laban's house; wedding feast; work seasons (lambing, shearing, night watch with sling and torch).
- Speckled-flock sorting; leaving camp quietly; river crossing; Mount Gilead camp; stone heap and pillar (Galeed/Mizpah).
- Splitting into two bands; droves for Esau with spaces between; brook Jabbok ford at night; two dark shapes across the water; limping Jacob at sunrise; Esau's 400 men arriving; Succoth booths (S Gen 32-33, G). **Player:** added shepherd of Haran.

### 13. The coat and the pit (Gen 37; 39; 40)
- Coat of many colours (S Gen 37:3: show exactly that, no extra detail). Two dream vignettes: bowing sheaves; sun, moon and eleven stars. Fields of Shechem, wandering, Dothan; dry pit with sky circle; Midianite/Ishmeelite caravan.
- Potiphar's house: storerooms, garden, servants; promotion loop; flee button; prison with cells, keys, lamps; butler's vine dream and baker's basket dream vignettes. **Player:** Joseph.

### 14. Bread for the world (Gen 41-45; 46:1-7, 28-34; 47:1-12; 50:15-21)
- Pharaoh's court, two dream vignettes (cattle by the river, ears on a stalk), chariot procession with "Bow the knee".
- Granaries in the style of the Meketre model: walled yard, storage rooms, sack carriers, measurers, scribes with papyrus and writing boards (H). Tally tablets; plenty loop; famine queues and rationing.
- Joseph's house: three dining tables, seating-by-age puzzle; silver cup; sack search on the road (eldest to youngest); door you wait outside; Pharaoh's wagons; Goshen pastures. **Player:** added scribe-clerk.

## Sound
Tent camp (flocks, bells, fires, querns), caravan (camel groans, donkey brays, wind), night raid (whispers, clatter, shouts, no screams), Sodom escape (rumble behind, no screams), dream ambience, Egyptian court (sistrum and harp, crowd), granary (sacks, scribes' reed pens, counting), weeping behind a door.

## Suggested build order
1. Range-beat dialogue + named-figure switch + cutaway (unlocks every episode with placeholder art).
2. Tent camp + flock AI + caravan kit, then episodes 7, 9, 10, 11 (they mostly reuse the kit).
3. Episode 12 (biggest herding episode).
4. Egyptian town kit, then episodes 13 and 14.
5. Episode 8 last: it needs the first combat and the escape chase.
