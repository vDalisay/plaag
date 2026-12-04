---
status: superseded by ADR-0006 and ADR-0007 (the swarm and Surge stay; the Candle loop was removed)
---

# Be My Horde swarm inside Astro Prospector Rounds

On 2026-11-28 the game was stuck between a Vampire Survivors-like and a
Nodebuster-like, and neither felt right. We committed to Be My Horde's swarm feel
inside an Astro Prospector loop. In each Round the swarm is your weapon: you hold
Surge to send it hunting, and every kill grows it. Rounds are timed by a fixed
Candle in a District whose layout repeats while its contents re-roll, and your
progress shows as how far you fill the Outcry until you beat the Exterminator.

## Consequences

The non-obvious parts, so nobody "fixes" them back:

- **Infection no longer climbs on its own for ordinary townsfolk.** Only Bites,
  Miasma and Contagion raise it. A meter that killed about 18 s after one Bite
  made kills feel delayed, and the Be My Horde loop needs a kill to make you
  stronger right away. The slow plague survives as the Contagion unlock.
- **The Lead Rat does not Bite.** At first the swarm is your only weapon, and
  your own attack (Miasma) is bought on the tree. For the same reason, a Round
  starts with a small pack instead of a lone rat.
- **Nothing in a Round adds time to the Candle.** Time per kill and per fallen
  house were cut, along with the timer Mutations, so the tree is the only way
  to a longer Round.
- **The Year advances on the first win in a District, not on the Lead Rat's
  death.** You are expected to fail Rounds until you are strong enough, so
  dying must not make the city harder.

## Considered options

Eleven other directions were brainstormed and rejected:

- 20-minute drafting runs
- one long night per District against a town that hunts you
- a pure incremental with an automation layer
- a persistent city board
- loop-drawing
- an out-and-back hauling loop
- upgrading the field of townsfolk
- the Candle as your health
- larders as the thing you mine
- townsfolk as passive ore
- a night city where the Candle is the light

The designer wanted to feel the swarm, not automation, and wanted the
Astro Prospector loop rather than a new structure.
