# Handover: Areas — The Road and Walk On

Branch: `areas` (worktree `C:\Users\Home\Documents\plaag-areas`, cut from `horde`).
Scope: code only (no art made or altered; no shell/Godot execution in this session).

---

## 1. What is done

1. **The Road as data (`scripts/modes/endless/areas.gd`)**
   - Single ordered table `Areas.ROAD` holding the built Areas in fixed order until the Plague Pits and Countryside are built:
     1. `town` — **The Town** (`step = 0`, `ground_kit = "town"`, `building_kit = "town"`, `townsfolk = "town"`, `exterminators = ["piper", "catcher"]`, `end_boss = "reliquary_end"`, `end_boss_title = "The Reliquary"`).
     2. `harbour` — **The Harbour** (`step = 1`, town kit & townsfolk stand-ins, `exterminators = ["doctor", "executioner"]`, `end_boss = "bell_end"`, `end_boss_title = "The Bell of Saint Roch"`).
     3. `abbey` — **The Abbey** (`step = 2`, town kit & townsfolk stand-ins, `exterminators = []`, `end_boss = "archangel"`, `end_boss_title = "The Archangel"`).
   - Changing an Area's Exterminators, ground/building kit, townsfolk or end boss is a one-line edit in `Areas.ROAD`.
   - Helpers: `first_id()`, `ids()`, `index_of()`, `has_id()`, `of()`, `name_of()`, `next_of()`, `is_last()`, `step_of()`, `exterminators_of()`, `streets_of()`, `end_boss_of()`, `end_boss_title_of()`, `health_mult()`, `damage_mult()`, `pressure_mult()`, `further()`, and `from_args()` (`--area=<id>`).

2. **Area-bound Exterminators**
   - `scripts/modes/endless/bosses/roster.gd`: added `set_allowed(kinds)` and `pool()`. When restricted, `next()` only draws from the current Area's Exterminators, and returns `null` when empty (the Abbey).
   - `scripts/modes/endless/round.gd`: `configure_town()` applies `hunters.set_allowed(Areas.exterminators_of(area_id))` before selecting the first `district_def.exterminator_scene`, and exposes `allows_exterminators()`.
   - `scripts/game/spawner.gd`: suppresses the missing-Exterminator warning when `district.allows_exterminators()` is false (the Abbey).
   - `scripts/modes/endless/vigilance_director.gd`: Journeymen only draw from `game.hunters.pool()`, and Journeymen are skipped entirely when an Area has no Exterminators (the Abbey's chest saves for Anointed instead).

3. **Each Area's end boss at 15:00**
   - `scripts/modes/endless/church/schedule.gd`: at Church hour 3 (900 s town-time), announces and spawns the current Area's `end_boss` (`end_boss_kind()` / `end_boss_title()`):
     - Town -> `reliquary_end` ("The Reliquary")
     - Harbour -> `bell_end` ("The Bell of Saint Roch")
     - Abbey -> `archangel` ("The Archangel")
   - `--archangel-at=<s>` still forces the Archangel directly so existing Archangel arrival films remain intact.
   - `scripts/modes/endless/church/reliquary_sealed.gd` & `scripts/modes/endless/church/bell_sealed.gd`: when the dying animation completes (`_fell > DYING and not done`), sets `done = true` and calls `church.won("reliquary_end")` / `church.won("bell_end")`, matching `archangel.gd` without disturbing `check_reliquary_end`, `check_bell_end`, or `--church=reliquary_end` / `--church=bell_end` probes.

4. **End here or Walk on**
   - `scripts/modes/endless/church/page.gd`: `victory(name_of_run, allow_walk_on, show_halo)` supports both:
     - Intermediate Area clear (Town, Harbour): dark, simple full-page modal with the Area's carved title, elapsed time & Death Toll note, and the two plain choices **"End here"** and **"Walk on"** (no Archangel broken-halo plate).
     - End of the road (Abbey / Archangel): hides **"Walk on"** and offers only **"End here"** (with the broken-halo plate and run name).
   - `scripts/modes/endless/church/schedule.gd`:
     - `_end_here()` ends the run as a win (`"area_beaten"` for Town/Harbour, `"archangel_beaten"` for Archangel).
     - `_walk_on()` snapshots the live run (`game.snapshot_run()`) and calls `Run.walk_on_to(next_area, snap)`, which loads the next Area through `LoadingScreen` (`scripts/ui/loading.gd` via `Run.go(Run.config.round_scene, true)`).
   - `scripts/data/mode_config.gd` & `data/endless/config.tres`: added `"area_beaten"` to `end_reasons`.
   - `scripts/modes/endless/church/check.gd`: updated `--church-check` to expect the Archangel to end the road with no Walk on choice.

5. **Walk on carries the run and starts the new Area's clock & difficulty step**
   - `scripts/game/run.gd`: transient in-memory `carry: Dictionary` (`walk_on_to()`, `take_carry()`, `clear_carry()` — never saved to disk, cleared whenever a fresh run starts, a run finishes, or navigation leaves the street).
   - `scripts/game/round_director.gd`: added `area_started_at`, `area_elapsed()`, `start_area_clock()`, and `_pups_born_base`. `director.elapsed` carries total run time across Areas, while `vigilance`, `town_minutes()`, and `area_elapsed()` start fresh at `0.0` in each new Area.
   - `scripts/modes/endless/round.gd`: `snapshot_run()` and `_restore_run()` carry across Areas:
     - **Colony**: every follower rat in `ColonySim` (Adult vs Pup, Breed, HP, Pup maturity, and Sewer King `grown` meal counts).
     - **Perks, Evolutions, Abominations**: `perk_order` replayed cleanly under `_restoring = true` (no duplicate awakening plates or arrival bursts), plus `Movement` ability (`held`, `offered` restored before Perk replay so Practice/Mastery `PerkDef`s exist), `awakened_at`, `titan` growth (`kills`, `stage`, `since`, `midnight_count`, `_girth`), `giants` overflow mass & Rat King state, `arms.fury`, `chain` (`longest`, `best_tier`), `rage` state, `lead` (`max_health`, `health`, `revivals`, `swallowed`, `bulk`), `lean`, `level`/`blight`/`banked`/`hands`/`rerolls`/`skips`/`banishes`/`locked_perk`/`burnt`/`pursuing`, `distance`, `hunts`, `beaten`, `ink_drain`.
     - **Bones, Pestilence, Death Toll & Run Time**: `director.bones`, `director.pestilence`, `director.dead_count`, `director.peak_colony`, `director.bites`, `director.pups_born`, `director.houses_fallen`, `director.bounty`, `director.scraps`, `director.elapsed`, with `effects.last_dead`, `crowd._last_dead` and `rites._last_dead` synced to carried `dead_count` so no false kill-spike fires on frame 1.
     - **Fresh Area clock & Church hours**: `director.start_area_clock(0.0)`, `church.began = 0.0`, `church.next = 0`, `church.pilgrimages = 0`, `rites._next` / `rites._next_elite` and `pressure.gd` (`area_elapsed()` for `_next_hue`, `_next_cordon`, `cordon_allowed()`) reset cleanly to the new Area's clock.

6. **Results & furthest Area reached**
   - `scripts/game/run.gd`: persistent `furthest_area: String` saved under `[run] furthest_area` alongside `bests`, updated via `Run.record_area(area_id)` (never mutates `BEST_KEYS` or `Run.bests`).
   - `scripts/ui/results_panel.gd`: keeps the exact four rows (`time`, `toll`, `colony`, `bones`), treats `"area_beaten"` and `"archangel_beaten"` as wins for the bone title, draws the Area reached quietly in `MenuArt.GREY_COLOR` at `AREA_Y = 156.0` (above row 1, below the win title), and calls `Run.record_area(area_id)` on build.

7. **Probes, films, and checks**
   - `--area=<id>` (e.g. `--area=harbour`, `--area=abbey`): parsed in `round.gd` `configure_town()` via `Areas.from_args()`. `probe.gd` also logs `"area"` and `"area_step"` in `ENDLESS_SAMPLE`.
   - `--walk-on-film` (`scripts/modes/endless/walk_on_film.gd`, hooked from `scripts/modes/endless/probe.gd`): stages a Colony + Perks + Bones + Death Toll in Town, brings `reliquary_end` down quickly, captures the Walk-on page, clicks **Walk on**, records `Transition` cover, `LoadingScreen` states, swarm uncover, and the first seconds of the Harbour at whatever `PLAAG_TEST_RESOLUTION` is set (3440x1440), printing `WALK_ON_FILM ok=...`.
   - `scripts/modes/endless/check_areas.gd` (run at the end of `--endless-check` from `scripts/modes/endless/check_flow.gd`, and also runnable standalone via `--endless-check --areas-check`): verifies road order, Exterminator gating (Town, Harbour, Abbey), Town's 15:00 end boss (`reliquary_end`), Walk on carry-over & Harbour clock reset through `LoadingScreen`, Harbour's 15:00 end boss (`bell_end`), End here reaching Results as a win, and `Run.furthest_area` surviving a save reload.
   - `scripts/modes/endless/check_flow.gd` `check_clock()`: updated to verify Town's 15:00 end boss is `reliquary_end` ("The Reliquary") rather than `"archangel"`.

---

## 2. Numbers & decisions

- **Difficulty step formula (`scripts/modes/endless/areas.gd`):**
  - `HEALTH_STEP = 1.35` -> `pow(1.35, step)`: Town `1.00x`, Harbour `1.35x`, Abbey `1.8225x`.
    - Applied to: Crowd Bands (`crowd.gd new_band()`), Trebuchet crew & toughness (`siege_engine.gd`), resident/reinforcement `Townsperson` (`townsperson.gd _apply_setup()`), boss Ward resistance (`bosses/ward.gd setup()`), and Church souls (`church/encounter.gd add_soul()`).
  - `DAMAGE_STEP = 1.15` -> `pow(1.15, step)`: Town `1.00x`, Harbour `1.15x`, Abbey `1.3225x`.
    - Applied uniformly to Lead Rat wounds in `scripts/modes/endless/lead_rat.gd hit()` (covers Crowd strikes, Exterminators, Volleys, Trebuchets, and Church blows without double-scaling).
  - `PRESSURE_STEP = 1.20` -> `pow(1.20, step)`: Town `1.00x`, Harbour `1.20x`, Abbey `1.44x`.
    - Applied to: Vigilance Director credit income (`vigilance_director.gd rate(v) * p_mult`), Crowd `wanted()` & `hostile_cap()` (`crowd.gd`), and Hue & Cry / Cordon cadence (`pressure.gd interval / p_mult`).
    - **Decision:** Vigilance's clock pace (`director.set_pace`) is intentionally NOT multiplied by `PRESSURE_STEP`, so every Area still lasts ~15 minutes before its end boss while pressure genuinely intensifies by 1.2x per step.
- **Seed offset per Area:** `town_seed += area_step * 9973` in `round.gd` so Town (`step == 0`) stays bit-for-bit identical on existing seeds (43, 57) while Harbour and Abbey generate distinct deterministic street layouts.
- **Results win title for intermediate Areas:** Choosing **End here** after beating Town's Reliquary or Harbour's Bell ends with `reason = "area_beaten"`, showing the beaten end boss's name (`"The Reliquary"` / `"The Bell of Saint Roch"`) at `TITLE_Y` and the Area reached (`"The Town"` / `"The Harbour"`) quietly in grey at `AREA_Y = 156.0`, avoiding duplicate text. On a loss, only `"The Town"` / `"The Harbour"` / `"The Abbey"` is shown quietly at `AREA_Y`.
- **Measurements:** No runtime numbers were measured in this session because shell execution is disabled; Opus should run the verification commands below.

---

## 3. What is not done

- **Plague Pits and Countryside Areas** are not yet built (per spec; omitted from `Areas.ROAD` until built).
- **Harbour and Abbey visual kits, townsfolk, and Walk-on plates** are using Town stand-ins (listed under "Art needed" below).
- **Godot parse / runtime test execution & film inspection** — left for Opus to run and commit.

---

## 4. Hooks in files outside `scripts/modes/endless/`

- `scripts/game/run.gd`: added `furthest_area`, `record_area()`, transient `carry`, `walk_on_to()`, `take_carry()`, `clear_carry()`, and `[run] furthest_area` persistence.
- `scripts/game/round_director.gd`: added `area_started_at`, `area_elapsed()`, `start_area_clock()`, `_pups_born_base`, and updated `vigilance_at()` / `town_minutes()` for per-Area clocks.
- `scripts/game/spawner.gd`: silenced missing-Exterminator warning when `district.allows_exterminators()` is false.
- `scripts/game/townsperson.gd`: divided `_infection.gain_multiplier` by `area_health_mult` in `_apply_setup()`.
- `scripts/data/mode_config.gd` & `data/endless/config.tres`: added `"area_beaten"` to `end_reasons`.
- `scripts/ui/results_panel.gd`: added `area_id`, `area_name`, `area_best`, `Run.record_area()`, `"area_beaten"` win title handling, and quiet grey Area line at `AREA_Y = 156.0`.

---

## 5. Art needed (for Opus)

All Harbour and Abbey visuals currently reuse Town's ground, building kit, and townsfolk as stand-ins, and the intermediate Walk-on page renders as a plain dark woodcut page with carved lettering and no illustration.

1. **The Harbour — Ground & Building Kit**
   - Ground tiles / textures (28 m chunk grid, matching `scripts/town/chunk.gd`):
     - `harbour_cobble_wet` (wet flagstone / quay paving, 1024x1024 tileable)
     - `harbour_dock_planks` (timber pier / wharf planks, 1024x1024 tileable)
     - `harbour_water_edge` (quay wall edge & dark harbour water strip, 1024x512)
   - Building kit meshes/silhouettes (matching Town house footprints & roof-cutaway shader):
     - `harbour_warehouse` (tall timber-and-stone storehouse with crane beam, ~10x7x9 m)
     - `harbour_chandler` (narrow waterfront shop / net loft, ~6x6x7 m)
     - `harbour_tavern` (wide timber-framed dockside inn, ~9x7x8 m)
     - `harbour_crane` / `harbour_bollard` / `harbour_crates` / `harbour_barrels` / `harbour_nets` street furnishings (props scale matching `scripts/town_props.gd`)
2. **The Harbour — Townsfolk (Crowd + Resident roles)**
   - Cut-figure pose sheets (matching `scripts/modes/endless/crowd_figures.gd` sprite/mesh resolution & 12 fps poses: `idle`, `walk0..3`, `flee0..3`, `swing0..2`, `fall`):
     - `dockhand` (carrying cargo hook / sack; passive/mob)
     - `sailor` (knotted cap, gaff or belaying pin; fighter)
     - `fishwife` (basket; fleeing villager)
     - `harbour_watch` (lantern / halberd; guard & Cordon unit)
3. **The Abbey — Ground & Building Kit**
   - Ground tiles / textures (28 m chunk grid):
     - `abbey_flagstone` (worn cloister stone slabs, 1024x1024 tileable)
     - `abbey_nave_tile` (chequered / carved stone nave floor, 1024x1024 tileable)
     - `abbey_gravel` (cloister garth path, 1024x1024 tileable)
   - Building kit meshes/silhouettes:
     - `abbey_cloister_arcade` (pointed stone arches along street edge, ~10x5x8 m)
     - `abbey_chapter_house` (stone buttressed hall, ~10x8x10 m)
     - `abbey_belltower` / `abbey_crypt_entrance` (tall stone spire / vaulted porch, ~7x7x12 m)
     - `abbey_brazier`, `abbey_ossuary_wall`, `abbey_statue`, `abbey_tomb` street furnishings
4. **The Abbey — Townsfolk (Crowd + Resident roles)**
   - Cut-figure pose sheets (same pose set as above: `idle`, `walk0..3`, `flee0..3`, `swing0..2`, `fall`):
     - `novice` / `monk` (tonsured robe; fleeing / pilgrim)
     - `friar_censer` (swinging censer; ranged/fighter)
     - `abbey_warden` (heavy mace & plate surcoat; plated guard)
     - `flagellant_penitent` (chained scourge; zealous hostile)
5. **Area-clear / Walk-on plates (`scripts/modes/endless/church/plate_art.gd`)**
   - Full-page woodcut plates matching `Art.WHOLE` aspect/size (`1080x1080` or matching `won` broken-halo plate proportions in `plate_art.gd`):
     - `won_town` (toppled / extinguished Reliquary shrine, road leading down to masts in fog — for Town clear Walk-on page)
     - `won_harbour` (cracked Bell of Saint Roch lying in dock mud, Abbey silhouette on the hill — for Harbour clear Walk-on page)
   - Optional quiet Area crest mark for `ResultsPanel` (`64x64` woodcut stamp per Area: `mark_town`, `mark_harbour`, `mark_abbey`) if Opus wants a small emblem beside the Area name on Results.

---

## 6. Verification commands for Opus

Run from `C:\Users\Home\Documents\plaag-areas` using the isolated runner (`docs/guidance/godot-tooling.md`):

1. **Fast standalone Areas check (headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-check --areas-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_AREAS checks=15 failed=0` (all road order, Exterminator gating for Town/Harbour/Abbey, Town `reliquary_end`, Walk on carry-over + Harbour clock reset, Harbour `bell_end`, End here -> Results win + `furthest_area` save reload checks pass).

2. **Full regression checks on seeds 43 and 57 (headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   $env:PLAAG_TEST_ARGS="--endless-check --seed=57"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_FLOW ... failed=0` on both seeds, including updated `check_clock` (Town's 15:00 boss = `reliquary_end`) and the full `check_areas` sequence at the end.

3. **Church Archangel check (end-of-road win only):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-check --church-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_CHURCH ... failed=0` (verifies Archangel win page hides Walk on and End here records the win).

4. **`--area=` direct-start probes (headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-probe --area=harbour --seed=43 --seconds=20"
   ./tests/run_tests.ps1 -Headless
   $env:PLAAG_TEST_ARGS="--endless-probe --area=abbey --seed=43 --seconds=20"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_SAMPLE` prints `"area":"harbour","area_step":1` and `"area":"abbey","area_step":2` respectively, with zero warnings or parse errors (and zero `Spawner: no Exterminator scene` warnings in Abbey).

5. **Walk-on film at 3440x1440 on the hidden desktop:**
   ```powershell
   $env:PLAAG_TEST_RESOLUTION="3440x1440"
   $env:PLAAG_TEST_ARGS="--endless-probe --walk-on-film --seed=43"
   ./tests/run_tests.ps1
   ```
   - **Expect:** `WALK_ON_FILM ok=true area=harbour rats=40 ...` and frames saved to `$env:PLAAG_TEST_ROOT`:
     - `walk_on_00_town_boss_3440x1440.jpg` (sealed Reliquary in Town)
     - `walk_on_01_walk_on_page_3440x1440.jpg` (dark End here / Walk on page)
     - `walk_on_02_cover_*` (Transition rat swarm covering)
     - `walk_on_03_load_*` (`LoadingScreen` reading / building / leaving states)
     - `walk_on_04_uncover_*` (swarm running off the Harbour street)
     - `walk_on_05_harbour_0..3_3440x1440.jpg` (first seconds of Harbour with the carried 40-rat Colony following the Lead Rat).

---

## 7. Opus review (2026-12-08)

Changed to the user's grill answers (docs/plan/contrast-and-pressure.md, the Areas bullets):
- The town keeps all four of today's Exterminators. The Harbour's are the Quarantine Master and the Net-Caster; the town's four stand in until those are built. The roster keeps SCENES' order whatever the road lists, so a seed's Exterminators are unchanged.
- Walk on never skips ahead. Each Area names its `next`. The town walks on to the Harbour, and the Harbour's Bell offers only End here until the Plague Pits are built. The Abbey sits at step 4 (the end of the whole road) and is reached only by `--area=abbey`.
- **So the Archangel is out of normal play** until the Plague Pits and the Countryside exist. The town's 15:00 boss is now the sealed Reliquary, which still has stand-in art (church/RELIQUARY_END.md).
- The Results name the Area reached only past the town, in grey where a win's title would stand.

Fixed after running:
- Two parse errors: `lean.spared` is a String.
- A carried run no longer gets the new street's start brood.
- The Areas checks bring each end boss in through its warning window, clearing the picker, the arrival card and pages.
- The carried Colony is counted as Walk on is chosen.
- The drop-card checks count only a pickup's own toasts.

Results:
- ENDLESS_AREAS 21/21.
- ENDLESS_FLOW 225/225 on seeds 43 and 57, with the Areas section at the end.
- ENDLESS_CHURCH 6/6.
- Quick 138/138.
- `--area=harbour` and `--area=abbey` probes are clean, with no Exterminator warning in the Abbey.
- The Walk on film at 3440x1440 is ok: 72 rats, Perks, Bones, Death Toll and time carried, and the Harbour clock reset (films/walk_on_sheet_3440.jpg).

Weak:
- The Walk-on page is words on black with no plate (won_town and won_harbour are to be drawn).
- The Harbour is still the town.
- No bot run has tuned the step multipliers yet.