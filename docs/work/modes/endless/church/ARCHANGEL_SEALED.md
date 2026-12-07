# The Archangel, sealed: handover

Step 5 of the contrast-and-pressure plan (Decision 6), on branch `angel`. Opus designed, drew and built it. The code is `scripts/modes/endless/church/archangel.gd`; the light it draws with is `light.gd` and `shaders/church/light.gdshader`; its Wards are the lulls in `bosses/ward.gd`.

## What it does

**The seal.** It comes down over the square it was sent to (it glides to keep the Lead Rat well inside). As it lands its feathers drive into the street in a ring round the square, one after another from where it faces, in the enemy ink: quill blocks (`works.gd` `quill()`, ink with an enemy-ink edge) and the enemy-ink rim line (`vfx_areas` `ENEMY_RIM`). The lantern's pool narrows to the ring (`page.gdshader`, the global `endless_ring`), the Crowd stops coming (`crowd.gd`, group `archangel_seal`), the town's clock stops (`RoundDirector.set_pace(0.01)`), the Vigilance director sends nobody. The Lead Rat is held inside the ring and the Crowd pushed out of it, except the pilgrims of a lull.

**Four phases**, every blow across the whole page and off its edges, every one told first by a thin line of the Church's ink, or by eyes shut in the street, every one with a way out:

| Phase | Pattern | Made of | Tell | The way out |
|---|---|---|---|---|
| I | sweep | its sword | the sector it will cut, outlined | behind it, or under its arm (8 m) |
| I | fan | feathers thrown from a wing | five lines from the wing off the page | between two lines; at its feet |
| I, II | cross | feathers driven into the street on the Lead Rat, from the middle out along four arms off every edge | the cross, a thin line thickening | a quarter between the arms; far out, a beat later |
| I | rain | feathers driven in in lanes | lanes | between them |
| all | recall | the feathers it laid called back to its wing, cutting | a line from each feather to it | off the lines; under it nothing is cut |
| II, III | wheel | its wheel of eyes: spokes of light full of eyes, turning one way then the other | the spokes outlined | between two spokes, walking with them; under it |
| II, III | eyes | eyes cut shut into the street round the Lead Rat, one under it, opening together | shut eyes, lids thickening, then a crack | between them |
| II, III | eyeline | lines of eyes from it out past the page, one through the Lead Rat, opening one after another | shut eyes in lines | step off the line |
| II, III | judge | the judgement: the page white and full of its eyes but for the shadows of its wings | the shelters, outlined as folded wings | a shadow (one always within reach) |
| III | field | a field of its eyes over the whole ring, one lane across it left bare | the field shut | the bare lane |
| III | fan2, star, sweep2 | two volleys from both wings; the cross and the saltire at once; the sword there and back | as above | as above, in turn |
| IV | beam | its eyes' light: bars full of eyes sliding over the ring, each with one gap | the bars outlined | stand in the gap as it passes |
| IV | the Church's dead | the Reliquary's blaze (three turning arms), the Inquisitor's cross through himself, the Bell's toll (a ring running out, one gap) | each its own | each its own |

Phase III begins when its halo breaks. In the Last Light it rises out of reach (no longer townsfolk) and calls back the Church's dead as shades printed in paper inside an ink line (the cast's flash pool): the Reliquary, the Inquisitor and the Bell, the three end bosses already built (the Cherub is left out until it is built). I read "the Church's dead" as the beaten bosses because it reprises the Church's hours with silhouettes the player knows and reuses their meshes. Each shade eaten takes its share of what is left of the Archangel; with the last it falls for good.

**Lulls.** Between two phases it rises out of reach for 10 s (its Ward: thresholds 25, 50, 75, the Ward never admits Infection) and two bands of pilgrims come in over the ring from two ways far apart, run (5.5 m/s) at the middle of the Colony where it is gathered round the Lead Rat, slow to a walk among it (within 4 m) and pass through on either side of its middle: food to rebuild the Colony and fill Rage. It shakes the Colony off as it rises, but only a little (5 m), so the Colony is there to meet them. It tells where it comes down (a round warning, 1.7 s) and lands, throwing the Colony back; it rests 2.2 s after (2.4 s after its first landing) so the Colony can gather before the next blow.

**Hits.** A blow takes every rat that stands in it when it strikes, tested against where each one is (`_hits()`); a ceiling per blow (`CEILING`, 10-40 % of the Colony) only bounds the worst case of a Colony that stands where it was aimed. Tells are 2.4, 2.1, 1.8 and 1.7 s by phase, long enough for a Colony and not only its Lead Rat. The Colony steps out of a danger circle only once its Lead Rat is out of the blow, so it is led out whole; a sweep no longer throws the Colony. A blow takes 1.2 off the Lead Rat when it stands in it, the judgement 1.6.

**Its fall.** The ring's feathers fall outwards and sink, the lantern's pool opens again, the town's clock and the Crowd start again, and the old moult, blank page and burst run.

## How it is drawn

The lace is gone (`seraph.gd`, `wings.gd` `mass()`). A great wing is the arm's three bones, each with its one bone cut along its top (the wing's only light), one covert mass laid along the arm under them and four great black dagged blades fanned from it; the two small pairs are two blades each. Two eyes stand on each great wing and three in the halo (were nine a wing and seven). Enemy ink is on the sword's edge and the halo's inner edge only; the iris rings, circlet, girdle nicks, maw ring and the halo's rim are bone or ink now. The drawing is `cam.size / 56` (the body about 22 % of the view's height) and a wing reaches 0.4 of the view's height from the shoulder, its tips inside the page on any width (the old wings ran past both edges). Nothing to be drawn by anyone else.

Polish (branch `angel2`): the kneel is a fallen angel (`wings.gd` "fallen" and "fallen_l": one great wing laid along the street, the other broken back, the small pairs over its back and flat in the dirt; the two sides no longer mirror, `wide_left`); each arm bone's cut is a full-width sliver set inside the black (`seraph.gd` `pinion()`, about 7-9 px at 1080p in the widest view, was 2-3); the feathers it sheds in its descent, lulls and fall are black like its wings, dagged, one bone cut down the shaft (`seraph.gd` feather 8, `works.gd` "feather"); the Last Light's shades are the same blocks printed in paper inside an ink line 2.4 times as broad (`cast.gd` `ghost()`), black when struck.

## Measured

Probe: `--endless-probe --church=archangel --church-start=250 --church-bot [--church-naive] --limit=600`, mortal unless said. The dodging bot reads what is told 3.2 s ahead and leads its whole Colony out: it picks once the nearest place where its Colony, as far as it can follow, would stand clear, waits there, and holds back its surge while it does (`bait()`, `probe.gd`); in a lull it waits for the pilgrims and goes into them only within 8 m. `--church-naive` walks to its goal (the Archangel) through everything. Per cast is the share of the Colony one cast takes, the landing and the recall left out.

Polish, final code (`angel2`), one run each unless said:

| Run | Result | Fight | Phases (s from the seal) | Lulls: eaten / sent (Colony then) | Lead hits | Colony seal to fall | Per cast |
|---|---|---|---|---|---|---|---|
| seed 43, dodging, 250 | won, 21.7 of 28 health | 194.7 s | I 4-52, II 62-106, III 116-161, IV 171-199 | 23/24 (190), 31/32 (163), 39/40 (43) | 6 | 250 to 7 | 6.0 % |
| seed 43, naive, 250 | died in III | | I 4-57, II 67-119 | 6/24, 6/32 | 7 | | 11.6 % |
| seed 43, poor (60), dodging | won, 2.9 health left (died in 3 of 5 runs while tuning) | 248 s | II took 78 s | 8/24, 16/32, 14/40 | 15 | 60 to 2 | |
| seed 57, dodging, 250 | won, 6.5 of 8 health | 200.5 s | I 4-52, II 62-107, III 117-166, IV 176-205 | 17/24 (182), 26/32 (62), 10/40 (16) | 5 | 250 to 3 | 8.2 % |
| seed 57, naive, 250 | died in III | | | 10/24, 8/32 | 11 | | 12.5 % |
| seed 57, poor (60), dodging | won (in all 5 runs while tuning) | 205 s | | 15/24, 14/32, 22/40 | 4 | 60 to 4 | |

God mode, seeds 43, 57, 44, 45, bot and naive each: the dodging bot loses 7.3 % of its Colony per cast, the naive one 12.7 % (seed 43: 6.8 against 13.0; seed 57: 6.8 against 12.5). The dodging bot ate 279 of 384 pilgrims (10 of 12 lulls more than half), the naive one 165. Its Colony at the first lull is about 190 against the naive one's 75, at the second about 115 against 27, at the third about 20 against 1; its Lead Rat is struck 4-18 times against 17-26. Before this lane both lost about 6.5 % per cast (the cap bound for both). Per kind, dodging against naive: cross 11 against 39 %, eyes 7 against 23, judge 14 against 25, field 34 against 30 (one bare lane is narrow for a great Colony), sweep and wheel 0-2 for both, fan 4 against 3, the Last Light's bars 10 against 13 and the shades' blows 18-20 against 19-30.

Each lull is 10 s. `check_flow` gains `check_archangel`: it comes, the seal holds (ring group, Crowd stopped, town pace under 0.05), the Lead Rat cannot leave, four phases in order, a lull sends pilgrims, the ring falls on its death and the clock starts again. `--church-check`'s "Returning Reliquary came earlier" passes again: jumping the clock 280 s carries the year over several steps, a step opens the picker, and the picker holds the Church's hours (`schedule.gd` `_quiet()`); the check now answers the picker as its own loop does and waits up to 120 frames for the Reliquary. All nine of its checks pass, but now and then the run logs `Parameter "material" is null` (the headless renderer, `material_get_instance_shader_parameters`) 6-14 times while an Archangel dies, and the runner counts that as a failure. It is older than this lane: 2 of 14 runs on the game scripts before it (d903c15) did it, about 1 in 4 on this branch.

## Films

`docs/work/modes/endless/church/films/archangel_sealed/` at 3440x1440, JPG 85, seed 43, the dodging bot, god mode (so the whole fight is seen).

- `before_archangel-*`: the whole fight with the old lace wings: landing, seal, every phase's patterns told (`-warn`) and striking (`-strike`), the kneel (`-open`), the three lulls with pilgrims, the halo breaking, the Last Light with its bars and shades, the fall (`fall-0.35` to `fall-4.65`).
- `archangel-*`: the same fight after the redraw.
- `before_angel_*`, `after_angel_*`: the figure alone at 13, 34, 55 and 70 m of view, standing (`angel`) and kneeling (`angel2`).

`docs/work/modes/endless/church/films/archangel_polish/`, the polish, 3440x1440, JPG 85, seed 43, the dodging bot, god mode, 18 frames: `before_*` and `after_*` for the kneel (`kneel_in_fight`, `kneel_34m` alone), the bone cuts (`bone_cuts_55m`, `bone_cuts_70m`, alone), the shed feathers (`shed_feathers_seal`) and the Last Light's shades (`last_light_shades`); `dodge_eyes_*` and `dodge_cross_*`, a blow told (`warn`) and struck (`strike`) with the Colony led out of it; `lull_arrive` and `lull_eaten`, the pilgrims running into the Colony and eaten.

## For the clock lane

The clock (`schedule.gd`, merged into horde as 5e3cf01) announces with `archangel_announced(at, warn_seconds)`, grows a ROUND patch and closes it just before `spawn("archangel")`. This lane does not touch `schedule.gd`. The Archangel's descent still opens its own ROUND landing patch (`blaze`, growing over its 4.4 s descent; the seal at 1.6 s left), so when the two meet the landing is told twice. When merging: if it is spawned after `archangel_announced`, start its descent short (`left` about 1.8 s, no `blaze` of its own) so the clock's patch closes straight into the seal; the seal then takes over as it does now.

## Weak

- A poor build is not killed. The 60-rat dodging bot won seed 57 in all five runs and seed 43 in two of five (2.9 health left). No tuning of the present knobs separates it from the 250-rat one: the Archangel's meter is fed nearly as hard by the Lead Rat and a few rats as by 250 (bite pressure about 100 against 300 %/s on a curve that is full by then), blows take shares and a small Colony fits the gaps (it loses about 5 % a cast to the great one's 6-7), and the Lead Rat infects a lull's pilgrims by touch, so a Colony of 12 still eats most of 40. Tried and dropped: the meter's half-pressure raised to the Lead Rat's own bite (the poor's phases ran 35 % longer and it still won seed 57; a Colony wiped out then took 600 s), the pace held back under 100 rats (the good Colony spiralled: timed out on 43, died on 57), pilgrims keeping their pace through the Colony instead of slowing among it (worse lulls, no change). It needs a design call: time pressure on the seal, or the Colony shielding its Lead Rat from the light.
- The fight still grinds a good Colony down: 250 to 3-17 at its fall, about 20 at the third lull. The field (one bare lane) takes a third of a great Colony even when it dodges, more than the naive bot loses to it.
- The third lull is eaten unevenly (4 to 39 of 40), since by then both Colonies are small.
- The naive bot (stands in everything) now dies on both seeds when mortal: a blow takes 1.2 off the Lead Rat (was 0.75), the judgement 1.6.
- The descent tells its landing a second time after the clock's announcement (above).
- `--church-check` sometimes fails on an engine error logged while an Archangel dies (`Parameter "material" is null`, the headless renderer), its checks all passing; older than this lane, not found (Measured).
