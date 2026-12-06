# Contrast and pressure

Plan of 2026-12-06. The user studied two games:
- **20 Minutes Till Dawn**, for contrast with a limited palette: enemies mostly grey, white and black; red for the UI, boss details and encirclements; bosses with distinct shapes.
- **Be My Horde**, for pressure and growth: an enrage meter, a swarm that visibly changes, gradual enemy turnover, timed squads and encirclements, a long patterned end boss with a big bar, convenience upgrades, new-type announcements, and several areas.

The decisions below were settled with the user in one grilling session. The words are in GLOSSARY.md: **Rage**, **Breed**, **Area**, **Hue and Cry**, **Cordon**.

## Decisions

### Look
1. **Value ladder.** Done (docs/adr/0008). Eleven looks were filmed (docs/work/look/LOOK.md). The user chose lantern, now the default, with `--look=today` kept as a flag. Step 1 (the look, items 1-5) is done on the `look` branch; what still needs drawing is listed in LOOK.md under "Art needed".
2. **Red is the player's** (ADR 0005 stands). Red is kept on the HUD, the Colony's bites, blood, mouths and eyes, the Lead Rat's line and our Surge ring. It leaves the props (stalls, awnings, roofs, torch flames).
3. **Danger is the enemy's ink**, playing the part red plays in 20 Minutes Till Dawn: boss details, telegraphs, Cordon lines, elite outlines and boss bars. Ordinary townsfolk are grey, white and black, with no teal cloth.
4. **Bosses keep distinct silhouettes** with enemy-ink details. Review them in the look pass.

### Bosses
5. **The big boss bar** sits at the top, under the Blight tail. It shows the boss's name and drains, like Dark Souls: it empties as Infection rises. Each Ward is a layer, and when one empties the next shows beneath.
   - Every Exterminator, Church foe and Area end boss gets it.
6. **The end boss fight is sealed.** When the end boss lands (the Archangel, for the town), its square seals, and the Crowd and the clock stop.
   - It lasts 3 to 4 minutes over 3 or 4 layered phases.
   - Each phase has telegraphed attack patterns that make the player move, then a lull where the boss withdraws, so the Colony can rebuild.
   - Settled for the Archangel (2026-12-06):
     - **The seal:** its feathers drive into the street in a ring round the square, in the enemy ink. The lantern's pool narrows to the ring.
     - **The phases:** its three phases stand: I, the sword sweeps and the feathers; II, the burning wheel and the judgement that whitens the page; III, the halo breaks and it does all of that faster. A fourth follows, **the Last Light**: it rises above the page, its eyes sweep beams the swarm must keep out of, and it calls the Church's dead back. Then it falls for good.
     - **The lulls:** it rises out of reach for about 10 s while pilgrims and penitents flee across the ring. They are food to rebuild the Colony and fill Rage.
     - **The start:** it comes on the clock at 15:00, announced like a Hue and Cry.

### Pressure
7. **Turnover: a new baseline, the old one out.** Each new hostile kind is announced by a **Hue and Cry** of it charging the Lead Rat, with its toast. Over the next minute or so, the weakest older kind thins out, so only about three kinds walk the street at once.
8. **Timed events.**
   - A **Hue and Cry** comes about every 90 s, often of the newest kind.
   - A **Cordon** comes about every 3 min: the Watch or a torch mob rings the Lead Rat and closes in, its line in the enemy ink, until the Colony bites through.
   - Both scale with Vigilance.
9. **Area length.** An Area lasts about 15 minutes before its end boss (the Archangel is at about 12 today). The Church's hours stretch to match.

### The Colony
10. **Rage** has its own key and its own meter. It fills from kills and Bites. With at least a third, the player enrages the Colony: until the meter burns out, every Adult Bites harder and runs faster, the Colony's eyes and cuts print red, and it has its own sound. Surge stays free, so nothing that hangs on it changes.
11. **Breeds come from Perks.** Each Breed's share of births grows with its stacks, so the swarm visibly changes with the build. The first four:
    - **Bloaters**: burst when they die, hurting the people round them.
    - **Plague-bearers**: their Bites leave a cloud of Infection.
    - **Sewer Brutes**: big and slow; they take several blows and knock people down.
    - **Runners**: fast; they dart ahead and drag people down.
12. **Nest conveniences**, with cheap first ranks:
    - **Build odds**: a fourth card in each hand, a lock to keep one card into the next hand, and a starting lean toward a chosen Archetype.
    - **Rage**: start with some, fill it faster, burn it slower.
    - **Head start**: more rats at the start and a quicker first hand.
    - **Fewer chores**: Feed without stopping, Rage that can fire itself when full, and Bones and Finds that fly to the Lead Rat.

### Areas
13. **The Areas run on a fixed road:** the town, then the Harbour, the Plague Pits, the Countryside and the Abbey. Beating an Area's end boss offers "End here" or "Walk on" to the next. Each Area has its own ground, buildings, townsfolk and end boss, and is harder than the last.
14. **One end boss per Area; the Archangel ends the road** (settled 2026-12-07, after Risk of Rain 1's final boss). The Abbey moved to the end of the road for it. The town gets an end boss of its own, chosen with the Areas step.
    - **Exterminators are Area-bound:** one or two walk in per Area, each Area with its own, instead of all four rotating every 4 minutes.
    - **Bosses grow stronger down the road** by patterns and Wards: later bosses carry more Wards (more layers on the boss bar) and more, faster and wider patterns, and their numbers rise too.
    - **Until the Areas step lands,** the town keeps today's bosses and the Archangel at 15:00, so the sealed fight built in step 5 carries over to the Abbey.
    - **The Archangel's attacks** reach the whole screen and beyond, like a cross whose arms run off every edge. They are overpowered but fair: each is telegraphed in the enemy ink and leaves a dodge a moving swarm can find. Every phase escalates.

## Order and lanes
The order is readability first. Every step is filmed and checked before it merges into horde.
- Opus plans, reviews and draws, and implements when needed.
- Up to two Neon lanes implement code with existing art, and list the art they need.

| # | Step | Lane | Notes |
|---|------|------|-------|
| 1 | Chosen look made default; danger-ink pass; boss silhouette review | Opus | Waits for the user's pick from the `look` renders. Write ADR 0008 (value ladder: ordinary enemies grey, danger in the enemy ink) with it. |
| 2 | Big boss bar, drained and layered by Ward, for every boss | Neon (`bossbar`) | Stand-in drawing from today's HUD gauge; Opus recuts it in the chosen look. |
| 3 | Turnover ladder, Hue and Cry, Cordon | Neon (`pressure`) | Built over today's kinds. Art needed: the stronger baseline kinds the ladder wants later. |
| 4 | Rage | Neon, then Opus | Neon: the meter, key, fill, burn and effect on Adults. Opus: the meter's drawing, the red period, the sound. |
| 5 | The sealed Archangel fight; 15-minute Area; Church hours stretched | Opus designs and draws, Neon implements | Grill the Archangel's phases and patterns first. |
| 6 | Breeds | Opus draws, Neon or Opus codes | A per-rat Breed in the native Colony (an ADR on the storage). Four Perks; numbers tuned by bot runs. |
| 7 | Nest conveniences | Neon, Opus icons | Prices on the Nest's curve with cheap first ranks. |
| 8 | Areas, the Harbour first | Opus, with Neon for Walk-on flow | Grill each Area's roster and end boss when its turn comes. |

## Still open (grill when the step comes)
- Settled: the look is lantern (step 1, ADR 0008); Rage is on Q and the left shoulder (step 4); the Archangel's fight is in Decision 6 (step 5).
- The Breeds' numbers and their Perks' names and Archetypes (step 6).
- Each Area's townsfolk and end boss (step 8).
