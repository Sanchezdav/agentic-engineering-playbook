# 0001 — Partial Rojo: code only

**Status:** accepted (Phase 0)

Rojo manages `ReplicatedStorage`, `ServerScriptService` and `StarterPlayerScripts` only. The map, models, UI art and lighting stay in Studio and are found via tags/attributes.

**Why:** Git where it matters, no fighting over binary 3D content. The starter's Rojo-managed `Workspace` (Baseplate, `StreamingEnabled = false`) conflicted with this and hurt mobile performance on a multi-biome map.

**Consequence:** Studio content is not versioned in Git; the human must Publish after Studio changes.
