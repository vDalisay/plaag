# Endless — Drops and Pickup Card Handover

**Lane:** Drops and Pickup Card (code only)
**Worktree:** `C:\Users\Home\Documents\plaag-drops` (branch `drops`, cut from `horde`)
**Status:** Code, checks, and `--drop-film` complete; **not yet run in Godot or committed** (no-shell session).

---

## 1. What is done

### 1.1 No Trophy hanging beside a living boss
- `scripts/modes/endless/rites.gd`
  - Added `trophy_shown(t: Trophy) -> bool` returning `t != null and t.state != "worn"`.
  - Updated `_draw_trophy()` so any Trophy in state `"worn"` (Exterminator, Journeyman, Elite, and Anointed alike) is hidden (`if not trophy_shown(t): ... return`).
  - Removed the `if t.state == "worn":` shoulder-sling and staff `"pole"` rendering branch so nothing floats beside a living Exterminator or Journeyman. Nothing was added in its place.
  - Changed the drop start offset in `_draw_trophy()` (`shoulder := Vector3.ZERO if t.of_boss else camera.global_basis.x * 1.5 * zoom`) so a boss's falling Trophy drops directly onto `t.at` where he fell rather than starting ~2.9 m to the side.
  - Verified all readers of worn boss Trophies continue to work untouched:
    - `crowd.gd` (`rites.trophies`, reads `t.state == "worn"` to check whether a boss carries a Trophy — unaffected).
    - `probe.gd` (`rites.trophies`, counts worn/lying Trophies — unaffected).
    - `round.gd` (`_hunt` / `_victory` — updated with `had_trophy` meta; see 1.2).
    - `director_film.gd` and `vigilance_director.gd` (`dress_boss` — unaffected).
    - `check_flow.gd` (updated to assert hidden while worn and visible/near fall spot after death; see 1.3).

### 1.2 A card on the right at every pickup + why the user did not see it
- **Every Trophy and Find pickup now shows `HudDropCard` instead of a one-word toast (one notice, never both):**
  - `scripts/modes/endless/round.gd` (`grant_trophy`): removed the `if from_boss:` branch that sent Elite/Anointed Trophies to `$HUD.toast(...)`. Every Trophy pickup (Exterminator, Journeyman, Elite, Anointed) and every direct Church Perk grant (`church/schedule.gd` `_fallen`) now calls `$HUD.show_perk_drop(...)` (or `$HUD.show_bones_drop(3)` if the Perk is missing/already at cap). Kept the optional `_from_boss := false` parameter so callers (`rites.gd`, `church/schedule.gd`) need no signature change. Kept the 10 Bones card in `_victory()` for an Exterminator that carried no Trophy.
  - `scripts/modes/endless/finds.gd` (`_take`): removed the `if f.source in ["exterminator", "journeyman"]:` branch that sent street, death, Elite, and Anointed Finds to `$HUD.toast(...)`. Every Find pickup now calls `game.get_node("HUD").show_find_drop(f.kind)`.
  - Kept the Elite arrival announcement toast in `rites.gd` (line ~962, `"The Butcher"` / `"The Anointed ..."`) because it announces an Elite entering sight, not a pickup.

- **Audit of `scripts/ui/hud_drop_card.gd` and `scripts/ui/hud.gd` — what kept the card from showing / working reliably in a real run:**
  1. **Primary cause — never reached for most pickups:**
     - `round.gd` (`grant_trophy`) gated `show_perk_drop` behind `from_boss`, so all Elite and Anointed Trophies (the majority of Trophies in a Run, starting from Vigilance 1.0 before the first Exterminator) fell through to a bare toast.
     - `finds.gd` (`_take`) gated `show_find_drop` behind `f.source in ["exterminator", "journeyman"]`, so all street, death, Elite, and Anointed Finds fell through to a one-word toast.
  2. **Layering inside `HUD._root`:** `DropCard` was created in `hud.gd:_build()` with `z_index = 0` before `round.gd` added `rites.marks` and `chain_marks` via `add_mode_control()`. Right-edge Landmark/Altar/Bonfire edge boards could therefore draw on top of the drop card. Fixed by setting `z_index = 10` in `HudDropCard._ready()` (above `Toasts` and mode marks, below `plates` at 40, `awakening` at 60, `Results` at 60, `church.page` at 65, `announce` at 66, `PauseMenu` at 80, and `picker` on `CanvasLayer 2`).
  3. **Viewport / `hud_scale` resize:** `DropCard` did not listen to `resized` while showing, so changing window size or `hud_scale` mid-card would not trigger a redraw until the next tick. Connected `resized.connect(_on_resized)`.
  4. **Spurious 10 Bones fallback card on quick boss Trophy pickup (`round.gd`):** an Exterminator sets `is_beaten = true` immediately on death, causing `rites.gd` to drop his Trophy into `"lies"` after ~0.45 s, while the `beaten` signal fires after the 1.3 s death animation. If the Lead Rat picked up the Trophy during that `0.45..1.3 s` window, `_unwear(t)` removed it from `rites.trophies` before `_victory()` checked `has_trophy`, causing `_victory()` to queue an unintended 10 Bones card. Fixed by setting `boss.set_meta(&"had_trophy", true)` in `_hunt()` when `rites.dress_boss(boss)` succeeds and checking that meta in `_victory()`.
  5. **Awakening banner re-trigger (`hud_drop_card.gd` `show_perk`):** `if recipe.awake(stacks):` lacked `not recipe.awake(before)`, so picking up an additional stack of a Perk belonging to an already-awakened Evolution would display the awakening banner again. Fixed to `if not recipe.awake(before) and recipe.awake(stacks):`.
  6. **Verified NOT broken (checked explicitly):**
     - Mounting & visibility: `HUD` (`CanvasLayer 1`, `PROCESS_MODE_ALWAYS`) -> `_root` (`Control`, scaled by `hud_scale`) -> `_drop_card` (`PRESET_FULL_RECT`, always visible when HUD is shown).
     - Pause handling: `_drop_card._process` still polls its `WorkerThreadPool` raster task while paused and freezes `_age` while `get_tree().paused`, then resumes cleanly on unpause.
     - Alpha & fade clock: `_age` only starts advancing once `_task < 0`, so `self_modulate.a` fades smoothly from `0 -> 1 -> 0` and cannot get stuck at `0`.
     - Placement at `3440×1440` and `hud_scale` `0.8..1.4`: always fully inside the right edge and clear of the lower-right Death Toll (see Section 2).

- **Queue hold shortening (`scripts/ui/hud_drop_card.gd`):**
  - Added `HOLD_FAST := 1.5` and `QUEUE_FAST_AT := 2`, plus `current_hold()` and `current_total_time()`.
  - When `_queue.size() > QUEUE_FAST_AT` (more than 2 cards waiting behind the active card):
    - Every waiting entry in `_queue` is marked `"fast": true` so each uses `HOLD_FAST` (`1.5 s`) instead of `HOLD` (`3.0 s`).
    - If the currently showing card is not yet fading out (`_age < FADE_IN + _hold`), its `_hold` is shortened to `minf(_hold, maxf(HOLD_FAST, _age - FADE_IN))` so it finishes promptly without any alpha jump.
  - When the queue drains back to `<= 2` waiting cards, subsequent fresh pickups return to `HOLD` (`3.0 s`). Kept `const TOTAL_TIME := FADE_IN + HOLD + FADE_OUT` intact for existing contract checks.

### 1.3 Checks and `--drop-film`
- `scripts/modes/endless/check_flow.gd`
  - Extended the existing Exterminator Trophy check (around lines 2621–2648) to assert:
    - While the Exterminator lives: `trophy.state == "worn"`, `not rites.trophy_shown(trophy)`, and `trophy.sign_ == null or not trophy.sign_.visible`.
    - After he falls: `trophy.state == "lies"`, `rites.trophy_shown(trophy)`, and horizontal distance from `boss_fell_at` `<= 2.0 m`.
    - Walking the Lead Rat onto the dropped Trophy queues a `"perk"` drop card (`card.is_showing()` and `current_kind() == "perk"`) and raises zero toasts.
  - Added `check_drop_cards()` (called immediately after the boss Trophy check):
    - Stages an Elite (`Butcher`, `named = true` so the arrival toast does not pollute pickup toast counts) with a non-reserved Perk (`"rend"`), kills it, clears the Elite's Find before pickup, walks the Lead Rat onto the Elite Trophy, and asserts a `"perk"` drop card is shown with zero toasts.
    - Drops a street Find (`"black_candle"`, chosen for zero side effects on nearby living Townspersons needed by downstream checks), walks the Lead Rat onto it, and asserts a `"find"` drop card is shown with zero toasts.
    - Cleans up `card.clear()`, `finds.candle_left = 0.0`, and restores `finds.grace` and `lead.god_mode`.
- `tests/run_checks.gd`
  - Added ultrawide `3440×1440` (`1720×720 / hud_scale` logical canvas) rect assertions for `"perk"` and `"find"` cards across `hud_scale` `0.8`, `1.0`, and `1.4` (inside viewport, on the right half, non-overlapping with the Death Toll corner).
  - Added queue-shortening assertions: queueing 4 cards (3 waiting > 2) shortens `current_hold()` to `1.5 s` across all 4 cards and restores `3.0 s` on the next fresh card.
- `scripts/modes/endless/drop_film.gd` (new) + `scripts/modes/endless/probe.gd` (`--drop-film` flag)
  - Runs in a real Endless street with 24 Adults and an Executioner, saving 5 frames at `3440×1440` on the hidden desktop (also runs headless to check all invariants without writing JPGs):
    1. `drop_01_boss_alive.jpg` — Executioner alive in the street; asserts worn Trophy is hidden (`trophy_shown == false`, sign hidden).
    2. `drop_02_boss_drops_lying.jpg` — Executioner defeated; asserts Trophy lies `<= 2.0 m` from fall spot and 2 Finds dropped.
    3. `drop_03_pickup_perk_card.jpg` — Lead Rat picks up the boss Trophy; asserts `"perk"` card on the right edge at full alpha and zero toasts.
    4. `drop_04_pickup_find_card.jpg` — Lead Rat picks up an Exterminator Find; waits for queue advance and asserts `"find"` card on the right edge and zero toasts.
    5. `drop_05_street_find_card.jpg` — Lead Rat picks up a street Find (`"black_candle"`); asserts `"find"` card on the right edge and zero toasts.

---

## 2. Numbers measured (static analytical values; to be confirmed live by Opus)

### 2.1 Card placement at 3440×1440 (logical viewport `1720×720`, `2×` stretch)
`HUD._root` scales by `k = hud_scale` with logical size `(1720 / k, 720 / k)`:

| `hud_scale` | `_root` size | Perk rect (`_root` px) | Find rect (`_root` px) | Viewport X span (of `1720`) | Viewport Y span (of `720`) | Clearance above Death Toll |
|---|---|---|---|---|---|---|
| `0.8` | `2150.0 × 900.0` | `1946.0..2126.0, 96.0..381.2` (`180.0 × 285.2`) | `1962.0..2126.0, 96.0..355.9` (`164.0 × 259.9`) | `1556.8..1700.8` | `76.8..305.0` | `> 300 px` |
| `1.0` | `1720.0 × 720.0` | `1516.0..1696.0, 96.0..381.2` (`180.0 × 285.2`) | `1532.0..1696.0, 96.0..355.9` (`164.0 × 259.9`) | `1516.0..1696.0` (physical `3032..3392 / 3440`) | `96.0..381.2` (physical `192..762 / 1440`) | `> 220 px` |
| `1.4` | `1228.6 × 514.3` | `1025.2..1204.6, 82.0..366.3` (`179.4 × 284.3`) | `1040.6..1204.6, 82.0..341.9` (`164.0 × 259.9`) | `1435.2..1686.4` | `114.8..512.8` | `> 93 px` (Death Toll starts `>= 606.3`) |

### 2.2 Card timing (normal vs fast queue)
| Queue state | Fade in | Hold | Fade out | Per-card duration | 4-card burst total |
|---|---|---|---|---|---|
| `<= 2` waiting (normal) | `0.55 s` | `3.00 s` | `0.65 s` | `4.20 s` | `16.80 s` (before change) |
| `> 2` waiting (fast) | `0.55 s` | `1.50 s` | `0.65 s` | `2.70 s` | `10.80 s` (after change) |

---

## 3. Decisions made
1. **Elite arrival toast kept (`rites.gd:962`):** Kept the arrival toast (`"The Butcher"` / `"The Anointed ..."`) because it signals an Elite entering sight, not a pickup. All pickup toasts (Trophies and Finds) were removed so every pickup produces one notice: the drop card on the right.
2. **Boss Trophy drop point (`rites.gd`):** Set `shoulder = Vector3.ZERO` for boss Trophies in `_draw_trophy()` so the Trophy falls directly onto `t.at` where the boss died instead of visually starting 2.9 m to the side.
3. **Queue shortening trigger (`hud_drop_card.gd`):** Strictly matches "when more than two cards are waiting" (`_queue.size() > 2`, i.e., 4+ total cards in flight). Marks all waiting cards `"fast": true` and smoothly clamps the active card's hold without snapping alpha.
4. **Boss Trophy meta guard (`round.gd`):** Used `boss.set_meta(&"had_trophy", true)` in `_hunt()` rather than changing `rites.gd` Trophy retention, keeping `rites.trophies` cleanup semantics unchanged while preventing a duplicate 10 Bones fallback card if the Lead Rat loots the boss Trophy before the 1.3 s death animation ends.
5. **Drop-card layer (`hud_drop_card.gd`):** Chose `z_index = 10` inside `HUD._root` so it draws above `Toasts` and mode edge-boards (`rites.marks`, `chain_marks`) without colliding with modal plates (`40+`), announcements (`66`), or pause/results overlays (`60..80`).
6. **Check isolation (`check_flow.gd`):** Selected `"rend"` (not part of any reserved Evolution recipe tested later in `check_flow.gd`) for the Elite Trophy test and `"black_candle"` (no kills/damage to living Townspersons needed by the Bite relay check) for the street Find test.

---

## 4. What is not done
- **Godot execution & verification:** No shell commands were available in this lane. None of `run_checks`, `--endless-check`, or `--drop-film` have been executed yet.
- **Visual review of `--drop-film` frames:** Opus should inspect `drop_01_boss_alive.jpg` through `drop_05_street_find_card.jpg` at `3440×1440` to verify no floating hide/pole beside the living Executioner, drops lying cleanly where he fell, and legible cards on the right edge.
- **Git commit:** Changes are left as unstaged/untracked edits in `C:\Users\Home\Documents\plaag-drops`.

---

## 5. Verification commands for Opus

Run from `C:\Users\Home\Documents\plaag-drops`:

1. **Quick contract checks (headless + rendered):**
   ```powershell
   ./tests/run_tests.ps1
   ./tests/run_tests.ps1 -Check run_checks -Rendered
   ```
   - **Expected:** `PASS run_checks` with zero errors; covers `HudDropCard` normal timing, fast-queue shortening (`HOLD_FAST = 1.5`), and `3440×1440` placement across `hud_scale` `0.8`, `1.0`, `1.4`.

2. **Endless flow checks on seeds 43 and 57:**
   ```powershell
   ./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=43')
   ./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=57')
   ```
   - **Expected:** `PASS endless` on both seeds; passes worn boss Trophy hidden, lying near fall spot (`<= 2.0 m`), boss Trophy pickup card + 0 toasts, and `check_drop_cards` (Elite Trophy + street Find each queue drop card with 0 toasts).

3. **New `--drop-film` (headless sanity check, then rendered at `3440×1440` on hidden desktop):**
   ```powershell
   ./tests/run_tests.ps1 -Check endless -Arguments @('--endless-probe', '--drop-film', '--seed=43')
   ./tests/run_tests.ps1 -Check endless -Rendered -Resolution 3440x1440 -TimeoutSeconds 120 -Arguments @('--endless-probe', '--drop-film', '--seed=43')
   ```
   - **Expected (headless):** `PASS endless`, `godot.log` ends with `DROP_FILM ok=true vp=0x0 frames=0 spawn_exterminator boss_has_trophy worn_boss_trophy_hidden boss_trophy_lies_near_fall_... boss_dropped_two_finds_2 pickup_perk_card_shown pickup_boss_find_card_shown pickup_street_find_card_shown`.
   - **Expected (rendered 3440×1440):** `PASS endless`, `godot.log` ends with `DROP_FILM ok=true vp=3440x1440 frames=5 ...`, and saves in `<run-folder>/endless/`:
     - `drop_01_boss_alive.jpg` — Executioner alive, no hide or pole beside him.
     - `drop_02_boss_drops_lying.jpg` — Trophy and two Finds lying on the street where he fell.
     - `drop_03_pickup_perk_card.jpg` — Perk leaf card clearly visible on the right edge, no toast.
     - `drop_04_pickup_find_card.jpg` — Exterminator Find card on the right edge, no toast.
     - `drop_05_street_find_card.jpg` — Street Find (`Black Candle`) card on the right edge, no toast.

4. **Optional regression check on Journeymen/Director film:**
   ```powershell
   ./tests/run_tests.ps1 -Check endless -Arguments @('--endless-probe', '--director-film', '--seed=43')
   ```
   - **Expected:** `PASS endless` (confirms Journeymen dressed by `dress_boss` still run cleanly with worn Trophies hidden).

---

## 6. Hooks in files outside the core drops/card area
- `scripts/ui/hud.gd` (line 437): comment update on `show_perk_drop` to reflect all Trophy, Find, and Bones pickups (no behavior change).
- `scripts/modes/endless/probe.gd` (lines 244–251): wired `--drop-film` flag to load and attach `scripts/modes/endless/drop_film.gd`.
- `scripts/modes/endless/check_flow.gd` (lines 2621–2648, 2936–3009): extended boss Trophy check and added `check_drop_cards()`.
- `tests/run_checks.gd` (lines 318–350): added `3440×1440` `hud_scale` placement checks and fast-queue hold shortening checks.

---

## 7. Art needed
No art was created or altered in this lane, and **no new art is required to ship this change**:
- **Worn boss Trophy:** None needed — the user explicitly asked for nothing in its place.
- **Perk drop card:** Reuses existing `Emblems.leaf_svg` woodcut leaf (`260 × 412` leaf viewbox, drawn at `180 × 285` logical px on the right edge).
- **Find and Bones drop cards:** Reuse existing `Emblems.item_leaf_svg` frame (`260 × 412` leaf viewbox, drawn at `164 × 260` logical px) with existing vector `UiIcons` (`find_knell`, `find_censer`, `find_wax_seal`, `find_tallow`, `find_black_candle`, `find_salt_ring`, `find_bell_clapper`, `find_bone_dice`, and `bones`).
- **Optional polish (for Opus if desired later):** Bespoke woodcut emblem stamps (`150 × 150` window-space units, matching `Emblems.item_leaf_svg`'s emblem window) for each of the 8 Finds and `bones` to replace the vector `UiIcons` silhouettes inside the Find/Bones drop card:
  - `find_knell` — brass handbell / knell (`150×150`)
  - `find_censer` — swinging plague censer (`150×150`)
  - `find_wax_seal` — stamped wax seal (`150×150`)
  - `find_tallow` — tallow pot / lantern (`150×150`)
  - `find_black_candle` — dripping black candle (`150×150`)
  - `find_salt_ring` — ring of coarse salt (`150×150`)
  - `find_bell_clapper` — iron bell clapper (`150×150`)
  - `find_bone_dice` — carved bone dice (`150×150`)
  - `bones` — crossed rat/plague bones (`150×150`)
