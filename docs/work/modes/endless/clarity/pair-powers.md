# Combination combat and signatures, 13 December 2026

The [roster](../../../../plan/04-abomination-roster.md) fixes the order of the eleven Sources. Each of the 55 pairs remembers its own marks, counts or targets while both Sources are active. A dormant pair loses its setup and queued hits. Movement is sampled every 0.1 s. Bites, deaths, births, meals, crow dives, ripe sore bursts and Surge transitions use the corresponding game events.

The ordinary street weapon budget resolves at most four pending combination strokes per frame, with 32 waiting at once. Secondary hits cannot directly arm another combination. The five visible diving birds share the existing Murder drawings. Open Wide moves the original meal, the Crowd's visible body and its two climbable halves together. Its pool generation check prevents retrieving a different corpse from a reused slot.

## Implementation choices

- The clock combinations use a 0.72 s beat. A sharp turn during a held Surge changes the aim by at least 63 degrees. A long straight hold takes between 0.45 and 0.8 s depending on the perk.
- Protecting a Pup gives it one extra wound for 1.2 s, refreshed in Cradle Wheel until release. Reed Cradle anticipates the first imminent marked hazard. It cannot anticipate unmarked contact damage. Foster Teeth takes the Surge turning point while a Pup is present, because the Colony keeps Pups by the Lead.
- Living Tide can draw three ranks. The Press adds a following rank until the third, then enlarges both followers. Only the player's owned signature enables its extra benefit.

## What ran

All runs used the isolated, serialized Godot 4.6.3 runner. Town seed 17 loaded a protected Lead Rat with the eleven signatures and all 55 pairs through the normal development grants. A temporary scene driver isolated one pair at a time and supplied event sequences to its handlers with real Crowd members, a corpse, a DangerZone and the native Colony. The first headless pass (`52b24638`) verified all 55 triggers. The rendered passes (`379b9610`, then `01c28e3a` after shelter and sore adjustments) used fixed frames at 1920 × 1080.

The final rendered run recorded **55 of 55**, including **48 of 48** direct attacks hitting a Crowd member deliberately placed at the end of the prepared attack. Seven checks observed a different result, such as a sown sore, changed maturity, shelter or a returned meal. The driver was removed. These checks cover controlled triggers and their immediate results. They do not measure how readily a player can line up each combination. A further Town run with all pairs and Maw King (`6aac58ff`) ran 12 seconds without that driver, logged 18 secondary hits and dropped no ordinary weapon jobs.

The ten transformations below were exercised individually with `--endless-probe --god --fixed-kit --seed=17 --limit=12 --rats=12,6 --surge-at=4 --perf-crowd=36 --preview-build=<form>`. Every sample reached the intended transformation, held its signature and logged street weapon hits. The runs used the new four-grant sample and do not isolate the damage of each individual bonus or establish balance. The crowd threshold was for timing only. Great Crow was exercised separately.

| Form | Run | Signature addition |
|---|---|---|
| Rat Wheel | `d49a865c` | Counter-rotating outer tooth |
| Great Bubo | `b1c2690a` | Bud behind a ripe burst |
| Maw King | `f8e85ce3`, `6aac58ff` | Extra landing shock ahead |
| Living Tide | `de6701d5` | Small following rank |
| Drowned God | `6059e6dc` | Return stroke on the third drawing after landing |
| Bell Foundry | `7e962a16` | Clapper grave held until the next toll |
| Black Mother | `1cff588b` | Guardian by the youngest Pup |
| Hellmouth | `7ba2b12a` | Last escaping Pup turns across the mouth |
| Ossuary Clock | `38f6f13d` | Store one missed midnight blow for Surge |
| Plague Ship | `2a2ff79c` | Anchor draws stragglers from the wake to the prow |
