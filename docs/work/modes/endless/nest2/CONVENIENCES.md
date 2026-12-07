# Nest Conveniences (Decision 12) — Handover

Branch: `conveniences` (cut from `horde`), worktree `C:\Users\Home\Documents\plaag-conv`.
Implements step 7 of `docs/plan/contrast-and-pressure.md` (Decision 12: cheap first-rank Nest conveniences across build odds, Rage, Head start, and fewer chores).

No shell commands were available in this session (code-only lane), so Godot has not yet been launched on these edits. Every edit was audited by hand for GDScript 4.6 static typing, zero art edits, zero rank-0 regressions, and minimal overlap with the parallel `evolutions` lane (`round.gd` touches hand size and Lock only; Evolution recipe map, `breeds.gd`, `colony_cut.gd`, `native/`, and `data/endless/perks/` are untouched).

---

## 1. What Is Done: The 11 New Upgrades

The Nest now holds **29 upgrades** (18 existing + 11 conveniences), **77 ranks** (53 + 24), and **57,799,250 Bones** total (`57,100,820` existing + `698,430` new). Every new upgrade has a cheap first rank (`240` to `800` Bones) so one decent Run buys it, and every upgrade is strictly neutral at rank 0.

| ID | Chamber | Parent | Name | Line | Ranks (STEP) | `PRICE` | Rank prices | Total | Tree `(x, y)` | Stand-in icon |
|---|---|---|---|---|---|---|---|---|---|---|
| `wide_hand` | `heap` | `reroll` | Wide Hand | Each hand offers another Perk. | 1: `+1 Perk per hand` (`1.0`) | `[600, 1.0]` | 600 | 600 | `(288, 298)` | `i_reroll` |
| `lock` | `heap` | `wide_hand` | Lock | Hold one offered Perk for the next hand. | 1: `Lock 1 Perk` (`1.0`) | `[800, 1.0]` | 800 | 800 | `(322, 488)` | `i_banish` |
| `lean` | `heap` | `lock` | Starting Lean | Favour a chosen Archetype from the start. | 3: `+25% / +50% / +75% lean` (`0.25`) | `[500, 18.0]` | 500 / 9,000 / 160,000 | 169,500 | `(246, 594)` | `i_luck` |
| `start_rats` | `brood` | `might` | Starting Brood | Begin each Run with Adults beside the Lead Rat. | 3: `+2 / +4 / +6 Adults` (`2.0`) | `[240, 15.0]` | 240 / 3,600 / 54,000 | 57,840 | `(-282, 276)` | `i_amount` |
| `first_hand` | `brood` | `might` | Early Hand | The first Perk hand comes sooner. | 3: `-10 s / -20 s / -30 s to first hand` (`10.0`) | `[320, 15.0]` | 320 / 4,800 / 72,000 | 77,120 | `(-90, 308)` | `i_cooldown` |
| `rage_start` | `throne` | `move_speed` | Starting Rage | Start each Run with Rage in the meter. | 3: `25% / 50% / 75% Rage` (`0.25`) | `[320, 15.0]` | 320 / 4,800 / 72,000 | 77,120 | `(-56, 536)` | `i_might` |
| `rage_fill` | `throne` | `rage_start` | Quick Rage | Kills and Bites fill Rage faster. | 3: `+15% / +30% / +45% Rage fill` (`0.15`) | `[400, 18.0]` | 400 / 7,200 / 130,000 | 137,600 | `(-118, 646)` | `i_move_speed` |
| `rage_burn` | `throne` | `rage_start` | Long Rage | Rage burns down slower. | 3: `-12% / -24% / -36% Rage burn` (`0.12`) | `[500, 18.0]` | 500 / 9,000 / 160,000 | 169,500 | `(-12, 652)` | `i_duration` |
| `running_feed` | `larder` | `greed` | Running Feed | The Lead Rat Feeds on a Corpse without stopping. | 1: `Feed while running` (`1.0`) | `[400, 1.0]` | 400 | 400 | `(-374, 488)` | `i_recovery` |
| `fetch` | `larder` | `running_feed` | Gather | Bones and Finds fly to the Lead Rat from afar. | 2: `8 m pull / 16 m pull` (`8.0`) | `[350, 20.0]` | 350 / 7,000 | 7,350 | `(-436, 598)` | `i_magnet` |
| `rage_auto` | `larder` | `running_feed` | Auto-Rage | Rage fires itself when the meter is full. | 1: `Fires when full` (`1.0`) | `[600, 1.0]` | 600 | 600 | `(-338, 606)` | `i_area` |

---

## 2. Where Each Effect Is Read

| Upgrade | Where read | Behaviour at rank 1+ (rank 0 is a no-op) |
|---|---|---|
| `wide_hand` | `scripts/modes/endless/round.gd` (`deal()`) | Adds `+int(Nest.boost("wide_hand"))` to the hand limit (capped at `CARDS = 5`). Movement hands (`rites.offer()`) stay 3 cards. |
| `lock` | `scripts/modes/endless/round.gd` (`locked_perk`, `deal()`, `_offer()`, `_lock()`, `_banish()`, `_chosen()`) and `scripts/modes/endless/picker.gd` (`locked` signal, `lock_btn`, `can_lock`, `locking`, `locked_id`, `_ask_lock()`, `KEY_L`) | On Blight hands, shows a `Lock` action (`L` key / button, placed before `Skip` so `actions.get_child(-1)` remains `skip`). Arming Lock and picking a leaf toggles `locked_perk` without closing the hand and pins the stand-in `"chain"` stamp to its top-right corner. The locked Perk is pushed to the front of the next Blight hand (and protected from Luck replacement) until picked, unlocked, banished, or maxed. Hidden on Landmark / rite / Movement hands. |
| `lean` | `scripts/modes/endless/nest_upgrades.gd` (`ARCHETYPES`, `LEAN_KEY`, `forced_lean`, `chosen_lean()`, `set_lean()`, `cycle_lean()`, `--nest-lean=`), `scripts/modes/endless/lean.gd` (`roll()`), and `scripts/ui/nest/nest.gd` (`lean_pick` control above `Play`) | Places the chosen Archetype at `liked[0]` (evicting `spared` if it was spared, keeping `liked.size() == 2`), doubling its street type (`lean.streets()`) and raising its starting weight to `clampf(LIKED.y + Nest.boost("lean"), LIKED.x, MOST)` (`2.05 / 2.30 / 2.55`). In the Nest, a compact `Lean: <Archetype>` button sits at `Y_LEAN = 552.0` above `Play`, visible and focusable only once `lean` rank 1+ is bought; clicking/accepting cycles `Brood -> Carrion -> Contagion -> Frenzy -> Glutton -> —`. Buying `lean` rank 1 defaults `LEAN_KEY` to `"Brood"`. Under `--nest=lean:1` or `--nest=full` without `--nest-lean=`, `chosen_lean()` also defaults to `"Brood"`; pass `--nest-lean=<Archetype>` to pick another. |
| `rage_start` | `scripts/modes/endless/rage.gd` (`start_fill()`, `setup()`) | Starts the Run with `clampf(tuning.start_fill + Nest.boost("rage_start"), 0.0, 1.0)` in the Rage meter (`0.25 / 0.50 / 0.75`). Does not mutate `data/endless/rage.tres`. |
| `rage_fill` | `scripts/modes/endless/rage.gd` (`fill_mult()`, `_process()`) | Multiplies kill/Bite Rage gain and `fill_cap_per_second` by `1.0 + Nest.boost("rage_fill")` (`1.15x / 1.30x / 1.45x`). |
| `rage_burn` | `scripts/modes/endless/rage.gd` (`burn_mult()`, `_process()`) | Multiplies burn rate by `maxf(0.1, tuning.burn_mult * (1.0 - Nest.boost("rage_burn")))` (`0.88x / 0.76x / 0.64x`). |
| `rage_auto` | `scripts/modes/endless/rage.gd` (`auto_fire_enabled()`, `_process()`) | Fires Rage automatically once `level >= 1.0`. |
| `start_rats` | `scripts/modes/endless/effects.gd` (`apply_nest_start()`, called from `setup()`) | Adds `+2 / +4 / +6` to `colony.start_adults` right after `round.gd` zeros it and before deferred `_colony._spawn_start()` spawns the Colony. |
| `first_hand` | `scripts/modes/endless/effects.gd` (`apply_nest_start()`) | Sets `round_node.next_hand = maxf(5.0, round_node.FIRST_HAND - Nest.boost("first_hand"))` (`35 s / 25 s / 15 s` instead of `45 s`). |
| `running_feed` | `scripts/modes/endless/effects.gd` (`apply_nest_start()`) | Sets `lead.feed_on_touch = true` (reusing `LeadRat._snatch()` in `scripts/game/lead_rat.gd:708-783`). |
| `fetch` | `scripts/modes/endless/finds.gd` (`Find.pulling`, `Find.speed`, `_street_gone()`, `_physics_process()`) and `scripts/game/scrap.gd` (`_process()`) | Pulls Finds within `8 m / 16 m` (after `PULL_SETTLE = 0.25 s`, accelerating from `7 m/s` to `24 m/s`, protected from chunk-unload eviction while flying) and extends street `Scrap` (Bones/crumbs/trinkets) pickup radius by `+8 m / +16 m` at `>= 7 m/s`. |

---

## 3. Decisions & Hooks Outside Nest

- **Chamber placement:** Build odds (`wide_hand`, `lock`, `lean`) in **The Bone Heap** under `reroll`; Head start (`start_rats`, `first_hand`) in **The Brood** under `might`; Rage (`rage_start`, `rage_fill`, `rage_burn`) in **The Throne** under `move_speed`; Fewer chores (`running_feed`, `fetch`, `rage_auto`) in **The Larder** under `greed`. No existing node coordinates or parents were moved, keeping `nest_film.gd` empty/partial shots unchanged.
- **`nest_upgrades.gd` autoload lookup:** Replaced direct `Run.` identifier references with a static `_run()` / `_progress()` helper (`Engine.get_main_loop()` -> `root.get_node_or_null("Run")`). Behaviour in game is identical, and `nest_upgrades.gd` now parses cleanly under autoload-free `godot --script res://tests/run_checks.gd` (allowing `check_nest()` to live directly in the quick suite).
- **Minimal `round.gd` diff:** `start_rats`, `first_hand`, and `running_feed` are applied in `effects.gd` (`apply_nest_start()`); `lean` is read inside `lean.gd` (`roll()`); Rage upgrades are read inside `rage.gd`. `round.gd` only changes hand size (`wide_hand`) and Lock (`locked_perk`).
- **Hooks in files outside Nest:**
  - `scripts/game/scrap.gd`: preloads `nest_upgrades.gd` and adds `Nest.boost("fetch")` to `pickup_radius` (0.0 at rank 0).
  - `scripts/modes/endless/nest_acts.gd`: logs all new convenience fields in `NEST_ACTS` JSON.
  - `scripts/modes/endless/check_flow.gd`: adds `check_conveniences()`, awaited right after `check_archangel()`.
  - `tests/run_checks.gd`: adds `check_nest()`, run in `_run()`.

---

## 4. Verification Commands for Opus

Run inside `C:\Users\Home\Documents\plaag-conv` (serialized, one Godot launch at a time):

### A. Quick suite (Nest ids, tree, tunnels, prices, totals, rank-0 neutrality, `--nest-lean=`)
```powershell
./tests/run_tests.ps1 -Check run_checks
```
**Expected:** `PASS run_checks`, `CHECKS_QUICK ... failures=0` (new `check_nest()` checks 29 upgrades, 77 ranks, `57799250` total Bones, valid acyclic parents, `NODES`/`PATHS` endpoint alignment, cheap first ranks `<= 800`, rank-0 neutrality, and `probe_ranks()` with `--nest-lean=Carrion`).

### B. Endless end-to-end flow check (seeds 43 and 57)
```powershell
./tests/run_tests.ps1 -Check endless -Arguments @("--endless-check", "--seed=43") -TimeoutSeconds 300
./tests/run_tests.ps1 -Check endless -Arguments @("--endless-check", "--seed=57") -TimeoutSeconds 300
```
**Expected:** `PASS endless`, `ENDLESS_FLOW ... failed=0` on both seeds, including all 11 convenience checks in `check_conveniences()` (rank-0 baseline, Wide Hand `3 -> 4`, Lock hidden at rank 0 & rare hands / holds chosen Perk into next Blight hand, Starting Lean favouring chosen Archetype, Starting/Quick/Long/Auto-Rage, Starting Brood `+2` / Early Hand `-10 s` / Running Feed, and Gather pulling a Bone Scrap and a Find from 5 m at rank 1 while leaving them idle at rank 0).

### C. `--nest-acts` comparison (empty vs full Nest)
```powershell
./tests/run_tests.ps1 -Check endless -Arguments @("--endless-probe", "--nest-acts", "--seed=43") -TimeoutSeconds 180
./tests/run_tests.ps1 -Check endless -Arguments @("--endless-probe", "--nest-acts", "--nest=full", "--nest-lean=Carrion", "--seed=43") -TimeoutSeconds 180
```
**Expected `NEST_ACTS` diff:**
- Empty save: `"ranks":0`, `"wide_hand":0`, `"lock":0`, `"lean":""`, `"first_hand_at":45.0`, `"rage_start":0.0`, `"rage_fill":1.0`, `"rage_burn":1.0`, `"rage_auto":false`, `"running_feed":false`, `"fetch":0.0`, `"start_adults":0`, `"move_hand_cards":3`.
- Full Nest (`--nest=full --nest-lean=Carrion`): `"ranks":77`, `"wide_hand":1`, `"lock":1`, `"lean":"Carrion"`, `"first_hand_at":15.0`, `"rage_start":0.75`, `"rage_fill":1.45`, `"rage_burn":0.64`, `"rage_auto":true`, `"running_feed":true`, `"fetch":16.0`, `"start_adults":6`, `"move_hand_cards":3`.

### D. Individual rank-1 probe spot checks
```powershell
./tests/run_tests.ps1 -Check endless -Arguments @("--endless-probe", "--nest-acts", "--nest=wide_hand:1,lock:1,lean:1", "--nest-lean=Frenzy", "--seed=43") -TimeoutSeconds 180
./tests/run_tests.ps1 -Check endless -Arguments @("--endless-probe", "--nest-acts", "--nest=rage_start:1,rage_fill:1,rage_burn:1,rage_auto:1", "--seed=43") -TimeoutSeconds 180
./tests/run_tests.ps1 -Check endless -Arguments @("--endless-probe", "--nest-acts", "--nest=start_rats:1,first_hand:1,running_feed:1,fetch:1", "--seed=43") -TimeoutSeconds 180
```
**Expected:**
- Build odds probe: `wide_hand:1`, `lock:1`, `lean:"Frenzy"`.
- Rage probe: `rage_start:0.25`, `rage_fill:1.15`, `rage_burn:0.88`, `rage_auto:true`.
- Head start & chores probe: `start_adults:2`, `first_hand_at:35.0`, `running_feed:true`, `fetch:8.0`.

### E. Rendered Nest scene check (stand-ins, 29 nodes, Lean control)
Run the existing Nest film (`scripts/ui/nest/nest_film.gd`) to verify all 29 chambers pan/render cleanly, empty/PART views do not show `Lean:` before `lean` is bought, and buying `lean` reveals `Lean: Brood` above `Play`.

---

## 5. Art Needed

`nest_page.gd` automatically switches from `STANDIN_ICONS` to `"i_" + id` as soon as each key is added to `Cuts.ART` in `scripts/ui/nest/nest_cuts.gd`.

### A. 11 Nest Chamber Icons (`scripts/ui/nest/nest_cuts.gd` -> `ART["i_<id>"]`)
Match the existing 18 `i_*` icons generated by `docs/work/modes/endless/nest2/src/nest2.py`:
- **ViewBox:** `[-10, -10, 120, 120]` (`100x100` drawing centred on `(50, 50)`).
- **Drawn size:** `ICON_S = 0.5` -> `60` tree units inside a `NODE_R = 31` chamber (`~105` page units at `ZOOM = 1.8`, `~158 px` at `1080p`), rasterized in all 4 dim states (`0` bought/ink, `1` buyable/bone, `2` grey, `3` locked earth silhouette).
- **Pieces needed:**
  1. `i_wide_hand` (stand-in `i_reroll`): four fanned Perk leaves / tallies held together.
  2. `i_lock` (stand-in `i_banish`): a Perk leaf pinned by a heavy iron padlock or chain clasp.
  3. `i_lean` (stand-in `i_luck`): a tipped balance / compass needle / rat paw pointing one way.
  4. `i_start_rats` (stand-in `i_amount`): a small cluster of standing Adult rats ready to run.
  5. `i_first_hand` (stand-in `i_cooldown`): an hourglass or early bell with a Perk leaf rising.
  6. `i_rage_start` (stand-in `i_might`): a half-full Rage vessel / flaring rat jaw with red spark (`r` role).
  7. `i_rage_fill` (stand-in `i_move_speed`): roaring fangs / blood drops pouring fast into the Rage mark.
  8. `i_rage_burn` (stand-in `i_duration`): a long slow-burning torch or ember tail holding red fire.
  9. `i_running_feed` (stand-in `i_recovery`): a sprinting rat snapping a Corpse/morsel in stride.
  10. `i_fetch` (stand-in `i_magnet`): Bones and a Find curving inward toward a rat silhouette.
  11. `i_rage_auto` (stand-in `i_area`): a full Rage mark bursting outward on its own without a hand/key.

### B. Nest Ground Re-cut (`docs/work/modes/endless/nest2/src/nest2.py` -> `ART["ground"]`)
- **Box:** `[-500, 0, 1000, 720]` (unchanged pan bounds; all 11 new nodes sit inside `x in [-436, 390]`, `y in [232, 652]`).
- Re-run `nest2.py` with the 11 new `NODES` and `PATHS` so earth hatching and root/pebble clearing match the 29 chambers cleanly.

### C. Picker Lock Action Mark & Locked-Leaf Pin (`scripts/modes/endless/picker_cuts.gd` -> `MOTIFS`)
- Currently both use existing motif `"chain"` as a stand-in (`picker.gd`: `ACTION_MOTIFS`, `_draw_action_mark`, `_draw_words`).
- **Box:** `[-15, -15, 130, 130]` (`100x100` motif, roles `g`/`k`/`b`/`r`, matching `act_reroll`, `act_skip`, `act_banish`).
- **Pieces needed:**
  1. `act_lock` (drawn at `ACTION_MARK = 52.0` page units beside `"Lock"` in the picker action bar, 3 dim states `0/1/2`): a rat or iron clasp gripping a small leaf.
  2. `pin_lock` (optional dedicated pin, drawn at `48x48` local leaf units at top-right `(80, -192)` of a locked leaf; can share `act_lock` if readable at `48` units): a heavy red-accented clasp/pin showing a leaf is held for the next hand.

---

## 6. What Is Not Done

- No Godot execution, `--endless-check`, `--nest-acts`, or `nest_film.gd` renders were run in this session (no shell access).
- Custom woodcut art for the 11 icons, the re-cut ground, and the picker Lock mark/pin (left for Opus under Section 5).

---

## 7. Reviewed by Opus (2026-12-07)

- `-Check import` PASS; `--endless-check` seeds 43 and 57: `ENDLESS_FLOW checks=105 failed=0` (seed 57 once hit horde's old headless `Parameter "material" is null`, and passed on the rerun); quick suite `CHECKS_QUICK checks=97 failures=0`.
- `--nest-film` rendered at 3440x1440 (films/3440x1440_conveniences_*.jpg): all 29 chambers draw, the new ones in their stand-in icons, and `Lean: Brood` shows above Play once Starting Lean is bought. The tree is crowded and some stand-ins repeat (two hourglasses, two dice, two candles) until the icons are drawn. The ground still has the 18-chamber clearings, so it wants the re-cut in Section 5B.
