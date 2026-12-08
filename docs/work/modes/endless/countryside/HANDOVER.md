# Handover: the Countryside's streets

Branch `fieldstreets` (worktree `C:\Users\Home\Documents\plaag-fieldstreets`, cut from `horde`).
Opus lane: the Countryside's ground, fields, hedges, walls, hurdles, gates, water, props and hooks, in code and in the woodcut.
Not here: the Countryside's townsfolk and Exterminators' own figures, the Cherub, the Abbey, the Countryside's own buildings (the town's kit houses stand in).

## What a player sees

Open farmland on the road to the Abbey. Every street is a field or two between hedges, with the road running through the front seams of the rows: two long wheel ruts, a puddle or two, the verge's edge broken. Rows face the camera and away by turns, as the town's do. Where two rows meet back to back, the even row's back hedge is their boundary; every street owns its east side. So each boundary has one hedge, wall or hurdle line, and their ends meet square at street edges.

Hedgerows are a black, lumpy mass, about 1.85 m high and 1.35 m thick. Their light is fans of bone leaf-tongues on the side the sun finds, clustered where the hedge swells. Some lengths are laid: lower, with stakes, binders and slanting stems. Dry-stone walls are a black battered body under cock-and-hen coping, every stone a different size, with lit stones on the sun's face and through-stones. Hurdles are wattle panels on stakes. Gates and gaps go through all three. Front and back gates swing back against the hedge face toward the eye, so their five bone rails show against the black.

| Street (`areas.gd COUNTRYSIDE_STREETS`) | Known by |
|---|---|
| `stubble` | the harvest half in: rows of stooks (bone straw on the sun's side, black in shade), the corn not yet reaped standing along the back with its toothed reaped edge, the wain loading, the barn (warehouse) |
| `ploughed` | ploughland cut as furrows (a black furrow and a grey shaded flank on each ridge, ragged headlands with turning furrows); the last furrow stops where the plough stands; stubble beyond; a scarecrow with its crow |
| `sheepfold` | dry-stone walls with hedge stubs, a fold of hurdles with its opening, twelve sheep, the trough |
| `farmstead` | cottage and barn round a trodden yard, the midden, the rick with its ladder, the unhitched wain, sacks, the sty (its gate open on the yard), pigs, hens, dovecote, log pile; a hurdle side |
| `orchard` | fruit trees in rows in long grass, skeps |
| `mill` | the mill-pond at the street's end, the race along the mill's long wall to the tail pool, the undershot wheel standing in it face to the eye, a footbridge and a ford across the race, the millstone, sacks. Laid out for the eye on +z and mirrored for the other rows |
| `shrine` | the wayside calvary on three steps inside the roadside wall, the plague dead buried by it, the votive niche (kit), the yew |
| `crossroads` | the hollow lane running back between high hedges on banks, with its ruts; the fingerpost and the milestone at its mouth; the gibbet; stubble, ploughland and pasture |
| `green` (planned, not dice) | the village green: one in every 3 x 2 blocks of 2 x 2 streets, laid on a back-to-back seam. Open grass in the middle, cottages round it with their backs to the road, the oak, the well, the stocks and the preaching cross at its edges, a few sheep |
| `field_rite` (a rite's yard) | a quiet paddock with a cottage, its middle open for the rite |

The houses are the town's kit houses (cottage, warehouse, gabled houses), so roof cutaway, falling houses and Landmarks are the town's and work unchanged.

## Files

- `scripts/town/field_kit.gd` (new): the woodcut pieces. Hedge (with laid lengths and banks), wall, hurdles, gate, stook and sheaf, standing corn, stubble, ploughland, tussock, rick, hay cart, plough, scarecrow, sheep, calvary, milestone, fingerpost, water (rounded, rippled), race, waterwheel (any level axis), footbridge, ford, millstone, puddle, rut; flat helpers `sliver`, `strip`, `dashes`. It reuses `harbour_kit.gd` (`HK.Cut`, the one ink material) and `pits_kit.gd` (lit quads, roofs, wheels, mounds, graves, sacks, gibbet).
- `scripts/town/field_chunk.gd` (new): the street. `field_plan` (kind, facing, green variant from the seed), the green lattice (`green_of`, `greens_near`, `square_cell`), `road_z` (the road's sway), `design()` per kind, `_cut_of()` (one cached cut per kind, side and green variant: ground marks a Square keeps, the standing land a Square clears, solid footprints, water footprints, boundary runs, ways through), the ground paper, and the hooks' lists.
- `scripts/modes/endless/round.gd`: `field_ground` (the Area's `ground_kit` is "fields"), FieldChunk for every street, the warm-up cuts, `square_cell` and `street_kind_at` through FieldChunk, and the hooks below.
- `scripts/modes/endless/areas.gd`: `COUNTRYSIDE_STREETS` (outside ROAD) and the Countryside entry's `ground_kit` and `streets` lines only. The file's header comment still says the Countryside uses the town's ground. Per the brief only those two lines were touched, so the comment is stale.
- `scripts/modes/endless/lean.gd`: `COUNTRYSIDE_STREETS` for the lean streets' Landmarks.
- `scripts/modes/endless/check_areas.gd`: the Countryside section (`_check_field_streets`), run on `--area=countryside`.
- `scripts/modes/endless/field_film.gd`, `probe.gd`: `--field-film`, `--field-tour`, `--field-perf` (add `--uncapped` to measure with vsync off).

## Nav

Every hedge, wall, hurdle, rick, cart, plough, pen, mound, sack heap, standing corn, calvary and the gibbet adds a solid box in `furnish` (so the round marks it "yard" and a Square clears it). Water adds a box flagged "water" in `dress_ground`, which a Square keeps. Boxes become the Colony's field and the physics walls for the Lead Rat and the Crowd. Every gap in a boundary is at least 1.5 m wide (most 4.4 m). The mill's race is crossed only by its footbridge and its ford. The pond and the tail pool block.

## Hooks for the next lanes (round.gd, over the streets that stand)

All of them return empty (or null) out of the Countryside.

- `fields() -> Array[Dictionary]`: `{"rect": Rect2, "kind": "stubble" | "pasture" | "ploughed" | "orchard", "cell": Vector2i}`. Fields in world x/z.
- `hedges() -> Array[Dictionary]`: `{"a": Vector3, "b": Vector3, "kind": "hedge" | "wall" | "hurdle", "cell": Vector2i}`, straight solid runs (gaps are between runs). Empty in streets a Square has cleared.
- `road_points() -> PackedVector3Array`: the road nearest the Lead Rat, 4 m apart west to east, following its sway: where Pilgrims walk.
- `green_cell(p: Vector3) -> Variant`: the village green nearest `p` as the streets are planned (built or not), passing over any with a rite in it: its top-left street (Vector2i). Its middle, where the four streets meet and where the Square and the Bell's seal go, is `cell * 28 + (14, 14)`. Null out of the Countryside.
- Also: `field_gates() -> Array[Dictionary]` `{"at", "across" (unit, into the field), "width", "gate" (bool, a gate hangs there), "cell"}`, and `roads() -> Array[PackedVector3Array]` (every road through the streets that stand).

The Exterminators' Square snaps to the green on its seam row when one lies within two streets of the row's choice (`FieldChunk.square_cell`); otherwise it opens on the back-to-back seam as the Harbour's and the Pits' do. The green's middle has no solids, so the Square, the end boss's seal, the Field-Burner's lines and the cats have room there.

## Checks

Run through `tests/run_tests.ps1` on the final code (logs in `builds/test-runs/20261208-1217*` to `-1219*`; the run names are an hour behind the local clock):

| Command | Result |
|---|---|
| `--endless-check --seed=43` | ENDLESS_FLOW 253 checks, 0 failed (the runner marks it FAIL for the known `Parameter "material" is null` line) |
| `--endless-check --seed=57` | ENDLESS_FLOW 253 checks, 0 failed on the rerun (same known line). The first run failed 2: the great blow's dodge (reliquary 17/20 alive, bell 15/20), a known flake |
| `--endless-check --areas-check --seed=43` | ENDLESS_AREAS 49 checks, 0 failed (town, Harbour, Pits unchanged) |
| `--endless-check --areas-check --area=countryside --seed=43` | ENDLESS_AREAS 16 checks, 0 failed |
| `--endless-check --areas-check --area=countryside --seed=57` | ENDLESS_AREAS 16 checks, 0 failed |
| `--endless-check --field-folk-check --area=countryside` | ENDLESS_FIELD_FOLK 15 checks, 0 failed |
| `--endless-check --field-hunt-check --area=countryside` | ENDLESS_FIELD_HUNT 32 checks, 0 failed |
| quick suite | CHECKS_QUICK 138 checks, 0 failures |

The Countryside section (`check_areas.gd _check_field_streets`) checks:
- Every street is a `COUNTRYSIDE_STREETS` kind, the green or the rite's yard, on the fields' ground.
- The four hooks are filled and well formed.
- Every hedge, wall and hurdle point is shut in the Colony's nav and has a physics body (93 points on 43, 123 on 57).
- Every way through is open in nav, clear 2 m either side, and has no body (17/17 and 18/18 ways, 11 and 14 gates hung).
- With the Lead Rat set down in each of the 25 streets round the start, the Colony's flow reaches every open point of the street. That is 6241/6241 on 43 and 6204/6204 on 57, over every kind including the mill, the farmstead and the green.
- The Square opens on a green, is open and has no hedge within 8 m.
- The Bell's seal goes on the green with its ring open, its Penitents come, and none stands in a hedge (22/24 on 43, 21/24 on 57).

Two failures along the way were real and are fixed:
- The farmstead's shut sty left a pocket the flow could not reach. Its gate now stands open on the yard.
- The green's side gate was blocked by the stocks. The gate was moved.

## Frame cost

`--endless-probe --field-perf` (`field_film.gd`), seed 43, 61 Adults about the Lead Rat, rendered off screen. Each run measures two shots:
- `game`: the game camera, held for 6 s;
- `wide55`: the 55 m wide shot, held for 4 s.

Town is the town's streets (`--area=town`). Countryside is these streets (`--area=countryside`), with the same seed and swarm.

**With vsync off** (`--uncapped`, added here): the GPU runs at its own clocks, so frame_ms is the frame's real cost. This is the measure to judge by. Pairs alternate which area runs first. The figures are means of the pairs, and the runs agree to within 2%.

| Shot | Town frame ms | Countryside frame ms | Against town | Town GPU ms | Countryside GPU ms | Against town | Draws town / Countryside | Primitives town / Countryside | CPU ms town / Countryside |
|---|---|---|---|---|---|---|---|---|---|
| 1920x1080 game (3 pairs) | 1.68 | 1.40 | -17% | 1.11 | 1.03 | -8% | 954-980 / 522-545 | 367-371k / 308-310k | 0.63-0.65 / 0.37-0.39 |
| 1920x1080 wide55 (3 pairs) | 2.44 | 1.55 | -36% | 1.45 | 1.18 | -19% | 1326 / 672-742 | 954k / 430-431k | 1.09-1.10 / 0.52-0.57 |
| 3440x1440 game (2 pairs) | 2.74 | 2.57 | -6% | 2.30 | 2.13 | -7% | 1080-1105 / 582 | 423-428k / 344k | 0.71-0.72 / 0.41-0.42 |
| 3440x1440 wide55 (2 pairs) | 3.16 | 2.82 | -11% | 2.71 | 2.38 | -12% | 1487 / 772-800 | 1094k / 477-478k | 1.19 / 0.60-0.61 |

**With vsync on** (as the Pits lane measured): frame_ms is held at about 15.4 ms in every run, so the GPU's median time is the measure. At 1920 that time jumps between about 1.7 and 3.6 ms from one run to the next as the GPU's clocks settle under vsync. The town's game shot stayed in the fast state in 4 of 5 runs, and the Countryside's, the lighter scene, in 1 of 5. Read alone, that makes the Countryside's game shot look dearer at 1920 (mean 3.07 against 2.11, median 3.29 against 1.78). The vsync-off runs above show it is not: at full clocks the same shot costs less in the Countryside. At 3440 both areas sit at about 5.4 ms (game: town 5.44, Countryside 5.38; wide55: 5.34 and 5.36). The 1920 wide55 GPU time is 4.66 for the town and 4.01 for the Countryside (5 pairs).

The Countryside costs less than the town at both sizes; the brief allows 10% more. It draws fewer, larger meshes: one cut mesh per street side and one ground mesh per kind, and no lights of its own.

## Films

In `films/`, at 3440x1440 (`_3440_`) and 1920x1080 (`_1920_`), seed 43, rendered off screen:
- `--endless-probe --field-film --area=countryside` (`field_film.gd`);
- add `--field-tour` for one shot of each street kind (3440 only).

`before_*` is the fork point's Countryside (`20604e46`, filmed with `8145c4c5`'s film): the town's streets standing in, no hooks, so the swarm runs along a street and the fire and the folk are on cobbles. `after_*` is this branch (`after_3440_*` 28 shots, `after_1920_*` 19).

| Shot | What it shows |
|---|---|
| `wide55`, `wide34` | the wide shots: fields between hedges, ploughland, the road and its ruts across the rows |
| `street23` | one street at play distance |
| `hedge13` | a hedgerow at 13 m: the black mass with leaf-tongue light on its sun side, the road's ruts in front, the crossroads' gibbet beyond |
| `swarm_field`, `swarm_gate`, `swarm_gate13`, `swarm_through34` | 49 rats crossing a field and pouring through a field gate in a hedge, the gate swung back to the eye |
| `green23`, `green34`, `green55` | the village green: open middle, the oak, the well, the stocks, the preaching cross, cottages round it |
| `burner_mark23`, `burner_fire13`, `burner_fire23`, `burner_fire34` | the Field-Burner marking and lighting his fire lines across stubble beside a hedge (art from the hunt lane) |
| `folk13`, `folk23` | the Countryside's townsfolk at work on ploughland with the swarm on them (art from the folk lane) |
| `square34`, `square55` | an Exterminators' Square opened ahead, as a hunt opens it. On seed 43 its row has no green within two streets, so it opens on a back-to-back seam with its hedges and props cleared and the ground marks kept. The areas check covers the Square on a green |
| `street_<kind>` | the tour: `stubble`, `ploughed`, `sheepfold`, `farmstead`, `orchard`, `mill`, `shrine`, `crossroads`, `green` |

The before shots are `wide55`, `wide34`, `street23`, `swarm_ready`, `swarm_street`, `swarm_street34`, `burner_mark23`, `burner_fire13/23/34`, `folk13`, `folk23`, `square34` and `square55`. The town has no field, hedge, gate or green to film.

## Art (woodcut)

Cut to the woodcut-art skill: big bone and ink shapes, detail as placed gouges, one grey. Each new piece was cropped from 3440x1440 frames before it was accepted. Changes made at full size:
- Ploughland was one black block with bone ridges, which read as a hole. It is now the furrows themselves: a black furrow and a grey flank on each ridge, the paper between as the crests, ends ragged at the headlands.
- Hedge light was almond strips along the shoulder, which read as eyes. It is now fans of leaf-tongues breaking the hedge's sun side.
- The mill wheel had its axle along x and was edge-on to the camera. The mill was re-laid so the race runs along x and the wheel shows its face, clear of the eaves.
- Ruts were rows of lenses. They are now long runs, pointed only where they break.
- Wall coping was regular slabs, which read as a ladder along z. Each stone is now its own size and set, with a stone missing here and there.
- The calvary's hood hid its arms from above. It is now a small pent over the head only.
- Stooks were black clumps. Each sheaf is now bone on the faces the sun finds and black in shade and at the band, with bone ears.
- Field gates swing back against the hedge's face toward the eye.

## Weak spots

- **The mill wheel reads small.** From the game's 62 degree camera a wheel standing in its race is a black ellipse of rims and floats against the mill's wall, and the wall's shade hatches it. It says "wheel" at 23 m and is hard to make out at 34 m.
- **Sheep are pale capsules with black heads.** They read as sheep in the fold, but the fleece has no curl gouges.
- **The rick's lit thatch comes out hatched grey**, not bone, where it stands in the farmstead's shade. It reads as a stack with a ladder, not as golden thatch.
- **The green's middle is bare by design.** It is left open for the Square, the Bell's seal, fire lines and cats. At 34 m only the cottages, the oak, the well, the stocks and the cross round its edges say "village green".
- **Hedge light thins to speckle at 55 m.** At 13 to 34 m the leaf-tongues read as foliage.
- **The road verge's broken edge** is still short lens-shaped slivers.
- **A gate swung back against the hedge** stands in the hedge's shade and comes out hatched. It reads as a gate leaf, not bright bone rails.
- **Houses are the town's kit houses** (cottage, warehouse, gabled houses). The farmstead, mill and green read through their props, not their buildings.
- **areas.gd's header comment is stale.** It still says the Countryside stands on the town's ground. The brief allowed only the Countryside entry's two lines.

## Art needed later (Opus)

- **The Countryside's own buildings**, to replace the kit stand-ins, each with a roof cutaway and a fall. A cruck-framed thatched cottage, about 6 x 4 m with a 2 m eave. A long thatched barn with a threshing door, about 9 x 4.5 m. The mill house, with a gable for the wheel's axle and a lucam. A dovecote. All cut as the kit houses are: black body, bone thatch slope to the eye with gouged strands.
- **A mill wheel seen from above**: a bolder bone rim arc and bone floats that read from the 62 degree camera. Better, a breast-shot wheel under a pentice roof that throws the floats into silhouette against white water.
- **Sheep fleece**: bone with crescent curl gouges, black face and legs. Grazing and lying poses, about 1.1 m long.
- **Rick thatch**: bone on the slope to the eye even in shade, strands gouged black, the eave's straw ends bone.
- **The green's pond**: a small duck pond with reeds and a pair of ducks, if a lane wants the green less bare away from the Square.
- **Countryside townsfolk and Exterminators**: their own figures (reapers with sickles, shepherds, ploughmen) are not in this lane.
