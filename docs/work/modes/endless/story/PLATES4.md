# PLATES4: crows, Lead Rat and plain moons

The user asked for three things: "Improve the crows and the lead rat in the plates. Also
the moon more simple not striped". An earlier redraw of the whole set was turned down, so
this pass changes only those three things. Every plate keeps its composition, caption,
timing, type and other art. All changes are in `src/story.py`; `story_cuts.gd` is
regenerated from it, and `story.gd` uses the new piece names.

## What changed, plate by plate

- **The moon, plates 4 to 8.**
  - Each disc is now plain bone. It keeps its size, its knife-cut edge and its ray
    fringe.
  - The horizontal knife-line fill is gone. In its place are three or four short limb
    slivers that taper (`quiet_marks`).
  - Plates 5, 7 and 8 share `plain_moon()`. It uses the same seeds as `menus.moon()`, so
    the disc and the rays land exactly where they did.
  - Plates 4 and 6 have their own discs, and each got the same treatment.
  - The non-moon hatching is unchanged: the water and ash lines on plate 4 and the grass
    and ground on plates 7 and 8.
- **Plate 4.** The old smoke was the stripes drawn closer together, so without the stripes
  it had to be cut as a shape of its own.
  - It is now a single black column rising from the keep's broken top. It is narrow over
    the flames and widens in a slow S as it climbs.
  - Three of its billows each carry one bone curl.
  - The pole, banner, keep, flames, water and circlet are unchanged.
- **Plates 5 and 6, the crows.** The crow is new (`crow_layers`) and is drawn in the
  Colony's and the title's crow language:
  - a flat crown and a heavy arched beak with a hooked tip and a bone gleam;
  - one hard diamond glint for the eye and ragged throat hackles;
  - a breast furred jagged;
  - the picker's ragged wedge tail, and three splayed primaries;
  - a red gape when it caws.
  - Plate 5: the two perched crows use it as `p5_crow0` and `p5_crow1` (the second is
    cawing). They are a little larger than before (×0.72 of the perch scale, was 0.62)
    so they read at 1080.
  - Plate 6: the same crow, turned, holds the king's eye in its beak. The eye is a bone
    ball with an ink rim and a black iris, and the upper beak closes over it. A red thread
    runs from the eye to the socket. In the third pose it raises its wing, which is the
    picker's.
- **Plates 7 and 8, the Lead Rat.** The rat is now the same creature as the HUD health
  mark: a black head with a jagged ruff, a long hard snout, and a small black ear laid
  back with a bone crescent. Its features:
  - a bone-ringed eye; the pupil is black at first, and becomes a red iris with a slit
    once it has eaten the stone;
  - curved bone incisors (`chisel`), a red open mouth and bone whiskers.
  - It is no longer furred all over; only the ruff and back are jagged
    (`rat_head_layers`, `hard_body`).
  - The poses are unchanged:
    - on plate 7 it sits, bites the red stone beside the fallen crown, and gulps it;
    - on plate 8 it rises with its mouth open.
  - The body pieces are `p7_body0` and `p7_body1` (breathing), and `p8_sit`, `p8_rise0`
    and `p8_rise1`.
  - The small rats around it (`p8_kin`) are cut the same way: black and jagged, with a
    laid-back ear, a bone eye and one tooth.
  - The title page's own rats and crows (in `menu_cuts.gd`) are not touched. The story
    now has pieces of its own, because `menu_art.gd` looks up the title's names first.

## Checks

- `--menu-film=story --seed=43` passes at 1920x1080 and 3440x1440, and `,reduced` at
  1920x1080.
  - Plates print in 0 to 1.35 s, as before (up to 1.8 s in the reduced run).
  - The Telling takes 36.9 s at 1080, 37.35 s at 3440 and 29.9 s reduced.
- `--endless-check --seed=43`: 41 checks, 0 failed.
- Quick suite (`./tests/run_tests.ps1`): CHECKS_QUICK 18 checks, 0 failures.

## Films

`films4/`, every frame from the engine and in the cold palette:

- `contact_1080.jpg`: all eight plates after the change.
- `before_after_1080.jpg` and `before_after_3440.jpg`: the changed plates, before above
  after.
- `before_<res>_<plate>.jpg` and `after_<res>_<plate>.jpg`, at 1080 and 3440, for
  `plate4_daughter`, `plate5_hanged`, `plate6_eyes`, `plate7_rat_stone`, `plate7_gulp` and
  `plate8_rat_rose`.

## Weak spots

- The plate 5 crows are still small figures on a large plate. They read as crows, but
  only just at 1080.
- On plate 6 the crow's own eye glint is small next to the held eyeball.
- The plate 4 smoke is a hard cut silhouette, heavier than the old smoke was in the
  stripes.
- Plates 1 to 3 still use knife-line light: the land on plate 1 and the star's disc on
  plate 2. They were out of scope, so the set now mixes plain moons with striped light on
  the first three plates.
