---
type: handoff
title: Late-game frame times, health bars and feeding
description: Release measurements on two crowded street laps, HUD and blood captures, the Granary and the Net-Caster.
---

# Late-game frame times, health bars and feeding

12 December 2026 · [Nest and Perk cards](nest-cards.md) · [Plan and review](progress.md) · [How to run the laps](../../../../testing.md#measuring-a-crowded-round-on-windows)

**120 fps is still open.** Across both sets of pinned laps, throughput rose from 70.9 to 109.0 fps, a 54% increase. About 53% of frames in the updated runs missed the budget. Every frame gets 8.33 ms at 120 Hz. The second lap is the weaker one. Short bursts above 120 do not make aiming and steering consistently smooth.

## Reading the measurements

Godot 4.6.3 Windows release template, Vulkan Forward+, Ryzen 5 5600 and RTX 3070. A 1920 × 1080 private desktop, no frame cap, 45 m camera and seed 43. The real Town starts with its clock advanced to 1200 seconds. A driver steers for two ten-second laps. It replenishes a minimum of 999 followers and aims for 384 people every half second. Between refills many die. The player has invulnerability, 20 staged Perk grants, the Rat Wheel, four Evolutions, Bloaters and repeated Surge. The ordinary spawner and Church schedule are held back. This measures a deliberately overloaded street. It cannot predict every live build or machine.

| Build and worker schedule | Lap | Average fps | p95 frame, ms | p99 frame, ms | Over 8.33 ms | Mean people in sight |
|---|---:|---:|---:|---:|---:|---:|
| Before · pinned | 1 | 70.66 | 23.45 | 34.69 | 85.1% | 324.0 |
| Before · pinned | 2 | 68.36 | 24.16 | 34.54 | 88.9% | 324.8 |
| Before · repeat | 1 | 78.39 | 20.95 | 26.68 | 81.5% | 329.8 |
| Before · repeat | 2 | 66.24 | 22.85 | 32.57 | 92.5% | 330.5 |
| After · pinned | 1 | 131.79 | 13.57 | 18.51 | 42.2% | 295.1 |
| After · pinned | 2 | 87.98 | 20.46 | 30.75 | 70.7% | 361.6 |
| After · repeat | 1 | 132.83 | 14.27 | 21.80 | 40.1% | 326.2 |
| After · repeat | 2 | 83.55 | 19.58 | 29.85 | 74.4% | 319.6 |
| After · live | 1 | 137.97 | 13.16 | 15.66 | 38.0% | 308.2 |
| After · live | 2 | 86.39 | 17.58 | 22.49 | 76.3% | 320.4 |

People in sight are sampled immediately after each top-up. The pinned runs use the same test and force worker joins. The clock, kills, population and exact path still vary because movement runs for a fixed duration. The live schedule allows work to finish asynchronously. Compare pinned before with pinned after. Within the first live run the GPU took 3.37 and 3.92 ms at p95. Complete frames with a physics step took 14.44 and 18.36 ms at p95. A separate render thread produced texture errors. A lighter renderer lost the page shader. Neither experiment ships.

The pinned control without the staged Perks reached 192.31 and 163.39 fps, with 11.98 and 13.18 ms at p95 in `20261212-062425-36868-162e0d2f`. The ordinary street already has slow simulation frames. The late build also changes kills, crowd size, steering and movement. Subtracting these lap times cannot isolate the cost of a single Perk.

## Work that changed

- Up to 30 individual health bars now share a single indexed canvas command. Their paper follows the camera between Crowd drawings. Zoom changes force a new projection. The Piper's lanes, attack warnings, boss emblems and incoming arrows remain independent.
- In dense fights, ordinary infection bars give the Lead Rat more space. The outline widens at distance, the passing wheel opens over the player and a covered rat leaves an ink silhouette. Floating numbers move above the crown. Elite bars keep their priority.
- The orthographic camera uses one directional shadow map. Roof checks share the protected point list. The Rat Wheel writes the original poses, spokes and rim to their existing pools in native code. Blight overflow reuses a nearest-slot snapshot between movements. Pursuit and pickup queries avoid packaging unused crowd data. Repeated deaths reuse empty meal slots and then the oldest, preserving the original tie order.
- The next profiling target is the cost of many deaths in the same simulation tick, including the Crowd, follower step, damage callbacks, spawning and attached effects. Measure each inside the slower second lap. Keep contact timing, guardian warnings, earned bursts and loot intact.

## What to inspect

[First lap](playtest1/street-first.jpg) · [Second lap](playtest1/street-second.jpg)

Both stills came from the separate film route, which includes synchronous image capture. Its timings are excluded.

[Feeding motion at 12 drawings per second](playtest1/feeding.mp4) · [Feeding begins](playtest1/feeding-hang.jpg) · [Bite and release](playtest1/feeding-split.jpg) · [Reduced motion](playtest1/feeding-calm.jpg)

The screen mouth has eight sockets. Drops follow the same moving lip until they break, then finish their own fall even if another bite arrives. The health jaw emits a bead from the last tooth pose only once. The clip plays the first 22 poses in sequence. The smaller jaw clears the Adult count. On the last two reduced-motion frames the detached-drop count was zero. The sequence manually advanced the existing mouth in a rendered Round at 12 drawings per second. It tests the animation under repeated bites. Actual time spent feeding depends on the fight.

[Granary under pressure](playtest1/granary-press.jpg) · [Net-Caster haul](playtest1/net-haul.jpg) · [Ward nets](playtest1/net-ward.jpg)

A backed lintel marks each unfinished door above the swarm. Its three bars break as the door gives. The real Town detour passed 20 checks with extra Adults and repeated friendly marks. The door mesh can still be covered. The open target survives as a mark. At 70 m the Harbour net has heavier cords, rim and haul rope. The teal boundary is still the primary cue. Fine weave is clearest up close.

[Three banked picks](playtest1/nest-cards/banked.jpg) · [Cursed-only Gallows](playtest1/nest-cards/gallows.jpg) · [Premium quote](playtest1/nest-cards/payment.jpg)

A temporary driver supplied three owed picks and selected three safe leaves. It checked the six boundaries at 7/8, 17/18 and 29/30. With every safe Rare removed, three visible Cursed offers remained alongside an Uncommon fallback. With all safe Perks removed, declining the Gallows gave three Bones. The same run observed 66 paid Adults and 66 Bloater bursts. These staged setups deliberately depleted the pool. They are separate from the usual 14 trade checks.

## Local records

- The pinned baseline was `20261212-054951-32860-fc73ce9a`. Pinned after was `20261212-061944-37200-92a88ba2`. Live scheduling was `20261212-061908-32916-67c41d65`. The updated release pack is `20261212-061902-23712-63b6967a`.
- Repeated pinned checks used `20261212-062058-8372-aef5ae05` and `20261212-062146-38036-e337c80e`. The film used `20261212-062031-30468-8f6cc633`.
- Trade and feeding were `20261212-061150-11812-83535d10` with 23 checks. The Town detour was `20261212-061737-31632-8747e872` and the Harbour film was `20261212-061350-21640-8c3068c9`. The extra setup for stage-specific pictures was removed.
- Quick passed 138 checks in `20261212-061918-36608-11a168c9`. Endless passed 297 in `20261212-061950-16952-9ea16941`.

The final reviewer matched the release library and benchmark records, then found a first-visit Dig issue. A keyboard focus change under a stationary mouse could leave the old purchase selected. Dig now tracks the preview and hides if it cannot be bought. Both [lesson routes](nest-cards.md#rendered-checks) passed after the fix. The last package `20261212-062710-31048-13981cd7` adds this Nest fix to the timed street build.

The private desktop used Dummy audio and had no physical pad. Sound balance, hardware bindings, travel time and the experience of an uninterrupted campaign still need human play.
