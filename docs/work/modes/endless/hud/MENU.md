# HUD and menu pass (Opus art lane, 2026-12-05)

This pass carries out five things the user asked for after playtest 4:

- the Blight tail joins the health mark's head;
- the rat counter sits under that head;
- the lower right shows only the total;
- the picker's actions get proper icons;
- the title's bells are redrawn.

It was checked at 1920x1080 and at 3440x1440.

## What changed

### 1. Blight is the Lead Rat's own tail

The tail now comes out from behind the health mark's ruff. It loops up round the back of the skull and behind both ears, then runs on along the top of the page as before, to the level's number.

- **The loop.** It is one print, cut ring by ring in the same way as the run's parts. Its source is `src/loop.py`, which writes `scripts/modes/endless/meter_loop.gd`.
- **The growing tail.** It starts where the loop ends, at page units (146, 22). Its wave is still at the joint, so the two never part.
- **The rim** is red now, as the HUD's is, and not bone. During the two-drawing red flash at a level it turns bone. The track ahead of the tip is a red line with an ink heart.
- **Drawing order.** The meter is drawn under the HUD marks (`hud.gd add_mode_control(control, under)`), so the head stands in front of its own tail.
- **The head moved** from (16, 14) to (32, 20). This keeps the loop 12 units clear of the page's edge. `hud_marks.gd` keeps the new position as `HEAD_AT`, and `loop.py` is cut for it. If one changes, change both.
- **Unchanged:** the level number, the "+N" sign, the fill and the banked-level drops.

### 2. The Colony's count and the bell under the head

- The rat and its count stand under the health mark's head, at `HEAD_AT + (4, 166)`, with the "+N" birth pulse beside them.
- The Vigilance bell and its "AD 563" year stand under those, at `HEAD_AT + (10, 205)`.
- The lower left is empty now. Endless never shows the Pestilence and Bones rows there.
- **Keep-clear zones.** The edge arrows in `world_overlay.gd` and the rite marks in `rite_marks.gd` keep out of the HUD's corners. Their top-left zones are a little taller now (0.40 and 0.37 of the screen's height). Their bottom-left zones are gone.

### 3. The lower right: one number, the Death Toll

`chain_marks.gd` now cuts only the Death Toll: large, with the skull before it that snaps at every death. The Chain's own figure, its name, its links and its fuse are gone.

The Chain is still gameplay, so the toll shows it in four ways:

- It warms from ink through two embers to red as the Chain climbs its tiers.
- It punches at each tier reached.
- It shakes for a moment when a Chain of tier 2 or more breaks.
- On the hundreds it flares red and swells.

The Chain is still shown in three other places:

- The plates' skulls still stamp over the toll from the fourth tier (`ChainMarks.height()` now gives the toll's height).
- The results still show the Longest Chain.
- The pause menu still shows the Chain.

The Lead Rat's crown is still drawn here.

### 4. Icons for Reroll, Skip and Banish

The picker's motifs (`picker/src/actions.py`) gain three icons, each cut before its word, with the words kept:

- **Reroll:** a rat that runs round after its own tail, seen from above, with red eyes.
- **Skip:** a rat that leaps a knocked-over Perk leaf, with a red eye.
- **Banish:** a Perk leaf burning from its corner. The fire is red with a bone heart and an ink rim, and ash flies off it. There are two drawings of the flame.

They print like the title page's rats: black, light fur cut into them, a bone rim.

How they behave:

- An icon is dimmed until its action has focus.
- With focus, the Reroll rat runs round a step at a time.
- The Banish flame flickers with focus, and while Banish is armed.
- None of them moves when motion is calm.
- Each is drawn 52 page units square (`picker.gd ACTION_MARK`) and prepared with the hand.

**Regenerating:** `python -B export.py` in `picker/src` rewrites `picker_cuts.gd`. As before, the regenerated `"fork"` line differs from the committed one, so restore that line from git after a regeneration.

### 5. The title's bells

- **The bells.** Each is a great bell cut in the HUD bell's language: black, with a rolled lip, the clapper hanging under it, and the Vigilance eye on its waist. The eye is shut with its lashes at rest and opens red when Play is chosen (`bell` and `bell_open`).
  - The bell hangs from a headstock whose ends rest where the belfry's arch springs.
  - The knife's light is on the moon's side. The right bell is the left one mirrored, so its light faces the moon too.
- **The belfries.** They are wider now and stand out over their towers on a ledge.
  - Each has a pointed opening. The light seen through the opening is cut in rows, as the moon is.
  - A broken line of moonlight runs down each belfry's near side, so the tower stands out of the night.
  - The old small bone slots are gone.
- **The rope** is still red, tied at the headstock's end, and hangs out over the sill.

Source: `playtest4/menus/src/menus.py` (`great_bell`, `TOWERS`, `OPENING`, `bell_pivots()`), which writes `menu_cuts.gd`. `title_page.gd`'s `BELLS` must match `bell_pivots()`.

## Films (`films_menu/`)

Every frame is in pairs, `before_*` and `after_*`, at 1080 and 3440. The HUD film is `scripts/ui/hud_menu_film.gd`, run with:

```
--endless-probe --god --seed=43 --limit=900 --vfx-film=1 --vfx-script=res://scripts/ui/hud_menu_film.gd --vfx-scenes=early,late,picker
```

The title film is `--endless-probe --menu-film=title`.

| Frames | What they show |
|---|---|
| `early`, `early_rest` | The start of a run: 4/4 health, "1 +3", the bell tolling, a toll of 41 |
| `late`, `late_rest` | A big Colony, the Exterminator up, the gorging frame, the toll in red at Chain tier 4 |
| `late_level_0..3` | A level reached: the whole tail red with a bone rim, then shed |
| `picker`, `picker_reroll`, `picker_banish`, `picker_skip` | The picker with each action in focus |
| `title_02_rest`, `title_12_focus_b` | The title at rest |
| `title_21_play_00` (after only) | The bells' eyes open red at Play |

The most telling are:

- `after_3440_early.jpg`
- `after_1080_late_level_0.jpg`
- `after_3440_picker_banish.jpg`
- `after_1080_title_02_rest.jpg`
- `after_1080_title_21_play_00.jpg`

## Checks

All passed:

- `--endless-check --seed=43`: 45 checks, none failed.
- `--endless-check --seed=57`: 45 checks, none failed.
- Quick suite (`tests/run_tests.ps1`): 18 checks, none failed.

## Weak spots

- **The tail's notches.** The loop's bone notches are as even as the run parts' are (from hud2). They read as a regular tick pattern, not cut fur. Breaking them up means re-cutting `meter_cuts.gd` and `loop.py` together.
- **On a dark street the tail almost goes.** On the black gorging frame, the loop survives by its red rim alone.
- **The Chain is now felt, not read.** From tier 4 the whole toll and its skull are red. That is more red than the style's one or two spots, the same as the old red Chain number. A player who wants the exact Chain length must open the pause menu.
- **Banish's flame stays red when dimmed.** This sets Banish apart as the destructive one, but it pulls the eye a little even while another action has focus.
- **Small icons.** At 1080 the icons are about 40 px. The Skip rat and its leaf are the smallest read of the three.
- **The bright openings.** The belfry openings are two bright shapes beside the moon, larger than the old slots. The left one's rope crosses the sill and hangs over the black tower, where its red is quiet.
- **No .uid files yet.** Godot made no `.uid` files for the new scripts (`meter_loop.gd`, `hud_menu_film.gd`) in headless or test runs. The editor will make them on its next import, and they should then be committed.
