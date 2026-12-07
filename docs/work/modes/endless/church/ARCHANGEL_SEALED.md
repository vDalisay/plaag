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

**Lulls.** Between two phases it rises out of reach for 10 s (its Ward: thresholds 25, 50, 75, the Ward never admits Infection) and two bands of pilgrims run across the ring from outside it: food to rebuild the Colony and fill Rage. It tells where it comes down (a round warning, 1.7 s) and lands, throwing the swarm back.

**Its fall.** The ring's feathers fall outwards and sink, the lantern's pool opens again, the town's clock and the Crowd start again, and the old moult, blank page and burst run.

## How it is drawn

The lace is gone (`seraph.gd`, `wings.gd` `mass()`). A great wing is the arm's three bones, each with its one bone cut along its top (the wing's only light), one covert mass laid along the arm under them and four great black dagged blades fanned from it; the two small pairs are two blades each. Two eyes stand on each great wing and three in the halo (were nine a wing and seven). Enemy ink is on the sword's edge and the halo's inner edge only; the iris rings, circlet, girdle nicks, maw ring and the halo's rim are bone or ink now. The drawing is `cam.size / 56` (the body about 22 % of the view's height) and a wing reaches 0.4 of the view's height from the shoulder, its tips inside the page on any width (the old wings ran past both edges). Nothing to be drawn by anyone else.

## Measured

Probe: `--endless-probe --church=archangel --church-start=250 --church-bot [--church-naive] --limit=600`, mortal unless said. The bot dodges (it walks out of anything told within 2.4 s); `--church-naive` walks to its goal through everything.

| Run | Result | Fight | Phases (s from the seal) | Lulls: pilgrims eaten / sent | Lead hits | Colony seal to fall |
|---|---|---|---|---|---|---|
| seed 43, dodging, 250 | won | 202.1 s (3.4 min); 201.5-206.6 over runs | I 4-51, II 61-106, III 116-172, IV 182-205 | 24/24, 31/32, 37/40 (other runs 17, 5, 20) | 11-19 | 250 to 35 (other runs 4-8) |
| seed 43, naive, 250 | won | 257 s | III took 108 s | | 26 (health 1.5 left) | |
| seed 43, poor (60 rats) | died in III | | | | | |
| seed 57, naive, 250 | won | 200.9-207.3 s | I 4-52, II 62-106, III 116-176, IV 186-210 | 24/24, 10/32, 19/40 (other run 24, 18, 39) | 22 (health 7 left) | 250 to 27 |
| seed 57, dodging, 250 | died in III or IV | | | ate none | 4-12 | |
| seed 57, poor | died in II | | | | | |

Each lull is 10 s. What one cast takes of the swarm (a blow takes at most its share, `TAKES`): sweep about 8 %, cross 8, fan 5, field 10, judge 12, eyes 4-6, eyeline 4-6, lanes 6, wheel 0-4, recall 0-1, landing 1-5, the Last Light's bars 6-13, a shade's blow 6-20. The dodging and the naive bot lose about the same share per cast because the cap binds for both; dodging shows in the Lead Rat's wounds (god runs: 8 for the dodger, 15 for the naive one).

`check_flow` gains `check_archangel`: it comes, the seal holds (ring group, Crowd stopped, town pace under 0.05), the Lead Rat cannot leave, four phases in order, a lull sends pilgrims, the ring falls on its death and the clock starts again. `--endless-check` seeds 43 and 57: `ENDLESS_FLOW checks=76 failed=0`.

## Films

`docs/work/modes/endless/church/films/archangel_sealed/` at 3440x1440, JPG 85, seed 43, the dodging bot, god mode (so the whole fight is seen).

- `before_archangel-*`: the whole fight with the old lace wings: landing, seal, every phase's patterns told (`-warn`) and striking (`-strike`), the kneel (`-open`), the three lulls with pilgrims, the halo breaking, the Last Light with its bars and shades, the fall (`fall-0.35` to `fall-4.65`).
- `archangel-*`: the same fight after the redraw.
- `before_angel_*`, `after_angel_*`: the figure alone at 13, 34, 55 and 70 m of view, standing (`angel`) and kneeling (`angel2`).

## For the clock lane

The clock (`schedule.gd`, merged into horde as 5e3cf01) announces with `archangel_announced(at, warn_seconds)`, grows a ROUND patch and closes it just before `spawn("archangel")`. This lane does not touch `schedule.gd`. The Archangel's descent still opens its own ROUND landing patch (`blaze`, growing over its 4.4 s descent; the seal at 1.6 s left), so when the two meet the landing is told twice. When merging: if it is spawned after `archangel_announced`, start its descent short (`left` about 1.8 s, no `blaze` of its own) so the clock's patch closes straight into the seal; the seal then takes over as it does now.

## Weak

- Dodging buys little of the swarm: the per-blow cap binds for both bots, so a good player's swarm melts nearly as fast as a poor one's. The cap should give way to a real hit test once someone plays it.
- Seed 57's dodging bot died (Lead Rat killed in III or IV, having eaten nothing in its lulls); the naive one won. The lulls' pilgrims are eaten unevenly (5 to 39) and decide too much.
- The kneeling pose reads a little as a spider: its blades hang like legs.
- The wing's bone cuts are thin at 1080p (about 4 px before the page's lines).
- The feathers it sheds in its fall and its descent are still the old bone feathers (`church.bits` "feather"): pale lace for a breath at the end.
- In the Last Light the paper shades read faintly against the lit street.
- `--church-check`'s "Returning Reliquary came earlier" fails here and fails the same on the base 521fb32: older than this lane.
- The descent tells its landing a second time after the clock's announcement (above).
