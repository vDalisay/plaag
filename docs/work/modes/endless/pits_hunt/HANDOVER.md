# Handover: Plague Pits Exterminators Lane

Branch: `pitshunt` (worktree `C:\Users\Home\Documents\plaag-pitshunt`, cut from `horde`).
Scope: code only (no art made or altered; no shell/Godot execution in this session; Harbour's streets/water, `crowd.gd`, `pressure.gd`, `pits_folk.gd`, and all other Areas' `ROAD` entries in `areas.gd` untouched).

---

## 1. What is done

1. **Plague Pits Exterminators wired into the Road & Roster**
   - `scripts/modes/endless/areas.gd`: edited **only** the Plague Pits' `"exterminators"` line in `ROAD` to `["fumigator", "gravedigger_captain", "bone_burner"]`. No other Area entry or line was touched.
   - `scripts/modes/endless/bosses/roster.gd`: appended `"fumigator"`, `"gravedigger_captain"`, and `"bone_burner"` **after** the four existing keys (`"catcher"`, `"doctor"`, `"executioner"`, `"piper"`) in `SCENES`, added their display names to `NAMES`, and updated `key()` normalization. Because `set_allowed()` iterates `SCENES.keys()`, Town and Harbour keep their exact `["catcher", "doctor", "executioner", "piper"]` order and identical dice draws on seeds 43 and 57.
   - `scripts/modes/endless/bosses/boss_titles.gd`: added `"The Fumigator"`, `"The Gravedigger Captain"`, and `"The Bone-Burner"`.
   - `scripts/modes/endless/bosses/figure.gd`, `hunt.gd`, `ward.gd`, `plates.gd`: added `Figure.STAND_IN` mapping (`fumigator -> doctor`, `gravedigger_captain -> executioner`, `bone_burner -> catcher`) so stand-in woodcut meshes, arrival portraits, boss-bar emblems, Shrug radii, and pose animations work cleanly without modifying any art files or `woodcut.gd` / `portraits.gd`.
   - `scripts/modes/endless/vigilance_director.gd`: gated Journeymen to `JOURNEYMAN_KINDS = ["catcher", "doctor", "executioner", "piper"]` via `_journeyman_pool()`, so no Journeymen spawn for the three Pits Exterminators while Town and Harbour remain bit-for-bit identical.

2. **Dynamic `NavField` obstacle overlay & pocket-safety check (`scripts/game/nav_field.gd`, `scripts/game/colony.gd`)**
   - `NavField.clone()`, `NavField.apply_blockers(extra, rat_margin)`, and `NavField.would_seal_pocket(lead_xy, extra, min_open_cells, min_reach)` allow trenches to stamp real obstacle/flow blockers onto the Colony's navigation field and test via 2D flow-grid BFS whether a candidate trench would trap the Lead Rat inside a closed pocket.
   - `Colony.set_dynamic_blockers(owner_id, blockers)` / `clear_dynamic_blockers(owner_id)` overlay active trenches onto `_base_nav` and immediately call `sim.set_nav_grid(nav.grid())`. When chunk streaming calls `install_nav(field)`, active dynamic blockers are automatically preserved; when no dynamic blockers exist (all Town/Harbour runs), `install_nav()` has zero extra cost or cloning.

3. **The three Plague Pits Exterminators** (each extends `hunt.gd` with Wards at 40% & 75%, Infection to 100%, Trophy drop, title, Square, and enemy-ink telegraphs before every attack lands):
   - **The Fumigator (`scripts/modes/endless/bosses/fumigator.gd`, `scenes/modes/endless/bosses/fumigator.tscn`)**
     - Stand-in figure/portrait: **Plague Doctor (`doctor`)**; tokens: `bottle` (pot) and `fume` (drifting smoke).
     - Holds one wind direction at a time (`wind_dir`, unit XZ), shown by drifting smoke tokens, `&"herb"` puffs, and a downwind `Light.LANE` corridor; wind turns between Wards (`turn_wind()`, `PI * 0.55..0.90`).
     - Marks each pot spot and downwind corridor in enemy ink (`DangerZone` + `Light.LANE`, `POT_MARK_TIME = 1.15 s`) before placing smoking pots (`POT_LIFE = 11.0 s`, up to `3` normal pots, `2` at once every 3rd beat).
     - Smoke drifts downwind at `SMOKE_DRIFT_SPEED = 4.8 m/s` up to `6.5 m` (radius `1.65 m`). Follower rats inside smoke lose health (`SMOKE_DPS = 1.65 / s` ticked every `0.25 s` via `sim.damage_rat()`) and their pre-smoke HP is recorded; rats that leave smoke recover HP (`SMOKE_RECOVER_RATE = 1.50 / s` via `sim.set_rat_hp()`) up to their pre-smoke HP. Lead Rat lingering inside smoke takes `"smoke"` damage after `LEAD_SMOKE_GRACE = 0.85 s`.
     - **Harder Wards**: Ward I (40%) turns the wind, marks and sets **3** destructible smoking pots (`raid_quarry` + `townsfolk` + `InfectionComponent`) with larger plumes (`8.5 m` long, `2.15 m` radius); Ward II (75%) turns the wind again and sets **4** smoking pots with an even larger cloud (`10.5 m` long, `2.60 m` radius). Smashing the Ward pots breaks the Ward and exhausts him.
   - **The Gravedigger Captain (`scripts/modes/endless/bosses/gravedigger_captain.gd`, `scenes/modes/endless/bosses/gravedigger_captain.tscn`)**
     - Stand-in figure/portrait: **Executioner (`executioner`)**; tokens/marks: dark `Marks.band` trench seam, `block` end-markers, `Light.LANE` telegraphs.
     - Marks each trench line in enemy ink (`DIG_MARK_TIME = 1.05 s`, `Light.LANE` + `DangerZone`) before cutting a `9.2 m` trench across the street.
     - While open (`TRENCH_OPEN_TIME = 3.2 s`, `1.8 s` in Wards), the trench registers a `NavField` dynamic blocker (`block_half = 0.55 m` + `0.28 m` rat margin) plus a matching layer-1 `StaticBody3D`, so neither Followers nor the Lead Rat can cross it.
     - **Pocket-safety check**: `can_place_trench()` verifies `LEAD_CLEARANCE = 1.85 m` from the Lead Rat and calls `NavField.would_seal_pocket(..., min_open_cells = 80, min_reach = 12.0)` across all active trenches + the candidate; `choose_safe_trench()` tries multiple offsets, angles, and shorter lengths and skips rather than ever sealing the Lead Rat into a pocket.
     - **Cave-in**: marks the unstable trench corridor (`TRENCH_CAVE_HALF = 2.05 m`) in enemy ink (`Light.LANE` + `DangerZone`) for `CAVE_WARN_TIME = 1.35 s` before collapsing. On collapse, every exposed Follower rat inside the marked corridor dies (`sim.kill_rat()`), Lead Rat inside takes `1.5` damage (`"cave_in"`), and rats outside are untouched.
     - **Closing**: `TRENCH_CLOSE_DELAY = 1.4 s` after cave-in (and immediately on death / exit / pursue), the trench closes, removing its `StaticBody3D` and dynamic `NavField` blocker so the street opens again.
     - **Wards**: Ward I (40%) digs and caves in **2** trenches in sequence; Ward II (75%) digs and caves in **3** trenches with faster cave-ins (`0.85x` warning time).
   - **The Bone-Burner (`scripts/modes/endless/bosses/bone_burner.gd`, `scenes/modes/endless/bosses/bone_burner.tscn`)**
     - Stand-in figure/portrait: **Rat-catcher (`catcher`)**; tokens: `block` + `lantern` (pyre), `splinter` (flying burning bone).
     - Establishes a pyre of the dead in the open street and returns to it between throws (`"return_pyre"` -> `"draw_bone"` -> `"hurl_bone"` -> `"recover"` -> `"return_pyre"`), rekindling nearby if the fight moves `> 22 m` away.
     - Hurls burning bones in parabolic arcs (`BONE_FLIGHT_TIME = 1.25 s`, `BONE_ARC_HEIGHT = 4.4 m`, 2 bones every 3rd throw). Every landing spot is marked in enemy ink first (`Light.RING` + `DangerZone`).
     - On landing, spawns a **ring of fire** (`FIRE_RING_RADIUS = 2.45 m`, `FIRE_RING_HALF = 0.85 m`, open safe inner eye) built from `6` existing `WeaponComponent.FirePatch` nodes (`FIRE_PATCH_RADIUS = 0.82 m`, `FIRE_RING_DURATION = 4.8 s`, `FIRE_BURN_DELAY = 0.25 s`, `dps = 2.5`) around the circumference plus continuous ring-band Follower burn (`sim.damage_rat()` every `0.30 s`) and `Light.RING` ground visual, mirroring `pits_folk.gd`'s Pit Watch fire ring.
     - **Wards**: Ward I (40%) ignites **1** destructible blazing pyre (`raid_quarry` + `townsfolk` + `InfectionComponent`) while hurling burning bone volleys; Ward II (75%) ignites **2** blazing pyres with 2-bone ring volleys. Breaking his pyre(s) ends the Ward and exhausts him.

4. **Verification check & 3440x1440 film probe**
   - `scripts/modes/endless/check_pits_hunt.gd` (wired via `--pits-hunt-check` in `scripts/modes/endless/check_flow.gd`): 30 checks covering Pits-only roster, Town/Harbour order preservation, no Pits Journeymen, every attack mark before landing, Fumigator downwind smoke damage + recovery + Ward wind-turn/pot-count/cloud-growth, Gravedigger Captain NavField blocking + pocket-safety rejection + marked cave-in lethality + trench closing, Bone-Burner pyre return + marked bone landing + `WeaponComponent.FirePatch` fire ring burning + pyre Ward break, and 100% Infection Trophy drops for all three.
   - `scripts/modes/endless/pits_hunt_film.gd` (wired via `--pits-hunt-film` in `scripts/modes/endless/probe.gd`): 10 shots at `3440x1440` filming each Exterminator, every attack mark, landing, and Ward.

---

## 2. Decisions, numbers & Journeymen notes

- **Bone-Burner pyre Ward decision**: **Yes — breaking/scattering his blazing pyre(s) is his Ward mechanic (1 pyre in Ward I, 2 pyres in Ward II).**
  - *Why*: His signature loop already teaches the player where his pyre sits because he walks back to it between throws. Making the pyre itself the destructible Ward objective creates a clear risk/reward skill atom: outside Wards the pyre is his predictable anchor (a punish cue), and during Wards the Colony must weave through ringed fires to tear down the pyre(s) that fuel his volleys. It also matches the spatial-target Ward grammar used by the Rat-catcher and Plague Doctor without adding UI words (`"Pyre  0/1"`, `"Pyre  0/2"`).
- **Fumigator smoke recovery cap**: `_smoke_hurt` stores each rat's pre-smoke `sim.rat_hp(rid)` on first smoke contact rather than clamping to `colony.rat_health`, so tougher Breeds (Sewer Brutes / grown Sewer Kings) recover accurately to their own full HP when leaving smoke, and Pups never over-heal past `pup_health`.
- **Gravedigger Captain trench blocking vs cave-in corridor**: While standing, a trench blocks a narrow `1.10 m` (+ `0.56 m` rat margin) impassable spine across `NavField` and a matching `StaticBody3D` so neither Followers nor Lead Rat can cross. The marked cave-in corridor (`±2.05 m` around the trench spine) covers the trench lips/berms where pushed rats gather, giving both a hard navigation wall and a lethal marked collapse zone that a moving swarm can step back out of in `1.35 s`.
- **Stand-in art mapping**:
  - `fumigator` -> `doctor` figure, portrait, boss-bar stamp, `bottle`/`fume` tokens.
  - `gravedigger_captain` -> `executioner` figure, portrait, boss-bar stamp, `block` tokens + `Marks.band`.
  - `bone_burner` -> `catcher` figure, portrait, boss-bar stamp, `block`/`lantern`/`splinter` tokens.
- **No Journeymen added — what each would need later**:
  - **Fumigator Journeyman (`fumigator_journeyman`)**: `fumigator_journeyman_meshes.gd` at `0.8x` scale (smaller apprentice censer-bearer), registered in `Foundry.KINDS`, added to `VigilanceDirector.JOURNEYMAN_KINDS`; single smoking pot cap (`MAX_NORMAL_POTS = 1`), shorter plume (`4.5 m`, `1.25 m` radius), no Ward (handled automatically by `vigilance_director.gd` clearing `ward_at`).
  - **Gravedigger Captain Journeyman (`gravedigger_captain_journeyman`)**: `gravedigger_captain_journeyman_meshes.gd` at `0.8x` scale (spade-corporal), registered in `Foundry.KINDS` and `JOURNEYMAN_KINDS`; shorter trench (`5.8 m`), cap of `1` open trench at a time, slightly longer cave-in telegraph (`1.6 s`), no Ward.
  - **Bone-Burner Journeyman (`bone_burner_journeyman`)**: `bone_burner_journeyman_meshes.gd` at `0.8x` scale (bone-stoker with portable brazier), registered in `Foundry.KINDS` and `JOURNEYMAN_KINDS`; single-bone throws only, smaller fire ring (`1.8 m` radius, `4` `FirePatch` nodes, `3.2 s` burn), no Ward.
- **Measurements**: No runtime numbers were measured in this session because shell/Godot execution is disabled; Opus runs the checks, bot probes, and film below.

---

## 3. What is not done

- **Woodcut figures, portraits, boss-bar stamps, prop tokens, and ground/effect marks** for the three Pits Exterminators (all listed under Section 5).
- **Journeymen** for the three Pits Exterminators (intentionally omitted per lane spec; requirements noted above).
- **Plague Pits end boss (The Inquisitor)** and **Plague Pits streets/ground/building kit** (out of scope for this lane).
- **Godot parse check, test runs (`--pits-hunt-check`, `--areas-check`, `--pits-folk-check`, `--endless-check` on seeds 43 & 57), film inspection, and git commit** — left for Opus.

---

## 4. Hooks in files outside `scripts/modes/endless/bosses/`

- `scripts/game/nav_field.gd`: added `clone()`, `apply_blockers()`, `would_seal_pocket()`, and `_flood_stats()` for dynamic trench blocking and pocket prevention.
- `scripts/game/colony.gd`: added `_base_nav`, `_dynamic_blockers`, `set_dynamic_blockers()`, `clear_dynamic_blockers()`, `_build_nav_with_blockers()`, and `_refresh_dynamic_nav()`; updated `install_nav()` to preserve active dynamic blockers across chunk rebuilds (zero overhead when empty).
- `scripts/modes/endless/areas.gd`: changed **only** line 72 (`"pits"`'s `"exterminators"` entry) to `["fumigator", "gravedigger_captain", "bone_burner"]`.
- `scripts/modes/endless/plates.gd`: resolved arrival-plate portrait head via `boss.art_kind()` so stand-in portraits render for new Exterminators without modifying `Portraits.HEADS` or Town announcements.
- `scripts/modes/endless/vigilance_director.gd`: added `JOURNEYMAN_KINDS` and `_journeyman_pool()` so Journeymen only draw from kinds that have Journeyman support (Town & Harbour unchanged; Pits spawns no fake Journeymen).
- `scripts/modes/endless/check_flow.gd`: wired `--pits-hunt-check` -> `scripts/modes/endless/check_pits_hunt.gd`.
- `scripts/modes/endless/probe.gd`: wired `--pits-hunt-film` -> `scripts/modes/endless/pits_hunt_film.gd`.

---

## 5. Art needed (for Opus)

All Exterminator figures are cut by `foundry.gd` from `scripts/modes/endless/bosses/*_meshes.gd` (in `Figure.SCALE` units where height = `SCALE * 83.0` m, leaned back `0.46 rad`, drawn at 12 fps), with matching portraits in `portraits.gd` / `plates.gd` (`HEADS`) and HUD boss-bar stamps in `woodcut.gd` (`STAMPS`).

### Figures to cut (`*_meshes.gd`, `foundry.gd`, `portraits.gd`, `woodcut.gd`)

1. **The Fumigator (`fumigator`)**
   - **Stand-in**: Plague Doctor (`doctor`, `SCALE = 0.060` -> ~`4.98 m` crown height, `SIZE = 1.0`, `FAR = 1.45`).
   - **Silhouette & size**: Tall stooped herbalist-apothecary (~`4.9 m` tall) in waxed tarred oilskin coat, brass-rimmed smoke hood/visor with cloth wraps, wide leather belt hung with clay sulphur pots, and a long iron pot-tongs / censer pole (`~2.8 m`).
   - **Poses needed** (`fumigator_meshes.gd` — currently mapped via `pose_action()` to `doctor_meshes.gd`):
     - `walk` (`walk1`..`walk4`), `walk_in`, `entrance` (lifting a smoking pot aloft as sulphur curls out)
     - `mark_pot` (currently `flask` — stooping/swinging tongs forward to plant a pot)
     - `stokes` (currently `vapour` — fanning/stoking smoke downwind)
     - `recover` (currently `bow` — coughing/adjusting hood, exposed)
     - `ward` (raising multiple chained censers/pots), `exhausted` (kneeling amid spilt herbs), `flinch`, `death`
   - **Portrait & boss-bar emblem**: Hooded brass-goggled smoke-mask profile (`portraits.gd`, `woodcut.gd` `"fumigator"`).

2. **The Gravedigger Captain (`gravedigger_captain`)**
   - **Stand-in**: Executioner (`executioner`, `SCALE = 0.058` -> ~`4.81 m` crown height, `SIZE = 1.0`, `FAR = 1.0`).
   - **Silhouette & size**: Broad-shouldered, heavy-booted pit foreman (~`4.8 m` tall) in mud-caked leather coat, battered wide-brim felt hat or iron kettle-cap, coiled trench-rope at hip, wielding a massive two-handed iron-shod trenching spade / pick-mattock (`~3.4 m` haft, wide notched blade).
   - **Poses needed** (`gravedigger_captain_meshes.gd` — currently mapped via `pose_action()` to `executioner_meshes.gd`):
     - `walk` (`walk1`..`walk4`), `walk_in`, `entrance` (driving spade blade into the cobbles)
     - `mark_dig` (currently `arc` — raising spade high overhead to cleave a trench line; `AIMED` 4-quarter cut optional)
     - `cave_in` (currently `block` — slamming heel/spade down to collapse trench walls)
     - `recover` (currently `stuck` — wrenching spade out of heavy earth, exposed)
     - `rest` (currently `land`), `ward` (planting trench-stakes / beckoning earth up), `exhausted`, `flinch`, `death`
   - **Portrait & boss-bar emblem**: Shadowed wide-brim foreman hat with crossed spade/mattock brow (`portraits.gd`, `woodcut.gd` `"gravedigger_captain"`).

3. **The Bone-Burner (`bone_burner`)**
   - **Stand-in**: Rat-catcher (`catcher`, `SCALE = 0.050`, `SIZE = 1.12` -> ~`4.65 m` visual height, `FAR = 1.5`).
   - **Silhouette & size**: Gaunt, charred-aproned pyre-tender (~`4.6 m` tall) with iron-wire face grill / soot-blackened cowl, bone-and-chain mantle, cradling a hooked iron fire-rake (`~2.7 m`) and a glowing charred femur/rib bundle in his throwing hand.
   - **Poses needed** (`bone_burner_meshes.gd` — currently mapped via `pose_action()` to `catcher_meshes.gd`):
     - `walk` / `return_pyre` (`walk1`..`walk4` — hurrying back toward his pyre), `walk_in`, `entrance` (igniting a bone overhead)
     - `draw_bone` (currently `bait` — stooping at the pyre to pull out a flaming bone, exposed)
     - `hurl_bone` (currently `rage` — full overhand arc throw)
     - `recover` (currently `taunt` — shaking soot/sparks off iron gauntlet, exposed)
     - `ward` (stoking blazing pyres with fire-rake), `exhausted`, `flinch`, `death`
   - **Portrait & boss-bar emblem**: Soot-cowl with iron grill and crossed burning bones (`portraits.gd`, `woodcut.gd` `"bone_burner"`).

### Props, tokens & ground/effect marks (`token_meshes.gd`, `vfx`, `light.gdshader`)

- **Smoking pot (`sulphur_pot`)** — replaces stand-in `bottle`: squat ribbed terracotta/iron brazier pot (`~0.75 m` tall, `~0.65 m` wide) with glowing enemy-ink embers in the rim; Ward variant (`~0.95 m`) chained to iron tripod legs (plus a `sulphur_pot_broken` cracked/spilled state).
- **Drifting sulphur smoke (`sulphur_smoke`)** — replaces stand-in `fume` + `&"herb"` + `Light.LANE`: layered woodcut billow puffs (`~0.9–1.6 m`) elongated along `wind_dir` with directional wind-streaks so wind heading reads at a glance at `3440x1440`; enemy-ink downwind lane mark (`6.5–10.5 m` long × `1.65–2.60 m` half-width) filling before the pot lands.
- **Trench cut (`trench_cut`)** — replaces stand-in `Marks.band` + `block` end-markers + `Light.LANE`: jagged dark woodcut fissure across the street (`~9.2 m` long × `1.1 m` wide) flanked by piled earth berms and wooden shoring stakes at both ends, clearly readable as impassable ground.
- **Cave-in mark & collapse (`trench_cave_mark`, `trench_cave_in`)** — replaces stand-in `Light.LANE` + `&"topple"` / `&"stomp"`: wide hatched enemy-ink fracture band (`~9.2 m` × `4.1 m` total width) cracking inward as the `1.35 s` timer fills, then inward-falling clods/earth wave + dark rubble scar that fades as the trench closes.
- **Pyre of the dead (`bone_pyre`, `bone_pyre_ward`)** — replaces stand-in `block` + `lantern`: stacked charred timbers and woodcut skulls/bones (`~1.8 m` wide, `~1.6 m` tall; Ward pyre `~2.2 m` tall with roaring flame crown and enemy-ink ring `radius = 1.55 m`, plus a scattered/extinguished ash state when broken).
- **Burning bone in flight (`burning_bone`)** — replaces stand-in `splinter`: charred woodcut femur/skull-rib (`~0.85 m` long) spinning along the `4.4 m`-high parabolic arc with trailing ink-and-amber flame licks.
- **Ringed fire & landing mark (`bone_fire_ring`)** — replaces stand-in `Light.RING` + 6 `WeaponComponent.FirePatch` clusters: enemy-ink target ring (`radius = 2.45 m`, band half-width `0.85 m`, clearly open inner eye) filling over `1.25 s` during flight, erupting into a ring of bone-ash embers and woodcut fire tongues matching `WeaponComponent.FirePatch` so the ring perimeter vs safe center reads cleanly at `3440x1440`.

---

## 6. Verification commands for Opus

Run from `C:\Users\Home\Documents\plaag-pitshunt` using the isolated runner (`docs/guidance/godot-tooling.md`):

1. **Standalone Plague Pits Exterminators check (headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-check --area=pits --pits-hunt-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_PITS_HUNT checks=30 failed=0`
   - Verifies: Pits roster draws only the three (`fumigator`, `gravedigger_captain`, `bone_burner`), Town & Harbour preserve exact `["catcher", "doctor", "executioner", "piper"]` order, no Pits Journeymen, every attack marked in enemy ink before landing, Fumigator downwind smoke damage + recovery + Ward wind-turn/pot-count/cloud-growth, Gravedigger Captain NavField trench blocking + pocket-safety rejection + marked cave-in killing only rats inside + trench closing/reopening, Bone-Burner pyre return + marked bone arc + `WeaponComponent.FirePatch` ringed fire burning only rats on the ring + pyre Ward break, and all three beaten at 100% Infection dropping their Trophies.

2. **Areas check (verifies Pits road table & roster, headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-check --areas-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_AREAS checks=37 failed=0`

3. **Plague Pits townsfolk regression check (headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-check --area=pits --pits-folk-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_PITS_FOLK checks=14 failed=0`

4. **Full Town regression on seeds 43 and 57 (Town Exterminators & dice order unchanged, headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   $env:PLAAG_TEST_ARGS="--endless-check --seed=57"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_FLOW checks=241 failed=0` on both seeds 43 and 57, with Town Exterminators drawn in the exact same order on the exact same dice.

5. **Plague Pits Exterminators film at 3440x1440 on the hidden desktop:**
   ```powershell
   $env:PLAAG_TEST_RESOLUTION="3440x1440"
   $env:PLAAG_TEST_ARGS="--endless-probe --area=pits --pits-hunt-film --seed=43"
   ./tests/run_tests.ps1
   ```
   - **Expect:** `PITS_HUNT_FILM ok=true` and 10 frames saved to `$env:PLAAG_TEST_ROOT`:
     - `pits_hunt_00_fumigator_pot_mark_3440x1440.jpg`
     - `pits_hunt_01_fumigator_smoke_drift_3440x1440.jpg`
     - `pits_hunt_02_fumigator_ward_cloud_3440x1440.jpg`
     - `pits_hunt_03_gravedigger_trench_mark_3440x1440.jpg`
     - `pits_hunt_04_gravedigger_trench_open_3440x1440.jpg`
     - `pits_hunt_05_gravedigger_cave_mark_3440x1440.jpg`
     - `pits_hunt_06_gravedigger_cave_in_3440x1440.jpg`
     - `pits_hunt_07_bone_burner_bone_mark_3440x1440.jpg`
     - `pits_hunt_08_bone_burner_fire_ring_3440x1440.jpg`
     - `pits_hunt_09_bone_burner_ward_pyres_3440x1440.jpg`


## Opus review (2026-12-08)

- **Fixed.**
  - **Gravedigger Captain scene.** `gravedigger_captain.tscn` was written under scripts/, but roster.gd preloads it from scenes/. It is moved.
  - **The town's Plague Doctor.** `hunt.gd runs_during_ward()` had lost `raid.active`, which would change him. It is back: `kind == "doctor" and raid.active`.
  - **Off-screen boss arrow.** `world_overlay._draw_boss_arrow` looked up a woodcut stamp by the new kinds' names, a script error every frame. It now falls back to `art_kind()`, the stand-in's head.
  - **Fumigator's smoke.** It dealt `damage_rat` every 0.25 s, but Colony wounds are whole (colony.gd `single_wounds`), so every tick was a full wound and a Follower died almost on touching the smoke. It now deals one wound for each `SMOKE_WOUND_EVERY` (1.0 s) a rat stays in the smoke. The check waits long enough for the first wound.
  - **Bone-Burner check.** The ring is now judged on its own burns (`ring_burned_ids`), because other things in a live street can wound a rat placed outside it.
  - **Trophy check.** It notes "beaten" before the round frees the boss, and accepts a Trophy that is `taken` as well as one that `lies`.
- **Results.**
  - ENDLESS_PITS_HUNT: 30/30.
  - ENDLESS_PITS_FOLK: 14/14.
  - ENDLESS_AREAS: 37/37.
  - ENDLESS_FLOW: 241/241 on seed 43. On seed 57 the known flakes (great-blow dodge, then Gnaws) came and went between runs on a loaded machine.
  - Quick: 138/138.
- **Film.** The film is `ok=true`, with frames in `films/`.
- **Not tuned.** The Bone-Burner's ring fire also deals a whole wound per burn tick (0.30 s), which is right for fire. The Fumigator's Lead Rat smoke hit (1.0 each 0.95 s after a 0.85 s grace) wants a playtest.