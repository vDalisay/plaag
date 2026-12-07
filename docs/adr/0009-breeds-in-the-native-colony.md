---
status: accepted
---

# Breeds live in the native Colony

On 2026-12-07 every rat in the Colony sim got a **Breed**: plain, Bloater,
Plague-bearer, Sewer Brute or Runner (GLOSSARY: Breed). A Breed is brought in by
the Perk of the same name. Each stack of that Perk takes 15% of births, up to
seven stacks. Several Breeds share births in proportion, and plain rats keep only
what is left. A Breed changes how a rat runs, how many blows it takes, how hard
it Bites and how big it is drawn, and it gives the rat one thing it does in the
street. The sim owns the numbers and the movement, and GDScript owns what a Bite
or a death does, as ADR 0003's seam has it.

## Storage and memory

- **One byte a rat.** `Rats::breed` (`uint8_t`, `Breed` enum, PLAIN = 0) sits
  beside the other struct-of-arrays fields. It is grown in `Rats::grow` and moved
  in `Rats::copy` on swap-remove like every other field. A Runner's dart timer
  `Rats::dart_t` (`float`: above 0 darting, below 0 resting, 0 ready) is kept for
  every rat, so the arrays stay parallel. With 1,400 rats this adds about 7 KB.
- **The numbers are per Breed, not per rat.** `Params::breed[BREEDS]` holds a
  `BreedStats` for each Breed: run speed, blows taken, drawn size, room in the
  crowd and dart reach, all as multiples of the plain Adult (a dart reach of 0
  means no dart). `full_health(i)` and `scale_of(i)` read them for any rat. Each
  step builds one `MoveFrame` per Breed, so the per-rat move loop reads a frame
  rather than multiplying.
- **Counts stay current.** `breed_count[]` (Pups with them) and `breed_adults[]`
  are kept on birth, death, Maturing and `set_rat_breed`. The dart pass is
  skipped when no Adult of a Breed with a dart is living.

## How a birth picks a Breed

`ColonySim.add_rat(pup, position, breed = -1)` rolls a Breed when none is given.
GDScript (`breeds.gd`) turns the Perks' stacks into shares and sends them with
`configure({"breed_shares": PackedFloat32Array(5)})`. The sim stores them as
cumulative bounds, and the last Breed with a share closes at exactly 1. With no
Breed held the roll returns PLAIN **without drawing from `core.rng`**, so a Run
without Breeds plays out exactly as it did before. A Pup carries its Breed from
birth, is drawn and hurt as a Pup, and takes its Breed's health when it Matures.
Overflow births that feed the giants never reach the sim and are not rolled.

## What GDScript reads

- `rat_breed(id)`, `set_rat_breed(id, breed)` (keeps health in proportion),
  `breed_counts(adults_only)` (PackedInt32Array, PLAIN first), `darts()`, and
  `breed` and `dart` in `rat_info(id)`.
- Events gain `bite_breed` and `death_breed` (PackedByteArray, parallel to
  `bite_folk` and `deaths`). The Colony scales each street Bite by its Breed
  (`Colony.breed_bite`), because the Bite's Infection is applied in GDScript. It
  emits `breed_bit(breed, person, at, dir)` and `breed_died(breed, at)` for every
  Breed but plain, and `breeds.gd` turns those into bursts, clouds, knock-downs
  and drags, each on a budget a second.
- The numbers are sent once with `configure` keys `breed_speed`, `breed_health`,
  `breed_size`, `breed_space` and `breed_dart` (PackedFloat32Array of 5).

## Drawing

The sim packs six MultiMesh batches: plain Adults, Pups, then one for each
Breed's Adults. Each grows by doubling as needed, from 64. `set_breed_multimeshes`
hands over the four Breed batches. Only when all four are set (`breeds_apart`)
are Breed Adults packed apart. Otherwise, as in a headless run, they pack into
the plain batch, so a missing look never hides a rat. Each Breed's cut is baked
the first time it is born (`colony.gd dress_breed`), while the picker holds the
page.

## Considered options

- **A sim or rat arrays of their own for each Breed.** Rejected. Every system
  (Follow, Surge, Bites, Feeding, Hide, Raid, packing) walks one `Rats`, and a
  second set would mean doing all of them twice.
- **Breed kept in GDScript by rat id.** Rejected. Speed, health, size and the
  dart are read inside the step for every rat each frame, so a lookup across the
  seam would cost what ADR 0003 moved the sim to save.
- **Breed packed into the coat seed.** Rejected. The seed picks a rat's cut
  family and marks in the shader. A Breed needs its own mesh, and so its own
  batch.
- **Breed on Pups' looks too.** Deferred. Pups are drawn plain until they
  Mature, so the Pup batch stays one mesh.

## Consequences

- The Evolutions of the four Breeds (docs/plan/contrast-and-pressure.md step 6)
  hang on `breeds.gd`. Its numbers are constants, its signals are the Colony's,
  and its stacks come from `effects.amount("breed_*")`.
- A fifth Breed needs a new enum value and a batch. `BREEDS` and the GDScript
  arrays grow together.
- Changing a Breed's numbers needs no rebuild. Changing what the sim does with
  them does.
