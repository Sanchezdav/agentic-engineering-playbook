# 0001 — Partial Rojo: code only

> Example from a real project, with the domain removed. Kept for the shape of the
> argument and the measured numbers, not for the subject matter.

**Status:** accepted (Phase 0)

Rojo manages `ReplicatedStorage`, `ServerScriptService` and `StarterPlayerScripts` only. Scenes, models, UI art and lighting stay in the editor and are found via tags and attributes.

**Why:** Git where it matters, no fighting over binary 3D content. The starter's Rojo-managed `Workspace` (Baseplate, `StreamingEnabled = false`) conflicted with this and hurt mobile performance on a multi-region map.

**Consequence:** Studio content is not versioned in Git; the human must Publish after Studio changes.
