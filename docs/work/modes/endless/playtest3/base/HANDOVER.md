# BASE and INK integration

The INK and BASE merges are on `playtest3-all`, in that order. Both Windows DLLs and the native sources are identical to INK. The debug and release DLL Git blob IDs start with `5f029d11d318` and `e4ef87859369`. The real debug engine exercised the native `blast` binding.

## What changed after the merges

- Animal warnings and a person's kick share a reservation for the patch of street they will hit. A hen with a chick provoked a real windup, and a competing kick at the same feet was rejected. The printed rim takes the selected enemy ink from its first drawing.
- The eight Rat King rats have pale shoulder cuts and distinct bound tails. Both the shoulders and spokes remain visible over 1,000 rats. At game start the Lead Rat and its one Adult see 13.0 units, 100 rats see 24.9, and 1,000 see 45.0. With only two rats left and a fully grown King the camera held at 32.2 units.
- A centered real trebuchet boulder killed 113 of 1,003 followers on the first film and 112 of 999 in the later films. The ring still throws followers. Only a damaging hit inside the warned core shoves the Lead Rat, once, at most 1.1 metres. The bees from a broken hive carry their danger circle with them.
- Cracks are cut onto the finished page and last five seconds. Reduced motion keeps thrown followers upright and the dead on the ground, removes the King's hop and removes the spin from flung townspeople. Reduced effects halves the two fallen-rat budgets.
- The leak was the default `vfx_film.gd` Node. Selecting a custom film replaced the reference before it entered the tree. Reproducing the old loader identified that exact orphan. The corrected loader creates the selected film once. The ultrawide film reported zero orphans and the hidden runner passed.
- The shared touch-gorge path and ribs offset select the Endless behavior only in Endless. The Lead Rat's outline uses six offset cuts per ink with a single stencil. A two-pass normal expansion lost the nose and ears in the ultrawide capture and was discarded.


## Visual review

Six rounds used the playable Endless street. The opening normally has one Adult beside the Lead Rat. The size sheet also removes that Adult to show the Lead Rat alone. The six full views are native 1920 × 1080 and 3440 × 1440 images. The 100- and 1,000-rat frames use the real Colony, camera and HUD. The cap, feet and long tail remain legible at the close view. The crown and radial cords do most of the work at 45 units. [Colony size](views.jpg) · [Rat King](rat_king.jpg)

Earlier cuts lost the Lead Rat’s ears, the crater curled like roots, and the wheel obscured the initial boulder impact. The last review followed a centered hit before and after the wheel formed. The broken pressure front now runs as far as the thrown followers. The second strike in open ground shows the forked split 2.3 seconds later. Inside a packed wheel the dead still overlap. [Blows](blows.jpg)

Verdigris and Smalt were filmed during the same hen windup. A separate pass ran the full scene in Reduced motion and Reduced effects. The lower animal panels preserve the incoming BASE strike, recoil and death drawings. The other BASE plate shows the Chain and Death Toll and the Lead Rat passing under a tree canopy. [Animals](animals.jpg) · [Town](town.jpg)

The same benchmark driver left Endless, loaded Candle, then loaded Prospect, on both revisions. Both other cameras measured 24.85 units. Their opening frames preserve the original palette and framing. This exercises the mode transition and opening scene. [Late street, Candle and Prospect](street.jpg)

## Hooks for the other lanes

- `round.gd` enables the swarm camera, Lead Rat figure, enemy pigment and wide street drawing. The results panel reads `dead_label`. The Rat King silhouette comes from `giants.gd` and `rat_meshes.gd`.
- `colony.gd` settles native losses and distinguishes moving touch-gorge from standing feeding. The tree collider and crown choose the Endless version in the town kit. The BASE gorge measurements were 0.20 seconds moving and 0.96 standing.
- `vfx.gd` selects the film once. `vfx_areas.gd` prints reserved prey strikes in the selected pigment. `siege_engine.gd` carries the live hive zone and boulder throw radius. `vfx_recipes.gd` draws the pressure front and the crater. The INK handover lists the existing boss, settings, HUD and weapon hooks.
- The crowd path field reaches 46 units. At the outer edges of the widest ultrawide view, distant walkers can still use fallback pathing.
