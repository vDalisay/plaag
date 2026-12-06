# The Black Mother

Opus art lane, branch `mother` (from `horde` at 888f170), 2026-12-06.

The user turned down the Danse Macabre's scythe-swinging Death, both the reaper as a theme and its model, and chose this figure in its place: a cosmic-horror heap of ropes and mouths on goat legs. She drops rats as her young, lashes her ropes through the same sweep and leaves a trail of black birth. Only the drawing changed. Her path, the 2.2 lag behind the Lead Rat, the room kept round him, her growth with girth (`tall = 1.9 * girth^0.7`), the swing (1.25 s, fifteen drawings), the strike, the sweep (`3.4 * tall`, `power * 3`, "dancer"), the dancers, and the Abomination's name and text are all Death's, untouched.

## What she is

She is a black heap of rope and wet folds, 2.4 of her heights from belly to crown, standing on two shaggy goat legs. One unit is `tall` metres; the whole of her is about 3.2 units high, about Death's height under his hood, and 4.9 units with her ropes reared.

- **The heap.** One hide, uneven all round, swollen where she carries her young (knife.gd `Hide`, 16 sides). It is narrower than it is high, so she reads as a mound and not a ball.
- **Five mouths.** No two lie side by side at one height, so they never make a face. The great one sits low on her front, set diagonally; the others are on the upper right, lower left, low right (the slit her young crawl out of) and mid left. An open mouth is mostly black throat, set a little off the middle, with a band of red gum round its edge and long uneven bone teeth from both lips that cross. Its corners are dragged down and one is higher than the other. A shut mouth is a crooked red seam with four teeth standing out of it both ways. The first draft had round red mouths with black middles. Those read as eyes, so they were redrawn.
- **Three lashing ropes,** rooted high on her right, high at the back and mid left. They taper from 0.17 to nothing. Two bone slivers run along the top of each, and three bone hooks stand on its last third.
- **The ropes she stands in.** Seven of them hang from under the heap. They are short in front so her legs show, and the long ones lie on the stones and curl.
- **Five crown ropes** rise and fall over and down her sides like hair, so that no two stand up as ears or horns. There are also **four ropes looping** off her flanks and back in, so her outline is broken by rope.
- **Light.** Ten short knife cuts are set in three families stepping down the turn of the heap, most on the lit front-left, plus two single chips. Each cut is about 5:1 and tapers to nothing. The first draft's long streaks read as gloss on a beetle, so they were recut.
- **Legs.** Each leg runs from the thigh forward to a hock set back, then down a long cannon to cloven hooves in bone with the cleft cut black. Shag hangs off the gaskin, the hock and the fetlock.
- **Her young.** One crawls head first out of the low slit (drawings 1 and 2). Another hangs by its tail from the great mouth's lip (drawings 5 and 6).

Inks: `INK` for the mass in a bone rim; bone for the hooves, teeth and hooks in an ink line; red only inside mouths.

## The drawings

`mother_meshes.gd`, keys `blackmother0` to `blackmother7` (the pox lane's mother sore already uses `mother%d`). The swing is Death's table, `[0, 1, 1, 2, 3, 2, 3, 4, 5, 6, 5, 6, 7, 7, 0]`, at 0.8 lashes a second.

| # | Drawing | Ropes | Heap | Mouths |
|---|---|---|---|---|
| 0 | at rest | hang heavy and coil on the stones | upright | great one half open |
| 1 | gathering | rear up, S-bent, leaning to her right | sways right, rises | young in the slit |
| 2 | wound | high over her right shoulder, tips curled | furthest right, lean -0.30 | great one gaping, young in the slit |
| 3 | held | tips tremble | as 2 | gaping |
| 4 | the lash | thrown down and across the street, low and straight | thrown left after them, lean +0.25 | clenched but one |
| 5 | past it | overshoot and wrap round to her left | lean +0.30 | young hanging from the great mouth |
| 6 | held past | coming down on the stones | lean +0.20 | young hanging |
| 7 | falling back | slack, hauled home | settles | |

**Walk.** She rocks from hoof to hoof on Death's tables: four steps, `rock += [0.04, 0.02, -0.04, -0.02]`. She is lifted off the hoof she rocks away from (`|rock| * 0.6 * tall`), so the other stays on the stones, with a 0.03 bob on the footfall. Death's lift would have floated both hooves. Under reduced motion she only leans with the lash.

**Her young drop.** On frame 4 (out of the low slit), frame 7 (two shaken out by the lash, from under her and her left) and frame 12 (the one hanging lets go), a rat drops from that spout. It falls head first in 0.32 s, tumbling, then runs off from her for 0.9 s with a hop and is gone. They are drawn rats in the street figures' running-rat batch (`draw_body("rat")`, size `1.2 + 0.08 * tall`), not the Colony's, and they change nothing in play. Up to four are alive at once.

## The wake

This replaces Death's `train%d`. Keys `birth0` to `birth2`, eight slots each, from `titan.gd _draw_birth`.

- Each time she has walked 1.5 of her heights from the last patch, a new one is laid where she stands. It is turned to the way she was going, plus 0.3 rad of jitter so the row does not tile.
- While she stands in a patch it stays fresh. Once she leaves it, it shrinks and breaks after 1.2 s, dries to drops after 2.6 s and is gone after 4 s. That is "faded along the way she came": a trail that thins away behind her.
- It is printed flat like the town's stains (effects.md): one black pool with round heads and three narrow bays, drawn out behind, on the flat ink, no rim. Each pool has teardrop drops thrown off it with their tails towards it, one bone cut for the wet (upper left), and one thing lying in it.
  - **`birth0`**: a dead one of her young, pale and curled with a black eye.
  - **`birth1`**: the pool shrunk and broken in two, with a torn shred of caul.
  - **`birth2`**: four drops and a last shred.
- The first draft had raised slicks with bone rims, a caul with a hole and two pinkies each. Those printed as a row of black skulls, so they were redrawn.

## Cost

Triangles from `ART_TRIS` (art film, the real meshes):

| | Before (Death) | After (Black Mother) |
|---|---|---|
| A drawing of the figure | 2492 each | 2374-2552 (mean 2482) |
| Weapon | scythe 212 | none |
| Standing, on the screen | 2704 | 2374-2552 |
| Wake | one `train` 196, while walking | patches of 148 / 105 / 67 |
| Walking, on the screen | 2900 | about 3140 at 5 m/s and girth 1 (tall 2.1: about 2 fresh, 2 broken, 2 dry patches, 660 triangles); about 2720 at girth 5.8 |
| Young | | 0-4 more instances of the existing running-rat batch, no new batch |
| Batches | 12 pools of 3 | 8 pools of 3 + 3 pools of 8 |

Standing, she is below Death. Walking at girth 1 she is about 8 % over, all of it in the wake; past girth about 2.5 she is below. Each of her drawings has the same three blocks as Death's, cut on worker threads and inked one a frame.

## Shares

Measured on the offline print of each drawing (preview.py through `mpv.py`), inside the figure's own outline, with the rim drawn at 3 px. These are not engine crops, which the dancers in front make unreliable.

| Scale | Black | Bone | Red | Largest black |
|---|---|---|---|---|
| 70 px a unit (walking at 34 m) | 73-76 % | 23-25 % | 0.6-1.5 % | 55-70 % |
| 140 px a unit (13 m, or girth 5.8 at 55 m) | 80-83 % | 16-19 % | 0.7-1.6 % | 59-75 % |

Grey comes only from the engine's tone hatching, so the print shows none.

## Checks

- `--endless-check` headless, seeds 43 and 57: PASS, ENDLESS_FLOW 49/49.
- Quick suite: PASS. The editor import ran and made `mother_meshes.gd.uid`, which is committed.
- Films, all in `films/`. Before and after use the same command at 1920x1080 and 3440x1440: `--endless-probe --preview-build=danse --perf-adults=150 --seed=43 --art-film=reap,13,15,0+walk,34,15,0+reap,34,15,900+walk,55,15,900+page,55,15,900+page,34,15,0`. That gives the dancers and the Lead Rat in a live street with the swarm, small (0 kills) and grown (900 kills), a whole swing standing and fifteen drawings walking, and a whole page of each. Every sheet was looked at, before and after, frame by frame. The ones that tell most:
  - `after_1080_reap_34_k900_film.jpg`: the whole lash, grown.
  - `after_1080_reap_13_k0_page.jpg`: the maw, the young in the slit, the reared ropes beside the dancers.
  - `after_1080_walk_34_k0_page.jpg`: her birth thinning away behind her.
  - `after_3440_page_55_k900_page.jpg`: one vast thing over the street at the user's size.

## Decisions

- `reaper_meshes.gd` stays: `church/stage_film.gd` pools Death itself as `great` for the stage sheets. Nothing in the street uses it now.
- The boss and elite galleries place `blackmother0` where they placed `great`.
- No shadows, as with Death.
- The art film can hold the Abomination at a kill count (its fourth number) and lists her pools in ART_TRIS. `titan._death` is now `titan._mother`.

## Weak spots

- **Her legs are mostly hidden.** Death's own path keeps her behind the dancers' line and over the swarm. They show when she walks clear (`after_1080_page_34_k0_film.jpg`, first row).
- **Far off, the heap reads close to a giant black spider or tick.** Her rope nature is carried by the crown, skirt, loop ropes and the cut families; the hide itself is one smooth dome. A ridged, twisted hide would need about 24 sides, roughly 200 more triangles a drawing.
- **The great mouth can still read as an eye.** At its widest, around 55-70 m and for a drawing or two, it is an almond that could be taken for one. The black throat and crossing teeth carry it as a maw up close.
- **The wake repeats when she walks straight.** It is a row of like pools; the jitter and the three stages only partly break it.
- **Her young are big beside the swarm's rats when she is grown.** They vanish after 1.2 s rather than joining the Colony.
- **Some sheets came out greyer.** In some runs the page printed the blacks grey across the whole frame, dancers included (e.g. `after_1080_reap_13_k0_*`). It is not her.
- **Not filmed with reduced motion,** and not filmed over a plain pale street with nothing else near.

## Art still to change

These were outside this lane, drawn as Death:

- The Awakening's `danse` emblem (`awakening.gd`: scythe, hood and two shrouds). Recut by the Dark Young lane below.
- The perk picker's `death` emblem (`picker_emblems.gd`: scythe and hood). It belongs to the Black Death card, not to her, and stays Death.

# Dark Young

Opus art lane, branch `memblem` (from `horde` at d38667a), 2026-12-06.

The user turned down the hooded, reaper-like Shrouds of the Grave Dancer Perk and the Danse's dancing line, and chose to make them the Black Mother's Dark Young, and to call the Abomination The Black Mother. Only drawings, names and texts changed. Damage, timing, counts, radii, Pups, collision, the herd's places and files, the ring and its stamping, the sweeps and their cause ("dancer") are as they were.

## The figure

`young_meshes.gd`, keys `young0` to `young7`, cut with the Exterminators' knife (`bosses/knife.gd`) and the Black Mother's own hooves, mouths, ropes and hooks (`mother_meshes.gd`), so they are plainly hers. It stands about a Shroud's height on the screen: the heap 0.95 to 3.05 units, the ropes above.

- **The heap.** One hide on seven spine points, broad in the middle, hanging over its legs and hunched away at the top where it breaks into ropes. Its skin heaves; a ridge of rope winds round it.
- **One great maw** slashed diagonally across its belly: mostly black throat, a band of red gum, a full row of uneven bone fangs from both lips. Shut (the lash) it is her crooked red seam. A second small mouth high on its flank was cut away: turned side on it printed as a red eye in a pointed head.
- **Two goat legs**, hock set back, cloven bone hooves, and four short ropes it stands in, none in front so the legs show.
- **Three lashing ropes** (two off the left shoulder and back, one low off the right flank), four crown ropes and two loops off its flanks, so the outline is all rope. Only one rope rises in each walking drawing, so no two read as ears or horns.
- **Light.** Four cuts step down the lit front-left along the winding ridge, one lies on the far shoulder and one low on the belly, each tapering to nothing.
- **Inks.** Black in a bone rim; bone for hooves, teeth, hooks and cuts; red only in the maw. No glow, blur or gradient.

| # | Drawing | Ropes | Maw |
|---|---|---|---|
| 0 | lurch onto the left hoof, the heap thrown after it | one dragging | open |
| 1 | up over the left hoof | gathering over its shoulder | half open |
| 2 | lurch onto the right hoof | the low one thrown out right | wide open |
| 3 | wound, bent back | one reared over it and hooked at the page, the others drawn back | gaping |
| 4 | the lash, the heap pitched the other way | thrown down and across the street to its right, low and straight | snapped shut |
| 5 | past it | overshoot and lie curling on the stones | open again |
| 6 | reared on one hoof (ring) | flung up and out | gaping at the sky |
| 7 | stamped on both hooves, squat (ring) | slammed out on the stones | half open |

At 12 drawings a second: walk `[0, 0, 1, 2, 2, 3, 3, 4, 5, 5, 1, 1]`, ring `[6, 6, 6, 6, 7, 7, 5, 5, 5, 6, 6, 6]`. `street_figures.draw_young` rocks it with each drawing's lean and lifts it off the hoof it rocks from. They are cut on the worker threads with hers and inked one a frame, 48 slots a drawing.

## Where it stands in for the Shrouds

- **The Perk** (`street_arms._procession`): one young, or three evolved, plus any extra, at the same points along the trail and with the same strike and sweep. Each jostles 0.2 m about its point, turns towards the Lead Rat and also a little its own way, and lurches on its own foot; sizes 0.90 to 1.04. All of that is drawing only.
- **The Black Mother's herd** (`titan._draw_herd`): her young where the dancers were, same places, files, room round the Lead Rat and ring. Each jostles 0.28 of a size and is 0.9 to 1.1 of a dancer's size; in the ring they stamp nearly together. "The fallen join" is unchanged: the herd still grows with the dead.

## Names and texts

| | Before | After |
|---|---|---|
| Perk | Grave Dancer | Dark Young |
| Its text | A Shroud dances behind the Lead Rat and Bites passers-by for 24 Infection per stack. | One of the Black Mother's young lurches behind the Lead Rat and Bites passers-by for 24 Infection per stack. |
| Evolution | Winding Dance | The Thousand Young |
| Evolved | Three Shrouds dance in your footsteps. Each strikes separately. | Three of her young lurch in your footsteps. Each strikes separately. |
| Card line | A Shroud dances behind. | One of her young lurches behind. |
| Abomination | Danse Macabre | The Black Mother |
| Its text | The fallen join the line. A dancer's kill births two Pups. | Her young follow in a herd. The fallen are born among them. Each kill they make births two Pups. |

Internal keys stay: the Perk `march`, the Abomination `danse`, the cause `dancer`, `dancers()`, `DANCERS`, `_danse`, `_procession`. The glossary gains The Black Mother and Dark Young; Shroud, Plague Ship and The Drowned God are brought up to date.

## Emblems

Two new motifs in the picker source, `brood.py`, cut by `export.py`. Only their two lines were spliced into `picker_cuts.gd`, so no other motif moved.

- **`young`**, the Dark Young card: a trunk of twisted black rope lunging right on two goat legs with black cloven hooves cut in bone at the toe, its ropes rising out of it like a dead tree's and thrown forward, its belly split by a fanged red mouth opening wide to the front. The fiddle is gone.
- **`mother`**, the Awakening plate: the same body as a hill, a forest of ropes rising, one great fanged mouth, two goat legs and the ropes she stands in curled between them. Two of her young stand at her feet in the Shrouds' place, facing her.
- Kept: Death's hood and scythe on the Black Death card, and the `shroud` motif for the Ossuary Clock plate.

Drafts turned down on the way: a round ball with spokes (a germ), small round mouths (eyes), ropes at mid height (a crab), a lens mouth set upright (an eye), jaws opening out of the flank (a slice of melon).

## Cost

| | Before (Shroud dancer) | After (Dark Young) |
|---|---|---|
| A drawing | 3420 triangles | 1807-1841 |
| Perk, on the screen | 1 or 3 dancers | 1 or 3 young, about 46 % fewer triangles |
| Herd at its largest (46) | about 157 000 | about 85 000 |
| Batches | the four `shroud` pools | eight `young` pools of 48; the `shroud` pools stay for the graves and the gallery |

## Shares

On the offline print (`ypv.py`, 70 px a metre, eight drawings): black 59-65 %, bone 34-41 %, red 0.5-1.9 %. The bone counts the print's rim, which is wider than the engine's; the figure is mostly rope, so the rim is a large part of it.

## Checks

- `--endless-check` headless: seed 43 `ENDLESS_FLOW checks=49 failed=0`, seed 57 `ENDLESS_FLOW checks=49 failed=0`.
- Quick suite: `CHECKS_QUICK checks=66 failures=0`.
- Films, all in `films/`, before (`before_young_`) and after (`after_young_`) with the same commands at 1920x1080 and 3440x1440:
  - `one`: `--endless-probe --grant=march --perf-adults=150 --seed=43 --art-film=march,13,15+march,34,15`
  - `three`: the same with `--grant=march,march,march,heel` (evolved).
  - `mother`: `--endless-probe --preview-build=danse --perf-adults=150 --seed=43 --art-film=reap,13,15,0+walk,34,15,0+ring,34,24,0+reap,34,15,900+ring,55,24,900+page,55,15,900`: small and grown, a strike and a ring.
  - `ui`: `--endless-probe --god --seed=43 --film-hand=march,lash,runner --grant-at=11:march,march,heel,runner,runner,runner,fuse --film=14,24 --limit=28`: the picker card and the Awakening plate.
- Every sheet was looked at, before and after.
- The most telling: `after_young_3440_ui_p01_60.jpg` (the plate), `after_young_3440_ui_hand_march.jpg` (the card), `after_young_3440_mother_page_55_k900_page.jpg` (the herd grown), `after_young_3440_mother_reap_13_k0_page.jpg` (the herd close).

## Decisions

- The young are drawn as hers, from her own parts, rather than as a new kind of thing.
- One mouth, not two (see the figure).
- Jostle and turning are drawing only; the strike points are the old ones.
- The plate's young face her, and stand low and out at the corners so her legs show between the glory's rays.
- Her emblem has two legs, as she has in the street; a three-legged draft was dropped.
- The Black Death card keeps Death.

## Weak spots

- **Legs are lost in the swarm.** The young stand in the Colony; their legs show only at the herd's edge and in close views.
- **Close up the cut family can read as ribs,** and with legs and skirt ropes a young can read as a beetle. Far off it reads as a black heap with a red mouth, which is what is wanted.
- **The one rope reared in each walking drawing** curls at its tip and can read as a scorpion's tail at 13 m.
- **Black on black.** Over the swarm the young are carried by their rim, maw and cuts alone.
- **A mouth seen edge-on can read as an eye.** When a young is turned away or half hidden behind another, its maw shows only as a small red spot at the tip of a black lobe (`after_young_3440_mother_reap_13_k0_page.jpg`, left). The fix, if it is wanted, is to hide the red when the maw faces more than about 70 degrees from the camera, or to let the teeth stand out past the lips so the edge shows bone, not a dot.
- **On the plate the glory's rays run in between her legs,** which busies her lower half.
- **Not filmed with reduced motion.** Some sheets print greyer across the whole frame, as the Mother lane saw; it is not the figure.

## Still drawn as Shrouds

Outside this lane, and left as they are:

- The Ossuary Clock's twelve ringers round the dial, and its midnight (`titan._clock`, `titan._midnight`), and its plate (`awakening.gd` "clock").
- The hurled Shrouds, sewn bundles (`street_arms.gd`, `bundle`), and on the Bell Foundry and Plague Ship plates.
- The Open Grave's Shrouds (`open_graves.gd`).
- The plague cart's ringer (`sickness.gd`).
- The boss gallery's dancers (`bosses/gallery.gd`).

No art is left to draw for this change.