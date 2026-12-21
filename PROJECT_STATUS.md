# Project status

_Last updated: 2026-12-19_

## Current phase
**Phase 6: the Genesis 1-3 episodes, on Roblox** (`roblox/`), started when J said to keep going (2026-12-19). Roblox is the final platform (J, 2026-12-18); the browser build is kept untouched as a backup.

## Release
- J published Genesis 1-3 on 2026-12-19. One player per server is set.
- **Not public yet** when last checked (2026-12-19, 05:18 UTC): Roblox listed it as private and unrated. Left for J: Roblox's content questions, then File > Manage Audience > Release publicly.
- Xbox support is ready (2026-12-19), with Genesis 1-3 only, in J's open Studio place. J still has to publish it and turn on Console for the game.
- J asked for the next part on 2026-12-19, to review later. Nothing from Genesis 4-11 is published until J has reviewed it.

## Completed
- Phase 0: design, story outline (67 episodes), approval package; J approved.
- Phase 1: Babylon.js + TypeScript + Vite project; daylight with shadows and fog; third-person character (walk, run, jump, turn to face movement); orbit camera (mouse drag, wheel zoom, Q/E keys, collides with walls); collisions on ground, walls, ramp, stairs, ledges, trees, well; fall-reset; controls help (H); fps readout; dev and production builds; unit and browser tests; GitHub Actions CI; project documents.

- Roblox pilot of Phase 1: movement, obstacles, camera, outlines, help panel.
- Phase 2 slice 1: press E to use or look at things. Slice 2: a placeholder villager with branching dialogue. Slice 3: goals on screen. Slice 4: carrying items, and checkpoints. Slice 5: save system; progress lasts in the published private game. Slice 6: carrying jars and a first puzzle. Slice 7: equipment (a walking staff). Report: PHASE_2_REPORT.md.

## In progress
- Phase 3: J approved the softer look ("go ahead"). The whole test area and the player's character now have it (STYLE_SAMPLE.md). A character maker is in. It was checked on screen on 2026-12-18.
- Phase 4, started early: verse data (Genesis 1-3), lookup, references, scrolls, journal, linked verses, sourced notes, and checks that fail on uncited lines. The player's own notes are in. More books are added as episodes need them.

## Garden of Eden (Phase 5, started early)
Land, rivers, trees, verses, fruit, animals and a watering puzzle are built and pass their tests. Seen and played on screen on 2026-12-18; J still has to approve it before Phase 6. See [docs/EDEN.md](docs/EDEN.md).

## Action skills (Phase 7, started early)
- J asked for the next part while their playtest of Genesis 1-3 waits (2026-12-19). Rules, practice ground, controls and screens are written in `roblox/src/shared/Action`, `Practice.server`, `Practice.client` and `ActionPose`.
- Switched off by `PracticeGround.ON = false`, so the scripts stop at once and nothing is built. A test fails if it is on.
- Checked so far: logic tests, and that the scripts compile. **Not yet seen or played in Studio**: the look, poses, keys, pool water, speed and feel are all unproven.
- Next: after J has published Genesis 1-3, switch it on in Studio only, play it, and fix what that shows.

## Genesis 1-3 story (Phase 6)
- Episode 2, The garden (Genesis 2:4-25), and episode 3, The fall (Genesis 3): built. Claude played both in Studio on 2026-12-19, skipping the long walks and some of the digging by script.
- Episode 1 (Genesis 1:1-2:3), Let there be light: built. Claude played all seven days in Studio on 2026-12-19 with real keys. The three openings in the clouds and following the flock were passed by script. Until then the misty ground of Genesis 2:5-6 is read on a black screen.
- Four choices still wait for J: the player as Adam, the view through his own eyes, the modest framing, and how God is shown.

## Genesis 4-11 (Phase 8)
- Episodes 4 (Two brothers), 5 (The ark) and 6 (The tower): built, tested and played in Studio. They follow on from Genesis 1-3 at the story stone, and each scene is a save point. Waiting for J to review; not published.

## Exodus
- Scripts for episodes 16 to 22 are in the game's content. Episodes 16 (Bricks without straw), 17 (The burning bush), 18 (Let my people go), 19 (Through the sea), 20 (Bread from heaven), 21 (The mountain of fire) and 22 (The golden calf and the tabernacle) are built, tested and played by script in Studio. Waiting for J to review; not published. Episode 15 (Job) is not written yet.
- The crowd, the pillar of cloud and fire and the boundary are built. So are the sea, the chariots and the battle with Amalek. That is the whole planned Exodus set. Next: J's review.

## Genesis 12-50
- Scripts for episodes 7 to 14 are in the game's content. Episodes 7 (Get thee out), 8 (Stars and strangers), 9 (The mountain of the LORD), 10 (Water for the camels), 11 (The ladder), 12 (Wrestling until dawn), 13 (The coat and the pit) and 14 (Bread for the world) are built, tested and played in Studio. Those are all the planned Genesis episodes. Not published; J reviews later. Next: J's review, then Exodus.

## Remaining (next phases)
Phases 3-10 (DEVELOPMENT_ROADMAP.md).

## Known bugs
None known. Limits are listed in KNOWN_ISSUES.md.

## Latest test results
Roblox (2026-12-19): 117/117 logic tests, plus the content check, passed in Studio; slice 1 to 7 playtests passed before the softer look, and the parts it touched were checked again.

Browser build (2026-12-17): Type check passed; 18/18 unit tests passed; 8/8 browser tests passed (headless Chrome, software WebGL). Not yet done: testing on J's own computer, performance on real hardware. See TESTING_REPORT.md.

## Outstanding decisions for J
- KJV 1769 text and 66-book canon.
- Genesis 1-3 player role and how God is shown (DECISION_LOG.md proposals).

## Recommended next step
J plays the story from the story stone near the start and says what to change. Claude then works through what J reports.

## Paused 2026-12-19, work in progress
- Episodes 23 to 27 and 15 (Job) are written but not finished. Not published.
- Episode 23 was played start to finish by script. A white screen was seen in scene 4; on 2026-12-21 it turned out to be Studio being minimized, not the game (see TESTING_REPORT).
- Episode 24 was played as far as scene 3 of its script run. Episodes 25, 26, 27 and 15 have not been played.
- The 20 test groups passed with episodes 23 to 26 in. They have not been run since episodes 27 and 15 were added, so those two may not load yet.
- Episodes 4 to 7 were played start to finish by script and reached their end.
- Next: run the tests, fix the white screen, play episodes 24 to 27 and 15, then episodes 8 to 22 start to finish, open ExodusReview.rbxlx once, try the wrong measure in episode 22 and the boundary in episode 21, and fix the controller highlight in the waiting Xbox update.

## Paused 2026-12-19, 10:51 pm: the fix for getting stuck after the jars
- J published the Xbox version (9:58 pm) and was stuck on a real Xbox after the jar puzzle. Cause: the "First steps" list ended there, and nothing led on to the story.
- Fix, in the working code and as `tools/live-fix-stuck-after-jars.patch` for the live version (commit a582800 made with `tools/release.py 3`; the patch's paths begin with `release/`): after the jars, after each part and on coming back, a window offers the next part; the corner names the next step; a sign stands over the story stone. The highlight no longer covers the verse reference.
- Tried by script with the controller layout: the jars, coming back, turning it down, the story stone, the end of Genesis 3. Pretend A and D-pad presses did not reach the game in Studio, so those presses are untested.
- NOT done: the fix is not in J's open Studio place and not published. The exact live version with the patch started, but was not played again.
- Next: one short run of that version, put it into the open place, then J publishes. After that, the list above.
- 2026-12-21: J hit the jars problem again on the live game (the fix was never published) and also asked how to do the second day's "three openings". Added to the same fix: a soft light through each opening, the opening counts when you are under it near the clouds (no longer only at one exact point), and after 25 s a word at the screen edge points to the nearest one, with the rise button named. Not yet run: Studio was closed and could not sign in when I opened it. `BibleTheGame-jarsfix.rbxlx` (not in git) is the live version with both fixes.
- 2026-12-21 (later): J asked for the second day to be "rise up through the clouds" instead; done. Both fixes tested and put into J's open Studio place (10 scripts changed; nothing else). Waiting for J to publish. The cloud-opening hint and light described above were replaced by this. Episodes 23-27 and 15 stay paused until J says continue.
- 2026-12-21 evening: J asked to find and fix as many bugs as possible. Live game swept (see TESTING_REPORT); 5 more fixes put into J's open Studio, waiting for J to publish. Next: the new episodes (ep 23 white screen, 24-27 and 15, full runs of 8-14 and 16-22).
