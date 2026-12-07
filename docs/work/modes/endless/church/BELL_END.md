# The Bell of Saint Roch — Sealed End Boss & Shared Sealed-Fight Base

Handover for the `bell` lane (Decisions 14 and 15 of `docs/plan/contrast-and-pressure.md`):
- **Part A:** shared sealed end-boss base extracted from `reliquary_sealed.gd` into `scripts/modes/endless/church/sealed_fight.gd`, with `reliquary_sealed.gd` refactored onto it at exact behavioral and RNG parity.
- **Part B:** the Bell of Saint Roch (`scripts/modes/endless/church/bell_sealed.gd`) built on `sealed_fight.gd` as the Harbour's two-Ward sealed end boss, spawned by flag only (`--church=bell_end`).

> **Note on verification:** This lane had no shell, so Godot was not launched here. All scripts were checked manually against GDScript 4.6 static typing, slot caps, and surrounding Church/Ward/Probe contracts. Opus should run the exact commands under **Verification & probe commands** below, tune numbers from the bot runs, and commit.

---

## 1. Part A — Shared sealed-fight base (`sealed_fight.gd`)

### What moved out of `reliquary_sealed.gd` into `scripts/modes/endless/church/sealed_fight.gd`
`sealed_fight.gd` extends `church/encounter.gd` and owns everything common to sealed Area end-boss fights:
- **The seal:** `_ring_aim()`, `_hold_enter()`, `_seal()`, `_hold_ring()`, `_drop_ring()`, `_process()` (`endless_ring` global shader parameter + `ENEMY_RIM` enemy-ink ring), `_exit_tree()`, and shared seal constants (`RING_MIN`, `RING_MAX`, `RING_CAM_FRAC`, `RING_DROP_TIME`).
- **The framing view:** `_frame_ring()`, `_let_view_go()`, `VIEW_ROOM` (`1.16`), `VIEW_EASE` (`1.2`), driving `follow_camera.gd`'s `hold` / `hold_at` / `least_view` while sealed and releasing when the seal falls or the node exits.
- **The Colony shield & attrition:** `_burn()` (routing Lead Rat hits through `church/shield.gd` before `colony.sear_followers()`), `_wound()`, `LEAD_HIT_REST`, and shield telemetry updates (`lead_hits`, `shield_blows`, `shield_rats`, `wounds_through`).
- **The lull's fleeing band:** `_start_lull()`, `_send_pilgrims()`, `_pilgrim_ways()`, `_to_ring_edge()`, `_step_lull()`, and shared lull constants (`LULL_TIME`, `PILGRIMS_FROM`, `PILGRIMS_PASS`, `PILGRIMS_RUN`, `PILGRIMS_SLOW`, `PILGRIMS_AMONG`).
- **Blow stepping:** `Blow` inner class (extended with `r`, `r_from`, `r_to`, `speed`, `thick`, `inward`, `gaps` for moving ring tolls), `_new_blow()`, `_step_blows()`, `_step_blow()`, `_end_blow()`, `_zone_round_lead()`, `_zone_round()`, `burns()`, `hush()`.
- **Dev bot (`--church-bot` / `--church-naive`):** `bait()`, `_lull_bait()`, `_candidates()`, `_threatened()`, `_flock_hit()`, `_colony_sample()`, `_colony_middle()`, `_hold_surge()`, `COLONY_PACE`, `BOT_SEES`.
- **Probe telemetry & helpers:** `_init_sealed_rec()`, `_record_fall()`, `_now()`, `_dir()`, `_lead_angle()`, `_inside_ring()`, `_set_heart_open()`, `raid_meter()`, `raid_resume()`, and `draw()` dispatching to `_draw_ring_kit()` + `_draw_boss()`.

### Hooks subclasses override
| Area | Hook | Default / Purpose |
| --- | --- | --- |
| Seal | `_seal_group() -> String` | Own group added alongside `"archangel_seal"` / `"archangel"` (e.g. `"reliquary_end"`, `"bell_end"`). |
| Seal | `_on_seal_place()`, `_on_seal_burst()`, `_build_ring_kit()`, `_on_sealed()` | Place boss on seal snap, spawn seal burst bits, populate `ring_kit`, set Ward I initial state. |
| Blows | `_hits(b, p, ahead := 0.0) -> bool` | Subclass blow shapes (with seal-edge clamp). |
| Blows | `_wound_share(b) -> float`, `_ceiling_share(b) -> float` | Per-pattern bare-wound share of `max_health` and Colony attrition ceiling. |
| Blows | `_on_blow_strike(b)`, `_on_blow_live(b, delta, into)`, `_blow_sear_gap(b)`, `_blow_finished(b, into)`, `_on_blow_end(b)`, `_on_hush()` | Strike visuals/shake, live motion (arm spin/reverse, expanding/contracting ring radius), sear cadence, completion, cleanup. |
| Lull | `_lull_band_kind() -> String`, `_lull_band_each() -> int` | Band kind (`"pilgrims"` / `"flagellants"`) and heads per band (2 bands sent). |
| Bot | `_bait_goal(here) -> Vector3`, `_extra_candidates(out, here, goal)`, `_threatened_ahead(b, soon) -> float` | State-specific target (`Vector3.INF` to stand put), pattern-aware dodge candidates (dark wedges / ring gaps), lookahead horizon. |
| Drawing | `_draw_ring_kit()`, `_draw_boss()` | Boss's own seal kit on the ring and the boss figure/souls. |

### Anything in the Reliquary that changed
- **Gameplay & RNG:** **Nothing.** `scripts/modes/endless/church/reliquary_sealed.gd` keeps all of its tuned constants (including Opus's section 9 tuning in `RELIQUARY_END.md`), state machine, blow shapes, timing, order of operations, and `dice` draws unchanged.
- **Type reference in `check_flow.gd`:** `check_reliquary_end()` now constructs `test_blow` via `SealedFightScript.Blow.new()` (where `class Blow` now lives).
- **`church/archangel.gd` and `church/reliquary.gd`:** untouched.

---

## 2. Part B — The Bell of Saint Roch (`bell_sealed.gd`)

Built on `church/sealed_fight.gd` from the open-street Bell (`church/bell.gd`, untouched), registered behind `--church=bell_end` only (not wired to any Area clock).

### Arrival & Seal
- Enters for `ENTER_TIME` (`2.0` s), holding for any modal page/announcement, then snaps its ring around the square (`RING_MIN = 17.0` to `RING_MAX = 24.0` m) and frames the whole ring in the camera (`_frame_ring()`).
- **Seal kit:** `RING_PENITENTS = 24` penitents (`pull0..3`, 6 per pose slot) stand round `ring_r + 0.55` facing inward, chained hand to hand with `RING_CHAIN_LINKS = 3` `"link"` meshes per span (`24 × 3 = 72 <= 90` slots in `Works.SLOTS["link"]`) alongside the `endless_ring` shader border and `ENEMY_RIM` enemy-ink line.
- **Reach rule:** every outward ring stops at `ring_r`, every inward ring starts at `ring_r` and stops at `TOLL_START_R` (`1.5` m), and `_hits()` rejects any point past `ring_r + 0.5` m from `ring_at`.
- **Colony shield & big boss bar:** all ring hits resolve through `Shield.strike_lead()` before `colony.sear_followers()`; `ward.gd` splits the big boss bar into 2 layers at `[50.0]` (`BELL_END_PACE = 1.2`, `BELL_END_RESISTANCE = 2.4`), reusing the `"bell_roch"` emblem and `"The Bell of Saint Roch"` title.

### Ward I — *the Toll* (bar layer 1: 0% → 50%)
- **Crew:** 1 initial `ringer` on the rope + 4 pulling team penitents (`TEAM`, `WARD1_CREW = 5` total). Each crew member bitten drains `WARD1_CREW_SHARE = 6.5`% (`32.5`% total).
- **Loop:** The team drags the cart in a tight orbit near the middle of the square (`WARD1_ORBIT_FRAC = 0.10`, `WARD1_ROLL_TIME = 2.6` s) so every toll sweeps the whole ring with no safe corner. The ringer winds up (`WARD1_WIND_TIME = 1.9` s), showing a full-ring gap preview (`WARD1_GAPS = 3`, `WARD1_GAP_HALF = 0.40` rad, with at least one gap guaranteed reachable inside the seal), then tolls an outward ring (`toll_out`, `TOLL_SPEED = 10.5` m/s, `TOLL_THICK = 0.95` m) out to `ring_r`. Every 2nd toll adds a counter-gap echo (`toll_echo`, `WARD1_ECHO_WARN = 1.85` s) shifted by `PI / 3`.
- **Vulnerability & climbing:** Right after each toll, the ringer hangs low on the rope for `WARD1_HANG_TIME` (`4.0` s), ringed by a ground marker and open to be bitten (`RINGER_CAP = 18.0`, `RINGER_HALF = 34.0`). The pulling team on the ground can also be bitten (`PULL_CAP = 11.0`, `PULL_HALF = 44.0`). Whenever the ringer falls, the nearest living puller climbs up (`WARD1_CLIMB_TIME = 1.4` s) to take the rope.
- **Exhausted window:** When all 5 crew are down (`_crew_alive() <= 0`), Ward I ends into `WARD1_EXHAUSTED`: the bell hushes, `heart` opens in `"townsfolk"` / `"raid_quarry"`, and the Colony bites the remaining `17.5`% off the exhausted Bell to reach 50% (doubled pace while exhausted; if stalled past `WARD1_EXHAUSTED_TIME = 14.0` s, the Bell remains open while ringing a gentle single toll every `5.2` s).

### Lull (~10 s, at 50%)
- Hitting 50% triggers `ward.begin(1)` → `_begin_lull()`. The cart rolls smoothly to `ring_at`, releases a ring pulse, and sends **2 bands of 16 fleeing penitents** (`"flagellants"` band kind, `LULL_PENITENTS_EACH = 16`, 32 total) across the ring as food for `LULL_TIME = 10.0` s.
- Boss bar caption: `Penitents  n/32`. When the lull ends, `raid.lift()` starts Ward II.

### Ward II — *rung backward* (bar layer 2: 50% → 100%)
- **The crack:** Parked at `ring_at`, the bell cracks (`cracked = true`, burst of shards and spears, `WARD2_INTRO = 1.6` s).
- **Seal penitents take the rope one by one:** `WARD2_PENITENTS = 5` penitents detach one by one from the perimeter chain (vacating their slot in `ring_kit` so a visible gap opens in the seal's chain!) and sprint to the cart (`PENITENT_RUN = 8.5` m/s, marked with a `Light.RING`). Once at the cart (`penitent_at_cart = true`), they take the rope and open in `"townsfolk"` / `"raid_quarry"` (`PENITENT_CAP = 13.0`, `PENITENT_HALF = 40.0`, `PENITENT_CLEANSE = 1.8`) to be bitten down at the cart.
- **Two-way rings:** Each cycle casts an **outward** toll (`toll_out`, `WARD2_WARN = 1.95` s, `WARD2_OUT_SPEED = 10.2` m/s, `WARD2_GAP_HALF = 0.38` rad) from the cart, followed `WARD2_IN_DELAY = 1.25` s later by an **inward** toll (`toll_in`, `WARD2_IN_WARN = 2.0` s, `WARD2_IN_SPEED = 9.8` m/s, `WARD2_IN_GAP_HALF = 0.38` rad) warned along the seal's outer rim and closing in from `ring_r` to `1.5` m. Inward gaps are shifted by `WARD2_GAP_SHIFT` (`PI / 3 ± 0.14` rad) relative to the outward gaps, so the rings cross in opposite directions and the swarm moves from gap to gap. Rest between cycles tightens from `2.4` s down to `1.6` s as penitents fall.
- **Fall:** Each penitent down drains an equal share of the remaining bar (`50% → 60% → 70% → 80% → 90% → 100%`). With the 5th penitent down, the bell hushes, hits 100%, breaks from its beam, rolls to a final clang inside the square (`DYING = 5.2` s), drops the seal (`_drop_ring()`), and restores the town clock.

### Probe rec & dev bot
- **Probe rec** (`ENDLESS_SAMPLE["bell_end"]` / `church.get_meta(&"bell_end")`): `came`, `sealed`, `fell`, `fight`, `wards`, `lull`, `team_bitten`, `penitents_bitten`, `lead_hits`, `shield_blows`, `shield_rats`, `wounds_through`, `colony_at_seal`, `colony_at_fall`, `taken`, `costs` (`toll_out`, `toll_echo`, `toll_in`), `naive`.
- **Bot (`--church-bot`):** targets pullers while rolling/winding, dives on the hanging ringer in `WARD1_HANG`, bites the exhausted cart in `WARD1_EXHAUSTED`, feasts on lull penitents in `LULL`, and fights at the cart in Ward II. Uses fixed arrival-horizon lookahead (`RING_BOT_AHEAD = 1.85` s) and gap-center candidate points (`_extra_candidates`) so it threads overlapping outward and inward rings in arrival order. `--church-naive` walks straight to the goal through every ring.

---

## 3. Decisions made

1. **Dedicated `heart` Soul for the Bell's boss bar:** Like `reliquary_sealed.gd`, `bell_sealed.gd` uses a persistent `heart` Soul (`role = "bell"`) for `ward.gd`'s bar meter, opened only during `WARD1_EXHAUSTED`. This keeps the 2-layer boss bar stable across all Ward I ringer handoffs and Ward II seal-penitent swaps.
2. **Perimeter chain stays within existing MultiMesh slot budgets:** `RING_PENITENTS = 24` (`pull0..3`, max 6/12 slots per pose) with `RING_CHAIN_LINKS = 3` (`72/90` `"link"` slots) avoids exhausting `Works.SLOTS["rope"]` (24 slots, needed by the cart's 4 pulling ropes + 1 bell rope) and leaves headroom for the 4 pullers and incoming Ward II penitents.
3. **Lull uses existing `"flagellants"` band kind:** `crowd.gd` already defines `"flagellants"` (passive, white-robed `flagellant` figures in `crowd_figures.gd`, 112 live slots), giving the Bell's lull distinct fleeing penitents with zero new art or `crowd.gd` edits.
4. **Inward toll preview along the seal rim:** When `toll_out` and `toll_in` overlap in Ward II, `toll_out` warns over `[1.5, ring_r - 4.0]` while `toll_in` warns as an outer band `[ring_r - 3.8, ring_r]` with its gaps cut out, so both directions and gap positions stay readable at the same time.
5. **Fixed arrival-order lookahead for the Bell's bot (`RING_BOT_AHEAD = 1.85` s):** Using a fixed time horizon from `now` instead of `until + constant` prevents a warning inward ring (3+ s away from the cart) from penalizing the safe gap of a live outward ring arriving in 0.5 s.
6. **Generalized `probe.gd` early-finish:** Replaced `reliquary_end_probe` with `sealed_end_probe` so both `--church=reliquary_end` and `--church=bell_end` finish cleanly 3.5 s after the boss falls instead of idling to `--limit=300`.

---

## 4. Numbers measured & tuning targets

- **Measured in this lane:** None (no shell).
- **Target Bell fight duration (~150 s / ~2.5 min against a 250-rat Colony, slightly harder than Reliquary):**
  - Arrival & seal: ~2 s
  - Ward I (5 crew @ ~11 s each + exhausted Bell 17.5% @ ~8 s): ~63 s
  - Lull (32 penitents): 10 s
  - Ward II (1.6 s crack + 5 seal penitents × ~14 s including approach): ~72 s
  - Total: **~145–150 s**.
- **Starting damage/attrition constants** (top of `scripts/modes/endless/church/bell_sealed.gd`, stepped slightly up from Reliquary's section 9 tuning):
  - `WOUND`: `toll_out = 0.46`, `toll_echo = 0.46`, `toll_in = 0.50` (shares of Lead Rat `max_health`).
  - `CEILING`: `toll_out = 0.08`, `toll_echo = 0.07`, `toll_in = 0.09`.
- **Main tuning levers for Opus:**
  - Fight length: `RINGER_CAP` (18.0), `PULL_CAP` (11.0), `PENITENT_CAP` (13.0), `WARD1_HANG_TIME` (4.0), `WARD2_REST` (2.4), `BELL_END_PACE` (1.2 in `ward.gd`).
  - Lethality / 250 vs 60 separation: `WOUND`, `CEILING`, `WARD1_GAP_HALF` (0.40), `WARD2_GAP_HALF` / `WARD2_IN_GAP_HALF` (0.38), `WARD2_IN_DELAY` (1.25).

---

## 5. Verification & probe commands for Opus

Run from the worktree root (`C:\Users\Home\Documents\plaag-bell`), one Godot run at a time:

### A. Quick checks (sanity)
```powershell
./tests/run_tests.ps1
```
**Expect:** `CHECKS_QUICK ... failures=0`.

### B. Endless flow checks on seeds 43 and 57
```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -Arguments @('--endless-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -Arguments @('--endless-check', '--seed=57')
```
**Expect:** `ENDLESS_FLOW checks=124 failed=0` on both seeds (existing 114 checks including all 9 in `check_reliquary_end()`, plus 10 new checks in `check_bell_end()`):
1. `Bell end: it comes`
2. `Bell end: its ring seals the square, stops the clock and shows 2 bar layers (layers=2)`
3. `Bell end: the seal holds the Lead Rat in`
4. `Bell end: packed Colony shields Lead Rat` (`hp=100.00`, 6 rats spent, `shield_blows += 1`)
5. `Bell end: bare Lead Rat takes wound` (`hp` drops, `rats` unchanged, `wounds_through` rises)
6. `Bell end: tolls run out to the seal and stop there` (`peak ≈ ring_r`, `done=true`, hits inside, safe outside)
7. `Bell end: biting the team ends Ward I and it stands exhausted` (`bitten=5`, `heart` in `"townsfolk"`)
8. `Bell end: the lull brings its penitents across the ring`
9. `Bell end: in Ward II rings run both ways` (`cracked=true`, `out=true`, `in=true`)
10. `Bell end: biting the last penitent ends the fight` (`bitten=5`, `over=true`, seal dropped, clock resumed)

### C. Reliquary parity check (must match RELIQUARY_END.md section 9)
```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-probe', '--seed=43', '--church=reliquary_end', '--church-start=250', '--church-bot', '--limit=300')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-probe', '--seed=57', '--church=reliquary_end', '--church-start=250', '--church-bot', '--limit=300')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-probe', '--seed=71', '--church=reliquary_end', '--church-start=250', '--church-bot', '--limit=300')
```
**Expect** (matching `RELIQUARY_END.md` section 9):
- Seed 43: won, ~2:38 (`fight ≈ 158 s`), ~49 rats left.
- Seed 57: won, ~1:51 (`fight ≈ 111 s`), ~118 rats left.
- Seed 71: won, ~2:14 (`fight ≈ 134 s`), ~89 rats left.

### D. Bell bot runs — good Colony (250 rats, seeds 43, 57, 71)
```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-probe', '--seed=43', '--church=bell_end', '--church-start=250', '--church-bot', '--limit=300')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-probe', '--seed=57', '--church=bell_end', '--church-start=250', '--church-bot', '--limit=300')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-probe', '--seed=71', '--church=bell_end', '--church-start=250', '--church-bot', '--limit=300')
```
**Expect in `ENDLESS_SAMPLE["bell_end"]`:**
- Wins on all three seeds (`fell >= 0.0`, `reason == ""`, Lead Rat alive).
- `fight` roughly `125–175` s (target ~150 s / ~2.5 min, a little longer and tighter than Reliquary).
- `wards`: `[[1, t0, t1], [2, t2, t3]]` all closed; `lull`: `sent >= 32`, `eaten > 0`, `to - from ≈ 10.0`.
- `team_bitten == 5`, `penitents_bitten == 5`.
- `costs` records `toll_out`, `toll_echo`, and `toll_in`.
- `colony_at_seal ≈ 250`, `colony_at_fall > 0` (lower than Reliquary, healthy enough to finish).

### E. Bell bot runs — thin Colony (60 rats, seeds 43, 57, 71)
```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-probe', '--seed=43', '--church=bell_end', '--church-start=60', '--church-bot', '--limit=300')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-probe', '--seed=57', '--church=bell_end', '--church-start=60', '--church-bot', '--limit=300')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-probe', '--seed=71', '--church=bell_end', '--church-start=60', '--church-bot', '--limit=300')
```
**Expect:**
- Harder than the Reliquary: a 60-rat Colony should lose on most or all seeds (`fell == -1.0`, `reason == "lead_rat_died"`, `wounds_through > 0`), or barely scrape by on a near-flawless dodge run.

### F. Optional naive sanity check & film capture
```powershell
# Naive bot (250 rats, walks through every ring) — expect death
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-probe', '--seed=43', '--church=bell_end', '--church-start=250', '--church-bot', '--church-naive', '--limit=300')
```
`bell_sealed.gd` implements `film_key()` (`enter`, `w1-roll`, `w1-toll-warn`, `w1-hang`, `w1-climb`, `w1-exhausted`, `lull`, `w2-cracked`, `w2-summon`, `w2-both-ways`, `w2-rest`, `fall`), so `--church-film` works alongside `--church=bell_end --church-start=250 --church-bot`.

---

## 6. What is not done

- **No Godot execution, tuning pass, or film review** (blocked by no-shell lane constraint).
- **Not wired to the Harbour Area:** `bell_end` spawns by `--church=bell_end` only until Step 8 (Areas) lands.
- **`church/archangel.gd` not refactored onto `sealed_fight.gd`:** left byte-for-byte untouched as instructed.
- **Stand-in art only:** uses existing Bell/Church poses (`bell_split`, `pull0..3`, `ring0..3`, `link`, Crowd `flagellants`); new cuts listed under **Art needed** below.

---

## 7. Hooks in files outside `sealed_fight.gd` / `bell_sealed.gd`

| File | Hook |
| --- | --- |
| `scripts/modes/endless/church/reliquary_sealed.gd` | Refactored to `extends "res://scripts/modes/endless/church/sealed_fight.gd"`, keeping only its own Wards, patterns, constants, and drawing. |
| `scripts/modes/endless/church/schedule.gd` | Added `"bell_end"` to `KINDS`; handled `"bell_end"` in `holds_page()`, `_held()` (exempt from Hourglass), `unseen()` (reuses `"bell_roch"` stamp), and `spawn()` (reuses `"bell"` plate & `"The Bell of Saint Roch"` title). |
| `scripts/modes/endless/bosses/ward.gd` | Added `BELL_END_THRESHOLDS = [50.0]`, `BELL_END_PACE = 1.2`, `BELL_END_RESISTANCE = 2.4`, and `SEALED_ENDS = ["archangel", "reliquary_end", "bell_end"]`; mapped `"bell_end"` to `"bell_roch"` bar emblem in `collect_bars()`. |
| `scripts/modes/endless/bosses/boss_titles.gd` | Added `"bell_end": "The Bell of Saint Roch"` to `TITLES`. |
| `scripts/modes/endless/probe.gd` | Generalized `reliquary_end_probe` → `sealed_end_probe` for early finish after either `"reliquary_end"` or `"bell_end"` falls, and added `"bell_end": game.church.get_meta(&"bell_end", {})` to `ENDLESS_SAMPLE`. |
| `scripts/modes/endless/check_flow.gd` | Preloaded `SealedFightScript` and `BellSealedScript`; updated `check_reliquary_end()` `test_blow` type to `SealedFightScript.Blow`; added `check_bell_end()` awaited right after `check_reliquary_end()`. |

*(No edits were made to `round.gd`, `breeds.gd`, `colony_cut.gd`, `native/`, `data/endless/perks`, `archangel.gd`, `bell.gd`, `reliquary.gd`, or any art/shader file.)*

---

## 8. Art needed

Existing Bell reference sizes (from `church/works.gd`, `church/people.gd`, and `church/bell.gd`):
- **Cart (`cart`, `wheel`):** drawn at `BIG = 1.48`, leaned `-0.62` rad. World bed footprint `~4.7 × 7.4` m (pulling shafts forward to `+6.2` m), beam height `~7.3` m world (`4.95` m local). `Works.SLOTS`: `cart = 2`, `wheel = 8`.
- **Bell (`bell`, `bell_split`):** hung from `Works.BELL_AT = (0.16, 4.62, 0.2)` at `BIG = 1.48`. Mouth diameter `~5.45` m (`3.68` m local), body height `~3.85` m (`2.60` m local; with clapper `~5.0` m), suspended at `y = 6.84` m world. `Works.SLOTS = 2` each.
- **Crew & ringers (`pull0..3`, `ring0..3`, `tired_cone`, `fall_cone`):** drawn at `SIZE = 1.35`, leaned `-0.42` rad (`~2.4` m to shoulder, `~3.7` m to tip of penitent cone hood). `Works.SLOTS` default `12` per pose.
- **Chain link (`link`):** local `0.34 × 0.62` m oval (`Works.SLOTS = 90`).

Drawings needed for Opus's art pass (in `church/works.gd` / `church/people.gd`):

1. **Penitents chained hand to hand on the seal**
   - **Proposed poses:** `seal_penitent0`, `seal_penitent1` (2-frame swaying/bracing cycle, `Works.SLOTS = 28` or 14 each), plus an enemy-ink-trimmed chain link or span (`seal_chain`, `SLOTS = 48`).
   - **Current stand-in:** 24 × `pull0..3` at `SIZE = 1.35` facing inward round `ring_r + 0.55`, linked by 3 × `"link"` at scale `1.75` per span (`_draw_ring_kit()`).
   - **Pose & size:** Standing upright/braced (`~3.7` m tip height at `SIZE = 1.35`, matching existing `pull0..3`), arms outstretched horizontally to left and right with iron manacles and short enemy-ink chain tails at both wrists so adjacent figures lock visually into a continuous human chain around the square, clearly distinct from the hunched forward-leaning cart pullers.

2. **The cracked bell (Ward II, hanging and ringing backward)**
   - **Proposed poses:** `bell_cracked` (hanging on the cart in Ward II, `SLOTS = 2`), distinct from `bell_split` (which lies clapperless on the ground after death).
   - **Current stand-in:** `bell_split` hung at `Works.BELL_AT` at `BIG = 1.48` (`_draw_boss()`).
   - **Pose & size:** Same hung footprint as `bell` (`~5.45` m mouth diameter × `~3.85` m body height at `BIG = 1.48`, still keeping its hanging clapper down to `~5.0` m), but split from lip to shoulder by a jagged bone-and-enemy-ink fracture glowing from within so the Ward II shift reads immediately across the ring.

3. **The ringer hanging on the rope (Ward I vulnerable window)**
   - **Proposed poses:** `ring_hang0`, `ring_hang1` (2-frame dangle/kick cycle, `SLOTS = 2`).
   - **Current stand-in:** `ring2` / `ring3` offset downward by `-0.35` m at `SIZE = 1.35` (`_draw_ringer()`).
   - **Pose & size:** Same figure scale as `ring0..3` (`SIZE = 1.35`, `~3.7` m tip height), suspended off the ground by both hands clutched high on the rope above his tilted cone hood, robes and bare feet dangling low over the cobbles behind the cart so the post-toll bite window reads at a glance without needing a caption.

4. **A penitent taking the rope (Ward II approach & haul)**
   - **Proposed poses:** `penitent_run0..3` (sprinting from the broken perimeter chain to the cart with trailing broken wrist-chains, `SLOTS = 4` each) and `penitent_haul0`, `penitent_haul1` (standing on the stones behind the cart hauling the bell rope with both arms, `SLOTS = 2` each).
   - **Current stand-in:** `pull0..3` while running and `ring1` / `ring2` at `PENITENT_SIZE = 1.48` at the back of the cart (`_draw_seal_penitent()`).
   - **Pose & size:** Drawn at `PENITENT_SIZE = 1.48` (~10% larger than perimeter penitents, `~4.05` m cone tip height) with broken chain links trailing from both cuffs in the enemy ink so the active Ward II target stands out immediately from the seal and the cart.

5. **A penitent bitten down at the cart (Ward II defeat)**
   - **Proposed pose:** `penitent_down` (`SLOTS = 6`).
   - **Current stand-in:** Generic `fall_cone` tumble + `puff0..3` burst (`put()` / `_on_ward2_penitent_down()`).
   - **Pose & size:** Same `PENITENT_SIZE = 1.48` scale, crumpled on the cobbles behind the cart (`~2.4` m long × `~0.9` m high), cone hood bent sideways and broken chain spilled beside the slack bell rope so each bitten penitent reads as torn off the rope.

---

## 9. Opus review (2026-12-07)

**Part A held.** The refactor keeps every function, the order of events and every `dice` draw of the sealed Reliquary. Its bot runs are not deterministic: unchanged horde gave 152 s and 96 s on seeds 43 and 57, against section 9 of RELIQUARY_END.md's 158 s and 111 s. On this branch it won all three seeds at 250 rats in 186, 106 and 122 s, inside that spread, and Ward I ended at the same second as on horde.

**Tuning.** Neon's first numbers made the Bell too easy: 250 rats won in 98-105 s and 60 rats won all three seeds, with 0-2 Lead Rat hits. Note that `*_CAP` is the most a soul's meter rises per second (`gain_cap`), so a lower cap means a longer fight. Changed:
- `WARD1_GAP_HALF` 0.40 -> 0.29, `WARD2_GAP_HALF` and `WARD2_IN_GAP_HALF` 0.38 -> 0.28;
- `RINGER_CAP` 18 -> 12, `PULL_CAP` 11 -> 8, `PENITENT_CAP` 13 -> 9;
- `WARD2_REST` 2.4 -> 2.0, `WARD2_REST_MIN` 1.6 -> 1.3.

Bot runs after tuning (`--church-bot --limit=300`):

| Colony | Seed 43 | Seed 57 | Seed 71 |
|---|---|---|---|
| 250 rats | won, 172.5 s, 11 rats left | won, 134.6 s, 35 left | won, 137.3 s, 34 left |
| 60 rats | lost in Ward I | won, 182.5 s, 4 left | lost in Ward I |

The big Colony wins in about 2:30; it is a little harder than the Reliquary, as asked.

**Framing.** The view only began to widen when the seal closed, and `follow_camera.gd` widens by at most 1.6 m of view height a second, so the ring stood larger than the screen for most of Ward I. Now the base frames the ring from the boss's entrance (`_entering`), and while a point is held the camera eases out at `HOLD_EASE` 2.4 up to `HOLD_OUT` 16 m/s. The refilms (`films/bell_end/`, `films/reliquary_end/`) show the whole ring from Ward I on.

**Checks.** 124 checks, 0 failed on seeds 43 and 57; quick 97. One seed 57 run failed "Archangel announcement and toast fire before 900 s town-time" and passed twice on rerun: a flake, not from this lane.
