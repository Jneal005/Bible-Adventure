# Testing report

## 2026-12-21, episode 23 white screen

- Replayed episode 23 start to finish by script on the current code: it reached the end (97 verses, 16 goals, 253 of 253 steps, about 11 minutes). One person was lost on a path in scene 2 and found their way.
- The white screen came back only when I jumped to the move into scene 5. It stayed white everywhere, even in episode 1, until Studio was restarted. The cause: Studio's window was minimized. A minimized Studio draws the 3D world as plain white (the same thing was noted on day one, further down). With the window showing, the move into scene 5 is dark for about 5 seconds and then the road shows; the same for the night in scene 4 (about 6 seconds).
- So it is not a fault in the game; nothing changed. The one white frame in the full run was the travel cover (the cream sheet) for under a second, as it should be.
- Two "StoryMood" colour effects were seen while testing. That comes from my test tool loading the scripts a second time, not from the game: the place has one copy.
- All 20 test groups were run on the current code (with episodes 23 to 27 and 15 in). 19 passed. The land test found three lands whose ground went outside what is drawn: the city hill at Gibeon (about 21 m) and the ridge at Shechem (about 20 m) were taller than their 13 m allowance, so their tops would have been cut flat; and the sea in the Wilds (Job) went 8 m deep where only about 4.5 m is drawn. I raised the allowance for Gibeon and Shechem to 20 blocks and the Wilds to 26, and made the Wilds sea floor stop at 3.8 m. The land test then passed: 20 of 20 groups pass.
- Episodes 24 and 25 played start to finish by script: both reached the end (ep 24: 96 verses, 9 goals, 257 of 257 steps, about 8 minutes; ep 25: 55 verses, 6 goals, 222 of 222 steps, about 6.5 minutes). No script errors, no blank screens; the angel in the road is not shown. Frame rate 29-39 on this laptop.
- Episodes 26 and 27 played start to finish by script (ep 26: 98 verses, 10 goals, 332 of 332 steps, about 12 minutes; ep 27: 58 verses, 10 goals, 256 of 256 steps, about 10 minutes). Found and fixed on the way:
  - The first try at ep 26 had no people: the script that builds people and animals ran out of time on the busy test server and stopped. It now builds them in short turns (also for the live game).
  - "Gather ears of barley" (ep 26) and "Fill a water skin at the spring" (ep 27) could never be ticked: taking something up never counted as done, and the barley gave its sheaf at the first stroke, then said "Your arms are full already". Taking now counts, and gathering takes its strokes first. The same fault was in two goals of Job (uzbread, uzjar). A land test checks it now. The live game has no such goal.
  - At the start of the last scene of ep 27, the move home was skipped because another move was still going, so the player was left 800 m away. A second move now waits for the first (also for the live game).
- Studio closed itself at 22:39 while a test was starting (its log says it crashed; the PC was low on memory). The live fixes put into J's open Studio were in it.
- Dying during a move (live game fix): I started a move to Gibeon and killed the player 0.2 s in. Before the fix they came back in the village; now they came back at Gibeon, free to move, with the cover lifted. Put into J's open Studio; the place matches the live tree (146 scripts).

## 2026-12-21, bug hunt in the live game (Genesis 1-3 and the village)

| Check | Result |
| --- | --- |
| 13 automatic check groups on the live version (story, eden, goals, save, keys, interaction, dialogue, items, carry, scripture, water, layout, motion) | All pass (the story group's "13 parts" count only fits the full build) |
| Automatic player through Genesis 1, 2 and 3 | All finished, no script errors. It cannot fly, eat fruit or hide, so those goals were checked by reading the code instead |
| Code read for dead ends (every goal against what sends it) | No goal that can never be done; 7 problems found, 5 fixed (see CHANGELOG), 2 in KNOWN_ISSUES |
| Day 3: "Grass" shown over the grass after 20 s | Passed |
| Field message on a controller: "Hold X to work" | Passed |
| A slip of mine broke the story window in the test copy; the test caught it, fixed, every changed file parsed | Passed |
| Open place equals the fixed version | Passed |

## 2026-12-21, fix for the live game (jars, second day)

Run by Claude in a throwaway play session in J's Studio, on the published version with only the fix added, with the controller layout.

| Test | Result |
| --- | --- |
| Open place before the fix equals the published version (146 scripts) | Passed |
| New player: last jar placed, the "Begin" window opens with Begin chosen | Passed |
| Begin starts Genesis 1 (scene s0_beginning) | Passed |
| Coming back with the first tasks done: the window opens again | Passed (2026-12-19) |
| "Not yet": corner goal and the sign over the stone point to the story; the stone starts it | Passed (2026-12-19) |
| End of Genesis 3 offers: walk in the garden, hear again, stay | Passed (2026-12-19) |
| Second day: hint "Hold A to rise up through the clouds" after 20 s | Passed |
| Holding rise lifts through the clouds; the goal completes and day 3 begins | Passed (rise held through a test-only switch; real A presses cannot be sent in Studio) |
| Open place after the fix equals the fixed version | Passed |
| Not tested: real controller buttons (J to try on Xbox after publishing) | Untested |

## 2026-12-18, Phase 2 on Roblox

Run by Claude in Studio on J's PC with simulated key presses.

### Slice 1: look at and use things
| Test | Result |
| --- | --- |
| Interaction tests (data valid, line order, cooldown, bad data caught, no typed scripture) | 5/5 passed |
| Layout tests | 9/9 passed |
| Prompt appears near the well and an olive tree, not at spawn, and goes when you walk away | Passed |
| E shows the first line, then the second, which then repeats | Passed |
| Message hides by itself after 5 seconds | Passed |
| Prompt and progress still work after a respawn | Passed |
| Studio output | No errors or warnings |

Not performed: touch, mouse click and gamepad on the prompt; more than one player.

### Slice 2: talk to a villager
| Test | Result |
| --- | --- |
| Dialogue tests (branching, refused choices, scripture only by reference, bad data caught) | 6/6 passed |
| Interaction tests, layout tests | 5/5 and 9/9 passed |
| E starts the talk; number keys and a mouse click answer; a goodbye ends it | Passed |
| Prompts hide during a talk and come back after | Passed |
| Invalid choices sent straight to the server are ignored | Passed |
| Walking away or respawning ends the talk | Passed |
| The player cannot walk through the villager; the well still works | Passed |
| Studio output | No errors or warnings |

### Look of slices 1 and 2
Studio was minimized during the first tests, so the 3D view came out blank white (also in Edit mode with none of our code running). Checked again with the window open:
- Help panel covered the villager on a small window: **fixed**. It now shrinks to fit and folds away after 15 seconds.
- Villager looked like a barrel: **fixed** with a slimmer robe, sleeves and hands.
- The floating "E" sign was missing from screenshots. Seen on the real screen: it was there (the screenshot tool does not capture that kind of sign) but sat too low, over the player. **Fixed**: it is now drawn above the person or thing, and shows in screenshots.

### Slice 3: goals on screen
| Test | Result |
| --- | --- |
| Goal tests (every goal reachable, ticked once in any order, all done, bad data caught) | 4/4 passed |
| Dialogue, interaction and layout tests | 6/6, 5/5 and 9/9 passed |
| Goals show at the start; talking, the well and an olive tree tick them off; "all done" appears | Passed |
| H folds and opens the help | Passed |
| Studio output | No errors or warnings |

### Slice 4: items and checkpoints
| Test | Result |
| --- | --- |
| Item and checkpoint tests | 5/5 passed |
| Dialogue, goal, interaction and layout tests | 7/7, 4/4, 5/5 and 10/10 passed |
| "E" sign sits above the villager and the well; works by key and by mouse click | Passed |
| Drawing water gives one skin of water, also when drawn twice | Passed |
| The "I have brought you water" answer only shows when carrying it; giving it removes it and ticks the goal | Passed |
| Repeated false choices sent to the server change nothing | Passed |
| Coming back: at the start with no checkpoint, then by the well, then on the platform, also after falling out of the world | Passed |
| The camera faces the right way each time | Passed |
| Outlines in the game | 23, within the budget of 31 |
| Studio output | No errors or warnings |

### Slice 5: saving (test version)
| Test | Result |
| --- | --- |
| Save tests: same progress back, new player, failed load, damaged or newer save, impossible values, failed save | 7/7 passed |
| All other logic tests | 31/31 passed |
| In the game: the session is closed and loaded again (as when leaving and coming back); goals, uses, water and checkpoint are the same, on the server and on screen | Passed |
| After coming back: the water can still be given, and a fall returns to the saved checkpoint | Passed |
| Studio output | No errors or warnings |

**Lasting saves (Roblox DataStores), in the published private game:**

| Test | Result |
| --- | --- |
| Play, stop the game fully, start it again: goals and checkpoint come back, and the player starts at the checkpoint | Passed |
| Progress made after the last checkpoint is kept too (saved as the game closed) | Passed |
| What Roblox stored matches what was done | Passed |
| With data access refused: the game still plays, tries three times, and warns that nothing will be saved | Passed |
| Studio output | No errors or warnings with access on |

These runs were in Studio, which uses its own test saves. Removing that test save was refused by Roblox ("Access forbidden"), so Studio runs continue from it.

Not tested: playing from the Roblox app, the 60-second autosave, and leaving while others stay. In an unpublished place saves are only kept in memory, so they are gone when a test stops.

### Slice 6: carrying jars, and the first puzzle
| Test | Result |
| --- | --- |
| Carrying and puzzle tests | 6/6 passed |
| All other logic tests | 40/40 passed |
| Lift a jar; it moves with the player | Passed |
| Wrong stone and right stone each give their own message | Passed |
| Lifting with full arms swaps the two jars | Passed |
| Falling out of the world, or dying, while carrying puts the jar back | Passed |
| All three right: message shown and goal ticked | Passed |
| Outlines in the game | 25, within the budget of 31 |
| Studio output | No errors or warnings |

Not tested: two players sharing the jars, and leaving the game while carrying one.

### Slice 7: equipment, and a last check of Phase 2
| Test | Result |
| --- | --- |
| All logic tests | 50/50 passed |
| The villager offers the staff once, and not to someone who has it | Passed |
| R holds it and puts it away; does nothing without a staff | Passed |
| Lifting a jar puts the staff away; setting the jar down brings it back | Passed |
| Still in hand after dying, and after a full stop and restart | Passed |
| Checked again: stairs, ramp, low ledge, north wall with jumps, walking and running speed | Passed |
| Studio output | No errors or warnings |

One test run froze while starting, during a network problem on the PC, and Studio had to be restarted. It has not happened again.

## 2026-12-18, Roblox pilot of Phase 1 (`roblox/`)

Run by Claude in Roblox Studio on J's Windows 10 PC through the Studio MCP connection, with simulated key presses and the character's position recorded every frame. Sizes in studs (1 stud = 0.28 m).

### Performed
| Test | Result |
| --- | --- |
| Studio connection: build, play, read output, take screenshots | Passed |
| Scripts in Studio match the repo files | Passed |
| Layout tests, run inside Studio (`luau` is not installed on this PC) | 9/9 passed |
| Walk with W (11.4 studs/s), and A, S, D directions | Passed |
| Hold Shift to run (23.2 studs/s), back to walking on release | Passed |
| Jump on the spot and land | Passed |
| Jump onto each of the 3 ledges | Passed |
| Climb the stairs; walk up the ramp onto the platform | Passed |
| Help panel shows; H hides and shows it | Passed |
| Boundary walls: run and jump at all 4 sides | **Failed first** (escaped over 3 of 4), passed after the fix |
| Boundary corner: run and jump into one corner | Passed (checked after the wall fix) |
| Start view faces the course, on first spawn and after respawn | **Failed first**, passed after the fix |
| Outlines visible on objects against the ground | **Failed first**, passed after the fix (20 Highlights) |
| Shift held through a respawn; one of two Shift keys released | **Failed first** (dropped to a walk), passed after the fix |
| Zoom out stops at 14 m, like the browser build | **Failed first** (no useful limit), passed after the fix |
| Arrow keys: up and down move, left and right turn the camera | Works; the help panel wrongly said all four move, now corrected |
| Frame rate in Studio on J's PC, 4-second sample | 60 fps average, worst frame 25 ms |
| Studio output during the playtests | No errors or warnings |

After the outline change, ledges, stairs, ramp, walls and layout tests were run again. After the later Shift and zoom fixes, running, respawn, zoom and layout tests were run again, but not the obstacles.

### Not performed (pending)
- J's own playtest: does Roblox feel right?
- Right-drag camera: the simulated mouse sends no movement, so this needs a person.
- Switching to another window while holding Shift (written to stop the run, not tested).
- Phones, gamepads, and more than one player.
- Running the published game; nothing has been published.

## 2026-12-17, Phase 1 (branch `phase-1-foundation`)

### Performed
| Test | Tool | Result |
| --- | --- | --- |
| Type check (strict) | `tsc --noEmit` | Passed |
| Movement maths: direction, run speed, jump height, gravity, turning, frame clamp | Vitest, 14 tests | Passed |
| Key bindings: WASD/arrows, opposing keys, remapping | Vitest, 4 tests | Passed |
| Production build | Vite | Passed (bundle 7.3 MB, 1.6 MB gzipped) |
| Game loads, player stands on the ground, no console errors | Playwright, headless Chrome, software WebGL | Passed |
| W moves forward; Shift runs faster | Playwright | Passed |
| Space jumps and player lands | Playwright | Passed |
| Boundary wall stops the player | Playwright (fixed-time simulation) | Passed |
| Walk up the ramp onto the platform | Playwright (fixed-time simulation) | Passed |
| Climb the stairs | Playwright (fixed-time simulation) | Passed |
| H hides and shows the help | Playwright | Passed |
| Visual check of a screenshot (lighting, shadows, placeholder character) | Manual review of test screenshot | Looked correct |

Browser tests: 8/8 passed locally. The first CI run failed 4 tests because the slower CI machine rendered fewer frames, so timed key holds covered less ground. Fix: movement tests now run the game's own update for a fixed amount of game time (`window.__game.simulate`). This also exposed and fixed two real bugs: sideways movement drifted when the camera had not re-rendered, and a second move in one frame ignored walls.

### Not performed (pending)
- Play on J's computer with a real graphics card; frame rate on real hardware.
- The private Claude playtest page with 3D: my check of that page could not show WebGL, so whether 3D runs there is unconfirmed.
- Mouse-drag camera orbit and wheel zoom (built in, not covered by automated tests).
- Firefox and Safari.
- Accessibility review (Phase 8).

## 2026-12-19, Episode 4: Two brothers (Genesis 4:1-16)

Played by Claude in Studio on J's PC, in a play session that was thrown away afterwards. J's place and the published game were not changed.

| Test | Result |
| --- | --- |
| Lands, people and hand-work tests (new) | 10/10 passed |
| Story tests, with episode 4 staged | 19/19 passed |
| All six scenes, from GEN 4:1 to the reflection, every verse in order | Passed |
| The flock follows; pasture, spring, stray lamb, fold, choosing a first-born lamb, the open place | Passed |
| GEN 4:9 stops before Cain's answer and offers only his own words | Passed |
| Barley withers when touched; travel to the plain and the walk east | Passed |

By script, not by hand: the long walks, and breaking the hard ground (its "hold E" was not pressed). After this playthrough the far view of GEN 4:8, the fold, the shape at the door and the withered field were changed; those changes pass the tests but have not been seen. Not done: listening to the sounds, two players, touch, gamepad.

## 2026-12-19, Episode 6: The tower (Genesis 11:1-9)

Played by Claude in Studio on J's PC, in a play session that was thrown away afterwards.

| Test | Result |
| --- | --- |
| Lands, people and hand-work tests | 10/10 passed |
| Story tests, with episode 6 staged | 19/19 passed |
| All six scenes, from GEN 11:1 to the reflection, every verse in order | Passed |
| Brick yard: clay, water, straw, mould, kiln, fire, brick test and slime, with real key presses | Passed |
| The ramp, the ladder, the scaffold down and the last walk to the ridge, on foot | Passed |
| Speech turns to shapes; the family still speaks plainly; family and goats follow | Passed |
| Finishing the reflection returns the player to the test area with their own clothes and things | Passed |

The first climb to the top level failed: the ledges were too easy to slip under. They are now solid blocks. That climb, the new standing place for GEN 11:5-7, and the families setting out in GEN 11:8 were changed after this playthrough and have not been seen yet. Between work spots I moved by script. Not done: listening to the sounds, two players, touch, gamepad.

## 2026-12-19, Episode 5: The ark (Genesis 6:5-9:17)

Played by Claude in Studio on J's PC, in play sessions that were thrown away afterwards. J's place and the published game were not changed.

| Test | Result |
| --- | --- |
| All 17 logic test files | All passed |
| All nine scenes, from GEN 6:5 to the reflection, verses in order | Passed |
| Measuring, beams, pegs, pitch, door, stores (real keys; some walks moved by script) | Passed |
| All ten kinds led in, seven or two of each; the ark filling | Passed, about 29 frames a second with all the animals |
| The door shuts itself; the daily round on all three decks; ramps walked | Passed |
| Raven, dove, olive leaf in her mouth, dove gone | Passed after fixes |
| Covering removed, animals led out, altar, bow in the cloud, sitting with the family | Passed after fixes |
| Ending leads to episode 6 by one key; leaving and coming back keeps the place | Passed |

Found and fixed while playing: five scenes stayed dark; the player was left on another deck between scenes; the family stayed behind in the ark; the raven took the dove's place; stepped mountains; lamps far too orange; work places set on stall walls; birds flying with folded wings.

Changed after it was last seen: the dove being sent out a second time (GEN 8:10) and the new places of the pitch jar, leak, water and sheep. Not done: listening to the sounds, two players, touch, gamepad, phones.

## 2026-12-19, Episodes 4 and 6 looked at again

| Test | Result |
| --- | --- |
| All 17 logic test files, after the last change | All passed |
| Far view of GEN 4:8: two small figures far off, then black and silence | Passed after a fix: the view was turned before the player had arrived, so the shelter hid them |
| Darkness at the door (GEN 4:7) | Passed after a fix: Cain stood in front of it |
| Withered field (GEN 4:12) | Passed |
| Standing on the ledge at GEN 11:7; strange speech; families leaving; leading the family away | Passed |

Still not seen: the fold with the flock settled in it, the last climb of the tower. `GenesisReview.rbxlx` (a local copy for J, not in git) was written but not opened.

## 2026-12-19, Speed, sound and controls for episodes 1 to 6

**Speed**, in Studio on J's PC (2-core i5-6300U, Intel HD 520), editor, server and player all on one machine, processor busy:

| Scene | Before | After |
| --- | --- | --- |
| Yard | 44 fps | 53 fps |
| Ark valley, all animals (about 1,440 parts) | 29 fps | 39 fps |
| Garden (about 4,300 parts) | 29 fps | 37 fps |
| Looking at nothing but sky | 59 fps | not measured again |

60 everywhere is not reached. Even an empty sky gives 59 here, so a published game on its own should do better, but that has **not** been measured.

**Sound.** All 30 recordings load and play. Loudness was measured across each whole recording and evened out; volumes were read back in three scenes. **Nobody has listened to them yet.**

**Controls**, with Studio's device simulator:

| Test | Result |
| --- | --- |
| iPhone 7 (667 x 375): walk stick, Run on and off, Journal open and shut, story buttons, character maker, staying still in it | Passed |
| iPhone 7, Genesis 1: fly with the stick, rise, sink, look round | Passed after two fixes |
| Xbox layout (1920 x 1080): labels, first choice selected, X goes on, Y journal, B shuts, D-pad look, help and hold, L2 runs | Passed |
| Keyboard still works: W, Shift, E | Passed |

**Not tested:** a real phone, tablet or gamepad; tapping signs over things; the sticks of a gamepad; writing notes on a phone; naming the animals by touch.
All 18 logic test files pass, including a new one for keys.

## 2026-12-19, Episode 7 (Genesis 12:1-13:18)

Played from beginning to end in Studio on J's PC with real keys. Long walks were shortened by script.

| Test | Result |
| --- | --- |
| Scene 1: strike the tent, roll it, load the donkeys, call the three parts of the flock | Passed after moving two signs nearer the tent's open side |
| Scene 2: strays, river, ford, first camp, stones, the altar, the camp by Beth-el | Passed after changing the ground (tall grass hid everything) and where people stand after a journey |
| Scene 3: wait your turn at the well, calm the animals, push in, draw water, Abram and Lot on the height, Lot goes | Passed |
| Scene 4: walk the land in four directions, the map fills, Mamre, the fire at night, reflection | Passed |
| All 18 logic test files; 903 verses against the KJV text | Passed |

**Not tested:** what happens on screen after pushing in (the rule is tested), the start place on the height after it was moved nearer the edge, sounds by ear, phone and gamepad in this episode, two players, a real gamepad or phone.

## 2026-12-19, Episode 9 (Genesis 21:1-7, 22:1-19)

Played from beginning to end in Studio on J's PC with real keys. Long walks were shortened by script.

| Test | Result |
| --- | --- |
| Scene 1: the feast, the lamb, water with Isaac | Passed; the lamb was then moved outside the fold, where it can be seen |
| Scene 2: the night, loading, three days with two camps, stones on the path | Passed |
| Scene 3: waiting, two figures climbing, verses over the mountain, smoke | Passed after moving two signs that lay on each other |
| Scene 4: the return, the way home, reflection | Passed |
| All 18 logic test files; 903 verses against the KJV text | Passed |

**Not tested:** Abraham and Isaac walking up to their places at GEN 22:5 after the last fix; the lamb's new place; sounds by ear; phone, gamepad; two players.

## 2026-12-19, Episode 10 (Genesis 24)

Played from beginning to end in Studio on J's PC with real keys. Long walks were shortened by script.

| Test | Result |
| --- | --- |
| Scene 1: four camels kneel, four loads tied on | Passed after moving the signs to the camels' heads |
| Scene 2: desert by day and night, kneeling at the well, Rebekah's ten trips | Passed; a ridge now hides the city until you arrive |
| Scene 3: Laban comes, the yard, the errand, the gifts, the morning | Passed after moving two signs and the morning's starting place |
| Scene 4: the way back, Isaac in the field, the tent, reflection | Passed |
| All 18 logic test files; 903 verses against the KJV text | Passed |

**Not tested:** Rebekah's new place in the field and the softer light at the tent (changed after playing); sounds by ear; phone, gamepad; two players.

## 2026-12-19, Episode 11 (Genesis 25, 27, 28)

Played from beginning to end in Studio on J's PC with real keys, in parts. Some walks were shortened by script.

| Test | Result |
| --- | --- |
| Scene 1: flock in, trough, firewood, the pottage | Passed |
| Scene 2: the blessing, the far pasture, the quiet camp, Jacob leaves | Passed after moving a herdsman who stood in front of Jacob |
| Scene 3: spring, stone piles, hilltop at sunset, stone pillow | Passed |
| Scene 4: ladder, angels, waking, pillar, oil, reflection | Passed after the ladder was leaned further back, so that Jacob does not hide it |
| All 18 logic test files; 903 verses against the KJV text | Passed |

**Not tested:** the turn of the view at the start of the far pasture (changed after playing); sounds by ear; phone, gamepad; two players.

## 2026-12-19, Episode 12 (Genesis 29:1-33:17)

Played from beginning to end in Studio on J's PC with real keys, in parts. Some walks were shortened by script, and the goals that were wrong were played again after the correction unless noted below.

| Test | Result |
| --- | --- |
| Scene 1: the well, the great stone, the trough | Passed |
| Scene 2: lamb, shearing, wolves, the feast, the morning | Passed |
| Scene 3: four newborn, Jacob's fold, the rods | Passed |
| Scene 4: leaving, the river, Laban, the heap | Passed after the heap was made easier to reach, a son was moved off the stones, and the wives were set on camels (GEN 31:17) |
| Scene 5: two bands, five droves | Passed. Afterwards the order of the band goals was fixed (they could be ticked too early) and the bands now stay apart |
| Scene 6: the ford by night, the far fire, the wrestling, the limp | Passed; the two shapes were brought nearer |
| Scene 7: Esau, seven bows, the booths, reflection | Passed; the player now stands close enough to see the bowing. About 40 frames a second with all 400 men |
| All 18 logic test files; 903 verses against the KJV text | Passed |

**Not tested:** the corrected goals for leading each band, the turn of the view as the asses cross, and the longer reach of the far fire (all changed after playing); sounds by ear; phone, gamepad; two players.

## 2026-12-19, Episode 13 (Genesis 37, 39, 40)

Played from beginning to end in Studio on J's PC with real keys, in parts. Some walks were shortened by script.

| Test | Result |
| --- | --- |
| Scene 1: bread, flock, the two dreams | Passed after the sheaves, sun, moon and stars were made to appear (a missing entry; a new test now guards it) |
| Scene 2: the tracks, the certain man | Passed |
| Scene 3: Dothan, the pit, the rope, the caravan | Passed after the pit wall was rebuilt and the brothers moved to where they can be seen |
| Scene 4: water, storehouses, the house and field, the flight, the accusation | Passed after the light was softened and moved into view |
| Scene 5: the ward, the keys, both dreams, the third day, the last days, reflection | Passed after the vine was hidden from the baker's dream |
| All 18 logic test files; 903 verses against the KJV text | Passed |

**Not tested:** sounds by ear; phone, gamepad; two players.

## 2026-12-19, Episode 14 (Genesis 41-47, 50)

Played from beginning to end in Studio on J's PC with real keys, in parts. Some walks were shortened by script.

| Test | Result |
| --- | --- |
| Scene 1: Pharaoh's hall, both dreams, the chariots | Passed after the scribes' desks were moved out of the view of the throne and the meadow was made greener |
| Scene 2: the first, fourth and seventh years, the famine, the open storehouses | Passed after a gap between the stair and the roof was closed |
| Scene 3: the brothers bow, the sacks, the money, the inn, Jacob's camp | Passed after the storeroom doors were kept open from one scene to the next |
| Scene 4: water, provender, three tables, seating by age (and trying one out of order) | Passed after the asses and the player's place were moved |
| Scene 5: the cup, the road, the search from eldest to youngest, Judah's words | Passed |
| Scene 6: the shut door, "I am Joseph", wagons, changes of raiment, Jacob hears | Passed after the player's place was moved nearer, and wrong lines in Pharaoh's house were replaced |
| Scene 7: Beer-sheba, the meeting in Goshen, Pharaoh, bread by families, the ledger | Passed after the view was allowed to turn while a verse is open |
| Scene 8: "God meant it unto good", reflection | Passed |
| All 18 logic test files; 903 verses against the KJV text | Passed |

The new turning view was also looked at in one scene each of episodes 9, 12 and 13, and was right there.

**Not tested:** the turning view in the other scenes of episodes 1-13; feet on the floors of episode 13's house; sounds by ear; phone, gamepad; two players.

## 2026-12-19, Xbox and TV

In Studio on J's PC, with the device simulator set to Xbox One (1920 x 1080, ten-foot screen). "Controller" means Studio's virtual Xbox controller, which sends real gamepad input.

| Test | How | Result |
| --- | --- | --- |
| The game changes to Xbox buttons when a controller joins | Controller | Passed |
| Character maker: open, move between rows, choose, B to close | Controller | Passed; it could skip the beard row, now fixed (links checked by script) |
| Journal: open, move through the notes, scroll, A opens a note box | Controller | Passed |
| Talk to the villager: X, D-pad and left stick choose, A answers, B leaves | Controller | Passed |
| Walk with the left stick, look with the right stick | Controller | Passed |
| Staff in hand and away with D-pad right | Controller | Passed |
| Story window: A or X goes on | Script; the button is chosen and shows X | Passed |
| Naming: ready names, or a typed name with its own button | Script | Passed |
| Hold sign: "Hold" and the line filling up | Script | Passed |
| PC view: sizes, keys, maker, story | Script | Passed |
| The Genesis 1-3 update in the place itself: yard, Genesis 1:9, no errors | Script | Passed |
| All 18 test files | Script | Passed (903 verses, 14 episodes) |

**Not tested:** a real Xbox or a real controller; the console's on-screen keyboard; rising and sinking in Genesis 1 with the controller; the buzz; the ark's strength bar and map on a TV; the phone view after these changes; PlayStation controllers; a whole episode from start to end with only a controller.

## 2026-12-19, Episode 8 "Stars and strangers" on Roblox

Run by Claude in J's open Studio. The code was put into a running play session only; the place itself was not changed.

| Test | How | Result |
| --- | --- | --- |
| Raid rules: reach the rock unseen at 4 levels; running upright is seen; reach the captives without a fight; drive off all four guards; a stone draws a watchman; everyone runs at the end | 8 pure tests | Passed |
| Make ready, choose a level, arrive above the camp | Played | Passed |
| Being noticed, the bar filling, being seen and pulled back | Played | Passed, after fixing watchmen who stopped walking |
| The fight: four guards driven off, none shown hurt | Played by a script | Passed |
| Standing still and being beaten: pulled back, courage full again | Played by a script | Passed |
| Freeing the three groups, dawn, GEN 14:16 | Played | Passed |
| Stars, new name, meal, Sarah, the plea with its numbers | Played | Passed, after fixing stars that stood in a line and a herdman behind a tree |
| Lot: gate, meal, sons in law, morning, answers in GEN 19:18-20 | Played | Passed, after fixing a verse that did not open |
| Looking back on the plain: dark, the verse, turned forward | Played | Passed |
| Zoar, fire, pillar, smoke, reflection | Played | Passed, after redrawing the smoke |
| Every verse in the game against content/scripture/kjv/GEN.json | Script | 903 the same, 0 different |
| All 19 test files | Script | Passed |

**Not tested:** the raid with real keys, mouse, controller or touch; sound; two players; a phone; Xbox; the whole episode from start to end in one sitting; how hard the fight feels to a person.

## 2026-12-19, Episode 16 "Bricks without straw" on Roblox

| Check | How | Result |
| --- | --- | --- |
| Goshen, then the brick yard: water, straw, treading, mould, stacking, the higher count next day | Played by a script | Passed |
| Midwives in the lane, three doors, keeping watch while the soldiers pass | Played by a script | Passed |
| Following the sister, hiding in the reeds, EXO 2:4-10 | Played by a script | Passed, after moving the hiding place closer, showing it through the child's eyes, and floating the basket further out, since the bank hid it |
| Grown: work, the cry, the empty sand, the two men, Moses leaving | Played by a script | Passed, after moving a woman who stood in the way |
| Midian: the well, the shepherds, Reuel, Zipporah, Gershom | Watched | Passed, after taking the snow off the mountains and spreading the daughters out |
| Night prayer, dawn, reflection | Played by a script | Passed |
| Every verse in the game against content/scripture/kjv/*.json | Script | 1,579 the same, 0 different |
| The version for players still holds episodes 1 to 3 only | tools/release.py | Passed |
| All 19 test files | Script | Passed |

**Not tested:** real keys, controller or touch; sound; a phone; Xbox; the whole episode in one sitting.

## 2026-12-19, Episode 17 "The burning bush" on Roblox

| Check | How | Result |
| --- | --- | --- |
| Leading the flock, the rock pool, two stray goats, the foot of Horeb | Played by a script | Passed |
| The bush, turning aside, "Here am I", shoes off | Played by a script | Passed, after fixing a script error that stopped the fire from showing |
| God's words to Moses and the name shown large (EXO 3:7-22) | Played by a script | Passed up to EXO 3:21 |
| The rod, the serpent, taking it by the tail, the hand white and whole (EXO 4:1-17) | Played by a script | Passed up to EXO 4:14, after fixing bare feet and turning the camera to show the hand |
| Loading the donkey, walking to the edge, Aaron, the elders (EXO 4:18-31) | Played by a script | Passed, after moving the donkey and the elders |
| The version for players still holds episodes 1 to 3 only | tools/release.py | Passed |
| All 19 test files | Script | Passed; lands and story run again after the last small change |

**Not tested:** real keys, controller or touch; sound; a phone; Xbox; the whole episode in one sitting; the reflection at the end of this episode.

## 2026-12-19, Crowds, the pillar and boundaries

| Check | How | Result |
| --- | --- | --- |
| 120 people and animals marching, with the pillar of cloud | Measured in Studio on this laptop for 5 seconds each | 31 frames a second with them, 38 without |
| Bowing, shouting, a night march with torches | Watched in Studio | Passed |
| Cloud, fire, and both at once | Watched in Studio | Passed, after making the cloud thicker and the fire deeper in colour |
| Coming near a dark boundary | Watched in Studio | Passed: dim, then all black at the line |
| All 20 test files, with the new crowd.test.luau | Script | Passed |

**Not tested:** the pillar leading the player (comes with episode 19), a phone, an Xbox. The server's own check of a boundary was played in episode 18.

## 2026-12-19, Episode 18 "Let my people go" on Roblox

Played in Studio by a script that jumps to parts of a scene. Not every verse was shown on screen.

| Check | How | Result |
| --- | --- | --- |
| Court, stubble, bricks, the officers, the people not listening (EXO 5:1-6:9) | Played by a script | Passed |
| The rods and serpents (EXO 7:10-12) | Played by a script | Passed, after fixing people who vanished when a serpent joined them |
| The red river, digging, frogs, lice | Played by a script | Passed |
| Flies and the border: the player is turned back | Played by a script | Passed |
| Cattle under a roof, then hail | Played by a script | Passed, after moving the cattle out of the crops |
| Locusts, then darkness at the border | Played by a script | Passed, after making the land beyond fully black |
| The lamb, the supper, the door, midnight in the house | Played by a script | Passed, after moving the father and taking away a floating staff |
| Packing, asking the neighbours, the night march, the reflection | Played by a script | Passed; about 34 to 50 frames a second on this laptop |
| All 20 test files | Script | Passed |
| Raking the frogs, counting the animals, a lamb with a blemish, the new colours of locusts and fire | Played by a script | Passed |
| Episode 17 again: the family on the donkey while Moses stands by | Played by a script | Passed, after the fix |

**Not tested:** real keys, controller or touch; sound; a phone; Xbox; the whole episode in one sitting; the walk to the stones after the hail and after the locusts; the magicians leaving (EXO 9:11); the hearth fire after its last change; the stray goats and the serpent of episode 17 after the fix.

## 2026-12-19, Episode 19 "Through the sea" on Roblox

Played in Studio by a script that moves the player from place to place. Not every verse was shown on screen.

| Check | How | Result |
| --- | --- | --- |
| Succoth, the chest, following the pillar of cloud, the lambs (EXO 13:17-22) | Played by a script | Passed. The pillar leads the player; this was never tested before |
| The camp at Etham, the pillar of fire, the road by night | Played by a script | Passed, after making the pillar stand in its place at once when the scene changes |
| Pharaoh's court, the chariots on the road (EXO 14:5-9) | Played by a script | Passed, after lengthening the column and moving the dust |
| Shut in by the sea, Moses speaks, the pillar moves behind (EXO 14:10-20) | Played by a script | Passed, after using proper tents and bringing the player back to the family |
| The sea opens, the crossing, the old man, the lamb, the fish, the shell (EXO 14:21-22) | Played by a script | Passed; about 34 frames a second on this laptop |
| The chariots stuck, the far shore, the waters return (EXO 14:23-31) | Played by a script | Passed |
| The song, clapping, Miriam's dance, the timbrel, the reflection (EXO 15:1-21) | Played by a script, with the controller's signs showing | Passed, after clearing a rock from the dancers' circle |
| The line at the shore that keeps the player in the camp | Seen while playing | Passed |
| The edge of the chosen button no longer covers the verse reference | Seen on screen | Passed |
| All 20 test files, and the scripture check | Script | Passed |

**Not tested:** real keys, controller or touch; the sound of it (the new sounds were only measured for loudness); pressing on the beat by hand; a phone; Xbox; the whole episode in one sitting; the new sounds in episodes 17 and 18.

## 2026-12-19, Episode 20 "Bread from heaven" on Roblox

Played in Studio by a script that moves the player from place to place, in parts. Not every verse was shown on screen.

| Check | How | Result |
| --- | --- | --- |
| The thirst bar, the bitter pool, the tree, the sweet water (EXO 15:22-26) | Played by a script | Passed, after making the bitter water look different from the sweet |
| Elim: all twelve wells and all seven groves (EXO 15:27) | Played by a script | Passed |
| The light in the cloud, the quails, the first morning of manna, the measure, the cake (EXO 16:1-18) | Played by a script | Passed, after redrawing the dew and moving people out of the camera's way |
| The pot with worms, the sixth day, the seventh day (EXO 16:19-31) | Played by a script | Passed, after two faults: the sixth day never asked for a double gathering, and looking for manna on the seventh day stopped the scene. A test now catches both |
| Moses strikes the rock, the water, the skins (EXO 17:1-7) | Played by a script | Passed, after redrawing the water |
| The battle to sunset, twice (EXO 17:8-13) | Fought by a script, Story level | Passed: 21 and 22 men driven off. About 30 frames a second |
| The battle on Gentle and Steady | Simulated in a test, not on screen | Passed |
| The hilltop, the altar, the reflection (EXO 17:12-16) | Played by a script | Passed |
| Episode 8's night raid, which shares the battle code | The creeping and part of the fight, by a script | Passed |
| Moses' raised hands in episode 19 (EXO 14:21) | The scene was replayed | No errors; he is far off and small on the screen |
| All 20 test files, the scripture check, the release check (episodes 1 to 3 only) | Script | Passed |

**Not tested:** real keys, controller or touch; the sound of it; how hard the battle feels to a person; Gentle and Steady on screen; a phone; Xbox; the whole episode in one sitting.

## 2026-12-19, Episode 21 "The mountain of fire" on Roblox

Played in Studio by a script that moves the player from place to place, in parts. Not every verse was shown on screen.

| Check | How | Result |
| --- | --- | --- |
| Pitching the tent, the stream, the flock, answering with the people (EXO 19:1-8) | Played by a script | Passed, after lowering a camera that dipped under the ground |
| Washing, the four markers, the three lambs (EXO 19:9-15) | Played by a script | Passed |
| The cloud, the fire and the smoke, standing at the line (EXO 19:16-19) | Played by a script | Passed, after redrawing the cloud and the flames. The single lightning flash was not caught in a picture |
| The commandments on stone-coloured pages, stepping back, Moses going into the darkness (EXO 20) | Played by a script | Passed, after moving the crowd out of the camera's way. The stone lines in the journal were not looked at |
| The altar and twelve pillars, the people's answer, the pavement, the fire by night, the reflection (EXO 24) | Played by a script | Passed; about 37 frames a second at the end |
| All 20 test files, the scripture check, the release check (episodes 1 to 3 only) | Script | Passed. Two resting places were moved a little after the full run, and the land and story tests were run again |

**Not tested:** real keys, controller or touch; the sound of it; a player trying to walk past the bounds in this episode; a phone; Xbox; the whole episode in one sitting.

## 2026-12-19, Episode 22 "The golden calf and the tabernacle" on Roblox

Played in Studio by a script that moves the player from place to place, in parts. Not every verse was shown on screen.

| Check | How | Result |
| --- | --- | --- |
| The calf, the dancing, the broken tables, the calf burnt, the camp gate (EXO 32) | Played by a script | Passed, after making the calf bigger and raising it on a stone stand, because the crowd hid it |
| Putting away the ornaments, bowing at the tent door, the light on the mountain, Moses' shining face and vail (EXO 33-34) | Played by a script | Passed, after moving the player out from under the tent roof. The light was made brighter |
| Choosing the skins, carrying to the three benches (EXO 35) | Played by a script | Passed, after putting the carrying before the next verses. The crier of EXO 36:6 was moved and not looked at again |
| Counting cubits: board, curtain, pillar; the list laid before Moses (EXO 36, 39) | Played by a script | Passed. Choosing a wrong piece was not tried |
| Raising the boards, the coverings and the court; the cloud, the glory and the fire by night (EXO 40) | Played by a script | Passed |
| The day of atonement, the goat led away, the reflection (LEV 16) | Played by a script | Passed, after bringing the player to the open gate; about 44 frames a second at the end |
| All 20 test files, the scripture check, the release check (episodes 1 to 3 only) | Script | Passed |

**Not tested:** real keys, controller or touch; the sound of it; a phone; Xbox; the whole episode in one sitting.
