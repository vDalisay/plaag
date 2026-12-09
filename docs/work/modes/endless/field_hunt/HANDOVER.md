# Handover: Countryside Exterminators Lane

Branch: `fieldhunt` (worktree `C:\Users\Home\Documents\plaag-fieldhunt`, cut from `horde`).
Scope: code only (no art made or altered; no shell/Godot execution in this session; Harbour's streets/water, `crowd.gd`, `pressure.gd`, `field_folk.gd`, `hunt.gd`, `plates.gd`, `vigilance_director.gd`, `world_overlay.gd`, and all other Areas' `ROAD` entries in `areas.gd` untouched).

---

## 1. What is done

1. **Countryside Exterminators wired into the Road & Roster**
   - `scripts/modes/endless/areas.gd`: edited **only** the Countryside's `"exterminators"` line in `ROAD` (line 91) to `["field_burner", "mother_of_cats", "rat_knotter"]`. No other Area entry or line was touched.
   - `scripts/modes/endless/bosses/roster.gd`: appended `"field_burner"`, `"mother_of_cats"`, and `"rat_knotter"` **after** the existing 7 keys (`"catcher"`, `"doctor"`, `"executioner"`, `"piper"`, `"fumigator"`, `"gravedigger_captain"`, `"bone_burner"`) in `SCENES`, added their display names to `NAMES`, and updated `key()` normalization. Because `set_allowed()` iterates `SCENES.keys()`, Town, Harbour, and Plague Pits keep their exact key order and identical dice draws on seeds 43 and 57.
   - `scripts/modes/endless/bosses/boss_titles.gd`: added `"The Field-Burner"`, `"The Mother of Cats"`, and `"The Rat-Knotter"`.
   - `scripts/modes/endless/bosses/figure.gd`: added `STAND_IN`, `SCALE`, `SIZE`, and `FAR` entries (`field_burner -> executioner`, `mother_of_cats -> doctor`, `rat_knotter -> catcher`). Existing `hunt.gd`, `plates.gd`, `world_overlay.gd`, and `ward.gd` already resolve stand-in meshes, arrival portraits, off-screen arrows, and boss-bar emblems through `Figure.STAND_IN` / `art_kind()`, so none of those needed edits except `ward.gd`'s `STEPS`, `caption_of` words (`"Fire lines"`, `"Cats"`, `"Knot"`), and `pace = 1.80`.
   - `scripts/modes/endless/vigilance_director.gd`: untouched — its `JOURNEYMAN_KINDS` remains `["catcher", "doctor", "executioner", "piper"]`, so no Journeymen spawn in the Countryside.

2. **Shared wind helper (`scripts/modes/endless/bosses/wind.gd`)**
   - Extracted wind heading (`pick_dir`, `turn_dir`, `cross_dir`), downwind fume wisps (`spawn_wisps`, `step_wisps`, `free_wisps`), and downwind drift VFX (`emit_drift_vfx`) into `wind.gd`.
   - Updated `scripts/modes/endless/bosses/fumigator.gd` to delegate its wind heading, turns, wisps, and drift VFX to `wind.gd` with identical RNG calls, visual placement, and behavior.

3. **The three Countryside Exterminators** (each extends `hunt.gd`, with scenes under `scenes/modes/endless/bosses/`, Wards at 40% & 75%, Infection to 100%, Trophy drop, boss title, Square arrival, and enemy-ink marks before every attack lands):
   - **The Field-Burner (`scripts/modes/endless/bosses/field_burner.gd`, `scenes/modes/endless/bosses/field_burner.tscn`)**
     - Stand-in figure/portrait: **Executioner (`executioner`)**; tokens: `fume` wind wisps, `block` + `lantern` Ward stubble stacks.
     - Shares `wind.gd` wind presentation with the Fumigator; wind turns between Wards (`turn_wind()`).
     - Marks stubble fire lines in enemy ink (`Light.LANE` per burning segment + downwind direction cue + `DangerZone`, `LINE_MARK_TIME = 1.10 s`, `LINE_WARD_MARK_TIME = 0.90 s`) before igniting them; alternates single lines (`11.0 m`) and two-line pincers (`9.8 m` each from either side closing downwind).
     - **Pocket-safety & gap check**: `can_place_fire_lines()` checks `LEAD_IGNITION_CLEARANCE = 2.0 m` and calls `NavField.would_seal_pocket()` (both at ignition and `3.2 m` mid-creep for two-line pincers); `ensure_fire_gap()` guarantees a runnable gap (`GAP_WIDTH = 3.4 m`), carving/shifting the gap or dropping to a single gapped line (or skipping) rather than ever sealing the Lead Rat in.
     - **Creeping fire using existing fire code**: `ignite_fire_line()` places `WeaponComponent.FirePatch` nodes (`FIRE_PATCH_RADIUS = 0.85 m`, `FIRE_BURN_DELAY = 0.25 s`, `dps = 2.5`) along every burning segment (skipping the gap) plus burning `Light.LANE` visuals and downwind wisps, creeping at `CREEP_SPEED = 2.8 m/s` (`WARD2_CREEP_SPEED = 3.3 m/s`) up to `MAX_TRAVEL = 13.5 m` (`15.5 m` in Wards). Follower wounds along the line are dwell-counted (`FIRE_WOUND_EVERY = 0.35 s` ticked every `0.15 s`) and attributed in `line_burned_ids` (never wounding on every tick).
     - **Wards**: Ward I (40%) turns the wind, sets **2** destructible stubble stacks (`raid_quarry` + `townsfolk` + `InfectionComponent`) and lights periodic pincer fire lines; Ward II (75%) turns the wind again, sets **3** stubble stacks, and creeps faster. Breaking all stacks ends the Ward and exhausts him.
   - **The Mother of Cats (`scripts/modes/endless/bosses/mother_of_cats.gd`, `scripts/modes/endless/bosses/feral_cat.gd`, `scenes/modes/endless/bosses/mother_of_cats.tscn`)**
     - Stand-in figure/portrait: **Plague Doctor (`doctor`)**; cats reuse `scenes/game/cat.tscn` and the existing 23 woodcut cat poses (`PreyFigures._cache["meshes"]["cat0".."cat22"]`) plus `"rat0"` as the carried-rat visual.
     - Marks a skirt-pour ring in enemy ink (`Light.RING` + `DangerZone`, `POUR_MARK_TIME = 1.05 s`) before pouring out `2–3` feral cats (up to `MAX_NORMAL_CATS = 6` live non-Ward cats).
     - **Feral cats (`feral_cat.gd`)**: instantiated from `res://scenes/game/cat.tscn` with `FeralCat` attached via `set_script()` before `add_child()`; added to `"cats"`, `"exterminator_pets"`, `"townsfolk"` (and `"raid_quarry"` during Wards) with an `InfectionComponent` (`CAT_BASE_GAIN = 4.2`, `gain_cap = 0.0`, scaled by `sqrt(area_health_mult)`), so the Colony can surround and kill them.
     - Cats pick outer-edge Followers (`score = d_lead - 0.45 * d_cat`), mark their pounce circle in enemy ink (`DangerZone` + `Light.ROUND`, `POUNCE_COIL_TIME = 0.48 s` + `POUNCE_SPRING_TIME = 0.22 s`) before springing, grab a caught Follower out of `ColonySim`, and carry it back to the Mother of Cats at `CARRY_SPEED = 5.4 m/s`. Killing a cat in transit drops and rescues its carried Follower back into the Colony; if the cat reaches her, the rat is permanently lost and feeds her.
     - **Growth & hardening (`feed_rat()`)**: each delivered rat grows `fatness_scale` by `+0.06` (up to `1.72`, updating `figure.scale_by` and `crown`), raises `raid.resistance` (`gain_half`) by `+14%` per rat (up to `3.0x`), slows `raid.pace` slightly (`PACE_SLOW_PER_RAT = 0.04`), and calls `raid.tune(weak)`.
     - **Harder Wards**: Ward I (40%) marks her skirts and pours out **4** feral cats at once; Ward II (75%) pours out **6** faster feral cats at once (`WARD2_SPRINT_SPEED = 8.7 m/s`). Killing the Ward cats ends the Ward and exhausts her.
   - **The Rat-Knotter (`scripts/modes/endless/bosses/rat_knotter.gd`, `scenes/modes/endless/bosses/rat_knotter.tscn`)**
     - Stand-in figure/portrait: **Rat-catcher (`catcher`)**; living knot uses `Marks.band` cord, orbiting `PreyFigures` `"rat0"` cluster (or `"splinter"` fallback), and enemy-ink `Marks.band` sweep ribbon.
     - Alternates snatching Follower rats into his living knot and swinging the knot as a flail:
       - **Snatch**: marks a `SNATCH_RADIUS = 2.15 m` circle in enemy ink (`DangerZone` + `Light.ROUND`, `SNATCH_MARK_TIME = 0.95 s`) before grabbing up to `SNATCH_MAX_CATCH = 2` Followers (`MAX_KNOT_RATS = 14`). Caught rats are removed from `ColonySim` while knotted (`Colony.FAR_OFF` + `kill_rat`) and stored in `knotted_rats`.
       - **Flail swing**: every knotted rat grows the knot — reach `3.6 + 0.32 * n` m (up to `8.08 m` at 14 rats) and half-angle `min(1.32, 0.58 + 0.055 * n)` rad (up to `151°` arc). Every swing is marked in enemy ink (`DangerZone.set_arc` + `Light.CONE` with `hole(0.5)`, `SWING_MARK_TIME = 1.15 + 0.02 * n` s) before landing `Impact.sweep`, always leaving the rear sector open to dodge.
     - **Wards**: Ward I (40%) whirls **2** marked flail sweeps (`1.30 s` mark); Ward II (75%) whirls **3** faster marked flail sweeps (`1.12 s` mark). Surviving the Ward sweeps exhausts him.
     - **On death**: `_on_beaten()` calls `release_knot()`, freeing all surviving knotted rats back into the Colony.

4. **Verification check & 3440x1440 film probe**
   - `scripts/modes/endless/check_field_hunt.gd` (wired via `--field-hunt-check` in `scripts/modes/endless/check_flow.gd`): 32 checks verifying Countryside-only roster, Town/Harbour/Pits exact key order, no Countryside Journeymen, every enemy-ink attack mark before landing, Field-Burner pocket-safety gap check + `WeaponComponent.FirePatch` downwind creep + burn/gap-spare + Wards, Mother of Cats skirt-pour mark + cat pounce mark + edge Follower carry/loss + growth & Infection resistance + swarm killing a cat + Ward I (4) vs Ward II (6) cat tides, Rat-Knotter snatch mark + Colony removal + knot growth lengthening reach & widening swing + extended-reach flail hit & safe dodge + freeing knotted rats on defeat, and 100% Infection Trophy drops for all three.
   - `scripts/modes/endless/field_hunt_film.gd` (wired via `--field-hunt-film` in `scripts/modes/endless/probe.gd`): 10 shots at `3440x1440` filming each Countryside Exterminator, every enemy-ink mark, landing, and Ward.

---

## 2. Decisions, numbers & Journeymen notes

- **Rat-Knotter survivor-freeing decision**: **Yes — beating him cuts the knot loose and frees all surviving knotted rats back into the Colony (`release_knot()` in `_on_beaten()`).**
  - *Why*: While he lives, every caught rat is a double setback (immediate Colony loss AND a longer, wider flail that threatens the rest of the swarm). Returning the surviving knotted rats when he falls creates a clear, readable skill-atom payoff: players are rewarded for rushing him down once the knot grows dangerous, and feel the Colony burst back out of the severed knot alongside his Trophy drop. Because knotted rats are stored with their original `is_pup`, `breed`, `hp`, and `maturity`, Pups and Breeds return accurately without inflating the Colony beyond what was caught.
- **Mother of Cats carried-rat rescue decision**: **Killing a feral cat while it is carrying a rat back drops and rescues that rat back into the Colony; once the cat reaches the Mother of Cats, the rat is permanently lost and feeds her.**
  - *Why*: This gives the player an immediate, urgent counterplay choice when an edge Follower is snatched: either intercept the slower carrying cat (`5.4 m/s` vs `7.8 m/s` sprint) to save the rat and deny her growth, or press Infection onto the Mother before she swells.
- **Mother of Cats growth & hardening numbers**: `+0.06` visual/crown scale per delivered rat (cap `1.72x` at 12 rats) and `+14%` `raid.resistance` (`gain_half`) per rat (cap `3.0x`), plus a mild pace slowdown (`PACE_SLOW_PER_RAT = 0.04`). Her silhouette visibly swells on screen as she gets harder to infect, while remaining beatable even after several deliveries.
- **Field-Burner shared wind & dwell wounds**: Extracted `wind.gd` so the Field-Burner and Fumigator read the wind identically without duplicating wisp/turn code. Fire lines place real `WeaponComponent.FirePatch` nodes (reusing existing fire code and visuals) AND track dwell-counted whole wounds (`FIRE_WOUND_EVERY = 0.35 s`) along each segment in `line_burned_ids` so checks judge fire hits by the Field-Burner's own telemetry and never call `damage_rat` every tick.
- **Stand-in art mapping**:
  - `field_burner` -> `executioner` figure, portrait, boss-bar stamp, `fume` wisps, `block`/`lantern` stacks.
  - `mother_of_cats` -> `doctor` figure, portrait, boss-bar stamp, existing `scenes/game/cat.tscn` + `cat_meshes.gd` 23 poses + `"rat0"` carried rat.
  - `rat_knotter` -> `catcher` figure, portrait, boss-bar stamp, `Marks.band` cord/trail + `"rat0"` knot cluster.
- **No Journeymen added — what each would need later**:
  - **Field-Burner Journeyman (`field_burner_journeyman`)**: `field_burner_journeyman_meshes.gd` at `0.8x` scale (stubble-lighter apprentice with pitch-torch), registered in `Foundry.KINDS` and `VigilanceDirector.JOURNEYMAN_KINDS`; single gapped fire lines only (no pincers), shorter length (`7.0 m`), cap of `1` active line, shorter travel (`8.5 m`), no Ward.
  - **Mother of Cats Journeyman (`mother_of_cats_journeyman`)**: `mother_of_cats_journeyman_meshes.gd` at `0.8x` scale (kitten-pedlar with wicker basket), registered in `Foundry.KINDS` and `JOURNEYMAN_KINDS`; cap of `2` living cats (`MAX_NORMAL_CATS = 2`), capped growth (`MAX_FAT_SCALE = 1.24`, `MAX_RESIST_MULT = 1.5`), no Ward.
  - **Rat-Knotter Journeyman (`rat_knotter_journeyman`)**: `rat_knotter_journeyman_meshes.gd` at `0.8x` scale (knacker's lad with twine loop), registered in `Foundry.KINDS` and `JOURNEYMAN_KINDS`; cap of `4` knotted rats (`MAX_KNOT_RATS = 4`), `SNATCH_MAX_CATCH = 1`, shorter base reach (`3.0 m`), no Ward.
- **Measurements**: No runtime numbers were measured in this session because shell/Godot execution is disabled; Opus runs the checks, bot probes, and film below.

---

## 3. What is not done

- **Woodcut figures, portraits, boss-bar stamps, prop tokens, and ground/effect marks** for the three Countryside Exterminators (all listed under Section 5).
- **Journeymen** for the three Countryside Exterminators (intentionally omitted per lane spec; requirements noted above).
- **Countryside end boss (The Cherub)** and **Countryside ground/building/street kit** (out of scope for this lane).
- **Godot parse check, test runs (`--field-hunt-check`, `--areas-check`, `--field-folk-check`, `--pits-hunt-check`, `--endless-check` on seeds 43 & 57), film inspection, and git commit** — left for Opus.

---

## 4. Hooks in files outside `scripts/modes/endless/bosses/`

- `scripts/modes/endless/areas.gd`: edited **only** line 91 (`"countryside"`'s `"exterminators"` entry) to `["field_burner", "mother_of_cats", "rat_knotter"]`.
- `scripts/modes/endless/check_flow.gd`: wired `--field-hunt-check` -> `scripts/modes/endless/check_field_hunt.gd`.
- `scripts/modes/endless/probe.gd`: wired `--field-hunt-film` -> `scripts/modes/endless/field_hunt_film.gd`.

Files deliberately **not** touched: `hunt.gd`, `plates.gd`, `vigilance_director.gd`, `world_overlay.gd`, `crowd.gd`, `pressure.gd`, `field_folk.gd`, Harbour streets/water, and all other Areas' `ROAD` entries.

---

## 5. Art needed (for Opus)

All Exterminator figures are cut by `foundry.gd` from `scripts/modes/endless/bosses/*_meshes.gd` (in `Figure.SCALE` units where crown height = `SCALE * 83.0` m, leaned back `0.46 rad`, drawn at 12 fps), with matching portraits in `portraits.gd` / `plates.gd` (`HEADS`) and HUD boss-bar stamps in `woodcut.gd` (`STAMPS`).

### Figures to cut (`*_meshes.gd`, `foundry.gd`, `portraits.gd`, `woodcut.gd`)

1. **The Field-Burner (`field_burner`)**
   - **Stand-in**: Executioner (`executioner`, `SCALE = 0.058` -> ~`4.81 m` crown height, `SIZE = 1.0`, `FAR = 1.0`).
   - **Silhouette & size**: Tall, gaunt harvest-arsonist (~`4.8 m` tall) in singed wool smock and wide straw-brim hat blackened at the edges, ash-streaked apron hung with pitch flasks, wielding a long iron-caged firebrand / pitch-fork torch (`~3.3 m` haft) trailing smoke downwind.
   - **Poses needed** (`field_burner_meshes.gd` — currently mapped via `pose_action()` to `executioner_meshes.gd`):
     - `walk` (`walk1`..`walk4`), `walk_in`, `entrance` (sweeping the lit firebrand low across the stubble)
     - `mark_line` (currently `arc` — crouching and drawing a blazing line across the ground)
     - `ignite` (currently `block` — thrusting the firebrand down as flames catch)
     - `recover` (currently `stuck` — shaking sparks from his smock / reloading pitch, exposed)
     - `ward` (raising torch aloft as wind whips cloak and stubble stacks blaze), `exhausted` (kneeling over a guttered torch), `flinch`, `death`
   - **Portrait & boss-bar emblem**: Singed wide-brim hat and glowing iron fire-cage profile (`portraits.gd`, `woodcut.gd` `"field_burner"`).

2. **The Mother of Cats (`mother_of_cats`)**
   - **Stand-in**: Plague Doctor (`doctor`, `SCALE = 0.060` -> ~`4.98 m` base crown height, scaling up to `1.72x` -> ~`8.5 m` when swollen, `SIZE = 1.0`, `FAR = 1.45`).
   - **Silhouette & size**: Broad-hipped, shawl-hooded crone (~`4.9 m` base height, wide bell-shaped patchwork skirts with eyes/ears peeking from the hem) carrying a crooked walking-stick and a patched apron pocket; as she eats rats brought to her (`fatness_scale` `1.0 -> 1.72`), she visibly swells wider and heavier. Optional swollen skirt/belly mesh variants (or clean scaling on `figure.scale_by`) so the growth reads clearly as fatter, not merely taller.
   - **Poses needed** (`mother_of_cats_meshes.gd` — currently mapped via `pose_action()` to `doctor_meshes.gd`):
     - `walk` (`walk1`..`walk4`), `walk_in`, `entrance` (lifting her wide hem as cats spill out)
     - `mark_pour` (currently `vapour` — gathering/lifting her skirts wide as the enemy-ink ring fills)
     - `pour` (currently `flask` — shaking her skirts open to loose the feral cats)
     - `recover` (currently `bow` — stooping to take/swallow a rat or catch her breath, exposed)
     - `ward` (arms spread wide, skirts billowing open for the 4-cat / 6-cat Ward tide), `exhausted` (slumped heavy on her skirts), `flinch`, `death`
   - **Portrait & boss-bar emblem**: Hooded crone shawl with peering cat-ears/eyes at the collar (`portraits.gd`, `woodcut.gd` `"mother_of_cats"`).

3. **The Rat-Knotter (`rat_knotter`)**
   - **Stand-in**: Rat-catcher (`catcher`, `SCALE = 0.050`, `SIZE = 1.12` -> ~`4.65 m` visual height, `FAR = 1.5`).
   - **Silhouette & size**: Wiry, hunched rural knacker (~`4.6 m` tall) in twine-bound coat, leather gauntlets, coiled hemp rope across his shoulder, gripping the tail-cord of his swinging living knot in one hand and a notched snag-hook in the other.
   - **Poses needed** (`rat_knotter_meshes.gd` — currently mapped via `pose_action()` to `catcher_meshes.gd`):
     - `walk` (`walk1`..`walk4`), `walk_in`, `entrance` (whirling the braided tail-cord overhead)
     - `mark_snatch` (currently `bait` — lunging low with gloved snatch-hand and loop)
     - `tie` (currently `taunt` — cinching another rat's tail onto the knot, exposed)
     - `mark_swing` (currently `rage` — leaning back, winding up the heavy living flail)
     - `recover` (currently `taunt` — braced after the follow-through, exposed)
     - `ward` (wide spinning whirl stance for Ward sweeps), `exhausted`, `flinch`, `death`
   - **Portrait & boss-bar emblem**: Knacker's peaked cap with coiled tail-knot silhouette (`portraits.gd`, `woodcut.gd` `"rat_knotter"`).

### Props, creatures, tokens & ground/effect marks (`token_meshes.gd`, `cat_meshes.gd`, `vfx`, `light.gdshader`)

- **Fire line, creeping front & gap marks (`stubble_fire_line`, `stubble_stack`, `wind_embers`)** — replaces stand-in `Light.LANE` + `WeaponComponent.FirePatch` + `fume` wisps + `block`/`lantern` stacks:
  - **Pre-ignition mark**: hatched enemy-ink furrow strip (`9.8–11.0 m` long × `1.7 m` wide) split cleanly by the `3.4 m` runnable gap, with distinct end-stakes on either side of the gap and downwind drift arrows/streaks along `wind_dir` so the gap and creep direction read instantly at `3440x1440`.
  - **Creeping fire front**: low woodcut stubble flame wall (`~0.85 m` half-width, `~0.9 m` tall) with leeward smoke/ash streaks matching `WeaponComponent.FirePatch` tongues and leaving a cooling char strip behind.
  - **Ward stubble stacks**: stacked golden-charred straw ricks (`~1.6 m` wide × `~1.8 m` tall, blazing rim + enemy-ink ring `radius = 1.45 m`, plus collapsed ash pile on break).
- **Mother of Cats' feral cats & marks (`feral_cat_carry`, `skirt_pour_mark`, `cat_pounce_mark`)**:
  - **Feral cats**: currently reuse the existing 23 woodcut cat poses in `cat_meshes.gd` (`cat0`..`cat22` at `CAT_SCALE = 0.96`, `~1.2 m` long) plus an attached `"rat0"` mesh at `(0, 0.50, 0.72)` when carrying. Needs: (a) a feral/mangy coat variant or distinct enemy-ink ribbon/collar accent so her cats read clearly against street strays, and (b) a dedicated `cat_carry` run cycle (`4` poses) with a limply dangling rat gripped in the jaws.
  - **Skirt-pour mark**: enemy-ink expanding ring (`radius = 2.65 m`, `3.18 m` in Wards, band `0.32 m`) with radial paw/claw scratches showing cats about to burst out.
  - **Cat pounce mark**: crisp enemy-ink pounce circle (`radius = 1.20 m`) filling over `0.70 s` (`COIL` + `SPRING`) with directional claw-arc accent pointing from the coiled cat to the landing spot.
- **Rat-Knotter's living knot, snatch & flail swing marks (`living_knot`, `knot_snatch_mark`, `knot_swing_mark`, `knot_swing_trail`)**:
  - **Living knot**: currently drawn as a `Marks.band` dark cord (`width 0.085..0.197 m`) tethered to an orbiting ring of `PreyFigures` `"rat0"` meshes (`0.24..0.80 m` cluster radius as `1..14` rats are knotted). Needs a tangled woodcut rat-knot flail mesh (or tiered small/medium/huge tangled-tail cluster meshes: `1–3`, `4–7`, `8–14` rats, `0.6 m` -> `1.4 m` diameter) with writhing radial tails bound at the center onto a heavy braided cord.
  - **Snatch mark**: enemy-ink snare circle (`radius = 2.15 m`) with knotted-cord loop border filling over `0.95 s`.
  - **Flail swing arc mark**: enemy-ink hatched sector (`radius = 3.60..8.08 m`, `half_angle = 0.58..1.32 rad`, `hole = 0.5 m`) whose outer rim visibly thickens as the knot grows, making the longer reach and wider swing unmistakable before impact.
  - **Flail sweep trail**: bold curved woodcut smear ribbon (`Marks.band` replacement) tracing the outer rim across the full `3.60..8.08 m` reach over `0.38 s` as the living knot whips through the swarm.

---

## 6. Verification commands for Opus

Run from `C:\Users\Home\Documents\plaag-fieldhunt` using the isolated runner (`docs/guidance/godot-tooling.md`):

1. **Standalone Countryside Exterminators check (headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-check --area=countryside --field-hunt-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_FIELD_HUNT checks=32 failed=0`
   - Verifies: Countryside roster draws only the three (`field_burner`, `mother_of_cats`, `rat_knotter`); Town, Harbour & Plague Pits preserve exact `SCENES` key order; no Countryside Journeymen; every attack marked in enemy ink before landing; Field-Burner pocket-safety check rejects sealed fire and carves a gap, lit `WeaponComponent.FirePatch` line creeps downwind, burns reached rat and spares rat in gap, two-line pincer stages safely, Ward I/II wind turns & 2/3 stubble stacks; Mother of Cats skirt-pour mark, feral cat pounce mark, edge Follower capture/delivery/loss, growth & harder Infection (`fatness_scale`, `resistance`, `gain_half`), swarm killing a feral cat, Ward I (4) vs Ward II (6) cat tides; Rat-Knotter snatch mark, Colony removal into knot, knot growth lengthening reach & widening swing, flail arc mark, grown swing reaching past base reach while sparing safe dodge, freeing surviving knotted rats on defeat; all three beaten at 100% Infection dropping their Trophies.

2. **Areas check (verifies Countryside road table & roster, headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-check --areas-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_AREAS checks=39 failed=0`

3. **Countryside townsfolk & Plague Pits Exterminators regression checks (verifies untouched `field_folk.gd` and shared `wind.gd` in `fumigator.gd`, headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-check --area=countryside --field-folk-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   $env:PLAAG_TEST_ARGS="--endless-check --area=pits --pits-hunt-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_FIELD_FOLK checks=15 failed=0` and `ENDLESS_PITS_HUNT checks=30 failed=0`.

4. **Full Town regression on seeds 43 and 57 (Town Exterminators & dice order unchanged, headless):**
   ```powershell
   $env:PLAAG_TEST_ARGS="--endless-check --seed=43"
   ./tests/run_tests.ps1 -Headless
   $env:PLAAG_TEST_ARGS="--endless-check --seed=57"
   ./tests/run_tests.ps1 -Headless
   ```
   - **Expect:** `ENDLESS_FLOW checks=243 failed=0` on both seeds 43 and 57, with Town Exterminators drawn in the exact same order on the exact same dice.

5. **Countryside Exterminators film at 3440x1440 on the hidden desktop:**
   ```powershell
   $env:PLAAG_TEST_RESOLUTION="3440x1440"
   $env:PLAAG_TEST_ARGS="--endless-probe --area=countryside --field-hunt-film --seed=43"
   ./tests/run_tests.ps1
   ```
   - **Expect:** `FIELD_HUNT_FILM ok=true` and 10 frames saved to `$env:PLAAG_TEST_ROOT`:
     - `field_hunt_00_field_burner_line_mark_3440x1440.jpg`
     - `field_hunt_01_field_burner_fire_creep_3440x1440.jpg`
     - `field_hunt_02_field_burner_ward_stacks_3440x1440.jpg`
     - `field_hunt_03_mother_of_cats_pour_mark_3440x1440.jpg`
     - `field_hunt_04_mother_of_cats_cat_pounce_3440x1440.jpg`
     - `field_hunt_05_mother_of_cats_carry_and_grow_3440x1440.jpg`
     - `field_hunt_06_mother_of_cats_ward_tide_3440x1440.jpg`
     - `field_hunt_07_rat_knotter_snatch_mark_3440x1440.jpg`
     - `field_hunt_08_rat_knotter_knot_swing_mark_3440x1440.jpg`
     - `field_hunt_09_rat_knotter_knot_swing_land_3440x1440.jpg`


---

## Opus review (2026-12-08)

Reviewed the code and ran the checks on `fieldhunt`, then filmed it at 3440x1440 on the hidden desktop.

**Checks**
- `--endless-check --area=countryside --field-hunt-check --seed=43`: `ENDLESS_FIELD_HUNT checks=32 failed=0`.
- `--pits-hunt-check` (`--area=pits`): 30/30. The Fumigator's move to `wind.gd` keeps its dice: the drift still draws from the rng only when rendered, as before.
- `--field-folk-check`: 15/15. `--areas-check`: 39/39 on this branch's base.
- The town on seeds 43 and 57 and the quick suite run on horde after the merge.

**Film:** `FIELD_HUNT_FILM ok=true`, 10 frames in `films/`. All three read in play: the pincer marks with their gap, the creeping line, the skirt ring and pounce circles, and the swing sector with its open rear.

**What I accepted, and why**
- **The fire lines kill on contact.** `WeaponComponent.FirePatch` hits every follower it touches each physics frame. With whole wounds (`single_wounds`), that kills in two frames once a patch is 0.25 s old. Every enemy fire in Endless already works this way (the Bone-Burner's rings, the Pit Watch's rings, the Doctor's fire), so the Field-Burner's lines are deadly walls, marked 1.1 s ahead and creeping at 2.8 to 3.3 m/s with a 3.4 m gap. The lane's own dwell counter (`FIRE_WOUND_EVERY`) adds nothing to the damage; it stays as telemetry (`line_burned_ids`) for the check.
- **Taking rats out of the Colony.** The Rat-Knotter and the cats move a rat to `Colony.FAR_OFF` and `kill_rat` it, as the Glutton already does. Knotted rats come back with their Breed, wounds and age when he is beaten.
- **Cats as quarry.** The cats join `townsfolk` (and `raid_quarry` in Wards) with an `InfectionComponent`, as the Fumigator's Ward targets do, so the swarm bites them.

**Wants a playtest**
- **Lights.** Each fire line is about 8 `FirePatch` nodes, each with its own `FireLight`, so a pincer is about 16 moving lights. Watch the frame cost in a pincer with the Pit Watch's or the Bone-Burner's fire on screen.
- **Pressure.** Whether the creeping lines are too harsh. The tuning knobs are `CREEP_SPEED`, `LINE_MARK_TIME` and `GAP_WIDTH`.
- **The Mother of Cats.** Whether she grows too hard to beat after many deliveries (cap 3.0x).
- **The Rat-Knotter's reach.** At 14 rats he reaches 8 m and sweeps 151 degrees.

**Art debt (Opus).**
- All of section 5.
- Enemy fire is still cut as black tongues, which at 3440 read as a row of black stones rather than burning stubble. That is the same weak spot as the fire Cordon and the Bone-Burner's rings: one recut of `FirePatch` fixes all of them.
- The Mother of Cats at full growth is taller than the frame at the game's zoom. Her growth should go into width, not height, when she is drawn.
## Art: the Countryside pages and heads (Opus, 2026-12-09)

The three announce pages, the three HUD heads and their boss-bar stamps are cut to the house standard, after the Doctor and the Bone-Burner. Only the art changed; the timing beats (`RISE` 0.42, `CATCH` 0.92, `DRAW` 2.17, `HURL` 2.33, `STRIKE` 2.5, `TEAR` 2.84, `END` 3.2) and the bosses' behaviour are unchanged.

### The pages

Each is one big black bust read by its silhouette, on one ground, with the light cut where a knife would lift it.

- **The Field-Burner** (`announce/field_burner.gd`). A farmhand under a sagging straw hat. The brim is wide and its crown is bitten away by fire, with a straw hanging off each burnt end. His face is a lit plane under the brim, with a stalk in his teeth. His fist holds up the basket brand: bowed bars converging on a socket, under a lit hoop, with the fire (the enemy's ink) in it. The stubble field burns along the horizon behind him.
  - The strike is his own act. The brand is thrown, and the line of fire runs across the page: tongues as clumps with bone hearts, and lips broken into three ragged runs.
  - Sent back on the way and fixed: plait rings that read as a gouge bank, lip straws that read as teeth, a crown read first as a bowler and then as two lobes, the cage's claws read as a crown and its lower hoop as a sword hilt, an arm that did not show, and tongues read as leaves on a stalk.
- **The Mother of Cats** (`announce/mother_of_cats.gd`). An old countrywoman, not a witch.
  - What she is: a kerchief knotted under the chin and lit broad down its near side; a heavy face with a lidded eye and a jowl; a shawl over a broad lit near shoulder; a cat lying round her neck like a stole, its eyes waking teal at `CATCH`.
  - What she is not: no hat, no crone's nose, no broom.
  - The dark round her holds twelve eyes, grouped and uneven: a big near pair, small far ones, some heavy-lidded, one alone. They open one by one.
  - The strike is the stole leaping off her: a bone cat with an ink rim, claws out. Three gashes tear the page, leaning down and to the right, so at 16:9 they stay clear of the name.
  - Sent back and fixed: sticker outline rims, a front-on cartoon face, a kerchief read as a helmet, a paw read as a tag, a tide read as a sawtooth, and eyes in an even lace.
- **The Rat-Knotter** (`announce/rat_knotter.gd`). A rat-catcher in a flat cap with its peak jutting over a long nose, twine bound round his coat. He whirls the knot over his head: six rats tied by their tails, cut in bone at uneven angles, sizes and writhes, each with its eye ours and its tail kinked into the knot, with the cord and twine in the enemy's ink.
  - The swing is five short spiral strokes that open as they go, stopped short of the name.
  - The strike is the knot flung at us: a curved torn strip with the cord along it.
  - Sent back and fixed:
    - the rats did not show, until they were cut in bone;
    - the cap read as a bowler;
    - the knot read as a flower (identical rats spaced evenly);
    - the whirl read as stacked bars;
    - the stubble read as teeth;
    - the forearm read as a stick;
    - the twine ran under the name like an underscore.

### The HUD heads and stamps

- The three entries in `portraits.gd HEADS`, the three in `woodcut.gd STAMPS`, and the three kinds added to `plates.gd HEADS`.
  - They are cut by `docs/work/modes/endless/field_hunt/heads.py` (shapely and Pillow), which prints both and renders the sheet.
  - Each stamp is its head at 0.42 + (20.2, 18), with every layer one union wound so that nonzero and even-odd print the same.
- **The Field-Burner:** a wide straw hat with its burnt bite, a profile under the brim with the straw, and the brand raised with teal fire.
- **The Mother of Cats:** the kerchief and the lit face plane, with the cat on her shoulder and its teal eyes.
- **The Rat-Knotter:** the cap and nose, and one rat hung by its tail from his raised fist, head down, with the teal cord at the fist.
  - At this size one rat says what the knot says on the page.
  - Six, four or three small rats read as a flower, then as a pinwheel, then as a bunch of bananas.

### Numbers

All from the engine at 3440x1440, run `20261209-093410-2040-48cbef0c`.

| Page | Still bone | Still teal | Strike teal (2.75 s) | Triangles | Worst frame |
|---|---|---|---|---|---|
| Field-Burner | 8.2 % | 0.94 % | 2.78 % | 7701 | 7.8 ms |
| Mother of Cats | 6.9 % (8.5 % at 16:9) | 0.07 % | 0.46 % | 2875 | 8.1 ms |
| Rat-Knotter | 8.5 % | 0.19 % | 0.47 % | 4915 | 8.1 ms |

The bone shares are of the whole frame. The Mother of Cats is just under 8 % at 21:9 because her ground is wider there; at 16:9 she is 8.5 %. The Field-Burner's fire line at the strike is the one place teal passes 2 %: it is his act, and it is gone by the tear.

### Checks

| Check | Result | Run |
|---|---|---|
| `-Check import` | pass | |
| `--field-hunt-check --area=countryside --seed=43` | `ENDLESS_FIELD_HUNT checks=32 failed=0` | `20261209-093307-18612-7576e66f` |
| Quick suite | `CHECKS_QUICK checks=138 failures=0` | `20261209-093358-28464-d16b874e` |
| Rendered `--announce-film=cut,field_burner,mother_of_cats,rat_knotter,doctor,bone_burner` | `ANNOUNCE_FILM ok=true`, no script errors | `20261209-093410-2040-48cbef0c` |
| `--boss-bar-film --boss-bar-kinds=field_burner,mother_of_cats,rat_knotter` | `BOSS_BAR_FILM ok=true frames=15` | `20261209-093328-27772-6f9c4d67` |

- The film's `ANNOUNCE_CUT` lines put the pieces at 6, 7 and 3 for both page widths.
- All three pages were also filmed at 1920x1080. The names stay clear there, and the gashes and the swing keep off them.

### Sheets (`films/art/`)

- For each page:
  - `<kind>_page_still_1900`;
  - the blow at 2500 and the strike at 2600 and 2750 (`line`, `claws`, `swing`);
  - `tear_through_2920`, `tear_thrown_3000`;
  - `_film_sheet` (all ten beats);
  - `_before_after` (the handover's frame against this one).
- `countryside_pages_beside_doctor_bone_burner.jpg`: the three stills beside the Doctor's and the Bone-Burner's.
- `countryside_heads_and_stamps.jpg`: the three heads at plate size beside the Pits heads, and every stamp at 1, 2 and 3 px a unit.
- `countryside_card_and_bar.jpg`: each arrival card and boss bar at 1:1, with the bar's stamp at four times size.

### Left for the playtest

- Whether the Mother of Cats' eyes in the dark read as cats or as a pattern at full speed.
- Whether the hung rat on the Rat-Knotter's head reads at bar size, where it is about 14 px tall.
