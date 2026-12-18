# Project status

_Last updated: 2026-12-18_

## Current phase
**Phase 2: Core gameplay systems, on Roblox** (`roblox/`). J played the Roblox pilot of Phase 1 and likes how it feels so far. The browser build is kept unchanged.

## Completed
- Phase 0: design, story outline (67 episodes), approval package; J approved.
- Phase 1: Babylon.js + TypeScript + Vite project; daylight with shadows and fog; third-person character (walk, run, jump, turn to face movement); orbit camera (mouse drag, wheel zoom, Q/E keys, collides with walls); collisions on ground, walls, ramp, stairs, ledges, trees, well; fall-reset; controls help (H); fps readout; dev and production builds; unit and browser tests; GitHub Actions CI; project documents.

- Roblox pilot of Phase 1: movement, obstacles, camera, outlines, help panel.
- Phase 2 slice 1: press E to use or look at things. Slice 2: a placeholder villager with branching dialogue.

## In progress
- Phase 2 next slices: objectives list; inventory and checkpoints; save/load behind an interface (real saving needs a published place, so J's approval). Then equipment, environment interaction and puzzles.
- Visual check of slices 1 and 2 (TESTING_REPORT.md).

## Remaining (next phases)
The rest of Phase 2, then Phases 3-10 (DEVELOPMENT_ROADMAP.md).

## Known bugs
None known. Limits are listed in KNOWN_ISSUES.md.

## Latest test results
Roblox (2026-12-18): 20/20 logic tests passed in Studio; slice 1 and 2 playtests passed.

Browser build (2026-12-17): Type check passed; 18/18 unit tests passed; 8/8 browser tests passed (headless Chrome, software WebGL). Not yet done: testing on J's own computer, performance on real hardware. See TESTING_REPORT.md.

## Outstanding decisions for J
- Make Roblox the final platform for the game?
- Push the local commits to GitHub?
- KJV 1769 text and 66-book canon.
- Genesis 1-3 player role and how God is shown (DECISION_LOG.md proposals).

## Recommended next step
Phase 2 slice 3: a simple objectives list, in the same test area.
