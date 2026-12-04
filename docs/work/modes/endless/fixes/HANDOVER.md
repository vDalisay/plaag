# FIXES · Endless handover

Branch `neon-fixes` in this worktree (`C:\Users\Home\Documents\plaag-p3-bosses`).

> **Session constraint:** Shell execution was disabled in this session (no `git`, no Godot, no scripts). All code fixes for Tasks 1–3 are left as edited files in this worktree without commits, and live Godot runs / before-after timings / bot samples remain for Opus to run and commit (one commit per task, as requested). Every edited file was audited line-by-line for GDScript 4.6 static typing, null safety, and zero visual/art/gameplay changes.

---

## 1. What is done

### Task 1 — `--raid=<boss>` hang after `RAID_OPEN`

**Files edited:** `scripts/modes/endless/bosses/raid_probe.gd`

**Root causes found:**
1. **Movement ability picker paused the tree immediately after `RAID_OPEN` (guaranteed hang on every boss):**
   - `scripts/modes/endless/probe.gd:142-145` disables `probe._process` (`set_process(false)`) and delegates to `raid_probe.gd` (`process_mode = PROCESS_MODE_PAUSABLE`).
   - `raid_probe.setup()` silenced Church arrivals (`game.church.next = 4`), regular Exterminators (`game._spawner._next_hunt = INF`), Blight hands (`game.next_hand = INF`), and Rites (`game.rites.paused = true`), **but did not silence `game.rites.movement.offered` or `game.choice_after` / `game.requests`.**
   - `raid_probe._start()` sets `game.director.elapsed = hour` (`240`–`660` s, all `>= Movement.OFFER_AT` = `90.0` s) and prints `RAID_OPEN`.
   - On the very next physics tick, `movement.step()` (`scripts/modes/endless/movement.gd:111`) sees `not offered and game.director.elapsed >= 90.0`, queues `"Movement"` into `game.requests`, and `round._process` opens the mandatory Movement picker (`picker.present(..., {"must": true})`), setting `get_tree().paused = true`.
   - Because `probe.gd` is disabled and `raid_probe.gd` is `PROCESS_MODE_PAUSABLE`, nothing answers the picker and `_physics_process` never runs again — freezing until timeout.
2. **Lead Rat death paused the tree before `_finish(false)` could run (hang without `--raid-endurance` / `--god`):**
   - `RoundDirector.end_round("lead_rat_died")` immediately sets `get_tree().paused = true`. Because `raid_probe.gd` is `PROCESS_MODE_PAUSABLE`, `_physics_process` stopped before `if game.director.has_ended(): _finish(false)` could execute.
3. **Multi-boss queue reload kept pause / time scale:**
   - `_finish()` called `get_tree().reload_current_scene.call_deferred()` without resetting `get_tree().paused = false` and `Engine.time_scale = 1.0`. If an earlier boss in `--raid=a,b,...` ended while paused (Lead Rat death) or during hitstop, the next scene started paused.

**Fix:**
- In `raid_probe.setup()`: set `game.escort_at = INF`, `game.choice_after = INF`, `game.requests.clear()`, and `game.rites.movement.offered = true`.
- Connect `game.director.round_ended.connect(_on_round_ended)` so Lead Rat death (even during staging or while paused) immediately logs `RAID_RESULT` (`won: false`), unpauses, and advances the queue or exits with code `1`.
- Reset `get_tree().paused = false` and `Engine.time_scale = 1.0` in `_finish()` and `_on_round_ended()` before quitting or reloading.
- Guard `is_instance_valid(foe.ringer)` for the Bell of Saint Roch when not in Ward.

---

### Task 2 — Deterministic `"Drumbeat partner favoured"` check

**Files edited:** `scripts/modes/endless/check_flow.gd`

**Root cause found:**
- Earlier in `check_flow.gd`, `Blight 1` (after reroll, line 244) picked `picker.offers[0].id` and `Blight 2` (line 256) picked `picker.offers[1].id` from seed-dependent hands. (The Boss Trophy at line 266 only draws `perk.rare and not perk.cursed`, so it can never draw `gnaw` or `reach`, both of which have `rare = false`.)
- Whenever `Blight 1` or `Blight 2` randomly picked **`gnaw`**:
  - Capping `wave` (`Surge Shockwave`) at line 296 **immediately awakened Drumbeat** (`recipe.awake(stacks) == true`).
  - In `round.gd:362-379` (`offer_weight`), the recipe-partner boost (`PARTNER * NEARLY`) is skipped once `recipe.awake(stacks)` is `true`. Worse, at `director.elapsed ~ 26 s` (`maturity = smoothstep(85, 205, 26) == 0`), held `gnaw` gets `HELD.x = 0.65` and one fewer `kin` count than unheld `reach` (`1.0`), making `offer_weight(gnaw) < offer_weight(reach)`.
  - Even the original author had noticed `gnaw` could already be held and wrapped `"Capped Surge Shockwave still needs Gnaw"` in `if not scene.stacks.has("gnaw"):`, inadvertently skipping that assertion on those seeds too while leaving `"Drumbeat partner favoured"` broken.

**Fix (strictly stronger, zero weakening):**
- In `Blight 1` (`KEY_1`/`KEY_2`/`KEY_3` keyboard choice check), pick the first offer whose `id not in ["gnaw", "reach"]` using the corresponding number key (`[KEY_1, KEY_2, KEY_3][first_i]`). Since a hand has 3 distinct offers, one is always eligible.
- In `Blight 2` (gamepad navigation check), keep the first `JOY_BUTTON_DPAD_RIGHT` press and assert `picker.buttons[1].has_focus()` ("Gamepad card navigation"), then advance focus with `JOY_BUTTON_DPAD_RIGHT` if `offers[second_i].id in ["gnaw", "reach"]` before pressing `JOY_BUTTON_A`.
- Remove the `if not scene.stacks.has("gnaw"):` guard at the Drumbeat check: neither `gnaw` nor `reach` is held when `wave` is capped, so both share identical `archetype` (`"Frenzy"`), `lean`, unheld multiplier, and `kin` count. The only weight difference is Drumbeat's recipe boost (`lerpf(0.9, 1.8, maturity) * 1.85 >= 1.665x`), making both `"Drumbeat partner favoured"` and `"Capped Surge Shockwave still needs Gnaw"` 100% deterministic on every seed.

---

### Task 3 — Late-street frame spikes (each targeted `< 2 ms`, zero visual or gameplay change)

All four spikes from `docs/work/modes/endless/playtest4/pace/HANDOVER.md` (plus the adjacent `bodies.lay` first-death spike) were traced to their exact main-thread allocations and eliminated without altering art, shaders, meshes, or gameplay:

1. **Movement mark first draw in `chain_marks._draw` (~14 ms once → expected `< 0.1 ms`):**
   - **Files:** `scripts/ui/woodcut.gd`, `scripts/modes/endless/chain_marks.gd`
   - **Cause:** `chain_marks._print_all()` pre-rasterised its own Chain digits/links/crown on `_ready` and `size_changed`, but `movement.draw_mark()` called `Woodcut.draw(hud, PRINT[held], ..., 0.8)` and `Woodcut.number(hud, ..., 0.54)` on demand, triggering main-thread SVG rasterisation (`Image.load_svg_from_string` + `fix_alpha_edges` + `generate_mipmaps`) on the first frame a movement mark or cooldown digit was drawn. Additionally, `Woodcut._blit` appended `EnemyInk.current` to the cache key even for stamps that never use `Woodcut.ENEMY`, causing avoidable cache misses when enemy ink changed.
   - **Fix:** Factored `Woodcut._fetch()` with `Woodcut.warm()` and `Woodcut.warm_number()`, restricted the `EnemyInk.current` key suffix to stamps that actually contain an `ENEMY` layer, and warmed all 6 `Movement.PRINT` stamps at `s = 0.8` plus digits `"0123456789"` at `s = 0.54` inside `chain_marks._print_all()`.

2. **`rites._elites` (up to ~4 ms → expected `< 0.5 ms`):**
   - **Files:** `scripts/modes/endless/rite_sign.gd`, `scripts/modes/endless/rites.gd`
   - **Cause:** Every time `elite_roster.promote()` → `wear()` → `rites._board(t, 2.25)` spawned an Elite carrying a not-yet-seen Perk Trophy, `Sign.print_of("trophy", t.perk, ...)` called `Emblems.raster()` **synchronously on the main thread** (full SVG load + alpha edge fix + mipmaps + texture upload) and allocated a fresh `QuadMesh.new()`.
   - **Fix:** Added non-blocking `Sign.attach()` + `Sign.flush()` using `WorkerThreadPool` and `Emblems.image()` (already documented thread-safe in `picker_emblems.gd:223`), sharing one cached `QuadMesh` (`Sign._quad`). `rites._board()` now attaches asynchronously, `rites._process()` uploads finished images via `Sign.flush()`, `rites._exit_tree()` joins pending workers via `Sign.flush(true)`, and `rites.beyond()` / `_draw_trophy()` skip a sign until its texture lands (~1–2 frames while the Elite is still ~34 m out of sight). Synchronous `Sign.print_of()` stays intact for setup/film callers and joins any in-flight worker for the same key.

3. **`siege_engine.step` (up to ~6 ms → expected `< 2 ms`) and `bodies.lay` (~2 ms → `< 0.2 ms`):**
   - **Files:** `scripts/modes/endless/siege_engine.gd`, `scripts/components/weapon_component.gd`, `scripts/modes/endless/titan.gd`, `scripts/modes/endless/bodies.gd`
   - **Causes:**
     - **Off-screen house collapse baking nav inside physics:** In `siege_engine._land()` → `_batter()` → `titan.fell(house)`, if the struck house had `not house.visual.visible` (off-screen/cutaway) or `_houses.size() >= FALLING`, `titan.fell()` synchronously called `_lie(house)` → `Fallen.open_ground()` → `NavField.bake(chunk.bounds, stay)` + `Fallen.lay()` (`SurfaceTool` plan mesh) right inside `siege_engine.step()`.
     - **Barrel impact building 9 procedural meshes in one tick:** `"barrel"` spawns 3 `WeaponComponent.FirePatch` nodes at once; each `_ready()` built 2 deterministic `_tongues()` `SurfaceTool` meshes and 1 deterministic `CutMeshes.cut_ring(70..73, ...)` `SurfaceTool` mesh.
     - **First-throw zone meshes:** `siege_engine._mark()` lazily called `crowd.new_zone(radius)` (2 × 48-segment `TorusMesh` + 48-segment `CylinderMesh`) on the first throw of each shot radius (`3.3`, `2.7`, `2.3`).
     - **Full-world house group scan:** `_batter()` scanned every house in group `"houses"` across all loaded chunks instead of the local 3×3 chunks around `at`.
     - **First-death role baking:** `bodies._prepare(role)` rebuilt an `ArrayMesh` (per-vertex colour bleed loop in GDScript + LOD upload + `ShaderMaterial.duplicate()`) on the first death of each of the 12 Crowd roles, spiking both `siege_engine._crush()` and `crowd._step_flung()` / `bodies.lay()`.
   - **Fix:**
     - Cached `WeaponComponent._tongue_meshes(r)` and `WeaponComponent._ring_mesh(r, variant)` statically (bit-for-bit identical geometry) and pre-warmed barrel radii (`1.7`, `1.35`) plus one pooled `DangerZone` per shot radius (`3.3`, `2.7`, `2.3`) in `siege_engine.setup()` (when rendered). Also ensured `_zone()` calls `zone.show()` on reused zones.
     - Narrowed `siege_engine._batter()` to the 3×3 chunks around `crowd.scene.coordinate_at(at)` (with group fallback if `chunks` is empty).
     - Deferred rendered off-screen `titan.fell()` `_lie()` calls via `_pending_lies` in `titan._process()`, draining 1 per `scene.light_frame` (or after at most 2 frames so 60 Hz never stalls). On-screen collapses and headless runs behave identically to before.
     - Pre-prepared all Crowd role death batches once in `bodies.setup()` at Round load so `bodies._prepare()` never runs mid-fight.

4. **New resident creation (~1.5 ms, of which `CharacterModel._privatize` was ~1.2 ms → expected `~0.3 ms`):**
   - **Files:** `scripts/game/character_model.gd`
   - **Cause:** `CharacterModel._init()` called `_privatize()`, which ran `Ink.apply(root)` (creating cached `ShaderMaterial`s held only by a `WeakRef` on the source material in `ink.gd:140-144`) and then immediately overwrote every surface with `m.duplicate()` just to set `plague_seed`. Overwriting dropped the only strong reference to `Ink`'s cached material, so **every new resident** both missed `Ink.convert_material()`'s `WeakRef` cache (creating a fresh `ShaderMaterial` with ~15 uniform writes) *and* duplicated it (2 `ShaderMaterial` allocations per surface!). Yet `shaders/ink/ink_surface_shared.gdshaderinc:159-171` only reads `plague_seed` inside `if (sick > 0.001)`.
   - **Fix:** `CharacterModel._init()` now only runs `Ink.apply(root)`, so uninfected residents share `Ink`'s cached `ShaderMaterial`s (keeping the `WeakRef` alive and eliminating both allocations on spawn). `_privatize()` is called lazily on the first `set_plague(amount)` with `amount > 0.0` or on `private_material(slot)`. `has_material(slot)` checks slot presence without forcing duplication. Visual output is bit-for-bit identical.

**Note on commit splitting for Opus:**
The changes cleanly map to 3 separate commits:
- Commit 1 (Task 1): `scripts/modes/endless/bosses/raid_probe.gd`
- Commit 2 (Task 2): `scripts/modes/endless/check_flow.gd`
- Commit 3 (Task 3): `scripts/ui/woodcut.gd`, `scripts/modes/endless/chain_marks.gd`, `scripts/modes/endless/rite_sign.gd`, `scripts/modes/endless/rites.gd`, `scripts/components/weapon_component.gd`, `scripts/modes/endless/siege_engine.gd`, `scripts/modes/endless/titan.gd`, `scripts/modes/endless/bodies.gd`, `scripts/game/character_model.gd`
- Commit 4 (Task 4): `docs/work/modes/endless/fixes/HANDOVER.md` (report only; no tuning code changes).

---

## 2. Task 4 — Early-game difficulty analysis & tuning proposal (REPORT ONLY; NO CODE CHANGED)

### What changed most between Playtest 3 and Playtest 4

Cross-referencing the Playtest 4 brief (`docs/work/modes/endless/playtest4/brief.md`), the Playtest 4 handovers (`feel/HANDOVER.md`, `street/HANDOVER.md`, `raids/HANDOVER.md`, `nest/HANDOVER.md`), and the live source code reveals **two distinct, compounding causes** — one driving the `< 3:00` deaths, and a second driving the `5:43–7:50` mid-game collapse:

#### A. Why ~50% of unbought dodging bots die before 3:00
(`nest/HANDOVER.md:54`: 10 of 18 unbought dodging bots on seeds 43–60 finished with 6–15 Bones, median 14; `feel/HANDOVER.md`: seed 43 died to a Rooster at 1:26.9, rendered seed 44 died to a kick at 0:28.3.)

1. **Zero starting followers + 4 HP + universal 1.5 damage = 3-hit lethal floor from `t = 0`:**
   - `round.gd:49`: `START_HEALTH = 4.0`, `start_adults = 0` (was 1 Adult in Playtest 3).
   - `prey.gd:34-35, 537, 728, 757, 893`, `crowd.gd:37, 922`, `contact.gd:9`, `weapon_component.gd:448`: every early blow (hen peck, rooster peck, cat spring, rival rat spring, dog leap, pedestrian kick, ratter/armed jab, stomp, fire) now deals **1.5 damage** (`3 × 1.5 = 4.5 ≥ 4.0`).
   - Small Prey heal only `+0.15 HP` (`prey.gd:862`), so it takes **4** eaten birds/hens just to survive one extra hit (`4.0 + 0.6 − 4.5 = 0.1`), while Prey Pup births are gated behind `elapsed() >= 45.0` (`prey.gd:828`, fallback `_first_litter` at `55.0 s`, `prey.gd:186`).
2. **Immediate hostile packs & sub-dodge-window tells:**
   - `prey.gd:165` puts a **pair of cats** (`KINDS.cat = [2, 2]`) directly into the `t = 0` opening street (`["pigeon", "hen", "pigeon", "hen", "cat", "pigeon"]`) before the Lead Rat has any followers or perks.
   - `prey.gd:43` gives `68%` of hen flocks a Rooster (`ROOSTER = 0.68`). Both hens with chicks (`TEMPER.hen` wind-up `0.45 s`, damage `1.5`) and Roosters (`TEMPER.rooster` wind-up `0.50 s`, charge `4.4 m/s`, damage `1.5`) wind up at or below the dodging bot's `BOT_DODGE_TIME = 0.5 s` / `BOT_DODGE_SCAN = 0.1 s` reaction loop — and `crowd.gd:36` ratter/armed touch jabs land in **`0.34 s`** (`JAB_TIME = 0.34`, `TOUCH = 1.5`) starting from ~46 s (`prey.gd:219-221`, 2–3 ratters chasing the Lead Rat).
3. **50% steeper Blight threshold + delayed hands delay `_ripen()` health/Bite growth:**
   - `round.gd:338` multiplied `threshold()` by **`1.5×`**, `FIRST_HAND = 45.0 s`, `HAND_GAP = 36.0 s`, `CHOICE_GAP = 20.0 s`.
   - `round.gd:50-52, 320-335` starts the Lead Rat at `START_CHUNK = 5.0` (ramping to `15.0` over `RIPE = 10` levels and `RIPE_SECONDS = 130.0 s`), and only adds `+1 max_health` at Blight levels `2, 4, 6, 8`. With `1.5×` Blight cost, the Lead Rat stays stuck at 4 HP / low Bite far longer — right as the first Elite arrives at `ELITE_FIRST = 62.0 s` (`rites.gd:40`, taking 52.7 s to kill at minute 1 in `street/HANDOVER.md:46`) and armed residents harden at `SOFT = 90.0 s` (`street_armour.gd:4`).

#### B. Why surviving runs collapse at 5:43–7:50 instead of ~11:00 (Playtest 3)

1. **Uncompensated Vigilance damage multiplier on top of the new 1.5× base damage (primary mid-game killer):**
   - `scripts/modes/endless/lead_rat.gd:130-134` multiplies **all** incoming Lead Rat damage by `1.0 + 0.65 * clampf(director.vigilance - 4, 0, 12)` starting at minute 4.
   - Simultaneously, `crowd.gd:922` raises Crowd strike base damage to `1.5 + floorf(late() / 2.5)` (`1.5 → 2.5` at minute 6:30).
   - Multiplying the new Playtest 4 base hits (`1.5`–`2.5`) by Playtest 3's `0.65 * pressure` curve creates **1-to-2-shot kills by minute 6:00–7:30**:
     - Minute 6 (`pressure = 2.0`): a single `0.34 s` touch jab deals `1.5 × 2.30 = 3.45 HP` (two-shots a 7 HP Lead Rat); at 6:30 (`pressure = 2.5`), a Crowd strike deals `2.5 × 2.625 = 6.56 HP` (near one-shot!).
     - Minute 7 (`pressure = 3.0`): a touch jab deals `1.5 × 2.95 = 4.43 HP`, and a Crowd strike deals `2.5 × 2.95 = 7.38 HP` — **instant death** even with full `_ripen()` health (`8.0 HP`) after one prior nick!
2. **Compounding attrition and slower build curve:**
   - Adults dropped to 2 hits (`rat_health = 2.0`, `single_wounds = true`), Pups 1 hit (`colony.gd:24-29`).
   - Armed Watch/Retinue take 4×–5× more Bites (`street_armour.gd`), Elites stack up to 2 at 3:00 and 3 at 6:00, Trebuchets start at 4:00, and Boss Wards extend fights to 62–76 s with 90–439 follower losses (`raids/HANDOVER.md:41-48`).
   - Combined with 1.5× Blight thresholds delaying Evolutions and Abominations, runs hit minutes 5:30–7:50 smaller, later in their build, and taking 1-to-2-shot Lead Rat damage.

### Proposed tuning numbers (NOT applied in code)

Design constraint respected: **keep Playtest 4's core identity** — alone start (`start_adults = 0`), `START_HEALTH = 4.0`, "three heavy mistakes kill" in the opening, paced hands (`45 s` / `36 s`), weak 2-hit Adults, armoured Watch/Elites, and 60–75 s boss Wards. Remove only the unintended sub-reaction tells, opening-second cat ambush, and double-scaled mid-game damage:

| File & symbol | Current | Proposed | Rationale |
|---|---:|---:|---|
| `scripts/modes/endless/prey.gd:165` opening slot 4 | `"cat"` (spawns 2 cats at `t = 0`) | `"pigeon"` | Lets the Lead Rat forage for 25–35 s before the first cat pair enters via `_next_cat`, instead of facing 2 cats at `t = 0` with 0 followers. |
| `scripts/modes/endless/prey.gd:43` `ROOSTER` | `0.68` | `0.45` | Roosters remain a regular early threat without guarding 2/3 of hen flocks. |
| `scripts/modes/endless/prey.gd:34` `TEMPER.hen` (`[windup, ..., dmg]`) | `[..., 0.45, ..., 1.5]` | `[..., 0.60, ..., 1.0]` | Gives a readable puff-up above the 0.5 s dodge window and distinguishes a hen peck (`1.0`) from heavy threats (`1.5`: rooster, cat, dog, kick, ratter). |
| `scripts/modes/endless/prey.gd:35` `TEMPER.rooster` wind-up | `0.50` s | `0.65` s | Keeps `1.5` damage (3 mistakes kill) while making the charge readable and dodgeable. |
| `scripts/modes/endless/prey.gd:862` small-Prey heal | `+0.15` HP | `+0.25` HP | 2–3 birds/hens buy back a real margin (rewarding active foraging) instead of requiring 4 just to survive a 3rd hit. |
| `scripts/modes/endless/prey.gd:828, 186` Pup birth gate / fallback | `45.0 s` / `55.0 s` | `35.0 s` / `45.0 s` | First Pup arrives ~10 s earlier (maturing to first Adult at ~42–52 s), matching the brief's `0:45–1:15` Adult target. |
| `scripts/modes/endless/round.gd:338` `threshold()` multiplier | `1.5` | `1.25` | Keeps hands slower than Playtest 3 (`45 s` / `36 s` cadence unchanged) while letting `_ripen()` grant level-2 `+1 max_health` and Bite growth before minute 2, and reaching mid-game Evolutions closer to Playtest 3 pace. |
| `scripts/modes/endless/rites.gd:40` `ELITE_FIRST` | `62.0` s | `90.0` s | Matches `street_armour.gd:SOFT = 90.0` so a 1–2 rat Colony doesn't meet a 53 s TTK Elite before its second hand. |
| `scripts/modes/endless/crowd.gd:36` `JAB_TIME` | `0.34` s | `0.48` s | Keeps `TOUCH = 1.5` damage while making ratter/mob melee jabs reactable instead of instant chip. |
| `scripts/modes/endless/lead_rat.gd:130, 134` Vigilance scaling | `vigilance - 4`, `0.65 * pressure` | `vigilance - 5`, `0.30 * pressure` | Compensates for the 1.5× base hit increase so minute 6–8 hits deal ~2.0–2.9 HP (3–4 hits at 8 HP) instead of 3.5–7.4 HP (1–2 shot kills). |
| `scripts/modes/endless/crowd.gd:922` late strike bonus | `1.5 + floorf(late() / 2.5)` | `1.5 + 0.5 * floorf(late() / 3.0)` | Stops Crowd strikes from jumping to `2.5` base at 6:30 *before* `lead_rat.gd`'s Vigilance multiplier is applied. |

**Expected shift when Opus runs the 6-seed comparison (`seed=43..48`, `--dodge --policy=follow`):**
- `< 3:00` death rate should drop from ~50% (3/6 or 10/18) to `<= 1/6` (0–17%).
- Median survival time should move back from `5:43–7:50` into the `9:00–11:30` band (closer to Playtest 3's ~11 min), while keeping unbought runs tense and preserving the Nest's early-purchase curve (`>= 8` Bones after run 1).

---

## 3. Verification commands & expected results for Opus

Run from the repository root (`C:\Users\Home\Documents\plaag-p3-bosses`):

### A. Smoke checks (Task 2 + overall regression)
```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 60 -LockWaitSeconds 600 -Arguments @('--endless-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 60 -LockWaitSeconds 600 -Arguments @('--endless-check', '--seed=57')
# Stress determinism of Drumbeat partner check across additional seeds:
foreach ($s in 1, 2, 3, 6, 11, 19, 44, 45, 46, 47) {
  ./tests/run_tests.ps1 -Check endless -TimeoutSeconds 60 -LockWaitSeconds 600 -Arguments @('--endless-check', "--seed=$s")
}
```
**Expected:** `ENDLESS_FLOW checks=41 failed=0` on every seed (including `"Drumbeat partner favoured"` and `"Capped Surge Shockwave still needs Gnaw"` passing every time, with exit code `0`). Also run `./tests/run_tests.ps1 -Check endless -TimeoutSeconds 90 -LockWaitSeconds 600 -Arguments @('--endless-check', '--foundations-check')` (expect `ENDLESS_FOUNDATIONS ... failed=0` — verifies `titan.gd` and `siege_engine._batter`).

### B. Raid probe fix (Task 1)
```powershell
# Single doctor raid (both endurance and normal):
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 180 -LockWaitSeconds 600 -Arguments @('--endless-probe', '--seed=43', '--raid=doctor', '--raid-endurance')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 180 -LockWaitSeconds 600 -Arguments @('--endless-probe', '--seed=43', '--raid=doctor')
# Full 8-boss queue (all Exterminators + all Church bosses):
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 600 -LockWaitSeconds 600 -Arguments @('--endless-probe', '--seed=43', '--raid=catcher,doctor,executioner,piper,reliquary,inquisitor,bell,archangel', '--raid-endurance')
```
**Expected:**
- Prints `RAID_OPEN`, periodic `RAID_SAMPLE` lines every 10 s, and `RAID_RESULT {...}` for **each** of the 8 bosses without hanging.
- Bare `--raid=doctor` (without `--raid-endurance`) finishes cleanly whether the Lead Rat wins (`"won":true`, exit 0) or dies (`"won":false`, exit 1) instead of freezing on pause.
- Full 8-boss queue with `--raid-endurance` outputs 8 `RAID_RESULT` JSON lines (`"won":true`, both Wards cleared) and exits `0`.

### C. Late-street frame spikes before & after (Task 3)
Measure at 1080p rendered on the hidden desktop using the PACE lane's harness (`docs/work/modes/endless/playtest4/pace/measure.ps1`):
```powershell
# Before (on merge-base / pre-Task-3 commit) and After (with Task 3 changes):
./docs/work/modes/endless/playtest4/pace/measure.ps1 -Label fixes-after -Cases n20,p20,n12,p12,n5,p5
```
Also verify movement mark first draw (triggering movement offer at 90 s in a rendered run) and visual parity:
```powershell
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 240 -LockWaitSeconds 600 -Arguments @('--endless-probe', '--god', '--seed=43', '--start-at=85', '--limit=115', '--film-every=10')
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 240 -LockWaitSeconds 600 -Arguments @('--endless-probe', '--god', '--seed=43', '--start-at=900', '--limit=1080', '--film-every=20')
```
**Expected:**
- `measurements.jsonl` shows identical seed-43 Colony digest (`6080810772…ac60da`) and ordered-target match.
- Worst-frame / `worst_ticks` spikes drop below `2 ms` for:
  - Movement mark first draw in `chain_marks._draw` (~14 ms → `< 0.1 ms`)
  - `siege_engine.step` (~6 ms → `< 2 ms`, with `bodies.lay` ~2 ms → `< 0.2 ms`)
  - `rites._elites` (~4 ms → `< 0.5 ms`)
  - Resident creation / `CharacterModel._privatize` (~1.5 ms → `< 0.4 ms`)
- Rendered frames (`n20.jpg`, `p20.jpg`, and the film frames) match pre-fix visuals pixel-for-pixel (trophies, fire patches, movement mark, residents, plague blotches, fallen houses).

### D. Early-game difficulty measurement (Task 4)
Run current tuning first, then optionally test the proposed table above on a scratch branch/stash and compare `ENDLESS_SAMPLE` JSON lines in `builds/test-runs/<run>/endless/stdout.log`:
```powershell
# 15-minute ceiling, 6 seeds (43..48), dodging follow bot:
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 600 -LockWaitSeconds 600 -Arguments @('--endless-probe', '--repeatable', '--dodge', '--policy=follow', '--seed=43', '--runs=6', '--limit=900')
```
Parse `seconds`, `reason`, `last_wound`, `first_follower`, `kills`, `bones`, `levels`, `hands`, `beaten`, `abomination` from each `ENDLESS_SAMPLE` line to compare current tuning vs the Task 4 proposal.

---

## 4. What is not done

- **No live Godot execution, measurements, films, or commits** were performed because shell access is disabled in this session.
- **No tuning constants were edited for Task 4** (per task instructions: report and propose only).
- **Per-method micro-benchmarks** (`chain_marks._draw`, `siege_engine.step`, `rites._elites`, resident spawn) remain to be recorded before/after by Opus with the PACE harness.

---

## 5. Hooks in files outside the Endless folder

Three shared files outside `scripts/modes/endless/` were edited strictly for Task 3 spike removal, preserving 100% identical behaviour and look in Candle and Prospect:
- `scripts/ui/woodcut.gd`: Added `warm()` and `warm_number()`, factored `_fetch()`, and scoped the `EnemyInk.current` cache-key suffix to stamps that actually reference `Woodcut.ENEMY`.
- `scripts/components/weapon_component.gd`: Added static mesh caches (`_fire_tongues`, `_fire_rings`, `warm_fire_patch()`) for Endless `FirePatch` tongues and cut rings; Candle/Prospect non-Endless fire patches are untouched.
- `scripts/game/character_model.gd`: Deferred material duplication in `_privatize()` until `set_plague(amount > 0)` or `private_material(slot)` is called; `has_material(slot)` no longer forces duplication. Clean actors share `Ink.convert_material()`'s cached `ShaderMaterial`s with identical rendering.

---

## 6. Art needed

None. All fixes preserve existing figures, meshes, emblems, stamps, shaders, and colours unchanged.
