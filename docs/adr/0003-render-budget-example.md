# 0003 — The render budget is draw calls, not parts

> Example from a real project, with the domain removed. Kept for the shape of the
> argument and the measured numbers, not for the subject matter.

**Status:** accepted

Performance decisions are made against draw calls (~1,000), triangles (~1,000,000) and client
memory, measured with `SceneAnalysisService`. The part count is context, not a budget.
`tools/studio/apply_streaming.luau` applies the engine's recommended streaming settings, SLIM
level of detail on static scenery and ground chunks, and no shadows under 4 studs;
`audit_placement.luau` checks all of it. Details and the measured numbers:
[`docs/measurements/render-budget.md`](../measurements/render-budget.md).

**Why:** the build was sized against a part count carried over from an earlier estimate, which estimated
~12.6k parts for the whole map and called 9–11k "the limit" from an earlier phone run. The
real map measures **13,145 parts drawing in 7–23 draw calls and ~110k triangles** — about 2%
of the draw-call budget. The engine batches static parts that share a material, so a
brick-built world costs far less to draw than its part count suggests. Sizing the map by
parts would have thinned the woods and shrunk the world for nothing.

**Consequence:**
- The clearings are built at the density the design wants.
- `StreamingTargetRadius` went 256 → 1024, the engine's recommendation; it is not a mobile
  dial to turn down.
- SLIM needs the place published **and Team Create enabled**, or it silently does nothing.
- The mid-range phone check remains the gate, but for **memory**, not frame rate.
