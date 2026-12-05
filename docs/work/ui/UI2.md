# UI2 Handover — Boss Drop Card, ESC Perk Tokens, ESC Swarm at Rest, Movement Skill Slot

Branch: `ui2` (worktree `C:\Users\Home\Documents\plaag-n1`, cut from `horde`).
Mode: Endless (Godot 4.6.3 GDScript, code-only lane; no shell commands run and no art created or altered).

---

## What is done

### 1. Boss drop notification card
- Added [scripts/ui/hud_drop_card.gd](file:///C:/Users/Home/Documents/plaag-n1/scripts/ui/hud_drop_card.gd) mounted inside `HUD._root` (scales automatically with `Settings.hud_scale`, hidden on Round end).
- **What bosses drop in Endless (verified in code):**
  - **Exterminator** (`round.gd _victory`, `rites.gd`, `finds.gd`, `round_director.gd`): wears a rare Perk **Trophy** (`t.of_boss = true`, falls back to 3 Bones if capped/unavailable), drops **two Finds** (`f.source == "exterminator"`), drops Blight motes, and pays 10 Bones bounty (`RoundDirector.EXTERMINATOR_BONES`).
  - **Journeyman** (`vigilance_director.gd`, `rites.gd`, `finds.gd`): wears a Perk **Trophy** (`t.of_boss = true, t.journeyman = true`) and drops **one Find** (`f.source == "journeyman"`).
  - **Church bosses** — Reliquary, Inquisitor, Bell of Saint Roch (`church/schedule.gd _fallen`): directly grant a rare Perk Trophy via `game.grant_trophy(..., true)`.
- **Trigger decisions:**
  - Picking up a boss Trophy (`rites.gd _take(t)` when `t.of_boss`, or Church boss `_fallen`) shows a **Perk drop card** (reusing the Perk picker's woodcut leaf via `picker_emblems.gd` `Emblems.leaf_svg`, scaled down and rasterised off the main thread on `WorkerThreadPool`), or a **3 Bones card** if the Perk is capped/unavailable. Replaces the bare toast for boss Trophies so there is no duplicate notification; regular Elite Trophies keep their existing toast.
  - Picking up a boss-dropped Find (`finds.gd _take(f)` when `f.source in ["exterminator", "journeyman"]`) shows a **Find drop card** with its existing `UiIcons` mark (`find_<kind>` drawn in dark ink inside a bone window so all internal parchment cuts keep contrast), GLOSSARY title, and one short GLOSSARY line. Replaces the bare one-word toast for boss Finds; ordinary street/death/Elite Finds keep their existing toast.
  - If an Exterminator had no Trophy (e.g., all rare Perks already capped so `dress_boss` returned `""`), `round.gd _victory` queues a **10 Bones card** immediately so beating a boss always shows its drop. Normal Exterminator kills do not prepend a 10 Bones card ahead of the Trophy Perk card so the Perk card appears right away instead of waiting 4 s behind Bones.
- **Timing, motion, queueing & placement:**
  - `FADE_IN = 0.55 s`, `HOLD = 3.0 s`, `FADE_OUT = 0.65 s` (`TOTAL_TIME = 4.2 s`).
  - Smooth fade via `self_modulate.a` (so all `UiIcons` red/parchment accents fade evenly) plus gentle horizontal slide (`SLIDE_IN = 36 px`, `SLIDE_OUT = 20 px`; fade-only when `Settings.reduce_motion` is enabled).
  - Pauses its timer while `get_tree().paused` is true so opening ESC or the Perk picker does not eat reading time.
  - Multiple drops queue FIFO and display one after another.
  - Positioned on the right edge (`x = view.x - 24 - w`, `y` clamped between `TOP_MIN = 82` and `view.y - BOTTOM_KEEP (148) - h`), keeping clear of Blight's tail (top), the health mark (upper left), and the Death Toll / Chain skulls (lower right) across `hud_scale` 0.8–1.4.

### 2. ESC Perk tokens (hover/focus explanation + full-screen card expansion)
- Updated [scripts/ui/menus/gnaw_menu.gd](file:///C:/Users/Home/Documents/plaag-n1/scripts/ui/menus/gnaw_menu.gd) and [scripts/modes/endless/picker_emblems.gd](file:///C:/Users/Home/Documents/plaag-n1/scripts/modes/endless/picker_emblems.gd).
- **Interactive tokens:** Each displayed Perk token now has a focusable `Button` (`_token_buttons`) aligned to its grid rect (updated on `resized`).
- **Navigation preserved:**
  - Existing `_buttons[0..3]` (`Resume`, `Settings`, `End the run`, `Quit`) keep vertical navigation and `menu.focus` / `menu._buttons` compatibility for keyboard, gamepad, mouse, and `menu_film.gd`.
  - Pressing Down from `Quit` enters `_token_buttons[0]`; arrow/D-pad moves across the token grid (wrapping horizontally per row), Up from row 0 returns to `Quit`, Down from the bottom row wraps to `Resume`.
  - Mouse hovering a token highlights it and opens the explanation beside it without stealing menu-entry state; opening Settings disables token focus/hover and restores both when Settings closes.
- **Hover / focus explanation:** Draws a dark woodcut panel beside the hovered or focused token (right side if room, else left, clamped inside viewport) showing the Perk's title, stack count (`have/max_stacks` or `xN`), `perk.text`, and the same Evolution / partner recipe / awakened Abomination lines that `picker.gd` displays.
- **Full-screen card expansion:** Clicking a token or pressing Accept opens a full-screen scrim with the full Perk card drawn via `Emblems.leaf_svg(info)` (`inspect = true` so only held stacks are marked solid bone, with no unowned "this pick" red tally; awakened Evolutions show their red banner and `Emblems.glory(0)` behind the card) and the full explanation text centred below.
- **Closing expanded card:** Handled in `_input` (guarded against the opening frame via `_expanded_opened_frame`): `ui_cancel`, `pause`, or any mouse press closes the expanded card back to the ESC menu and restores focus to that token without closing the ESC menu.

### 3. ESC swarm at rest
- Updated [scripts/ui/menus/gnaw_menu.gd](file:///C:/Users/Home/Documents/plaag-n1/scripts/ui/menus/gnaw_menu.gd) and [scripts/ui/menus/gnaw_swarm.gd](file:///C:/Users/Home/Documents/plaag-n1/scripts/ui/menus/gnaw_swarm.gd).
- Introduced `_swarm_step` separate from `_step`:
  - `_swarm_step` advances **only** while `_state` is `"opening"` or `"closing"`.
  - `_edge`, the torn bone lip, `_draw_heads`, `_swarm.draw_back`, `_swarm.draw_front`, and `_chew` all read `_swarm_step`.
  - On reaching `_state == "open"`, `_chips.clear()` clears scraps immediately and `_chew()` stops running; every gnawing head and swarm rat holds its exact current drawing with no worrying, no chewing, and no scraps.
  - In `gnaw_swarm.gd _lid()`, eyes return `0` (steadily open, no blinking) while `state == "open"`.
  - `_step` continues ticking at 12 fps so the 1-beat focus claw still settles and `menu_film.gd` (`while menu._step == at`) never stalls.
  - Opening or closing Settings over the ESC menu leaves `_state == "open"` and `_swarm_step` untouched.

### 4. Movement skill slot
- Added [scripts/ui/hud_skill_slot.gd](file:///C:/Users/Home/Documents/plaag-n1/scripts/ui/hud_skill_slot.gd) mounted inside `HUD._root` (scales automatically with `Settings.hud_scale`, hidden until a Movement ability is chosen and hidden on Round end).
- Exposed cooldown state via `movement.gd`: added `cooldown_max` (recorded when `activate()` sets `cooldown`) and `slot_state() -> Dictionary`.
- Removed the old floating crown movement mark in `scripts/modes/endless/chain_marks.gd` so the Movement ability is shown once cleanly at the bottom centre.
- **Display details:**
  - Positioned at bottom centre (`62 × 62` icon box + `20 px` keycap badge `6 px` beneath, `18 px` above the bottom edge), clear of `SurgeHint` (offset `-120`), currency rows (bottom left), and Death Toll (bottom right).
  - Draws the ability's existing `Woodcut.STAMPS["move_*"]` stamp (`move_scurry`, `move_burrow`, `move_rooftop`, `move_swing`, `move_swap`, `move_leap`; `"rat"` fallback) inside a dark-rimmed woodcut well.
  - Draws a dark draining cooldown fill bottom-to-top with a pale leading edge and remaining time centred over the icon (`"%.1f"` under 1.0 s, integer `ceili` at >= 1.0 s).
  - Triggers a `0.42 s` rubric-red (`#c4432f`) flash + ring (with subtle scale punch unless `reduce_motion` is on) when cooldown transitions from `> 0` to `0`.
  - Displays the live `UiKit.prompt("endless_movement")` binding (`Right-click` on mouse, `RB` on gamepad, or any rebound key/button), updating live on `Settings.device_changed`.

---

## Numbers measured

Runtime execution could not be performed in this lane (no shell). Static layout and timing parameters verified by calculation:

| Component | Metric | Value (1280×720, `hud_scale = 1.0`) | Value (`hud_scale = 1.4`, root `914×514`) |
|---|---|---|---|
| Boss drop card (Perk) | Rect (`x..end.x, y..end.y`) | `1076..1256, 96..381` (`180×285`) | `711..890, 82..366` (`179×284`) |
| Boss drop card (Find/Bones) | Rect (`x..end.x, y..end.y`) | `1042..1256, 96..300` (`214×204`) | `676..890, 82..286` (`214×204`) |
| Boss drop card clearance | Gap above Death Toll (`y >= h - 110`) | `>= 229 px` | `>= 38 px` (`148 px` above bottom) |
| Boss drop card timing | In / Hold / Out / Total | `0.55 s / 3.0 s / 0.65 s / 4.20 s` | same |
| Movement skill slot | Icon rect (`x..end.x, y..end.y`) | `609..671, 614..676` (`62×62`) | `426..488, 408..470` (`62×62`) |
| Movement skill slot | Keycap rect (`y..end.y`) | `682..702` (`18 px` from bottom) | `476..496` (`18 px` from bottom) |
| Movement ready flash | Duration | `0.42 s` | same |
| Expanded Perk card (ESC) | Card size (`0.98 * k * LEAF_BOX`) | `278×441` centred at `y = 266` (`185 px` below for text) | unscaled (`gnaw_menu` is full-screen) |

---

## What is not done

- **No Godot execution, checks, films, or commits were run** (shell commands are disabled in this lane).
- Opus must run the verification commands below, inspect the rendered frames/films, review the art placeholders listed under **Art needed**, and commit.

---

## Exact verification commands for Opus

Run from `C:\Users\Home\Documents\plaag-n1`:

### 1. Quick contracts (headless & rendered) — covers all 4 UI2 features + regression
```powershell
./tests/run_tests.ps1
./tests/run_tests.ps1 -Check run_checks -Rendered
```
**Expected result:** `PASS run_checks`, `failures=0`, 0 Godot `ERROR:` / `SCRIPT ERROR:` / `Parse Error:`. Verifies `HudDropCard` queueing & 1.0×/1.4× safe bounds, `HudSkillSlot` hidden/cooldown/ready-flash/bottom-centre bounds, `GnawMenu` stationary `_swarm_step` freeze & zero scraps, `GnawSwarm` steady open eyes, and ESC token explanation + expand/close cycle.

### 2. Endless end-to-end flow checks on seeds 43 and 57
```powershell
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=57')
```
**Expected result:** `PASS endless` on both seeds (`ENDLESS_FLOW ... failed=0`), including Exterminator spawn, beat, Trophy pickup (now triggering `show_perk_drop`), and full Run-to-Nest loop without errors.

### 3. Rendered ESC menu film (verifies ESC swarm freeze at rest + Settings over ESC + menu navigation)
```powershell
./tests/run_tests.ps1 -Check endless -Rendered -TimeoutSeconds 180 -Arguments @('--endless-probe', '--menu-film=esc')
./tests/run_tests.ps1 -Check endless -Rendered -TimeoutSeconds 180 -Arguments @('--endless-probe', '--menu-film=esc,reduced')
```
**Expected result:** `MENU_FILM ok=true`, `PASS endless`. Inspect captured `esc_17_beat_0.jpg` through `esc_17_beat_5.jpg` (and `esc_10_rest_a/b/c.jpg`): all gnawing heads, small rats, torn edge, and red eyes must be pixel-identical across frames at rest, with zero scraps; `esc_01_open_*` and `esc_2*_resume_*` still animate cleanly while sliding in and out; `esc_50_settings` / `esc_60_settings_close` remain unchanged.

### 4. Interactive / rendered visual verification of Boss Drop Card, ESC Token Hover/Expand & Movement Skill Slot
Launch Endless rendered with the new debug flags (using isolated test runner or direct 4.6.3 console launch per `docs/guidance/godot-tooling.md`):
- **Boss drop cards (`--drop-card-test`):**
  ```powershell
  ./tests/run_tests.ps1 -Check endless -Rendered -Visible -TimeoutSeconds 60 -Arguments @('--endless-probe', '--god', '--limit=25', '--drop-card-test')
  ```
  **Expected result:** At `t = 1 s`, a scaled-down rare Perk leaf fades/slides in on the right edge for ~4.2 s, followed by the Censer Find card (`find_censer` mark in a bone window + "Censer" + "Sickens everyone in sight."), followed by "10 Bones" ("Spent in the Nest between Runs."). Never overlaps the upper-left health mark or lower-right Death Toll. Repeat with `hud_scale = 1.4` in Settings to confirm scaling and clearance.
- **Movement skill slot (`--skill-slot-test`):**
  ```powershell
  ./tests/run_tests.ps1 -Check endless -Rendered -Visible -TimeoutSeconds 60 -Arguments @('--endless-probe', '--god', '--limit=20', '--skill-slot-test')
  ```
  **Expected result:** At `t = 1.5 s`, the Scurry skill slot appears at bottom centre with its woodcut mark, `Right-click` badge (switches to `RB` under `--pad`), draining dark cooldown overlay counting `3 -> 2 -> 1 -> 0.x`, and a brief red flash when ready. Pressing Right-click / RB fires Scurry and restarts the cooldown drain.
- **ESC Perk tokens (interactive playtest / rendered):**
  Pause during a run with Perks held (or `--pause-test --grant=tithe,lash,gnaw,hollow`). Hover each token with mouse and navigate down from `Quit` with keyboard arrows / gamepad D-pad:
  - Tooltip appears beside the token with title, stack count, full explanation, and Evolution/recipe note.
  - Click or Accept expands the full Picker card full screen with full explanation below.
  - `Esc`, `ui_cancel` (Pad B), `pause`, or clicking anywhere closes the expanded card back to the ESC menu (keeping focus on that token and not unpausing the game).

---

## Hooks in files outside the core UI files

- **`scripts/game/lead_rat.gd`: NOT TOUCHED** (zero conflict with the parallel gorge/bosses lane; `HUD` reads `rat.get("movement")` dynamically, which already exists on `scripts/modes/endless/lead_rat.gd`).
- [scripts/modes/endless/movement.gd](file:///C:/Users/Home/Documents/plaag-n1/scripts/modes/endless/movement.gd): added `var cooldown_max := 0.0`, set `cooldown_max = cooldown` in `activate()`, and added `slot_state() -> Dictionary`.
- [scripts/modes/endless/chain_marks.gd](file:///C:/Users/Home/Documents/plaag-n1/scripts/modes/endless/chain_marks.gd): removed the old 1-line `chain.scene.rites.movement.draw_mark(...)` call beside the Lead Rat's crown so the movement ability renders only in the new bottom-centre skill slot.
- [scripts/modes/endless/round.gd](file:///C:/Users/Home/Documents/plaag-n1/scripts/modes/endless/round.gd): added optional `from_boss := false` parameter to `grant_trophy()` to call `$HUD.show_perk_drop(...)` / `$HUD.show_bones_drop(3)` instead of a bare toast; in `_victory()`, calls `$HUD.show_bones_drop(RoundDirector.EXTERMINATOR_BONES)` when the beaten Exterminator had no Trophy.
- [scripts/modes/endless/rites.gd](file:///C:/Users/Home/Documents/plaag-n1/scripts/modes/endless/rites.gd): `_take(t)` passes `t.of_boss` to `scene.grant_trophy(t.perk, t.of_boss)`.
- [scripts/modes/endless/finds.gd](file:///C:/Users/Home/Documents/plaag-n1/scripts/modes/endless/finds.gd): `_take(f)` calls `game.get_node("HUD").show_find_drop(f.kind)` when `f.source in ["exterminator", "journeyman"]`.
- [scripts/modes/endless/church/schedule.gd](file:///C:/Users/Home/Documents/plaag-n1/scripts/modes/endless/church/schedule.gd): `_fallen()` passes `true` as `from_boss` to `game.grant_trophy(..., true)`.
- [scripts/modes/endless/picker_emblems.gd](file:///C:/Users/Home/Documents/plaag-n1/scripts/modes/endless/picker_emblems.gd): `_marks()` supports optional `info.get("inspect", false)` (default `false`, preserving picker behavior) so inspected held Perks don't draw a red "this pick" tally on an unowned stack.
- [scripts/ui/ui_kit.gd](file:///C:/Users/Home/Documents/plaag-n1/scripts/ui/ui_kit.gd): added `"endless_movement"` fallback labels (`"Right-click"` / `"RB"`) to `KEY_FALLBACK` and `PAD_FALLBACK`.
- [tests/run_checks.gd](file:///C:/Users/Home/Documents/plaag-n1/tests/run_checks.gd): added lightweight headless/rendered-safe UI2 assertions inside `check_ui_bits()`.

---

## Art needed

All visuals currently reuse existing art or plain geometric frames (`draw_rect` / `draw_line`) in the existing `Woodcut` / `MenuArt` ink-and-bone palette:

1. **Movement skill slot frame & icons** ([scripts/ui/hud_skill_slot.gd](file:///C:/Users/Home/Documents/plaag-n1/scripts/ui/hud_skill_slot.gd)):
   - *Stand-in used:* existing `Woodcut.STAMPS` (`move_scurry`, `move_burrow`, `move_rooftop`, `move_swing`, `move_swap`, `move_leap`, with `"rat"` fallback) inside a plain `62×62` ink/bone rectangle and a `34+×20` plain keycap box.
   - *Art needed (if Opus wants bespoke woodcut polish):*
     - `skill_slot_frame` (woodcut cut-edge border frame, `64×64` base units at 720p, ready and active/flashed states).
     - Optional higher-detail `64×64` woodcut icons for the six Movement abilities (`move_scurry`, `move_burrow`, `move_rooftop`, `move_swing`, `move_swap`, `move_leap`) if the existing 32–36 px stamps look too small when fitted into the 62×62 slot.
     - Optional hand-cut `skill_keycap` plate (`48×22` base units) for the key/button badge under the slot.
2. **Boss drop card frame for Finds & Bones** ([scripts/ui/hud_drop_card.gd](file:///C:/Users/Home/Documents/plaag-n1/scripts/ui/hud_drop_card.gd)):
   - *Stand-in used:* Perk drops already reuse the authentic `Emblems.leaf_svg` woodcut leaf (`284×450` scaled to `~180×285`). Find and Bones drops currently draw a plain `214×204` dark ink rectangle with bone rim and a `74×74` bone window holding the existing `UiIcons` silhouette (`find_knell`, `find_censer`, `find_hourglass`, `find_rind`, `find_tithe_purse`, `find_plague_cart`, `find_black_candle`, `find_rat_bell`, `bones`).
   - *Art needed (optional woodcut polish):*
     - `drop_card_block` (hand-torn woodcut card silhouette matching `PickerCuts.BLOCKS`, `214×204` base units) and `drop_card_window` (`76×76` cut frame) for Find and Bones drop cards.
     - Higher-resolution woodcut HUD stamps (`72×72`) for the 8 Finds and Bones if desired over the vector `UiIcons` silhouettes.
3. **ESC Perk token hover tooltip frame** ([scripts/ui/menus/gnaw_menu.gd](file:///C:/Users/Home/Documents/plaag-n1/scripts/ui/menus/gnaw_menu.gd)):
   - *Stand-in used:* plain dark ink box (`#191512`) with bone (or red for Cursed) straight border (`~340×120`, dynamic height) and a red highlight rectangle around the hovered/focused token.
   - *Art needed (optional woodcut polish):* hand-cut/torn woodcut tooltip border or corner ornaments if straight borders feel too clean against the gnawed ESC half.

---

## Opus review (2026-12-05)

- Ran: `--endless-check` seeds 43 and 57, the quick suite, the rendered ESC film, `--drop-card-test`, `--skill-slot-test` and a new `--ui2-film` (all hidden, 1920x1080). All pass.
- Fixed: the quick suite failed to compile `gnaw_menu.gd`, which used the `Transition` autoload by name (the quick checks run without autoloads). It now looks it up by path. `hud_drop_card.gd` and `hud_skill_slot.gd` called `get_tree()` outside the tree in the checks; they now test `is_inside_tree()`.
- Added `--ui2-film` (hud.gd): it saves `ui2_*.jpg` frames of the drop cards, the skill slot cooling and flashing, and the ESC token hover and expanded card into the test root. The frames are in `docs/work/ui/ui2_films/`.
- ESC at rest: diffing the rest frames shows the swarm and the heads hold still. The only changes are in the frozen street behind (the water shader, a fading toast, a flame).
- For the FIXES art lane, the stand-ins break the house rule of no boxes: the Find and Bones drop card's plain double-ruled rectangle, the skill slot's square well and keycap box, and the ESC tooltip's ruled box (which also covers the next tokens). Cut them as woodcut shapes, or drop the box and set the words straight on the black.
