# Art 16 handover: the Abbey Guard drops his own shield (Opus, 18 December)

Worktree `gods-art-abbey` (branch `gods-art-abbey`, from gods at `53b62297`). Nothing is committed.

## The note

In the Abbey, `street_meshes.gd` `pools(into, abbey = true)` put the Abbey Guard's cross shield under `plate0` and `plate1`. The shards were still the Watch's, so:

- at 50 he threw a kettle hat, a chevron shield, pauldrons and a breast piece he never wore;
- at 25 his shield was bitten, but nothing fell, because `_shed_plate` skipped `knock` for the Abbey Guard.

The owner: "make it more visually apparent. not through details in the art bute.g. shield dropped or helmet dropped etc".

## What changed

| File | Change |
|---|---|
| `scripts/modes/endless/elites/street_meshes.gd` | The drawing of `_abbey_shield` moves into `_abbey_face(k, xf, outline)`, which draws the shield, or any piece of it, at any transform. `_abbey_at()` says where he carries it. Adds `abbey_shard(0..1)` and the constants `BITTEN` (redrawn), `CHIP`, `CHIP_MIDDLE`, `BITTEN_MIDDLE`, `CROSS` and `CROSS_LIGHT`. In the Abbey, `pools` caches `abbey_shard0` and `abbey_shard1` and pools them under the existing `shard0` and `shard1` keys. |
| `scripts/modes/endless/elites/stage.gd` | Adds `_abbey`, set in `setup` from `crowd.abbey != null` and passed to `Street.pools`. In the Abbey, `knock()` throws only the corner (shard 0). `shatter()` throws the rest of the shield (shard 1), plus the corner when `first == 0`. |
| `scripts/modes/endless/crowd.gd` | `_shed_plate` lets the Abbey Guard knock at 25: it sets the `knocked` meta and calls `knock`. Elites are still skipped. The comment is updated. |
| `scripts/modes/endless/street_armour.gd` | Comment only. |

## What stays exactly as it was

- **Keys and pools:** `plate0` and `plate1` with 48 slots each and a shadow, and `shard0`–`shard4` with 24 each. In the Abbey, `shard2`–`shard4` keep the Watch's meshes; nothing throws them there.
- **Rules:** no rule, timing, gain, role or key changes. Native code is untouched.
- **The Watch outside the Abbey:** `plate`, `_shield`, `shard` and `WHOLE` are unchanged. `BITTEN` is read only by the Abbey's shield. The Watch's throws in `knock` and `shatter` are unchanged.
- **The `first` argument:**
  - `street_armour.shed` passes 3 once knocked; `crowd.gd` passes 3 or 0 by the meta.
  - In the Abbey, any `first` other than 0 means "the corner is already down", so `range(3, 2)` is never reached.
  - A Guard who jumps straight past 50 reaches `_shed_plate` only in its 50 branch, with no meta. That is `first` 0, and both pieces fall.
- **Cache order:** `_mesh_cache` is static. Each area's first `pools` call misses its own `plate0` key, so the Abbey's shards are built whichever area comes first in a session.

## What I drew

### The shield face (`_abbey_face`)

- **The board:** black in the `dark` block (bone rim hull), thickness 0.09, as before.
- **The cross:** teal flat `marks`. Each bar is clipped to the outline inset by 0.03 (`Geometry2D.offset_polygon`, `intersect_polygons`, `triangulate_polygon`), so a break cuts the cross along with the board and the teal never touches an edge.
- **The light:** bone slivers 0.004 above the cross, so the two never fight for the page. A sliver is drawn only when both its ends lie inside the piece.

### Whole (`plate0`)

- Same board and cross as before; the arm still runs out to x 0.35. The teal is the device it already carried.
- **One light added** on the outer top corner, (0.40, 0.56) to (0.05, 0.635), so the corner that falls carries a light of its own.
- **The lower-right light** now starts at (0.33, −0.10) instead of (0.34, −0.02), so it lies in the board that stays, under the break.

### Damaged (`plate1`): `BITTEN` redrawn

- **Why it changed:** the old gap did not contain the cross's arm. The arm was shortened to x 0.13 inside kept black, and two crack slivers told the damage. Nothing in it could fall as "the piece with the arm on it".
- **Now:** the board has split down the grain beside the upright (x 0.10 to 0.135), from the top rim to under the arm. It has then torn across under the arm to the outer edge at y ≈ −0.05, with a tooth standing in the tear.
  - The whole outer arm goes with the corner. The upright stays whole.
  - The crack slivers are gone: damage shows by loss.

### The corner (`abbey_shard 0`, thrown at 25)

- **`CHIP`** is `WHOLE` beyond `BITTEN`'s break, walked back. `BITTEN` and `CHIP` together are exactly `WHOLE`.
- The corner is 25.8 % of the shield's face: black, with its bone rim, the stub of the arm in teal, and its own top-corner light.
- It lies face up about its middle, tipped 0.2 rad up on its torn edge so the rim catches.

### The rest (`abbey_shard 1`, thrown at 50)

`BITTEN`, as `plate1` shows it on him, lying face up and tipped 0.12 rad, the cross's upright to the sky.

### Where they fall (`stage.gd`)

| Call | Throws | Angle `a` | Out × size | From × size |
|---|---|---|---|---|
| `knock()` | corner (0) | yaw + π/2 + 0.6, ± 0.2 by place (his left, behind) | 1.25 | 1.2 |
| `shatter()` | shield (1) | yaw + π/2 − 0.45, ± 0.2 by place (his left, ahead), so the two lie apart | 1.55 | 1.25 |
| `shatter()` with `first` 0 | also the corner (0) | the shield's `a` + 1.25 | 1.6 | 1.5 |

- Angles are fixed per place by `sin`; no dice are drawn.
- Every piece goes through `_throw`, which stores size × 1.15 as all loose pieces do. Each lies for `LITTER` (7 s) in the shared 60-piece litter pool.

## The real flow

The probe recruited two Guards with `crowd.new_band("abbey_guard")` and set their Infection through `_set_value`, so the path ran native `on_wounded`, then `_shed_plate`, then the stage:

- recruited: `role=abbey_guard plated=true`
- the first Guard at 30: `knocked=true plated=true`, one piece lying, `[0]` (the corner)
- the same Guard at 55: `plated=false role=abbey_guard`, pieces `[0, 1]`
- the second Guard straight to 55: `knocked_before=false plated=false`, two new pieces `[1, 0]` (both fell at one blow)

The role stays `abbey_guard` at 50, as it did before this change.

## Triangles and surfaces

| Mesh | Before | Now |
|---|---|---|
| Abbey `plate0` | about 52 | 62 |
| Abbey `plate1` | about 84 | 106 |
| Abbey `shard0` (corner) | 120 (the Watch's hat) | 86 |
| Abbey `shard1` (bitten shield) | 572 (the Watch's shield) | 106 |
| Abbey `shard2`–`shard4` | 808 / 516 / 50 (the Watch's) | unchanged, never thrown in the Abbey |
| Watch, everywhere else | unchanged | unchanged |

"Before" for the Abbey plates is counted from the old code: the board, two quads, and two or four slivers.

- **Surfaces:** two per mesh (`dark` and `marks`). None added.
- **Worst cases in the Abbey:**
  - plates: 48 × 106 ≈ 5.1k triangles;
  - litter: 60 × 106 ≈ 6.4k triangles, against about 48k for the Watch's litter.

## Measured shares

From the probe gallery, rendered at 1920 × 1080 on the hidden desktop, with five headings per state. Classes: black is L < 62; bone is L > 175; teal is measured by chroma; the rest is grey.

**Masks** (from the probe's three passes per still):

- **The Guard:** the shot with the Guards minus the folk alone. It is opened by 5 px to drop his hatched cast shadow, then closed and hole-filled, and takes every shape centred within 1.5 m of his middle.
- **The pieces:** the shot with what lies minus the shot with the Guards. Shapes within 2.6 m of his feet.

**Black / bone / grey / teal (%), mean over five headings; largest black shape in brackets:**

| State | 13 m | 34 m | 55 m |
|---|---|---|---|
| **Guard, whole** | 78 / 3 / 13 / 6.4 (55) | 80 / 1 / 15 / 4.3 (76) | 84 / 1 / 11 / 3.6 (84) |
| **Guard, damaged 25** | 68 / 4 / 23 / 4.6 (56) | 76 / 2 / 19 / 3.4 (75) | 74 / 2 / 22 / 1.9 (74) |
| **Guard, shed 50** | 70 / 4 / 26 / 0 (59) | 81 / 2 / 18 / 0 (80) | 85 / 1 / 14 / 0 (84) |
| **Guard, shed 50 at one blow** | 69 / 5 / 26 / 0 (61) | 79 / 2 / 19 / 0 (77) | 81 / 1 / 17 / 0 (81) |
| **Corner lying (damaged)** | 71 / 13 / 11 / 5.9 | 80 / 5 / 12 / 3.7 | 86 / 4 / 9 / 0.9 |
| **Shield and corner lying (shed)** | 61 / 14 / 9 / 15.9 | 68 / 6 / 12 / 13.1 | 75 / 4 / 12 / 8.6 |
| **Guard and pieces together, shed** | 66 / 9 / 16 / 8.8 | 74 / 4 / 15 / 7.0 | 80 / 3 / 13 / 4.6 |

**Against the woodcut numbers:**

- **Black** is inside 60–80 % everywhere except at 55 m, where the whole and shed Guard close to 84–85 % and the corner to 86 %. At that distance he is about 20 px across.
- **The largest black shape** is 55 % or more everywhere.
- **Bone is low on the Guard (1–5 %).** His bone rim prints in the paper's own tone, so a difference mask cannot take it in.
  - art15b's looser mask, which took in his hatched shadow and the floor between its lines, read 19 % on the Watch. The two sets of numbers are not comparable.
  - On the lying pieces, where the rim is enclosed, bone is 13–14 % at 13 m, in slivers.
- **Teal** is only on the cross, never on an edge.
  - On the whole Guard it is 3.6–6.4 %. The 6.4 % at 13 m is the old device: the arm runs out as before, and the inset only trims it.
  - On the lying shield it is 9–16 %, because it lies face up with its upright whole. The Guard and his pieces together carry 4.6–8.8 %.
  - **This is the owner's call.** It is what makes the piece read as his shield. Laid face down, it would be a black board.
- **No white:** nothing on the Guard or his pieces is over L 235. The only pixels over 235 in any shot (1,320, max 237) are one scene object at the top of the 55 m frames, which is there in the empty pass too.
- **Grey** is 9–26 %. It is highest on the damaged and shed Guard at 13 m, where his grey gorget ring and the figure's own greys are uncovered. That is the existing figure.

## Sheets

**Owner sheet:** `gods/builds/looks/abbey_guard_pieces.jpg` (0.85 MB, 1922 × 1626, big plain labels).

- Columns: Whole, Damaged 25 and Shed 50. Rows: 13 m, 34 m (×3) and 55 m (×5), enlarged by whole pixels.
- All at heading 0, in the Abbey with the Abbey's pools.
- Rendered with `--endless-probe --god --area=abbey --seed=43 --elite-gallery=armour --gallery-kinds=Butcher` at 1920 × 1080 on the hidden desktop.

**Evidence in `gods/builds/art16/`:**

- `abbey_gallery_13m.jpg`, `_34m.jpg` (×2) and `_55m.jpg` (×3):
  - columns: whole; damaged 25; shed 50 (knocked first, then `shatter(…, 3)`); shed 50 at one blow (`shatter(…, 0)`); and, from 34 m, the Abbey's folk;
  - rows: five headings and poses.
  - Pieces can land in a neighbour's cell at headings 3.14 and 2.3.
- `abbey_masks_yaw0.jpg`: the measuring masks (Guard in red, pieces in blue) at heading 0, 13 / 34 / 55 m.
- `abbey_shares.txt` and `abbey_shares.json`: the shares, per cell and pooled.
- `abbey_probe.diff`: the probe (the gallery's armour page). It is removed from the tree.
- `measure.py`, `sheets.py` and `shield2d.py`: the measure, the sheets, and the 2D prototype of `WHOLE`, `BITTEN` and `CHIP`.

All sheets were checked at full size.

- **13 m:** the whole cross. Damaged, the shield has plainly lost its outer arm along a jagged split, and the corner lies by him: black, rimmed, a teal stub and a bone light. Shed, his arm is bare and the bitten shield lies face up beside him with the corner further off.
- **34 m:** the corner reads as a black piece with a teal stub, and the arm is plainly missing from the shield he still carries. Shed, the lying shield reads at a glance as his shield.
- **55 m:** the lying shield still reads, black with a teal cross. The corner is a small black piece with a fleck of teal. At heading 0.9 it lies behind his head and joins his outline.

## Checks

Each check ran headless on this tree after the probe was removed, through `tests/run_tests.ps1` with `-LockWaitSeconds 600`:

| Check | Arguments | Result line | Time | SCRIPT ERROR |
|---|---|---|---|---|
| `import` | | `PASS import` | 9.9 s | 0 |
| `run_checks` | | `CHECKS_QUICK checks=138 failures=0` | 1.3 s | 0 |
| `endless` | `--endless-check --seed=43` | `ENDLESS_FLOW checks=359 failed=0` | 37.0 s | 0 |
| `endless` | `--endless-check --area=abbey --church-check` | `ENDLESS_CHURCH checks=6 failed=0` | 49.4 s (with lock wait) | 0 |
| `endless` | `--endless-check --boss-review` | `BOSS_REVIEW checks=623 failed=0` | 21.7 s | 0 |
| `endless` | `--endless-check --town-check` | `TOWN_FLOW checks=29 failed=0` | 14.5 s | 0 |
| `endless` | `--endless-check --rites-check --discovery-tour --area=abbey --seed=43` (the rendered Abbey tour from `docs/testing.md`, run headless without `--film-check`) | `RITES_FLOW checks=20 failed=0` | 28.1 s | 0 |
| `endless` | `--endless-check --areas-check --area=countryside --seed=43` (walks on into the Abbey after another Area's pools) | `ENDLESS_AREAS checks=54 failed=2`; **the same 2 fail on the base commit** | 25–30 s | 0 |
| `endless` | `--endless-check --areas-check --area=abbey --seed=43` (the final Area and the end of the road) | `ENDLESS_AREAS checks=13 failed=1`; **the same 1 fails on the base commit** | 32–39 s | 0 |

**The areas failures were there before this change.** Both areas checks were run again on the base commit `53b62297`, with my four files reverted and then restored byte for byte (the same diff hash). They fail identically:

- **Countryside:**
  - "Forsworn: the second round of Ward I grows: the cut comes twice, and the saltire lights after the cross has burned out (cut twice=true, saltire after=false)";
  - "Forsworn: what is inside reaches down three lanes one after another, and each limb is hauled back (reaches=3, hauls=8)".
  - Every Abbey check in this run passes, including the walk-on into the Abbey after the Countryside's pools.
- **Abbey:** "Abbey: a routed Nun reaches her chapel and the Guard answer her handbell" (`check_areas.gd:712`).
  - This change touches no behaviour. Nothing reads the `knocked` meta except the plate's own drawing and shed path, and the litter is drawn only.

The rendered probe run also passed with 0 SCRIPT ERROR: `PASS endless 41,96s`, `GALLERY_DONE`, and the flow lines above.

## Art needed

None for this pass.

- He keeps his helm and gorget, as the note asked. If the owner later wants the helm to fall too, that needs a new figure state for a bare head.
- If the lying shield's teal is too much (see the shares), it could lie tipped further onto its edge. Face down, it would no longer read as his.

## Opus review (18 December 2026)

The owner said "Let it finish". `looks/abbey_guard_pieces.jpg` was checked: at 34 m the corner reads as a piece of his cross shield, and the shield lies face up by him. In the diff, the Abbey branch in `knock` and `shatter` only chooses which pieces to throw and where. `crowd.gd` now lets the Abbey Guard set `knocked` at 25. No rule, gain, timing or key changed. The Watch outside the Abbey takes the same path as before. The `--areas-check` failures predate this change, as shown on the base commit.
