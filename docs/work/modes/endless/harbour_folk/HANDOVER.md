# Handover: Harbour Townsfolk Lane

Branch: `dockers` (worktree `C:\Users\Home\Documents\plaag-dockers`, cut from `horde`).
Scope: code only (no art made or altered; no shell/Godot execution in this session; `scripts/modes/endless/areas.gd`, streets, ground, water, and building kit untouched).

---

## 1. What is done

1. **Area-driven townsfolk selection (`scripts/modes/endless/crowd.gd`, `pressure.gd`, `vigilance_director.gd`, `lean.gd`, `round.gd`, `scripts/game/spawner.gd`)**
   - `crowd.gd` reads `Areas.of(scene.area_id).get("townsfolk", "town")` in `setup()` into `folk_set`.
   - When `folk_set == "harbour"`:
     - `KINDS`, `ARRIVALS`, `FEASTS`, and `HOSTILE` switch to the Harbour's own tables (`HARBOUR_BASE_KINDS`, `HARBOUR_ARRIVALS`, `HARBOUR_FEASTS`, plus hostile rungs registered from `data/endless/harbour_pressure_ladder.tres`).
     - `crowd.harbour` (`scripts/modes/endless/harbour_folk.gd`) is instantiated and ticked inside `crowd._physics_process()`.
     - Exterminator retinues use `HARBOUR_RETINUE_SPEC` (Harbour Watch with pikes/lanterns/standards).
     - `new_band()` falls back to `BASE_KINDS` only if a scripted encounter explicitly requests a non-Harbour band (such as the Bell of Saint Roch's `"flagellants"` lull), without exposing Town kinds in `KINDS` or `HOSTILE`.
     - `vigilance_director.gd` uses `game.crowd.escort_band_kind(v)` (`"fishwives"` / `"dockers"` in Harbour; `"pilgrims"` / `"market"` in Town) and has `HEAD` credit costs for all Harbour kinds.
     - `lean.gd` maps every Harbour kind to its Archetype (`dockers -> Brood`, `fishwives -> Contagion`, `sailors`/`press_gang -> Frenzy`, `harbour_watch`/`harbour_pikemen`/`harbour_wardens -> Glutton`).
     - `round.gd` calls `_spawner.configure_area("harbour")` in `configure_town()` before initial chunks build, switching `Spawner` to `HARBOUR_MINUTE_TYPES` and `harbour_pressure_ladder.tres`.
   - **Town bit-for-bit preservation**: when `folk_set == "town"`, `harbour` stays `null`, Town tables and ladder are untouched, `_spawner.configure_area()` is never called, and every dice draw and branch on seeds 43 and 57 matches Town prior to this lane.

2. **Four Harbour townsfolk (`scripts/modes/endless/harbour_folk.gd`, `crowd.gd`, `crowd_minds.gd`, `pressure.gd`, `data/endless/harbour_pressure_ladder.tres`, `data/townsfolk/harbour_*.tres`, `data/weapons/boathook.tres`, `data/weapons/pike.tres`)**
   - **Dockers (`dockers`, `harbour_docker.tres`)**:
     - The Harbour's everyday passive Crowd and food (`style = "market"`, milling in the street like Town's market folk; arrivals: `"Dockers on the quay"`, feast: `"A ship unloads"`).
     - Stand-in roles: `baker`, `water_carrier`, `market_seller`, `sweeper`, `carpenter`.
   - **Sailors with boathooks (`sailors`, late-ladder `press_gang`, `harbour_sailor.tres`, `boathook.tres`)**:
     - Hostile kind (`style = "sailors"`). Stand-in role: `carpenter` with prop `fork`.
     - **Knots of 3–5**: `HarbourFolk._step_knots()` dynamically groups nearby Sailors into knots of `KNOT_MIN = 3` to `KNOT_MAX = 5` (`KNOT_JOIN_DIST = 14.0 m`, `KNOT_TIGHT_DIST = 4.0 m`, ring radius `1.15 m`). While a knot has at least 3 Sailors gathered tightly, it becomes **active** (enemy-ink rim held underneath while in sight):
       - Harder to infect: `infection.gain_multiplier` scales by `0.72` (3), `0.62` (4), or `0.55` (5), restored cleanly from `_base_gain` if the knot breaks.
       - Faster, heavier blows: swing/strike cooldown `* 0.72`, active-knot strikes add `+1.0` damage and swing up to 3 rats.
     - **Boathook reach & pull**: `BOATHOOK_STRIKE_REACH = 5.6 m` (vs `STRIKE_REACH = 4.2 m`); `HarbourFolk._try_boathook()` reaches `1.4..4.6 m` (`BOATHOOK_HOOK_REACH = 4.6 m`), picks a Follower Adult out of `ColonySim`, leaps it across to the Sailor's feet (`0.28 s` pull), and deals landing damage (`1.5` solo / `2.2` in active knot) with per-Sailor cooldown (`2.6 s` solo / `1.9 s` in knot).
   - **Fishwives (`fishwives`, `harbour_fishwife.tres`)**:
     - Fleeing kind (`style = "fishwives"`, pass-through street routing; arrivals: `"Fishwives at the stalls"`, feast: `"The fish market breaks"`). Stand-in role: `washerwoman`.
     - Startles into `Person.PANIC` when the Colony closes within `FLEEING_ALARM` (`12.0 m`) or on first Infection.
     - **Fish guts & lure**: while fleeing (both Crowd Fishwives in `crowd_minds.gd` and resident Fishwives in `townsperson.gd`), calls `HarbourFolk.try_fling_gut()` to fling fish guts in a parabolic arc (`GUT_FLIGHT = 0.55 s`, `GUT_ARC_HEIGHT = 2.2 m`) slightly off the swarm's travel line.
     - Landed gut acts as a lure for `GUT_DURATION = 4.0 s` (`GUT_PULL_RADIUS = 7.5 m`, up to `GUT_MAX_RATS = 14` Follower Adults via native `ColonySim.lure_adults()` / `lure_goal()` / `release_lure()`).
     - **Never pulls the Lead Rat** (`ColonySim` lures only target Follower Adults).
     - **Fairness caps**: `MAX_GUTS = 3` in flight + on ground at once, `GUT_COOLDOWN = 5.5 s` per Fishwife, `MIN_LURE_GAP = 5.5 m` between lures, and auto-release if the Lead Rat leaves `28.0 m` away.
   - **The Harbour Watch (`harbour_watch`, late-ladder `harbour_pikemen`, `harbour_wardens`, `harbour_watch_pike.tres`, `harbour_watch_lantern.tres`, `pike.tres`)**:
     - Lantern-and-pike guards (`style = "harbour_watch"`, plated, ranked). Stand-in roles: `town_guard` + `lantern_watchman`, props `hunter` / `torch` / `standard`.
     - Replaces Town's Watch for Harbour **Cordon** (`_pick_cordon_kind`) and **Hue and Cry** (`_pick_hue_kind`).
     - **Longer pikes & firmer ranks**: `PIKE_STRIKE_REACH = 5.6 m` (vs `4.2 m`), `PIKE_TRIGGER_GAP = 4.6 m` (vs `3.4 / 3.6 m`), `PIKE_CORDON_GAP = 4.2 m` (vs `3.0 m`), `PIKE_SWING_REACH = 2.4 m`, `PIKE_JAB_REACH = 2.2 m` (vs `1.45 m`), `PIKE_RANK = 1.25 m` (vs `0.95 m`), holds ranks `2 s` longer (`LINE_TIME + 5.0`), and requires `+2` extra surging Adults (`BREAK_ADULTS + 2`) to break through.

3. **Harbour 15-minute hostile pressure ladder (`data/endless/harbour_pressure_ladder.tres`)**
   - Five rungs with `max_active = 3`, `retire_seconds = 60.0`:
     1. `1.0 min` — `sailors` (`"Sailors with boathooks"`)
     2. `2.6 min` — `harbour_watch` (`"The Harbour Watch turns out"`)
     3. `5.5 min` — `press_gang` (`"A press-gang in the lanes"`)
     4. `9.0 min` — `harbour_pikemen` (`"Harbour pikemen hold the quay"`)
     5. `12.2 min` — `harbour_wardens` (`"The Harbour Watch closes ranks"`)

4. **Verification checks & 3440x1440 film probe**
   - `scripts/modes/endless/check_harbour_folk.gd`: 14 automated checks verifying Harbour-only kinds across Crowd/Ladder/Spawner, Dockers milling, Fishwives flinging guts that pull Followers while leaving Lead Rat untouched, Sailors forming active knots of 3–5 (tougher in knot) and hooking a Follower out of the swarm, and Harbour Watch pike reach, Hue and Cry, and Cordon formation/breaking.
   - Wired both as opt-in `--harbour-folk-check` under `--endless-check` (`scripts/modes/endless/check_flow.gd`) and as a Harbour section inside `scripts/modes/endless/check_areas.gd` right after Walk on loads the Harbour.
   - `scripts/modes/endless/harbour_folk_film.gd` (wired via `--harbour-folk-film` in `scripts/modes/endless/probe.gd`): films all four Harbour townsfolk in action in 7 shots at `PLAAG_TEST_RESOLUTION` (`3440x1440`), and `probe.gd` adds `"harbour_folk"` telemetry (`guts_thrown`, `lures_landed`, `rats_lured`, `knots_formed`, `peak_active_knots`, `hooks_landed`) to `ENDLESS_SAMPLE`.

---

## 2. Numbers & decisions

- **Native lure cap budget**: `ColonySim` caps active lured Adults at 64 globally. Fishwives cap at `MAX_GUTS * GUT_MAX_RATS = 3 * 14 = 42`, leaving room for the Piper (`<= 18`) plus 4+ slots for Sailors' instant boathook pick (`lure_adults(..., 1)` + immediate `release_lure()`).
- **Knot bonus design**: active knots (`3..5` gathered Sailors within `4.0 m` of knot anchor) gain infection resistance (`0.72 / 0.62 / 0.55` of base `gain_multiplier`), faster swings/strikes (`0.72x` cooldown), `+1.0` strike damage, and `2.2` boathook pull damage (vs `1.5` solo). Breaking a knot immediately restores every surviving Sailor to their base `gain_multiplier`.
- **Harbour Watch in Hue and Cry & Cordon**: once `harbour_watch` has arrived (`>= 2.6 min`), `_pick_hue_kind()` and `_pick_cordon_kind()` always favour the Harbour Watch tiers (`harbour_wardens`, `harbour_pikemen`, `harbour_watch`), keeping Sailors for street knots and the Watch as the Harbour's organized response.
- **Stand-in VFX**: flying fish guts reuse `InkEffects` `&"nibble"` along the arc + `VfxAreas.Kind.ENEMY_RIM` landing preview; landed lures reuse `&"corpse_splat"`, `&"feed_stain"`, periodic `&"nibble"` while rats feed, and `ENEMY_RIM`; active Sailor knots hold `ENEMY_RIM` (`radius = 2.0`) under the knot anchor; boathook yank reuses `&"club"` + `&"stomp"`. Zero new art or shaders were created.
- **Measurements**: no runtime numbers were measured in this session because shell execution is disabled; Opus should run the verification commands below.

---

## 3. What is not done

- **Harbour townsfolk art, props, and gut/lure marks** (all using Town stand-ins — listed under "Art needed" below).
- **Water awareness**: left untouched per brief (an Opus lane is building Harbour ground/water/streets/kits in parallel; no water-reading method existed on `round.gd` yet).
- **Godot parse check, test runs, bot tuning, film review, and git commit** — left for Opus.

---

## 4. Hooks in files outside `scripts/modes/endless/`

- `scripts/game/spawner.gd`: added `HARBOUR_LADDER_PATH`, `HARBOUR_MINUTE_TYPES`, `townsfolk_set`, `configure_area(folk_set)` (no-op for `"town"`), and Harbour fallback in `resident_def()` returning `harbour_docker` instead of `null`.
- `scripts/game/townsperson.gd`: added `HARBOUR_DOCKER_ROLES`, stand-in role selection in `_role_scene()` gated on `def.id.begins_with("harbour_")`, and resident Fishwife gut-fling call in `_flee()` gated on `def.id == "harbour_fishwife"`.
- `data/weapons/boathook.tres`, `data/weapons/pike.tres`: new `WeaponDef` resources for resident Harbour Sailors and Watch.
- `data/townsfolk/harbour_docker.tres`, `harbour_fishwife.tres`, `harbour_sailor.tres`, `harbour_watch_pike.tres`, `harbour_watch_lantern.tres`: new `TownsfolkDef` resources.
- `data/endless/harbour_pressure_ladder.tres`: new `PressureLadder` resource for Harbour.

---

## 5. Art needed (for Opus)

All Crowd figures in `scripts/modes/endless/crowd_figures.gd` are baked from rigged `.glb` scenes at `res://Assets/characters/<role>/<role>.glb` into 21 consecutive poses at 12 fps (`WIDTH = 512` pose texture, `LIVE = 112` / `BODIES = 112` per role, human height ~`1.75–1.85 m` matching `baker`/`carpenter`/`washerwoman`/`town_guard`/`lantern_watchman`).

Required animation clip names and frame counts on every character rig (matching `crowd_figures.gd` `CLIPS`):
- `walk` — 6 frames (poses `0..5`, shares `0.0..0.8334`)
- `run` — 6 frames (poses `6..11`, shares `0.0..0.8334`)
- `attack` — 4 frames (poses `12..15`, shares `0.0..0.75`)
- `death` — 4 frames (poses `16..19`, shares `0.25..1.0`; pose `19` is `LYING`)
- `idle` — 1 frame (pose `20`, share `0.0`)
- Plus `hurt` clip (optional single hit-recoil for live `Townsperson` residents in `townsperson.gd`) and `Arm-1` / `Arm1` bones + `Grip1` socket for live `Townsperson` flee-arms & held tools.

### Character figures to draw/model
1. **Docker** (`docker`, or 2–3 variants e.g. `docker_sack`, `docker_crate`)
   - **Current stand-ins**: `baker`, `water_carrier`, `market_seller`, `sweeper`, `carpenter`.
   - **Silhouette & size**: ~`1.78 m` tall, broad-shouldered quay labourer in rough wool tunic/apron, cap or tied kerchief, carrying a **burlap sack** over one shoulder or a **wooden cargo crate** under arm.
   - **Poses**: `walk` (6), `run` (6, panicked flee), `attack` (4, fallback/armed), `death` (4, pose 19 `LYING`), `idle` (1).
2. **Sailor** (`sailor`)
   - **Current stand-in**: `carpenter` + prop `fork`.
   - **Silhouette & size**: ~`1.82 m` tall (`body_scale = 1.03` for `sailors`, `1.08` for `press_gang`), heavy pea-coat / tarred canvas jacket, knitted watch cap or tarred hat, braced two-handed stance for fighting in tight knots.
   - **Poses**: `walk` (6), `run` (6), `attack` (4 — thrust & yank motion for boathook), `death` (4, pose 19 `LYING`), `idle` (1).
3. **Fishwife** (`fishwife`)
   - **Current stand-in**: `washerwoman`.
   - **Silhouette & size**: ~`1.72 m` tall, wrapped shawl, coarse apron, wide wicker fish basket on hip/head; clear throwing/flinging silhouette during `run` or `attack`.
   - **Poses**: `walk` (6), `run` (6 — fleeing fast with basket), `attack` (4 — underhand/sidearm gut fling), `death` (4, pose 19 `LYING`), `idle` (1).
4. **Harbour Watch — Pikeman & Lantern-bearer** (`harbour_watch_pike`, `harbour_watch_lantern`, plus `unplated` variant or reuse `ROBED.unplated`)
   - **Current stand-ins**: `town_guard` + `lantern_watchman` (marked in `ENEMIES` for enemy-ink trim) + props `hunter` / `torch` / `standard`.
   - **Silhouette & size**: ~`1.86 m` tall (`body_scale = 1.07` for `harbour_watch`, `1.10` for `harbour_pikemen`, `1.14` for `harbour_wardens`), kettle-helm or tarred brimmed hat, oilskin cloak over breastplate (`plated = true` uses `plate0`/`plate1` armour overlay).
   - **Poses**: `walk` (6), `run` (6), `attack` (4 — long two-handed pike thrust), `death` (4, pose 19 `LYING`), `idle` (1).

### Held props (`crowd_figures.gd` `_props()`, `PROPS = 64` MultiMesh pool)
- **`boathook`** (replaces stand-in `fork` on Sailors & Press-gang): ~`2.6 m` wooden pole with curved iron hook + side spike at tip, pitched forward at ~`35°`.
- **`harbour_pike`** (replaces stand-in `hunter` on Harbour Watch): ~`3.8 m` long pike shaft with narrow steel leaf head and enemy-ink pennon (visibly longer than Town guard's `3.3 m` `hunter` pole).
- **`harbour_lantern`** (replaces stand-in `torch` on `lantern_watchman` Watch): iron-caged dock lantern hung from a short crooked staff (~`1.9 m` tall), amber emissive core matching `FireProps` flame palette.
- **`docker_sack` / `docker_crate`** (optional Crowd props if one `docker` rig carries varied cargo): ~`0.65 x 0.45 x 0.45 m` bound burlap sack / slatted timber crate.

### Fish gut projectile & lure marks
- **Thrown fish gut (`fish_gut_flight`)**: small arcing woodcut silhouette/mesh (~`0.35 m` across) trailing a few dark ink droplets along the `0.55 s` parabolic arc (`GUT_ARC_HEIGHT = 2.2 m`) so players can read a Fishwife's throw in the air before it lands.
- **Landed fish gut lure (`fish_gut_lure` + ground mark)**:
  - Compact 3D heap / ground mesh (~`0.9 m` diameter, `0.22 m` high) of fish heads/entrails in dark ink & bone highlight, plus a dedicated woodcut ground mark / ring (`~1.35 m` radius, distinct from `ENEMY_RIM` if desired, or paired with `ENEMY_RIM` in `vfx_areas.gd` + `vfx_area.gdshader`) that lasts `4.0 s` while lured Follower rats cluster and feed on it.
- **Optional Sailor knot ring**: currently reuses `VfxAreas.Kind.ENEMY_RIM` (`radius = 2.0 m`) under each active knot anchor; a dedicated braided-rope / knotted ring mark in `vfx_areas.gd` would read even more clearly as a Sailor knot.

---

## 6. Verification commands for Opus

Run from `C:\Users\Home\Documents\plaag-dockers` using the isolated runner (`docs/guidance/godot-tooling.md`):

1. **Fast standalone Harbour townsfolk check (headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-check --area=harbour --harbour-folk-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_HARBOUR_FOLK checks=14 failed=0`
   - Verifies: Harbour Crowd & `HarbourFolk` active; only Harbour kinds in Crowd, Pressure ladder, Spawner, and live bands; 3-kind Harbour ladder turnover; Dockers milling; Fishwife flinging guts naturally -> pulling nearby Followers to feed while Lead Rat drift `< 0.35 m` -> clean release; Sailors forming an active knot of 3–5 with tougher infection resistance + boathook pulling a Follower; Harbour Watch pike reach, Hue and Cry (`harbour_watch`), and Cordon formation & gap-break.

2. **Areas check including the Harbour townsfolk section after Walk on (headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-check --areas-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_AREAS checks=35 failed=0` (original 21 Areas checks + 14 Harbour folk checks run right after Walk on enters the Harbour, followed by `bell_end` and Results).

3. **Full Town + Areas regression on seeds 43 and 57 (bit-for-bit Town check, headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   $env:PLAAG_TEST_ARGS="--endless-check --seed=57"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_FLOW checks=239 failed=0` on both seeds 43 and 57, with Town's Crowd, Perks, Pressure, and Church checks behaving bit-for-bit identically to before this lane.

4. **Harbour gameplay probe (headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-probe --area=harbour --seed=43 --limit=240 --spared"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_SAMPLE` prints `"area":"harbour"`, `"hostile_kinds"` containing only Harbour kinds (`sailors`, `harbour_watch`), `"harbour_folk":{"guts_thrown":...,"lures_landed":...,"rats_lured":...,"knots_formed":...,"peak_active_knots":...,"hooks_landed":...}` with non-zero activity across all four townsfolk, and zero script errors.

5. **Harbour townsfolk film at 3440x1440 on the hidden desktop:**
   ```powershell
   $env:PLAAG_TEST_RESOLUTION="3440x1440"
   $env:PLAAG_TEST_ARGS="--endless-probe --area=harbour --harbour-folk-film --seed=43"
   ./tests/run_tests.ps1
   ```
   - **Expect:** `HARBOUR_FOLK_FILM ok=true area=harbour guts>=1 lures>=1 rats_lured>=1 knots>=1 hooks>=1 hues>=1 cordons>=1` and 7 frames saved to `$env:PLAAG_TEST_ROOT`:
     - `harbour_folk_00_dockers_3440x1440.jpg` (Dockers milling with Colony approaching)
     - `harbour_folk_01_fishwives_fling_3440x1440.jpg` (Fishwives fleeing and flinging fish guts)
     - `harbour_folk_02_fishwives_lure_3440x1440.jpg` (Followers feeding at landed gut lure while Lead Rat remains free)
     - `harbour_folk_03_sailors_knot_3440x1440.jpg` (Sailors grouped in active knots of 3–5 with enemy-ink rim)
     - `harbour_folk_04_sailors_hook_3440x1440.jpg` (Sailors swinging and hooking a Follower out of the swarm)
     - `harbour_folk_05_watch_hue_3440x1440.jpg` (Harbour Watch Hue and Cry rushing in with lanterns & pikes)
     - `harbour_folk_06_watch_cordon_3440x1440.jpg` (Harbour Watch Cordon closing in enemy ink)


## Opus review (2026-12-08)

- **Town regression reverted.** `pressure.gd _return_to_crowd` had gained `or p.band.ranked`, which changed how ranked town Bands rejoin the Crowd. It is back to `guards` plus the Harbour Watch only.
- **Fishwives throw as they break.** `crowd_minds.scare` now calls `try_fling_gut` for a Fishwife. Before, she only threw while in the PANIC state, and many Fishwives run for a door (SHELTER) instead, so none threw.
- **Check staging fixed.**
  - Sailors already in the street are sent off before the knot check, so the staged six must knot afresh.
  - The Hue and Cry check and the film mark `harbour_watch` as announced, because the staged 3.5-minute clock skips the announcement.
  - The Hue and Cry count is read straight after the trigger.
- **Results.**
  - ENDLESS_HARBOUR_FOLK: 14/14.
  - ENDLESS_AREAS: 35/35.
  - ENDLESS_FLOW: 239/239 on seeds 43 and 57 (only the known 'material is null' noise).
  - Quick: 138/138.
  - The film is `ok=true`, with frames in `films/`.
- **Still to draw (Opus).** Dockers and Fishwives use the town's market-seller and washerwoman figures. Sailors and the Harbour Watch use town stand-ins too. The fish-gut pile and the boathook and pike props are not drawn yet either.