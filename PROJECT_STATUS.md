# Project status

_Last updated: 2026-12-18_

## Current phase
**Phase 2: Core gameplay systems, on Roblox** (`roblox/`). Roblox is the final platform (J, 2026-12-18); the browser build is kept untouched as a backup.

## Completed
- Phase 0: design, story outline (67 episodes), approval package; J approved.
- Phase 1: Babylon.js + TypeScript + Vite project; daylight with shadows and fog; third-person character (walk, run, jump, turn to face movement); orbit camera (mouse drag, wheel zoom, Q/E keys, collides with walls); collisions on ground, walls, ramp, stairs, ledges, trees, well; fall-reset; controls help (H); fps readout; dev and production builds; unit and browser tests; GitHub Actions CI; project documents.

- Roblox pilot of Phase 1: movement, obstacles, camera, outlines, help panel.
- Phase 2 slice 1: press E to use or look at things. Slice 2: a placeholder villager with branching dialogue. Slice 3: goals on screen. Slice 4: carrying items, and checkpoints. Slice 5: save system, test version (memory only, not lasting). Slice 6: carrying jars and a first puzzle.

## In progress
- Lasting saves: code written, untested. J was sent steps to publish privately and turn on Studio access to API services.
- Phase 2 next slices: equipment, environment interaction and puzzles.

## Remaining (next phases)
The rest of Phase 2, then Phases 3-10 (DEVELOPMENT_ROADMAP.md).

## Known bugs
None known. Limits are listed in KNOWN_ISSUES.md.

## Latest test results
Roblox (2026-12-18): 46/46 logic tests passed in Studio; slice 1 to 6 playtests passed.

Browser build (2026-12-17): Type check passed; 18/18 unit tests passed; 8/8 browser tests passed (headless Chrome, software WebGL). Not yet done: testing on J's own computer, performance on real hardware. See TESTING_REPORT.md.

## Outstanding decisions for J
- KJV 1769 text and 66-book canon.
- Genesis 1-3 player role and how God is shown (DECISION_LOG.md proposals).

## Recommended next step
Test lasting saves once the game is published. Then the rest of Phase 2.
