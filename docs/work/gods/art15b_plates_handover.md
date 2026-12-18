# Art 15b handover: the Watch's plates, round 2 (Opus, 18 December)

Worktree `gods-art-plate2` (branch `gods-art-plate2`, from gods at `d29dd934`). Nothing is committed.

## The note

The owner looked at `builds/looks/plates_rework.jpg` (round 1) and asked for three things:

1. **The shield should carry a clear banner or device,** like the teal V.
2. **Damage should show by loss, not by cracks.** The helmet or the shield should be dropped, so that it is plain to see.
3. **The grey swallow-tailed flag** beside each guard should go.

## What changed

| File | Change |
|---|---|
| `scripts/modes/endless/elites/street_meshes.gd` | The redraw: `plate(0)`, `plate(1)`, `_shield`, `_coif` (new), and `shard(0..4)`. Every "torn" path is removed. |
| `scripts/modes/endless/elites/stage.gd` | Adds `knock()`. `shatter()` takes a first piece. Both use a shared `_throw()`. |
| `scripts/modes/endless/crowd.gd` | `_shed_plate` handles the call at 25. `recruit` clears the `knocked` meta. `_cheer` draws no pennant on the Watch. |
| `scripts/modes/endless/street_armour.gd` | `shed` knocks once at 25 and sheds the rest at 50, for plated residents. |
| `native/src/street_walk.h`, `native/src/street_walk.cpp` | The one-shot call at 25 and the pennant skip. |
| `bin/plaag_native.windows.template_{debug,release}.x86_64.dll` | Rebuilt with `native/build.ps1 -Target both` (exit 0). |

## What stays exactly as it was

- **Keys and pools:** `plate0`, `plate1` and `shard0`–`shard4`, with 48 slots per plate state and 24 per shard. `blaze`, `breath` and the Abbey's `_abbey_shield` are untouched.
- **Placement:** `plates[sick >= 25.0].place(xf)` is unchanged.
- **Timings and rules:** whole below 25, damaged from 25, shed at 50. Gain is multiplied by 5/3 at 50, and the role becomes `unplated`.
- **Prop assignment:** `p.prop` is still `"hunter"` wherever it was. Doors, the blinded drop and the minds read it, so only its drawing is skipped.

## What I drew

### `plate(0)`, whole

- **Kept from round 1:** the kettle hat with its comb, the hooped pauldrons and the breastplate over its hoops.
- **The shield's device** is now one broad teal chevron (`CHEVRON`), laid on as a flat of its own:
  - Its point sits at the shield's middle and its arms run out to the edges. The near arm is fatter, the apex is off-centre, and there is a nick in the far arm.
  - It covers about 22 % of the shield's face. Round 1's V covered 16 %: two quads in the lower half, under a boss.
  - It is centred on the face (point at 0.34, feet at −0.32 of the shield's height). At the First Night yaw, the shield-side pauldron hangs over the shield's top third. In my first take, with the point high under the rim, only a corner of the chevron showed.
- **The shield's boss is gone.** It competed with the device.
- The lit edge is now in three pieces, kept clear of the arms, with three rivets.

### `plate(1)`, damaged (25 to 49)

The damage is told by what is missing:

- **No hat:** the kettle hat is knocked off. The pale quilted linen cap it was worn over is bare to the sky.
  - The cap is laid flat in the `marks` block, with six broad ink seams from the crown and a seam round the brow, and two loose ties by the ears.
  - Under it, a black shock of hair (in the `dark` block, ragged edge) sticks out all round. The hair rings the cap in ink and hides the figure's own grey helmet.
- **No shield and no shield-side pauldron.**
- **No cracks anywhere.** The breastplate, its hoops and the pike-side pauldron are whole.

### `shard(n)`, what lies in the street

| n | Piece | When it falls | Triangles |
|---|---|---|---|
| 0 | The whole shield, face up, chevron to the sky | 25 (`knock`) | 120 |
| 1 | The shield arm's pauldron, cap and three lames | 25 (`knock`) | 572 |
| 2 | The kettle hat, tipped over on its brim | 25 (`knock`) | 808 |
| 3 | The pike arm's pauldron, cap and two lames | 50 (`shatter`) | 516 |
| 4 | A piece of the breast | 50 (`shatter`) | 50 |

## The grey thing

**What it was:** the `"hunter"` prop, drawn by `crowd_figures.gd` `_props()` as `_pole(3.3, 1.05, 0.85)`.

- It is a 3.3 m pole with a swallow-tailed cloth cut in the enemy's ink.
- Under the default lantern look, `Look.street_flat` turns the cloth grey (8a8175).
- The code's comment calls it the small pennant "on those who hunt the Lead Rat". The great one, `"standard"`, stands round an Exterminator.
- It is a prop, not part of the `town_guard` figure. The Gatewarden's guard got it from the default hue-and-cry branch (`band.rank % 5 == 0`).

**Who used it.** `"hunter"` is assigned in these places:

- `crowd.gd` `recruit`, which covers:
  - mob (every 4th rank in hue and cry, and leaders);
  - pikemen;
  - firewatch;
  - men-at-arms (all except the Standard bearer);
  - harbour watch, pikemen and wardens (all except lantern men);
  - guards' leaders;
  - the default hue-and-cry branch;
  - the harbour retinue.
- `pressure.gd` `enlist`: cordon guards (every 4th slot) and harbour Watch.
- `guarded_chest.gd`: Town Watch and Harbour Watch.
- `elites.gd`: the Butcher and the Houndmaster. Their props are never drawn, because `draw_person` returns early for elites.

**What I did.**

- The prop is skipped at draw time when the role is a Watch role (`town_guard`, `unplated` or `lantern_watchman`, the same list as `Figures.ENEMIES`).
- This is done in two places: natively in `StreetWalk::draw_person`, and in `crowd.gd` `_cheer()`.
- Assignment is unchanged.
- **Who keeps the pennant:** only carriers in townsfolk roles, which are the mob's carpenters and sweepers on a hue and cry, and mob leaders.
- The `"standard"` is untouched.

## The new event at 25

**Native (`StreetWalker::on_wounded`):**

- A plain `bool knocked` member is added, not exposed to GDScript.
- Below 25 it is cleared.
- When a plated walker reaches 25 or more, `shed_cb` is now also called once, on the first crossing. The existing call on every wound at 50 or more is unchanged.
- So the cost is one extra GDScript call per plated walker per life, at the 25 crossing.

**GDScript, `crowd.gd` `_shed_plate`:**

- **Below 50:** the call sets the `knocked` meta and calls `elite_art.knock(...)`. It skips the Abbey Guard (helm and gorget stay on) and Elites (they wear no plate).
- **At 50:** `shatter(..., 3 if knocked else 0)`. Five pieces still come off in all, whether or not the guard crossed 25 first.
- `recruit` clears the meta.

**`stage.gd`:**

- `knock()` throws shards 0–2 through the same litter pool. That pool keeps `LITTER_MOST = 60` and `LITTER = 7` s.
- The shield and its pauldron fall to the man's left and the hat behind him.

**Residents (`street_armour.shed`):** the same rule, driven by the meta. Healed under 25, the meta clears so the hat can be knocked off again, as natively.

**The Abbey Guard** still sheds `shatter(…, 0)` at 50. It throws the five Watch pieces, as it did in round 1, but those pieces now include the Watch's chevron shield.

- **Follow-up, if the owner minds:** the Abbey's own shield pieces need their own shard keys. Adding them would change pools, so I left it.

## Measured shares

These come from the gallery (`--elite-gallery=armour` probe) on the closed ink mask:

- black is L < 62;
- bone is L > 175;
- teal is measured by chroma;
- "largest" is the largest unbroken black shape.

Each value is the mean of five poses and yaws. **New damaged** is measured on the two rows without fallen pieces.

| Column | 13 m black / bone / grey / teal, largest | 34 m | 55 m | 70 m black / bone / grey / teal |
|---|---|---|---|---|
| Bare guard | 39 / 4 / 57 / 0, 22 % | 62 / 4 / 34 / 0, 50 % | 74 / 4 / 23 / 0, 67 % | 78 / 5 / 17 / 0 |
| Round 1 whole | 61 / 20 / 17 / 2.0, 51 % | 77 / 9 / 13 / 1.9, 75 % | 77 / 6 / 16 / 1.6, 73 % | 79 / 7 / 13 / 1.2 |
| **New whole** | **62 / 19 / 16 / 2.9, 53 %** | **77 / 8 / 13 / 2.7, 72 %** | **75 / 9 / 14 / 2.3, 71 %** | **76 / 8 / 14 / 2.1** |
| Round 1 damaged | 61 / 21 / 17 / 1.0, 50 % | 77 / 9 / 13 / 1.0, 69 % | 77 / 8 / 15 / 0.6, 70 % | 77 / 7 / 16 / 0.7 |
| **New damaged** | **55 / 31 / 14 / 0, 38 %** | **69 / 16 / 15 / 0, 64 %** | **72 / 8 / 21 / 0, 65 %** | **73 / 7 / 20 / 0** |

How this compares with the woodcut targets:

- **Teal on the whole plate** rose from about 2 % to 2.1–2.9 %, inside the 2–5 % band at every distance.
- **New damaged at 34 m** is inside every target.
- **New damaged at 13 m is over the bone target:**
  - bone is 31 % (target 8–20 %);
  - black is 55 % (target 60–80 %);
  - the largest black shape is 38 % (target 40 % or more).
- The pale cap is the damage read. It is about a quarter of the figure from above.
  - I narrowed it from radius 0.47 to 0.40, ringed it in black hair, and widened its seams. That brought 34 m from 20 % to 16 % bone.
  - Making it smaller still would read as a pale crown in a black brim, a different hat rather than no hat.
  - **This is the owner's call.** If 13 m must be inside 20 %, the cap would have to print grey.
- **New damaged at 55 m** has grey at 21 %, one point over.

## Draw surfaces and triangles

| Mesh | Surfaces, round 1 → new | Triangles, round 1 → new |
|---|---|---|
| `plate0` | 2 → 2 (`dark` + `marks`) | 2767 → 2756 |
| `plate1` | 2 → 2 (`dark` + `marks`) | 2569 → 2214 |
| `shard0` | 2 → 2 | 102 → 120 |
| `shard1` | 2 → 2 | 40 → 572 |
| `shard2` | 2 → 2 | 898 → 808 |
| `shard3` | 2 → 2 | 516 → 516 |
| `shard4` | 2 → 2 | 50 → 50 |

- **Surfaces:** no surface is added. The cap was first cut in the `pale` block, which gave `plate1` three surfaces. It is now flat `marks` over `dark` hair, so the count stays at two.
- **Triangles:** the worst case for the plates is still about 133k (48 × `plate0`).
- **Loose pieces:** the litter pool is unchanged at 60. Its worst case is about 48k triangles, all hats, against about 54k before.
- **Calls:** one extra `shed_cb` call per plated walker per life.

## Sheets

**Owner sheet:** `gods/builds/looks/plates_rework2.jpg` (0.85 MB, 1500 × 3362, big labels).

- It shows Round 1 and New, whole, damaged and shed, at 13 m and at 34 m enlarged 2× with nearest-neighbour pixels.
- The takes are from a real rendered First Night (`--endless-check --first-night=0 --first-night-check --look-guard --seed=43`, 1920 × 1080, hidden desktop).
- The guard is the Gatewarden's own guard, held still 6 m out of the gate under the Hourglass, with the HUD off.
- Round 1's columns use round 1's meshes and stand round 1's pennant back in.

**Evidence in `gods/builds/art15b/`:**

- `plates_gallery_13m.jpg`, `_34m.jpg` (2×), `_55m.jpg` (3×) and `_70m.jpg` (3.5×):
  - columns: bare guard, Round 1 and New, each whole, damaged and shed;
  - rows: five poses and yaws, including from behind;
  - fallen pieces lie by rows 1, 3 and 5.
- `plates_first_night_y0.jpg` and `plates_first_night_y1.jpg`: every First Night take, at headings 0.46 and 2.55, whole, damaged and shed, at 13, 34 and 55 m.
- `plates_first_night_frame_new_whole_34m.jpg` and `plates_first_night_frame_new_damaged_34m.jpg`: full frames.
- `plates_probes.diff`: the two probes, which are the gallery's armour page and `--look-guard` in `check_night.gd`.
  - Both are removed from the tree.
  - The round-1 meshes came from a temporary `street_meshes_was.gd`, which is deleted along with its `.uid`.

All sheets were checked at full size.

**At 34 m:**

- **Whole:** the chevron is the one bright thing on the man, wherever the shield faces the camera. Seen from behind, the shield is under his body, as in round 1.
- **Damaged:** a pale quilted cap where the black hat was, no teal on him, and the hat and the chevron shield lying in the street beside him. It reads at a glance from the front and from behind.
- **At 55 m and beyond:** the cap closes to a lighter grey head. The missing teal and the pieces on the ground carry the read.

## Checks

Run headless on this tree after the probes were removed, each through `tests/run_tests.ps1` with `-LockWaitSeconds 600`:

| Check | Arguments | Result line | Time | SCRIPT ERROR |
|---|---|---|---|---|
| `import` | | PASS import (run again after the last edit) | 252 s (mostly lock wait) | 0 |
| `run_checks` | | `CHECKS_QUICK checks=138 failures=0` | 1.4 s | 0 |
| `endless` | `--endless-check --seed=43` | `ENDLESS_FLOW checks=359 failed=0` | 36.4 s | 0 |
| `endless` | `--endless-check --first-night=0 --first-night-check` | `FIRST_NIGHT_CHECK checks=61 failed=0` | 269 s (mostly lock wait) | 0 |
| `endless` | `--endless-check --town-check` | `TOWN_FLOW checks=29 failed=0` | 14.3 s | 0 |
| `endless` | `--endless-check --boss-review` | `BOSS_REVIEW checks=623 failed=0` | 21.3 s | 0 |
| `endless` | `--endless-check --area=abbey --church-check` | `ENDLESS_CHURCH checks=6 failed=0` | 12.4 s | 0 |

`run_checks` and `endless` (seed 43) are the quick and Endless checks the native rebuild calls for. Both ran on the rebuilt DLLs.

The rendered probe takes also passed with 0 SCRIPT ERROR: the gallery (`GALLERY_DONE`) and the First Night (`PASS endless`, `LOOK_KNOCK knocked=true live=3`, `LOOK_SHED role=unplated plated=false live=2`).

## Art needed

None for this pass.

- If the owner wants the shed state to show the Watch's coat under the plate rather than the `unplated` robe, that is a new figure state.
- If the Abbey should drop its own cross shield rather than the Watch's, that needs new shard keys.

## Opus review (18 December 2026)

`looks/plates_rework2.jpg` was checked at full size and is kept.
- **Whole:** a bigger teal chevron.
- **Damaged:** at 13 m and at 34 m the damage reads by loss. The kettle hat and the chevron shield lie on the street beside him, and a pale cap is left on his head.
- **The grey hunter pennant** is gone from the Watch.

**Rules, read in the diff:**
- **The new call at 25 changes no rule.** `crowd.gd` `_shed_plate` below 50 only sets the `knocked` meta and lays the three loose pieces. `knock()` places them deterministically with `sin`, and draws no dice.
- **At 50 the old path runs unchanged,** throwing only the pieces still on him.
- **The Gatewarden's guard** (plated flag, no meta) is now knocked at 25 too. He still never sheds at 50, as before.
- **The pennant is skipped only at draw time,** for Watch roles. Who carries it is unchanged.

**Small known gaps:**
- The native `knocked` flag is not reset when a pooled walker is recruited. A reused plated walker whose first wound jumps straight past 25 shows plate1 without the pieces falling. That is rare, because plate cuts every gain to a fifth.
- The Abbey Guard sheds the Watch's pieces, including the chevron shield, as in round 1.
