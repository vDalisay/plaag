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
- **The tiles** are clamped (the print shader's `repeat_disable`); repeated, the filter showed a seam where two tiles meet.
- **A map on a desk, alive** (the user's ask of 2026-12-10: the landmark should grow when the rat walks on it, a popup should offer to enter, and the map should feel alive, lying on a desk lit from outside):
  - **Standing on a landmark.** The Lead Rat now walks onto the pictures; their feet are no longer solid or nav blockers. `Land.zone(id)` is the picture's foot plus the ground before its door (3.5 m either side, 4 m out). Standing in it, the landmark grows about its foot in drawings at 12 fps (1.0, 1.05, 1.1, 1.145, then settling at 1.12), and shrinks back the same way when the rat leaves (`GROW`, `SHRINK`). The plate is up, and Surge gnaws that door. This replaces the plan's 6 m plate reach and the 3.4 m bite reach. Under reduced motion a landmark takes its size at once.
  - **The landmarks are printed apart** (`svg(true)`, `prints`). Each threshold's landmark (Town, Harbour, Pits, Countryside, Nest, Starstone) is its own transparent print at 66 px/m, the size it grows to, on a pivot at its foot. The bites print and the anims of that landmark ride the same pivot. The sheet keeps everything else, the Abbey included. The dice are thrown in the same order as before, so the drawings are the ones the user saw.
  - **The plate** stands in the middle under the Lead Rat. Under the card, on a torn black band, bone type reads "Hold [Click] to enter", with the Surge binding in a bone key cap (`UiKit.prompt`, so a pad shows RT). While the Colony gnaws, our red runs along the band's foot as far as the door has given. The grey hint is gone.
  - **The desk.** The sheet's margin is bare, and under it lie dark planks drawn in the shader: grain in black, the north lip of each plank lit, butt joints. The scroll throws a black shadow south-east. On the desk: an inkwell with its quill, a candle in its dish with its flame burning, dividers lying open, and three coins, one stack milled (`PROPS`). The camera may go out 12 m past the paper at the sides and 10 m at the head and foot.
  - **Light from outside** (`shaders/ink/shire_light.gdshaderinc`, used by `shire_print.gdshader` for every print and the desk). Day falls through a window to the north-west in slanting panes. Two mullions and a transom throw their shadows across the scroll, laid between the landmarks so none is barred. The room is in shade at the scroll's north-east and south-west corners. Clouds drift over the panes in poses at 12 fps and stand still under reduced motion. Shade is a darker print, so the page pass cuts it in its own hatching: the room a grey hatch, a mullion half and half, a cloud a light hatch. Our red and the enemy's teal never dim.
  - **What moves**, in drawings at 12 fps; nothing moves under reduced motion:
    - The river's glints run downstream on a ribbon (`shire_glints.gdshader`) that breaks at the bridges; the sheet no longer prints them.
    - Smoke rises from every chimney: one column of puffs that swells, bends east and breaks off, in 3 drawings at 4 a second.
    - Black pennants stream from the Town's keep and spire and the Harbour's tower (3 drawings, 6 a second).
    - The boat rocks at the jetty (4 poses a second).
    - Three crows wheel over the Plague Pits' church, wings up and down (2 drawings).
    - The candle's flame burns: red tongues in a black rim with a bone heart, 4 drawings in an uneven order.
- **Ravaged Areas** (the user's ask of 2026-12-10: when an Area is completed, a ruined variant takes its place on the map, and the map looks used and burnt; their concept is `docs/reference/woodcut/shire_ravaged_by_the_user.png`):
  - **Which Areas lie ravaged.** `Run.is_ravaged(id)` is true for every Area before `furthest_area` on the road (a run has walked on from it). It is also true for the road's last Area once it is reached and an Archangel has been beaten (`mode_progress.archangels_beaten`). `Run.shire_ravaged` (`[run] shire_ravaged`) lists those whose ravage the Shire has shown, and `Run.pending_ravages()` those still to show.
  - **The ruins** (`shire_scroll.gd`, "the landmarks in ruins"). Each ruin is drawn over the same base as the standing landmark, from the same parts:
    - The Town: the keep a black shell with the sky through its windows; the high tower and the wall towers broken off; the west cone and the spire thrown down; the houses burnt out or fallen in under their roofs; the wall breached and one stretch toppled whole; the gate standing with its door (the door that is bitten).
    - The Harbour: the tower stump; a burnt-out house still smoking; another fallen in; the hall gutted but standing with its great doors; the stalls thrown down; the jetty broken; the boat sunk with her mast down and a black rag of sail.
    - The Plague Pits: the church's gable front still standing with our red cross running on it and its peak broken; the iron cross fallen in the grass; the nave roofless, its long wall black with lancets open to the sky; the annex fallen in; the chapel house a shell; the cypresses burnt to snags; the graves, and a plague pit dug behind.
    - The Countryside: the farmhouse burnt out, its chimney standing and smoking; the cottage fallen in; the stook a smouldering heap; the fence broken; the bare tree.
    - Burnt-out shells are charred black with the paper showing through their openings. The one wall left pale is the one with the door, edged black, with soot licked up it. Smoke and flames rise from them in the existing drawings.
  - **The land laid waste.** Each ravaged Area's `Land.waste(id)` rect holds its land. The firs there become bare dead trees, snags and stumps, standing where the firs stood (the waste is drawn from the dice the standing land would have thrown, and the dice are put back after, so the rest of the sheet does not change). Fields are cracked across, their edges broken, with a dead sapling, a stump and a lump of ash. Tufts become burnt stubble. Rubble and short scorch strokes lie round the landmark, never on a road or the river.
  - **The paper wears.** It wears with each ravaged Area, on its own dice. Two burns are bitten into its torn edges per Area (up to 9). From two Areas there is an ink spill from the inkwell, and from three a cup's ring.
  - **The ravage plays once.** It plays the first time the Shire is shown after an Area falls, before any reveal. The camera turns to the landmark, then fire runs out from it over its land in 2.4 s, in drawings at 12 fps. The front is a ragged ring with a black rim, red tongues licked anew each drawing, a bone heart and black char behind. Behind it the standing prints are gone and the ruin's prints show (`shire_print.gdshader`, `burn_side` 1, 2, 3). Smoke and flames swap as the front passes them, and the landmark falls with a boss break, door dust and a shake. Then the camera holds 0.3 s and turns back, and the ruin is saved as shown. Any key, mouse or pad press burns every ravage left down at once, and the reveals follow. Under reduced motion it has burnt at once. For this the scroll prints a ravaging Area both ways (`<id>` and `<id>@ruin` on the pivot, `<id>@land` and `<id>@waste` on the ground), and the fire's front lies over them.
  - **Crows** (2 each) wheel over every other ruin, as well as the Pits' three.
- **The layout**, `shire_land.gd`: the paper (112 × 54 m), the walkable land (110 × 50 m), every place's picture foot (walked on since 2026-12-10), door, landing spot and ink patch, and the roads, river, bridges, fields, woods, mountains and tufts. Names, steps, Exterminators and order still come only from `areas.gd` ROAD. The Colony's ground is a NavField baked over the land, with the inked patches as blockers.
- **The ink**, `shire_page.gd`: the same torn black chips, now flat on the paper (lift 0.06 m, no rim; the scroll has its own torn edge), over every unreached patch. The reveal cuts one patch away chip by chip as before. Unreached patches are walled.
- **The plate**, `shire_plate.gd`: the picker's bone-window leaf. It shows the name, "Step N   Best m:ss" and the Exterminators' stamps in the window. The Nest shows Bones, the Starstone the Telling. Under it is the black band with "Hold [Click] to enter" (above). It rises in 4 drawings, sinks the same way and jolts with each bite.
- **Bite**: hold Surge standing on a landmark (`Land.zone`). The Colony packs round it, door dust and nibbles fly, the leaf breaks in stages, and after 1.5 s it bursts (boss break, camera shake). Let go or walk off and the damage heals over 1 s. Through an Area, `Run.start_in(id)` starts a fresh run there through the loading screen (`carry = {area_id, fresh}`, so round.gd starts that Area at its step with only the Nest's boosts). Through the burrow, `Run.open_nest()`. Through the Starstone, the Telling with `story_after = "shire"`.
- **Flow changes**:
  - The title is now Play, Settings and Quit. The first Play ever is still the Telling, then a Town run; every later Play opens the Shire.
  - The results' Continue and the Nest's Play/Back go to the Shire.
  - The Lead Rat lands in front of the threshold it left from.
  - ESC on the Shire goes to the title.
  - `story.gd` knows `"shire"`.
  - `menu_film.gd` follows the new title.
- **Save** (`run.gd`): `[run] shire_revealed`, `[run] shire_ravaged`, `[run] shire_at` and `[run] area_bests` (best seconds per Area, for every Area from the one a run started in to the one it reached). `Run.started_in` is kept in memory.
- **Flags**:
  - `--shire` opens it from the title.
  - `--shire-reached=<id>` makes that Area the furthest reached for the launch (the Areas before it count as already revealed).
  - `--shire-reveal` plays the furthest Area's reveal again.
  - `--shire-reached=<id>` also counts the Areas before it as shown ravaged. `--shire-ravage[=<id>]` plays the last ravaged Area's ravage (or `<id>`'s) again, and `--shire-won` counts an Archangel beaten for the launch.
  - `--shire-check` and `--shire-film=<names>` are the check and the film.
  - `--rats=<n>` sets the swarm size.
  - Run-starting flags (`--area=`, `--endless-*`) still skip the title and the Shire.
  - Runner route: `-Check shire`.

## Tuned defaults

| What | Plan default | Built |
|---|---|---|
| Land | about 120 × 80 m | a scroll of 112 × 54 m of paper, plus its rolls |
| Camera | the run's 100-rat view, 34 m | 28 m (`VIEW`, the `least_view`): close enough that the rat and swarm read, panning over a scroll larger than the screen. The view may go out past the rolls and the torn edge onto the desk. The whole scroll on its desk is the film's `land` still (84 m) |
| Swarm | 30 rats | 30 (`START_RATS`, `--rats=`) |
| Plate near | 6 m | standing on the landmark: its picture's foot and 3.5 m either side of the door, 4 m out (`Land.zone`) |
| Bite reach | none given | the same zone |
| Landmark grows | not in the plan | to 1.12, in 4 drawings at 12 fps, overshooting to 1.145 |
| Gnaw | 1.5 s (owner) | 1.5 s; heals over 1 s; measured 1.53 s at 30 fps |
| Reveal | about 2.5 s, skippable | 0.6 s camera turn + 1.6 s cut + 0.3 s hold + 0.6 s turn back, about 3.1 s. Any key, mouse or pad press finishes it |
| Ravage | not in the plan | 0.6 s camera turn + 2.4 s of fire + 0.3 s hold + 0.6 s turn back, about 3.9 s; skippable like the reveal |
| Save keys | as named | `[run] shire_revealed`, `[run] shire_ravaged`, `[run] shire_at`, `[run] area_bests` |

## Verification

All runs used `tests/run_tests.ps1` with Godot 4.6.3 console, `-LockWaitSeconds 600`; rendered runs on the hidden desktop. Scroll build:

- `-Check import`, quick suite (`run_checks`): PASS.
- `-Check shire --shire-check` on a fresh save (Town only), `--shire-reached=pits --shire-reveal` and `--shire-reached=countryside`: each PASS, 0 failures, about 10 s. The check covers:
  - Thresholds are shown exactly for the reached Areas, and the unreached patches lie under the ink.
  - The Pits reveal plays, a key press finishes it, and it is saved; no reveal is left over, and none plays on the next visit.
  - Surge in the open gnaws nothing.
  - In the open no landmark is stood on or grown. On the Town's picture the Town is stood on and grows past 1.08. Off it, it shrinks back to 1.
  - Before the furthest Area's door, that Area is the place stood on.
  - Surge on the door gnaws it through in 1.53 s, then the round opens in that Area at its step, and `shire_at` is set.
  - `Run.open_shire()` (the results' way home) lands the rat in front of the door.
  - Biting the burrow opens the Nest, and the Nest's Back lands the rat in front of the burrow.
- Films, `--shire-film=land,start,reveal,plate,bite,back --shire-reached=pits --shire-reveal`, rendered at 1920x1080 and 3440x1440: PASS, no errors (`back` printed nothing: the bite before it leaves the Shire). Sheets and key stills are in `docs/work/shire/`: `sheet_*.jpg` (whole scroll, close view, plates, bite), `sheet_reveal_*.jpg` (the ink cut away), `land_*.jpg` (the whole scroll), `start_*.jpg` (the close view at the Town gate), and `first_whole_1920.jpg` (the first still sent to the user). After the 2026-12-10 redraw: the same checks and films PASS again, and the stills and sheets were replaced. `pictograms.jpg` shows the landmarks at full size, and `scroll_printed.jpg` the sheet as printed.
- The desk, light and growing (2026-12-10): the three `--shire-check` runs PASS again (0 failures, gnaw 1.53 s) with the new hover check, and the quick suite PASSes. Films `prints,land,start,reveal,plate,desk,alive,bite --shire-reached=pits` PASS with no errors at 1920x1080 and 3440x1440, and `plate,alive --reduce-motion` PASSes with nothing moving. New film names:
  - `prints` writes `sheet_apart.png`, every landmark and prop print, and every drawing of what moves. It works headless.
  - `desk` holds the camera over each prop on the desk.
  - `alive` takes 5 stills 0.2 s apart over the Town, the Harbour and the Pits.
  - In `docs/work/shire/`: `prints.jpg` (the prints and drawings on grey, so their clear ground shows), `sheet_desk_1920.jpg` (whole scroll, the Pits stood on with its plate, the inkwell, the candle, the Harbour alive, the bite), `sheet_desk_3440.jpg`, `alive_harbour_frames.jpg`, and new `land_*` and `start_*` stills.
- Ravaged Areas (2026-12-10): headless `--shire-check` PASS, 0 failures, gnaw 1.53 s, on a fresh save, `--shire-reached=pits --shire-reveal`, `--shire-reached=countryside`, `--shire-reached=countryside --shire-won` (the Countryside's ravage plays), `--shire-reached=pits --shire-ravage` (the Harbour's), `--shire-reached=harbour --shire-ravage --shire-reveal` (the Town's ravage, then the Harbour's reveal) and `--shire-reached=pits --shire-ravage --reduce-motion`. The check now covers:
  - Every Area before the furthest lies ravaged, and the furthest does not, unless the road ends there and an Archangel was beaten.
  - A pending ravage plays before any reveal, its fire is running a second after the turn, a key ends it, it is saved, and none is left over or plays on the next visit.
  - The reveal block now waits for its reveal to begin.
  - Quick suite and `-Check import` PASS.
  - Films, rendered: `ravage,ruined,land --shire-reached=pits --shire-ravage=town` at 1920x1080, `ravage,land` at 3440x1440, `land,ruined --shire-reached=countryside --shire-won` (all four ruins) and `ravage --reduce-motion`: PASS, no errors.
  - New film names: `ruins` (every ruin and its land both ways as PNG, headless, about 3 s), `ravage` (a still every 0.2 s through the fire; put it first) and `ruined` (the camera over each ruin). The other films now wait for a ravage to burn out.
  - In `docs/work/shire/`: `ruins.jpg` (each landmark standing beside its ruin, at full size), `scroll_ruined.jpg` (the whole sheet with all four ravaged), `sheet_ravage_1920.jpg` and `sheet_ravage_3440.jpg` (the Town burning), `sheet_ruined_1920.jpg` (the camera over each ruin) and `land_ruined_1920x1080.jpg`.
- `--shire-film=scroll` writes the printed sheet alone (`scroll.png` at 10 px/m, `scroll_close.png` at 40). It also works headless, in about 3 s, for working on the drawing.
- Menu films `loop` and `title` (`-Check endless -Rendered --endless-probe --menu-film=<name> --seed=43`): `MENU_FILM ok=true`. `story` was not rerun; its path does not pass through the Shire's look.
- A leak found on the way: once the Shire no longer loaded the field streets, the round's street scripts were first loaded on the loading screen's thread, and Godot leaked them at exit (the check failed on it). `shire.gd` now preloads `field_chunk.gd` on the main thread (`_STREETS`), with a comment saying why.

## What is left

- **The user's look and playtest of the scroll.** The pictograms were redrawn on 2026-12-10, and I have checked them only against the concept. The rolls and ink are first cuts.
- **The user's look at the desk, the light and what moves** (2026-12-10). The things to watch for:
  - The mullions' and the room's hatching is a strong pattern over the map. `SHIRE_BAR`, `SHIRE_ROOM` and `SHIRE_CLOUD` set how dark each is, and `SHIRE_MULLIONS` and `SHIRE_TRANSOM` where they fall.
  - The lantern look's vignette darkens the desk at the screen's edges. There the dividers and the coins read only by their bone cuts.
  - The props are drawn larger than life against the map, as things on a desk would be.
  - The crows, smoke, flags and flame are new drawings, cut to the woodcut skill and checked at full size in `prints.jpg`. They were not set beside a loved sheet: they are map marks, not figures.
- Nano Banana (Gemini image generation) is installed as a Gemini CLI extension and as a Claude Code MCP server. Its key's project is on the free tier, which allows no image requests, so nothing here was made with it.
  - The rolls read only in the whole view; at the close view the screen edge shows paper and roads.
  - The lantern look's vignette greys the paper toward the screen edges.
  - At the door, the swarm covers most of the gnawed hole; the Surge ring and the swarm carry the bite.
- **The user's look at the ruins and the burn** (2026-12-10). The ruins were checked at full size against the user's concept and the standing landmarks, not against a loved sheet. The things to watch for:
  - The fire's ring is a lot of red for a moment (the skill keeps red to 1-2 % of a figure). It lasts 2.4 s, and fire is our red by the skill's rule.
  - The Town's ruin is busy at the close view, with many small broken pieces.
  - The cracks in the burnt fields read at the close view but are faint across the whole scroll.
  - The new burns at the paper's edge count every Area burnt, the one still burning included, so they show before its fire runs.
- The **Abbey** stays under ink with no door until its streets exist (plan).
- The **Countryside** landmark was only seen through its ink and in a headless check (`--shire-reached=countryside`), not filmed open.
- The **Starstone → Telling → Shire** path was not filmed.
- The film's stand-ins move the Lead Rat and its Colony across the land at once (`_stand_at`). Walking there with the keys was not filmed.
- The plate's Exterminator stamps for the Pits and Harbour are the existing stamps; nothing new was drawn for them.
