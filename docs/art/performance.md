# Performance: what the budget actually is

**The budget is draw calls, triangles and memory. It is not the part count.**

This page is the standing answer for anyone — human or agent — about to cut content "for
performance". Read it before you thin a wood, shrink the map or rebuild a kit piece lighter.
Measured in the place on 2026-11-23, against the built Forest ([`map.md`](map.md)).

## The limits

| Budget | Limit | Source |
| --- | --- | --- |
| Draw calls per frame | **~1,000** on a baseline device | Roblox, [Design for performance](https://create.roblox.com/docs/en-us/performance-optimization/design) |
| Triangles per frame | **~1,000,000** on a baseline device | same |
| Client memory | device-dependent; mobile crashes on OOM before it drops frames | same |
| Part count | **no engine limit** — it is not a rendering cost | see below |

## What this map actually costs

With 13,145 parts under `Workspace/Hub` and `Workspace/Biomes/Forest`:

| View | Triangles | Draw calls |
| --- | --- | --- |
| Spawn, looking north | 106,084 | 13 |
| The plaza, looking south | 110,488 | 23 |
| The deep woods | 99,498 | 10 |
| The whole map in frame | 131,844 | 17 |

**About 2% of the draw-call budget and 11–13% of the triangle budget.** Those 13,145 parts
draw in **7 opaque draw calls**.

Memory, measured in a Studio playtest (Studio inflates these — treat them as magnitudes):

| | |
| --- | --- |
| `Instances` | 105.9 MB |
| `BaseParts` (physics) | 51.2 MB |
| `GraphicsParts` (the geometry itself) | **10.5 MB** |
| `GraphicsTexture` | 46.1 MB |

So roughly **14 KB per part** in instance and physics memory, and almost nothing on the GPU.
Memory is the only place the part count really shows, and it is what the mid-range phone
check ([#63](https://github.com/Sanchezdav/bug-master/issues/63)) exists to measure.

## Why a brick-built map is cheap to draw

The engine collapses geometry that shares material and texture characteristics into single
draw calls — *instancing* for identical meshes, FastClusters for static parts. Our kit is
close to the best case it can get:

- one `Stud` MaterialVariant on Plastic for nearly everything, colour per part
- every piece a clone of one kit source, so nothing is accidentally unique
- everything anchored and static

The classic way to break this is to import a whole map at once, which gives every duplicated
tree its own asset ID and defeats instancing. Cloning from `ServerStorage/Assets/Kit` avoids
that by construction — **keep it that way**.

## Rules for building

1. **Clone kit pieces; never import or upload a second copy of the same thing.** Unique asset
   IDs for identical art is the single most expensive mistake available.
2. **Keep one material variant and colour per part.** A new texture or `SurfaceAppearance` per
   piece splits the batch.
3. **Group static scenery into models of 10–250 studs and set `LevelOfDetail = SLIM`.** Under
   10 studs a level of detail buys nothing; over 250 the model risks never leaving LOD,
   because all of its descendants must stream in first.
4. **Ground goes in `Chunk_<x>_<z>` models of at most 64 studs**, so distant ground still has
   something to draw. Setting SLIM on the chunk covers the tile models nested inside it.
5. **No shadows from decoration under 4 studs.** Shadows were 34 of the plaza's 53 draw calls
   before this; turning them off took the view to 23. Same height rule as `CanCollide`.
6. **No partial transparency** except where the art needs it (the water plates). Overlapping
   semi-transparent faces are redrawn per pixel.
7. **Anything code moves or changes at runtime stays off SLIM** — it is drawn from a baked
   composite that cannot follow it. That is why `Shakeable`, `Flippable` and the other tagged
   interactables are excluded.

## Streaming settings

Set by `Workspace:ApplyRecommendedStreamingSettings()`, which
[`tools/studio/apply_streaming.luau`](../../tools/studio/apply_streaming.luau) calls and
`audit_placement.luau` checks:

| Property | Value | Why |
| --- | --- | --- |
| `StreamingEnabled` | `true` | |
| `StreamingMinRadius` | `64` | the default; the lower it is, the further the engine can scale down for weak devices |
| `StreamingTargetRadius` | `1024` | the current recommendation. **Not a mobile dial to turn down** — the engine already scales it per device, and a small radius just hides the map on good ones |
| `StreamOutBehavior` | `Opportunistic` | lets the client garbage-collect aggressively, which is what protects mobile memory |
| `StreamingIntegrityMode` | `PauseOutsideLoadedArea` | stops a child running off the end of loaded ground |

This place ran at `StreamingTargetRadius = 256` from an older "mobile" assumption. On a
480×448 map that loaded nearly everything anyway, so it cost visibility without saving memory.

## SLIM

[SLIM](https://create.roblox.com/docs/en-us/workspace/streaming/slim) (Scalable Lightweight
Interactive Models) cloud-transcodes a model into a composite mesh with several levels of
detail, drawn when the model streams out **and** up close when the composite is cheaper than
the real thing. It supports `Part`, `MeshPart`, `PartOperation`, `Decal`, `Texture`,
`SurfaceAppearance` and `SpecialMesh`, so our Part-built trees qualify and the palette
mechanism in [`kit.md`](kit.md) survives untouched.

It needs three things, and silently does nothing without them:

1. `StreamingEnabled` on the `Workspace`.
2. The place **published** — transcoding happens in the cloud, not on a local file.
3. **Team Create enabled** on the game.

After the first publish, give it a minute or two and rejoin. In Studio, the
**Visualization Options** menu (and `DebugVisualizations ⟩ SlimTintMode` in the Developer
Console) tints models by transcoder status and LOD, which is how you tell a working SLIM from
one that silently fell back.

Z-fighting is the one trap: SLIM dislikes coplanar faces, which is the same thing the
top-face stagger rule in [`kit.md`](kit.md) already forbids.

## How to measure

Never argue from part counts. Measure:

- **In Studio**: **Render Stats** ⟩ **Timing** (`Shift`+`F2`), or **Scene Analysis** ⟩
  **Triangle composition**.
- **From a script**, which is what the audit does:

  ```lua
  local sizes = game:GetService("SceneAnalysisService"):GetTriangleCompositionAsync().Sizes
  print(sizes.Triangles, sizes.Drawcalls)
  ```

  It measures the current viewport camera, so move the camera to the view you care about and
  wait a frame or two first.
- **For memory**: the Developer Console's memory graph, **on a real phone**. Studio runs the
  server and client together and is not representative.

`tools/studio/audit_placement.luau` reports all four of the sampled views and fails if the
worst one goes over the budgets above.

## What is still open

The mid-range phone check ([#63](https://github.com/Sanchezdav/bug-master/issues/63)) is a
**memory** test, not a frame-rate one. If it finds a problem, the levers in order are: fewer
instances (lighter kit pieces, thinner fill), then the backdrop, then the map size — and only
then `StreamingTargetRadius`, which the engine is already managing.
