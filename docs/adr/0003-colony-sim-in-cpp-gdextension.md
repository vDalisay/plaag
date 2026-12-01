---
status: accepted
---

# The Colony sim lives in a C++ GDExtension

On 2026-12-01 we moved the whole Colony simulation (rat storage, Follow and
Surge movement, Bites, Feeding, Hide and Raid, and packing the rat MultiMeshes)
out of GDScript into a C++ GDExtension built against godot-cpp. The Follow was
being rebuilt as a trail-and-flocking stream with real neighbour spacing, and
the rat cap raised to about 6,000. A single-threaded GDScript loop could not
afford that, while a compute shader would have left gameplay a frame behind the
rats. The game still runs on the stock Godot 4.6 executable, which loads the
extension like any built-in class.

## Consequences

- **The seam is data in, events out.** Each frame the Colony hands the sim plain
  data: the Lead Rat, the Follow and Surge settings, and snapshots of townsfolk,
  doors and corpses. The sim returns events (bites, deaths, births, maturings,
  meals) that GDScript applies. The sim never touches game nodes except its own
  rat MultiMeshes, so what a Bite *does* stays editable in GDScript.
- **Rats have stable ids.** Outside code (perks, tests) looks rats up by id,
  never by array index.
- **Windows x64 only for now.** The built debug and release DLLs are kept in the
  project, so it opens without a compiler. Changing the sim's rules needs a
  rebuild with `native/build.ps1`.
- **There is no GDScript fallback.** The old `swarm_sim.gd` was deleted after the
  C++ port was checked against it, so there is only one sim to keep correct.

## Considered options

- **Optimise the GDScript.** Rejected: it was already a flat PackedArray loop
  that updated half the rats each frame above 400.
- **A compute shader.** Rejected: Bites, Feeding and Surge targets read rat
  positions on the CPU, so they would read back a frame late.
- **Port only the movement step.** Rejected in favour of the whole sim, for
  speed and one clear seam.
