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
   - **Portrait & boss-bar emblem**: Hooded brass-goggled smoke-mask profile (`portraits.gd`, `woodcut.gd` `"fumigator"`). **Drawn** with his announce page; see "Art: the Fumigator's and the Gravedigger Captain's pages and heads" below.

2. **The Gravedigger Captain (`gravedigger_captain`)**
   - **Stand-in**: Executioner (`executioner`, `SCALE = 0.058` -> ~`4.81 m` crown height, `SIZE = 1.0`, `FAR = 1.0`).
   - **Silhouette & size**: Broad-shouldered, heavy-booted pit foreman (~`4.8 m` tall) in mud-caked leather coat, battered wide-brim felt hat or iron kettle-cap, coiled trench-rope at hip, wielding a massive two-handed iron-shod trenching spade / pick-mattock (`~3.4 m` haft, wide notched blade).
   - **Poses needed** (`gravedigger_captain_meshes.gd` — currently mapped via `pose_action()` to `executioner_meshes.gd`):
     - `walk` (`walk1`..`walk4`), `walk_in`, `entrance` (driving spade blade into the cobbles)
     - `mark_dig` (currently `arc` — raising spade high overhead to cleave a trench line; `AIMED` 4-quarter cut optional)
     - `cave_in` (currently `block` — slamming heel/spade down to collapse trench walls)
     - `recover` (currently `stuck` — wrenching spade out of heavy earth, exposed)
     - `rest` (currently `land`), `ward` (planting trench-stakes / beckoning earth up), `exhausted`, `flinch`, `death`
   - **Portrait & boss-bar emblem**: Shadowed wide-brim foreman hat with crossed spade/mattock brow (`portraits.gd`, `woodcut.gd` `"gravedigger_captain"`). **Drawn** with his announce page; see "Art: the Fumigator's and the Gravedigger Captain's pages and heads" below.

3. **The Bone-Burner (`bone_burner`)**
   - **Stand-in**: Rat-catcher (`catcher`, `SCALE = 0.050`, `SIZE = 1.12` -> ~`4.65 m` visual height, `FAR = 1.5`).
   - **Silhouette & size**: Gaunt, charred-aproned pyre-tender (~`4.6 m` tall) with iron-wire face grill / soot-blackened cowl, bone-and-chain mantle, cradling a hooked iron fire-rake (`~2.7 m`) and a glowing charred femur/rib bundle in his throwing hand.
   - **Poses needed** (`bone_burner_meshes.gd` — currently mapped via `pose_action()` to `catcher_meshes.gd`):
     - `walk` / `return_pyre` (`walk1`..`walk4` — hurrying back toward his pyre), `walk_in`, `entrance` (igniting a bone overhead)
     - `draw_bone` (currently `bait` — stooping at the pyre to pull out a flaming bone, exposed)
     - `hurl_bone` (currently `rage` — full overhand arc throw)
     - `recover` (currently `taunt` — shaking soot/sparks off iron gauntlet, exposed)
     - `ward` (stoking blazing pyres with fire-rake), `exhausted`, `flinch`, `death`
   - **Portrait & boss-bar emblem**: Soot-cowl with iron grill and crossed burning bones (`portraits.gd`, `woodcut.gd` `"bone_burner"`). **Drawn** with his announce page; see "Art: the Bone-Burner's page and head" below.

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


## Art: the Bone-Burner's page and head

Opus, 2026-12-09, branch `boneburner`. Only the Bone-Burner was drawn. His street figure is still the Rat-catcher stand-in (`figure.gd STAND_IN`). The second pass (below) replaces the page's cowl, fire, fist and burn as first described here.

### What was drawn

- **The announce page** (`scripts/modes/endless/announce/bone_burner.gd`) replaces the stand-in, which was the Rat-catcher's head blown up pale with flat rays. It runs 3.2 s and holds its still at 1.9 s.
  - 0 to 0.25 s: a wall of soot comes up the street, its top edge cut as fire.
  - 0.25 to 0.9 s: his pyre takes behind him. The tongues are tallest behind his head and run off the top of the page. Out from his head they are hollowed to a lit edge, so the fire is cut in lines and the page stays dark. A thin glare of rays fills the upper corners.
  - 0.42 s on: he rises out of it with an overshoot.
    - A black, slumped soot cowl with a burnt-notched crown.
    - For a face, an iron strap grate: three straps and two crossbars, riveted, lit from his left and dying to his right, with two glints for eyes behind it.
    - A chain mantle of bone links, hung with thigh bones and one skull.
    - A hooked iron fire-rake over his right shoulder.
  - 0.92 s on: his near fist comes up shut on three femurs. Their heads catch in the hunter's ink. This is the one accent on the page.
  - 1.5 s: the name.
  - 2.17 to 2.5 s: he draws back and hurls one. It turns over, coming at us across his hood.
  - 2.5 s: the blow. One drawing goes over to bone with black rays and the black bone.
  - 2.58 s on: the page burns in a ring of teal fire off his right shoulder. His face stays clear.
  - The tear (2.84 s on): the burnt middle drops through first and the street shows in the ring. A drawing later, the rest is thrown off it in eight pieces.
- **The HUD head** (`portraits.gd HEADS["bone_burner"]`): the cowl and grate, with the burning femur held up beside the cowl in his fist and three bones hung on his chest.
- **The boss-bar stamp** (`woodcut.gd STAMPS["bone_burner"]`): the same head at 0.42, as for the other heads. Each layer's loops are merged, so nonzero (the head) and even-odd (the stamp) print the same.
  - The boss bar (`hud_marks.gd`) and the off-screen arrow (`world_overlay.gd`) look up the stamp by dress kind, so both now wear his own head.
- **Wiring** (`plates.gd`):
  - `bone_burner` is in `HEADS`, so the arrival card's head is cut.
  - The card now uses a dress kind's own head when `Portraits.HEADS` has one, and the stand-in's (`art_kind()`) only when it has not.
  - The Fumigator and the Gravedigger Captain still wear the doctor's and the executioner's heads.

### Ink, cost

- Measured on the 1.9 s still at 3440x1440:

  | Page | Black | Bone | Teal |
  | --- | --- | --- | --- |
  | The Bone-Burner | ~77 % | ~22 % | ~0.9 % |
  | The Plague Doctor | ~85 % | ~14 % | ~0.7 % |
  | The Inquisitor | ~78 % | ~17 % | ~4.6 % |

- The skill wants bone at 8 to 20 %. He is a little over, because his ground is fire.
- Cost: `ANNOUNCE_CUT bone_burner` gives 8.5 ms worst drawing and ~8,900 triangles at 21:9, against the doctor's 8.2 ms and 8,300. `ANNOUNCE_PLAY` gives a 3.25 s run and its worst frame was 64.5 ms on the hidden desktop; the doctor's and the inquisitor's were 49 to 65 ms in the same run.

### Crops (`films/art/`)

- `bone_burner_page_still_1900_3440x1440.jpg`: the still.
- `bone_burner_page_strike_blow_2500_3440x1440.jpg` and `bone_burner_page_strike_ring_2600_3440x1440.jpg`: the strike.
- `bone_burner_page_tear_through_2920_3440x1440.jpg` and `bone_burner_page_tear_thrown_3000_3440x1440.jpg`: the tear.
- `bone_burner_page_film_sheet.jpg`: 13 moments from 0.15 to 3.1 s.
- `bone_burner_page_before_after.jpg`: the stand-in against his page.
- `bone_burner_page_beside_doctor_inquisitor.jpg`: his page against the Plague Doctor's and the Inquisitor's, at the same size and the same moments (1.9 s and 2.6 s).
- `bone_burner_head_beside_exterminators.jpg`: his head at plate size (6 px a unit) beside the six other Exterminators' heads, and every stamp at 1, 2 and 3 px a unit.
- `bone_burner_head_sizes.jpg`: his head and stamp alone at their sizes, 1:1.

### Checks (after merging horde at 1f333c01)

- `-Check import`: PASS.
- `--endless-check --area=pits --pits-hunt-check --seed=43`: ENDLESS_PITS_HUNT checks=30 failed=0.
- The quick suite: CHECKS_QUICK checks=138 failures=0.
- `--endless-probe --god --seed=43 --announce-film=bone_burner,doctor,inquisitor` (rendered, 3440x1440): ANNOUNCE_FILM ok=true, with no script errors in the log.
- One run hung while the page did not compile (a variable declared twice in one loop). When a page fails to preload, the probe waits until the runner's timeout rather than failing, so a page edit needs a film run before it is trusted.

### What reads weakest

- **The fist.** It has knuckles now, but it is still a plain black mitt. It reads as a fist because of the bones in it, not on its own.
- **The cowl.** It is a fairly generic rounded hood. The grate makes him; the hood alone would not.
- **The fire.** It is busy at the bottom corners, and bone runs a little over the skill's range. The Plague Doctor's page is quieter and stronger for it.
- **The teal.** At ~0.9 % it is lower than the Inquisitor's, but it is the one accent and it sits on the thing he throws.
- **The head at 1 px a unit.** It is a black lump with a light grid and a teal flick. It reads as his head beside the others, but the femur is lost at that size.

### Second pass (after the director's review)

The page only was recut; the timing beats, the colours, the HUD head and the stamp are unchanged.

- **The cowl.**
  - It is now a slumped hood whose peak folds forward over his brow and hangs off to his left, past his outline.
  - Its outline is lit in bone all the way round, broken twice, and the fold's edge is cut across the hood.
  - The opening sits under the fold and is lopsided: high and pointed on the near side, lower and flatter on the far side where the fold hangs over his brow.
  - Its lip is one thick, slightly faceted bone edge that swells on the lit side. The two edges meet in a point just above the chain and stop.
  - In the first cut of this pass the two edges crossed at the throat, and the opening read as a "Q".
  - The cage (four straps, two crossbars, three rivets, two glints) is set back inside it with black all round.
  - The long strands and the grey strokes are gone. Nothing on the page is GREY now.
- **The ground.**
  - The rays are kept, a little broader. The pyre is cut to a low band of short, hollow tongues along the bottom, tallest in the corners and clear of the name, with no sparks.
  - 50 units (~62 px at 3440) of black are kept round the cowl, shoulders, rake, arm, fist and bones.
- **The fist.** It has a rag cuff, three bone knuckle notches, a lit near edge, and a thumb wrapped up over the femur shafts with a nail.
- **The burn.**
  - It starts where the femur strikes: `_hit(half)` = (min(500, half − 190), 370). That is clear of his face and below the rake's hook.
  - Over four drawings it grows 55 → 105 → 135 → 150 (`BURNT`). The edge is ragged, with a black scorch, a charred bone lip with curls, and teal tongues only on the side it eats towards. The tear cuts on the same edge.
- **Small things.** The chain is lifted in the middle, so the skull clears the "B" by ~80 px at 3440. The rake moved out to h = (560, −210).
- **Ink** on the engine frames at 3440x1440:

  | Frame | Black | Bone | Teal |
  | --- | --- | --- | --- |
  | Still, 1.9 s | 86.9 % | 12.2 % | 1.0 % |
  | Burn, 2.75 s | 85.8 % | 12.6 % | 1.6 % |
  | Pass 1 still, for comparison | 77.0 % | 22.1 % | 1.0 % |

- **Cost.** ~8,600 triangles. `ANNOUNCE_PLAY` gives 3.20 s with a worst frame of 49.1 ms.
- **Checks.**
  - `-Check import`: PASS.
  - The pits hunt check: ENDLESS_PITS_HUNT checks=30 failed=0.
  - The quick suite: CHECKS_QUICK checks=138 failures=0.
  - The rendered film: ANNOUNCE_FILM ok=true.
- **Crops (`films/art/`).**
  - The page films, the film sheet, the before/after and the comparison sheet are regenerated. `strike_ring_2750` is new.
  - The before/after is three columns: the stand-in, pass 1 and pass 2, each with the still, the face at full size and the burn.
  - The comparison sheet shows his page beside the Plague Doctor's and the Inquisitor's at 1.9 s and 2.75 s.
  - The head sheets are unchanged.
  - After the opening fix, only the still, the 2.75 s burn, the before/after and the comparison sheet were filmed again. The film sheet still shows the first cut's opening at 1.9 s and 2.75 s.
- **Still weakest.**
  - The fold reads more as a flap at small sizes.
  - The thumb is small.
  - Bone sits at the low edge of the 12–18 % target.

### Design note for the street figure (`bone_burner_meshes.gd`, for the Pits art lane)

His announce page and head set his features. Cut his figure to match them:

- **Build.** Gaunt and tall (~4.6 m at figure scale), stooped at the neck, long arms.
- **Cowl.**
  - Soot-black and slumped, its peak folded forward over the brow and hanging off to his left.
  - The face opening is deep black and lopsided under the fold, edged with one thick lip whose two edges meet at the throat and never cross. It is a soft fold, never a steeple: the steeple is the Inquisitor's.
- **Face.**
  - An iron strap grate set back in the cowl's opening, face-shaped and taller than wide.
  - Four uprights and two crossbars, riveted where they cross, the near side lit.
  - No eyes but two small glints behind the bars. No teeth, and no light from below: lit from below, the grate reads as a grin.
- **Mantle.** A chain of bone links across the shoulders, hung with five to eight thigh bones and one skull at the breastbone.
- **Apron.** Charred, to the shins, its hem burnt ragged.
- **Rake.** A hooked iron fire-rake (~2.7 m) over his far shoulder.
  - The iron head is a spike with a hook curling back from it, and a barb.
  - Iron in black with a bone rim, as the executioner's axe is cut.
- **Throwing hand.** A fistful of two or three femurs held up, their heads burning in enemy ink, the only colour on him. Keep the ink on the bones and their fire.
- **Poses** (names as in section 5):
  - `entrance`: the fist going up and the bones catching (as at 0.92 s on the page).
  - `draw_bone`: stooped at the pyre.
  - `hurl_bone`: drawn back and over-arm, as at 2.17 to 2.33 s.
  - `ward`: raking the pyres.

## Art: the Fumigator's and the Gravedigger Captain's pages and heads (Opus, 2026-12-09)

Opus, 2026-12-09, branch `pitspages` (cut from horde at 90d357e8). Only these two were drawn. Both pages replace `stand_in.gd`, which blew up a borrowed head (the Plague Doctor's for the Fumigator, the Executioner's for the Gravedigger Captain) over flat rays. Their street figures are still the stand-ins (`figure.gd STAND_IN`); the design notes below are for the lane that cuts them. A second pass after the director's review follows at the end of this section; where the two differ, the second pass holds (the design notes are already brought up to it).

### What was drawn

- **The Fumigator's page** (`scripts/modes/endless/announce/fumigator.gd`). It runs 3.2 s and holds its still at 1.9 s; the beats are the house's (TEAR 2.84, RISE 0.42, CATCH 0.92, DRAW 2.17, HURL 2.33, STRIKE 2.5).
  - 0 to 0.25 s: a smoke bank rolls in over the street.
  - 0.25 s on: the bank settles into two heaps of billows at the sides, each billow a black round with one lit arc on its windward top. They are the ground; there are no rays.
  - 0.42 s on: he rises out of it with an overshoot, three-quarter to our left.
    - A close black hood, its point blown back off the crown to our right, lit along the crown and down the cowl's edge behind the mask.
    - A gas mask: one great round glass ringed thick in bone with a glint (the far glass is only a bulge on the profile line), and from the muzzle the drum, bound twice, ending in a pierced disc of seven holes.
    - An oilskin cape over the shoulders cut in long knives.
  - 0.92 s on: his far fist comes up holding a round pierced censer on three chains of open links, fumes in the hunter's ink inside it and a plume rising off it. That is the page's one accent.
  - 1.5 s: the name.
  - 2.17 to 2.5 s: **his act**. He swings the censer back and hurls it; it flies at us, growing.
  - 2.5 s: the blow. One drawing goes over to bone with black rays and the black censer.
  - 2.58 s on: the censer bursts off his right shoulder into a cloud of billows lit outward, with teal flames and bone shards in it. His face stays clear.
  - The tear (2.84 s on): the cloud drops through first, then the eight wedges round it go off downwind.
- **The Gravedigger Captain's page** (`scripts/modes/endless/announce/gravedigger_captain.gd`), on the same beats.
  - 0 to 0.25 s: earth comes down over the street, shovelful on shovelful.
  - 0.25 s on: dug earth heaps up at both sides, sod on sod, each sod a rough black lump lit thick along its top and down its near side, with a stone or a crack in it. On the left heap a grave's cross leans. That is the ground; there are no rays.
  - 0.42 s on: he rises, in profile to our right.
    - A comb morion: the brim deep and swept up to a point fore and aft, its rolled edge cut thick in bone all along, its top lit. The skull and the tall comb are cut as one piece of steel: one lit edge runs from the back of the skull up over the comb and down the front, roped along the comb, with a shine down the comb's face into the skull and five rivets round its foot.
    - Under the brim, his face: the light down a hooked nose, a heavy brow, an eye glint, a handlebar moustache turned up at both ends, and a broad beard to a point, its hairs cut in it.
    - A steel gorget at the throat, rimmed in bone, lit along its lower edge, three rivets in it, over a buff coat.
  - 0.92 s on: his far arm comes up in a buff sleeve with a gauntlet's cuff, the fist round the haft of a long spade: the blade up, rimmed thick, its face lit, its edge in the hunter's ink (the one accent), the haft running down behind to the D of its grip.
  - 1.5 s: the name.
  - 2.17 to 2.5 s: **his act**. He lifts the spade, swings the blade over and down, and drives it at the page.
  - 2.5 s: the blow, the blade biting, inverted.
  - 2.58 s on: the spade stands in the page by itself. A trench gapes out of the bite to the right edge, its far lip lit thick and broken, clods tumbling in, and four cracks run out of the bite from under the blade. His empty fist hangs below.
  - The tear (2.84 s on): the trench drops into the dark first, then the five wedges between the cracks tip into it, nearest first, each turning down about the bite. The pieces are fans from the bite, rounded far out, so they tile the page at any width.
- **The HUD heads** (`portraits.gd HEADS`).
  - `"fumigator"`: the hood and its blown point, the one great glass in the hunter's ink with a glint, the bound drum and its pierced disc.
  - `"gravedigger_captain"`: the morion in profile (boat brim, low skull, roped crescent comb), the face with nose, brow, moustache and spade beard, the gorget and its lame, and the spade standing on its blade beside him, the D of its grip up, its edge in the hunter's ink. The second pass recut it from the page's own outlines.
- **The boss-bar stamps** (`woodcut.gd STAMPS`): the same heads at 0.42, each layer's loops merged so nonzero (the head) and even-odd (the stamp) print the same.
- **Wiring.**
  - `plates.gd HEADS` has both, so the arrival card cuts their own heads.
  - `ward.gd collect_bars`: the boss bar's kind went through `Figure.STAND_IN` always, so a boss with his own stamp still wore his stand-in's (the Bone-Burner's bar showed the Rat-catcher's stamp). It now uses the dress kind when `Woodcut.STAMPS` has it, and the stand-in's only when it has not. This fixes the Bone-Burner's bar too.
  - The off-screen arrow (`world_overlay.gd`) already looked the stamp up by dress kind, so it wears the new heads unchanged.
  - The `portraits.gd` header and the `announcer.gd PLATES` comment no longer call these two stand-ins.

### Ink, cost

- Measured on the engine frames at 3440x1440 (run `20261209-032524-7128-58dc598c`), bone L > 175, black L < 62, the rest edge pixels:

  | Frame | Black | Bone | Teal |
  | --- | --- | --- | --- |
  | The Fumigator, still 1.9 s | 85.2 % | 12.4 % | 0.13 % |
  | The Fumigator, burst 2.75 s | 83.2 % | 14.1 % | 0.57 % |
  | The Gravedigger Captain, still 1.9 s | 84.9 % | 12.4 % | 0.30 % |
  | The Gravedigger Captain, trench 2.75 s | 84.2 % | 12.9 % | 0.37 % |
  | The Plague Doctor, still 1.9 s (same run) | 81.3 % | 13.5 % | 0.66 % |
  | The Bone-Burner, still 1.9 s (same run) | 83.9 % | 11.8 % | 0.94 % |

- Bone sits at the low edge of the 12–18 % target on both stills; teal is well under 2 % and on one thing of each (the censer's fumes, the spade's edge).
- 60 px (30 page units) of black are kept round both figures, and the name is clear by 30 units of every mark from 1.6 s on, at 3440 and at 16:9 (counted in the previewer frame by frame). At 1.5 s the name lands large for one drawing, as on every page.

- Cost (`ANNOUNCE_CUT`, the same run):

  | Page | Worst drawing, 21:9 | Triangles, 21:9 | Worst drawing, 16:9 | Triangles, 16:9 |
  | --- | --- | --- | --- | --- |
  | The Fumigator | 3.0 ms | 4,333 | 2.7 ms | 4,045 |
  | The Gravedigger Captain | 3.1 ms | 4,912 | 3.0 ms | 4,742 |
  | The Plague Doctor | 8.5 ms | 8,300 | | |
  | The Bone-Burner | 7.1 ms | 8,600 | | |

  Both are well inside the ~9 ms and ~9k budget. `ANNOUNCE_PLAY`: the Fumigator 3.21 s, worst frame 53.2 ms; the Gravedigger Captain 3.24 s, 60.2 ms; the doctor 61.5 ms and the Bone-Burner 60.6 ms in the same run on the hidden desktop.

### Crops (`films/art/`)

- `fumigator_page_still_1900_3440x1440.jpg`, `gravedigger_captain_page_still_1900_3440x1440.jpg`: the stills.
- `*_page_strike_blow_2500_3440x1440.jpg`, `fumigator_page_strike_burst_2600/2750_3440x1440.jpg`, `gravedigger_captain_page_strike_trench_2600/2750_3440x1440.jpg`: the strike.
- `*_page_tear_through_2920_3440x1440.jpg` and `*_page_tear_thrown_3000_3440x1440.jpg`: the tear going through and the thrown pieces.
- `*_page_film_sheet.jpg`: twelve moments from 0.3 to 3.0 s.
- `*_page_before_after.jpg`: the stand-in (at its own still, 1.5 s) beside the new page (1.9 s), still and face at full size.
- `pits_pages_beside_doctor_bone_burner.jpg`: both pages beside the Plague Doctor's and the Bone-Burner's at 0.6, 1.9, 2.4, 2.5, 2.75 and 3.0 s.
- `pits_pages_faces_beside_bone_burner.jpg`: both faces cropped at full size beside the Bone-Burner's.
- `pits_heads_and_stamps.jpg`: every Exterminator's head at plate size (6 px a unit), the two new first, and every stamp at 1, 2 and 3 px a unit.

### Checks

Horde had not moved from 90d357e8, so nothing was merged.

- `-Check import`: PASS (`20261209-032727-15268-b2b1f6e2`).
- `--endless-check --area=pits --pits-hunt-check --seed=43`: ENDLESS_PITS_HUNT checks=30 failed=0 (`20261209-032731-15268-3071de5c`).
- The quick suite: CHECKS_QUICK checks=138 failures=0 (`20261209-032746-22660-74f31bee`).
- `--endless-probe --god --seed=43 --announce-film=cut,fumigator,gravedigger_captain,doctor,bone_burner` (rendered, 3440x1440, hidden desktop): ANNOUNCE_FILM ok=true, with no script errors in the log (`20261209-032524-7128-58dc598c`).
- Every drawing of both pages was also checked in the previewer: no invalid shape, and the pieces tile the page at half 860, 760 and 640.
- One film hung on a doubled comma after a head entry in `portraits.gd`: the whole HUD failed to compile and the probe waited for the runner's timeout. As the Bone-Burner's lane found, a page or head edit needs a film run before it is trusted.
- The HUD heads changed once more after the film (the Gravedigger's skull, rivets and beard). The three checks above ran after that change; the arrival card and the boss bar were not filmed again.

### Design note for the Fumigator's street figure (`fumigator_meshes.gd`)

His page and head set his features. Cut him to match:

- **Build.** Tall (~4.9 m at figure scale), stooped forward at the neck and hunched, as a man walking into wind.
- **Hood.** Close and black, its point blown back off the crown and drooping. Keep the point short: a long tail reads as hair, and a fold down the back reads as strands.
- **Mask.** A gas mask in three-quarter: one great round glass on the near side, ringed in bone, with a glint; the far glass only a bulge on the profile line. From the muzzle the drum, bound twice, ending in a pierced disc. Never two front-facing goggles (they read as spectacles) and no mouth hole (it reads as an O).
- **Cape.** Oilskin over the shoulders to the elbow, cut in long knives, its hem a little ragged; a coat to the shins under it.
- **Censer.** A round pierced iron censer on three chains of open links, held up in his far fist. Fumes in the hunter's ink inside it are the only colour on him; its smoke rises in billows, never in wisps off his head.
- **Hands.** Gauntleted, knuckles and thumb cut, a cuff at the wrist.
- **Poses** (names as in section 5):
  - `entrance`: the censer swung up high on its chains, smoke rolling off it.
  - `mark_pot`: swung back and hurled (as 2.17 to 2.33 s on the page); the thrown pot is the censer.
  - `stokes`: the censer swung in a loop so the smoke trails downwind.
  - `recover`: one hand to the drum, coughing, the censer hanging.
  - `ward`: the censer raised high, the smoke heaped round him; `exhausted`: kneeling, the censer down and smoking.
- The section 5 notes asked for clay pots and tongs. The page makes his pot a hand censer instead; if the figure keeps the pots, keep the hood and the mask as above.

### Design note for the Gravedigger Captain's street figure (`gravedigger_captain_meshes.gd`)

- **Build.** Broad and heavy (~4.8 m), a thick neck, square shoulders, a buff coat to the knee with a high collar, boots.
- **Morion.** The defining feature, cut as a conquistador's or a halberdier's helmet, never a hat: in profile a crescent boat with a fin on top. The brim is narrow and hugs the skull, then turns up sharply into two thin pointed horns before and behind, rising well above the skull; its rolled edge is a thick bone rim. The skull is a low dome barely above the brim, with no crown of its own. The comb grows straight out of it, one solid half-moon (bone, or black with a thick bone edge), nearly the skull's length and taller than it, its feet flared into the skull, roped along its outer edge only. No rivet band round the skull (it reads as a hatband). A wide flat brim, short upturns, or a comb that sits on a rounded crown read as a cowboy hat or a bowler.
- **Face.** In the brim's shadow: a hooked nose lit down its line, a heavy brow, a handlebar moustache turned up at both ends, and a broad spade beard grown from the whole jaw line, ear to chin, down to a point, with grooves cut in it. Keep the beard wider at the top than any tooth could be: a narrow wedge under the chin reads as a fang. The moustache must hang clear of the mouth line or it reads as a grin.
- **Gorget.** A steel crescent plate hung at the throat, rimmed in bone, with one lame under it. A flat strip reads as a collar strap.
- **Spade.** Long (~3.4 m), iron-shod, with a D grip. The blade is black with a bone rim and a lit face; its edge is in the hunter's ink, the only colour on him.
- **Hands.** Gauntlets with flared cuffs.
- **Poses:**
  - `entrance`: driving the spade into the cobbles, blade first (as 2.33 to 2.5 s on the page).
  - `mark_dig`: the spade lifted high, the blade swung over.
  - `cave_in`: both hands on the D, stamping the blade in.
  - `recover`: wrenching it out of the earth.
  - `rest`: leaning on the D, the blade planted; `ward`: the spade planted upright, beckoning; `exhausted`: kneeling, the spade across his knees.

### What reads weakest

- **The Gravedigger's morion.** The skull and comb now read as one piece of steel, but the wide crescent of the brim still leans towards a broad-brimmed hat at a glance. In the HUD head it leans most, and the row of rivets there reads a little like a hatband.
- **The sods.** They read a little like loaves or breaking waves, the right-hand heap most. The cross on the left heap is what says grave.
- **The Fumigator's smoke.** The billows are stacked crescents. The left bank is busy and carries more bone than anything on him.
- **The Fumigator's teal.** At 0.13 % on the still, the fumes in the censer read, but quietly. Teal rises to 0.57 % in the burst.
- **The gorget.** It is a riveted strip just above the name. At a glance it can read as a collar strap.
- **Both bodies.** Below the face both are black with a few knives. They read by silhouette but carry little.
- **The Gravedigger's HUD head.** The face is small in the box. At 1 px a unit the head is a hat, a moustache and a spade.
- **The hurl at 2.33 s.** The spade's blade passes close to the brim's front point and crowds it for one drawing.
- **The before/after crop.** For the Gravedigger, the face crop holds the brim and the face but cuts the top of the comb.

### Second pass (after the director's review)

The review found the Fumigator close, and the Gravedigger Captain in need of a real second pass. The spade, its teal edge, the fist, the drive into the page and the trench are unchanged, and so are the beats and the ward.gd fix.

- **The Gravedigger's morion is now drawn in profile, as his face is.**
  - The brim is seen edge on: a boat, flat under his brow, swept up to a sharp point before his face and an upright horn behind his head. Its rolled edge is cut thick in bone from point to point, and its top catches the light at both points.
  - The skull is low and round, its crown lit before and behind the comb.
  - The comb stands on the skull as one crescent fin, narrower than the skull. Its edge is rimmed thick in bone with 13 rope notches, and a shine runs down its face.
  - The row of rivets that read as a hatband is gone. So is the light where the brim met the dome.
  - The comb's top had run off the page. It now sits about 14 page units (28 px at 3440) below the top edge.
- **The beard** is a spade beard in six locks. They grow from the whole jaw line, ear to chin, the front ones longest, down to a point, with black grooves between them. The handlebar moustache is unchanged over it.
- **The body.**
  - He is drawn a little smaller (SIZE 0.56, AT (-110, 352)), so more of the bust shows above the name.
  - Both shoulders of the buff coat are lit along their tops, with a fold cut in the back one. The sleeve's underside is lit too.
  - The gorget is a crescent plate hung at the throat, rimmed in bone, lit along its lower edge, with a rivet in each horn and a lame under it.
- **The ground.**
  - The sods are gone. The left is one broad grave mound with a lit ridge line that runs down its near flank until the dark under the name takes it. There are two spade-cut ledges in its face, three stones in it and three clods tumbling off it, and the cross leans in its top.
  - The right is left empty; the spade fills it.
- **The HUD head and stamp** are now cut from the page's own outlines: the page's man at 0.072, built by the scratch `heads2.py`. So the morion, the beard locks, the gorget and the lame match the page. On the head the comb's rope is seven nicks into the outer half of its rim, so the rim stays whole at stamp size. Cut right across the rim, they made it a dotted ring.
- **The Fumigator's smoke.**
  - Each bank is a heap of a few big round puffs: three on the right, two on the left. The front puffs come first. Each is lit along its upper half where no puff before it hides it, with an even line pinched only where it runs under the next, and its underside sinks into black.
  - A wisp curls off the top of each heap. The left heap is lower and lit thinner.
  - The censer's plume is cut the same way: three puffs instead of five crescents. The burst at the strike is unchanged.
- **The engine film of the card and the bar.**
  - `hud.gd`'s review-only `--boss-bar-film` now takes `--boss-bar-kinds=a,b`. It films only those kinds, each with its arrival card first (`bossbar_card_<kind>.jpg`), then the bar's layers.
  - The card is filmed 0.9 s into its own clock. The clock starts only once its heads and name are cut, so the first card of a run would otherwise be missed.
  - `pits_card_and_bar.jpg` shows the Fumigator's, the Gravedigger's and the Bone-Burner's arrival cards and boss bars at 1:1 from that film, with each bar's stamp at four times size.

- **Ink**, on the engine frames at 3440x1440 (run `20261209-035340-4976-f5d7c432`), measured as in the first pass:

  | Frame | Black | Bone | Teal |
  | --- | --- | --- | --- |
  | The Fumigator, still 1.9 s | 86.7 % | 11.4 % | 0.13 % |
  | The Fumigator, burst 2.75 s | 85.5 % | 12.1 % | 0.57 % |
  | The Gravedigger Captain, still 1.9 s | 86.9 % | 10.4 % | 0.30 % |
  | The Gravedigger Captain, trench 2.75 s | 86.2 % | 11.0 % | 0.37 % |
  | The Plague Doctor, still 1.9 s (same run) | 81.3 % | 13.5 % | 0.66 % |
  | The Bone-Burner, still 1.9 s (same run) | 83.9 % | 11.8 % | 0.94 % |

  - Both stills are now under the 12–18 % bone target (the Gravedigger's by 1.6 points). The bone that went was the sods' and the stacked crescents', which were the parts that read wrong.
  - In the previewer the name is clear by 30 units of every mark from 1.6 s on, at 3440 and at 16:9, and no drawing has an invalid shape at either width.
- **Cost** (`ANNOUNCE_CUT`, the same run):

  | Page | Worst drawing, 21:9 | Triangles, 21:9 | Worst drawing, 16:9 | Triangles, 16:9 |
  | --- | --- | --- | --- | --- |
  | The Fumigator | 2.6 ms | 4,057 | 2.3 ms | 3,633 |
  | The Gravedigger Captain | 2.6 ms | 4,674 | 2.6 ms | 4,674 |

  `ANNOUNCE_PLAY` on the hidden desktop:

  | Page | Seconds | Worst frame |
  | --- | --- | --- |
  | The Fumigator | 3.21 s | 49.3 ms |
  | The Gravedigger Captain | 3.21 s | 51.0 ms |
  | The Plague Doctor | | 55.2 ms |
  | The Bone-Burner | | 61.4 ms |

- **Checks**, on the final tree:
  - `-Check import`: PASS (`20261209-040012-27472-c4643581`).
  - `--pits-hunt-check`: ENDLESS_PITS_HUNT checks=30 failed=0 (`20261209-040016-27472-f471bd3e`).
  - The quick suite: CHECKS_QUICK checks=138 failures=0 (`20261209-040027-27472-9b5d2c1e`).
  - `--announce-film=cut,fumigator,gravedigger_captain,doctor,bone_burner` (rendered, 3440x1440, hidden desktop): ANNOUNCE_FILM ok=true, no script errors (`20261209-035340-4976-f5d7c432`).
  - `--boss-bar-film --boss-bar-kinds=fumigator,gravedigger_captain,bone_burner` (rendered, 3440x1440, hidden desktop): BOSS_BAR_FILM ok=true frames=15 (`20261209-035658-7624-4dd1aed1`), with the final head.
  - After those films only the two pages' header comments changed.
- **Crops, regenerated** (`films/art/`):
  - Every page film and the film sheets.
  - Both before/after sheets.
  - `pits_pages_beside_doctor_bone_burner.jpg` and `pits_pages_faces_beside_bone_burner.jpg`. The face crops are now 1100 px high, so the comb and the beard both fit.
  - `pits_heads_and_stamps.jpg`.
  - `pits_card_and_bar.jpg`, which is new.
- **What reads weakest now.**
  - **Bone** is under target on both stills, as above. More light on the mound or the coat would raise it, but it would compete with the face.
  - **The comb.** At full size it reads as a fin. On the card and in the stamp it is a roped arch over a dark skull, and the brim's two points do most of the work. At 1 px a unit the stamp is a brim with points, a beard and a spade.
  - **The right of the Gravedigger's page** is empty but for the spade and his arm. It is quieter than the Fumigator's right.
  - **The Fumigator's puffs.** With only their upper halves lit, each still shows as a lit arc on black. Heaped and overlapping they read as a column, but less roundly than a full rim would.
  - **The hurl at 2.33 s** still crowds the brim's front point for one drawing, as in the first pass.

### Third pass (after the director's second review)

The second review accepted the beard, the gorget, the grave mound and the right side. It found two things still wrong at full size, and only those were changed.

- **The Gravedigger's morion** now reads as a crescent boat with a fin on top.
  - **The brim** is a narrow crescent hugging the skull, with half the old reach. It turns up sharply into two thin pointed horns before and behind.
  - **The horns** rise above the low skull, about a third of the way up the comb. At the skull's height they read as a hat's curled brim.
  - **The skull** is a low dome barely above the brim. The old rounded crown is gone.
  - **The comb** grows straight out of the skull as one solid half-moon of bone, nearly the skull's length and taller than it, its feet flared into the skull. Its rolled edge is a rope cut slantwise into the outer edge only, and an ink shade runs down its back.
  - **The HUD head and stamp** are recut from these outlines. On the head the rope is a fine rolled-edge line with nicks.
- **The Fumigator's smoke.**
  - Each corner now holds one cloud: the black of its bumps runs together into one lumpy outline. Its upper rim is lit in one continuous line, pinched where bumps join and fading open into black at its inner foot.
  - The right cloud has three curls inside it, where a bump in front runs over the one behind, and the left cloud has two. The left cloud is the smaller.
  - Each cloud has a single wisp off its top, curling downwind.
  - The censer's plume is cut the same way, as one small cloud, tilted 14° up off the lid so the right cloud's wisp shows under it.
  - On a 16:9 page the clouds draw in toward the edges.

- **Ink**, engine frames at 3440x1440 (run `20261209-042823-21488-19c125e3`):

  | Frame | Bone | Teal |
  | --- | --- | --- |
  | Gravedigger still, 1.9 s | 12.6 % | 0.30 % |
  | Gravedigger trench, 2.75 s | 13.2 % | 0.37 % |
  | Fumigator still, 1.9 s | 8.0 % | 0.13 % |
  | Fumigator burst, 2.75 s | 9.6 % | 0.57 % |

  - The solid comb brings the Gravedigger back into the 12–18 % target.
  - The Fumigator is now further under it, since one thin continuous rim carries much less bone than the thick crescents did.
- **Cost:** the worst drawing is 3.7 ms at 21:9 (4,765 triangles) for the Fumigator and 4.0 ms (4,793 triangles) for the Gravedigger. Both are inside budget.

- **Checks:**
  - Rendered `--announce-film` (3440x1440, hidden desktop): ANNOUNCE_FILM ok=true, no script errors (`20261209-042823-21488-19c125e3`).
  - `--boss-bar-film --boss-bar-kinds=fumigator,gravedigger_captain,bone_burner`: BOSS_BAR_FILM ok=true frames=15 (`20261209-042917-21488-49111eb9`).
  - Pits hunt: ENDLESS_PITS_HUNT checks=30 failed=0 (`20261209-042947-21488-d2819626`).
  - On the final tree (after a header-comment edit), import PASS (`20261209-043046-27472-34884b5a`) and CHECKS_QUICK checks=138 failures=0 (`20261209-043051-27472-175fbcdd`).
  - Previewer: no invalid shape in any drawing at 21:9 or 16:9, and the name is clear at every beat.
- **Regenerated:**
  - In `films/art/`: both stills and every page film, the film sheets, both before/after sheets, the beside and faces sheets, `pits_heads_and_stamps.jpg` and `pits_card_and_bar.jpg`.
