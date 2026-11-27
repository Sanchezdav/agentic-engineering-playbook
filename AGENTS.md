# Bug Master — Agent Guide

Roblox collection game for kids 6–12. Product spec: docs/GAME_DESIGN.md. Technical spec: docs/BLUEPRINT.md (wins on conflict).

## Stack
Luau (--!strict) · Rojo (partial: code only) · Wally · ProfileStore · StyLua · Selene · luau-lsp · Lune tests · Roblox Studio MCP.

## Ownership
- Repo (src/) owns ALL code. Never edit synced scripts inside Studio.
- Studio owns map, models, lighting, UI art. Find them via CollectionService tags/attributes (docs/STUDIO_CONVENTIONS.md), never hard-coded paths. Remind the human to Publish after Studio changes.

## Architecture
- One bootstrap per side (Main.server.luau / Main.client.luau). Services/Controllers expose Init() then Start().
- Server-authoritative: client sends intents only. Validate + rate-limit every remote (shared/Net.luau).
- EconomyService is the only writer of coins/points. Points never decrease.
- Content is data in shared/Content/*. Pure logic in shared/Logic/* (no Roblox services).
- Player-facing text via LocalizationTable (en + es): rows in src/localization/Strings.csv, client renders with `Text.get(key, args)`, server sends `{key, args}` (only kicks translate server-side). Code-built ScreenGuis set `AutoLocalize = false`.
- Code-built ScreenGuis come from `client/Layout.luau`: pixel offsets authored for the smallest landscape phone, one `UIScale` on the viewport's short side, `ScreenInsets = CoreUISafeInsets`. Landscape only; on touch keep the bottom corners clear.

## Rules
- **Performance is draw calls, triangles and memory — never the part count** (docs/art/performance.md,
  docs/adr/0003-render-budget.md). 13k parts draw in ~20 calls. Measure with
  `SceneAnalysisService` before cutting any content.
- pcall + retry around DataStore/Marketplace/Messaging calls.
- task.* only; generalized iteration; string interpolation; no magic numbers (use Constants/Content).
- Ask before: changing DataStore names/versions, deleting data, adding paid products or new dependencies.
- Code comments: only a genuine "why" (1–3 lines), never restate the code.

## Workflow
1. rokit install && wally install && rojo serve (connect Studio plugin); rojo sourcemap --watch for luau-lsp.
2. Implement → stylua src && selene src && luau-lsp analyze → lune run tests.
3. Smoke-test via Studio MCP (play mode + console output). Zero errors before done.
4. One small commit per feature.

## Agent skills

### Issue tracker

Issues live in GitHub Issues (Sanchezdav/bug-master), via the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

Default vocabulary: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `GLOSSARY.md` plus `docs/adr/` at the repo root. See `docs/agents/domain.md`.
