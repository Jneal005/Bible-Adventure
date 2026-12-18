# Testing report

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
| Studio output during the playtests | No errors or warnings |

After the outline change, ledges, stairs, ramp, walls and layout tests were run again. Walking directions, help panel, corner and respawn were not repeated.

### Not performed (pending)
- J's own playtest: does Roblox feel right?
- Arrow keys, right-drag camera and mouse-wheel zoom (Roblox built-ins).
- Frame rate, phones, gamepads, and more than one player.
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
