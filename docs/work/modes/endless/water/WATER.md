# Water: the canal's ends

Opus art lane, branch `water` (from `horde` at b48bf6d), 2026-12-05.

The user said: "Left and right edges of canal/water end abruptly. Improve". They play at 3440x1440, where a riverside street's canal shows both ends at once.

## Before

The canal (`Water_Quay`, chunk.gd `_quay()`) was a 28 x 4 m `PlaneMesh` between two kerbs of the same length. At each street edge the water, its ripples and both kerbs stopped on one straight line. Nothing closed the water.

Where two riverside streets met, the water ran on, but its ripples broke in a vertical seam at the boundary, because the pattern was laid in each plane's own UV (`before_3440_ink_join13`).

## The ends now

A canal now ends only where it really ends. It runs on wherever the street east or west is riverside, faces the same way, and still has its canal. There, nothing is drawn at the edge: the kerbs reach it and the water runs through. Where it ends, it ends in cut stone, and each street's two ends differ.

**Landing steps** (on the punt's side):
- A head of four stones across the end. Its face steps in and out by up to 0.37 m.
- Its larger corner stone is gone. The stone lies askew in the street beside the gap, with a sett near the other corner.
- Two steps go down to the water: an upper step of three stones and a lower one of four. The lower step is wet and prints grey; one of its stones has a broken corner.
- The water's black middle tears off before the steps. The bank's black lip and foam run round the end.

**Culvert** (on the other side):
- The banks close in from 3.8 m to a 1.4 m throat in three wet grey stones each, of other lengths on each side.
- One long lintel lies over the throat. It is the highest stone at the end, and its face over the water is chipped.
- Three stones sit behind the lintel; the middle one stands out into the street.
- One corner stone has its corner gone. That stone lies loose in the street beside it.
- The water goes black under the lintel and is drawn into the mouth in pointed tongues along the ripples' rows, boiling slowly at 4 poses a second.

A street's facing mirrors it, so which side gets the steps swaps from street to street. The two ends are never mirror images of each other.

### Why

- **Told in plan.** From the 62 degree camera, a wall facing east or west is seen edge on. An end wall, a riser or an arch would print as a hairline, so both ends are told in plan: the water's outline closes, its black middle tears or is swallowed, and the stone's outline breaks.
- **Wet stone is grey.** Grey is the page's fourth ink. It gives the steps their descent (pale head, pale step, grey step, black lip) and makes the culvert's banks funnel into the mouth under a pale lintel. Without it, both ends were one flat pale slab. The first pass looked like that, and it was redrawn.
- **The broken head and the loose stone** are there so the canal does not end on a ruled line in the street.
- **Seamless joins.** The canal's current now runs in the town's own metres (world x), so two streets' canals meet without a seam (`after_3440_ink_join13`).

## How it works

- `scripts/town/canal.gd` (new):
  - `Canal.water(west, east)` is the water as one `ArrayMesh`, cached per pair of ends (nine meshes at most, shared by every street). Columns are 0.25 m apart within 4.6 m of a closed end and 1 m apart elsewhere, with 16 rows. UVs are a `PlaneMesh`'s.
  - The water's vertex colour carries the ends to the water shader:
    - `COLOR.r` is the metres to the nearest stone, over 4.
    - `1 - COLOR.g` is how far the point is into a culvert's mouth.
    - The default white means none, so the well, troughs and every other water are untouched.
  - `Canal.stone(kind, east)` is an end's cut stones, from the `STEPS` and `_culvert()` tables of irregular outlines.
    - Tops are triangulated, so a stone may be notched.
    - Sides are battered in by a bevel so the page inks their edges.
    - The tone (1, or `WET` 0.62) goes in the vertex colour over a `STONE` albedo (`stone_material()`), so dry stone is exactly the kerbs' stone.
  - `Canal.run(kind, east)` gives the kerb stubs for an end that runs on.
- `chunk.gd`:
  - `_quay()` shortens the kerbs by the end's `REACH` (2.6 m for steps, 4.0 m for a culvert) and puts `EndWest`, `EndEast`, `RunWest` and `RunEast` under `Water_Quay`.
  - `fit_canal(west_runs, east_runs)` picks the water mesh and shows each end's stone or its stubs.
  - `Chunk.plan()` is the two dice `begin()` throws (theme, facing), so a street not yet built can be judged.
- `chunk_round.gd`:
  - `canal_runs(at, facing)` judges a built street by its kind, facing and Square, and an unbuilt one by its dice.
  - `fit_canals(at)` refits a street and its neighbours east and west. It runs whenever a street loads.
- `squares.gd`: clearing a Square refits the canals next to it.
- `shaders/ink/ink_water.gdshader`: for a canal, the current reads world x. The bank edge is the lesser of the old edge and `COLOR.r * 4`, so the lip and foam run round the ends. The lap and foam waver along the bank, and the culvert mouth is added.

### Unchanged

The collision boxes (two of 11.8 x 4 m), the bridge deck, street height, the posts, barrels, railing and punt are as before.

The other readers still work:
- `squares.gd` finds `Water_Quay` by name.
- `vfx_film.gd` finds `Water_Quay*` as a `MeshInstance3D`.
- The material is still `Water_BLUE`, which InkStyle turns into the shared water material.
- `ripples.gd` was not touched.

### Other water

The well, the trough and the wash tub hold their water inside a rim or staves, so none of it ends abruptly. Their water is unchanged (`after_1080_ink_well13`).

## Files

- `scripts/town/canal.gd` (new)
- `scripts/town/chunk.gd`
- `scripts/town/chunk_round.gd`
- `scripts/modes/endless/bosses/squares.gd`
- `shaders/ink/ink_water.gdshader`
- `scripts/modes/endless/water_film.gd` (new) and `scripts/modes/endless/probe.gd`, for the opt-in `--water-film` flag

## Frame cost

Measured by `--water-film` with the camera held still on seed 43's start street: medians over about 660 frames, in colour, with one rat.

| View | GPU ms before / after | CPU ms before / after | Draws before / after | Primitives before / after |
|---|---|---|---|---|
| 1080p, 13 m | 1.949 / 1.934 | 0.642 / 0.576 | 718 / 705 | 197,131 / 203,863 |
| 1080p, both ends | 1.890 / 1.887 | 0.918 / 0.868 | 1171 / 1196 | 444,915 / 446,659 |
| 3440x1440, 13 m | 2.478 / 2.490 | - / 0.624 | 761 / 785 | 280,344 / 285,817 |
| 3440x1440, both ends | 2.522 / 2.536 | - / 0.797 | 1124 / 1035 | 391,377 / 394,684 |

- The ends add two meshes per riverside street, so at most two draws (and their shadow passes). They also add about 3 % more primitives: the finer water columns near each end and roughly 20 stones per end.
- Draw counts swing by about 25 between runs with the townsfolk and animals wandering in and out of frame. The first after run of the same views gave 720 and 1173.
- GPU time is the same within noise.

## Checks

- `--endless-check` headless: seed 43 and seed 57 both PASS, ENDLESS_FLOW checks=45 failed=0.
- Quick suite (`tests/run_tests.ps1`): PASS, CHECKS_QUICK checks=18 failures=0.
- Film, rendered on the hidden desktop at 1920x1080 and 3440x1440 (`--endless-probe --water-film --seed=43`). Every frame was looked at full size.
  - The start street (0,0) closes at both ends.
  - The pair (7,8)+(8,8) is open where they meet and closed at its outer ends. One neighbour, (6,8), was still unbuilt and was judged by its dice.

## Films

All shots are under `films/`, as `before_*` (on `horde`) and `after_*`, at 1080 and 3440. They were cut down to pairs of the telling views:
- 1080: `canal_both`, `west13` / `east13`, `west_close` / `east_close`, `canal34`, and in four inks `ink_canal_both`, `ink_west_close` / `ink_east_close`, `ink_canal23`, `ink_join13`, `ink_well13`.
- 3440: `canal13` (the user's view, both ends), `canal_both`, `ink_west13` / `ink_east13`, `ink_join13`.

In this street the west end is the culvert and the east end the steps.

## Weak spots

- **Wide views.** At 34 m and wider the canal still reads as a long pale stone frame closed at both ends. The broken head and the loose stones are under 10 px there. The ends read from 13 to 23 m, which covers the user's 3440 view at one rat.
- **Steps from above.** The steps read as courses of stone stepping down rather than as stairs. Their risers face along the canal, edge on to the camera. Only the grey wet step and the page's edge lines tell the drop.
- **Grey as a panel.** The wet stone is a flat grey area, which the skill counsels against for figures. In the street it sits with the barrels, crates and the drained four-ink page, and it is the one tone that tells water reached the stone. If it reads as a panel, hatch it instead.
- **Culvert mouth.** It is told only by the black and its tongues. No arch shows from above.
- **Refits.** A canal is refitted when a street loads and when a Square clears one, but not when a street unloads, which happens far off screen.
  - A street that comes in as something other than its dice predicted (a rite's yard) closes its neighbour's open end only when it loads. That is ahead of the camera, usually off screen, but it is a pop if seen.
- **Loose stones.** They sit outside the canal's collision. Like the street's pebbles, the rats walk over them.
- **Horde has moved on.** `horde` is one commit past this branch's base (347e548, the Endless check's wait for the death plate). Nothing here touches that file.

## Art needed

None. The stone, the water and the mouth were cut by Opus in this lane. They use the existing `STONE` colour and the page's grey; there are no new colours or textures.
