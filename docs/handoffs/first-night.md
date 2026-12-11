# The First Night and pointer-led Surge (2026-12-11)

Built from docs/plan/first-night.md (decisions docs/adr/0012 and 0013; words in GLOSSARY.md). Branch `firstnight`, started at a59fd282, merged into `horde` so playgame.bat runs it. Art and code by Opus, one lane after another.

## What was built

### Pointer-led Surge, everywhere (b1072bdf)

- Holding Surge sends the Adults to the ground under the pointer, or under the right stick's aim on a pad. The native Colony has a point target (`colony_sim.cpp`, `colony_step.cpp`), and `lead_rat.gd` casts the pointer onto the ground each frame.
- On the way the Adults Bite whoever they pass. At the spot they swarm whoever is in the Surge radius. Letting go brings them back into their Follow. Pointing at the Lead Rat (within 2.5 m) is the old Surge round it. WASD steers the Lead Rat throughout.
- Abominations (giants, the Plague Ship, the Living Tide, the Great Crow, the Drowned God) aim at the same spot.
- A woodcut reticle replaces the cursor in play (`scripts/ui/surge_reticle.gd`): four claw cuts round a speck of red that close in while Surge is held. The Surge's area mark is held on the ground at the spot.

### The First Night (4ec20f71, adcf54f7, c0f48318, 7532b511)

The conductor is `scripts/modes/endless/first_night/first_night.gd`. It runs on the real Endless Round with the town's systems switched off: no Vigilance, Bands, Exterminators, Church, Landmarks, rites or Finds. Its road is made of the Countryside's own streets running west to east, with the gate's yard at the east end.

Eight lessons. Each one is a checkpoint, and each has one line with its key cap at the foot of the page (`lesson_line.gd`):

| # | Lesson | Lines (abridged) | Size as it begins |
|---|---|---|---|
| 0 | Under the tree | Walk; run into the small ones: you pounce | 35 % |
| 1 | The hen | Kill her; stand still on her to Feed; first hand. Then a cat hunts you | 35 % |
| 2 | Scraps | Walk over Scraps: Pestilence and Bones | 55 % |
| 3 | The Drunkard | Asleep, bite him; stand on him: Gorge; his purse: Bones. His meals birth the first Pups | 55 % |
| 4 | Surge | Walk and stop; hold and the Adults go where you point; let go; a stray dog to send them at; second hand | 74 % |
| 5 | The Movement hand | A fixed hand of scurry, burrow and leap; a dog that leaps where it marks: dodge it, then bite it | 74 % |
| 6 | The farmstead | Folk flee a swarm; Rage (Q); take the farm; third hand | 74 % |
| 7 | The Gatewarden | The gate; he leans on his halberd after his blows, then Surge; into the Town | 100 % |

- **Fixed hands**: after the hen swift, heart and long_teeth; after Surge litters, maturing and hardy; after the farmstead reach, gnaw and wave. The first hand carries the note that a Blight level deals a hand and the Perk is kept for the whole Run.
- **Bones**: each lesson's Bones go to the wallet when it is done, once (`Run.night_paid`), and never once the night is done (`Run.first_night_done`). The Drunkard's purse is 160 and the Gatewarden's 100.
- **Death**: after 1.8 s the dead Lead Rat goes down to the Nest (`Run.night_return`). Leaving the Nest by Play or Back returns it to the start of that lesson, with what it had there.
- **The Nest's lesson**: on its first visit the Nest says what Bones do, points at the cheapest chamber, and says either "Dig this one out" or where Bones come from (`nest.gd` `_teach`; `Run.nest_taught`).
- **The way in**: a first Play goes Telling, then the night, then the Shire (`title.gd`, `story.gd`). The pause menu's third entry reads "Skip the night" during the night: the night is marked done and the Lead Rat goes to the Shire.
- **The Shire's tree** (`shire_scroll.gd` `_night_tree`): a small dead tree east of the start, with an empty rope and three crows. Its plate reads "The First Night / the road to the gate". Surging at it begins the night again from lesson 0, and the night's end or its Skip brings the Lead Rat back in front of it.
- **The Drunkard** (`drunkard.gd`) sleeps against a cart with a jug. He breathes, twitches when bitten, and never wakes.

### The Gatewarden and the gate's yard

- **The Gatewarden** (`gatewarden.gd`, figure `bosses/gatewarden_meshes.gd`, scene `scenes/modes/endless/first_night/gatewarden.tscn`) is a man with a halberd and a lantern. His Infection must reach 100 %.
  - Phase 1 rounds mix a chop (a 6.2 m line marked on the ground before it falls) and a sweep (a 4.9 m arc marked before it). After his round he is spent for 2.5 s; while guarded his Infection gains at most 0.7 a tick, and while spent up to 9.
  - From 50 % he adds the lantern dash (a 2.6 m ring that burns 8 s, hissing out in the rain), a delayed chop that holds its windup, and a lunging 9 m thrust.
  - Three landed blows kill the Lead Rat, whatever its Perks.
- **The gate's yard** (`gate_yard.gd`): the Town's wall with merlons, quoins and lens-shaped courses, two towers with arrow slits, an arch with voussoirs, roofs and a spire behind the wall. The gate has two plank leaves that swing open when he dies. Rain falls in the yard from the moment he comes until the gate opens: slanted ink strokes around the Lead Rat. Where one stroke in three meets the stones it splashes in three drawings at 12 a second: the impact, a crown of four or five tapering blades fanned up and out (longest on the west, the way the rain slants) with the ring on the stones as a dash either side, then the crown thrown off as drops, then nothing. The splashes are cut in black, at 2 m across: bone at their size got no rim from the page and vanished on the paper. Stills: `gate_yard/splashes.jpg`, `gate_yard/splash_close.jpg`.

### Second pass (firstnight2, the user's asks of 2026-12-11)

- **The night prints cool, like the rest of the game.** The warm page over the whole night was never meant: it is gone, and the night prints in the game's own lantern inks. Only the Gatewarden's lantern lights the page warm round it, 6.5 m across, through the page shader's local light (`warm_at`, inks `warm_cream` and `warm_fourth`, set by `first_night.gd` `_lamp_inks()`). The light follows the lantern each frame and goes out when he is beaten or away.
- **Rain, more minimal.** 230 strokes, each a black hair 0.034 m wide that tapers, in three lengths. The splashes are four drawings: the struck ring and its dimple; the crown rising with beads on its blades; the crown at full height letting the beads go; the beads fallen and the ring spread (`gate_yard.gd` `_make_splashes`).
- **The Gatewarden's animation** (`gatewarden_meshes.gd`): every move has a gather, a held wind-up, a hit on one drawing, an overshoot and two returns at 12 a second. New poses: guard2 (he breathes while he walks), cock and smite (the chop), tug and free (the halberd wrenched out of the stones), wind, sweeping and unwind (the sweep), coil and lunge2 (the thrust), recoil, hoist2 (the lantern), rise1, roar2, crouch, leap, drop, plunged and rise0. Spent breathes in a cycle.
- **The Watch** (`gatewarden.gd`): once, scripted, after his first roar, and again whenever the Swarm is down to 2 Adults or fewer (at most once every 30 s), he crouches, leaps over the wall and is gone. While he is away two cats come in at the gate and, 1.6 s after them, one guard of the Watch who charges the Lead Rat; the guard is not plated, so the Swarm can take him. Each one the Swarm kills breeds 3 Pups, and Pups mature in 3 s while he is away, so the phase is the one where the Swarm grows back. When all of them are dead (after at least 3 s; he comes anyway after 45), he drops on the Lead Rat: a 3 m ring follows it for half the fall and then holds; where he lands, everything in the ring is struck as by his blows. He kneels with the halberd lodged in the ground for 1.6 s, open, then fights on. The lines are "He calls the Watch. Each you kill breeds" and "He leans on his halberd after his blows. Then, Surge".
- **The Mauled** (`mauled.gd`): just before the gate, a Lantern Watchman lies torn open by a beast in the middle of the road: a pool of blood with fans of splashes, two sets of four claw gouges in the road, a dragged smear with paw prints, a severed arm, guts, his broken pike stuck in the road, his lantern stove in and a rag. He holds a page that nods; walking over it takes it, and a hand of one card deals the Perk Rend ("From the dead": the dead can hold a Perk, and it is yours for the whole Run). The lesson line is "Something tore him open. He holds a page: walk over it". The blood prints red because a cut's red triangles are lifted onto an unshaded surface of their own (`Mauled.inked()`), as the Crowd's blood stains are: the world's ink material drops colour in lantern's night.
- **The road's dead** (`road_dead.gd`): along the road to the gate, on the verges inside the hedges or out in the fields, drawn 1.4 times life where they are tall: three gibbets with a rotted man in a cage, a row of stakes with heads, shrouded bodies laid out by the road, graves with crosses and one open pit, a breaking wheel with a body on it, the dead cart, bones, and a head on a pike either side of the gate. Crows perch on them.
- **The Shire, more alive** (`shire_scroll.gd`, `shire.gd`): every landmark and pine clump throws a shadow east on the paper, cut as a family of ink strokes that are thick and close at its foot and thin out away from it; a landmark's shadow is in its print, so it comes and goes with it. Seven sheep graze in the meadows (head down, now and then up). Three men with sacks and staffs walk stretches of the roads to and fro, and three more crows wheel over the open land.

## Tuned values (the plan's **defaults**)

Growth is 35 % → 55 % (after the hen) → 74 % (after the Drunkard) → 100 % (at the gate), as the plan has it. Mature time while the Drunkard is eaten is 4 s, against the Colony's 15. Each of the Drunkard's 4 meals births 2 Pups. The Surge radius (6 m) and the pointer's Lead Rat radius (2.5 m) are unchanged. The Gatewarden's spent time (2.5 s), fire time (8 s) and half-Infection second phase are the plan's.

## Checks run on this commit (2026-12-11, Godot 4.6.3, seed 43)

| Run | Result |
|---|---|
| `--first-night=0 --first-night-check` headless: every lesson played, hands taken, the gate fought and opened, Bones paid once (4 for Scraps, 160 the Drunkard's purse, 110 at the gate) | PASS, 49 checks, about 23 s |
| `--first-night=3 --first-night-check=death`: the pause menu's Skip entry, death to the Nest, the Nest's lesson, back to lesson 3 | PASS, 12 checks, 9 s |
| `--first-night=7 --first-night-check` rendered with `--first-night-film`: road, wall, fight moves, open gate | PASS, 14 checks |
| `--shire-check`: includes biting the tree, the night beginning, Skip, back at the tree | PASS |
| `--shire-film=start,plate` rendered | PASS |
| `--boss-gallery=gatewarden` rendered | PASS |
| `--surge-check` | PASS, 4 checks |
| `--endless-check` (the whole Endless flow) | PASS, 295 checks, 35 s |
| Quick suite | PASS |

Run again after the second pass (2026-12-11, firstnight2, seed 43): the whole night `--first-night=0` PASS, 56 checks (the Mauled's page and Perk, the Watch and the drop among them); death at lesson 3 PASS, 12 checks; the gate rendered with the film PASS, 21 checks; `--endless-check` PASS, 295 checks; `--surge-check` PASS, 4 checks; `--shire-check --shire-reached=pits --shire-reveal` PASS; `--shire-film=land,alive,start,prints` rendered PASS; `--boss-gallery=gatewarden` rendered PASS; quick suite PASS, 138 checks; import PASS. Headless, the gate's check saw him go away at half Infection and the Adults climb from 11 to 24 while he was gone, and when the Swarm was down to one Adult he went again and it grew back to 9. Stills of the second pass are in docs/work/first_night/second_pass/.

The Gatewarden's ink shares, counted the same way beside the loved Executioner in the same view: black 44 against 41, bone 1 against 1, grey 51 against 53, red 0.2 against 0.3, teal 3.9 against 4.4. The count is inflated by the hatching and is good only for the comparison.

Stills are in docs/work/first_night/: `gatewarden/` (engine and executioner at 13 and 34 m), `gate_yard/` (road, wall, rain, the lantern's fire, the open gate), `nest_lesson.jpg`, `shire_tree.jpg`, `shire_tree_plate.jpg`.

## Limits and open points

- **Not played by hand.** Every lesson was driven by the check through the real controls (the Lead Rat's movement, Surge at a point, the picker), not by a person's pad or mouse. Feel and difficulty, above all the Gatewarden's "simple but hard", wait on the user's playtest.
- **Superseded: the night no longer prints warm** (see the second pass). What follows is how the first pass did it, kept for the model. The game's final palette pass (`scripts/style/palette.gd`) prints the page's paper and greys in colder inks, so the night set no inks of its own and sampled blue at first (paper 209, 215, 219). It now prints its page in its own inks (`first_night.gd` `PAPER`, `FOURTH`, `SHADE`, `BLACK`), fitted against that pass with a model of it (`docs/work/first_night/palette_model.py`, checked against the approved lantern film, where it predicts 215, 221, 225 for a measured 214, 219, 223). The page shader's middle step of lantern's night, hard-coded until now, is the uniform `pal_shade`, with its old value as the default. Measured in the gate films through the default palette: paper 226, 216, 201; light grey 170, 161, 150; fourth 94, 89, 83; dark 17-25, 13-22, 10-19; all red over green over blue. The model gives the player's own colder saved palette (bone 191, 206, 224) paper 193, 190, 186 and still never blue. The Town's Rounds after the night are unchanged: they print as the game's palette does.
- `--endless-check` had been failing on horde since the Shire was merged: it still expected the Results' Continue and the Nest's Play to open the Nest and a Run. It now expects the Shire after each, then goes down to the Nest and starts the Run from there.
- The death check covers lesson 3. Other lessons go through the same checkpoint code.
- Most runs count one warning, "ObjectDB instances leaked at exit". Endless runs of 2026-12-09, before this work, show the same; it was not investigated.

## Art needed

None: everything the plan listed was drawn (reticle and ring, the Drunkard, the Gatewarden, the gate's yard and gate, the rain and its splashes on the stones, the Shire's tree). The second pass drew the Gatewarden's new poses, the Mauled and his page, the road's dead, and the Shire's shadows, sheep and walkers. The Watch's cats and guard are the game's own figures.
