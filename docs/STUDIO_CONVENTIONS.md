# Studio Conventions

Rojo owns code only. Everything below lives in Studio and is saved by **Publish**, not Git.
Code finds it by tags and attributes, never by hard-coded paths into Workspace.

## Layout

- `Workspace/Biomes/<BiomeId>/{Terrain, Props, SpawnPoints, Interactables}`.
  `Terrain` holds the Part-tile ground, grouped per area (`SunnyMeadow`, `Plaza`,
  `DeepWoods`, `ClearingFloor`, `BigRockField`, `PondGlade`, `PineHill`, `Paths`,
  `Overlays`) plus `EdgeWalls`, the invisible walls just inside the playable area's
  edges, and `PondCollar`, the invisible fence at the pond's lip; `Props` groups its
  scenery the same way (`Hub`, `FillWoods`, `Plaza`, `DeepWoods`, `MushroomHollow`,
  `HollowWoods`, `BigRockField`, `EastTreeRing`, `PondGlade`, `GladeWoods`, `WestLake`,
  `PineHill`, `HillWoods`, `Backdrop`).
- **The backdrop** (`Props/Backdrop/{Ground, Cliffs, Mountains, TreeRing}`) is the see-only
  band past every edge of the map. It stands wholly outside the walls, and every part of it
  has `CanCollide`, `CanQuery` and `CanTouch` off: the walls keep a child in, and a backdrop
  the camera could hit would pull the view in at every edge. There is no Roblox Terrain in
  the place.
- **See-only water** is scenery, not ground: every part of it has `CanCollide = false` and
  `CanQuery = false`, so no ground probe can read water as somewhere an insect may land. A
  stretch of water a child could otherwise walk into is fenced by invisible parts in
  `Terrain/PondCollar`, which — unlike `EdgeWalls` — keep `CanQuery = false` as well: the
  camera finds its occluders by ray, and the point of a pond is that you can see it.
- `Workspace/Hub`: spawn, podium, Insectarium, sell station, the hub's own `Ground` tiles and
  the biome gates. The whole model is `Persistent`, because a child must never spawn onto
  ground that has not streamed in yet. Gate placeholders carry no `BiomeGate` tag until the
  gate slice makes them work — a tag is what turns scenery into something code drives.
- `ServerStorage/Assets/{Insects, Accessories, VFX}`: names must match `modelName` / `accessoryId` in content configs
- `ServerStorage/Assets/Kit/<Biome>/{Ground, Paths, Trees, Rocks, Flowers, Bushes, Backdrop, Cues}`: a biome’s source art pieces. Placed copies go under `Workspace/Biomes/<BiomeId>`; the hub stays in `Workspace/Hub`.
  Plain Models, never Packages: package auto-updates would overwrite the per-copy tags and attributes (`Cooldown`, `FirstTree`) that each placed piece carries.

## Tags (CollectionService)

`SpawnPoint`, `Shakeable`, `Flippable`, `Breakable`, `HoneySpot`, `TrackTrail`, `SellZone`, `BiomeGate`, `PodiumSlot`, `BiomeVolume`

Tag the interactable's root `Model` (tree, rock), not its inner parts.

Art kit sources in `ServerStorage` carry **no** gameplay tags: `CollectionService:GetTagged`
reaches into ServerStorage, so a service would pick up the source alongside placed copies.
The placer tags each copy and sets its per-copy attributes.

Runtime only, set by code (never place in Studio): `LiveInsect` on Live insect models under `Workspace/LiveInsects`.

## Attributes (PascalCase)

`Biome`, `Method`, `Cooldown`, `RequiredTool`, `FirstTree`, `Rank`, `UnlockLevel`

Insect models: `BodyPlan`, under **Insect rigs** below.

Art-only: `Slot` and `Shade`, under **Art kit** below, plus `Solid` on the parts a piece
counts as its structural core — a mushroom's stem — so a copy scaled past the 4-stud
decoration height can make exactly those collide again.

Build-tool only: `Slice`, the name of the build that placed a piece (`HubMeadow`, `Plaza`,
`MushroomHollow`, `BigRockField`, `PondGlade`, `PineHill`).
It is how a build finds and removes its own previous pass, and how `audit_placement.luau`
tells built work from anything else standing in the map. No service reads it.

## Workspace settings (Studio, not Rojo)

Set by `Workspace:ApplyRecommendedStreamingSettings()` — `tools/studio/apply_streaming.luau`
calls it and `audit_placement.luau` checks the result. Full reasoning and the measured
numbers: [docs/art/performance.md](art/performance.md).

- `StreamingEnabled = true`; `StreamingMinRadius = 64`, `StreamingTargetRadius = 1024`,
  `StreamOutBehavior = Opportunistic`, `StreamingIntegrityMode = PauseOutsideLoadedArea`.
  The target radius is **not** a mobile dial to turn down: the engine scales it per device.
- `ModelStreamingMode = Persistent` only on models the client must always have (spawn hub, podium).
- `ModelStreamingMode = Atomic` on interactables (trees, rocks), so a prompt never attaches to a half-streamed model.
- `Model.LevelOfDetail = SLIM` on static scenery between 10 and 250 studs, on the ground
  tiles and rim pieces themselves, and on the `Chunk_<x>_<z>` models the tiles are grouped
  into (64 studs each; only 16x16 tiles are grouped, so a piece that overhangs a tile edge
  cannot push a chunk past its size). Never on anything code moves or changes:
  SLIM draws from a baked composite that cannot follow it. SLIM needs the place **published**
  and **Team Create enabled**, or it silently does nothing.
- `CastShadow = false` on decoration under 4 studs — the same height rule as `CanCollide`.

## Art kit (stud look)

The look is a bright, saturated, brick-built stud world. Every environment piece — ground, paths, trees, rocks, flowers, bushes, backdrop, hub and sell station — is built from Parts in Studio. A Creator Store or Toolbox model only gets in if it has 0 scripts and is re-skinned to the material and palette below; otherwise it is reference.

- **Material:** one `Stud` MaterialVariant in `MaterialService` (Plastic base, `StudsPerTile = 1`), assigned per part rather than as a global Plastic override, so smooth parts (leaves, glow pieces, UI) stay possible. Colour comes from `Part.Color`, so the one variant serves every colour and biome.
- **Palette slots**, by name, per biome: `Grass`, `GrassDark`, `Path`, `Bark`, `Leaves`, `LeavesLight`, `Rock`, `RockDark`, `Accent1`, `Accent2`, `Accent3`, `Haze`, `Water`. Every part names its slot in a **`Slot`** string attribute. Slot values and the lighting preset are repo-owned data (`src/shared/Content/Palette.luau`); `tools/studio/apply_look.luau` paints them in, so changing one slot recolours every piece that uses it.
- **`Shade`**: a number attribute, about 0.6–1.15, that lightens or darkens the part’s palette slot. It keeps surfaces from looking flat without adding slots.
- Overlapping pieces must never share a top-face height — keep one height with no overlap, or stagger by at least 0.1 stud. Equal top faces z-fight and flicker on phones. A tilted top face cannot z-fight, so leaf blobs and rock chunks may overlap freely.
- Decoration under 4 studs tall (flowers, mushrooms, tufts, bushes) has `CanCollide = false`, so scenery never stops a running kid.
- Lighting is Soft plus ColorCorrection and an Atmosphere tinted `Haze`. The look must hold with Bloom, SunRays and DoF off.
- A new biome is `Kit/<Biome>` copied, its slots refilled and the shapes that differ swapped — not a rebuild.

Per-biome hex values, the lighting values, the piece list and the pivot and placement rules live in the kit doc ([`docs/art/kit.md`](art/kit.md)).

## Insect rigs

Every Species model in `ServerStorage/Assets/Insects` is a brick-built rig the client animates
by setting `Motor6D.Transform` ([Insect motion](https://github.com/Sanchezdav/bug-master/issues/43)).
Motion finds limbs **by name** and bends them **about C1**, so names and hinges are the contract.
`tools/studio/audit_insects.luau` checks all of it; the rules live in `src/shared/Logic/RigAudit.luau`.

**Model**
- Named the Species' `modelName`. `ModelStreamingMode = Atomic`. A `BodyPlan` string attribute
  picks the gait: `Walker` (3+ leg pairs: insects, 4 pairs for spiders and scorpions, more on a
  centipede), `Hopper` (exactly 3 pairs, the back pair jumps), `Flyer` (`ForewingL/R`, 0 or 3
  leg pairs), `Crawler` (`Segment1..n`, n ≥ 3: caterpillars, larvae, worms).
- `Root`: the PrimaryPart. Anchored, `Transparency = 1`, CanCollide/CanTouch off. It sits **on
  the ground under the insect** (the lowest part's bottom is level with Root's centre), and its
  LookVector (-Z) is the insect's front, its +X the insect's right. Spawning is `PivotTo` a ground
  point.
- One `AnimationController` with one `Animator` inside. No Animation assets.

**Parts**
- Every other part: unanchored, `Massless`, CanCollide and CanTouch off. Names are unique.
- `Body` hangs from Root and carries everything else. `Head` hangs from Body (or a part on it)
  and sits in front of Body.
- Studs: a `Plastic` part whose top face (Size.X and Size.Z) is at least 1×1 stud gets the
  `Stud` MaterialVariant; smaller parts and every other material (Neon eyes, Glass crystals,
  SmoothPlastic wings) never do.
- Moving limbs (Femur, Tibia, Antenna, Mandible, Claw, Tail) are at least **0.2 studs** thick
  in every dimension, at the model's final size (#37: thinner vanishes on a phone).

**Joints**
- Every part except Root is `Part1` of exactly one `Motor6D`, named after that part and parented
  to its `Part0`. No Welds or WeldConstraints. The chain of Part0s reaches Root.
- `Part0.CFrame * C0 == Part1.CFrame * C1` in the built pose, so nothing moves when unanchored.
- **Hinges are baked into C1**: C1's position is the hinge point in the part's own space, the
  centre of the end face listed below, all other components 0. `RigAudit.hingeFor` computes it;
  builders set `C1 = CFrame.new(hinge)` then `C0 = Part0.CFrame:ToObjectSpace(Part1.CFrame * C1)`
  (`tools/studio/build_reference_rig.luau` shows the pattern).

| Role (name)       | Part0                 | Long axis | Hinge at                              |
| ----------------- | --------------------- | --------- | ------------------------------------- |
| `Femur<n><L/R>`   | `Body` or `Segment<k>` | X        | inner end (toward Root's midline)     |
| `Tibia<n><L/R>`   | `Femur<n><same side>` | Y         | top end                               |
| `Forewing<L/R>`   | `Body`                | X         | inner edge                            |
| `Hindwing<L/R>`   | `Forewing<same side>` | X         | inner edge                            |
| `Antenna<L/R>`    | `Head`                | Z         | base (end facing Head)                |
| `Mandible<L/R>`   | `Head`                | Z         | base                                  |
| `Claw<L/R>`       | any (`Head`, `Body`)  | Z         | base (pincers, pedipalps)             |
| `Abdomen<n>`      | `Body`, then `Abdomen<n-1>` | Z   | front end (facing its Part0)          |
| `Segment<n>`      | `Body`, then `Segment<n-1>` | Z   | front end                             |
| `Tail<n>`         | any, then `Tail<n-1>` | Z         | front end (scorpion tails curl on it) |

- `<n>` counts from 1 with no gaps: leg pairs from the front, chains from the part nearest Body.
  `<L/R>` is the side: R parts sit at +X of Root, L at -X, and every sided part has its mirror.
- **Decoration** is any other name (`Shell`, `EyeL`, `Spot3`, `Crystal2`, `Crown`, `Stinger`):
  it rides its Part0 and never bends, so its C1 is free. A name that starts like a role but
  breaks its pattern (`Femur1_L`, `Antenna-1`, `Abdomen`) fails, so a limb can't hide as decor.

**Run the validator** (Studio, Edit, with `rojo serve` connected): paste
`tools/studio/audit_insects.luau` into the command bar, or run it through the MCP's
`execute_luau`. It prints `ok` or `FAIL` per model with one line per problem, then notes any
`modelName` in `Content/Insects` that has no model yet. Set `FOLDER` at the top to audit another
folder; `tools/studio/build_reference_rig.luau` builds `ServerStorage/_RigReference` (one rig
that passes, three that fail) to check the validator itself — delete it afterwards.

## StarterGui settings (Studio, not Rojo)

- `ScreenOrientation = LandscapeSensor` on every device, phones included: the game is landscape only. Supported targets are phone, tablet and PC (keyboard and mouse); console is out of scope, so its device toggle stays off.

## Agent rule

The agent may build or modify map content through the Studio MCP, but only within this layout and tag scheme, and must remind the human to publish.
