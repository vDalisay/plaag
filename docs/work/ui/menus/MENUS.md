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

---

## 6. The swarm at the ESC menu's edge (`escswarm`, gnaw_swarm.gd)

The user's note on `after_1080_esc_10_rest_a`: more small rats along the middle, between
the big ones, and red eyes in the black, thinning the further left they are, and a lot
of them.

### The small rats

The HUD head, at 0.3 of the great heads' size, on a low body cut for the swarm. Each one
is a single print: black body, bone rim lit from the street side only, red mouth.

| Drawing | Pose | Pieces |
|---|---|---|
| Biter, two kin | hunched low, forepaws on the paper, jaws in it. Four drawings: shut, wide, on a scrap, wide (WORRY and TILT: back along its line and a nod, as the heads do) | `swarm_bite0-2` (kin 1), `swarm_bite3-5` (kin 2: slit eye, low ear, torn, scarred) |
| Climber, two kin | reared on the slant, forepaws hooked, hind legs shoving, S tail. Two drawings, scrambling along its line | `swarm_climb0-1`, `swarm_climb2-3` |

They are placed by hand in two tables in gnaw_swarm.gd, set round the great heads (HEADS
at 0.08 to 0.9 of the height):

- **FRONT, 12 rats in front of the heads.** In each notch between two heads there is a
  biter in the street and a climber over it. There are small biters at the great jaws
  and one climber over the top crown. Scales run 0.40 to 0.74 and turns -30 to +30
  degrees. Biters work every drawing or every second one; climbers every second or
  third.
- **BACK, 10 rats behind the heads, half in the black.** They sit in the gaps between
  the skulls (50 to 62 units in, MenuArt's dim 1 print) and deeper (108 to 124 in, dim
  2). Their bone fades into the dark, so they read as more of the horde, not as sprites.
- Each front biter throws its own crumbs of the street on its bite drawing, smaller than
  the heads' scraps.
- No rat may come within CLEAR of the words, the run's marks or the tokens. A rat that
  would is not drawn at that drawing. So small rats near the words step out while the
  black passes them on opening and on closing.

### The eyes

Pieces: `dark_front`, `dark_wide` and `dark_turn` (turned to the street), each open and
half shut (`_h`). Each eye is an almond cut as two arcs meeting in points, the inner
corner dropped.

The `_lit` versions add a slit pupil and what of a face catches the street's light: an
ear's rim, a cheek and a nose, or a snout's ridge. Each is two or three tapering slivers.

- **Count.** About 310 to 360 pairs are placed for a page; EYE_MAX caps it at 900. About
  15 to 20 of them are lit.
- **Density curve.** Pairs are drawn at distance d in from the edge, from EYE_NEAR (34)
  out to the black's whole width. They are accepted with probability
  `exp(-max(0, d - 54) / (0.15 * full))`, times a packs term: 26 round packs of 44 to
  104 units, so the crowd comes in clots with darker gaps.
- **Per 100 units in from the edge**, roughly 100, 130, 60, 30, 5, then 0 to 2.
- **Size and tone.** Size falls from 1.0 to 0.42 as d grows, and tone falls with it.
  Bright pairs are common at the edge and rare inside; the rest print at 0.7 or 0.46.
- **Lit pairs** appear only within 110 units of the edge, at most half the pairs there.
- **Spacing.** Each pair keeps an elliptical spacing, wide rather than tall, scaled by
  its size and its own room (0.8 to 1.7), so the crowd does not settle into rows.
- **Clear field.** No pair comes within 18 units of a word, a mark or a token. Between
  18 and 60 units, fewer and fewer are drawn (each pair's own lot decides). So the eyes
  are gone behind the words and thin out round the marks and tokens.

### Timing (12 fps, gnaw_menu's `_step`)

- **Opening.** Each pair opens on drawing 0 to 4 (near the edge) or 1 to 5 (further
  in): half shut first, then open, so the eyes come in with the black.
- **At rest.** 66 % blink, half-shut-half, every 34 to 120 drawings. 28 % open and shut:
  open 14 to 50 drawings, then shut 8 to 56. 6 % stare.
- **Closing.** Each pair goes half shut and then shut on closing drawing 1 to 3. The
  rats ride the edge out, worrying the other way.
- **Reduced motion.** Eyes are open and still, every rat on its first drawing, no
  crumbs. The menu is there at once, as before.

### Cost

- Every swarm print is cut on the worker pool after the heads, on the first open only
  (gnaw_menu `_bake`), then shelf-packed into one atlas with mipmaps. The prints are
  12 biter and 6 climber prints (the back ones in dim 1 and 2) and the 12 eye pieces.
- **Atlas size.** About 1024 x 1400 at 1080 (about 7 MB with mips) and 1024 x 1940 at
  3440x1440 (about 10 MB).
- **Batches.** The eyes and back rats are one run of textured rects from that atlas,
  drawn under the heads; the front rats are a second run, drawn over them. Nothing is
  allocated per frame.
- **Layout.** The eyes are placed once for each page size (seed 1349, about 5,200
  tries); a resize places them again.
- **Generated file.** `menu_cuts.gd` grows from 466 KB to 630 KB (22 new pieces; every
  old piece is byte-identical).
- **Speed.** The film's timings, before and after, are below. At 3440 the opening ends
  less than one drawing later; the first open's cutting runs beside it on the worker pool.

  | | Open, before | Open, after | Resume, before | Resume, after |
  |---|---|---|---|---|
  | 1080 | 560 ms | 561 ms | 433 ms | 441 ms |
  | 3440 | 572 ms | 638 ms | 459 ms | 494 ms |

### Files touched

- `docs/work/modes/endless/playtest4/menus/src/swarm.py`: new. It cuts the small rats
  (`figure`, `body_bite`, `body_climb`, `lit_edge`) and the eyes (`almond`, `eye_pair`,
  `glint`, `eyes_layers`).
- `docs/work/modes/endless/playtest4/menus/src/look_swarm.py`: new. It previews the swarm
  on paper, on black and half in, and the eye pairs large and at 1080:
  `python -B look_swarm.py out.png`.
- `docs/work/modes/endless/playtest4/menus/src/menus.py`: registers `swarm_bite0-5`,
  `swarm_climb0-3` and `dark_*`.
- `scripts/ui/menus/menu_cuts.gd`: regenerated, with additions only.
- `scripts/ui/menus/gnaw_swarm.gd`: new. It holds the atlas, the layout of the eyes, the
  lids, the rat tables and the drawing.
- `scripts/ui/menus/gnaw_menu.gd`: bakes the swarm's atlas, and draws the back of the
  swarm under the heads and the front over them. It keeps the clear field (`_keep`, plus
  `_stat_rows` and `_token_grid` factored out of `_draw_run`) and adds the small
  biters' crumbs.
- `scripts/ui/menus/menu_film.gd`: six consecutive drawings at rest (`esc_17_beat_0-5`).

Films are in `films/`:

- `before_swarm_{1080,3440}_*` and `after_swarm_{1080,3440}_*` cover opening 0 to 6,
  rest a and c, the beats (after only), resume 1 to 4, Settings opening and closing,
  Quit armed and Quit.
- `after_swarm_1080_r_*` is Reduced motion: beats 0 and 3 are the same picture.
- The most telling are `after_swarm_1080_esc_10_rest_a`, `after_swarm_3440_esc_10_rest_a`
  and `after_swarm_1080_esc_04_open_3`.

### Checks

- `--endless-check`, headless, seeds 43 and 57: PASS (ENDLESS_FLOW 45 checks, 0 failed).
- Quick suite: PASS (CHECKS_QUICK 51 checks, 0 failures).
- `--menu-film=esc` at 1920x1080 and 3440x1440, and `esc,reduced` at 1920x1080, rendered
  on the hidden desktop: `MENU_FILM ok=true` for all three. Every frame was looked at.
- menus.py regenerates menu_cuts.gd byte-identically for every piece that was there.

### Decisions taken without asking

- The small rats are the HUD head on new low bodies, not the great heads shrunk: one
  creature at every size. Kin 2 carries the scarred, slit-eyed variant.
- The rats are set by hand, not scattered. A procedural back rank read as a repeated
  stamp and crowded the top.
- The rats behind the heads use MenuArt's dim prints. Darkening them by modulate printed
  them darker than the page's ink, as black ghosts.
- "A lot" was read as a few hundred pairs in the black, thickest within 200 units of the
  edge. The packs make them clot rather than tile.
- Unlit eyes have no pupil. At 1080 it would be under 2 px; the lit pairs carry it.
- A rat that would touch the clear field is skipped for that drawing rather than moved,
  so the tables stay hand-placed.

### Weak spots

- **First open.** The swarm's atlas is cut after the heads, so on the first open of a run
  the small rats and eyes join one or two drawings late; the opening film shows them
  from `open_2`. Later opens are instant.
- **Rats stepping out.** Near the words, small rats vanish for the drawings in which the
  edge is close to the words, on opening and on closing. It is fast, on the beat, and
  keeps the words clear, but it is a pop rather than a move.
- **At 1080 the band of eyes is narrow at mid height.** The marks sit 150 units from the
  edge there, so the clear field leaves a strip of about 100 units. Above and below the
  marks, the eyes run on to the left.
- **Lit pairs are few** (15 to 20) and some sit under the heads' necks or the back rats.
  The ear and snout rims show only where the black is open.
- **The eyes are red only.** There is no bone glint in the eye itself, so at 1080 the
  far, small pairs read as red flecks rather than eyes. That is intended for the fade,
  but they are not drawn as eyes.
- **No `gnaw_swarm.gd.uid`.** The headless and rendered runs did not make one, and none
  was hand-written. The editor will add it on its next scan.
- **Films weigh about 70 MB** (before and after, at both sizes).

---

## 7. The title after playtest 4 (`title2`)

The user, after the playtest: the tree and crows look goofy, the bells look bad, the sea
of rats is too fast, and the Lead Rat looks fat instead of mean, lean and strong. The
moon, the Hanged King, the layout and the menu words are as they were.

### The tree and the crows (title_cuts.py)

- **The tree** is one black oak, cut by `tree_layers()` from `oak_parts()`: a buttressed
  trunk with three roots, crooked limbs that bend at hard elbows and taper to points or
  break off jagged, crooked twig fingers (`twig_hand`), and the gallows limb bent under
  the King's rope with three turns cut across it. The light is bark slivers on the
  moonward side of each limb (`Bough.bark`), a split knot in the trunk, splinters at the
  torn ends, and a broken rim only where an edge faces the moon and lies outside its
  disc (`moon_rim`). Not rimmed as a piece: the moon and the night are its ground.
- **The crows** are ravens: heavy beaks, a ragged wedge tail, scaled legs gripping the
  bough. Perched, `crow_perch0` hunches, `crow_perch1` caws (thrown forward, the red
  gape, five drawings in every CAW_EVERY = 90), and `crow_perch2` mantles, its wings
  arched over the bough like a cloak with the primaries hanging in splayed fingers.
  PERCHES now carries each crow's drawing and facing; `perches()` reads the boughs' tops
  so the feet sit on the wood. In flight (`crow_fly0-3`), seen from below: five splayed
  primaries, the arm to the wrist, a ragged trailing edge. The names, box and facing
  that transition.gd uses are kept.

### The bells (title_cuts.py `bell_layers`, `belfry_layers`)

- A bronze bell in profile: flat crown on its canons, round shoulder, long waist flaring
  into the thick sound bow, turned-out lip, the clapper's flight in the mouth. It hangs
  from a squared oak headstock wider than the shoulder, strapped with iron, the gudgeon
  end-on at the pivot, a lever out to the rope's side. The swing is in the picture, so
  the bell is seen along its axle.
- The Vigilance eye is gone from the waist. On Play the bells are struck
  (`bell_struck`, was `bell_open`): the flight thrown against the bow, the band lit.
- The rope is ink, tied at the lever's end (BELL_TIE 30, -3). BELL_S 0.95 to 0.9 so the
  swung lip clears the jambs.
- The belfries are stone: voussoirs and a broken extrados round each pointed arch,
  heavier on the moon side, quoins at the jambs, a lit sill, and a frame head across
  each opening that the bells hang from. They are cut on their own seed after the city,
  so every roof, window and streak of the city is as before.

### The hill's pace (title_page.gd)

Still 12 drawings a second. New constants hold the pace:

| | Before | After |
|---|---|---|
| A climber's drawing held (CLIMB_HOLD) | 2 (Play surge 1) | 6 (surge 3) |
| Heave, radians a drawing (HEAVE_RATE) | 0.55 | 0.18 |
| Eyes opening by themselves (EYES_EVERY) | 3 every drawing, open 14-44 | 3 every other drawing, open 28-88 |
| Half-lidded drawings at each end of an open eye | 1 | 2 |
| Creepers: whole way, gallop step (CREEP_HOLD) | 520, 3 | 1040, 6 |
| Front rats' twitch (TWITCH_HOLD) | every drawing | every other |
| Ripple toward a menu word | 1 + d/95 late, held 14-43 | 2 + d/48 late, held 28-87 |
| Front rats' look | 20 + 6k | 40 + 12k |

Creepers, eyes and twitches are at half. The climbers and the heave are at a third: the
first half-speed film still shimmered, and with 2600 rats the hill shimmers at any pace.
Reduced motion is unchanged: the hill holds still, and only state changes (an eye
shutting, a front rat's look ending) show at its once-a-second redraw, as before.

### The Lead Rat (lead.py `lean_body_layers`, `lean_figure`)

- The same HUD head (head.py) and crown on a new body, long and low, crouched to spring.
  He has a deep narrow chest and the belly drawn up under the loins. The shoulder blade
  and the pelvis stand out of a bowed back, with the spine's knobs along it (`knobbed`).
  Six ribs, uneven in length, spacing and width, spread with the breath; one is broken.
  Hard haunches stand over long hind feet. The forelegs are sinewy, the far one lifted
  and reaching. The claws are long, hooked and bone. The hackles rise higher when he
  hisses.
- The tail is whip-thin, about 290 units long. It runs down the back of the hill and lies
  along it behind him; the curl that touched the right belfry is gone.
- Twelve drawings as before: four head turns, each at rest, breathing (`b`) and hissing
  (`h`). The head is set at LEAN_NECK, tilted 10 degrees up before the turn.
- He stands on the peak by the point under his belly (LEAD_FEET 74, 116), so his paws
  grip the slopes on both sides. LEAD_S went from 1.42 to 1.38 to keep the snout clear
  of the King. LEAD_BOX is now [-154, -24, 328, 182].
- The Telling is untouched. `lead.figure`, `menus.LEAD_FEET` and `menus.LEAD_NECK` are
  the old body's, and story.py places its rat by them. story_cuts.gd was not
  regenerated.

### Files touched

- `docs/work/modes/endless/playtest4/menus/src/title_cuts.py`: new; the tree, the crows,
  the bells and the belfry stone.
- `docs/work/modes/endless/playtest4/menus/src/look_title2.py`: new. It composes the
  title from title_page.gd's constants without the engine: `python -B look_title2.py
  title out.png [W H] [turn] [h]`, and `pieces out.png px name...`. The bells are drawn
  unswung and without ropes, and the heap is a simplified one. Use it for cutting; the
  film decides.
- `docs/work/modes/endless/playtest4/menus/src/menus.py`: the tree, crows, bells and lead
  pieces are now drawn from the above, and the city returns the belfry layers. `twig()`
  and `king()` stay for story.py. `TREE_PERCHES` is gone.
- `docs/work/modes/endless/playtest4/menus/src/lead.py`: adds the lean body and figure;
  `figure()` is unchanged.
- `scripts/ui/menus/menu_cuts.gd`: regenerated, about 630 KB to 691 KB. Only `tree`,
  `crow_*`, `city` (layers appended), `bell`, `bell_struck` and `lead_*` changed.
- `scripts/ui/menus/title_page.gd`: perches, caw, bells (rope, struck drawing), the
  hill's pace constants, and the Lead's scale and anchor.
- `scripts/ui/menus/menu_film.gd`: eight consecutive drawings at rest
  (`title_05_beat_0-7`).

Films are in `films/`:

- `before_title2_*` and `after_title2_*` at 1080 and 3440: rest a to c, the eight beats,
  focus on each word, Play before and its first three drawings.
- `*_1080_r_*` is Reduced motion.
- The most telling are `after_title2_3440_title_02_rest`,
  `after_title2_1080_title_13_focus_b`, `after_title2_1080_title_21_play_00` (struck
  bells) and `after_title2_3440_title_12_focus_b`.

### Checks

- `--endless-check`, headless, seeds 43 and 57: PASS.
- Quick suite: PASS (run after each item).
- `--menu-film=title` at 1920x1080 and 3440x1440, and `title,reduced` at 1920x1080,
  rendered on the hidden desktop: `MENU_FILM ok=true` for all three.
- Frame times did not change. MENU_TITLE_FRAME average 16.08 ms at 1080 and 16.12 ms at
  3440, against 16.07 and 16.10 before. Heap draw p50 is 3.48 and 3.54 ms, against 3.50
  and 3.61.
- Every frame was looked at: the title frames at full size or in native-size crops, the
  play-out and Settings frames on contact sheets. Reduced motion's eight beats are one
  picture until the once-a-second redraw.

### Decisions taken without asking

- The bells lose the Vigilance eye: a drawn eye on a bell is a cartoon eye. Play now
  strikes them instead of opening it.
- The rope went from red to ink: red is for blood, mouths and our eyes.
- The bells swing in the picture, seen along the axle, so the headstock and lever read
  as one oak beam on a frame head behind them. A face-on yoke would have to swing toward
  the viewer, which these flat prints cannot do.
- The lean body is for the title only. The Telling's plates 7 and 8 keep the old
  figure, because regenerating story_cuts.gd would have reached into another page.
- The climbers and the heave went to a third, slower than the brief's half. The brief
  allowed it if the hill still read busy.
- The circling crows' rounds are unchanged; they pass in front of perched crows now and
  then, as birds do.

### Weak spots

- **The Telling's Lead Rat is still the fat one.** If the user wants one figure
  everywhere, plates 7 and 8 need the lean body and a regenerated story_cuts.gd.
- **Circling crows cross the perched ones** at the crown and the gallows limb's end. The
  cluster at the top of the tree is busy in some drawings.
- **The struck bell is quiet.** Only the clapper moves and the band lights; at 1080 the
  change is small. That is intended (no sound lines), but it may not read as a ring.
- **The stone ring is regular.** The voussoirs are near-even wedges, as an arch is; one
  stone missing or cracked would break it.
- **Bone share.** With the 1.7 rim, the lean rat is about 28 % bone and the bells 27 %;
  inside the rim the light is in slivers, but the rim round a long tail and thin legs
  counts.
- **The pace was judged from stills.** Eight consecutive drawings and a pixel count
  (about a third less change a drawing, with the heave's drift dominating) cannot show
  how the hill feels moving; the user's eye decides.
- `docs/work/modes/endless/nest2/src/look_title.py` named `menus.TREE_PERCHES` and an
  old `TOWERS` shape. It was already broken before this lane and is still broken.
