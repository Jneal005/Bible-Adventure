# Bible: The Game

A project of *By Instruction Brings Life Eternally*. Goal: people have fun while learning about the LORD.

A 3D adventure on Roblox that lets the player live through the story of the Bible, Genesis to Revelation, using the King James Version text.

**Status:** Phase 2 (core gameplay systems), on Roblox. See [roblox/README.md](roblox/README.md). See [PROJECT_STATUS.md](PROJECT_STATUS.md).

## Play the current build
Open the place file in Roblox Studio and press Play. It is not published yet.

# Browser backup
The earlier browser version, kept untouched.

## Run locally
Requires Node.js 20 or newer.

```bash
npm install
npm run dev        # open the printed http://localhost address
```

## Controls (Phase 1 test area)
| Action | Keys |
| --- | --- |
| Move | W A S D or arrow keys |
| Run | Hold Shift |
| Jump | Space |
| Turn camera | Q / E, or drag with the mouse |
| Zoom | Mouse wheel |
| Show or hide help | H |

## Build and test
```bash
npm run build      # type check + production build in dist/
npm test           # unit tests
npm run test:e2e   # browser tests against the production build
```

## Project documents
CLAUDE.md (rules for Claude sessions), GAME_DESIGN.md, STORY_ROADMAP.md, BIBLICAL_ACCURACY.md, TECHNICAL_ARCHITECTURE.md, DEVELOPMENT_ROADMAP.md, ART_DIRECTION.md, DECISION_LOG.md, PROJECT_STATUS.md, TESTING_REPORT.md, KNOWN_ISSUES.md, CHANGELOG.md, ASSET_LICENSES.md.
