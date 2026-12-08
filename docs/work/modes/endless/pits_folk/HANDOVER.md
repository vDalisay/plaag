# Handover: Plague Pits Townsfolk Lane

Branch: `pitsfolk` (worktree `C:\Users\Home\Documents\plaag-pitsfolk`, cut from `horde`).
Scope: code only (no art made or altered; no shell/Godot execution in this session; Harbour's streets, ground, water, kit, and `harbour_folk.gd` untouched).

---

## 1. What is done

1. **Plague Pits added to the Road of Areas (`scripts/modes/endless/areas.gd`)**
   - Inserted `"pits"` (`"The Plague Pits"`, `step = 2`) into `ROAD` between `"harbour"` (`step = 1`) and `"abbey"` (`step = 4`):
     - `ground_kit`, `building_kit`, `streets`: the town's (`"town"`, `TOWN_STREETS`) as stand-ins;
     - `townsfolk`: `"pits"`;
     - `exterminators`: `["piper", "catcher", "doctor", "executioner"]` as stand-ins until the Fumigator, the Gravedigger Captain and the Bone-Burner are built;
     - `end_boss`: `"bell_end"`, `end_boss_title`: `"The Bell of Saint Roch"` as a stand-in until the Inquisitor is built;
     - `next`: `""`.
   - Left `"harbour"`'s `"next"` as `""` so Walk on never skips ahead and the Harbour still offers only End here until the Pits' streets and end boss exist.
   - `--area=pits` starts a run straight in the Plague Pits with step-2 difficulty scaling (`health x1.82`, `damage x1.32`, `pressure x1.44`).

2. **Area-driven Pits townsfolk wiring (`scripts/modes/endless/crowd.gd`, `crowd_minds.gd`, `pressure.gd`, `vigilance_director.gd`, `lean.gd`, `scripts/game/spawner.gd`, `scripts/game/townsperson.gd`)**
   - `crowd.gd` reads `Areas.of(scene.area_id).get("townsfolk", "town")` into `folk_set`.
   - When `folk_set == "pits"`:
     - `KINDS`, `ARRIVALS`, `FEASTS`, and `HOSTILE` switch to `PITS_BASE_KINDS`, `PITS_ARRIVALS`, `PITS_FEASTS`, plus hostile rungs registered from `data/endless/pits_pressure_ladder.tres`.
     - `crowd.pits` (`scripts/modes/endless/pits_folk.gd`) is instantiated and stepped inside `crowd._physics_process()`.
     - Exterminator retinues use `PITS_RETINUE_SPEC` (Pit Watch with torches and standards).
     - `default_passive_kind()` -> `"corpse_bearers"`, `default_hostile_kind()` -> `"gravediggers"`, `escort_band_kind(v)` -> `"flagellants"` if `v >= 2.2` else `"corpse_bearers"`.
     - `lean.gd` maps all Pits kinds to Archetypes (`corpse_bearers -> Brood`, `flagellants -> Carrion`, `gravediggers`/`mattock_men -> Frenzy`, `pit_watch`/`pyre_keepers`/`pit_wardens -> Glutton`).
     - `vigilance_director.gd` adds `HEAD` credit costs for every Pits kind.
     - `spawner.gd` `configure_area("pits")` switches resident/spawner definitions to `PITS_MINUTE_TYPES` and `data/endless/pits_pressure_ladder.tres`, with `resident_def()` defaulting plain residents to `pits_corpse_bearer`.
   - **Town & Harbour bit-for-bit preservation**: when `folk_set == "town"` or `"harbour"`, `crowd.pits` stays `null`, Town and Harbour tables/ladders/behaviours are completely untouched, and no extra dice draws occur on Town seeds 43/57 or Harbour.

3. **Four Plague Pits townsfolk (`scripts/modes/endless/pits_folk.gd`, `crowd.gd`, `crowd_minds.gd`, `pressure.gd`, `townsperson.gd`, `data/townsfolk/pits_*.tres`, `data/weapons/spade.tres`)**
   - **Corpse-bearers (`corpse_bearers`, `pits_corpse_bearer.tres`)**:
     - The Pits' common kind (`style = "market"`, milling in the street; arrivals: `"Corpse-bearers in the lane"`, feast: `"Carts for the pits"`). Stand-in roles: `baker`, `water_carrier`, `market_seller`, `washerwoman`.
     - When startled into flight (`crowd_minds.scare()` and `Person.PANIC` for Crowd; `townsperson._flee()` for residents), `PitsFolk.try_drop_corpse()` / `try_drop_corpse_resident()` drops one carried corpse behind them (once per bearer) via `crowd.drop_corpse()`.
     - **Existing feeding & food code only**: `crowd.drop_corpse()` allocates from the existing `crowd._meals` pool (`Corpse` node, `meals_left = 1`, added to group `"corpses"`) and lays the lying figure into `crowd.bodies` (`bodies.lay()`), so Followers and the Lead Rat feed on it exactly like a fallen townsperson with no new economy.
   - **Gravediggers (`gravediggers`, late-ladder `mattock_men`, `pits_gravedigger.tres`, `spade.tres`)**:
     - The Pits' tough kind (`style = "gravediggers"`). Stand-in roles: `carpenter`, `sweeper` with prop `fork`.
     - `PitsFolk.steer_gravedigger()` throws spadefuls of earth in a short arc (`EARTH_THROW_MIN = 2.0 m` to `EARTH_THROW_RANGE = 8.5 m`, `EARTH_FLIGHT = 0.95 s`, `EARTH_ARC_HEIGHT = 2.6 m`, `EARTH_RADIUS = 1.65 m`) onto nearby Follower rats (`ColonySim.query_crowd()`).
     - **Fairness**: marks the landing spot in enemy ink with a pooled `DangerZone` (`crowd.new_zone(EARTH_RADIUS)`) for the full `0.95 s` flight before landing so a moving swarm can step out; per-Gravedigger cooldown (`EARTH_COOLDOWN = 4.2 s`, `EARTH_MATTOCK_CD = 3.4 s`), capped at `MAX_EARTH_THROWS = 3` active throws at once with `MIN_EARTH_GAP = 2.6 m` between marks.
     - **Followers only**: `_land_earth()` kills/buries up to `EARTH_MAX_KILLS = 4` (`5` for `mattock_men`) Follower rats inside `EARTH_RADIUS` via `ColonySim.kill_rat()` and scatters nearby Followers with `knockback_circle()`. It never calls `lead.hit()` or `Impact.boom()` and never hits the Lead Rat.
   - **Flagellants (`flagellants`, `pits_flagellant.tres`)**:
     - Reuses the town's `"flagellants"` figure (`washerwoman`) and marching procession (`style = "flagellants"`, arrivals: `"Flagellants at the pits"`, feast: `"Whips in the lane"`).
     - **Strictly gated behind `crowd.pits != null`** (the town's Flagellants are unchanged).
     - **Whip lash**: `PitsFolk.try_flagellant_lash()` triggers during `crowd_minds._march()` when Follower rats are within `LASH_RADIUS = 3.6 m`, pushing them back away from the Flagellant (`ColonySim.knockback_circle(..., LASH_PUSH = 3.2 m, false, 0.0)`) with a `SWIPE` enemy-ink mark and `&"broom"` burst.
     - **Spreading frenzy**: lashing rouses the Flagellant and every living Flagellant within `FRENZY_SPREAD_RADIUS = 7.5 m` for `FRENZY_DURATION = 4.5 s`. Frenzied Flagellants move faster (`FRENZY_SPEED_MULT = 1.45` in `_march()`, band anchor `1.35x` while any member is frenzied) and lash faster (`LASH_FRENZY_CD = 1.15 s` vs calm `LASH_COOLDOWN = 2.0 s`), with existing cooldowns trimmed to `<= 0.6 * LASH_FRENZY_CD`.
   - **The Pit Watch (`pit_watch`, late-ladder `pyre_keepers`, `pit_wardens`, `pits_watch.tres`, `pits_pyre_keeper.tres`)**:
     - Torch-bearers keeping the pyres (`style = "pit_watch"`, plated, ranked). Stand-in roles: `lantern_watchman`, `town_guard`, props `torch` / `standard`.
     - Replaces Town's Watch for Pits **Hue and Cry** (`_pick_hue_kind`) and **Cordon** (`_pick_cordon_kind`).
     - **Closing ring of fire**:
       - Marked in enemy ink on the ground via `pressure.gd`'s existing Cordon `ENEMY_RIM` ring.
       - On `trigger_cordon()`, `PitsFolk.on_cordon_started()` spawns up to `FIRE_PATCH_MAX = 12` existing `WeaponComponent.FirePatch` nodes spaced around living Cordon slots and moves them inward with the closing radius (retiring any patch whose slot dies, and clearing all patches on `_release_cordon()`).
       - `PitsFolk._step_fire_ring()` burns rats touching any living arc of the closing ring line (`|dist - radius| <= FIRE_RING_HALF = 1.1 m`): Follower rats take fire damage via `ColonySim.damage_rat()` (`FIRE_TICK = 0.25 s`, `FIRE_RAT_DAMAGE = 1.0`, emitting `&"flame"` / `&"smoke"`), and the Lead Rat takes `"fire"` damage via `lead.hit(FIRE_LEAD_DAMAGE, ..., "fire")` after `FIRE_BURN_DELAY = 0.25 s` of contact (matching `WeaponComponent.FirePatch`).
       - `pressure.gd post()` skips `_clear_of_fire()` for Pit Watch so they march steadily inward carrying their own fire ring.

4. **Plague Pits 15-minute pressure ladder (`data/endless/pits_pressure_ladder.tres`)**
   - `max_active = 3`, `retire_seconds = 60.0`, `hue_base_seconds = 90.0`, `hue_min_seconds = 48.0`, `cordon_base_seconds = 180.0`, `cordon_min_seconds = 110.0`, `cordon_from_seconds = 120.0`.
   - Five rungs (minimal UI words):
     1. `1.0 min` — `gravediggers` (toast: `"Gravediggers"`, feast: `"Spades in the mud"`)
     2. `2.6 min` — `pit_watch` (toast: `"The Pit Watch"`, feast: `"Torches round the pits"`)
     3. `5.5 min` — `mattock_men` (toast: `"Mattock-men"`, feast: `"The pit-gangs come"`)
     4. `9.0 min` — `pyre_keepers` (toast: `"Pyre-keepers"`, feast: `"The pyres turn out"`)
     5. `12.2 min` — `pit_wardens` (toast: `"Pit Wardens"`, feast: `"The Pit Watch closes ranks"`)

5. **Verification checks & 3440x1440 film probe**
   - `scripts/modes/endless/check_pits_folk.gd` (wired via `--pits-folk-check` in `scripts/modes/endless/check_flow.gd`): 14 checks covering Pits-only kinds across Crowd/Ladder/Spawner, 3-kind ladder turnover, Corpse-bearers dropping a real `"corpses"` meal that Followers feed on, Gravediggers marking before landing and burying Followers only while never hitting the Lead Rat, Flagellants pushing Followers back and spreading frenzy (faster speed & shorter lash cooldown) to a neighbour, and Pit Watch Hue and Cry, closing fire-ring Cordon burning a rat on the ring line, and gap-break clearing the fire ring.
   - `scripts/modes/endless/check_areas.gd`: extended for `["town", "harbour", "pits", "abbey"]`, `--area=pits` at step 2 harder than Harbour (`town < harbour < pits < abbey`), Harbour still offering only End here, and Pits Exterminator roster (+2 checks: `ENDLESS_AREAS` `35 -> 37`, `ENDLESS_FLOW` `239 -> 241`).
   - `scripts/modes/endless/pits_folk_film.gd` (wired via `--pits-folk-film` in `scripts/modes/endless/probe.gd`): 7 shots at `PLAAG_TEST_RESOLUTION` (`3440x1440`) filming all four Pits townsfolk, plus `"pits_folk"` telemetry added to `ENDLESS_SAMPLE`.

---

## 2. Numbers, decisions & names for `GLOSSARY.md`

- **New plain kind/rung names for `GLOSSARY.md`** (matching Harbour's plain naming style):
  - `corpse_bearers` — **Corpse-bearers** (common passive kind; drop carried corpses as food when fleeing)
  - `gravediggers` — **Gravediggers** (early tough kind; throw marked earth spadefuls at Followers)
  - `mattock_men` — **Mattock-men** (mid-ladder stronger Gravediggers: faster earth cooldown, up to 5 Followers buried)
  - `pit_watch` — **The Pit Watch** (torch-bearing Watch; Pits Hue and Cry and closing ring-of-fire Cordon)
  - `pyre_keepers` — **Pyre-keepers** (late-ladder Pit Watch in greater numbers and rank)
  - `pit_wardens` — **Pit Wardens** (final-rung Pit Watch with standards and heaviest ranks)
  - (`flagellants` already exists in the town and is reused for the Pits' Flagellants.)
- **Earth throw vs melee swing**: Gravediggers do not enter `Person.SWING` when throwing earth (which would trigger `crowd._resolve()`'s `Impact.boom` at `0.42 s` before the `0.95 s` earth arc lands); instead they pause briefly (`_throw_pause = 0.35 s`) while the `DangerZone` mark fills and earth flies, guaranteeing no damage lands before the mark completes and the Lead Rat is never struck by earth.
- **Fire ring coverage**: Up to `12` `WeaponComponent.FirePatch` nodes (radius `1.35 m`, `burn_delay = 0.25 s`) travel around the Cordon's circumference so existing fire VFX, lights, scorches and fire-zone semantics work out of the box, paired with `_step_fire_ring()` checking the continuous ring line (`|r - cordon.radius| <= 1.1 m`) on living slots so no rat can slip between two patches on a living arc without burning.
- **Stand-in VFX**:
  - Dropped corpse: `crowd.bodies.lay()` + `&"topple"` burst (existing corpse feeding visuals).
  - Thrown earth: `crowd.new_zone(EARTH_RADIUS)` enemy-ink `DangerZone` mark + `&"dust"` / `&"stomp"` particles + `&"blot"` ground decal.
  - Whip lash: `&"broom"` burst + `VfxAreas.Kind.SWIPE` in `EnemyInk.mark_or(...)`.
  - Fire ring: `pressure.gd`'s `ENEMY_RIM` in `EnemyInk` + `WeaponComponent.FirePatch` flames + `&"flame"` / `&"smoke"` on ring burn.
- **Measurements**: No runtime numbers were measured in this session because shell execution is disabled; Opus runs the checks, probe, and film below.

---

## 3. What is not done

- **Plague Pits streets, ground kit, building kit, and lighting** (Town kit stands in).
- **Plague Pits Exterminators** (Fumigator, Gravedigger Captain, Bone-Burner; Town's four stand in) and **end boss** (Inquisitor; `bell_end` stands in).
- **Enabling Walk on from Harbour -> Plague Pits** (`areas.gd` `"harbour".next` stays `""` until Pits streets & Inquisitor exist).
- **Plague Pits townsfolk art, props, and effect drawings** (all listed under "Art needed" below).
- **Adding the new Pits names to `GLOSSARY.md`**.
- **Godot parse check, test runs, bot runs, film review, and git commit** — left for Opus.

---

## 4. Hooks in files outside `scripts/modes/endless/`

- `scripts/game/spawner.gd`: added `PITS_LADDER_PATH`, `PITS_MINUTE_TYPES`, `"pits"` branch in `configure_area(folk_set)`, and `"pits"` fallback in `resident_def()` returning `pits_corpse_bearer` instead of `null`.
- `scripts/game/townsperson.gd`: added `PITS_CORPSE_BEARER_ROLES`, stand-in role selection in `_role_scene()` gated on `def.id.begins_with("pits_")`, and resident Corpse-bearer drop call in `_flee()` gated on `def.id == "pits_corpse_bearer"`.
- `data/weapons/spade.tres`: new `WeaponDef` resource for resident Gravediggers.
- `data/townsfolk/pits_corpse_bearer.tres`, `pits_flagellant.tres`, `pits_gravedigger.tres`, `pits_watch.tres`, `pits_pyre_keeper.tres`: new `TownsfolkDef` resources.
- `data/endless/pits_pressure_ladder.tres`: new `PressureLadder` resource for the Plague Pits.

---

## 5. Art needed (for Opus)

All Crowd figures in `scripts/modes/endless/crowd_figures.gd` are baked from rigged `.glb` scenes at `res://Assets/characters/<role>/<role>.glb` into 21 consecutive poses at 12 fps (`WIDTH = 512` pose texture, `LIVE = 112` / `BODIES = 112` per role, human height ~`1.75–1.88 m`).

Required animation clips and frame counts on every character rig (`crowd_figures.gd` `CLIPS`):
- `walk` — 6 frames (poses `0..5`, shares `0.0..0.8334`)
- `run` — 6 frames (poses `6..11`, shares `0.0..0.8334`)
- `attack` — 4 frames (poses `12..15`, shares `0.0..0.75`)
- `death` — 4 frames (poses `16..19`, shares `0.25..1.0`; pose `19` is `LYING`)
- `idle` — 1 frame (pose `20`, share `0.0`)
- Plus optional `hurt` clip and `Arm-1` / `Arm1` bones + `Grip1` socket for live `Townsperson` residents in `townsperson.gd`.

### Character figures to draw/model
1. **Corpse-bearer** (`corpse_bearer`)
   - **Current stand-ins**: `baker`, `water_carrier`, `market_seller`, `washerwoman`.
   - **Silhouette & size**: ~`1.78 m` tall (`body_scale = 1.0`), hooded sacking cloak / heavy apron, cloth tied across nose/mouth, hunched shoulder carrying a **shrouded bundle / corpse sack** (`~1.25 x 0.45 x 0.35 m`, separate drop prop or two-variant rig so the sack disappears once dropped).
   - **Poses**: `walk` (6 — heavy trudging gait under load), `run` (6 — empty-handed panicked flight after dropping load), `attack` (4 — fallback/shove), `death` (4, pose 19 `LYING`), `idle` (1).
2. **Gravedigger / Mattock-man** (`gravedigger`, optional `mattock_man` variant)
   - **Current stand-ins**: `carpenter`, `sweeper` + prop `fork`.
   - **Silhouette & size**: ~`1.84 m` tall (`body_scale = 1.03` for `gravediggers`, `1.08` for `mattock_men`), wide-brimmed dirt-stained hat or headscarf, muddy smock and thick boots, sturdy two-handed digging/heaving posture.
   - **Poses**: `walk` (6), `run` (6), `attack` (4 — scoop and heave earth overhead/forward), `death` (4, pose 19 `LYING`), `idle` (1).
3. **Flagellant** (`flagellant`)
   - **Current stand-in**: Town's `"flagellants"` (`washerwoman` with rhythmic forward lean).
   - **Silhouette & size**: ~`1.78 m` tall (`body_scale = 1.0`), barefoot penitent in torn sackcloth / bare scarred back, pointed hood or cloth cap, knotted scourge/whip raised in right hand.
   - **Poses**: `walk` (6 — marching procession gait), `run` (6 — frenzied driven stride), `attack` (4 — wide whip lash sweep), `death` (4, pose 19 `LYING`), `idle` (1).
4. **The Pit Watch — Torch-bearer, Pyre-keeper & Pit Warden** (`pit_watch`, optional `pyre_keeper` / `pit_warden` variants)
   - **Current stand-ins**: `lantern_watchman`, `town_guard` (in `ENEMIES` for enemy-ink trim) + props `torch` / `standard`.
   - **Silhouette & size**: ~`1.86 m` tall (`body_scale = 1.07` for `pit_watch`, `1.10` for `pyre_keepers`, `1.14` for `pit_wardens`), kettle-helm or iron mask/hood over heavy waxed cloak and breastplate (`plated = true` uses `plate0`/`plate1`), pitch-soaked torch or brazier-pole held forward to tend the pyres.
   - **Poses**: `walk` (6), `run` (6), `attack` (4 — torch sweep / jab), `death` (4, pose 19 `LYING`), `idle` (1).

### Held props (`crowd_figures.gd` `_props()`, `PROPS = 64` MultiMesh pool)
- **`spade` / `mattock`** (replaces stand-in `fork` on Gravediggers & Mattock-men): ~`1.75 m` wooden haft with iron-shod wooden grave-spade blade (or double-headed iron mattock for `mattock_men`).
- **`flagellant_whip`**: ~`1.1 m` wooden handle with three knotted leather tails/barbs.
- **`pyre_torch` / `pits_standard`**: ~`2.1 m` pitch-wrapped iron cresset torch (matching `FireProps` amber emissive flame) for Pit Watch & Pyre-keepers, plus a blackened bone-and-ember banner (~`2.8 m`) for `pit_wardens`.

### Pits-specific objects & ground/effect marks
- **Dropped corpse (`shrouded_corpse`)**: currently reuses the bearer's `Bodies` lying pose (`pose 19 LYING`, `~1.7 m` long). A dedicated sewn-shroud / burial-sack lying body mesh (`~1.65 x 0.55 x 0.32 m`, bound with hemp cord, matching `bodies.gd` meal wear) will read immediately as dropped pit-dead rather than a newly fallen townsperson.
- **Thrown earth spadeful & landing mark (`earth_clod`, `earth_mark`)**:
  - **In flight**: dark woodcut clod + trailing dirt flecks (`~0.55 m` across) arcing along `EARTH_ARC_HEIGHT = 2.6 m` over `0.95 s`.
  - **Landing mark**: currently uses `crowd.new_zone(1.65)` (enemy-ink `DangerZone` torus + growing disc). A dedicated cross-hatched earth-pit / clod-burst decal (`radius = 1.65 m`) on impact to replace stand-in `&"blot"` + `&"stomp"` will make buried earth read distinctly from stone impacts.
- **Whip lash (`whip_lash`)**: currently uses `&"broom"` + `VfxAreas.Kind.SWIPE` (`radius = 3.6 m`, `120°` arc, `0.30 s`) in enemy ink. Needs a dedicated thin curved woodcut lash/cracked-air cut (`radius = 3.6 m`) plus a subtle frenzy-mark cue over roused Flagellants (currently reuses `p.warned` shout prop).
- **Fire ring (`pit_fire_ring`)**: currently combines `pressure.gd`'s `ENEMY_RIM` ring in enemy ink with up to 12 `WeaponComponent.FirePatch` flame-tongue clusters (`radius = 1.35 m` each) marching around the circumference. A dedicated continuous low-woodcut ember/flame ring mark in `vfx_areas.gd` / `vfx_area.gdshader` paired with the enemy-ink rim would read as one unbroken wall of pyre fire at 3440x1440.

---

## 6. Verification commands for Opus

Run from `C:\Users\Home\Documents\plaag-pitsfolk` using the isolated runner (`docs/guidance/godot-tooling.md`):

1. **Standalone Plague Pits townsfolk check (headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-check --area=pits --pits-folk-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_PITS_FOLK checks=14 failed=0`
   - Verifies: Pits Crowd & `PitsFolk` active; only Pits kinds in Crowd, Pressure ladder, Spawner, and live bands; 3-kind Pits ladder turnover; Corpse-bearer drops a `"corpses"` meal that Followers feed on; Gravedigger marks landing spot in `DangerZone` before earth lands and buries Followers only while never hitting the Lead Rat; Flagellant lash pushes Followers back and frenzy spreads to a neighbour (higher move speed, shorter lash cooldown); Pit Watch raises Hue and Cry (`pit_watch`), closes a ring of fire (`FirePatch` + ring burn) that burns a rat touching it, and breaks cleanly on a bitten gap.

2. **Harbour townsfolk check (unchanged regression, headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-check --area=harbour --harbour-folk-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_HARBOUR_FOLK checks=14 failed=0`

3. **Areas check including Pits on the road & Harbour still ending here (headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-check --areas-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_AREAS checks=37 failed=0` (previous 35 + 2 Pits road/roster checks).

4. **Full Town + Areas regression on seeds 43 and 57 (bit-for-bit Town check, headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   $env:PLAAG_TEST_ARGS="--endless-check --seed=57"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_FLOW checks=241 failed=0` on both seeds 43 and 57 (previous 239 + 2 Pits road/roster checks in `check_areas.gd`), with Town's Crowd, Perks, Pressure, and Church checks bit-for-bit identical to before this lane.

5. **Plague Pits gameplay probe (headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-probe --area=pits --seed=43 --limit=240 --spared"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_SAMPLE` prints `"area":"pits"`, `"area_step":2`, `"hostile_kinds"` containing only Pits kinds (`gravediggers`, `pit_watch`), `"pits_folk":{"corpses_dropped":...,"earth_thrown":...,"earth_landed":...,"earth_kills":...,"lashes_landed":...,"rats_lashed":...,"frenzy_spreads":...,"fire_ring_burns":...}`, and zero script errors.

6. **Plague Pits townsfolk film at 3440x1440 on the hidden desktop:**
   ```powershell
   $env:PLAAG_TEST_RESOLUTION="3440x1440"
   $env:PLAAG_TEST_ARGS="--endless-probe --area=pits --pits-folk-film --seed=43"
   ./tests/run_tests.ps1
   ```
   - **Expect:** `PITS_FOLK_FILM ok=true area=pits drops>=1 earth_thrown>=1 earth_landed>=1 earth_kills>=0 lashes>=1 frenzy_spreads>=1 hues>=1 cordons>=1 fire_burns>=0` and 7 frames saved to `$env:PLAAG_TEST_ROOT`:
     - `pits_folk_00_corpse_bearers_3440x1440.jpg` (Corpse-bearers milling in the lane)
     - `pits_folk_01_corpse_drop_3440x1440.jpg` (Corpse-bearers fleeing, dropped corpses laid in the street with Followers feeding)
     - `pits_folk_02_gravediggers_mark_3440x1440.jpg` (Gravediggers throwing earth with enemy-ink landing marks ahead of landing)
     - `pits_folk_03_gravediggers_bury_3440x1440.jpg` (Earth spadefuls landing on Followers)
     - `pits_folk_04_flagellants_lash_3440x1440.jpg` (Flagellant procession lashing Followers back and spreading frenzy)
     - `pits_folk_05_watch_hue_3440x1440.jpg` (Pit Watch Hue and Cry rushing in with torches)
     - `pits_folk_06_watch_fire_cordon_3440x1440.jpg` (Pit Watch Cordon closing its enemy-ink ring of fire)


## Opus review (2026-12-08)

- **Fixed.** check_pits_folk.gd and pits_folk_film.gd assigned an untyped array literal to the typed `Band.route` (`Array[Vector3]`). This is a script error that stopped the check at 8 of 14. Both now `clear()` and `append()`.
- **Results.**
  - ENDLESS_PITS_FOLK: 14/14.
  - ENDLESS_HARBOUR_FOLK: 14/14.
  - ENDLESS_AREAS: 37/37.
  - ENDLESS_FLOW: 241/241 on seeds 43 and 57. Seed 57 hit the known great-blow dodge flake once, then passed on rerun.
  - Quick: 138/138.
- **Film.** The film is `ok=true`, with frames in `films/`.
  - In the film, earth landed once but buried no one, and no rat touched the fire ring. The check covers both.
- **What reads weakly on screen, for the art pass.**
  - The ring of fire looks like an ordinary Cordon: no flame line shows along it.
  - The earth mark is a plain ring.
  - The dropped corpses lie as the town's fallen figures.