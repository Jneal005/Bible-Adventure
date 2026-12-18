# CLAUDE.md: permanent rules for every Claude session

Game: **Bible: The Game** (project: By Instruction Brings Life Eternally), a 3D action-adventure on Roblox that walks the player through the Bible, Genesis to Revelation (KJV). Goal, in J's words: people have fun while learning about the LORD. Owner and final decision-maker: J (founder, creative director, product owner, playtester). Claude is the primary developer, engineer, architect, designer, QA and project manager.

## Start of every session
1. Read `PROJECT_STATUS.md`, then `DECISION_LOG.md`, then the files the task touches.
2. Work only inside the current approved phase (`DEVELOPMENT_ROADMAP.md`).
3. Follow the per-phase workflow: review > status > plan > implement > test > browser test > fix > regression check > update docs > playable build > summary > next phase.

## Approval rules
- No approval needed for minor technical decisions inside an approved phase. Record them in `DECISION_LOG.md`.
- J must approve: major architecture changes, any change to biblical content, significant design changes, paid services or new paid dependencies, destructive repository operations, scope beyond the phase, deployment/release.

## Biblical accuracy (see BIBLICAL_ACCURACY.md)
- Scripture text is KJV, word for word, with book/chapter/verse for every line and event.
- Every piece of content is labelled: Scripture, Historical context, Creative reconstruction, or Gameplay addition.
- Never invent events as scripture, never change scripture-defined outcomes, never take sides where Christians disagree.
- No supernatural player abilities that misrepresent God's actions. God is never drawn as a figure.
- Scripture text lives in data files, separate from game logic, so translations can be swapped.

## Engineering rules
- Platform: Roblox, in Luau, under `roblox/` (J, 2026-12-18). See TECHNICAL_ARCHITECTURE.md.
- The browser version (`src/`, `tests/`, Babylon.js + TypeScript) is an untouched backup. Do not change or remove it without J's approval.
- Keep logic that can be pure (maths, rules, data) in modules that do not use Roblox services, so it can be unit tested.
- The server decides game results and checks everything a player's computer sends; client scripts only show things and read input.
- Do not rewrite or remove working systems without need and approval. Small, reviewable commits on a branch, one pull request per phase.
- Never fabricate or overstate test results. TESTING_REPORT.md separates tests run from tests pending.
- No unapproved dependencies, no credentials in the repo.
- Function before polish in early phases. Placeholder art is fine.
- Combat and action mechanics never appear in episodes where scripture records no conflict (none in Genesis 1-3).
- Violence: realistic weight, never blood or gore. Audience: all ages.

## Roblox workflow
- The repo is the source of truth: edit `roblox/src`, copy it into the open place in Studio through the Studio MCP connection, then playtest there and read the output.
- Tests: `roblox/tests/*.test.luau`, with the `luau` tool or run inside Studio.
- J approved (2026-12-18) updating the existing private game "Bible: The Game" after each finished feature: File > Publish in Studio, never "Publish As". It stays Private. Changing who can play, making another game, buying anything, or adding plugins or paid assets needs J's approval.

## Commands (browser backup only)
- `npm run dev`: local dev server. `npm run build`: type check + production build to `dist/`.
- `npm test`: unit tests. `npm run test:e2e`: browser tests (needs `npm run build` first; set `CHROME_PATH` to use an installed Chrome).
- `npm run check`: everything.

## End-of-phase report
Phase summary, features implemented, files changed, testing results (passed / failed / not performed), how to play, known issues, decisions required, recommended next phase, and a copy-paste prompt to continue in a new session.
