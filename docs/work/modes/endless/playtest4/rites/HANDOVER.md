# RITES · Endless playtest 4

All four quests passed their failure, retreat, retry and collection checks. The six abilities completed 1,200 town traversals with no stuck landings. The open acceptance item is the 90 fps late street at 1080p.

## Movement ability

At 90 seconds the Round queues a dedicated hand of three distinct movement abilities. Right-click or RB activates the one chosen. The existing picker handles mouse, keyboard and pad selection. Each choice adds two Perks to the ordinary pool. Practice cuts the original recovery by 15% per stack, up to three stacks. A second Perk improves the held move itself, up to two stacks. The arrow beside the crown means ready. During recovery the same space shows seconds remaining.

| Ability | In the street | Base recovery | Second Perk |
|---|---|---:|---|
| Scurry | Run through people for 0.34 s, biting along the path. Solid scenery stops the dash. | 5 s | Raking Teeth widens the Bite by 0.6 m. |
| Burrow | Steer underground for 1.2 s, then surface with a Bite in a 4 m circle. | 8 s | Broken Street widens the burst by 1.25 m. |
| Rooftop Run | Steer over houses for 3 s. | 12 s | Ridge Runner adds 2 m/s on roofs. |
| Tail Swing | Hook a standing house within 18 m, swing around it and release along the tangent. Aim favours a house in front. | 7 s | Long Tail adds 4 m to hooking and 3 m to release. |
| Swap | Exchange positions with the farthest living follower. A blocked destination uses its nearest clear landing. | 6 s | Parting Bite strikes at both ends. |
| Pack Leap | Jump 9 m with up to eight nearby followers at the front of the Colony. | 6 s | Forward Rank adds four followers and 1.5 m of travel. |

Burrow and Rooftop Run reject wounds, knockback, rank pushes and the Inquisitor’s chain. They suspend the Lead Rat’s ordinary Bite until it comes back to the street. Traversal keeps a last clear stride. Landing checks the loaded chunk, the native navigation grid and the Lead Rat’s collision sphere. An unavailable hook or follower leaves the move ready.

## Site quests

A held drawing from the existing area marks outlines each yard. The nearest site within 32 m supplies the quest line and counter at the top of the HUD. A completed site raises its board at a walkable spot. Walking into the board collects the reward.

| Site | Request | Reward |
|---|---|---|
| Landmark | Stay inside the 8 m ring for 2 uninterrupted seconds. Kill the 18 keepers. Retreating beyond 24 m scatters them. | The yard falls. Collect the family-weighted rare hand and one reroll. |
| Plague Bonfire | Hold the 9.5 m ring for 18 seconds of charge while people come in waves. Outside the ring it loses half a second of charge each second. | Walk into the raised board to burn one unheld Perk out of the run. The player can leave that hand for free and return. |
| Gallows | Enter the 12 m ring and kill townsfolk in it for 30 seconds. The line marks 1 kill for Common, 8 for Rare and 18 for Cursed. Zero kills or retreat beyond 24 m ends the attempt. | Walk into the board for a hand of the earned rarity. The frame uses existing timber and a hanging body. |
| Rat Altar | Read the offered exchange. Hold E, Space or pad A for 0.9 seconds. Give the named held Perk and 12% of the Adults, rounded up and bounded to 6–40, for a Perk of the displayed family. | The real Adults approach in two files and vault onto the slab. After the last payment the family reward rises. |

The altar quotes a specific eligible held Perk before payment. Releasing the button or leaving the ring cancels the hold. A failed quest can be retried after leaving its ring. Forgoing a raised reward pays nothing. The Bonfire, Gallows and Altar pay three Bones if their eligible hand is exhausted.

## Real-game checks

On seed 43 the hand appeared at 90.1 s at a 70.0 m view. The bot chose Scurry, found its two matching Perks in the ordinary dealer and took Practice. Both a right mouse event and an RB event launched Scurry. For the traversal audit the bot then equipped each move, sampled loaded streets, shortened recovery between attempts and stepped the production movement code against the scene's physics space. On every landing it checked the Lead Rat's collision shape, navigation and room for a 0.35 m stride. During Burrow and Rooftop Run it also applied a wound and knockback every step with god mode off.

| Ability | Uses | Distinct town cells | Total travel | Stuck | Hurt or shoved during protected travel |
|---|---:|---:|---:|---:|---:|
| Scurry | 200 | 21 | 1,447.2 m | 0 | — |
| Burrow | 200 | 20 | 2,346.4 m | 0 | 0 |
| Rooftop Run | 200 | 24 | 5,874.2 m | 0 | 0 |
| Tail Swing | 200 | 21 | 2,686.4 m | 0 | — |
| Swap | 200 | 22 | 1,913.4 m | 0 | — |
| Pack Leap | 200 | 23 | 1,783.8 m | 0 | — |

The 40 s smoke check exited 0 with 38 checks. The movement audit exited 0 with 23 checks. Including the shared runner queue, they took 441.89 s and 423.11 s respectively. Reproduce with `tests/run_tests.ps1 -Check endless` and arguments `--endless-check --seed=43`, adding `--rites-check` for the movement audit.

The quest bot reserved fresh yards, walked out of each ring using directional input, observed a failed attempt, retried and walked into the raised reward. It used the real Bite with increased reach, power and frequency for the successful fights. It staged 400 living followers for the payable Altar. All four walkaways left the picker closed and all four pickups paid exactly once. On seed 43 the quest run exited 0 with 40 checks in 35.59 s. Add `--quest-tour` to the movement audit arguments to reproduce.

| Site | Failure observed | Successful attempt | Pickup |
|---|---|---|---|
| Gallows | Zero kills at the end of the timer | 47 kills in 30.0 s | The Siege Cow, Cursed |
| Landmark | Keepers scattered on retreat | 18 keepers in 4.2 s including entry | Rat King and one reroll |
| Plague Bonfire | Charge drained outside until the fire went out | 18.1 s in the ring | Burned Heel Bones |
| Rat Altar | Insufficient Adults | 40 named Adults enrolled and removed, out of 401 on the HUD including the Lead Rat. 6.9 s including the idle hold check and procession. | What Is in the Well |

The hidden Forward+ film repeated the six moves in live physics at a 70 m view and completed the four quests. This run exited 0 with 63 checks. Its 1920 × 1061 captures show the crown changing from the ready arrow to recovery seconds, the Lead Rat disappearing underground, the roof traversal, the raised boards, the site rings and the top-of-page counters. The site bot stages each yard by moving there directly, so some approach frames show the town still streaming at the edges. The runner took 388.58 s including its queue. Use `--endless-check --rites-check --film-check --with-quests --seed=43` with `-Rendered`. The film uses two traversals per move and the numeric audit uses 200.

The Landmark revisit check unloaded the fallen yard and returned to it. Its 28 checks passed, including a closed picker before collection, exactly one reroll, and a fallen yard on return. The bot held ordinary Blight hands for this check so they could not interrupt its pickup. Run `--endless-check --landmark-check --seed=43`. The final 40 s smoke check and revisit both exited 0, with runner times of 146.93 s and 352.26 s including their successful slot waits.

In the first film the sacrificial line merged into the black mass of followers. The two files now approach separate corners of the slab. The existing rat-count stamp tracks the foremost live Adult in each file. In the revised 1920 × 1080 film both stamps remain legible across the swarm as the Adults move from the ring edge to the slab. Reduced motion and reduced effects were enabled. The bot enrolled all 40 Adults, finished in 7.3 s including the idle check, then collected Tail Flail. All 10 checks passed in 252.46 s including the queue. Use `--endless-check --rites-check --quest-tour --site=altar --film-check --effects=reduced --reduce-motion --seed=43` with `-Rendered`.

The final 1920 × 1080 film repeated all six abilities and all four quests after the empty-pool change. All 63 checks passed in 159.48 s. The Gallows counted 158 kills in 30.0 s, the Landmark recorded 18 keepers, the Bonfire charged in 18.1 s, and the Altar paid 40 Adults in 7.2 s including the idle check. The reviewed frames show all four quest lines, all three trial rings and the Altar ring, two separate rat stamps in the procession and the raised Altar reward beside the surviving swarm.

[Six movement sequences](movement.jpg) · [Site quests and movement hand](sites.jpg)

### Late street at 1080p

The first minute-20 stress run jumped past every Church arrival and both Exterminator hunts. With all four Church bosses still fighting, 998 rats on the HUD at the finish and a Crowd peak of 446, the 24 s sample measured 18.76 fps and 105.18 ms frame p95. The runner exited 0 in 167.71 s including the queue. The street-only course holds those scheduled bosses, matching the prior street benchmark's setup.

Two independent boss-free runs began at minute 20 with active site quests and no hands. Both finished with 999 on the Colony counter, including the Lead Rat. Each measured 24 seconds starting 12 seconds into the course, while the camera widened and the town streamed. Together they presented 2,636 frames at 54.9 fps. Both missed 90 fps.

| Minute-20 course | Frames | FPS | Frame p95 | GPU p95 | Crowd mean / peak | Runner time including queue |
|---|---:|---:|---:|---:|---:|---:|
| First | 1,343 | 55.90 | 31.71 ms | 7.05 ms | 438 / 452 | 420.22 s |
| Repeat | 1,293 | 53.85 | 33.49 ms | 6.68 ms | 438 / 446 | 48.26 s |

Use the hidden rendered Endless runner at `-Resolution 1920x1080` with `--endless-probe --god --uncapped --course=90,180,270,0 --repeatable --seed=43 --full-crowd --crowd-gates --church-rats=999 --start-at=1200 --profile-1080 --fixed-kit --street-only --profile-from=1212 --limit=1236`. The updated probe passed all 38 smoke checks with a 40 s execution budget.

The site-rendering comparison allowed 35 seconds for the view and town to settle. On seed 43 with site rendering enabled it measured 67.01 fps across 1,346 frames, with 26.91 ms frame p95 and 4.90 ms GPU p95. The control kept the quests running and suppressed their geometry, signs and rings. It measured 74.61 fps across 1,493 frames, with 20.26 ms frame p95 and 5.55 ms GPU p95. Both finished with 999 on the Colony counter and averaged 439 people. The routes covered different distances, so the 7.60 fps difference alone cannot establish the cost of the sites. A separate Godot process was active on the machine during these samples. The pair took 687.31 s including the queue. Add `--church-start=999 --perf-compare-rites --runs=2` and change the sampling bounds to `--profile-from=1235 --limit=1255`.

The first attempt at the older two-lap reference failed its camera and resolution precondition. Native follower counts also fell to 940 and 873 by the ends of the laps. Those timings are excluded. The reference now holds the projection through feeding, sets the 1080p render target explicitly and replenishes from the native follower count.

The final site renderer hides empty batches until the next live instance appears. The fixed-view reference walked two ten-second squares in the real Round with normal street combat, sight checks, streaming, and native followers replenished to 999. It topped up the Crowd to at least 384 every half-second. The 1080p and 45 m checks passed. The control held site simulation and rendering from the outset. Both runs shared the machine with another active Godot application.

| Site simulation and rendering | Lap | FPS | Frame p95 | Followers at finish | Crowd at finish | Mean people in view | Distance |
|---|---:|---:|---:|---:|---:|---:|---:|
| Three sites | 1 | 13.87 | 158.97 ms | 996 | 419 | 343 | 42.0 m |
| Three sites | 2 | 35.76 | 51.99 ms | 999 | 407 | 284 | 42.7 m |
| Disabled | 1 | 35.69 | 53.20 ms | 998 | 411 | 353 | 39.9 m |
| Disabled | 2 | 45.15 | 39.08 ms | 999 | 414 | 321 | 31.6 m |

These laps presented 497 frames in 20.03 s with sites (24.81 fps) and 810 frames in 20.04 s with sites disabled (40.42 fps). The 90 fps target remains open on this machine. Run the hidden rendered Endless check with `--endless-check --rites-check --street-laps --seed=43`. Add `--without-rites` for the control. The smoke check ran in 17.56 s, the active laps in 36.51 s and the control in 35.11 s including the queue.

After the final film, a six-minute watch sampled the machine 120 times. Other Godot work continued throughout and there was no 15-second quiet interval for an uncontended repeat. The gameplay and film checks are complete. A 90 fps late-street result on the combined game is still outstanding.

## Merge hooks

- `project.godot` registers `endless_movement` for RMB and RB. Only the Endless Lead Rat consumes it.
- `lead_rat.gd` in Endless delegates active travel and guards hits and knockback. `chain_marks.gd` passes the existing crown position to the cooldown mark.
- `contact.gd` and `crowd.gd` guard their direct rank displacement. `church/inquisitor.gd` checks protected travel both at chain capture and during a haul.
- `round.gd` stains a fallen Landmark immediately. The site owns the family pull, reroll and hand on collection. The ordinary hand queue honours its quiet period.
- `picker_emblems.gd` accepts a reference to an existing emblem for a leaf. `vfx_areas.gd` reserves visible batch slots for held marks on the Endless page.
- `cut_figures.gd` lets the sites take empty figure pools out of the renderer until a visible instance needs one. Only the sites enable this.
- `check_flow.gd` routes the scripted audit and walks into the reward in the older Landmark revisit check. `probe.gd` recognises physical pickups, holds the altar trade, respects fixed hands and can hold scheduled hunts during street timing.

The site state, reward collection and quest UI live in `rites.gd` and `rite_marks.gd`. The moves and their two matching Perks live in `movement.gd`.

The measurements use this lane's own Endless Round. When combining lanes, preserve FEEL's hand spacing on the shared offer queue and its crown sizing around the movement mark. STREET's speed modifiers apply to ordinary running. The movement abilities own their travel speeds and hand control back to ordinary movement on landing. The control checks inject RMB and RB events through Godot's input map. Physical controller feel stays with the playtest.

## Art needed

All visible elements in this branch use existing art. The following sizes are targets for Opus.

| Asset | Drawings and intended size |
|---|---|
| Six movement emblems | Scurry, Burrow, Rooftop Run, Tail Swing, Swap and Pack Leap. One distinct cut apiece in the picker’s 100-unit emblem window. Give each a readable 18–24 px ready impression beside the crown. Each Practice leaf can share its move’s cut. |
| Burrow and Rooftop Run | Underground travel and emergence, roof stride and descent. Read beside the 21 px minimum crown at the wide view. Preserve the exact entry and landing positions. |
| Tail Swing and Pack Leap | Tail catches, taut tail, release. Front rank gathers, rises and lands. Work at the existing Adult scale with a readable group silhouette at 70 m. |
| Gallows | Standing frame, hanging body, empty frame and fallen timber. About 3.6 m across and 3.8 m high. Yard board and broken board use the existing 120 × 136 sign canvas. |
| Rat Altar procession | Marked approach, climb and sacrifice at the existing Adult scale. The identifying cut should survive a 400-Adult crowd. Keep the two files and visible arrival on the slab. |
| Shared quest and reward marks | A yard boundary that reads on pale stone and among rats at radii of 5–12 m. A raised collectible impression legible at 50–70 px, with a still pose for reduced motion. |
