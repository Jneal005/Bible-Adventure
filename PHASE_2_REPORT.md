# Phase 2 report: core gameplay systems, on Roblox (2026-12-18)

**Status:** built and tested; waiting for J's go-ahead.

## What was built
| System | In the test area |
| --- | --- |
| Interaction | Press E at the well, olive trees, jars and stones |
| People and dialogue | A placeholder villager; answers by number key or click |
| Objectives | "First steps", five goals on screen |
| Inventory | A skin of water, a walking staff |
| Equipment | Hold the staff or put it away with R |
| Checkpoints | By the well and on the high platform |
| Save and load | Goals, items, staff and checkpoint last between visits |
| Environment interaction | Clay jars that can be lifted, carried and swapped |
| Puzzle | Set each jar on the stone that fits |

Everything here is a Gameplay addition or Creative reconstruction. There is no scripture text in the test area yet; that starts with Phase 4.

## Files
Everything is in `roblox/` (see `roblox/README.md`). The browser backup was not changed.

## Testing
- **Passed:** 50 of 50 logic tests; playtests of all seven slices; walking, running, stairs, ramp, a ledge and one wall checked again at the end; a full stop and restart in the private published game; no errors or warnings in the last runs.
- **Failed:** nothing open. Faults found on the way were fixed and are listed in TESTING_REPORT.md.
- **Not tested:** two or more players, phone or tablet, controller, playing from the Roblox app, the 60-second autosave, leaving the game while carrying a jar, slow computers.

## How to play
Open the game in Roblox Studio and press Play. W A S D to move, Shift to run, Space to jump, E to use or talk, R to hold or put away the staff, H for help. Talk to the villager, bring water from the well, ask for the staff, then try the jars.

## Known issues
- People, clothes and objects are simple placeholder shapes (Phase 3).
- The character wears the player's own Roblox avatar, not clothes of the time (Phase 3).
- The staff swings with the arm when walking (Phase 3 animation).
- Studio test runs continue from their own saved progress, separate from real play.

## Decisions for J
1. Go ahead with Phase 3?
2. Answered yes by J: Claude updates the private Roblox game after each finished feature. It stays Private.

## Recommended next phase
Phase 3, visual foundation, starting with one small style sample for J to approve: one person in clothing of the time, one house and one olive tree, before anything else is made.

## Prompt to continue in a new session
> Read CLAUDE.md, PROJECT_STATUS.md and PHASE_2_REPORT.md in the Bible-Adventure repo, branch claude/project-thread-1i7okv. Phase 2 on Roblox is done. If J has approved Phase 3, make the style sample described in the report. Keep the Roblox game Private.
