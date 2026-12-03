# BASE and INK integration

The INK and BASE merges are on `playtest3-all`, in that order. Both Windows DLLs and the native sources are identical to INK. The debug and release DLL Git blob IDs start with `5f029d11d318` and `e4ef87859369`. The debug build exercised both native combat bindings, `blast` and `hit_one_near`. The release DLL was checked by Git blob and was not launched.

## What changed after the merges

- Animal warnings and a person's kick share a reservation for the patch of street they will hit. A hen with a chick provoked a real windup, and a competing kick at the same feet was rejected. The printed rim takes the selected enemy ink from its first drawing.
- The eight Rat King rats have pale shoulder cuts and distinct bound tails. Both the shoulders and spokes remain visible over 1,000 rats. At game start the Lead Rat and its one Adult see 13.0 units, 100 rats see 24.9, and 1,000 see 45.0. With only two rats left and a fully grown King the camera held at 32.2 units.
- A centered real trebuchet boulder killed 113 of 1,003 followers on the first film. The last review recorded 113 of 1,004 before the wheel formed and 112 of 999 after it formed (11.2–11.3%). The ring still throws followers. Only a damaging hit inside the warned core shoves the Lead Rat, once, at most 1.1 metres. The bees from a broken hive carry their danger circle with them.
- Cracks are cut onto the finished page and last five seconds. Reduced motion keeps thrown followers upright and the dead on the ground, removes the King's hop and removes the spin from flung townspeople. Reduced effects halves the two fallen-rat budgets.
- The reported `1 resources still in use at exit` came from the default `vfx_film.gd` Node. Selecting a custom film replaced the reference before it entered the tree. Reproducing the old loader identified that exact orphan. The corrected loader creates the selected film once. The ultrawide film reported zero orphans and the hidden runner passed.
- The shared touch-gorge path and ribs offset select the Endless behavior only in Endless. The Lead Rat's outline uses six offset cuts per ink with a single stencil. A two-pass normal expansion lost the nose and ears in the ultrawide capture and was discarded.

## Visual review

Six art rounds used the playable Endless street. Two later full-crowd reviews checked the wheel with siege warnings over the hub. The opening normally has one Adult beside the Lead Rat. The size sheet also removes that Adult to show the Lead Rat alone. The six full views are native 1920 × 1080 and 3440 × 1440 images. The 100- and 1,000-rat frames use the real Colony, camera and HUD. The ears, paws and long tail remain legible at the close view. The crown and radial cords do most of the work at 45 units. [Colony size](views.jpg) · [Rat King](rat_king.jpg)

Earlier cuts lost the Lead Rat’s ears, the crater curled like roots, and the wheel obscured the initial boulder impact. The last review followed a centered hit before and after the wheel formed. The broken pressure front now runs as far as the thrown followers. The second strike in open ground shows the forked split 2.3 seconds later. Inside a packed wheel the dead still overlap. [Blows](blows.jpg)

Verdigris and Smalt were filmed during the same hen windup. A separate pass ran the full scene in Reduced motion and Reduced effects. The lower animal panels preserve the incoming BASE strike, recoil and death drawings. The other BASE plate shows the Chain and Death Toll and the Lead Rat passing under a tree canopy. [Animals](animals.jpg) · [Town](town.jpg)

The same benchmark driver left Endless, loaded Candle, then loaded Prospect, on both revisions. Both other cameras measured 24.85 units. Their opening frames preserve the original palette and framing. This exercises the mode transition and opening scene. [Late street, Candle and Prospect](street.jpg)

## Walking through a full late street

Both runs use seed 43 at minute 20, a 45-unit camera, native 1920 × 1080, Forward+, uncapped presentation, and VSync off. Each lap is a ten-second square of player movement. The driver tops up the native Colony to 999 followers and recruits to at least 384 Crowd actors every half second. It waits for the starting cells, then lets the town stream as the player walks. Ordinary residents, street weapons, bites, deaths, siege and effects run. The card hand and boss hunts are held so neither interrupts the measurement. FPS is presented frames divided by wall time. The 95th percentile uses per-frame wall time, including physics and newly streamed streets. Submitted primitive and draw counts include shadow passes. Hardware was a Ryzen 5 5600 and RTX 3070.

The horde reference was a temporary checkout of `cefb983`. Its instrumentation loaded the same driver and the hidden runner. Its native sim, combat, draw path and assets came from that commit. Camera size is held equal on both revisions.

| Revision and lap | FPS | p95 ms | Followers sampled | Crowd at finish | Crowd in view, mean | Draw calls | Primitives |
|---|---:|---:|---:|---:|---:|---:|---:|
| Horde 1 | 39.6 | 35.62 | 999 | 440 | 391 | 5,427 | 6,489,501 |
| Horde 2 | 29.1 | 47.88 | 999 | 440 | 356 | 5,918 | 6,472,797 |
| Merged 1 | 100.9 | 16.93 | 999 | 439 | 380 | 2,629 | 1,628,433 |
| Merged 2 | 82.6 | 18.73 | 999 | 428 | 346 | 2,737 | 1,659,013 |

The complete twenty-second merged walk measured **91.74 fps, p95 17.65 ms, p99 21.89 ms**. The preceding walk after the volley correction averaged 82.4 fps with a 20.85 ms p95. Caching landed shafts and stationary siege drawings brought both final laps below 20 ms. Individual streets and collisions vary. The benchmark holds the Colony at its intended density while both revisions keep recruiting the late Crowd.

At the wide view, the town shares repeated kit meshes and their ink materials. The batches follow the original roof cutaways, omit distant street detail, and preserve the visible torch flames. Ordinary residents borrow their own trade's baked walk, run and idle poses. Individual strikes and deaths use the rig. The crowd uses screen-space mesh LODs from the actual standing pose. The baker goes from 2,108 triangles to 1,054, 526, 238 or 74. Grounded bodies retain their last drawing, and the siege, damage and steering still advance every physics tick.

## Dodging and survival

Twelve paired headless runs used seeds 11 through 22 and `--endless-probe --dodge --limit=900`, ordinary health, normal card draws and no granted build. The probe reads the same live danger zones available on the street. The runner advances these headless rounds at a fixed 30 frames per simulated second. Each time is capped at fifteen minutes. The merged column uses a fresh set of all twelve seeds after the volley correction. Before it, six of the twelve fatal blows came from volleys, and no bot reached fifteen minutes. The earlier merged median was 628.0 s and its mean was 610.4 s. The Lead Rat now takes a single arrow hit only where a drawn shaft lands inside the warning. Neighbouring warnings leave a 0.70 m passage. Archers hold their shot when there is no space for an extra patch.

| Outcome | Horde | Merged |
|---|---:|---:|
| Median seconds | 592.5 | 669.9 |
| Mean seconds | 637.8 | 640.3 |
| Made minute 12 | 5/12 | 5/12 |
| Reached the 900 s limit | 3/12 | 2/12 |
| Bosses beaten across twelve runs | 41 | 40 |
| Median seconds in runs without Glass | 900.0 (5 runs) | 740.0 (6 runs) |

| Seed | Horde seconds | Merged seconds | Horde last hit | Merged last hit |
|---:|---:|---:|---|---|
| 11 | 515 | 802 | fire | volley |
| 12 | 900 | 501 | limit | fire (Glass) |
| 13 | 900 | 719 | limit | siege hit |
| 14 | 491 | 279 | boss contact (Glass) | bees (Glass) |
| 15 | 506 | 613 | boss contact (Glass) | volley |
| 16 | 900 | 900 | limit | limit (Glass) |
| 17 | 733 | 310 | boss contact (Glass) | Plague Doctor (Glass) |
| 18 | 665 | 742 | bees (Glass) | boss contact |
| 19 | 520 | 738 | volley | Rat-catcher cage slam |
| 20 | 739 | 900 | boss contact (Glass) | limit |
| 21 | 284 | 559 | Plague Doctor (Glass) | bees (Glass) |
| 22 | 499 | 621 | volley (Glass) | volley (Glass) |

Median survival rose by 77.4 seconds. Five bots reached minute 12 on each revision. Two merged bots lasted the full fifteen minutes against three on horde. Volleys dealt three of the final blows in the corrected runs, down from six before the correction.

A fatal hit records the last damage source. Perks, movement and the earlier hits diverge across revisions, so a single death cannot establish its cause. Glass leaves little margin for a fire patch. Pinned individual rats are still hard to distinguish at the 45-unit view, and siege warnings can cover the hub of a packed Rat King. At that distance its shoulders, eight spokes and crown carry the silhouette.

Long headless probes on both horde and merged still report an ObjectDB teardown warning. The separate custom-film resource leak reproduced on the old loader and disappeared after the fix. Candle and Prospect were checked through the transition and their opening frames. There was no manual controller or audio pass.

## Hooks for the other lanes

- `round.gd` enables the swarm camera, Lead Rat figure, enemy pigment and wide street drawing. The results panel reads `dead_label`. The Rat King silhouette comes from `giants.gd` and `rat_meshes.gd`.
- `colony.gd` settles native losses and distinguishes moving touch-gorge from standing feeding. The tree collider and crown choose the Endless version in the town kit. The BASE gorge measurements were 0.20 seconds moving and 0.96 standing.
- `vfx.gd` selects the film once. `vfx_areas.gd` prints reserved prey strikes in the selected pigment. `siege_engine.gd` carries the live hive zone and boulder throw radius. `vfx_recipes.gd` draws the pressure front and the crater. At the widest view, VFX interleaves dust and debris at 24 drawings a second while danger zones keep updating every frame. `volleys.gd` tests where the six drawn shafts land, reserves walking room between volleys and caches landed shafts. `cut_figures.gd` reuses stationary siege drawings. The INK handover lists the existing boss, settings, HUD and weapon hooks.
- `wide_street.gd` owns the Endless town batches. `chunk.gd` identifies the static yard and `chunk_round.gd` reads the optional second-stage time budget. `crowd_figures.gd` and `bodies.gd` share poses and LODs. `crowd_minds.gd` indexes boss clearance by street cell. `colony.gd` retains living Infection handles for the native sim.
- `world_overlay.gd` drops a pending Bite number if its townsperson was freed during its 0.35-second display window. The runner caught this on seed 15. The table uses its clean rerun.
- The crowd path field reaches 46 units. At the outer edges of the widest ultrawide view, distant walkers can still use fallback pathing.
