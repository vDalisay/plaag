# Handover: Countryside Townsfolk Lane

Branch: `fieldfolk` (worktree `C:\Users\Home\Documents\plaag-fieldfolk`, cut from `horde`).
Scope: code only (no art made or altered; no shell/Godot execution in this session; Harbour's streets, ground, water, kit, `harbour_folk.gd`, `pits_folk.gd`, `bosses/`, `roster.gd`, and the Plague Pits entry in `areas.gd` untouched).

---

## 1. What is done

1. **The Countryside added to the Road of Areas (`scripts/modes/endless/areas.gd`)**
   - Inserted `"countryside"` (`"The Countryside"`, `step = 3`) into `ROAD` between `"pits"` (`step = 2`) and `"abbey"` (`step = 4`):
     - `ground_kit`, `building_kit`, `streets`: the town's (`"town"`, `TOWN_STREETS`) as stand-ins;
     - `townsfolk`: `"countryside"`;
     - `exterminators`: `["piper", "catcher", "doctor", "executioner"]` as stand-ins until the Field-Burner, the Mother of Cats and the Rat-Knotter are built;
     - `end_boss`: `"bell_end"`, `end_boss_title`: `"The Bell of Saint Roch"` as a stand-in until the Cherub is built;
     - `next`: `""`.
   - Left every other Area's `"next"` untouched (including `"pits"`).
   - `--area=countryside` starts a run straight in the Countryside with step-3 difficulty scaling (`health x2.46`, `damage x1.52`, `pressure x1.73`).

2. **Area-driven Countryside townsfolk wiring (`scripts/modes/endless/crowd.gd`, `crowd_person.gd`, `crowd_minds.gd`, `pressure.gd`, `vigilance_director.gd`, `lean.gd`, `prey.gd`, `scripts/game/spawner.gd`, `scripts/game/townsperson.gd`)**
   - `crowd.gd` reads `Areas.of(scene.area_id).get("townsfolk", "town")` into `folk_set`.
   - When `folk_set == "countryside"`:
     - `KINDS`, `ARRIVALS`, `FEASTS`, and `HOSTILE` switch to `COUNTRYSIDE_BASE_KINDS`, `COUNTRYSIDE_ARRIVALS`, `COUNTRYSIDE_FEASTS`, plus hostile rungs registered from `data/endless/countryside_pressure_ladder.tres`.
     - `crowd.fields` (`scripts/modes/endless/field_folk.gd`) is instantiated and stepped inside `crowd._physics_process()`.
     - Exterminator retinues use `COUNTRYSIDE_RETINUE_SPEC` (Peasants in numbers with pitchforks and standards — no Watch).
     - `default_passive_kind()` -> `"peasants"`, `default_hostile_kind()` -> `"pitchfork_levy"`, `escort_band_kind(v)` -> `"pilgrims"` if `v >= 2.2` else `"peasants"`.
     - `crowd_person.gd`: `NON_FLEEING_KINDS` lets Countryside Peasants and Shepherds keep their stand/march behaviour even while wearing stand-in villager figures (`baker`, `water_carrier`, `market_seller`), without affecting any Town, Harbour or Plague Pits kind.
     - `prey.gd`: early small bands in Countryside send `"pitchfork_levy"` instead of Town's `"ratters"`.
     - `lean.gd` maps every Countryside kind to an Archetype (`peasants -> Brood`, `pilgrims -> Contagion`, `shepherds -> Carrion`, `pitchfork_levy`/`reapers`/`harvest_reapers -> Frenzy`, `flail_men`/`shire_muster -> Glutton`).
     - `vigilance_director.gd` adds `HEAD` credit costs for all Countryside kinds.
     - `spawner.gd` `configure_area("countryside")` switches resident/spawner definitions to `COUNTRYSIDE_MINUTE_TYPES` and `data/endless/countryside_pressure_ladder.tres`, with `resident_def()` defaulting plain residents to `countryside_peasant`.
   - **Town, Harbour & Plague Pits bit-for-bit preservation**: when `folk_set != "countryside"`, `crowd.fields` stays `null`, Town/Harbour/Pits tables, ladders, dice draws and behaviours are untouched.

3. **Four Countryside townsfolk (`scripts/modes/endless/field_folk.gd`, `crowd.gd`, `crowd_minds.gd`, `pressure.gd`, `data/townsfolk/countryside_*.tres`, `data/weapons/scythe.tres`, `data/weapons/pitchfork.tres`)**
   - **Peasants (`peasants`, plus levy rungs `pitchfork_levy`, `flail_men`, `shire_muster`; `countryside_peasant.tres`, `countryside_levy.tres`, `pitchfork.tres`)**:
     - The Countryside's everyday Crowd and food (`style = "market"`, `least = 14`, stand-in roles `baker`, `water_carrier`, `market_seller`, `sweeper`, `carpenter` with `fork` prop).
     - **Stand when many, break when few**: `FieldFolk.steer_milling_peasant()` and `_step_peasant_morale()` rally any everyday `"peasants"` Band with `living + waiting >= PEASANT_STAND_THRESHOLD` (`8`) into fighting (`band.roused = true`, `Person.CHARGE`, pitchforks raised) when the Colony closes within `PEASANT_ALARM` (`11.0 m`) or bites them. Once the Band's living count falls below `8`, `_step_peasant_morale()` breaks the Band (`peasant_breaks += 1`), strips `p.task = Person.NOTHING` and scatters survivors into flight (`Person.PANIC` / `Person.SHELTER`). A Band already below `8` flees on sight without fighting.
     - **Countryside Hue and Cry & Cordon (no Watch)**: `pressure.gd` raises Hue and Cry from active Countryside rungs (`pitchfork_levy` early, later `reapers`, `flail_men`, `harvest_reapers`, `shire_muster`) and closes Cordons as a ring of pitchfork-bearing Peasant levies (`pitchfork_levy` -> `flail_men` -> `shire_muster`), carrying `fork` (and `standard` on `shire_muster`).
   - **Reapers (`reapers`, late-ladder `harvest_reapers`; `countryside_reaper.tres`, `scythe.tres`)**:
     - The Countryside's tough kind (`style = "reapers"`, stand-in roles `carpenter`, `sweeper` with `fork` prop).
     - **Marked wide scythe arc**: `FieldFolk.steer_reaper()` plants the Reaper and marks a `120°` (`SCYTHE_HALF = PI / 3.0`) arc of radius `4.4 m` (`5.0 m` for `harvest_reapers`) on the ground in the enemy ink using a pooled `DangerZone` (`zone.set_arc(...)`) for `SCYTHE_WINDUP = 0.85 s` (`0.72 s` for `harvest_reapers`), so a moving swarm can step out.
     - **Arc-only cut & Lead Rat wound**: `_land_scythe_sweep()` cuts only Follower rats inside `DangerZone.arc_contains(...)` (capped at `SCYTHE_MAX_KILLS = 8`, `11` for `harvest_reapers`), leaving Followers outside the arc untouched, and wounds the Lead Rat (`SCYTHE_LEAD_DAMAGE = 2.0`, matching a guard's blow) if caught inside the arc.
     - **Per-Reaper cooldown**: `SCYTHE_COOLDOWN = 3.2 s` (`2.5 s` for `harvest_reapers`) after windup, capped at `MAX_SCYTHE_SWEEPS = 4` concurrent sweeps; death or crow-blinding cancels the sweep immediately.
   - **Shepherds and their dogs (`shepherds`, `countryside_shepherd.tres`)**:
     - Stand-in Shepherd role: `water_carrier` with prop `stick` (shepherd's crook), marching along street routes (`style = "shepherds"`).
     - Each Shepherd spawns `1` or `2` `FieldFolk.Dog` nodes (capped at `MAX_SHEPHERD_DOGS = 18`), reusing the existing hound figure via `Foundry.now("hound", key)` (`stand`, `run0`, `run1`, `lunge`, `dead`, scale `0.95`, `lift = 2.2`, `Foundry.pigment("hound")`). Dogs join group `"terrier"` (excluded from human Death Toll & Spawner caps) and `"townsfolk"` (bitable by the Colony).
     - **Harrying the edge & returning**: `_pick_edge_follower()` targets outermost straggler Followers (`score = d_lead - 0.45 * d_dog` within `16.0 m`), sprints in (`DOG_HARRY_SPEED = 8.6 m/s`), kills up to `2` Followers and scatters nearby edge Followers (`knockback_circle` radius `2.6 m`, push `3.2 m`), then returns to its Shepherd's heel (`DOG_RETURN_SPEED = 7.8 m/s`, cooldown `3.2 s`).
     - **Master dies -> dogs run off**: `on_remove(shepherd)` and `_step_dogs()` switch all living dogs of a dead/departed Shepherd to `Dog.State.FLEE` (`9.2 m/s` away from the Colony) until they leave the street.
   - **Pilgrims (`pilgrims`, `countryside_pilgrim.tres`)**:
     - Reuses the town's `"pilgrims"` figure (`pilgrim`), cross prop (`cross`) and procession routing (`style = "pilgrims"`).
     - Behind `crowd.fields != null` in `crowd_minds.gd _march()`, Countryside Pilgrims startle and flee on approach (`gap < FLEEING_ALARM` or infected) and serve as food; the town's Pilgrims remain bit-for-bit unchanged.

4. **Countryside 15-minute pressure ladder (`data/endless/countryside_pressure_ladder.tres`)**
   - `area_minutes = 15.0`, `max_active = 3`, `retire_seconds = 60.0`, `hue_base_seconds = 90.0`, `hue_min_seconds = 48.0`, `cordon_base_seconds = 180.0`, `cordon_min_seconds = 110.0`, `cordon_from_seconds = 120.0`.
   - Five rungs (minimal UI words):
     1. `1.0 min` — `pitchfork_levy` (toast: `"Pitchfork levy"`, feast: `"Pitchforks in the lanes"`)
     2. `2.6 min` — `reapers` (toast: `"Reapers"`, feast: `"Scythes in the wheat"`)
     3. `5.5 min` — `flail_men` (toast: `"Flail-men"`, feast: `"Flails and forks"`)
     4. `9.0 min` — `harvest_reapers` (toast: `"Harvest Reapers"`, feast: `"The harvest turns out"`)
     5. `12.2 min` — `shire_muster` (toast: `"Shire muster"`, feast: `"The shire rises"`)

5. **Verification checks & 3440x1440 film probe**
   - `scripts/modes/endless/check_field_folk.gd` (wired via `--field-folk-check` in `scripts/modes/endless/check_flow.gd`): 15 automated checks verifying Countryside-only kinds, 3-kind ladder turnover, large Peasant Band rallying & breaking once thinned, small Peasant Band fleeing, Reaper enemy-ink arc telegraph before cut / arc-only Follower cuts / Lead Rat wound / cooldown, Shepherd's 1–2 dogs harrying edge Followers and returning + fleeing on Shepherd death, Pilgrims fleeing, Countryside Hue and Cry, and Countryside ring-of-pitchforks Cordon closing and breaking on a bitten gap.
   - `scripts/modes/endless/check_areas.gd`: extended for `["town", "harbour", "pits", "countryside", "abbey"]`, `--area=countryside` at step 3 harder than Pits (`town < harbour < pits < countryside < abbey`), and Countryside Exterminator roster (+2 checks: `ENDLESS_AREAS` `37 -> 39`, `ENDLESS_FLOW` `241 -> 243`).
   - `scripts/modes/endless/field_folk_film.gd` (wired via `--field-folk-film` in `scripts/modes/endless/probe.gd`): 7 shots at `PLAAG_TEST_RESOLUTION` (`3440x1440`) filming all four Countryside townsfolk, plus `"field_folk"` telemetry added to `ENDLESS_SAMPLE`.

---

## 2. Numbers, decisions & names for `GLOSSARY.md`

- **Plain Countryside kind and ladder rung names** (matching Harbour and Pits naming):
  - `peasants` — **Peasants** (everyday Crowd & food; stand and fight when `>= 8`, break and flee below)
  - `shepherds` — **Shepherds** (walk with 1–2 dogs that harry the swarm's outer edge; dogs flee if the Shepherd dies)
  - `pilgrims` — **Pilgrims** (reuses town's Pilgrims; flee on the road to the Abbey)
  - `pitchfork_levy` — **Pitchfork levy** (early Peasant levy; raises Hue and Cry and closes the pitchfork Cordon)
  - `reapers` — **Reapers** (tough kind; wide `120°` enemy-ink scythe sweep arcs)
  - `flail_men` — **Flail-men** (mid-ladder stronger Peasant band with flails and pitchforks)
  - `harvest_reapers` — **Harvest Reapers** (late-ladder plated Reapers with wider `5.0 m` arcs and shorter `2.5 s` cooldown)
  - `shire_muster` — **Shire muster** (final-rung plated Peasant muster with standards for late Hue and Cry and Cordons)
- **Shepherds in base pool vs hostile ladder**: placing `shepherds` in `COUNTRYSIDE_BASE_KINDS` (from `1.4 min`, like Flagellants in the Pits) ensures all four Countryside townsfolk appear in the first 3 minutes while keeping the 5-rung hostile ladder (`pitchfork_levy`, `reapers`, `flail_men`, `harvest_reapers`, `shire_muster`) strictly composed of combat bands fit for Hue and Cry and Cordons.
- **Everyday Peasant armour**: passive `"peasants"` carry stand-in pitchforks visibly on half the crowd (`band.rank % 2 == 0`) without `StreetArmour.equip()` halving their infection gain, keeping them edible as the Countryside's everyday Crowd and food on top of step-3 health scaling (`2.46x`), while hostile levy rungs (`pitchfork_levy`, `flail_men`, `shire_muster`) and `reapers` receive normal street armour.
- **Stand-in VFX**:
  - Reaper arc telegraph: pooled `DangerZone` with `set_arc(...)` rendered automatically in enemy ink by `vfx_areas.gd _telegraphs()`, followed on cut by `VfxAreas.Kind.SWIPE` (`120°`) in `EnemyInk` and `&"foe_blow"`.
  - Shepherd's dog snap: reuses `&"cat_pounce"`.
  - Peasant rally/break: reuses `p.warned` shout prop.
- **Measurements**: no runtime numbers were measured in this session because shell execution is disabled; Opus runs the checks, probe, and film below.

---

## 3. What is not done

- **Countryside streets, ground kit, building kit, and lighting** (Town kit stands in).
- **Countryside Exterminators** (Field-Burner, Mother of Cats, Rat-Knotter; Town's four stand in) and **end boss** (Cherub; `bell_end` stands in).
- **Enabling Walk on from Plague Pits -> Countryside** (`areas.gd` `"pits".next` stays `""` until Countryside streets & Cherub exist).
- **Countryside townsfolk art, props, sheepdog figure, and scythe arc mark** (listed under "Art needed" below).
- **Adding the new Countryside names to `GLOSSARY.md`**.
- **Godot parse check, test runs, bot runs, film review, and git commit** — left for Opus.

---

## 4. Hooks in files outside `scripts/modes/endless/`

- `scripts/game/spawner.gd`: added `COUNTRYSIDE_LADDER_PATH`, `COUNTRYSIDE_MINUTE_TYPES`, `"countryside"` branch in `configure_area(folk_set)`, and `"countryside"` fallback in `resident_def()` returning `countryside_peasant` instead of `null`.
- `scripts/game/townsperson.gd`: added `COUNTRYSIDE_PEASANT_ROLES` and stand-in role selection in `_role_scene()` gated on `def.id.begins_with("countryside_")`.
- `data/weapons/scythe.tres`, `data/weapons/pitchfork.tres`: new `WeaponDef` resources for resident Countryside Reapers, Peasants and levies.
- `data/townsfolk/countryside_peasant.tres`, `countryside_pilgrim.tres`, `countryside_shepherd.tres`, `countryside_reaper.tres`, `countryside_levy.tres`: new `TownsfolkDef` resources.
- `data/endless/countryside_pressure_ladder.tres`: new `PressureLadder` resource for the Countryside.

---

## 5. Art needed (for Opus)

All Crowd figures in `scripts/modes/endless/crowd_figures.gd` are baked from rigged `.glb` scenes at `res://Assets/characters/<role>/<role>.glb` into 21 consecutive poses at 12 fps (`WIDTH = 512` pose texture, `LIVE = 112` / `BODIES = 112` per role, human height ~`1.75–1.88 m`).

Required animation clips and frame counts on every human character rig (`crowd_figures.gd` `CLIPS`):
- `walk` — 6 frames (poses `0..5`, shares `0.0..0.8334`)
- `run` — 6 frames (poses `6..11`, shares `0.0..0.8334`)
- `attack` — 4 frames (poses `12..15`, shares `0.0..0.75`)
- `death` — 4 frames (poses `16..19`, shares `0.25..1.0`; pose `19` is `LYING`)
- `idle` — 1 frame (pose `20`, share `0.0`)
- Plus optional `hurt` clip and `Arm-1` / `Arm1` bones + `Grip1` socket for live `Townsperson` residents in `townsperson.gd`.

### Character figures to draw/model
1. **Peasant / Pitchfork levy / Flail-man / Shire muster** (`peasant`, optional `flail_man` / `shire_muster` variants)
   - **Current stand-ins**: `baker`, `water_carrier`, `market_seller`, `sweeper`, `carpenter` (and `town_guard` on `shire_muster`) + props `fork` / `standard`.
   - **Silhouette & size**: ~`1.78–1.86 m` tall (`body_scale = 1.0` for `peasants`, `1.02` for `pitchfork_levy`, `1.07` for `flail_men`, `1.14` for `shire_muster`), straw hood or linen coif, coarse belted tunic and leg wraps; braced mob stance when rallying in numbers, panicked flight when broken.
   - **Poses**: `walk` (6), `run` (6), `attack` (4 — pitchfork jab / grain-flail swing), `death` (4, pose 19 `LYING`), `idle` (1).
2. **Reaper / Harvest Reaper** (`reaper`, optional `harvest_reaper` plated variant)
   - **Current stand-ins**: `carpenter`, `sweeper` + prop `fork`.
   - **Silhouette & size**: ~`1.86 m` tall (`body_scale = 1.06` for `reapers`, `1.11` for `harvest_reapers`), broad-brimmed straw harvest hat or hooded linen sun-cloth, rolled sleeves, heavy leather apron (`plated = true` on `harvest_reapers` uses `plate0`/`plate1`), wide two-handed sweeping posture.
   - **Poses**: `walk` (6), `run` (6), `attack` (4 — wide horizontal scythe windup & follow-through sweep), `death` (4, pose 19 `LYING`), `idle` (1).
3. **Shepherd** (`shepherd`)
   - **Current stand-in**: `water_carrier` + prop `stick`.
   - **Silhouette & size**: ~`1.80 m` tall (`body_scale = 1.0`), rough sheepskin cloak/mantle over shoulder, felt hood or cap, slung leather scrip, tall hooked shepherd's crook.
   - **Poses**: `walk` (6 — steady lane stride), `run` (6), `attack` (4 — crook wave/whistle cue), `death` (4, pose 19 `LYING`), `idle` (1).
4. **Pilgrim** (`pilgrim` — already exists in `crowd_figures.gd` `ROBED`)
   - **Current figure**: reuses town's `"pilgrim"` (`water_carrier` in sackcloth + `cross` prop). No new pose sheet required unless Opus wants a distinct Countryside road-pilgrim cut (staff, scrip, cockleshell hat, same 21 poses, ~`1.78 m`).

### Shepherd's dog (`shepherd_dog`)
- **Current stand-in**: `Foundry.now("hound", key)` from `scripts/modes/endless/bosses/hound_meshes.gd` at `DOG_SIZE = 0.95` (~`1.35 m` nose-to-rump, ~`0.95 m` tall).
- **Poses needed** (matching `hound_meshes.gd` `POSES` and `field_folk.gd` `_animate_dog()`):
  - `stand` (1 — alert at Shepherd's heel)
  - `run0`, `run1` (2 — bounding gallop when harrying or returning)
  - `crouch` (1 — low herding crouch)
  - `lunge` (1 — snapping lunge at edge Followers)
  - `dead` (1 — fallen flat on side)
- **Look**: shaggy dark/grey pastoral herding dog (distinct silhouette from the Rat-catcher's bearded bone-coated terriers and the starved black stray curs in `dog_meshes.gd`), enemy-ink edge rim while alive, cleared on death.

### Held props (`crowd_figures.gd` `_props()`, `PROPS = 64` MultiMesh pool)
- **`scythe`** (replaces stand-in `fork` on `reapers` & `harvest_reapers`): ~`2.3 m` curved snath handle with two hand grips and a `1.15 m` long curved steel blade gleaming in bone/enemy ink, held across the body ready to sweep.
- **`grain_flail`** (replaces stand-in `fork` on `flail_men`): ~`1.6 m` ash staff linked by an iron ring to a `0.75 m` iron-banded swingle.
- **`shepherd_crook`** (replaces stand-in `stick` on `shepherds`): ~`2.1 m` gnarled wooden staff with a clear curved hook at top.
- **`shire_standard`** (replaces stand-in `standard` on `shire_muster`): ~`3.2 m` rough timber pole with a torn sheaf-and-pitchfork pennant.

### Scythe arc mark & VFX
- **Scythe arc mark (`scythe_arc_mark`, `scythe_sweep_cut`)**:
  - **Telegraph**: currently uses `DangerZone.set_arc(origin, dir, 4.4..5.0, PI/3, 0.45, windup)` rendered by `vfx_areas.gd` `Kind.TELEGRAPH` in enemy ink. A dedicated woodcut crescent-blade sweep outline / hatched sector (`120°` wide, `4.4–5.0 m` radius) would read specifically as a Reaper's scythe rather than a generic boss arc.
  - **Cut slash**: currently uses `VfxAreas.Kind.SWIPE` (`120°`, `0.32 s`, `EnemyInk`) + `&"foe_blow"`. Needs a crisp curved white-and-enemy-ink scythe flash tracing the `4.4–5.0 m` outer rim as it cuts through the swarm.

---

## 6. Verification commands for Opus

Run from `C:\Users\Home\Documents\plaag-fieldfolk` using the isolated runner (`docs/guidance/godot-tooling.md`):

1. **Standalone Countryside townsfolk check (headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-check --area=countryside --field-folk-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_FIELD_FOLK checks=15 failed=0`
   - Verifies: Countryside Crowd & `FieldFolk` active; only Countryside kinds in Crowd, Pressure ladder, Spawner, and live bands; 3-kind Countryside ladder turnover (`pitchfork_levy,reapers,flail_men` -> `reapers,flail_men,harvest_reapers`); large Peasant Band stands and fights, then breaks and flees once thinned below `8`; small Peasant Band flees on sight; Reaper marks wide enemy-ink scythe arc before cutting, cuts only Followers inside the arc (0 outside), wounds Lead Rat inside the arc, and enters per-Reaper cooldown; Shepherd spawns 1–2 dogs that harry edge Followers and return, and killing the Shepherd sends his dogs running off; Pilgrims flee; Countryside raises Hue and Cry and closes a ring-of-pitchforks Cordon that breaks cleanly on a bitten gap.

2. **Plague Pits & Harbour townsfolk checks (unchanged regressions, headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-check --area=pits --pits-folk-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   $env:PLAAG_TEST_ARGS="--endless-check --area=harbour --harbour-folk-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_PITS_FOLK checks=14 failed=0` and `ENDLESS_HARBOUR_FOLK checks=14 failed=0`.

3. **Areas check including Countryside at step 3 harder than Pits (headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-check --areas-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_AREAS checks=39 failed=0` (previous 37 + 2 Countryside road/roster checks).

4. **Full Town + Areas regression on seeds 43 and 57 (bit-for-bit Town check, headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   $env:PLAAG_TEST_ARGS="--endless-check --seed=57"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_FLOW checks=243 failed=0` on both seeds 43 and 57 (previous 241 + 2 Countryside road/roster checks in `check_areas.gd`), with Town's Crowd, Perks, Pressure, and Church checks bit-for-bit identical to before this lane.

5. **Countryside gameplay probe (headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-probe --area=countryside --seed=43 --limit=240 --spared"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_SAMPLE` prints `"area":"countryside"`, `"area_step":3`, `"hostile_kinds"` containing only Countryside kinds (`pitchfork_levy`, `reapers`), `"field_folk":{"peasant_rallies":...,"peasant_breaks":...,"sweeps_started":...,"sweeps_landed":...,"sweep_kills":...,"sweep_lead_hits":...,"dogs_spawned":...,"dogs_harried":...,"dog_kills":...,"dog_scatters":...,"dogs_returned":...,"dogs_fled":...}`, and zero script errors.

6. **Countryside townsfolk film at 3440x1440 on the hidden desktop:**
   ```powershell
   $env:PLAAG_TEST_RESOLUTION="3440x1440"
   $env:PLAAG_TEST_ARGS="--endless-probe --area=countryside --field-folk-film --seed=43"
   ./tests/run_tests.ps1
   ```
   - **Expect:** `FIELD_FOLK_FILM ok=true area=countryside rallies>=1 breaks>=1 sweeps_started>=1 sweeps_landed>=1 sweep_kills>=0 dogs_harried>=1 dogs_returned>=0 hues>=1 cordons>=1` and 7 frames saved to `$env:PLAAG_TEST_ROOT`:
     - `field_folk_00_peasants_stand_3440x1440.jpg` (large Peasant Band rallying and fighting with pitchforks)
     - `field_folk_01_peasants_break_3440x1440.jpg` (thinned Peasant Band breaking and fleeing)
     - `field_folk_02_reapers_arc_3440x1440.jpg` (Reapers marking wide scythe arcs in enemy ink ahead of the sweep)
     - `field_folk_03_reapers_sweep_3440x1440.jpg` (Reapers sweeping their scythes through Followers)
     - `field_folk_04_shepherds_dogs_3440x1440.jpg` (Shepherds walking with dogs harrying the swarm's edge)
     - `field_folk_05_pilgrims_flee_3440x1440.jpg` (Pilgrims on the road to the Abbey fleeing from the swarm)
     - `field_folk_06_countryside_cordon_3440x1440.jpg` (Countryside Hue and Cry and ring-of-pitchforks Cordon closing in enemy ink)


## Opus review (2026-12-08)

- **Results.** Passed on the first run:
  - ENDLESS_FIELD_FOLK: 15/15.
  - ENDLESS_PITS_FOLK: 14/14.
  - ENDLESS_HARBOUR_FOLK: 14/14.
  - ENDLESS_AREAS: 39/39.
  - ENDLESS_FLOW: 243/243 on seeds 43 and 57 (only the known 'material is null' noise).
  - Quick: 138/138.
- **Film.** The film is `ok=true`, with frames in `films/`.
- **What reads weakly on screen, for the art pass.**
  - Four Reapers' arcs drawn at once overlap into a tangle of outlines round the Lead Rat. The film stages four together, which play rarely does, but the arc mark wants a cut of its own.
  - The dogs are lost in the swarm in the hound stand-in.