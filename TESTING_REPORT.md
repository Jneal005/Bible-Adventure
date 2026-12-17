# Testing report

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
| Boundary wall stops the player | Playwright | Passed |
| Walk up the ramp onto the platform | Playwright | Passed |
| Climb the stairs | Playwright | Passed |
| H hides and shows the help | Playwright | Passed |
| Visual check of a screenshot (lighting, shadows, placeholder character) | Manual review of test screenshot | Looked correct |

### Not performed (pending)
- Play on J's computer with a real graphics card; frame rate on real hardware.
- The private Claude playtest page with 3D: my check of that page could not show WebGL, so whether 3D runs there is unconfirmed.
- Mouse-drag camera orbit and wheel zoom (built in, not covered by automated tests).
- Firefox and Safari.
- Accessibility review (Phase 8).
