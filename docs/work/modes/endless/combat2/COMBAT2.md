# COMBAT2 Handover — Elite/Boss World Bars, Draw Order Over Swarm, Violent Gorge

Branch: `combat2` (worktree `C:\Users\Home\Documents\plaag-n2`, cut from `horde`).
Mode: **Endless** (Godot 4.6.3, GDScript + GLSL shaders).
Lane constraint: **code only, no shell, no art created or altered, uncommitted**.

---

## What is done

### 1. Elite, Anointed, Journeyman, and Church world-space bars above the head

**Root cause:** Elites are `CrowdPerson`s (`p.band.kind == "elite"`) whose figures are 4.5–5.7 m tall and leaned back by `LEAN = 0.46` rad (`Basis(Vector3.RIGHT, -0.46)`). Previously `crowd.bitten_near()` returned them alongside ordinary townsfolk and `WorldOverlay._draw_crowd()` placed their bar at `feet + Vector3.UP * 2.6`, which projected straight onto their chest/belly in the 62° orthographic camera (and could also be slot-dropped when overlapping crowd bars). Similarly, Church `Encounter.Soul` bosses (Inquisitor, Bell of Saint Roch ringer, Archangel) sat in `"townsfolk"` and used `HEAD_HEIGHT = 2.75` inside their tall bodies, and Journeymen had no world-space bar at all.

**Changes:**
- `scripts/modes/endless/elites/play.gd`:
  - Added `HEAD_HEIGHT` per-kind local head tops (4.25–5.15 m before `SIZE[kind]`) and `LEAN := 0.46`.
  - Added `static func head_anchor(feet: Vector3, kind: String, anointed := false) -> Vector3`, computing `feet + Vector3(0.0, h * cos(LEAN), -h * sin(LEAN))` from each Elite's own `HEAD_HEIGHT[kind] * SIZE[kind]`, plus `1.15 * Anoint.SIZE[kind] * SIZE[kind]` when Anointed so the bar clears the Anointed glory rays.
- `scripts/modes/endless/crowd.gd`:
  - Excluded `p.band.kind == "elite"` from `bitten_near()` so Elites never receive an ordinary chest-level crowd bar.
  - Added `elite_bars() -> Array` returning `[head_anchor, infection_share, alpha, struck_until, anointed]` for every living worn Elite/Anointed that has been bitten or recently struck.
- `scripts/modes/endless/church/encounter.gd`:
  - Added `Soul.bar_anchor() -> Vector3` returning the leaned top-of-head world anchor for `inquisitor`, `ringer`, `archangel`, `link`, and ordinary Church followers.
- `scripts/ui/world_overlay.gd`:
  - Added `ELITE_BAR := Vector2(44, 5)`, `ANOINTED_BAR := Vector2(54, 6)`, and `JOURNEYMAN_BAR := Vector2(54, 6)` (all `bar.y > 4.0`, so `_cut_bar()` gives them the crisp parchment-backed ink frame).
  - Updated `_draw_crowd()` to draw `host.elite_bars()` **last** (on top of crowd, prey, siege, and band bars), never slot-dropped, upright to the camera with `- Vector2(0.0, 10.0)` screen margin above `head_anchor`.
  - Updated `_draw_bars()` to call `body.bar_anchor()` when present (fixing Church bosses/followers) with `- Vector2(0.0, 8.0)` screen margin.
  - Updated `_draw_boss_emblem()` (which draws after `_draw_crowd()`) to check `is_position_behind(head)` on the actual projected anchor and draw `JOURNEYMAN_BAR` directly below the Cleanse Shield emblem above a bitten Journeyman's head.
  - **HUD top boss bar untouched** (`hud.gd` not edited).

### 2. Bosses, Elites, Church bosses, and their attack telegraphs on top

**Design decision on draw order & house/roof occlusion:**
- **Opaque geometry depth (`lift`):** In Plaag's orthographic camera, `ink_titan.gdshaderinc` shifts view depth toward the camera via `at.z += lift` without moving screen XY. Living bosses and Elites previously used `OVER_RATS = 0.5` (bosses) and `1.5` (Elites), which lost depth tests against Colony rats on corpse heaps (~1.5 m), `OVER_BODIES = 1.6`, and `OVER_CROWD = 4.2` bursts/crowd.
  - Raised Exterminator / Journeyman `OVER_RATS` to `5.2` (`scripts/modes/endless/bosses/figure.gd`), Elite `OVER_RATS` to `5.0` (`scripts/modes/endless/elites/stage.gd`), Church default `lift` to `4.8` (`scripts/modes/endless/church/knife.gd`, Archangel keeps `16.0`), Rat-catcher hound `lift` to `2.2` (`scripts/modes/endless/bosses/hound.gd`), and boss tokens (`block_mark`, `trap`, `lantern`, `bottle`, `fume`, `note`, `axe`) to `Layers.OVER_CROWD + 0.4` (`4.6`, `scripts/modes/endless/bosses/marks.gd`).
  - Added `instance uniform float lift_scale = 1.0;` to `shaders/ink/ink_titan.gdshaderinc` (`at.z += lift * lift_scale;`) and `shaders/ink/enemy_edge.gdshaderinc` (`view.z += lift * lift_scale;`), then set `lift_scale = 0.0` on dead Elites (`elites/stage.gd:fall()`) and dead hounds (`bosses/hound.gd:_on_died()`). Because living and fallen Elites share `inks[kind]`, `lift_scale` lets fallen corpses lie down on the street under the gorging swarm while living Elites of the same kind stay lifted.
  - Fixed first-frame lift on newly spawned bosses (`bosses/figure.gd`) and Elites (`elites/stage.gd`): initialized `lift` to `OVER_RATS` on spawn and added `_looked` / `looked` flags so `_look_out()` always runs on the first pose rather than waiting up to 3 ticks (`tick % 4 == 0`).
- **Houses / roofs choice:** Preserved the game's existing `_look_out()` raycast behavior in `bosses/figure.gd` and `elites/stage.gd` — when a house stands between the camera and an Exterminator or Elite, it lifts to `OVER_HOUSE = 11.0`; otherwise it stays at `OVER_RATS` (5.2 / 5.0), cleanly above rats, corpses, blood, crowd, and street clutter without popping over roofs it is not behind. Church light and `vfx_area` telegraphs keep their existing roof-hatching behavior (`roof = 3.6` in `vfx_area.gdshader`).
- **Stencil & post-page render priority (zero visual look changes):**
  - `scripts/modes/endless/church/cast.gd`: Switched Church body/rim shaders in `cut()` to `ink_exterminator.gdshader` and `ink_exterminator_rim.gdshader` with `rim_pixels = 0.0` (identical visual look, adds `stencil_mode write, 2` so Colony marks and ground telegraphs never paint over Reliquary, Inquisitor, Bell of Saint Roch, or Archangel).
  - `scripts/modes/endless/bosses/foundry.gd` & `scripts/modes/endless/elites/foundry.gd`: Raised far-view `_print()` `render_priority` from `1` to `5` (above `VEIL=1`, `MARK=2`, `SIGN=3`, `CUT=4`, and below `TELEGRAPH=6`).
  - `scripts/style/enemy_edge.gd`: Raised `EnemyEdge.edge()` (bosses, hounds, Elites only; Prey stays at `ORDER = 2`) to `BOSS_ORDER = 5`.
  - `scripts/modes/endless/bosses/executioner.gd`: Passed `Marks.over_crowd(self)` to both `Marks.stroke()` calls (`score` and `edge` swing arc).
  - `scripts/modes/endless/elites.gd`, `scripts/modes/endless/bosses/hunt.gd`, `scripts/vfx/vfx_areas.gd`: Tagged all boss and Elite `DangerZone`s with `meta(&"priority_telegraph", true)`. In `vfx_areas.gd:_telegraphs()`, priority telegraphs are submitted **first** (never dropped by `CAP_TELEGRAPHS = 56`) and priority lasting hazards (`left < 0.0`, e.g., Torchbearer trail, Leper cloud, Knight wall) bypass `LASTING_REACH` culling.
  - `scripts/modes/endless/church/light.gd`: Changed `render_priority` from `3 + over` (which put regular Church attacks at `3`, below `CUT = 4`, and ward casts at `6`) to `Layers.TELEGRAPH` (`6`) for all Church light telegraphs — cleanly over Colony marks/cuts/veils, cleanly under `stencil = 2` bosses/elites/Church figures, and cleanly under the Lead Rat's outline (`LeadFigure.ORDER = 7`).
  - `shaders/church/light.gdshader`: Changed line 226 so `WARN` rims (`band`, `halo`, `core`, `cut`) are not multiplied out by `(1.0 - standing)` (which previously erased Church warning outlines over black Giant rats / Rat King / Shrouds); interior ground hatching still yields to `standing`, and bosses/elites remain cleanly on top via `stencil_mode read, compare_not_equal, 2`.

### 3. Violent gorge on big targets (+20% speed boost for 5 s, probe metric)

- **Big body definition (`meals >= 3`):** `LeadRat.is_big_corpse(corpse)` checks `max_meals >= 3` (property or meta), falling back to `Colony.meals_left(corpse) >= 3`.
  - Matches: **dog** (3 meals), **pig** (4 meals), **Siege Cow** (6 meals), **Elite** (4 meals), **Anointed** (5 meals), and any **Exterminator / Journeyman remains** if they leave a `"corpses"` node with 3+ meals. (Currently Exterminators play a 1.3 s death pose and `queue_free()` without spawning a `"corpses"` node; leaving reward/death flow untouched to avoid colliding with the parallel Exterminator reward lane, `is_big_corpse()` will automatically pick them up if remains are added.)
  - Excludes: ordinary townsfolk (1), pigeons/chicks (1), hens/roosters/cats (2), and terriers (2, no `max_meals` property).
- **Multi-meal Elite corpses:**
  - `scripts/modes/endless/crowd_corpse.gd`: Updated `take_meal()` to decrement `meals_left -= 1`, marking `eaten = true` and removing from `"corpses"` only when `meals_left <= 0`, while calling `colony.on_corpse_consumed(global_position)` per meal (matching `prey.gd:Meal.take_meal()`).
  - `scripts/modes/endless/crowd.gd:_fall()`: Sets `meal.max_meals` and `meal.meals_left` to `5` for Anointed Elites, `4` for Elites, and `1` for ordinary crowd people. (`elites/stage.gd:373` already waits for `d.meal.eaten` before sinking the fallen Elite.)
- **Violent bite feel & signal (`scripts/game/lead_rat.gd`, `scripts/game/game_feel.gd`, `scripts/modes/endless/colony.gd`):**
  - Added `GameFeel.Stop.GORGE` to `enum Stop` and `GameFeel.hitstop()` allowlist in `scripts/game/game_feel.gd` (still gated by `UiKit.reduce_motion()`).
  - Added `signal violent_bite(at: Vector3, strength: float)`, constants `BIG_CORPSE_MEALS := 3`, `BIG_GORGE_DURATION := 5.0`, `BIG_GORGE_SPEED_BONUS := 0.20`, and `var big_gorge_left := 0.0` on `LeadRat` (kept strictly local to gorge & speed code).
  - Added `trigger_violent_bite(at: Vector3, pull_dir: Vector3, strength := 1.0)`: refreshes `big_gorge_left = 5.0`, triggers `GameFeel.hitstop(..., GameFeel.Stop.GORGE)`, heavier `GameFeel.shake_camera` (`0.30 * power`), `GameFeel.punch_camera` (`0.34 * power`), `cam.lunge(1.55 * power)` (all respecting `Reduced motion` and `Screen shake`), plays existing `"gore"` VFX at `2.2 * power` as stand-in, and emits `violent_bite(at, strength)`.
  - Amplified head-wrench rotation (`1.35x`, calm when `UiKit.reduce_motion()`) while tearing a big body; fires `trigger_violent_bite` on each tear beat (`strength = 1.0`), on snatch (`1.0`), on final/touch meal (`1.35`), and in `scripts/modes/endless/colony.gd:gorge_near()` if a nearby big corpse is eaten alongside a small one.
  - Cleared `big_gorge_left = 0.0` in `_die()`.
- **+20% movement speed boost for 5 s (`scripts/modes/endless/lead_rat.gd`):**
  - Applied in `street_pace()`: multiplies by `1.0 + (BIG_GORGE_SPEED_BONUS if big_gorge_left > 0.0 else 0.0)` — uses the existing speed modifier path (also read by `scripts/modes/endless/colony.gd:_sync_params()` so followers keep pace), refreshes to `5.0 s` on every big-body bite and while gorging, and never stacks past `+20%`.
  - Decremented `big_gorge_left` in `LeadRat._physics_process()` and in the early-return `movement.step(delta)` branch of `scripts/modes/endless/lead_rat.gd`.
- **Probe metric (`scripts/modes/endless/probe.gd`):**
  - Added `"big_gorge_left": snappedf(float(game._rat.big_gorge_left), 0.01)` to `ENDLESS_SAMPLE`.

---

## Numbers & verification commands for Opus

No shell was available in this lane, so **none of these have been executed yet**. Please run from `C:\Users\Home\Documents\plaag-n2`:

```powershell
$env:GODOT_EXE = 'C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe'

# 1. Quick regression suite (parses all scripts/shaders, runs core checks)
./tests/run_tests.ps1

# 2. Endless determinism / health checks on seeds 43 and 57
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=57')

# 3. Headless bot probe checking ENDLESS_SAMPLE includes big_gorge_left and zero script errors
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 340 -Arguments @('--endless-probe', '--bot', '--build=carrion', '--seed=43', '--limit=315')

# 4. Rendered visual checks (run one at a time, exclusive):
#    (a) Journeymen bars + boss draw order over swarm
./tests/run_tests.ps1 -Check endless -Rendered -TimeoutSeconds 240 -Arguments @('--endless-probe', '--journeymen-film', '--seed=43')
#    (b) Church bosses (Reliquary, Inquisitor, Bell, Archangel) bars, stencil, and light telegraphs over black rats
./tests/run_tests.ps1 -Check endless -Rendered -TimeoutSeconds 240 -Arguments @('--endless-probe', '--church=inquisitor,bell,reliquary', '--church-film', '--church-rats=250', '--seed=43')
#    (c) Raid / Ward casts (Exterminator & Church telegraphs + boss figures on top)
./tests/run_tests.ps1 -Check endless -Rendered -TimeoutSeconds 240 -Arguments @('--endless-probe', '--raid=executioner', '--seed=43')
#    (d) Elites, Anointed, and big-body gorge in a live run (watch frames around elite spawns & pig/dog/cow gorges)
./tests/run_tests.ps1 -Check endless -Rendered -TimeoutSeconds 340 -Arguments @('--endless-probe', '--bot', '--build=carrion', '--seed=43', '--limit=210', '--film=75,95,120,150,180')
```

**Expected results:**
1. `./tests/run_tests.ps1`: PASS, exit 0, zero parse/script/shader errors or warnings in touched files.
2. `--endless-check` on seeds `43` and `57`: PASS, exit 0.
3. `ENDLESS_SAMPLE` JSON contains `"big_gorge_left": <float >= 0.0>` (non-zero when ending during/within 5 s of gorging on a dog/pig/Siege Cow/Elite, `0.0` otherwise).
4. **Rendered films / manual playtest checks:**
   - **Elite & Anointed bars:** Appear crisp and upright **above** each Elite's head/hat (and above the Anointed's glory rays), never inside the chest/torso, always readable on top of swarm & crowd bars.
   - **Journeyman & Church bars:** Journeyman bar sits above its head directly under the Cleanse Shield emblem; Inquisitor / Bell ringer / Archangel / bearer bars sit above their heads, not inside their bodies. HUD top boss bar unchanged.
   - **Draw order:** Exterminators, Journeymen, Elites, Anointed, Church bosses, and all their attack telegraphs (`DangerZone` circles/arcs/lanes, Church `Light` patches, Executioner `block_mark`/swing `edge`, Doctor `bottle`/`fume`, Catcher `bait`/`lantern`, Piper `stave`/`note`) draw cleanly on top of Colony rats, corpses, blood, crowd, and Colony marks; Lead Rat outline remains on top of telegraphs; fallen Elites and fallen hounds drop back to street depth (`lift_scale = 0.0`) so rats swarm on top of their bodies while gorging.
   - **Violent gorge:** Standing on a dog, pig, Siege Cow, or fallen Elite triggers heavier hitstop + camera shake/punch/lunge + stronger head-wrench + extra gore on each bite and emits `LeadRat.violent_bite(at, strength)`. Moving away gives a smooth +20% speed boost for 5.0 s (refreshing to 5.0 s on another big bite, never stacking past +20%). With **Reduced motion** ON, hitstop, camera shake/punch/lunge, and extra head-wrench are all suppressed while `violent_bite` and the +20% speed boost still work; with **Screen shake = 0**, camera shake/punch/lunge are suppressed while hitstop and speed boost still work.

---

## What is not done

- **No Godot execution or film inspection** (no shell available in this lane).
- **Red glow art for violent gorge bites** is intentionally not drawn; `LeadRat.violent_bite(at: Vector3, strength: float)` is emitted for Opus to hook the woodcut red glow effect onto (currently existing `"gore"` VFX runs as stand-in).
- **Exterminator remains:** Exterminators currently vanish after their 1.3 s death animation without leaving a `"corpses"` node (and Exterminator death/reward flow is adjacent to the parallel lane). `LeadRat.is_big_corpse()` already supports them automatically if a `max_meals >= 3` remains node is added later.

---

## Hooks in files outside combat2's immediate area

All edits to shared files were kept minimal and local. **Untouched parallel-lane files:** `hud.gd`, `gnaw_menu.gd`, `gnaw_swarm.gd`, and all Exterminator reward code.

| File | Local hook / change |
|---|---|
| `scripts/ui/world_overlay.gd` | Added `ELITE_BAR`/`ANOINTED_BAR`/`JOURNEYMAN_BAR`, drew `host.elite_bars()` last in `_draw_crowd()`, added Journeyman world bar in `_draw_boss_emblem()`, used `body.bar_anchor()` in `_draw_bars()`. |
| `scripts/game/game_feel.gd` | Added `Stop.GORGE` to `enum Stop` and `hitstop()` allowlist. |
| `scripts/game/lead_rat.gd` | Strictly local to gorge & speed: `signal violent_bite(at, strength)`, `BIG_*` constants, `big_gorge_left` timer, `is_big_corpse()`, `trigger_violent_bite()`, `_update_feeding()`, `_snatch()`, `_die()`. |
| `scripts/modes/endless/lead_rat.gd` | Strictly local to speed: `+20%` gorge multiplier in `street_pace()` and `big_gorge_left` tick in early-return `movement.step()` branch. |
| `scripts/modes/endless/colony.gd` | `gorge_near()` refreshes/triggers violent bite when a nearby big corpse is eaten. |
| `scripts/modes/endless/probe.gd` | Added `"big_gorge_left"` field to `ENDLESS_SAMPLE`. |
| `scripts/vfx/vfx_areas.gd` | `_telegraphs()` orders `priority_telegraph` zones first and skips `LASTING_REACH` culling on priority lasting hazards. |
| `scripts/style/enemy_edge.gd` | Raised `edge()` `render_priority` to `BOSS_ORDER = 5` (Prey remains at `ORDER = 2`). |
| `shaders/ink/ink_titan.gdshaderinc` | Added `instance uniform float lift_scale = 1.0;` (`at.z += lift * lift_scale;`). |
| `shaders/ink/enemy_edge.gdshaderinc` | Added `instance uniform float lift_scale = 1.0;` (`view.z += lift * lift_scale;`). |
| `shaders/church/light.gdshader` | Kept `WARN` outline (`band`, `halo`, `core`, `cut`) visible over dark `standing` rats/Giants while preserving `stencil = 2` cutout for bosses/Elites. |

---

## Art needed

Only Opus draws (woodcut ink style per the `woodcut-art` skill; hard-edged vermilion/black/bone cuts at 12 fps, no soft alpha glows or bloom):

1. **Violent Gorge Red Glow / Tear Burst** — hooked to `LeadRat.violent_bite(at: Vector3, strength: float)`:
   - **What the player must read at a glance:** Each bite on a big body (dog, pig, Siege Cow, fallen Elite/Anointed) is visibly fiercer and redder than an ordinary nibble, and signals that the 5 s +20% gorge rush is active/refreshed.
   - **Poses / frames (at 12 fps, 3–4 frames total, ~0.25–0.33 s):**
     - `violent_bite_0` (impact frame): tight ragged vermilion cut-out ring + sharp jagged tear rays radiating around the bite point, crisp bone teeth/nick highlights inside the vermilion so it pops over both black rats and parchment ground.
     - `violent_bite_1` (peak flare): wider crimson/vermilion woodcut flare (~1.4× scale) with bold cross-hatched red edge strokes and outward-thrown splatter wedges.
     - `violent_bite_2` (recede): broken vermilion arcs and scattered ink flecks separating outward.
     - `violent_bite_3` (optional finish): thin vermilion rim ticks dissolving cleanly into the existing `"gore"` splatter.
   - **Size in world metres:** Base diameter **2.4–3.2 m** at `strength = 1.0`, scaling up to **~4.0 m** on the climax finishing bite (`strength = 1.35`), so it frames a dog/pig/Siege Cow/fallen Elite (bodies are 1.8–3.8 m across) and stands clearly beside the Lead Rat (~1.2 m long) and swarming followers (~0.6 m).
   - **Layering:** Should print on `VfxLayers.CUT` (`4`) or `VfxLayers.MARK` (`2`) / solid `OVER_CROWD` (`4.2`), respecting `stencil = 2` so living bosses/Elites stay cleanly on top and never obscuring `TELEGRAPH` (`6`) warnings or the Lead Rat outline (`7`).
   - **Optional subtle rush cue (for the 5 s speed window):** If desired while `lead.big_gorge_left > 0.0`, a subtle woodcut crimson wake/trail tick behind the Lead Rat's feet (1.0–1.4 m long, 2 alternating frames at 12 fps, suppressed or static under Reduced motion) so the player can feel when the 5 s +20% boost expires without adding HUD text.
2. *(Optional / future)* **Exterminator remains corpse pose** — if Exterminators are later given a persistent remains corpse (`meals >= 3`), it will need a lying/fallen woodcut pose per hunter (~3.2–3.8 m long on the ground, `lift_scale = 0.0`); no code change will be needed in `LeadRat` because `is_big_corpse()` already handles any `"corpses"` node with `max_meals >= 3`.

---

## Opus review (2026-12-05)

- Ran: `--endless-check` seeds 43 and 57, the quick suite, a 315 s carrion bot run and a rendered carrion bot film (`--film=75,95,120,150,180`) at 1920x1080, hidden. All pass.
- Fixed: `lift_scale` was an instance uniform in both `ink_titan.gdshaderinc` and `enemy_edge.gdshaderinc` at different indices. An enemy carries both, so Godot logged "More than one material in instance export the same instance shader uniform" every frame (3115 in one film). Both now pin `edged : instance_index(0)` and `lift_scale : instance_index(1)`. Any new instance uniform on enemies must take a fixed index too.
- Changed: a town band's group bar (the skull and segments, drawn for bands away from the Lead Rat) sat over the band's middle and cut through the bodies in front. Crowd now tracks `band.back`, the living member farthest from the camera, and the bar goes over his head (`world_overlay.gd`).
- Added `violent_bites` to ENDLESS_SAMPLE. The carrion bot on seed 43 lands 4 in 315 s; it rarely stands still on a big body.
- Frames: `films/combat2_t120_band_bar.jpg` and `films/combat2_t180_elite_on_top.jpg`.
- Art still to do (FIXES lane): the red on `violent_bite`.
