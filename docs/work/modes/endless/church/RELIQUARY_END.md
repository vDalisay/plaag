# The Reliquary — Sealed End Boss (Town)

Handover for the `reliquary` lane (Decisions 14 and 15 of `docs/plan/contrast-and-pressure.md`, modelled on `church/archangel.gd` and `church/shield.gd`).

> **Note on verification:** This lane had no shell, so Godot was not launched here. All scripts were checked manually against GDScript 4.6 static typing and the surrounding Church/Ward/Probe contracts. Opus should run the exact commands under **Verification & probe commands** below, tune numbers from the bot runs, and commit.

---

## 1. What is done

- **Sealed encounter:** `scripts/modes/endless/church/reliquary_sealed.gd` implements the Reliquary as a sealed, two-Ward end boss built from the open-street Reliquary's kit (`reliquary.gd`) and the Archangel's sealed arena, lull, boss-bar layers, Colony shield, probe telemetry, and dev bot (`archangel.gd`, `shield.gd`).
- **Flag-only spawn (not wired to the town clock):** registered under `"reliquary_end"` in `church/schedule.gd`'s `KINDS` without adding it to `ORDER`, `TITLES`, or `HOURS`. Spawned only via `--church=reliquary_end`. The open-street Reliquary (`reliquary.gd`) and the Archangel (`archangel.gd`) are untouched.
- **Big boss bar (2 layers):** `bosses/ward.gd` gives `"reliquary_end"` a single Ward threshold `[50.0]` (2 bar layers), ranks it beside `"archangel"` for primary big-bar priority, reuses the `"reliquary"` bar emblem, and queries `bar_warded()` / `bar_caption()` so the bar shows the live Ward objective (`Bearers  n/4`, `Pilgrims  n/32`, `Candles  n/5`) and opens cleanly while exhausted.
- **Probe & bot support:** `probe.gd` records `ENDLESS_SAMPLE["reliquary_end"]`, supports `--church-bot` (and `--church-naive`), and finishes cleanly 3.5 s after the shrine falls so `--limit=300` probes do not idle out the clock.
- **Automated flow checks:** `check_reliquary_end()` in `scripts/modes/endless/check_flow.gd`, awaited immediately after `check_conveniences()`.

---

## 2. How each Ward plays

### Arrival & Seal
- Enters for `ENTER_TIME` (2.0 s) while waiting for any modal page/announcement, then snaps its ring around the square (`RING_MIN = 17.0` to `RING_MAX = 24.0` m, scaled to `0.42` of camera size).
- **Seal kit:** 24 escort figures (`RING_ESCORT = 24`, alternating `candle` and `censer` poses in the enemy ink) ring the perimeter alongside the `endless_ring` shader border and `ENEMY_RIM` ink mark. The Lead Rat is held inside `ring_r - 1.2` m; non-lull Crowd is cleared and kept outside.
- Stops the Vigilance clock (`director.set_pace(0.01)`) and pauses Crowd/Pressure/Volleys/Trebuchets/Exterminators while sealed.
- **Reach rule:** every blow (`arms3`, `arms5`, `ray`, `flare`) is clamped to `ring_r` and `_hits()` rejects any point past `ring_r + 0.5` m, so nothing extends off-screen.
- **Colony shield:** `_burn()` resolves Lead Rat hits through `Shield.strike_lead()` before `colony.sear_followers()`, so packed followers absorb hits (spending `SHIELD_COST` rats) and bare hits wound the Lead Rat directly.

### Ward I — *the Procession* (bar layer 1: 0% → 50%)
- **Movement & patterns:** Carried in an orbit (`WARD1_ORBIT_FRAC = 0.34` of `ring_r`) by 4 bearers (`BEARERS` pole offsets). Every `WARD1_WALK_TIME` (2.8 s) it halts, swings its doors open (`WARD1_WARN = 1.9` s), and sweeps **3 arms of light** (`WARD1_ARMS = 3`, `WARD1_ARM_HALF = 0.34` rad) out to the seal edge for `WARD1_BLAZE = 5.2` s. Each fallen bearer speeds the arm turn by `WARD1_TURN_STEP = 0.05` rad/s and tilts the shrine. Meanwhile, the seal's escort candles cast **3 inward rays** (`RAY_COUNT = 3`, `RAY_HALF = 0.85` m) across the ring every `RAY_COOLDOWN = 5.8` s.
- **Task:** Bite the **4 bearers** (`BEARER_CAP = 14.0`, `BEARER_HALF = 35.0`, `BEARER_CLEANSE = 2.0`). Each bearer down drains `WARD1_BEARER_SHARE = 8.0`% of the boss bar (32% total).
- **Exhausted window:** When the 4th bearer falls, the shrine topples on its side (`WARD1_EXHAUSTED`), hushes its arms, and opens `heart` in `"townsfolk"` / `"raid_quarry"` so the Colony can bite the remaining 18% to reach 50% (`RELIQUARY_END_PACE = 1.4`, doubled to `2.8`%/s while exhausted). If the player stalls past `WARD1_EXHAUSTED_TIME = 14.0` s, the shrine stays open while the seal candles resume gentle ray pressure (`WARD1_IDLE_RAY_GAP = 4.5` s).

### Lull (~10 s, at 50%)
- Hitting 50% triggers `ward.begin(1)` → `_begin_lull()`. The shrine hushes, closes `heart`, releases a ring pulse, glides to `ring_at`, and sends **2 bands of 16 fleeing pilgrims** (`LULL_PILGRIMS_EACH = 16`, 32 total) across the ring from opposite edges as food for `LULL_TIME = 10.0` s.
- When the lull ends, `raid.lift()` transitions into Ward II.

### Ward II — *the Relic bared* (bar layer 2: 50% → 100%)
- **Setup & patterns:** Set down at `ring_at`, the saint's bones rise and burn (`WARD2_INTRO = 1.4` s). It opens **5 arms of light** (`WARD2_ARMS = 5`, starting `WARD2_ARM_HALF = 0.28` rad) reaching `ring_r`. Each `WARD2_BLAZE_TIME = 7.0` s cycle turns one way for the first half (3.5 s), then **reverses** for the second half (3.5 s), followed by `WARD2_REST = 1.8` s. Simultaneously, up to `CANDLE_FLARE_COUNT = 2` of the nearest lit ring candles flare around themselves (`CANDLE_FLARE_R = 3.8` m) every `CANDLE_FLARE_EVERY = 4.8` s.
- **Task:** Snuff the **5 candles** (`CANDLE_COUNT = 5`) held by the escort in the ring (`CANDLE_RING_FRAC = 0.68` of `ring_r`, `CANDLE_CAP = 13.0`, `CANDLE_HALF = 40.0`, `CANDLE_CLEANSE = 2.0`, each ringed by a `Light.RING` marker).
- **Narrowing & Fall:** Each snuffed candle shaves `WARD2_ARM_NARROW = 0.044` rad off `arm_half` (down to `WARD2_ARM_MIN = 0.08` rad, immediately updating any live arms patch) and drains an equal share of the remaining bar (50% → 60% → 70% → 80% → 90%). With the **5th candle**, the shrine hushes, hits 100%, goes dark, topples in `DIE`, drops the seal (`_drop_ring()`), and restores the town clock.

---

## 3. Decisions made

1. **Copied small seal/lull/bot helpers instead of editing `archangel.gd`:** Since this lane has no shell to re-run Archangel checks, `archangel.gd` was left byte-for-byte untouched to guarantee zero regression risk. Shared seal/lull/bot helpers can be extracted once Step 8 lands.
2. **Reused `"archangel_seal"` and `"archangel"` groups while sealed:** `crowd.gd`, `pressure.gd`, `vigilance_director.gd`, `volleys.gd`, `siege_engine.gd`, and `round.gd` only check `has_group("archangel_seal")` / `has_group("archangel")` to pause town pressure during a sealed end-boss fight. Joining those groups (plus `"reliquary_end"`) in `_seal()` and leaving all three in `_drop_ring()` pauses every town system cleanly without touching `round.gd` (active in the parallel `evolutions` lane) or other files outside our scope. Rename to a shared `"end_boss_seal"` group in Step 8.
3. **Escort ring sized to `RING_ESCORT = 24`:** `Works.SLOTS` defaults to 12 MultiMesh slots per pose key (`candle0..3`, `censer0..3`). Alternating 12 candle + 12 censer figures staggered across 4 frames (`(f_step + k) % 4`) uses at most 3 slots per pose, leaving 9 slots per `candle%d` pose for Ward II's 5 ring candles (staggered across 4 frames, max +2 → 5/12 total).
4. **Boss bar progression split:** Ward I gives 4 × 8% = 32% from the bearers plus 18% bitten directly on the fallen shrine while exhausted (rewarding biting the exposed shrine without letting bearers stall the bar). Ward II mirrors the Archangel's Last Light: each of the 5 candles removes 10% directly so the last candle extinguishes and fells the shrine immediately as specified in Decision 15.
5. **Early probe finish:** Added a small guard in `probe.gd` so `--endless-probe --church=reliquary_end ... --limit=300` ends cleanly 3.5 s after `reliquary_end.fell >= 0` (matching how the Archangel ends on its victory/death trigger) instead of idling to 300 s.

---

## 4. Numbers measured & tuning targets

- **Measured in this lane:** None (no shell).
- **Target fight duration (~120 s against a 250-rat Colony):**
  - Arrival & seal: ~2 s
  - Ward I (4 bearers @ ~10–12 s each + exhausted shrine 18% @ ~7–8 s): ~50–55 s
  - Lull (pilgrims): 10 s
  - Ward II (5 candles @ ~10–12 s each + 1.4 s intro): ~55–60 s
  - Total: **~115–125 s**.
- **All tuning constants** sit at the top of `scripts/modes/endless/church/reliquary_sealed.gd` (lines 21–109). Main levers for Opus's bot-run pass:
  - Fight too fast/slow in Ward I: `BEARER_CAP` (14.0), `BEARER_HALF` (35.0), `RELIQUARY_END_PACE` (1.4 in `ward.gd`).
  - Fight too fast/slow in Ward II: `CANDLE_CAP` (13.0), `CANDLE_HALF` (40.0), `CANDLE_FLARE_EVERY` (4.8).
  - 60-rat Colony surviving or 250-rat Colony dying: `WOUND` (`0.30–0.36`), `CEILING` (`0.08–0.16`), `WARD1_ARM_HALF` (0.34), `WARD2_ARM_HALF` (0.28) / `WARD2_ARM_NARROW` (0.044).

---

## 5. Verification & probe commands for Opus

Run from the worktree root (`C:\Users\Home\Documents\plaag-reliq`), one Godot run at a time:

### A. Quick checks (sanity)
```powershell
./tests/run_tests.ps1
```
**Expect:** All existing quick checks pass (0 failed).

### B. Endless flow checks on seeds 43 and 57
```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -Arguments @('--endless-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -Arguments @('--endless-check', '--seed=57')
```
**Expect:** `ENDLESS_FLOW ... failed=0` on both seeds, including all 9 checks in `check_reliquary_end()`:
1. `Reliquary end: it comes`
2. `Reliquary end: its ring seals the square, stops the clock and shows 2 bar layers (layers=2)`
3. `Reliquary end: the seal holds the Lead Rat in`
4. `Reliquary end: packed Colony shields Lead Rat` (`hp=100.00`, 4 rats spent, `shield_blows += 1`)
5. `Reliquary end: bare Lead Rat takes wound` (`hp` drops, `rats` unchanged, `wounds_through` rises)
6. `Reliquary end: biting the four bearers ends Ward I and it stands exhausted` (`bitten=4`, `heart` in `"townsfolk"`)
7. `Reliquary end: the lull brings its pilgrims across the ring`
8. `Reliquary end: snuffing a candle narrows the arms` (`0.280 -> 0.236`)
9. `Reliquary end: the last candle ends Ward II and it falls` (`snuffed=5`, `over=true`, seal dropped, clock resumed)

### C. Bot runs — good Colony (`--church-start=250`, should WIN in ~2 min)
```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-probe', '--seed=43', '--church=reliquary_end', '--church-start=250', '--church-bot', '--limit=300')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-probe', '--seed=57', '--church=reliquary_end', '--church-start=250', '--church-bot', '--limit=300')
```
**Expect in `ENDLESS_SAMPLE["reliquary_end"]`:**
- `sealed >= 0.0`, `fell >= 0.0`, `fight` roughly `95–145` s (target ~120 s).
- `wards`: two entries `[1, t0, t1]` and `[2, t2, t3]` with all end times `> 0`.
- `lull`: `sent >= 32`, `eaten > 0`, `to - from ≈ 10.0`.
- `bearers_bitten == 4`, `candles_snuffed == 5`.
- `colony_at_seal ≈ 250`, `colony_at_fall > 0`, `shield_blows >= 0` (any hit taken while packed spends `SHIELD_COST` rats rather than Lead Rat health).
- `reason == ""` (censored early-finish after the fall, Lead Rat alive).

### D. Bot runs — thin Colony (`--church-start=60`, should LOSE)
```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-probe', '--seed=43', '--church=reliquary_end', '--church-start=60', '--church-bot', '--limit=300')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-probe', '--seed=57', '--church=reliquary_end', '--church-start=60', '--church-bot', '--limit=300')
```
**Expect in `ENDLESS_SAMPLE["reliquary_end"]`:**
- Lead Rat dies before the shrine falls (`fell == -1.0`, `reason == "lead_died"` or `colony == 0`, `wounds_through > 0`).
- If a 60-rat Colony survives all the way through Ward II, tighten `BEARER_CAP`/`CANDLE_CAP` (slightly longer fight = more blow cycles) or raise `CEILING` (`arms3`, `arms5`, `flare`) and `WOUND`.

### E. Optional film capture (headed review)
`reliquary_sealed.gd` implements `film_key()` (`enter`, `w1-walk`, `w1-blaze-warn`, `w1-blaze-strike`, `w1-shut`, `w1-exhausted`, `lull`, `w2-bared`, `w2-blaze-warn`, `w2-blaze-strike`, `w2-rest`, `fall`), so `--church-film` works out of the box alongside `--church=reliquary_end --church-start=250 --church-bot`.

---

## 6. What is not done

- **No Godot execution, tuning pass, or film review** (blocked by no-shell lane constraint).
- **Not wired to the town clock:** Town keeps today's Church foes (`reliquary`, `inquisitor`, `bell`) and the Archangel at 15:00 until Step 8 (Areas).
- **No Town Area victory / Walk-on page:** When `reliquary_end` falls today it behaves like a Church encounter fall (motes + rare trophy) rather than triggering an Area-clear page; Area transitions belong to Step 8.
- **No shared helper refactor of `archangel.gd`:** Deliberately deferred so `archangel.gd` stayed untouched.
- **Stand-in art only:** All new visual states use existing Reliquary/Church poses (see **Art needed** below).

---

## 7. Hooks in files outside `reliquary_sealed.gd`

| File | Hook |
| --- | --- |
| `scripts/modes/endless/church/schedule.gd` | Added `"reliquary_end"` to `KINDS`; handled it in `holds_page()`, `_held()` (exempt from Hourglass), `unseen()` (reuses `"reliquary"` stamp), and `spawn()` (allows `KINDS.has(kind)` outside `ORDER`; reuses `"reliquary"` plate & `"The Reliquary"` title). |
| `scripts/modes/endless/bosses/ward.gd` | Added `RELIQUARY_END_THRESHOLDS = [50.0]`, `RELIQUARY_END_PACE = 1.4`, `RELIQUARY_END_RESISTANCE = 2.2`; treated `"reliquary_end"` as a sealed End boss in `collect_bars()`, `setup()`, `start_at()`, `begin()`, `bait()`, and `tick()`; added `bar_warded()` / `bar_caption()` overrides in `collect_bars()`. |
| `scripts/modes/endless/bosses/boss_titles.gd` | Added `"reliquary_end": "The Reliquary"` to `TITLES`. |
| `scripts/modes/endless/probe.gd` | Added `reliquary_end_probe` flag, early-finish 3.5 s after `reliquary_end.fell >= 0`, and `"reliquary_end": game.church.get_meta(&"reliquary_end", {})` in `ENDLESS_SAMPLE`. |
| `scripts/modes/endless/check_flow.gd` | Added `ReliquarySealedScript` preload and `check_reliquary_end()`, awaited right after `check_conveniences()`. |

*(No edits were made to `round.gd`, `breeds.gd`, `colony_cut.gd`, `native/`, `data/endless/perks`, `archangel.gd`, or `reliquary.gd`.)*

---

## 8. Art needed

Existing Reliquary reference sizes (from `church/works.gd` and `church/people.gd`):
- **Carried shrine (`shrine0` / `shrine1` / `shrine2` / `shrine_ward` / `shrine_exhausted`):** drawn at scale `BIG = 1.72`, carried at `POLE = 1.98` m off the stones. Casket footprint is ~`3.1 × 2.4 × 3.9` m world (`1.8 × 1.4 × 2.28` m local), gabled roof reaches ~`4.6` m (`2.66` m local), raised arm reaches ~`7.2` m (`4.2` m local), carrying poles span `±1.4` m wide × `9.5` m long. `Works.SLOTS = 2` each.
- **Church escort & bearers (`bear0..3`, `heave0..3`, `candle0..3`, `censer0..3`):** drawn at `SIZE = 1.35` leaned `-0.42` rad → ~`2.4` m tall world (`1.8` m local). `Works.SLOTS` default `12`.

Drawings needed for Opus's art pass (in `church/works.gd` / `church/people.gd` / crowd figures):

1. **The saint's bones rising and burning (Ward II)**
   - **Proposed poses:** `shrine_bared0`, `shrine_bared1` (2-frame crackle/burn cycle, `SLOTS = 2`).
   - **Current stand-in:** `shrine2` scaled to `BARE_SCALE = 1.86` at `y = 0.18` + `church.bits.spear` bursts (`_draw_shrine()`).
   - **Size & silhouette:** Set flat on the cobbles (`y = 0.0`, no poles), casket footprint ~`3.2 × 4.0` m world with lid split wide and the saint's charred ribcage/skull/reliquary bones rising out of the open casket in an enemy-ink halo to ~`5.2–5.8` m tall world (slightly taller and starker than carried `shrine2` so the Ward II shift reads instantly from across the ring).

2. **The shrine fallen on its side (Ward I exhausted & death)**
   - **Proposed poses:** `shrine_side` (Ward I exhausted, open to bites) and `shrine_broken` (final collapse at Ward II fall), `SLOTS = 2` each.
   - **Current stand-in:** `shrine_exhausted` rotated `-1.62` rad around Z at `BIG = 1.72`, `y = 0.95` (`_draw_shrine()`).
   - **Size & silhouette:** Lying lengthwise on the stones, ~`3.9` m long × `3.1` m wide × `2.4` m high world, broken carrying poles splayed out and casket doors jarred half-open; `shrine_broken` dark and caved-in with spilled bones.

3. **The doors thrown wide open (Ward I blaze)**
   - **Proposed poses:** `shrine_doors0`, `shrine_doors1` (2-frame blaze, `SLOTS = 2`).
   - **Current stand-in:** `shrine1` (opening/shutting) and `shrine2` (blazing) at `BIG = 1.72` on `POLE = 1.98`.
   - **Size & silhouette:** Same carried footprint as `shrine0` (`3.1 × 4.6 × 3.9` m world at `BIG = 1.72`, on poles at `y = 1.98`), but with the front/side reliquary shutters flung wide outward (`+0.8` m span) and bright relic light pouring out to telegraph the 3-arm opening distinctly from the open-street Reliquary.

4. **The escort holding candles in the ring, and a candle snuffed (Ward II objectives & seal kit)**
   - **Proposed poses:** `ring_candle0..3` (tall altar-candle holder in the ring, `SLOTS = 8`) and `ring_candle_out` (snuffed candle with bent smoking wick & melted wax left behind on the stones, `SLOTS = 8`).
   - **Current stand-in:** `candle0..3` at `CANDLE_SIZE = 1.48` (~`2.65` m tall world) + ground `Light.RING` (`CANDLE_MARK_R = 1.55` m); snuffed candles tumble as `fall_cowl` and puff smoke via `church.bits.toss("puff...")`.
   - **Size & silhouette:** `ring_candle0..3` at `~2.65` m tall world (10% taller than the `2.4` m perimeter escort at `SIZE = 1.35`), holding a thick enemy-ink-haloed processional candle aloft so Ward II's 5 biteable candles read immediately apart from the 24 perimeter seal figures. `ring_candle_out` at `~1.6` m tall (or felled candle-stand ~`1.8` m) with black curl of smoke so snuffed positions remain legible in the ring.

5. **The pilgrims of the lull**
   - **Proposed poses:** `relic_pilgrim0..3` (or a dedicated Crowd band variant if kept in `crowd_figures.gd`), ~`1.8` m tall world matching the existing Crowd `pilgrim` role.
   - **Current stand-in:** Standard Crowd `"pilgrims"` band (`crowd.gd` role `"pilgrim"`, prop `"cross"`).
   - **Size & silhouette:** Same ~`1.8` m height as standard Crowd townsfolk so they read as food at a glance, hunched and fleeing with scallop badges/penitents' staffs/bundles dropped behind a relic procession.

## 9. Reviewed, tuned and filmed by Opus (2026-12-07)

**Checks:** `-Check import` PASS. `--endless-check` seeds 43 and 57: `ENDLESS_FLOW checks=114 failed=0`. Quick suite: `CHECKS_QUICK checks=97 failures=0`.

**Tuning** by bot runs (`--church=reliquary_end --church-bot --limit=300`, one run each):
- First round: a 250-rat Colony won seed 57 in 2:05 but was ground to nothing on seed 43; Ward I alone burned half of it in 30 s. Every 60-rat Colony lost.
- Changes:
  - each blow takes a smaller share of the Colony: `CEILING` arms3 0.14 to 0.09, arms5 0.16 to 0.07, ray 0.08 to 0.05, flare 0.12 to 0.05, rest 0.12 to 0.08;
  - Ward II's candles flare one at a time every 6 s (were two every 4.8 s), since the flares burned the swarm exactly where it bites the candles;
  - bare wounds cut deeper (`WOUND` about 0.45 of max health, were about 0.34), so a small Colony is punished while a packed swarm is unharmed.
- Final results:

  | Colony | Seed 43 | Seed 57 | Seed 71 |
  |---|---|---|---|
  | 250 | won, 2:38, 49 rats left | won, 1:51, 118 left | won, 2:14, 89 left |
  | 60 | lost | won, 2:17, 44 left | won, 3:30, 4 left |

- A small Colony that dodges almost every blow (the bot took two hits) can still win the town's end boss slowly. Left as is because it is the road's first and easiest end boss; the playtest decides.

**The view.** At 250 rats the camera shows about 30 m of ground and the seal is 34 m across, so the shrine slid under the boss bar whenever the swarm went for a candle. Now, while the seal holds, the view frames the whole ring: `follow_camera.gd` has `hold_at`/`hold` (lean the focus toward a point) beside `least_view`, and `reliquary_sealed.gd _frame_ring()` holds it on the ring with `VIEW_ROOM` 1.16 and lets go when the seal falls. The Archangel does not use it; its patterns run off the screen by design. The other sealed end bosses should use it.

**Films** (films/reliquary_end/, 3440x1440, seed 57, 250 rats, bot): every Ward, the lull and the fall; `sheet.jpg` holds them together. The arms and rays end at the seal, and the escort's candles read as the Ward II targets. The view still eases out during the first seconds of Ward I, so its first blaze is cut at the top.
