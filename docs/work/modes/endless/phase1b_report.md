# Endless | Phase 1b

The title menu and `--mode=endless` use the mode-owned Round. Move to steer the Lead Rat and hold Surge to send the Colony after nearby townsfolk. Automatic Bites, Feed, Miasma and the other Perks provide the progression. Townsfolk remain townsfolk when infected.

## Round tuning

| System | Starting value | Progression |
| --- | --- | --- |
| Lead Rat | 8 health, 6 m/s, 1.25 s protection after damage | From Vigilance 5, landed strikes gain 65% of base damage per tier, capped at +780%. |
| Colony | 3 Adults plus the Lead Rat | Feed, Maturing and selected Perks. |
| Blight | 5 first Infections | Cost for the next choice is `5 + 0.75L + 0.04L²` after L level-ups. Excess carries forward. Scraps contribute zero. |
| Picker | 3 distinct eligible Perks, 2 rerolls | Number keys, mouse or focused gamepad buttons. R rerolls. Skip pays 2 Bones. Fourth Choice adds a fourth ordinary Perk. |
| Street population | Plain townsfolk, 5.2 s spawn interval | One more eligible type each minute through broom, cat, Guard, torch and club. Intervals fall to 4, 3, 2, 1.5 and 1 s. Newly streamed chunks gain one outdoor resident per 90 s up to four. |
| Landmarks | First reservation after 95 m walked | Roughly 84 m ahead within a forward arc, snapped to an unbuilt 28 m chunk. Previously generated ordinary chunks keep their kind on revisit. Reaching its centre returns one reroll and offers rare Perks. A visited Landmark's successor is reserved after another 76–140 m of walking. At a steady approach this puts centres roughly 160–225 m apart before street detours. Ignored reservations stay available, and another can appear 154–234 m farther along the walk. |
| Exterminators | Rat-catcher at 4:00, Plague Doctor at 8:00 | Alternate every four minutes. Later hunts gain speed and Infection resistance. From the second hunt, resistance also grows with the square root of peak Colony above 32 rats. Existing hunters stay active and re-enter from a street opening when left outside the active neighbourhood. Victory pays 10 Bones and a rare choice. |
| Bones screen | Ten permanent ranks, three levels each | Each level costs 8, 16, then 24 Bones. Continue banks the Round through the shared results panel. Play starts the next Endless Round. |

The Bones screen improves starting Adults, Lead Rat health, rerolls, luck, Blight gain, Scrap reach, Bite rate, speed and Exterminator bounty. Luck weights unowned Perks more heavily within the eligible pool. The tenth rank unlocks Plague Trail and Milk Teeth, then Forked Teeth and House Clouds, then Fourth Choice and Bone Magnet. All purchases use the Endless wallet and `Run.mode_progress`.

## Perk catalogue

### Tree effects

| Perk | Effect | Stack cap | Requires |
| --- | --- | ---: | --- |
| Gnaw | Bites land faster. | 6 | — |
| Rend | Each Bite adds more Infection. | Open | — |
| Long Teeth | Bites reach farther. | 6 | — |
| Swift Paws | Move faster. | 5 | — |
| Surge Reach | Surge finds prey farther away. | 5 | — |
| Miasma | Unlock Miasma. Later stacks add 0.5 m, 2 Infection and reduce its interval by 0.1 s. | 4 | — |
| Choking Vapour | Miasma reaches farther. | 6 | Miasma |
| Black Bile | Miasma adds more Infection. | Open | Miasma |
| Ceaseless Breath | Miasma pulses more often. | 6 | Miasma |
| Fleas | Adults spread Infection through Fleas. | 1 | — |
| Foul Air | Fleas jump farther. | 5 | Fleas |
| Flea Swarm | Fleas spread more often. | 5 | Fleas |
| Contagion | Infected townsfolk spread Infection nearby. | 5 | — |
| Plague Litters | Feed births another Pup. | 4 | — |
| Hungry Pups | Pups mature sooner. | 5 | — |
| Bubo Rupture | Deaths spread Infection nearby. | 5 | — |
| Carrion Tide | Deaths birth Pups. | 3 | — |
| Tide of Teeth | Repeated Bites add an Adult. | 4 | — |
| Rat King's Crown | Each Adult strengthens Bites. | 5 | — |
| Ravenous Frenzy | Eating a Corpse speeds up Bites. | 5 | — |
| Hardy Pelt | Adults withstand another hit. | 5 | — |
| Thick Hide | Pups withstand another hit. | 4 | — |
| Lead Rat Heart | Gain two health and heal two. | Open | — |
| Keen Nose | Scraps drift from farther away. | Open | — |
| Cleanse Breaker | Bites build more Cleanse pressure. | 6 | — |
| Colony Feeding | Adults Feed on nearby Corpses. | 1 | — |
| Feed on Touch | Feed while moving over a Corpse. | 1 | — |
| Gorge | Feed takes less time. | 5 | — |

### Run-only Perks

| Perk | Effect | Stack cap | Requires |
| --- | --- | ---: | --- |
| Blight Litter | Each Blight level births Pups. | 5 | — |
| Wisp Breath | Slowly infect nearby townsfolk. | Open | — |
| Last Meal | Eaten Corpses burst with Infection. | 5 | — |
| Second Wind | Slowly recover Lead Rat health. | 5 | — |
| Plague Trail | Rats leave short trails of Infection. | 4 | Bones rank 1 |
| Forked Teeth | A Bite reaches a second person. | 5 | Bones rank 2 |
| Surge Shockwave | Surge sends out an Infection wave. | 5 | — |
| Deep Blight | Gain more Blight per first Infection. | 5 | — |
| Fourth Choice | Blight offers one extra card. | 1 | Bones rank 3 |
| Bone Magnet | Draw distant Scraps and Bones. | 5 | Bones rank 3 |
| Milk Teeth | Pups Bite for a little Infection. | 5 | Bones rank 1 |
| House Clouds | Fallen houses release lingering plague. | 4 | Bones rank 2 |

### Rare Perks

| Perk | Effect | Stack cap | Requires |
| --- | --- | ---: | --- |
| Rat King | Double nearby Colony Bite damage. | 1 | — |
| Black Death | A huge Miasma pulse every ten seconds. | Open | — |
| Endless Brood | Birth a Pup every two seconds per stack. | 3 | — |
| Plague Tide | Surge leaves a spreading Infection wake. | 8 | — |
| Red Litter | Birth three more Pups with every Feed. | 3 | — |
| Iron Pelt | Gain six Lead Rat health and heal six. | 3 | — |
| Grave Teeth | Each Bite adds twenty Infection. | Open | — |
| Funeral Bell | Deaths spread a wider Infection burst. | Open | — |

## Captures

| Gameplay | Interface |
| --- | --- |
| [Minute 1](minute_1.png) | [Ordinary Perks](picker_normal.png) |
| [Minute 5](minute_5.png) | [Rare Perks](picker_rare.png) |
| [Minute 10](minute_10.png) | [Results after the 10-minute walk](results.png) |
| [Landmark before](landmark_before.png) and [after](landmark_after.png) | [Bones screen after Continue](meta.png) |
| [Landmark arrow and distance](landmark_arrow.png) | |

The gameplay, Landmark, picker and results captures come from the same 3440 × 1440 seed-43 god-mode walk. After the minute-10 capture, the probe disabled invulnerability and applied a lethal hit to open the results panel. The Bones screen capture comes from the Continue flow check.

## Benchmark results

All render measurements used Forward+ at 3440 × 1440. The walking probe held movement, used Surge near townsfolk and selected Perks while invulnerable. The isolated walks used fixed 60 Hz and the capture pass used fixed 30 Hz, with wall-clock frame intervals recorded during active gameplay after the first second. Picker pauses were excluded.

| Workload | Frames | Average FPS | Median ms | Worst ms | Frames over 33 ms |
| --- | ---: | ---: | ---: | ---: | ---: |
| Final wandering capture pass, seed 43, screenshot readbacks and concurrent headless test | 17,942 | 72.5 | 13.01 | 1,607.32 | 11 |
| Straight walk, seed 23, isolated | 35,919 | 148.6 | 6.90 | 36.02 | 1 |
| Straight walk after warming missing street and Landmark furnishings, seed 23, isolated | 35,915 | 146.7 | 7.08 | **24.20** | **0** |
| Final build, seed 23, isolated, one stationary warm-up second followed by ten minutes of walking | 35,975 | **167.7** | **5.97** | **20.44** | **0** |
| 3,000 rats, seed 23, contended | — | 25.7 | 33.83 | 89.32 | 107 |
| 3,000 rats, seed 23, isolated retry | — | **83.1** | 14.06 | 43.52 | 3 |

The final walk covered 3,976 m, reached three Landmarks and met two Exterminators. Both were still hunting at ten minutes. Peak Colony was 40. Colony size at minutes 1 through 10 was **2, 6, 30, 36, 7, 5, 3, 5, 4, 3**. Its slowest frame occurred at 535.20 s. The preceding warmed run had a peak Colony of 187 and a worst frame of 24.20 ms.

The 3,000-rat check used the Phase 0 stationary eight-second probe with 2,999 followers and the Lead Rat. The isolated retry exceeded the 60 FPS target. It still had three frames above 33 ms. Process checks identified simultaneous Prospect campaign tests during development. The isolated retries ran after those processes exited, with only this job's headless survival probes temporarily suspended. All were resumed. Godot emitted its existing Windows root-certificate warning, shader-cache write warnings during rendered startup, and dummy-renderer material messages in headless tests.

## Survival runs

The three non-god runs used fresh Endless slots, the default starting Colony and fixed 30 FPS with normal physics. The bot used movement and Surge, followed street openings towards Landmarks and periodically stopped to fight or Feed. It picked from the actual hand with a fixed priority for health, Miasma, regeneration and Colony growth. The first five minutes below include the interval from Round start to the first choice.

| Seed | Time survived | Distance | Peak Colony | Landmarks fallen | Exterminators met / beaten | Early Blight median | Gaps within 20–40 s |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 17 | 8:41 | 2,586 m | 1,093 | 11 | 2 / 1 | 24.4 s | 8 / 13 |
| 43 | 8:17 | 2,262 m | 262 | 10 | 2 / 1 | 24.7 s | 8 / 12 |
| 89 | 9:07 | 2,692 m | 1,111 | 12 | 2 / 1 | 24.4 s | 7 / 11 |

Median survival was **8:41**. All three built enough Infection to beat the Rat-catcher. The killing hit in each trace came from the Plague Doctor's flask impact. The final Doctor can throw across a street and fixes its landing ring during wind-up. Changing direction after the ring appears avoids the predicted impact. All three default probes walked through one. The first five minutes had 23 of 36 Blight gaps inside the target band. The other gaps ranged from 7.4 to 48.4 s across the full sample. A group of first Infections at a Landmark can shorten an interval. Quiet streets can lengthen it.

### Seed 17

- Blight level-up times in elapsed seconds: 25.6, 38.6, 72.4, 100.5, 124.9, 147.8, 160.0, 193.0, 209.1, 242.0, 251.7, 277.6, 295.3, 303.9, 328.3, 355.5, 372.0, 392.4, 414.8, 431.7, 447.3, 475.3, 497.1.
- Perks taken: Blight Litter ×1, Bubo Rupture ×1, Carrion Tide ×3, Ceaseless Breath ×2, Deep Blight ×2, Endless Brood ×3, Funeral Bell ×1, Grave Teeth ×2, Hungry Pups ×1, Iron Pelt ×3, Keen Nose ×1, Last Meal ×1, Lead Rat Heart ×3, Long Teeth ×1, Miasma ×1, Plague Litters ×1, Plague Tide ×1, Rat King ×1, Rat King's Crown ×1, Red Litter ×1, Second Wind ×3, Wisp Breath ×1.
- Colony by completed minute: 15, 79, 179, 302, 474, 668, 860, 1060.

### Seed 43

- Blight level-up times in elapsed seconds: 20.0, 44.5, 65.6, 91.7, 103.0, 120.9, 136.1, 176.7, 206.8, 237.9, 265.5, 290.4, 314.0, 356.4, 377.2, 410.8, 456.8, 476.0.
- Perks taken: Blight Litter ×1, Bubo Rupture ×1, Carrion Tide ×1, Choking Vapour ×1, Endless Brood ×2, Flea Swarm ×1, Fleas ×1, Funeral Bell ×1, Gnaw ×1, Grave Teeth ×2, Hardy Pelt ×1, Iron Pelt ×3, Lead Rat Heart ×4, Long Teeth ×1, Miasma ×1, Plague Litters ×1, Plague Tide ×1, Rat King ×1, Red Litter ×1, Surge Shockwave ×1, Wisp Breath ×2.
- Colony by completed minute: 2, 2, 9, 12, 16, 80, 143, 253.

### Seed 89

- Blight level-up times in elapsed seconds: 27.3, 55.7, 77.2, 125.6, 150.0, 157.4, 177.3, 192.3, 223.0, 245.3, 283.0, 304.1, 324.1, 343.6, 362.7, 383.9, 409.1, 435.1, 458.1, 482.8, 514.1.
- Perks taken: Black Death ×4, Bubo Rupture ×2, Carrion Tide ×3, Ceaseless Breath ×1, Choking Vapour ×1, Endless Brood ×3, Fleas ×1, Funeral Bell ×1, Gnaw ×2, Gorge ×1, Iron Pelt ×3, Last Meal ×1, Miasma ×1, Plague Tide ×1, Rat King ×1, Rend ×1, Second Wind ×3, Surge Reach ×1, Thick Hide ×1, Tide of Teeth ×1, Wisp Breath ×1.
- Colony by completed minute: 6, 48, 147, 278, 371, 605, 810, 1077, 236.

### Survival with telegraph-aware steering

A fourth non-god run on seed 43 reached the scheduled **20:10** stop alive. It used a fresh save, the same Perk priorities and one extra steering rule to move out of telegraphed strikes. It walked **6,443 m**, reached **29 Landmarks**, met **five Exterminators**, and beat **four**. Its Colony peaked at **3,501**. The build included three stacks each of Endless Brood, Carrion Tide and Second Wind, plus four of Miasma and nine of Black Death. The fifth hunt began at 20:00. The probe stopped ten seconds later.

### Balance changes tested

An early seed-89 tuning run died at 4:16. Another pass produced Colonies above 2,000 and later Exterminators that died in 10–16 seconds. The final settings give the Lead Rat two extra starting health, scale landed damage with Vigilance, cap Endless Brood and Red Litter at three stacks, let later Exterminators resist concentrated Bites, and let the Plague Doctor lead the moving Lead Rat with a telegraphed flask. The three final runs use those settings.

## Flow and save checks

All 18 flow checks passed, including mouse Skip, directional gamepad navigation and selection, Play with a purchased starting Adult and a fresh Perk pool. A separate unload-and-revisit test passed all 53 assertions and restored the fallen kind without residents or a second reward. The flow check exercises Scrap exclusion, the three-card picker, keyboard reroll and selection, rare pool eligibility, both Exterminators, the Plague Doctor's flask, Skip, the results panel, Continue, purchasing a permanent rank and reloading it from disk. The Candle verification uses the shared Candle bot and Phase 0 probe with a private save in the report directory. It completed a 75 s Round and continued through 120.02 s. The actual Candle save SHA-256 before and after was `BFE6517A0B230FDEB37076D1449DC2A1170CC42643AF0A4771C4B3702EE367E4`.

## Shared requests

- The shared Plague Doctor's flask assigns `duration` and `delay` to FirePatch. Its public initializer takes burn time and burn delay. Endless supplies those through `FirePatch.setup` in its own Plague Doctor scene.
- Expose a Corpse-consumed signal on Colony for future modes. Endless emits one from its local Colony subclass.
- In Colony steering, nearly parallel or antiparallel velocity vectors can produce an invalid axis during `Vector3.slerp`. Endless aligns nearly collinear headings before the shared update.
- A public results hook for a bounded, scrollable text row would remove the need for the mode to find its own Perks row after the shared tally is built.

## Glossary requests

None. Individual Perk titles use existing gameplay terms.

## Reproduction

Use the project root and the supplied Godot 4.6.3 console executable for `godot`. The probe's fixed FPS controls simulation time. Its frame samples use the wall clock.

```text
godot --headless --fixed-fps 30 scenes/modes/endless/round.tscn -- --mode=endless --endless-probe --seed=17
godot --headless --fixed-fps 30 scenes/modes/endless/round.tscn -- --mode=endless --endless-probe --seed=43
godot --headless --fixed-fps 30 scenes/modes/endless/round.tscn -- --mode=endless --endless-probe --seed=89
godot --headless --fixed-fps 30 scenes/modes/endless/round.tscn -- --endless-probe --seed=43 --dodge --limit=1210
godot --fixed-fps 30 scenes/modes/endless/round.tscn -- --mode=endless --endless-check --captures --seed=43
godot --fixed-fps 30 --disable-vsync --resolution 3440x1440 scenes/modes/endless/round.tscn -- --god --captures --endless-probe --seed=43
godot --headless --fixed-fps 30 scenes/modes/endless/round.tscn -- --endless-check --landmark-check --seed=43
godot --fixed-fps 60 --disable-vsync --resolution 3440x1440 scenes/modes/endless/round.tscn -- --mode=endless --seed=23 --god --walk --endless-probe
godot --headless --fixed-fps 60 scenes/modes/endless/check_candle.tscn -- --mode=candle --seed=23 --bot --god
godot --disable-vsync --resolution 3440x1440 tests/modes/probe.tscn -- --mode=endless --god --perf --gpu-perf --start-colony=2999 --seed=23
```
