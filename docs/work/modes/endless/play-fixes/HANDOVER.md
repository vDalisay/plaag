# Playtest Fixes Handover (`play-fixes`)

Branch: `play-fixes` (cut from `horde`) in `C:\Users\Home\Documents\plaag-p3-runs`.
Code-only lane (no shell commands run, no Godot runs, no art created or altered, no commits).

---

## Summary of Changes

### 1. Camera zoom as the Colony grows
- **Where**: `scripts/game/follow_camera.gd` (`SWARM_HEIGHTS`).
- **What changed**: Halved the Colony-size zoom-out offset above `SWARM_NEAR` (`13.0 m`) across every knot in `SWARM_HEIGHTS`:
  - Old: `[Vector2(1, 13.0), Vector2(100, 34.0), Vector2(400, 55.0), Vector2(1000, 70.0)]`
  - New: `[Vector2(1, 13.0), Vector2(100, 23.5), Vector2(400, 34.0), Vector2(1000, 41.5)]`
- **Special framing preserved**: `least_view` (used by the Rat King in `giants.gd` and Squares/boss framing), Glutton `girth` weighting (`GIRTH_RATS`), and dynamic `camera.size` reads in Church/Exterminator/Crowd systems are untouched.
- **Orthographic view height (`cam.size` in metres)**:
  `adult_count` includes the Lead Rat, so `N` followers corresponds to `N + 1` total Colony rats (`adult_count + pup_count`). Both values are listed below:

| Colony size | Old view height (`N` total) | New view height (`N` total) | Old (`N` followers = `N+1` total) | New (`N` followers = `N+1` total) |
| --- | --- | --- | --- | --- |
| 20 | 17.03 m | 15.02 m | 17.24 m | 15.12 m |
| 100 | 34.00 m | 23.50 m | 34.07 m | 23.54 m |
| 300 | 48.00 m | 30.50 m | 48.07 m | 30.54 m |
| 800 | 65.00 m | 39.00 m | 65.03 m | 39.01 m |

---

### 2. Elites spaced out
- **Where**: `scripts/modes/endless/rites.gd`, `scripts/modes/endless/elite_roster.gd`.
- **What changed**:
  - Replaced the fixed `ELITE_GAP := Vector2(32.0, 48.0)` / `ELITES := 4` / `1 + int(now / 180.0)` scheduler with a queued arrival gate:
    - `ELITE_MIN_GAP_EARLY := 45.0` s at `t = 0`, linearly shrinking to `ELITE_MIN_GAP_LATE := 25.0` s by `ELITE_GAP_SHRINK_BY := 600.0` s (10 minutes) via `elite_min_gap(now)`.
    - Living Elite cap via `elite_cap(now)`: `1` before `ELITE_TWO_AFTER := 480.0` s (8 minutes), `2` (`ELITES := 2`) after 8 minutes.
    - When `now >= _next_elite`, `_elites_due` increments and `_next_elite` advances by `randf_range(gap, gap + 12.0)` anchored to `maxf(_next_elite, now)`.
    - Due Elites wait in `_elites_due` until both `living < elite_cap(now)` and `now - _last_elite_at >= elite_min_gap(now)`; if `roster.promote()` cannot place one immediately (e.g. Crowd at cap), it returns `false` and retries in `2.0 s` without dropping the due Elite.
  - `elite_roster.gd`: `promote()` now returns `bool`, and `wear()` records `rites._last_elite_at = rites.scene.director.elapsed` instead of overwriting `_next_elite`.

---

### 3. No emblem board over Elites
- **Where**: `scripts/modes/endless/rites.gd` (`_draw_trophy()`, `beyond()`).
- **What changed**:
  - In `_draw_trophy()`, when `t.state == "worn" and not t.of_boss`, `t.sign_.hide()` is called and the function returns early—neither the staff pole nor the floating Trophy emblem board is drawn over living Elites.
  - In `beyond()`, off-screen edge markers for non-boss Trophies only show when `t.state == "lies"` (after the Elite drops the Trophy), never while worn by a living Elite.
  - **Preserved**: Landmarks, Rat Altars, Plague Bonfires, Gallows, Exterminator Trophy boards (`t.of_boss`), and dropped Elite Trophies (`"falls"`, `"lies"`, `"taken"`) still display their boards and grant the Trophy Perk on pickup.

---

### 4. Blight drops as motes at the kill
- **Where**:
  - New: `scripts/modes/endless/blight_motes.gd`
  - Wired in: `scripts/modes/endless/round.gd`, `scripts/modes/endless/effects.gd`, `scripts/modes/endless/prey.gd`, `scripts/modes/endless/murder.gd`, `scripts/modes/endless/rites.gd`, `scripts/modes/endless/church/schedule.gd`
  - Docs: `GLOSSARY.md` (**Blight** entry updated, free of implementation detail)
- **What changed**:
  - Removed direct Blight feeding from `director.pestilence` deltas in `round.gd`, from Prey deaths in `prey.gd`, and from Crow Feast in `murder.gd`. `director.pestilence`, Results, and wallet counting are untouched.
  - All Blight now drops as motes at the death location (infection-time Blight moves to death; someone infected who never dies pays no Blight):
    - Ordinary person death (`effects.gd:_payout()`): `1.0` base Blight at death spot (nudged out of walls via `colony.nav.is_blocked_xy` if indoors).
    - Elite death (`rites.gd:_wear()`): `+4.0` bonus base Blight at `t.at` (total `5.0` with the person death).
    - Exterminator defeat (`round.gd:_victory()`): `10.0` base Blight at the beaten boss's position.
    - Church boss defeat (`church/schedule.gd:_fallen()`): `15.0` base Blight at `actor.position` (non-Archangel encounters).
    - Prey deaths (`prey.gd:_fall()`): `float(spec[1])` base Blight at `at` (`0.2` chick .. `6.0` pig).
    - Crow Feast (`murder.gd:_eat()`): `base` base Blight at `at` (`3.5 + 2.2 * feast_s + 2.5 if great_crow`).
  - **Mote behavior & batching (`blight_motes.gd`)**:
    - Single `MultiMeshInstance3D` (`CAP := 150`, no Node per mote), using existing `vfx_meshes.gd` `puff()` + `shaders/vfx_solid.gdshader` + `Recipes.RED` / `Recipes.RED_SOFT` stand-in geometry.
    - Bigger kills split into 2–6 motes (`MOTE_CAP_VALUE := 4.0`) across 3 size tiers (`0.24`, `0.35`, `0.48`); when over 150 motes in the world, incoming motes merge into the nearest unpulled mote (preferring within `MERGE_RADIUS := 3.5 m`) so Blight is never lost.
    - `LIFETIME := 40.0 s`, blinks in the last `5.0 s` (`BLINK_LAST`), expires at 40 s.
    - Brief `POP_SETTLE := 0.18 s` pop-out arc before pickup so drops read visually.
    - **Colony pickup**: any outdoor Colony rat (Adult or Pup) within `RAT_PICKUP_RADIUS := 1.15 m` (checked via `colony.sim.query_crowd`) picks up the mote.
    - **Lead Rat pull**: draws motes in from `LEAD_PULL_RADIUS := 3.5 m` (~3.04× rat pickup radius); pulled motes accelerate (`7.5 -> 25.0 m/s`) into the Lead Rat and collect at `LEAD_TAKE_RADIUS := 0.75 m`.
    - Multiplier applied at pickup in `round.gd:add_blight()`: `1.0 + 0.15 * rank_of("blight") + effects.amount("ink")`, triggering `level_up()` immediately.
    - Stand-in pickup flicker plays throttled `Vfx.play(..., &"pickup", ...)` (`0.06 s` cooldown).
    - `--dodge` bot uses the exact same Lead Rat pull with no bot-only radius boost.

---

### 5. Colony rats die to big hits, burst, and leave no body
- **Where**:
  - New: `scripts/modes/endless/rat_burst.gd`
  - Wired in: `scripts/modes/endless/round.gd`, `scripts/game/colony.gd`, `scripts/modes/endless/colony.gd`, `scripts/game/impact.gd`, `scripts/modes/endless/lead_rat.gd`, `scripts/modes/endless/elites.gd`, `scripts/modes/endless/bosses/catcher.gd`, `scripts/modes/endless/bosses/executioner.gd`, `scripts/modes/endless/doctor.gd`, `scripts/modes/endless/bosses/ward_cast.gd`, `scripts/modes/endless/church/encounter.gd`, `scripts/modes/endless/church/inquisitor.gd`, `scripts/modes/endless/volleys.gd`, `scripts/modes/endless/siege_engine.gd`, `scripts/game/terrier.gd`, `scripts/components/weapon_component.gd`, `scripts/modes/endless/crowd.gd`.
- **Root cause found**: `scripts/modes/endless/colony.gd` configures `single_wounds = true` with `rat_health = 2.0`, so `ColonySim::damage_at()` and `blast()` clamped every hit to `1.0` damage (Adults survived boss/Elite hits) and `Impact` / `sear` capped kills to small percentage quotas.
- **What changed**:
  - **Big hits kill all caught non-Lead Colony rats at once** (via `sim.kill_rat(id)` helpers on `Colony`: `kill_followers_where`, `kill_followers_in_circle`, `kill_followers_in_circles`, `kill_followers_in_arc`, `kill_one_follower_near`):
    - **Elites** (`elites.gd:_hurt()`): arcs, circles, and multi-mark trails kill all caught followers immediately (Lead Rat damage unchanged).
    - **Exterminators**: Rat-catcher rage sweep & bait trap (`catcher.gd`, `Impact.pin`), Executioner arc sweep & block slam (`executioner.gd`), Plague Doctor vapour, flask slam & flask fire (`doctor.gd`), all boss Ward casts (`ward_cast.gd`, quota cap removed), and Rat-catcher hounds' charge/lunge (`terrier.gd`).
    - **The Church**: `encounter.gd:sear()` and `endless/colony.gd:sear_followers()` now kill every caught follower immediately with no quota cap (Reliquary light, Inquisitor crosses, Bell shockwave rings, Archangel sword/strike/rain/wheel/judgement), `inquisitor.gd:_light_pyre()` uses lethal `Impact.boom`, and escort `fight()` kills 1 follower outright.
    - **Archer Volleys** (`volleys.gd:_strike()`): every follower inside `RADIUS` dies at once.
    - **Trebuchet** (`siege_engine.gd:_land()`): boulder, barrel, and hive landing impacts kill all caught followers at once; barrel `FirePatch` sets `lethal_followers = true`.
  - **Ordinary townsfolk blows ~30% faster**:
    - `crowd.gd`: `BLOWS` `Vector2(0.3, 7.0)` -> `Vector2(0.4, 9.1)`, recharge slope `0.014` -> `0.018`, `STRIKE_GAP` `0.20` -> `0.15`, `begin_swing` cooldown `1.1..2.0` -> `0.85..1.55`, `begin_strike` cooldown `1.8..3.0` -> `1.4..2.3`.
    - `weapon_component.gd`: resident `_strike()` cooldown scaled by `0.77` in Endless (`Contact.applies(self)`).
    - Kept `single_wounds = true` on ordinary hits so Nest Hide ranks retain their meaning against townsfolk while big hits bypass it completely.
  - **No dead Colony rat bodies**: removed `Fallen` (`fallen_rats.gd`) corpse spawning (`scatter` and `pin`) from `scripts/game/impact.gd`. Human Corpses (`crowd_corpse.gd`, `bodies.gd`) are untouched so Feeding/Carrion work as before.
  - **Death burst hook (`scripts/modes/endless/rat_burst.gd`)**:
    - Single pooled `MultiMeshInstance3D` (`CAP := 40` simultaneous bursts, 4 stand-in ink+red puff pieces per burst, 5 discrete frames at 12 fps = `0.417 s`, recycling oldest on overflow).
    - `colony.gd:_apply_sim_events()` calls `burst(dead[k], 0.72 if pup else 1.0)` for every dying follower, skipping silent Glutton-eaten teleports (`absf(x) >= 50000.0`).
    - `endless/lead_rat.gd:_die()` calls `burst(global_position, 2.2)` before `super()` (Lead Rat death otherwise unchanged).
  - **Systems verified intact**: `Colony` counts (`adult_count`, `pup_count`, `losses`, `deaths`, `changed`), `Chain` (tracks human deaths), `Giants` (`overflow_birth`), and `Glutton` feeding (silent `1e5` teleport kills) all read deaths normally.

---

### 6. No blood trail on the title page
- **Where**: `scripts/ui/menus/title_page.gd`.
- **What changed**: Removed `_trail`, `_lay_trail()`, `_close_ribbon()`, `king_feet()`, the call in `layout()`, the polygon draw loop in `_draw_pile()`, and the doc-comment mention. The Hanged King, bells, crows, rat pile, and menu words are untouched; no dead code remains.

---

## Hooks Outside `scripts/modes/endless/`
- `scripts/game/follow_camera.gd`: updated `SWARM_HEIGHTS` (Endless-only curve, `swarm_view == true`).
- `scripts/game/colony.gd`: routed follower death visuals through `"rat_burst"` group when present (falls back to `Vfx.play(&"rat_splat")` otherwise); added `kill_followers_*` / `kill_one_follower_near` helpers.
- `scripts/game/impact.gd`: removed `fallen_rats.gd` corpse spawning; added optional `lethal := false` to `boom()`/`sweep()`; `pin()` kills one follower immediately without leaving a body.
- `scripts/game/terrier.gd`: charge and lunge landing kill caught followers immediately.
- `scripts/components/weapon_component.gd`: hoisted `Contact` preload to outer class (removed duplicate in `FirePatch`); `0.77x` resident strike cooldown in Endless; added `FirePatch.lethal_followers := false`.
- `scripts/ui/menus/title_page.gd`: removed blood trail.
- `GLOSSARY.md`: updated **Blight** entry.

---

## Verification Commands for Opus

Run serialized, isolated via `./tests/run_tests.ps1` (see `docs/testing.md` and `docs/guidance/godot-tooling.md`):

1. **Endless flow check (seeds 43 and 57)**:
   ```powershell
   ./tests/run_tests.ps1 -Suite custom -ExtraArgs "--endless-check --seed=43"
   ./tests/run_tests.ps1 -Suite custom -ExtraArgs "--endless-check --seed=57"
   ```
   - **Expect**: `ENDLESS_FLOW checks=... failed=0` on both seeds; Scraps do not advance Blight; Exterminator Trophy drop and all Perk/Evolution/Abomination checks pass.

2. **Bot Run with `--dodge` (must still level up via Blight motes)**:
   ```powershell
   ./tests/run_tests.ps1 -Suite custom -ExtraArgs "--endless-probe --dodge --seed=43 --limit=900"
   ./tests/run_tests.ps1 -Suite custom -ExtraArgs "--endless-probe --dodge --seed=57 --limit=900"
   ```
   - **Expect**: Summary JSON prints non-empty `levels` (multiple Blight level-ups and Perk hands taken), `motes.dropped > 0`, `motes.collected > 0` (both `by_lead` and `by_colony` > 0), `rat_bursts > 0`, and Elites arriving spaced out (at most 1 alive before 480 s, at most 2 after).

3. **Blight motes film (`--blight-film`)**:
   ```powershell
   ./tests/run_tests.ps1 -Suite custom -ExtraArgs "--endless-probe --blight-film --seed=43"
   ```
   - **Expect**: `BLIGHT_FILM ok=true dropped_live>=4 by_colony>0 by_lead>0` and `blight > 0` / `level >= 1`. Pictures saved in `PLAAG_TEST_ROOT`:
     - `blight_0_dropped.jpg`: motes of 3 sizes resting on the street outside pull range.
     - `blight_1_colony_pickup.jpg`: Colony Adults picking up the northern cluster on touch.
     - `blight_2_lead_pull.jpg`: motes flying toward the Lead Rat inside its 3.5 m pull ring.
     - `blight_3_collected.jpg`: eastern cluster collected and Blight meter advanced.

4. **Rat burst & Elite slam film (`--rat-burst-film`)**:
   ```powershell
   ./tests/run_tests.ps1 -Suite custom -ExtraArgs "--endless-probe --rat-burst-film --seed=43"
   ```
   - **Expect**: `RAT_BURST_FILM ok=true casts>=1 killed>=10 bursts>=killed fallen_node=false elite_sign_visible=false`. Pictures saved in `PLAAG_TEST_ROOT`:
     - `rat_burst_0_before.jpg`: Miller Elite (with NO floating emblem board) surrounded by Colony Adults.
     - `rat_burst_1_warn.jpg`: Miller's slam telegraph active.
     - `rat_burst_2_impact.jpg` & `rat_burst_3_mid_burst.jpg`: ink-and-red death bursts firing on caught Adults.
     - `rat_burst_4_clear.jpg`: street clear with zero dead rat bodies left behind.

5. **Title menu film (verify blood trail gone)**:
   ```powershell
   ./tests/run_tests.ps1 -Suite custom -ExtraArgs "--endless-probe --menu-film=title"
   ```
   - **Expect**: Title page renders cleanly with Hanged King, bells, crows, rat hill, and menu text, and NO red blood trail running down the rat pile.

6. **Quick regression suite (camera, rites, Church, Glutton)**:
   ```powershell
   ./tests/run_tests.ps1 -Suite quick
   ./tests/run_tests.ps1 -Suite custom -ExtraArgs "--endless-check --rites-check --seed=43"
   ./tests/run_tests.ps1 -Suite custom -ExtraArgs "--endless-check --church-check --seed=43"
   ```
   - **Expect**: All checks pass with `failed=0`.

---

## What Is Not Done
- No Godot launch, test execution, or screenshot inspection (shell disabled in this lane).
- No git commit (changes left as edited files in the worktree).
- Real woodcut art for Blight motes and rat death bursts is not drawn (stand-in geometry only; listed under **Art needed** below).

---

## Risks
1. **Bot early-game survival & Blight economy**: Moving infection-time Blight to death-time motes means an infected person who walks off-screen without dying no longer feeds Blight, and late-game ranged kills (e.g. Crows, Calamities, Contagion spread) drop motes where enemies die rather than crediting remotely. Because any Colony rat touching a mote picks it up and the Lead Rat pulls from `3.5 m`, melee/Colony play and `--dodge` should still level smoothly, but check `levels` count and pacing in the 900 s `--dodge` run against pre-change baselines.
2. **Colony attrition vs. Church / boss lethality**: Making every big hit (Elites, Exterminators, Church light, Volleys, Trebuchets) 1-shot all caught followers with no quota cap makes positioning and dodging much more punishing for the Colony. Verify in `--church-check` and `--dodge --limit=900` that the Colony is not wiped too effortlessly during Reliquary / Bell / Archangel encounters or that `church/check.gd` does not assert a lower death cap.
3. **Altar sacrifice visual overlap**: `rites.gd:_sacrifice()` calls `sim.kill_rat(rat.id)` and `InkEffects.play(..., &"rat_splat", s.at + Vector3(0, 1.3, 0.6))`. Now `colony.gd` also triggers `rat_burst.burst(s.at, 1.0)` at ground level on the slab. Visually confirm during `--rites-check` whether the extra ground burst looks good or if Altar sacrifices should skip `rat_burst`.
4. **Stand-in MultiMesh depth lift**: Both `blight_motes.gd` and `rat_burst.gd` use `shaders/vfx_solid.gdshader` with `Layers.OVER_BODIES` / `Layers.OVER_CROWD` alpha depth lift. Inspect `--blight-film` and `--rat-burst-film` frames to confirm they read crisply over the Crowd and bodies without clipping into roofs.

---

## Art Needed (for Opus)

All new visuals below currently use existing `vfx_meshes.gd` `puff()` + `vfx_solid.gdshader` stand-ins.

### 1. Blight motes (`scripts/modes/endless/blight_motes.gd`)
- **Mote small (`blight_mote_small`)**: small woodcut mote/bead of Blight (plague red with dark ink cut rim), ~`0.24 m` world diameter (about `16–20 px` at near view).
- **Mote medium (`blight_mote_medium`)**: fuller mote/clot of Blight for medium kills (rooster/cat/merged), ~`0.35 m` world diameter (`24–28 px`).
- **Mote large (`blight_mote_large`)**: heavy knot/drop of Blight for big kills (dog/pig/Elite/Exterminator/Church boss/merged), ~`0.48 m` world diameter (`34–40 px`).
- **Pickup flicker (`blight_pickup_0` .. `blight_pickup_2`)**: 3-frame burst/flicker at 12 fps when a rat or the Lead Rat collects a mote (red spark + ink tick), ~`0.55 m` diameter.
- **Expiry blink (`blight_blink_0` .. `blight_blink_4`)**: 5-frame blink sequence (at 12 fps, looping over the final 5 s of the 40 s lifetime) showing the mote dimming/breaking up before vanishing, matching the 3 mote sizes.

### 2. Rat death burst (`scripts/modes/endless/rat_burst.gd`)
- **Follower rat death burst (`rat_burst_0` .. `rat_burst_4`)**: 4–5 frame burst at 12 fps (`~0.35–0.42 s`), ink with a little plague red, about `1.6x` an Adult rat's length across (`~1.2–1.4 m` world diameter at `size = 1.0`; scaled to `0.72x` for Pups).
- **Lead Rat death burst (`lead_rat_burst_0` .. `lead_rat_burst_4`, or scaled `rat_burst` at `size = 2.2`)**: larger, heavier ink-and-red burst (`~2.6–3.0 m` world diameter) for the Lead Rat's own death; Lead Rat death flow is otherwise unchanged.
