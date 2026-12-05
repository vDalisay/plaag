# Beasts: the Siege Cow, the town dog and the carcasses

The beasts lane (Opus), on branch `beasts` cut from horde at 4126ba0. It answers three playtest notes:

- "Improve the cow model."
- "Improve the dog model, looks really weird."
- "Should be able to gorge on all animals too."

Horde already let the rats gorge every animal. What it lacked was a drawing of each animal dead: a carcass was the live pose 0 tipped over. This lane cuts those carcasses, the cow and the dog. Nothing in play changes.

The films are in `films/`. A `before_` and an `after_` frame of the same name show the same scene. The film is `--beasts-film`, described under "Films" below.

## What was wrong with the dog

Compare `films/before_1080_dogs_side.jpg`, `before_1080_lineup_close_large.jpg` and `before_1080_fight_spring_1.jpg` with their `after_` frames.

- **It printed grey.** It was cut in the second black (FUR) with lit tones. Beside the black rats and the black cat it read as a grey lump, not a black beast.
- **It had three outlines.** An ink rim, a bone hull and the teal enemy edge all ran round it, of even width and doubled at every part. That is the sticker outline the woodcut skill forbids.
- **It read as a table or a pig.** The body was one straight tube on four square posts with box feet. There was no chest, no tuck at the loin and no line of action.
- **The head was blunt.** It was a box with red gem eyes and tiny ears. It had no jaw, so it could not open its mouth even when it sprang.
- **The ribs were a radiator grille.** They were even bone boxes across the side, with spine boxes floating above the back. The tail was a stick.
- **Its poses barely differed.** Stand, run and spring changed only the stride a little. The STARTLE crouch, the tell before it springs, did not read at all.

## The new drawings

### The town dog: `dog_meshes.gd`, cut with the knife (`bosses/knife.gd`)

The dog is a lean black cur, about 1.9 m from nose to rump at size 1, the same length as the old one. It is drawn at Prey size 0.92.

- **Body.** One black mass, deep at the brisket and tucked up under the loin, with the back sloping off to the rump.
- **What shows of a starved dog, in bone.** A family of rib slivers that taper to nothing, the shoulder blade, the hip bone and a haunch line. The belly is ragged black.
- **Hackles.** A ridge of black tufts along the spine. They lie flat at rest and stand in the crouch and the leap.
- **Head, drawn 1.25 times life so it reads from the roofs.**
  - A wedge skull that runs down a long muzzle.
  - A separate lower jaw that hangs open by pose and is red inside.
  - Top fangs that show over the lip even when the mouth is shut. With the jaw open, the lower fangs and a few side teeth show too.
  - Two bone slits for eyes, which are shut when it is dead, and a light cut down the bridge of the muzzle.
- **Ears.** Tall pricked triangles, laid back when it means it. The left ear is torn.
- **Legs and tail.** The legs are thin with a real hock, and the paws are black. The tail is tucked down and under, curling forward between the hocks, with a few loose hairs.
- **Inks.** A black coat with a bone rim, bone teeth and flat cuts. Red appears only in the mouth and the dead dog's tongue.

It has six drawings, in `Dogs.ORDER`:

| # | Drawing | Used when |
|---|---|---|
| 0 | `stand` | standing still |
| 1, 2 | `bound0`, `bound1` | moving. A gallop in two drawings, gathered then stretched out flat, swapped on the walk phase |
| 3 | `crouch` | STARTLE, the tell. Down on its elbows, rump up, ears flat, hackles up, lips off the teeth |
| 4 | `leap` | SPRING. Off the hind feet, forelegs up, jaws as wide as they go |
| 5 | `dead` | the carcass. Drawn about its middle on stiff legs, tongue out of the side of the mouth. The Prey roll it onto its side (PI/2) |

prey.gd now chooses these from the dog's state (STARTLE, SPRING, moving, still) instead of the old stride poses.

### The Siege Cow: `cow_meshes.gd`, cut with the knife

She is a dead milch cow. cows.gd still draws her at 1.9, over the same crater and footprint.

- **Barrel.** A sagging barrel slung between hip bones and shoulders that stand up out of the hide. The belly is left bone so she reads on her back.
- **Patches.** Seven large ragged black blots with torn tongues, laid over the bone. A sliver of bone is cut back into the big ones. Her ribs and the shadow under the barrel are cut in black.
- **Head.** Heavy, with grey horns, a bone nose and her tongue out, red.
- **Udder.** A linen bag with four teats lying back along her belly.
- **Tail and legs.** A rope of a tail with a black switch. The legs are stiff, with black hooves in a bone line.
- **Inks.** The hide is bone and black inside an ink line and a bone hull, the pale-body rule. The hooves and switch are black in a bone line, and the cuts are flat.

She has two drawings, in the street pools `cow_fall` and `cow_lying`, which replace the single `cow` pool:

- **`fall`.** Thrown with her legs every way. cows.gd turns her end over end about the middle of her body. The drawing is centred on her barrel, not on her feet, so her flight is drawn 1.3 m higher to keep her hooves out of the street.
- **`lying`.** On her back in the crater, all four legs stiff in the air and splayed, her head laid back with the tongue out. Before, the standing mesh was flipped over and lifted 2.6 m.

The timing, the bounce and the landing in cows.gd are unchanged. `_draw` now asks a new `pose()` for the drawing and where it goes, and places it. The film reads `pose()` too.

### The carcasses: `carcass_meshes.gd`, plus the knife-cut dog and the cat

Each carcass is a drawing of its own, wired in prey.gd's carcass loop through `Figures.DEAD[kind]`. The entry gives the drawing, the height of its middle off the street at size 1, and how far it is rolled. These carcasses replace the tipped pose 0.

- A carcass that is still flying (thrown by a blast) turns at 12 drawings a second.
- A carcass that has landed lies still at its rest height.
- Rats still leave no carcass.

The pig, the chick and the birds are cut standing in the blocks of the live drawings (`Shrouds.Block`, `Birds`), stiff, and then laid over by `_lay`. Whatever hangs from them (a head, a wing, the sickles, a tongue) is placed where it falls on the street by `_fall`.

| Kind | Carcass | Rest |
|---|---|---|
| pig | Rolled on its flank. Four trotters stiff in the air with bone clefts, slit eyes, slack ears, a red mouth with the tongue out along the street, ragged black blots, bristles, a straight tail | 0.58 |
| chick | Crumpled on its side. A fluff ball with the beak a little open (red), a slit eye, wing stubs, stiff legs with clenched claws | 0.24 |
| pigeon | Flat on its back. One wing splayed half open on the street, the neck limp and the head lolled to the other side, an open beak, red feet curled up | 0.21 |
| hen | Spilled on its side. One ruffled wing thrown out, the head lolled, the beak agape (red), the comb drooping, the legs kicked stiff | 0.29 |
| rooster | The hen's drawing in black. Its sickles splay over the street, its ruff stands, its comb hangs limp, and it has spurs | 0.29 |
| dog | `Dogs.DEAD`, rolled onto its side | 0.17 |
| cat | `CAT_DEAD` from horde's cat lane, unchanged | 0.16 |

The live pig's gem-faceted patches were replaced with the same ragged blots as its carcass, so that the live and dead pig match. Nothing else on the live pig changed.

## The hounds: no fix

I filmed both kinds of hound: `after_1080_hounds_14.jpg` and `after_1080_hounds_close.jpg`.

- **The Rat-catcher's hound** is a pale, spotted, boxy terrier with a collar. It is plainer than the new stray, but it reads as a dog and as his.
- **The Houndmaster's leashed hounds** are black masses with a bone rim. The dogs he looses are town dogs (Prey `dog` with the `kennel` meta), so they now become the new black stray. The two read as one family.

Neither reads as "really weird", so I left both as they were, as the brief allows.

## Costs, before against after

Each kind and pose is one MultiMesh, so a pose on screen costs one draw call per pass, plus a shadow pass. The figures come from `BEASTS_COST` in the film, a rendered run (figures are only built when not headless).

| | Before | After |
|---|---|---|
| dog | 4 poses, 1608 verts, 8 passes | 6 poses, 4245–4377 verts, 11 passes (coat, teeth, cuts, enemy edge) |
| cow | 1 mesh, 1686 verts, 4 passes, 14 slots | 2 meshes (`cow_fall`, `cow_lying`), 9561 verts each, 6 passes, 14 slots each |
| pig | 3 poses, 1398 verts | 4 poses. Live 1443 verts, carcass 1515. 4 passes |
| chick | 3 poses, 390 verts | 4 poses. Carcass 630 verts |
| pigeon | 10 poses, 774–942 verts | 11 poses. Carcass 870 verts |
| hen | 7 poses, about 1074 verts | 8 poses. Carcass 1113 verts |
| rooster | 7 poses, about 1389 verts, 5 slots | 8 poses. Carcass 1425 verts. 10 slots |
| cat | 23 poses, 3774–4311 verts | unchanged |

- **Draw calls.** A carcass now adds one pose batch per kind lying dead, at 4 passes for the block kinds and 11 for the dog.
- **The cow is the heaviest change.** She is about 5.7 times the vertices with two more passes. There are at most 14 cows (`CAP`), and only the drawings in use are drawn. In the films the frame stayed whole.

## Decisions

- **Explicit rest heights.** The rest height of each carcass is written into `DEAD`, not taken from its lowest vertex. Taken from the vertex, the cat would float (0.29 against 0.16), because its stiff legs reach below its body.
- **The dog and cat are rolled; the others are cut lying.** The dog and the cat carcass are cut standing about their middle and rolled PI/2 by the Prey. The block kinds are cut already lying, which keeps them cheap and lets their wings, heads and sickles land on the street.
- **Rooster slots 5 → 10.** Up to 18 carcasses are kept. Roosters now have a dead pose of their own, and five was too few to draw a coop's worth of them along with the living birds. Other kinds already had room.
- **The enemy edge stays on the dead.** The teal enemy edge (Enemy edge lane, 5225f8d) still goes round the dead dog and cat, because it is applied per kind. Whether the dead should lose it is a call for that lane or for the user.
- **The cow stays pale.** She is mostly bone with black patches, not a 60–80 % black mass. A black-and-white cow is what the user asked for, and the pale-body rule (ink rim and bone hull) is followed.

## Weak spots

- **The cow's near foreleg.** In `cow_lying`, the near foreleg points almost at the camera, so its hoof sole shows as a dark hexagon on the belly. You can see it in `after_1080_cow_lying_13.jpg`.
- **The udder.** At the 13 m view the udder reads as a grey lump between the hind legs, not clearly as an udder.
- **The cow's cost.** 9561 verts and 6 passes per cow. Fourteen cows lying at once is about 134k verts.
- **The chick carcass is tiny.** At late views it is a bone dot.
- **The bird carcasses are block-style.** They are cut in the older block style of the live birds, not with the knife. They match their living drawings but are flatter than the dog and the cat.
- **The live pig.** Apart from its blots, the live pig is untouched: a pale box on short posts. It was not in the brief.
- **The dog's gallop.** It is only two drawings. At 12 drawings a second it reads as a lope, not a sprint.

## Art still to draw (optional)

- **A gnawed stage for each carcass.** Bone showing through and the belly opened, swapped in as meals run out. It is not cut. Poses: one per kind, the same as its `dead`. Sizes as the Prey.
- **The cow's near foreleg in `cow_lying`.** Turn it off the camera axis, about 30° toward her tail.

## Files touched

- `scripts/modes/endless/dog_meshes.gd` (new): the stray, 6 drawings.
- `scripts/modes/endless/cow_meshes.gd` (new): the Siege Cow, 2 drawings.
- `scripts/modes/endless/carcass_meshes.gd` (new): the pig, chick, pigeon, hen and rooster carcasses.
- `scripts/modes/endless/beasts_film.gd` (new): the film.
- `scripts/modes/endless/prey_figures.gd`: POSES, SLOTS, DEAD, the dog built from `Dogs`, the carcass poses, the live pig's blots, and the old `cow()` removed.
- `scripts/modes/endless/prey.gd`: the dog's drawing chosen by state; the carcass loop uses `DEAD`.
- `scripts/modes/endless/cows.gd`: the `cow_fall` and `cow_lying` drawings and `pose()`.
- `scripts/modes/endless/street_figures.gd`: the `cow_fall` and `cow_lying` pools.
- `scripts/modes/endless/probe.gd`: the `--beasts-film` hook.

## Films

Run the film with:

```
run_tests.ps1 -Check endless -Rendered [-Resolution 3440x1440] -TimeoutSeconds 500 -LockWaitSeconds 600 -Arguments @('--endless-probe','--beasts-film','--seed=43')
```

The scenes are:

- `costs`: the cost lines.
- `lineup`: every kind alive, and a row of them dead, at 14 m, at 34 m and close.
- `dogs`: every dog drawing from the side, going away and coming toward the camera.
- `hounds`: the Rat-catcher's hound, the Houndmaster and his hounds beside the stray.
- `fight`: a dog stalks, crouches and springs at the Lead Rat.
- `cow`: thrown, landing and lying, then gorged by the swarm.
- `dead`: every kind killed at once, tumbling, bouncing, lying and gorged.

The final runs ended `BEASTS_FILM ok=true shots=41`, at 1920x1080 and at 3440x1440. Every frame of both was viewed.

## Checks

- `--endless-check --seed=43` headless: PASS, ENDLESS_FLOW checks=45 failed=0.
- `--endless-check --seed=57` headless: PASS, ENDLESS_FLOW checks=45 failed=0.
- `--endless-check --foundations-check --seed=43`: PASS, ENDLESS_FOUNDATIONS checks=15 failed=0.
- Quick suite (`run_tests.ps1`): PASS, run_checks.
- `--beasts-film`, rendered on the hidden desktop at 1920x1080 and 3440x1440: PASS.
