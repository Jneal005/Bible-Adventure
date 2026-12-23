# Bible: The Game on Roblox

This is the game. J chose Roblox as its final platform on 2026-12-18, after playing a small
pilot of Phase 1. The browser build stays in the repo as an untouched backup.

## What is here
| Path | Goes into Studio as | What it does |
| --- | --- | --- |
| `src/shared/Palette.luau` | ReplicatedStorage.Shared | Same flat colour palette as the browser build |
| `src/shared/TestAreaLayout.luau` | ReplicatedStorage.Shared | Test area as plain data (metres) and outline groups, testable without Roblox |
| `src/server/BuildWorld.server.luau` | ServerScriptService.Server | Builds the area, outlines, invisible barriers, daylight, fog, spawn and walk speed at game start |
| `src/client/Controls.client.luau` | StarterPlayerScripts.Client | Shift to run, start view behind the player, help panel (H hides it) |
| `src/shared/Interactions.luau`, `InteractionRules.luau` | ReplicatedStorage.Shared | Things to look at or use (words), and the rules |
| `src/shared/Dialogues.luau`, `DialogueRules.luau` | ReplicatedStorage.Shared | Conversations (words), and the rules |
| `src/shared/Goals.luau`, `GoalRules.luau` | ReplicatedStorage.Shared | Goals on screen (words), and the rules |
| `src/shared/Items.luau`, `ItemRules.luau`, `CheckpointRules.luau` | ReplicatedStorage.Shared | Things to carry; rules for items and checkpoints |
| `src/shared/SaveRules.luau` | ReplicatedStorage.Shared | Turns progress into a save and back, and checks it |
| `src/server/SaveStore.luau` | ServerScriptService.Server | Where saves are kept: Roblox DataStores when published, memory when not |
| `src/shared/JarPuzzle.luau`, `CarryRules.luau` | ReplicatedStorage.Shared | Words of the jar puzzle; rules for carrying things |
| `src/shared/StyleSample.luau` | ReplicatedStorage.Shared | Phase 3 style sample: villager, house, olive tree |
| `src/shared/EquipRules.luau` | ReplicatedStorage.Shared | Rules for holding an item |
| `src/server/Equipment.server.luau` | ServerScriptService.Server | Shows the held item in the hand |
| `src/server/Jars.server.luau` | ServerScriptService.Server | Lifting jars and setting them down |
| `src/server/Checkpoints.server.luau` | ServerScriptService.Server | Remembers the last checkpoint and brings players back there |
| `src/server/Interact.server.luau`, `Talk.server.luau` | ServerScriptService.Server | Press-E prompts and talks; the server decides the result |
| `src/server/Session.luau`, `Remotes.luau` | ServerScriptService.Server | Each player's progress; the links between server and screens |
| `src/client/Hud.client.luau`, `DialogueBox.client.luau`, `Goals.client.luau`, `Ui.luau` | StarterPlayerScripts.Client | Prompts, messages and the dialogue panel |
| `default.project.json` | Rojo map | Used if we sync with Rojo instead of Script Sync |
| `tests/layout.test.luau` | not synced | Plain Luau tests for the pure modules |

Roblox gives us the character, camera, collisions and hosting, so most of the browser
Phase 1 code has no Roblox equivalent to write.

## Setup on J's computer (one time)
1. Install Roblox Studio and sign in. Install the Claude desktop app and sign in.
2. In Studio: Assistant > ... > Manage MCP Servers > enable "Studio as MCP server", and connect Claude.
3. Claude then clones this repo, syncs `src/` into a new place (Script Sync or Rojo),
   playtests in Studio, and reports back with screenshots.

## Tests
- `luau roblox/tests/layout.test.luau`, and the same for `interaction`, `dialogue`, `goals`, `items`, `save`, `carry`, `motion`, `costume`, `scripture` and `content` (needs the free `luau` command-line tool).
- In-game behaviour is checked by Claude playtesting in Studio through the MCP connection.

## Pilot pass checks
Results from 2026-12-18 (details in `../TESTING_REPORT.md`):
- Passed: Studio connection works and Claude can build, playtest and read errors. The first save of a new place still needs J's click (File > Save to File).
- Passed: character walks, runs, jumps onto every ledge, climbs stairs and ramp, cannot leave the area.
- Ready for J to judge: look uses the flat palette J approved, now with an outline on every object. Outlines use 23 Highlights, which will not scale to big areas.
- Passed: J played it, likes how it feels so far, and chose Roblox for good.
