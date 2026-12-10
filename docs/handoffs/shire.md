# The Shire (2026-12-09)

Built from docs/plan/shire.md (decision docs/adr/0011). Branch `claude/shire-30aa96`, started at bd38c37a. Art and code by Opus. Not merged into horde.

## What was built

- **The Shire scene**, `scenes/modes/endless/shire.tscn` with `scripts/modes/endless/shire/shire.gd`. It has the district's own nodes (environment, sun, follow camera with the page overlay in four inks), the real Endless Lead Rat with its woodcut figure and crown, and the real Colony sim (`shire_colony.gd`, Endless's colony whose Surge has the gnawed threshold as its one target). No enemies.
- **The look: a printed scroll** (the user's decision of 2026-12-09, after seeing the first 3D field build; their reference is `docs/reference/woodcut/shire_scroll_map_by_the_user.png`). The first build, with field streets and 3D thresholds, is commit f9718f50; this build replaces its look and keeps its behaviour.
  - `shire_scroll.gd` cuts the whole scroll as one SVG in metres of the ground. It is rasterized at 56 px/m in 4 × 2 tiles and laid flat, unshaded, on the ground, so the page pass prints it in our inks. Nothing is rasterized headless.
  - The scroll: cold pale paper (`#e0effb`; the page pass's paper set to 224, 239, 251, with no edge burn and a black background), rolled ends with shading strokes and curls, and top and foot torn black with chips.
  - The landmarks, each a vignette standing up from its foot toward the north on a pale rise of ground, its front brushed black on both sides of the road coming in. Redrawn on 2026-12-10 after the user found the first pictograms bad, closer to their concept: buildings in three-quarter view (`_house3`, `_tower3`, `_wall3`), each with its gable end lit and edged black, its long side in shade, a black roof with the light caught in slivers, and eaves cut square. Edges are roughened (`_rough`), and strokes taper (`_brush`, `_sliver`).
    - Town: a walled city, its wall curving round to the gate tower with its black arch (the door). Behind it are the black keep with a lit high tower, a coned tower, a spire with pinnacles and crowded roofs.
    - Harbour: a village on the quay with a tower with a pyramid roof, houses, two market stalls, a hall whose great black doors are the door, a jetty and a boat with her sail lit.
    - Plague Pits: a church whose gable front carries our red cross, running, and a black cross on its apex. Its nave runs back lit, with tall black windows. Around it are a chapel house, a dark annex, cypresses and graves.
    - Countryside: a farmstead with a forked bare tree, two houses, a stook cut with light and a fenced yard.
    - Abbey: ruins with a broken tower, its window open high, lit wall faces with black arches, a broken arcade and rubble. It stays under ink until its streets exist.
    - Nest: a grassy bank with the burrow's black mouth, a paper lip and bones in the spoil.
    - Starstone: a large red stone, shaded black on the east, standing in a ring of black stones. One stone lies fallen in front.
  - Between them:
    - White roads edged in black with nicks. All the edges are printed before all the whites, so the roads join.
    - One teal river with pale glints, and two humped bridges with the arch black under the deck and a post at each end.
    - Fir clumps standing in one ragged black band.
    - Ploughed fields: two plots parted by a hedge, their furrows slanting opposite ways.
    - Mountains with snow on their west faces and their feet ragged.
    - Grass tufts.
  - The gnawing is printed over the door: a torn hole of paper with a black rim, tooth notches and splinters, in 4 stages (`Scroll.gnaw_svg`), on a small quad over the door.
- **The tiles** are clamped (`texture_repeat = false`); repeated, the filter showed a seam where two tiles meet.
- **The layout**, `shire_land.gd`: the paper (112 × 54 m), the walkable land (110 × 50 m), every place's picture foot (solid for the rat and the Colony), door, landing spot and ink patch, and the roads, river, bridges, fields, woods, mountains and tufts. Names, steps, Exterminators and order still come only from `areas.gd` ROAD. The Colony's ground is a NavField baked over the land, with the feet and inked patches as blockers.
- **The ink**, `shire_page.gd`: the same torn black chips, now flat on the paper (lift 0.06 m, no rim; the scroll has its own torn edge), over every unreached patch. The reveal cuts one patch away chip by chip as before. Unreached patches are walled.
- **The plate**, `shire_plate.gd`: the picker's bone-window leaf. It shows the name, "Step N   Best m:ss" and the Exterminators' stamps in the window. The Nest shows Bones, the Starstone the Telling. Under it, in plain grey, "hold Surge to gnaw through". It rises in 4 drawings, sinks the same way and jolts with each bite.
- **Bite**: hold Surge within reach of a door. The Colony packs round it, door dust and nibbles fly, the leaf breaks in stages, and after 1.5 s it bursts (boss break, camera shake). Let go or walk off and the damage heals over 1 s. Through an Area, `Run.start_in(id)` starts a fresh run there through the loading screen (`carry = {area_id, fresh}`, so round.gd starts that Area at its step with only the Nest's boosts). Through the burrow, `Run.open_nest()`. Through the Starstone, the Telling with `story_after = "shire"`.
- **Flow changes**:
  - The title is now Play, Settings and Quit. The first Play ever is still the Telling, then a Town run; every later Play opens the Shire.
  - The results' Continue and the Nest's Play/Back go to the Shire.
  - The Lead Rat lands in front of the threshold it left from.
  - ESC on the Shire goes to the title.
  - `story.gd` knows `"shire"`.
  - `menu_film.gd` follows the new title.
- **Save** (`run.gd`): `[run] shire_revealed`, `[run] shire_at` and `[run] area_bests` (best seconds per Area, for every Area from the one a run started in to the one it reached). `Run.started_in` is kept in memory.
- **Flags**:
  - `--shire` opens it from the title.
  - `--shire-reached=<id>` makes that Area the furthest reached for the launch (the Areas before it count as already revealed).
  - `--shire-reveal` plays the furthest Area's reveal again.
  - `--shire-check` and `--shire-film=<names>` are the check and the film.
  - `--rats=<n>` sets the swarm size.
  - Run-starting flags (`--area=`, `--endless-*`) still skip the title and the Shire.
  - Runner route: `-Check shire`.

## Tuned defaults

| What | Plan default | Built |
|---|---|---|
| Land | about 120 × 80 m | a scroll of 112 × 54 m of paper, plus its rolls |
| Camera | the run's 100-rat view, 34 m | 28 m (`VIEW`, the `least_view`): close enough that the rat and swarm read, panning over a scroll larger than the screen. The view may go out to the rolls and the torn edge. The whole scroll is the film's `land` still (66 m) |
| Swarm | 30 rats | 30 (`START_RATS`, `--rats=`) |
| Plate near | 6 m | 6 m (`PLATE_NEAR`) |
| Bite reach | none given | 3.4 m from the door (`BITE_NEAR`) |
| Gnaw | 1.5 s (owner) | 1.5 s; heals over 1 s; measured 1.53 s at 30 fps |
| Reveal | about 2.5 s, skippable | 0.6 s camera turn + 1.6 s cut + 0.3 s hold + 0.6 s turn back, about 3.1 s. Any key, mouse or pad press finishes it |
| Save keys | as named | `[run] shire_revealed`, `[run] shire_at`, `[run] area_bests` |

## Verification

All runs used `tests/run_tests.ps1` with Godot 4.6.3 console, `-LockWaitSeconds 600`; rendered runs on the hidden desktop. Scroll build:

- `-Check import`, quick suite (`run_checks`): PASS.
- `-Check shire --shire-check` on a fresh save (Town only), `--shire-reached=pits --shire-reveal` and `--shire-reached=countryside`: each PASS, 0 failures, about 10 s. The check covers:
  - Thresholds are shown exactly for the reached Areas, and the unreached patches lie under the ink.
  - The Pits reveal plays, a key press finishes it, and it is saved; no reveal is left over, and none plays on the next visit.
  - Surge in the open gnaws nothing.
  - The plate near the Pits door is the Pits'.
  - Surge on the door gnaws it through in 1.53 s, then the round opens in that Area at its step, and `shire_at` is set.
  - `Run.open_shire()` (the results' way home) lands the rat in front of the door.
  - Biting the burrow opens the Nest, and the Nest's Back lands the rat in front of the burrow.
- Films, `--shire-film=land,start,reveal,plate,bite,back --shire-reached=pits --shire-reveal`, rendered at 1920x1080 and 3440x1440: PASS, no errors (`back` printed nothing: the bite before it leaves the Shire). Sheets and key stills are in `docs/work/shire/`: `sheet_*.jpg` (whole scroll, close view, plates, bite), `sheet_reveal_*.jpg` (the ink cut away), `land_*.jpg` (the whole scroll), `start_*.jpg` (the close view at the Town gate), and `first_whole_1920.jpg` (the first still sent to the user). After the 2026-12-10 redraw: the same checks and films PASS again, and the stills and sheets were replaced. `pictograms.jpg` shows the landmarks at full size, and `scroll_printed.jpg` the sheet as printed.
- `--shire-film=scroll` writes the printed sheet alone (`scroll.png` at 10 px/m, `scroll_close.png` at 40). It also works headless, in about 3 s, for working on the drawing.
- Menu films `loop` and `title` (`-Check endless -Rendered --endless-probe --menu-film=<name> --seed=43`): `MENU_FILM ok=true`. `story` was not rerun; its path does not pass through the Shire's look.
- A leak found on the way: once the Shire no longer loaded the field streets, the round's street scripts were first loaded on the loading screen's thread, and Godot leaked them at exit (the check failed on it). `shire.gd` now preloads `field_chunk.gd` on the main thread (`_STREETS`), with a comment saying why.

## What is left

- **The user's look and playtest of the scroll.** The pictograms were redrawn on 2026-12-10, and I have checked them only against the concept. The rolls and ink are first cuts.
- Nano Banana (Gemini image generation) is installed as a Gemini CLI extension and as a Claude Code MCP server. Its key's project is on the free tier, which allows no image requests, so nothing here was made with it.
  - The rolls read only in the whole view; at the close view the screen edge shows paper and roads.
  - The lantern look's vignette greys the paper toward the screen edges.
  - At the door, the swarm covers most of the gnawed hole; the Surge ring and the swarm carry the bite.
  - The hint under the plate is grey on grey paper and hard to read.
- The **Abbey** stays under ink with no door until its streets exist (plan).
- The **Countryside** landmark was only seen through its ink and in a headless check (`--shire-reached=countryside`), not filmed open.
- The **Starstone → Telling → Shire** path was not filmed.
- The film's stand-ins move the Lead Rat and its Colony across the land at once (`_stand_at`). Walking there with the keys was not filmed.
- The plate's Exterminator stamps for the Pits and Harbour are the existing stamps; nothing new was drawn for them.
