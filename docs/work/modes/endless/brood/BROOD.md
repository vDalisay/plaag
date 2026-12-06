# Brood

Opus art lane, branch `brood` (from `horde` at 9f8e82f), 2026-12-06.

The user turned down the reaper-like Shrouds and asked for every one left to be the Black Mother's: "Convert them all". The last lane made the Grave Dancer's and the Danse's Shrouds her Dark Young. This lane does the rest. Only drawings, names and texts changed: damage, timing, counts, radii, sweeps, causes, Pups and collision are as they were.

## What replaced each Shroud

| Where | Before | After |
|---|---|---|
| The Ossuary Clock's dial (`titan._clock`) | twelve bell-ringing Shrouds on the ring of rats, the lit ones bigger and swinging harder | twelve Dark Young, each turned in to the Lead Rat, standing 0.8 of their height outside the ring of rats so they are black on paper, not on the rats. The hours struck so far rear and stamp (her ring drawings, 1.25 size), the rest lurch in place (walk, 0.9). Sizes and beats as before; every strike is still inside its sweep. |
| The Clock's midnight (`titan._midnight`) | the last four ringers, the newest bowing | the last four young: the hour just struck lashes (drawing 4), the one before is past the lash (5), the older ones squat stamped (7). |
| The Open Grave (`open_graves.gd`, Perk `mortar`) | Shrouds up to the waist, clawing | her young claw up to the hips, ropes flung up and reaching (drawings 6, 3, 6, 1 by turns, each its own way), lash down at the strike (4), sink back past the lash (5) and squat (7). They rise from 4.2 to 1.2 of their size below the street, so the legs stay in the earth. Same count, places and timing. |
| The Plague Ship's hurled shells (`street_arms._flight_tick`, `burst`) | a trussed Shroud (`bundle`) that split and left its sheet (`rag`) | **her caul** (new, `caul_meshes.gd`): a black birth sac lumpy with her young, flying with the bundle's spin. It splits on landing as before; what stays is **the torn caul** (`caul_torn`). |
| The Open Grave shutting | left a sheet | leaves the torn caul. |
| The Dead Cart's leader (`sickness._draw_cart`, Perk `carts`) | a bell-ringing Shroud walking ahead | one of her young lurching ahead, turned up to 1 rad toward the way the cart goes. |
| The Dead Cart's load | trussed Shrouds with torn faces, red eyes, rat tails and snouts | the same sheets as corpses: no face, eyes, tails or snout, the seam stitched up over the head. A tipped cart still leaves its sheet. |
| The Ossuary Clock plate | four `shroud` marks round the ring | four `young`, each facing in. |
| The Bell Foundry plate | three hurled `bundle` marks | three of her young climbing out of open graves (new motif `grave_young`). |
| The Plague Ship plate | two hurled `bundle` marks | two of her cauls flying outward (new motif `caul`). |
| The Open Grave card | `grave`: a hand in its winding sheet clawing out | `grave_young`. Not in the brief, but it was a Shroud on screen. |
| The dev boss gallery (`bosses/gallery.gd`) | four dancers | four young. |

## New drawings

- **The caul** (`caul_meshes.gd` `whole()`, key `caul`, 24 slots). A sac on seven spine points along +y, centred 1.2 up like the bundle so the flight code is unchanged, bent like a bean, swollen by seven lumps where her young press out. Three long knife cuts of uneven length step down its lit front-left, two more curve round lumps and one lies on the right, each tapering to nothing. A crooked red split runs across its front with one young through it head first (her `_young`). Three tails come out of the round end; her bitten cord trails from the knot, a bone sliver along it, frayed at the end. Black in a bone rim, red only in the split.
- **The torn caul** (`torn()`, key `caul_torn`, 48 slots, kept like the sheet). A wet black pool printed flat (her `_pool`, 40 points) with the skin peeled back round it in six flaps of uneven length, one turned over at the tip to show its pale inside, her cord slack on the stones beside it, and her wet cut from the upper left. No red.
- **Motifs** in `brood.py`, each spliced alone into `picker_cuts.gd` (no other motif moved): `caul` (a long black sac, her cord trailing, two tails, one young through a red tear in its back) and `grave_young` (the old grave's earth, hole and stone with one of her young climbing out: a leaning heap, a fanged red mouth set across it, ropes reaching over the edge). Drafts turned down: a round caul with knob lumps and legs (a bug, its split and head a smiling face); an upright grave young with the mouth in the middle (a face with horns).

## Names and texts

| | Before | After |
|---|---|---|
| The Ossuary Clock | ... Twelve Shrouds then strike around the dial. ... | ... Twelve Dark Young then strike around the dial. ... |
| Open Grave | ... The Shrouds in it Bite for 32 Infection per stack. | ... The Black Mother's young climb out of it and Bite for 32 Infection per stack. |

Internal keys stay (`march`, `mortar`, `carts`, `clock`, `dancer`, `hour`, `bundle`, `rag`). No other on-screen text named Shrouds. The glossary's **Shroud** is now the sheet the dead are sewn in (the carts' dead, Death on the Black Death card); **Caul** is new; **The Black Mother**, **Dark Young** and **Plague Ship** say where her young and cauls serve.

## Cost

Triangles from `ART_TRIS` (art film, the real meshes):

| | Before | After |
|---|---|---|
| A ringer / dancer | 3254 / 3420 | a young, 1807-1841 |
| The Clock's dial, twelve, plus four at midnight | about 52 000 | about 29 000 |
| An Open Grave, three risers | about 10 300 | about 5 500 |
| A hurled shell | 3080 | 1165 |
| What a burst leaves lying (48 kept at most) | 66 each, 3 200 at most | 345 each, 16 600 at most |
| The cart's leader | 3254 | about 1840 |
| One of the cart's dead (8 at most) | 3080 | 2692 |
| Batches | `shroud0-3`, `ringer0-1`, `bundle`, `rag` | `caul`, `caul_torn`, `bundle`, `rag`; her young's eight pools grow from 48 to 64 slots for the graves |

Everything is cheaper except the torn cauls lying in the street, which cost five times the old sheet. At their cap that is 13 000 more triangles in one batch; it is reached only after 48 bursts and graves.

## Removed

`draw_dancer`, the `shroud0-3` and `ringer0-1` pools, and from `shroud_meshes.gd` the dancer, its poses and the ringers' poses, sleeves, faces, tails, snouts, handbells and the standing profile. The block, inks, sheet, seam, ropes and binding stay: the cart's dead and the sheet use them, and most figures are cut with the block and inks. The motifs nothing shows any more (`shroud`, `bundle`, `grave`) are gone from the source and the cuts. `reaper_meshes.gd` stays for `church/stage_film.gd`.

## Left alone

- **The Church's bell ringers** (`church/bell.gd`, `church/people.gd`, `church/plate_art.gd`): townsfolk enemies, not Shrouds.
- **The Miasma Perk's `vapour` emblem**: its `shroudman` motif is, despite the name, a townsperson struck down, arms thrown up and head back, over a cloud. Nothing hooded.
- **The town yards** (`town/chunk.gd`, `_yard("shrouds", ...)`): sheets drying in a yard.
- **The Black Death card's Death** (`death`: scythe and hood).
- The cart's dead and the sheet a tipped cart leaves: corpses in winding sheets, as the brief asks.

## Checks

- `--endless-check` headless, seeds 43 and 57: `ENDLESS_FLOW checks=49 failed=0` both.
- Quick suite: `CHECKS_QUICK checks=66 failures=0`.
- Films in `films/`, before and after with the same commands. The art film gained brood scenes that wait for their moment and turn the page to it (`shell`, `split`, `grave`, `cart`, `midnight`):
  - `clock` (1920x1080 and 3440x1440): `--endless-probe --preview-build=clock --grant=mortar,carts --perf-adults=150 --seed=43 --film=900 --art-film=midnight,34,6+grave,20,8`
  - `ship` (both sizes): the same with `--preview-build=ship` and `--art-film=shell,24,14+split,24,4+cart,24,6`
  - plates (3440x1440): `--endless-probe --preview-build=<clock|foundry|ship> --perf-adults=150 --seed=43 --film=7 --limit=9`, the plate at 1.6 s.
- Frames are named `<before|after>_<1080|3440>_<build>_<scene>.jpg` and `<before|after>_3440_plate_<build>.jpg`: 26 page frames, JPG 85, 35 MB. Every frame was looked at. The most telling: `after_3440_clock_midnight.jpg` (the dial), `after_1080_clock_grave.jpg` (a grave and the dial close), `after_1080_ship_shell.jpg` (a caul in flight, its split and tails), `after_3440_plate_foundry.jpg`. In `after_3440_ship_shell.jpg` the caul is caught low beside the ship's brood and is hard to find.

## Decisions

- The torn caul replaces the sheet wherever a caul bursts or a grave shuts; a tipped cart keeps its sheet (`burst` takes the pool to leave).
- The cart's dead keep the bundle mesh but lose everything that made them Shrouds.
- The Clock's young stand off the ring of rats; on it they were black on black.
- The Open Grave card was changed too, though the brief did not list it.
- Plates: young climbing out of graves for the Foundry (its graves are what the bell tolls open), cauls for the Ship.

## Weak spots

- **The Clock reads darker.** The white ringers made a bright ring; twelve black young make it a dark band carried by their red mouths and rims. Midnight's young are hard to pick out among the dial's.
- **The Open Grave's young are a black tangle** seen from above, their mouths mostly turned to the sky; they read as something black climbing out, less as her young.
- **The caul is small in flight** (about 80 px long at 1080p and 24 m): a black sac with a curled cord. Its split and the young in it read only close. The cord's curl can read as a pig's tail.
- **The split is hidden** by the burst's own black star in its first drawings; the torn caul shows once that clears.
- **The cart's young is lost over dark ground**, and it is turned partly away from the page when the cart goes up the screen.
- **The torn caul costs more** than the sheet (see Cost).
- Not filmed with reduced motion.
