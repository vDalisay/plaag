# Arsenal Lane Handover (Decisions 8 & 9)

Branch: `arsenal` (worktree `C:\Users\Home\Documents\plaag-arsenal`, cut from `horde`).
Scope: code only, using existing woodcut art as stand-ins. No commands or Godot runs were executed in this shell-less session; edits are left uncommitted in the worktree for Opus to verify, draw art for, and commit.

---

## 1. What Is Done

### A. Hands: one pick at a time (Decision 8)
- **Single-pick default & back-to-back banked hands** ([round.gd](../../../../scripts/modes/endless/round.gd)):
  - Added `HAND_BEAT := 0.35` s, `var _banked_chain := false`, and `picks_per_hand() -> int` (`mini(PICKS, 1 + rank_of("grasp"))`).
  - Each Blight hand now grants `1` pick of `3` cards by default (`Grasp` rank 0).
  - When multiple Blight levels are banked (`banked > 0` after opening a hand), `_banked_chain` stays true and the next fresh 1-of-3 hand opens automatically after `HAND_BEAT` (`0.35 s`) once the previous hand closes. When `banked` drains to `0`, the next hand waits `HAND_GAP` (`36.0 s`) as before.
- **Grasp & Wide Hand rank 2** ([nest_upgrades.gd](../../../../scripts/modes/endless/nest_upgrades.gd)):
  - Added Bone Heap upgrade `grasp`: `"Grasp"`, `"One hand takes more Perks."`, ranks `["2 Perks from one hand", "3 Perks from one hand"]`, parent `wide_hand`, price `[1500, 6.0]` (`1,500` / `9,000` Bones). With rank `r`, one hand grants `min(banked, 1 + r)` picks (capped at `PICKS = 3`).
  - Expanded `wide_hand` to 2 ranks: `["+1 Perk per hand", "+2 Perks per hand"]`, price `[600, 6.0]` (`600` / `3,600` Bones).
  - `deal()` keeps the existing `mini(CARDS, ...)` cap so a hand never shows more than `5` cards even with `Wide Hand` rank 2, the `choice` Perk, and multi-pick `Grasp`. The `choice` Perk itself is unchanged.
- **Sim, probe, dev menu & checks updated**:
  - [draft_sim.gd](../../../../scripts/modes/endless/draft_sim.gd): drains `banked` in `mini(banked, game.picks_per_hand())` chunks back-to-back until `banked == 0` or an Abomination wakes.
  - [probe.gd](../../../../scripts/modes/endless/probe.gd): logs `picks_per_hand`, `arsenal_all`, and `arsenal_open` in `ENDLESS_SAMPLE`; `_follow_score()` uses `game._open_recipe(card.id)`.
  - [nest_acts.gd](../../../../scripts/modes/endless/nest_acts.gd): logs `grasp`, `picks_per_hand`, `arsenal_all`, and `arsenal_open` in `NEST_ACTS`.
  - [dev_menu.gd](../../../../scripts/modes/endless/dev_menu.gd): displays `per hand` in header state, clears `choice_after` on `Open now` / `Open rare`, adds `Arsenal: all / save` toggle, and forces a locked Abomination's unlock when clicking its wake button.
  - [check_flow.gd](../../../../scripts/modes/endless/check_flow.gd): updated the existing banked-hand test to test `Grasp` rank 2 (`"A Grasp-2 banked hand grants three of five"`), and added `check_arsenal()` right after `check_fights()`.

### B. The base arsenal, grown in the Nest (Decision 9)
- **Single Arsenal gate** ([arsenal.gd](../../../../scripts/modes/endless/arsenal.gd)):
  - New `scripts/modes/endless/arsenal.gd` with static `Arsenal.open(id)`, `unlock_id(id)`, `is_unlock(nest_id)`, `all_unlock_ids()`, `open_count()`, and `probe_mode(args)`.
  - Reads `Nest.rank()` on the player's save (`Run.mode_progress`). Existing saves keep their Bones and start with the base set so they can buy back what they want.
  - Probe and check runs (`--endless-probe`, `--endless-check`) call `Arsenal.probe_mode()` in `round.gd:_enter_tree()`, setting `Arsenal.all_open = true` by default unless `--arsenal=base` is passed. `--nest=full` buys every Nest rank and therefore opens everything too.
- **What starts open vs. locked (16 single-rank Nest unlocks)**:
  - **Abominations** ([abominations.gd](../../../../scripts/modes/endless/abominations.gd)):
    - Open from the start (6): `rat_wheel` (The Rat Wheel), `maw` (The Maw King), `great_bubo` (The Great Bubo), `tide` (The Living Tide), `drowned` (The Drowned God), `foundry` (The Bell Foundry).
    - Locked (5, Black Mother first on the Ossuary trunk): `danse` (The Black Mother), `hellmouth` (The Hellmouth), `clock` (The Ossuary Clock), `ship` (The Plague Ship), `great_crow` (The Great Crow).
    - `Abominations.rows(catalog)` filters by `Arsenal.open(form_of(key))`, and `_leads()` checks `rows(catalog)` rather than `PAIRS.values()`. Because `branches()`, `wakes()`, and `progress()` all derive from `rows()`, locked Abominations never wake and never appear in progress hints, while their two Evolutions still awaken and work on their own.
  - **Movement moves** ([movement.gd](../../../../scripts/modes/endless/movement.gd)):
    - Open from the start (3): `scurry` (Scurry), `swing` (Tail Swing), `leap` (Pack Leap).
    - Locked (3): `burrow` (Burrow), `rooftop` (Rooftop Run), `swap` (Swap).
    - `movement.gd:offer()` filters `MOVES.keys()` with `Arsenal.open(id)`.
  - **Breed Perks** ([round.gd](../../../../scripts/modes/endless/round.gd), [picker.gd](../../../../scripts/modes/endless/picker.gd)):
    - Locked (4): `bloaters` (Bloaters), `plague_bearers` (Plague-bearers), `sewer_brutes` (Sewer Brutes), `runners` (Runners).
    - `round.gd:open_perk()` checks `Arsenal.open(perk.id)` (covering Blight hands, Landmarks, Rat Altars, Gallows, Plague Bonfires, and Exterminator/Elite Trophies via `grant_trophy()`).
    - `round.gd:_open_recipe()` and `picker.gd:_open_recipe()` filter out recipes whose other half is locked, so open partner Perks (`flung`, `miasma`, `table`, `red_heels`) neither pull partner weight nor hint locked Breed Perks before they are bought.
  - **Four chosen rare Perks (for user confirmation)**:
    1. **`glass` — Porcelain Teeth** (*Frenzy, Cursed*, unlocked in Bone Heap under `wide_hand`, parent of `lock`): triples street weapon damage, caps the Lead Rat at 1 health. Hardest trap for a first Run before learning street weapons and enemy telegraphs — one graze ends the Run.
    2. **`rib` — Rib Cage** (*Carrion, Cursed*, unlocked in Bone Heap under `banish`, parent of `skip`): doubles street weapon damage, each reroll costs 1 max health. Couples street weapons with a permanent health penalty on a draft button, which is opaque on a first Run.
    3. **`knot` — Knotted Tails** (*Brood, Rare*, unlocked in Brood under `area`, parent of `cooldown`): births past 320 followers feed Giants twice. Unreadable before a player has reached 320 followers and seen Giants and the Rat King form.
    4. **`tally` — The Reckoning** (*Frenzy, Rare*, unlocked in Brood under `might`, parent of `area`): every Chain tier looses all street weapons. Requires understanding both Chain tiers and street weapons first.
  - **Finds** ([finds.gd](../../../../scripts/modes/endless/finds.gd)):
    - `_pick()` filters `KINDS` through `Arsenal.open(kind)` so any future Find lock works through the same gate.

### C. Nest tree layout & trunk placement
Every chamber still has **one cheap root**, and **every unlock sits on the trunk with at least one child** (re-parenting existing stat upgrades so players must buy the unlock to go deeper):

| Chamber | Root (price) | Trunk & Branches (unlocks in **bold**, price in Bones) |
|---|---|---|
| **The Larder** | `magnet` (160) | `magnet` -> **`unlock_bloaters` (250)** -> `growth`; `magnet` -> `greed` -> **`unlock_plague_bearers` (350)** -> `running_feed` -> `fetch`, `rage_auto` |
| **The Brood** | `might` (160) | `might` -> **`unlock_sewer_brutes` (300)** -> `start_rats`; `might` -> **`unlock_runners` (300)** -> `first_hand`; `might` -> `duration`; `might` -> **`unlock_tally` (600)** -> `area` -> **`unlock_knot` (1,200)** -> `cooldown` -> `amount` |
| **The Throne** | `max_health` (200) | `max_health` -> **`unlock_burrow` (250)** -> `move_speed` -> `rage_start` -> **`unlock_swap` (450)** -> `rage_fill`, and `rage_start` -> `rage_burn`; `max_health` -> **`unlock_rooftop` (350)** -> `armour` -> `recovery` |
| **The Bone Heap** | `reroll` (400) | `reroll` -> `banish` -> `luck`, and `banish` -> **`unlock_rib` (500)** -> `skip`; `reroll` -> `wide_hand` (600 / 3,600) -> **`grasp` (1,500 / 9,000)**, and `wide_hand` -> **`unlock_glass` (700)** -> `lock` -> `lean` |
| **The Ossuary** | **`unlock_danse`** (400, the Black Mother) | **`unlock_danse`** -> **`unlock_hellmouth` (800)** -> **`unlock_clock` (1,500)** -> **`unlock_ship` (2,500)** -> **`unlock_great_crow` (4,000)** -> `revival`; `unlock_danse` -> `curse` (1,600), a side branch (Opus moved it: Curse makes the town harder and must not stand in front of the Abominations) |

Updated [nest_cuts.gd](../../../../scripts/ui/nest/nest_cuts.gd) (`NODES` and `PATHS` for all 46 chambers, >= 84 units center-to-center spacing, keeping pan-film node regions aligned), [nest_page.gd](../../../../scripts/ui/nest/nest_page.gd) (`STANDIN_ICONS` for `grasp` and all 16 `unlock_*`), and [nest_film.gd](../../../../scripts/ui/nest/nest_film.gd) (`PART` updated to include the trunk unlocks for its partially-bought demo state).

---

## 2. Numbers Measured / Calculated

No Godot process was run in this lane (shell commands are disabled). Calculated Nest totals verified by hand against `nest_upgrades.gd:price()` and encoded in `tests/run_checks.gd`:

- **Nest upgrades:** `46` (was `29`; `+1` Grasp, `+16` Arsenal unlocks)
- **Nest ranks:** `96` (was `77`; `+1` Wide Hand rank 2, `+2` Grasp ranks, `+16` single-rank unlocks)
- **Nest total cost:** `57,827,800` Bones (was `57,799,250`; delta `+28,550`: `+3,600` Wide Hand r2, `+10,500` Grasp r1+r2, `+14,450` across all 16 unlocks)
- **Unlock prices by group:**
  - Ossuary Abominations (5): `400 + 800 + 1,500 + 2,500 + 4,000 = 9,200`
  - Throne Movement moves (3): `250 + 350 + 450 = 1,050`
  - Larder & Brood Breed Perks (4): `250 + 350 + 300 + 300 = 1,200`
  - Brood & Bone Heap Rare Perks (4): `600 + 1,200 + 500 + 700 = 3,000`
- **Base arsenal open on empty save:** 6 Abominations, 3 Movement moves, 0 Breed Perks, all non-locked Perks (4 locked rares excluded).

---

## 3. Exact Verification Commands for Opus

Run serialized via `./tests/run_tests.ps1` (from `C:\Users\Home\Documents\plaag-arsenal`):

1. **Quick suite (Arsenal table & Nest tree invariants):**
   ```powershell
   ./tests/run_tests.ps1 -LockWaitSeconds 600
   ```
   - Expect: `CHECKS_QUICK` with `failures=0`.
   - Verifies: 46 upgrades, 96 ranks, `cost_total() == 57827800`, 1 root per chamber, every node/tunnel in `nest_cuts.gd` matches `Nest.PARENTS`, Wide Hand (`600` / `3,600`) & Grasp (`1,500` / `9,000`), all 16 unlocks have `top == 1` and >= 1 child, Black Mother first on Ossuary trunk, base-set open/closed table, single-unlock isolation, and `probe_mode` (`default` / `--arsenal=base` / `--nest=full`).

2. **Endless flow check on seeds 43 and 57 (includes `check_arsenal()`):**
   ```powershell
   ./tests/run_tests.ps1 -Suite flow -Seed 43 -LockWaitSeconds 600
   ./tests/run_tests.ps1 -Suite flow -Seed 57 -LockWaitSeconds 600
   ```
   *(Or invoke Godot directly with `--headless --path . res://scenes/modes/endless/round.tscn -- --endless-check --seed=43` and `--seed=57`.)*
   - Expect: `ENDLESS_FLOW` with `failed=0` on both seeds.
   - Verifies: Grasp-2 banked hand grants 3 of 5; `check_arsenal()` passes Grasp 0 single-pick & back-to-back banked hands after `HAND_BEAT`, Grasp 1 2-pick hand, Wide Hand rank 2 showing 5 cards capped at 5, base-set 6 Abominations only, locked `great_crow` waking both Evolutions without waking the Abomination, `danse` excluded from `wakes()` and `progress()`, base-set Movement hand offering only `scurry`/`swing`/`leap`, locked Breed & rare Perks excluded from `shuffled()`, and `Nest.buy()` opening `bloaters`, `danse`, and `burrow`.

3. **Nest acts probe (default vs `--arsenal=base` vs `--nest=full`):**
   ```powershell
   godot --headless --path . res://scenes/modes/endless/round.tscn -- --endless-probe --nest-acts --seed=43
   godot --headless --path . res://scenes/modes/endless/round.tscn -- --endless-probe --nest-acts --arsenal=base --seed=43
   godot --headless --path . res://scenes/modes/endless/round.tscn -- --endless-probe --nest-acts --arsenal=base --nest=full --seed=43
   ```
   - Expect in `NEST_ACTS`:
     - Default: `grasp: 0`, `wide_hand: 0`, `picks_per_hand: 1`, `arsenal_all: true`, `arsenal_open: 16`.
     - `--arsenal=base`: `grasp: 0`, `picks_per_hand: 1`, `arsenal_all: false`, `arsenal_open: 0`, `move_hand_cards: 3`.
     - `--arsenal=base --nest=full`: `ranks: 96`, `grasp: 2`, `wide_hand: 2`, `picks_per_hand: 3`, `arsenal_all: false`, `arsenal_open: 16`.

4. **Draft sim (Grasp 0 back-to-back vs Grasp 2 vs base arsenal):**
   ```powershell
   godot --headless --path . res://scenes/modes/endless/round.tscn -- --endless-probe --draft-sim=50 --seed=43
   godot --headless --path . res://scenes/modes/endless/round.tscn -- --endless-probe --draft-sim=50 --nest=grasp:2 --seed=43
   godot --headless --path . res://scenes/modes/endless/round.tscn -- --endless-probe --draft-sim=50 --arsenal=base --seed=43
   ```
   - Expect: under `--arsenal=base`, `forms` dictionary contains **only** keys from `{rat_wheel, maw, great_bubo, tide, drowned, foundry}` (zero occurrences of `danse`, `hellmouth`, `clock`, `ship`, `great_crow`); under default, all 11 forms appear.

5. **Nest films (rendered 1920x1080):**
   ```powershell
   godot --path . res://scenes/modes/endless/round.tscn -- --endless-probe --nest-film --seed=43
   godot --path . res://scenes/modes/endless/round.tscn -- --endless-probe --nest-pan-film --seed=43
   ```
   - Expect: `NEST_PRICES total=57827800 ranks=96`, `NEST_FILM ok=true`, `NEST_PAN_FILM ok=true`, and clean visual inspection of all 46 chambers, tunnels, focus navigation, and stand-in icons.

6. **Real-game bot probe (compare base arsenal vs full):**
   ```powershell
   godot --headless --path . res://scenes/modes/endless/round.tscn -- --endless-probe --policy=follow --arsenal=base --seed=43 --limit=600
   godot --headless --path . res://scenes/modes/endless/round.tscn -- --endless-probe --policy=follow --nest=full --seed=43 --limit=600
   ```
   - Expect: under `--arsenal=base`, `ENDLESS_SAMPLE` has `picks_per_hand: 1`, `arsenal_all: false`, `arsenal_open: 0`, no locked Perks (`bloaters`, `plague_bearers`, `sewer_brutes`, `runners`, `glass`, `rib`, `knot`, `tally`) in `perks`, and `abomination` is either `""` or one of the 6 base forms.

---

## 4. What Is Not Done

- Running Godot (`tests/run_checks.gd`, `--endless-check` on seeds 43 & 57, `--nest-film`, `--nest-pan-film`, `--nest-acts`, `--draft-sim`, bot runs) and committing — handed to Opus.
- Cutting the 17 new woodcut Nest icons and re-cutting the Nest `ground` backing plate in `nest2.py` for the 46-chamber layout (existing `ground` still renders cleanly beneath the updated `NODES` and `PATHS`, and `nest_page.gd` maps the 17 new nodes via `STANDIN_ICONS`).

---

## 5. Hooks in Files Outside Core Arsenal Logic

- [scripts/modes/endless/round.gd](../../../../scripts/modes/endless/round.gd): `Arsenal.probe_mode()`, `HAND_BEAT`, `_banked_chain`, `picks_per_hand()`, `_open_recipe()`, `open_perk()` Arsenal check.
- [scripts/modes/endless/abominations.gd](../../../../scripts/modes/endless/abominations.gd): `rows()` and `_leads()` gated by `Arsenal.open()`.
- [scripts/modes/endless/movement.gd](../../../../scripts/modes/endless/movement.gd): `offer()` filtered by `Arsenal.open()`.
- [scripts/modes/endless/picker.gd](../../../../scripts/modes/endless/picker.gd): `_open_recipe()` filters locked partners out of card hints.
- [scripts/modes/endless/finds.gd](../../../../scripts/modes/endless/finds.gd): `_pick()` filters `KINDS` by `Arsenal.open()`.
- [scripts/modes/endless/draft_sim.gd](../../../../scripts/modes/endless/draft_sim.gd), [scripts/modes/endless/probe.gd](../../../../scripts/modes/endless/probe.gd), [scripts/modes/endless/nest_acts.gd](../../../../scripts/modes/endless/nest_acts.gd), [scripts/modes/endless/dev_menu.gd](../../../../scripts/modes/endless/dev_menu.gd): kept in step with `picks_per_hand()` and `Arsenal`.
- [scripts/ui/nest/nest_cuts.gd](../../../../scripts/ui/nest/nest_cuts.gd), [scripts/ui/nest/nest_page.gd](../../../../scripts/ui/nest/nest_page.gd), [scripts/ui/nest/nest_film.gd](../../../../scripts/ui/nest/nest_film.gd): 46-node layout, stand-in icons, and updated `PART` demo state.
- [scripts/modes/endless/check_flow.gd](../../../../scripts/modes/endless/check_flow.gd) & [tests/run_checks.gd](../../../../tests/run_checks.gd): new Arsenal & Grasp checks.

---

## 6. Art Needed (for Opus)

All 17 new Nest chamber icons below need original woodcut cuts in the **Nest icon family** (64 px nominal target, cut in the `[-60, -60, 120, 120]` Nest icon box in `nest_cuts.gd`, `b` bone & `k` ink with optional `r` red accent matching existing `i_*` pieces in `docs/work/modes/endless/nest2/src/nest2.py`). Once cut into `nest_cuts.gd` under `i_<id>`, remove each corresponding entry from `STANDIN_ICONS` in [scripts/ui/nest/nest_page.gd](../../../../scripts/ui/nest/nest_page.gd).

| Nest ID | Target Cut Key | Size | Current Stand-in | Subject / Pose Brief |
|---|---|---|---|---|
| `grasp` | `i_grasp` | 64 px | `i_amount` | Rat paw / clawed hand clutching three fanned woodcut leaves (Bone Heap family). |
| `unlock_danse` | `i_unlock_danse` | 64 px | `i_curse` | The Black Mother: horned skeletal sow/mother silhouette or black crown over a tiny herd, red eye accent. |
| `unlock_hellmouth` | `i_unlock_hellmouth` | 64 px | `i_might` | The Hellmouth: gaping fanged street-arch jaw with red throat gleam. |
| `unlock_clock` | `i_unlock_clock` | 64 px | `i_cooldown` | The Ossuary Clock: bone clock-face with two scythe/rib hands pointing near midnight. |
| `unlock_ship` | `i_unlock_ship` | 64 px | `i_area` | The Plague Ship: black woodcut galley prow with ragged bone sail. |
| `unlock_great_crow` | `i_unlock_great_crow` | 64 px | `i_revival` | The Great Crow: hooded carrion crow head in profile with open beak and red eye. |
| `unlock_burrow` | `i_unlock_burrow` | 64 px | `i_move_speed` | Burrow: rat diving nose-first into a split earth mound with flying clods. |
| `unlock_rooftop` | `i_unlock_rooftop` | 64 px | `i_armour` | Rooftop Run: arched rat bounding across pitched slate roof tiles. |
| `unlock_swap` | `i_unlock_swap` | 64 px | `i_reroll` | Swap: two opposed rats trading places along twin curved arrows. |
| `unlock_bloaters` | `i_unlock_bloaters` | 64 px | `i_growth` | Bloaters: swollen pustule-backed rat silhouette with red boil spots. |
| `unlock_plague_bearers` | `i_unlock_plague_bearers` | 64 px | `i_magnet` | Plague-bearers: rat trailing curling miasma fumes from its ribs/muzzle. |
| `unlock_sewer_brutes` | `i_unlock_sewer_brutes` | 64 px | `i_armour` | Sewer Brutes: heavy hunched broad-shouldered rat with thick neck and tusked snout. |
| `unlock_runners` | `i_unlock_runners` | 64 px | `i_move_speed` | Runners: lean stretched rat in mid-sprint with whip-straight tail. |
| `unlock_tally` | `i_unlock_tally` | 64 px | `i_duration` | The Reckoning: notched bone tally-stick crossed with four red slash marks. |
| `unlock_knot` | `i_unlock_knot` | 64 px | `i_amount` | Knotted Tails: tangled ring of three rat tails knotted in the centre. |
| `unlock_rib` | `i_unlock_rib` | 64 px | `i_banish` | Rib Cage: open curved rib cage with red tally notch at the sternum. |
| `unlock_glass` | `i_unlock_glass` | 64 px | `i_luck` | Porcelain Teeth: cracked bone-white fanged jaw with a bright red fracture line. |

**Nest ground plate re-cut (optional polish):**
- `ground` in `nest_cuts.gd` (1000x720) was originally cut around the 29-node warren; re-running `docs/work/modes/endless/nest2/src/nest2.py` with the 46-node coordinates will align the soil hatching and chamber recesses cleanly around all 46 chambers.

## Films

`films/` holds the whole warren and each branch from `--nest-film --seed=43` at 3440x1440, after the Black Mother became the Ossuary's root. The 17 new nodes still wear stand-in icons.
