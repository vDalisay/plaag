# TIDE handover

## The Living Tide and The Press

The Colony gathers from its street positions, climbs the back of a breaker, carries the Crowd against walls and breaks. The rats return from the landing of the crest they rode. A kill under the breaking lip births a Pup through the usual Brood rules. Surge can catch a breaker already rolling, turn it and throw it farther. At the third and fifth stages the leading breaker gains a smaller follower. The great wave comes every fourth or third cycle in the later stages.

The Press musters distinct living Adults into a rank. The Crush sends three successive ranks. Muster is its Evolution partner. Each of the six evolved street weapons can join The Crush to wake the Tide. Strength in Numbers scales damage and Shoulder to Shoulder shortens the interval as the Colony grows.

Four further rendered revisions followed the two historical contact sheets. The first showed a black bank. The next cut a hollow but three enlarged heads read as decoration. The next joined overlapping rat profiles along the curve. The final revisions enlarged the small curl, gave the foam and runners different poses and put real biting leapers beyond its lip. The 1,000-rat silhouette can fill the side of the screen and its foot can leave the frame during a throw.

| Requested Colony | Live count at photographed roll | Breadth | Height | Travel |
| ---: | ---: | ---: | ---: | ---: |
| 30 | 34 | 6.60 | 2.25 | 8.76 |
| 100 | 100 | 11.46 | 3.38 | 11.53 |
| 300 | 304 | 18.85 | 4.72 | 15.14 |
| 1,000 | 1,004 | 31.53 | 6.51 | 20.87 |

Distances are world units from the live game. Newly born Pups can move the count between the probe's adjustments. An Adult counts as one unit of mass and a Pup as 0.6. Chain reach, stage and a Surge throw also affect the dimensions.

## Houses

All house blows go through the shared batter/fell decision. Gnawed Foundations requires dead or absent residents and no living occupant. The enemy Trebuchet can bring down an inhabited house before the Colony owns a weapon. Its stone and a house lost to Gnawed Foundations leave a few broken foundation lines on the original paving. The chunk rebuilds its navigation field, removes the blocker and remembers the lot across streaming. The Drowned God wrings and releases an inhabited house. Sinking is reserved for a house that actually falls.

## Runtime bounds

The wave uses two batched meshes. Three woodcut poses at two densities are carved on a worker. The shader receives Colony positions during gather and return, at most twelve times a second. The native sim keeps moving while uploads to its hidden street meshes are suspended. Each crest checks its front at 24 Hz. Limits are 24 resolved foreground rats at full height, 12 airborne leapers and 24 leapers including those already on the ground, 36 carried people, 320 pending crushes, 26 weapon hits and 96 return slots per tick. The Press shares a 96-Adult limit between all ranks.

## Verification

The balance comparison uses the live Endless bot with a seeded street and draft, 90 seconds from 180 to 270, both Evolutions granted at the start, ordinary kills and offers, and no forced stage or Colony count. The first natural awakening is unlocked after 150 seconds. On seed 43 the default Millwheel Tide killed **3,951 against Danse Macabre's 4,736 (83.4%)**. Keeping Powder Pups as the common partner and replacing March with The Press gave 5,534 Tide kills, or 116.8% of Danse. With both recipes forced at second zero the same builds scored 2,607 and 2,986 over two minutes (87.3%). That early awakening is outside the playable window.

The bot uses invulnerability for the timed comparisons. They measure kill throughput after awakening. The four scale photographs hold stage zero and replace rat counts every eight seconds. They measure silhouette and dimensions only. Some long headless previews of both forms wrote an ObjectDB leak warning on engine exit.

The late street was profiled on an RTX 3070 at native 1,920 × 1,080 in a hidden window, with the regular camera, simulated Crowd and bot. Seed 43 started at 420 seconds. The wall-clock sample excludes menus and the initial awakening. Crowd peaks are for the full run.

| Colony | Crowd peak | Sample in game seconds | Average fps | Frame p95 | Weapon p95 | GPU p95 |
| --- | ---: | --- | ---: | ---: | ---: | ---: |
| Natural, 363 at finish | 294 | 470–490 | 59.98 | 19.54 ms | 1.07 ms | 3.56 ms |
| 1,000, stage five | 309 | 433–453 | 58.88 | 20.69 ms | 1.36 ms | 2.80 ms |
| 1,400, stage five | 333 | 433–453 | 58.97 | 20.83 ms | 1.91 ms | 2.67 ms |

The natural 70-second run, including setup, measured 59.79 fps and 18.90 ms p95. The large Colonies missed the 20 ms budget. At 1,400, CPU rendering took 3.70 ms p95, Crowd logic 3.68 ms and streaming 2.37 ms. Those timings overlap. A separate decorated-window run with 377 people reached 19.09 ms p95. Before the CPU changes, the same decorated-window stress test measured 21.73 ms for Tide and 23.03 ms for Danse at 1,400. Empty street weapon batches now stay out of the visibility and shadow lists. When the late Rat King shares the frame with three crests, the corner can be crowded.

Run `tests/run_tests.ps1` with `-Check endless -Rendered -Resolution 1920x1080`, adding `--profile-1080` to `--endless-probe --god --bot --repeatable --seed=43 --preview-build=tide --start-at=420`. Use `--profile-from=470 --limit=490` for the natural sample, or `--hold-stage=5 --rats=1400 --profile-from=433 --limit=453` for the stress sample.

Four contact sheets show the shipped art. The two older rounds remain alongside them as a record of the silhouette before the recut.

- [Four Colony sizes](living_tide_scale.jpg) uses the same camera and records the actual 1,920 × 1,061 drawable area of the decorated test window.
- [Throw, break and return](tide_in_motion.jpg) includes the three-crest roll with reduced motion and effects.
- [Ranks, emblems and awakening](press_and_awakening.jpg) shows both ranks at the bite, the five Perk emblems and the opening and final plate.
- [Houses and open ground](houses.jpg) shows the struck house, its streamed return and four Abominations at occupied roofs.

The rendered Foundations check passed 13/13. The expanded house check passed 15/15, including a market baker who walked through the door and died indoors when the stone struck. The Lead Rat crossed the fallen lot, the Crowd could path into it, a native rat stood on it and it stayed empty and open after streaming. The enemy stone felled an occupied house with no player weapon. Without Gnawed Foundations, the Plague Ship battered houses nine times, Hellmouth eight, the Great Bubo seven and the Drowned God eight. Zero houses fell in those four runs. The shared calamity impact was exercised against the test house. The Siege Cow, Wild Hunt, Blazing Star, sickness and Landmark were not individually filmed through a complete encounter.

## Integration points

The Press and awakening hook into `street_arms`, `titan`, `abominations`, `awakening`, `picker_emblems` and the Muster level-up in `round`. House impacts use `effects`, `calamities`, `plague_ship`, `hellmouth`, `great_bubo`, `drowned_god`, `great_limb`, `sickness` and the enemy `siege_engine`. The separate shelter roster in `crowd_doors` also protects houses with a living guest and handles the lethal stone. The open lot touches `house`, `chunk_round`, `street_figures` and resident spawning in `round`. The Endless art batches share the Lead Rat's position through `project.godot`, `ink_titan.gdshaderinc`, `street_figures` and `cut_figures`. Endless defers a second chunk construction stage when the first consumes 1.6 ms. The film controls and timers live in `probe` and the crossing and revisit in `check_flow`.
