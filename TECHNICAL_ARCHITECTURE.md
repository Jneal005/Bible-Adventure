# Technical architecture

The game is built on **Roblox** (J's decision, 2026-12-18). The browser version is kept as an untouched backup, described further down.

## Roblox stack
| Part | Choice | Why |
| --- | --- | --- |
| Engine and hosting | Roblox Studio | Character, camera, collisions, multiplayer and hosting are built in |
| Language | Luau (`--!strict`) | Roblox's language, with type checking |
| Studio access | Roblox Studio MCP | Claude builds, playtests and reads errors in Studio |
| Tests | Plain Luau files in `roblox/tests` | Rules and data run without the game |

## Roblox layout
```
roblox/
  src/shared/   data (words, items, goals) and pure rules; no Roblox services
  src/server/   decides results, keeps each player's progress
  src/client/   input and panels only
  tests/        tests for src/shared
```

## Roblox principles
- **World from code:** the area is built at game start from data in metres (1 stud = 0.28 m), so the whole world lives in git.
- **Data apart from rules:** words live in data modules. Scripture lines hold only a reference; the verse text comes from per-translation data (Phase 4).
- **Server decides:** the client sends requests, such as a choice number, and the server checks them.
- **Outlines:** one Highlight per object, with a budget of 31. Bigger areas need another method.
- **Saves:** behind an interface. Roblox DataStores need a published place, so real saving waits for J's approval to publish.

# Browser backup (not in development)

## Stack
| Part | Choice | Why |
| --- | --- | --- |
| 3D engine | Babylon.js 9 (`@babylonjs/core`, Apache 2.0) | Full browser game engine: rendering, collisions, shadows, input, audio, animation |
| Language | TypeScript (strict) | Safer refactors as the game grows |
| Build | Vite | Fast dev server; static production build in `dist/` |
| Unit tests | Vitest | Pure logic (movement maths, bindings, later scripture validation) |
| Browser tests | Playwright | Drives the real built game in Chrome with software WebGL |
| CI | GitHub Actions | Type check, unit tests, build and browser tests on every push and pull request |

## Folder layout
```
src/
  main.ts                 entry: starts the Game, exposes window.__game (read-only test hooks)
  core/Game.ts            engine, scene, frame loop, wiring of systems
  input/keyBindings.ts    action -> key codes (pure, remappable)
  input/InputState.ts     keyboard state, held and just-pressed keys
  player/movement.ts      pure movement maths (camera-relative direction, gravity, jump, turning)
  player/PlayerController.ts  collider capsule + placeholder body, uses Babylon collisions
  camera/ThirdPersonCamera.ts orbit camera that follows the player
  world/lighting.ts       sky light, sun, shadows, fog
  world/testArea.ts       Phase 1 test area (ramp, stairs, ledges, walls, trees, well)
  ui/hud.ts, ui/style.css HTML overlay (controls help, fps)
tests/unit/               Vitest
tests/e2e/                Playwright
```

## Key decisions (details in DECISION_LOG.md)
- **Collisions:** Babylon's built-in collision system (`moveWithCollisions` with an ellipsoid) rather than a physics engine. No extra download, deterministic, enough for walking, ramps, stairs, jumping. Revisit (Havok) if later phases need physics objects.
- **Coordinates:** Babylon's left-handed, y-up system; 1 unit = 1 metre.
- **Testability:** game rules live in pure modules; Babylon classes stay thin. Browser tests read state through `window.__game` (read-only).
- **Scripture data (Phase 4):** separate per-translation data files keyed by reference; scenes use keys only.
- **Episodes (later):** each episode as data (area, characters, events, citations) plus a small amount of episode code.
- **Saves (Phase 2):** browser storage, versioned format.

## Performance budget (initial GUESS, confirm on J's computer)
- 30+ fps on a mid-range laptop at 1080p; first load under 30 s on home broadband.
- Current production bundle: about 7.3 MB (1.6 MB gzipped), mostly Babylon.js. Tree-shaking imports is a planned optimisation (KNOWN_ISSUES.md).
