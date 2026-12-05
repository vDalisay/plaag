# Menus handover (`menus`)

Opus art lane after playtest 4: the ESC menu and the Settings page cut as woodcuts, the
title's Lead Rat drawn again after the HUD health mark, the Telling's red words looked
at. Mid-lane the user added: "in the story art and the main menu art i dont like how the
lead rat has its head seperate from the body, make it a uniform design." The Lead Rat is
now one print everywhere it stands whole (title hill, Telling plates 7 and 8).

Branch `menus`, cut from horde at dff607c, on top of the ui-bits lane (colour picker,
hex fields, the Telling's red reveal). No menu flow, settings value or save changed.

Films: `films/before_*` and `films/after_*`, at 1920x1080 (`_1080_`) and 3440x1440
(`_3440_`). Names follow the film's own shots (`esc_*`, `title_*`, `story_*`,
`r_story_*` for Reduced motion).

---

## 1. The Lead Rat as one figure

`docs/work/modes/endless/playtest4/menus/src/lead.py` (new) cuts the whole rat once, and
both generators use it (menus.py for the title, story.py for the Telling):

- **Head:** the HUD health mark's head itself. `head.py` reads `health_parts.gd`'s JAW
  parts and poses them as `health_jaw.gd` does (jaw open, nod, eye, tongue, whisker
  drawings), so the snarl, the teeth, the torn ear and the eye are the HUD's, not a copy.
- **Body:** the hard body the Telling already had (black mass, fur cut at the back and
  belly, bone slivers along the top), with a ruff of gouges over the shoulders.
- **Neck:** a furred black mass from nape to throat joins them, with cuts running from
  the head's fur down into the shoulders. The head is scaled to the body
  (`FIG_K = 0.34`, the same knife width as the body) and turned about the neck.
- **One rim:** `build()` lays one 1.7-unit bone rim under the union of the whole figure,
  then the knife. There is no seam, no collar line and no second outline round the head.
- **Turns are baked in**, one piece per drawing, so nothing is rotated at run time and
  nothing comes apart.
- **Crown** (title only): `crown_at()` set on the head, tilted with it, the only yellow.
- **Red:** the mouth (the HUD's), and in the Telling the eye after it has eaten.

### The title (menus.py `lead_0..3`, `lead_0b..3b`, `lead_0h..3h`)

- 12 drawings: four head turns (-6, -11, -16, -21 degrees, one for each title entry in
  focus), each at rest (jaw open 52), on the breath, and hissing (jaw 66, a nod, eye
  narrowed, whiskers back).
- `title_page.gd` picks the turn from the entry in focus. It hisses as before, and it
  breathes every 7 steps at 12 fps, held still under Reduced motion.
- The ±1° head boil is gone, since the head can no longer move apart from the body.
- They are baked at 1.15 oversample (it was 1.4), so twelve fit where four did.
- The heap and its single atlas batch are untouched.

### The Telling (story.py)

- **Plate 7, the starved rat that eats the stone:** `p7_rat0/0b` (sits, looking out),
  `p7_rat1/1b` (turned to the stone), `p7_rat2` (biting, the stone between its teeth),
  `p7_rat3` (gulped: lump in the throat, a red streak, the eye gone red). The breath
  drawings are only for the two waiting poses. The stone in the grass is drawn after the
  rat until it is picked up.
- **Plate 8, the rat that rises:** `p8_rat0` and `p8_rat1` sit (red-eyed); `p8_rat2` is
  half risen; `p8_rat3` is risen, arms up, jaw open.
- Both plates keep their 12 fps steps and their timings (`RAT7_POSES`, `RAT8_POSES`).
  Reduced motion holds the same drawing it held before: plate 7 gulped, plate 8 risen.
- `story_cuts.gd`: only the rat pieces changed (10 out, 10 in, every other piece
  byte-identical; checked with a diff of the generated file). The `NECK` const is gone.

Films (rat): `after_*_title_02_rest`, `after_*_title_1[123]_focus_b`,
`after_*_story_7_1_0[0246]`, `after_*_story_8_1_0[025]`, `after_*_r_story_7_1_01`,
`after_*_r_story_8_1_00`, against the `before_*` of the same names.

---

## 2. The ESC menu (gnaw_menu.gd)

| Part | Before | Now | Cuts |
|---|---|---|---|
| The gnawing rats at the torn edge | soft profile heads | the HUD health head in three jaw drawings (shut, wide, on a scrap), two kin (the second slit-eyed, ear low, torn, scarred). The rim is cut away on the mouth side so the teeth bite into the street. Scraps fly from the bite | menus.py `gnaw0..5` |
| Death Toll | "Death Toll" over 1,349 | HUD toll skull + woodcut figures | `mark_toll`, `Woodcut.plain` |
| Chain | "Chain" over 23 | two links, the last red, + figures | `mark_chain` (from chain_marks.gd's link path) |
| Time | 12:36 in type | hourglass + woodcut 12:36 | `mark_glass`, the new `:` glyph |
| Perks | leaves with name and text | tokens: the leaf's window and emblem (glory when rare, red frame when cursed), stacks tallied under it, no words | `token_svg()` |
| Focus | three straight wedges | the red claw: three hooked gouges, fat a third of the way down | `MenuArt.claw` |
| Armed (End the run? / Quit?) | red word | red word + a red gash cut under it | `MenuArt.gash` |

Woodcut figures have no thousands comma (1349). There is no currency on the ESC page, so
none was added.

Films: `after_*_esc_10_rest_a`, `13_armed` (End the run armed),
`14_settings_focus`, `15_focus_endrun`, `16_focus_quit`, `70_quit_armed`.

## 3. Settings (settings_panel.gd), shared by the title and the ESC menu

- **Section marks:** a rat's paw points at "Settings" and a red-clawed one at "Palette"
  (menus.py `mark_paw`, `mark_paw_red`). Baked on the worker pool, never headless.
- **Slider handles:** an incisor stands at the value (root down, bevelled tip, a black
  nick down its face). The fill is a gouge, fat where the knife went in and thinning
  toward the tooth. The groove is unchanged.
- **Swatches and pigments:** blocks cut with four strokes (sides off true, corners
  chipped). A swatch has a broken bone rim, so the Ink swatch still reads on black.
- **Focus inside a row** (swatch, hex, strip, pigment): a small hooked red nick
  (`MenuArt.nick`). **The row in focus** gets the red claw.
- **Percent figures** are woodcut digits (`Woodcut.plain`, bone in focus, grey
  otherwise), with the new `%` glyph. The hex underline is a knife slash.
- **The picker** (still on CanvasLayer 130, in live colours, so it shows true sRGB):
  - a black block torn round its edge, with a bone line cut inside it and broken at
    the corners;
  - a hand-cut ring cursor, black round white, so it reads on any colour;
  - two notches pointing in at the hue;
  - a red nick over whichever field has focus.

Films: `after_*_esc_50_settings` (Screen shake), `51_slider`, `52_toggle`, `53_inks`,
`54_back`, `55_swatch`, `56_hex`, `57_strip`, `58_reset`, `59_picker_sv`,
`59_picker_hue`. The picker is open on the Red row.

## 4. The title (title.gd, title_page.gd)

- The Lead Rat, as in section 1.
- The claw at the word in focus is now `MenuArt.claw`.
- Nothing else changed.

## 5. The Telling (story.gd)

- The red heavy words were the regular weight in the dark red, about 2.4:1 on the black.
  They read, but thin. They are now thickened in their own red (`HEAVY_WEIGHT`, an
  outline of 3 in the same colour: no halo, no glow).
- The 12 fps shiver (`SHIVER`) is unchanged, and they still stand still under Reduced
  motion.
- The hold-to-skip claw uses `MenuArt.claw`.
- Rat plates: as in section 1.

Films: `after_*_story_1_1_03`, `4_1_03`, `7_1_06`, `8_1_05` (red words),
`after_*_r_story_*` (still).

---

## Files touched

- `docs/work/modes/endless/playtest4/menus/src/`:
  - `lead.py`: new, the one-print Lead Rat.
  - `head.py`: new, the HUD head's parts and poses.
  - `look_fig.py`: new, a preview sheet of `lead.figure` drawings.
  - `menus.py`: lead, gnaw and marks.
  - `look.py`: its preview follows the new lead.
- `docs/work/modes/endless/playtest4/nest/src/nest.py`: takes the old lead pieces from
  `menus.BORROWED`, so it still runs. The committed `nest_cuts.gd` comes from
  `nest2/src/nest2.py`, which does not use menus.py, and is untouched.
- `docs/work/modes/endless/story/src/story.py`: the rat plates use `lead.figure`.
- `scripts/ui/menus/menu_cuts.gd`, `story_cuts.gd`: regenerated.
- `scripts/ui/menus/menu_art.gd`: `claw()`, `gash()`, `nick()`.
- `scripts/ui/woodcut.gd`: the `:` and `%` glyphs, and `plain()` (rimless figures for
  the black page).
- `scripts/ui/menus/gnaw_menu.gd`, `title_page.gd`, `story.gd`, `scripts/ui/title.gd`,
  `scripts/ui/settings_panel.gd`: as above.
- `scripts/ui/menus/menu_film.gd`: the ESC film also shoots End the run and Quit in
  focus, and every Settings part and the picker.

To cut again, with PYTHONPATH set to `docs/work/modes/endless/picker/src`:

- `python -B menus.py` from its folder writes menu_cuts.gd;
- `python -B story.py` writes story_cuts.gd;
- `python -B look_fig.py out.png 2.4` previews the rat.

Both generators are deterministic.

## Checks

- `--endless-check`, headless, seeds 43 and 57: PASS (ENDLESS_FLOW 45 checks, 0 failed).
- Quick suite: PASS (CHECKS_QUICK 51 checks, 0 failures).
- Films (esc, title, story, story,reduced) at 1920x1080 and 3440x1440, rendered on the
  hidden desktop: `MENU_FILM ok=true` for all 8 runs, every frame looked at. The ESC
  film's checks pass: End the run asks twice, Resume, Settings opens and closes, the
  picker opens on a Palette row and closes to its swatch, Quit goes to the title.
- menus.py and story.py regenerate their files byte-identically.

## Decisions taken without asking

- The Lead Rat's head is the HUD health mark's own parts, so the three show one creature.
- The title's head boil was dropped rather than faked on a whole figure; the breath and
  the turn toward the entry in focus carry the life.
- Perks on the ESC page are tokens with no words ("almost no words").
- The Settings section mark is a rat's paw: bone for Settings, red-clawed for Palette.
- The heavy words were thickened rather than recoloured: the red stays the Palette's
  red, which the player can change.

## Weak spots

- **The Nest's Lead Rat was not redrawn.** That is the crowned rat in the hub of
  nest2.py, and the old playtest4 nest.py, which borrows the old head-on-body pieces
  from `menus.BORROWED`. The user's note named the story and the main menu. If the Nest
  should match, it can take `lead.figure` next.
- **Stale previews.** `nest2/src/look_title.py` still asks for `lead_body` and
  `lead_head`. It was already broken at dff607c (`menus.TOWERS` gained a value), so it
  was left alone.
- **Perk tokens have no words.** On the ESC page a Perk is told by its emblem alone. Its
  name is on its leaf in the picker.
- **Small tally marks.** The tally under a token is about 2 px a stroke at 1080, on the
  edge of the size rule.
- **The picker's edge.** Its black block is the live Ink on a page of the same black,
  so its edge reads only by the bone line cut inside it. It was a grey hairline before.
- **Heavy words.** At 1080 the thickened letters of "stone" just touch.
- **Title textures.** The 12 drawings are separate textures: about 17 MB with mips at
  1080, and about 30 MB at 3440x1440.
- **Red in the gnawing heads.** They carry the HUD's red mouth, five of them down the
  edge. It is more red than the old heads, but each is one spot.
