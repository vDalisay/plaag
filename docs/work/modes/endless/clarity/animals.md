---
type: handoff
title: Hunting in the first few streets
description: Animal shapes, locked attack marks and isolated Town captures on 12 December 2026.
---

# Hunting in the first few streets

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

Pigeons, chicks and pigs remain prey. A hen with no chicks flees. The new warning for a rival still threatens only the Lead Rat. Animals that break off or die cancel their warnings.

## Captures and checks

The isolated Windows Town film `367a04e0` ran at 1920 × 1080 on seed 43. The yard used three angles at a view height of 8.6 metres. The attacks used a 7.6 metre view. Each warning contained the standing Lead Rat, excluded a lateral sidestep and retired after the strike. All five sidesteps cost zero health. Staying at the target cost exactly the amount in the table.

In an earlier stationary replay (`6c16f248`) the hen died just before it struck. At 1.23 metres its Infection reached 100 in one tick. For the isolated damage comparison, a temporary scene driver removed starting followers, disabled automatic Lead Rat bites and held the contact pounce on cooldown. It restored health between trials and left the Lead Rat vulnerable. The driver was removed. Normal play retains all three ways to interrupt attacks.

First Night `59ed8265` passed 61 checks with the revised attack logic during development. The first silhouette film `b2c26a01` showed that the tall sickles of the rooster touched its neighbour, so the feather tips now fall closer to its body. The standing models in that film ranged from 163 triangles for a chick to 1,583 for a dog. The black coat and the pale cuts on animals lose contrast at the edge of the light. The silhouettes and attack marks carry recognition there. These checks cover visuals and combat. Frame rate was outside their scope.
