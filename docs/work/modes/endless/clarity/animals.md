---
type: handoff
title: Hunting in the first few streets
description: Animal shapes, locked attack marks and isolated Town captures on 12 December 2026.
---

# Hunting in the first few streets

[See the latest pigeon, cat and white rival comparison](animals/recut.md) and [the new swine attack](#swine-stampede-12-december). The yard and attack sheet below record the earlier models.

[The yard](animals/yard.jpg) · [Wind-up, strike and recovery](animals/attacks.jpg)

In the yard, look for the shoulder bristles and curled tail on the pig, the hen’s pale wings, dark down on the chick, the rooster’s curved black sickles and the pigeon’s collar. Below, the cat has broken pale bands and a white tail tip. The dog has a torn collar, a folded ear and a much longer jaw. The white rival rat gathers, bites and recovers in its own three drawings. These are the game's pose meshes, staged at their normal sizes with a close camera. The Lead Rat stands between the rows.

The attack sheet shows five real encounters. Read each row left to right. The Lead Rat steps 2.05 metres sideways after the warning appears.

| Row | What gives it away | Where to move | Base damage |
|---|---|---|---|
| Cat | Sinks, rocks back and springs high with both paws out | Leave the small landing circle | 1 |
| Dog | Lifts its muzzle to snarl, drops to its elbows and bounds low | Step beside the narrow fan. It bites straight ahead | 1 |
| Rooster | Raises its wings and leads with its feet | Retreat beyond the wide sweep or get behind the spurs | 0.75 |
| Mother hen | Spreads over her chicks, then rushes forward low | Sidestep the small peck mark | 0.5 |
| Rival rat | Circles, coils and opens its jaws | Leave the marked endpoint before it darts in | 0.75 |

In this earlier film, pigeons, chicks and pigs all fled. The following stampede pass changes the pig. A hen with no chicks flees. The new warning for a rival still threatens only the Lead Rat. Animals that break off or die cancel their warnings.

## Captures and checks

The isolated Windows Town film `367a04e0` ran at 1920 × 1080 on seed 43. The yard used three angles at a view height of 8.6 metres. The attacks used a 7.6 metre view. Each warning contained the standing Lead Rat, excluded a lateral sidestep and retired after the strike. All five sidesteps cost zero health. Staying at the target cost exactly the amount in the table.

In an earlier stationary replay (`6c16f248`) the hen died just before it struck. At 1.23 metres its Infection reached 100 in one tick. For the isolated damage comparison, a temporary scene driver removed starting followers, disabled automatic Lead Rat bites and held the contact pounce on cooldown. It restored health between trials and left the Lead Rat vulnerable. The driver was removed. Normal play retains all three ways to interrupt attacks.

First Night `59ed8265` passed 61 checks with the revised attack logic during development. The first silhouette film `b2c26a01` showed that the tall sickles of the rooster touched its neighbour, so the feather tips now fall closer to its body. The standing models in that film ranged from 163 triangles for a chick to 1,583 for a dog. The black coat and the pale cuts on animals lose contrast at the edge of the light. The silhouettes and attack marks carry recognition there. These checks cover visuals and combat. Frame rate was outside their scope.

## Swine stampede, 12 December

[Watch a hit followed by a sidestep](animals/stampede.mp4). The swine faces the Lead Rat, holds a 1.88 m wide warning for 0.95 s, then rushes straight down the marked strip at 14.5 m/s. A full 9.6 m charge and 2.45 s rest give roughly four seconds between warnings. Get beside it, let it pass, then close in during the rest. In the scripted First Night the warning lasts 1.25 s, the rest 3.2 s, and the Lead Rat takes 0.75 damage on a hit.

A swine now needs 200 raw Infection to fell at base strength, up from about 118. It drops 7.5 Blight, gives two birth credits and leaves seven meals. Eating a whole one takes time.

In Town on seed 43, isolated film `28b0fa11` recorded 1.25 damage for standing still and zero for stepping sideways. The charge shortened to 2.30 m toward a wall. Killing the swine during the warning cleared the strip. Seven meals produced seven followers. A stationary follower in the path lost one health, the one beside it lost none. A first trial froze the followers before the simulation had indexed them. For the repeat they settled for two ticks before being held still. Automatic bites, contact pounces, other spawns and crowd movement were suspended to isolate the attack. The temporary driver was removed. The ordinary street course `ed540f01` also passed with Elastic selected by default.

A second street run, `a7b05f22`, put a moving follower just ahead of the snout and moved it behind the front within a single tick. It lost exactly one health. The stationary hit, sidestep, wall, interruption and meal checks still passed.

In the first full flow check the Gather fixture moved from 5 m to 8.4 m away before the 8 m pull could take effect. Holding the Lead Rat still for this measurement leaves the normal movement and both pickup radii intact in play. The final quick pass `474c905e`, Endless flow `3f88e40a` and First Night `8f14e72b` passed 138, 295 and 61 checks respectively. This pass did not benchmark a late-game Colony.

## Great Crow availability in the same build

Great Crow is one of seven starting forms. Revival now follows Plague Ship. No refund was requested for the removed node. The initial reward rules still apply. In the isolated Town scene `b3ccede7` with the base Arsenal and zero purchased ranks, granting the two Crow abilities and their partners triggered Great Crow. Plague Ship was still locked. This exercise checked eligibility and transformation, not how long it takes to acquire a pair through random hands.

The quick checks `7d9e4258` and complete Endless flow `045c1c1f` passed again. Nest film `cd59a93e` opened a first-visit lesson that moved focus to a suggested purchase. The camera test now represents a returning player. The repeat `e7f2edf8` passed, including focus on Revival, buying while panned, and reopening at the last purchase.
