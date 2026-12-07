# Lesser gnaws: handover

Lane `gnaws` (Opus), cut from `horde` on 2026-12-07. Decision 11 of
docs/plan/feel-and-telling.md.

## What the big one is made of
Nothing here changes it; it is measured against.
- **The Surge.** While the ward holds a stunned boss, the Surge rings the Colony's own
  Adults round him (native/src/surge.cpp). The first ring sits at 0.85 m with 8 rats, each
  further ring 0.38 m out. Rats join from 7.5 m. `aim_surge` keeps a Surge slot for the
  vulnerable `raid_quarry` boss.
- **The hold.** `ward.gd` `_break_ward()` sets `exhausted = 4.0` and calls `raid_pose(false)`,
  so the boss slumps in his spent drawings for 4 s.
- **The biting.**
  - Each rat's bite lunges with the `bite` effect (at most 14 a frame) and leaves `bitten`
    marks.
  - The boss's figure takes hurt flashes: a red rim, a jolt and a white flash.
  - The Lead Rat's own bites add `lead_bite`, a 0.028 s hitstop and a 0.14 punch.
- **The shrug.** A 0.6 s warning in the enemy ink, then he throws them off, with a 0.06 s
  hitstop and a 0.4 shake, and sears at most 6 % of the Colony.
- **His death.** A 0.34 shake and `ext_beaten`.

On a stunned Executioner the film counts 31-58 rats within 1.9 m. The Gorging mouth is not
part of it: the mouth comes from feeding on a corpse (`on_lead_tore`, `on_corpse_consumed`),
and a boss leaves no corpse.

## What changed
**`scripts/modes/endless/gnaws.gd`** (new). It sits under the Colony as `Gnaws` and is made
on first use by `colony.gnaws()`. It draws Colony rats on a body in the swarm's own cut, using
one MultiMesh that shares SwarmAdults' mesh and a copy of its material. Each rat runs in
from 1.3 m, holds at the tug, then turns and runs off 1.4 m.

| | Journeyman or Elite (LESSER) | Cat, dog, pig, townsperson (LEAST) | Stunned boss |
|---|---|---|---|
| Rats | 16, in two rings | 6 (dog 7, pig 8) | the Surge's own, 31-58 within 1.9 m |
| In, hold, out | 0.16, 0.9, 0.22 s | 0.10, 0.5, 0.16 s | 4 s held, then the shrug |
| Shake | 0.16 | 0.05, at most one for the whole street in 0.35 s | 0.4 at the shrug |
| Blood | two spills of `gore` | one `bite` | the bites, as before |
| At once | 3 piles | 4 piles | |

The rules for when a pile comes:
- **The pile is the rats about the body run in.** The rats wanted are drawn when the Colony
  has at least half as many within 4 m; with fewer near, twice the number near is drawn.
  There is no pile when fewer than 2 rats are near.
- **The street stays calm.** At most 72 rats are drawn at once (36 at the low effects
  level). A pile that would go past that, or past the piles a step keeps at once, is dropped
  (`dropped`, `why_dropped`).
- **A lying body is rung along its flanks**, an ellipse whose long axis follows the body,
  with each rat facing the spine. The outer ring of a lesser pile heads down at the meal.
- **Reduced motion** keeps the piles and the blood and drops every shake.
- **The meal is untouched.** Nothing here touches what a meal gives, the gorge, the shrug or
  Leaps.

**The tug** (`colony_cut.gd` `TUG`, `shaders/ink/colony_cut.gdshaderinc`). Two new drawings
on the Colony rat's spine:
- braced back, forelegs out, head down;
- the wrench, the head thrown to one side.

They are pose numbers in the existing cut, with no new texture: the same black hide, bone
rim, gouges and red eye as every Colony rat. The shader picks them when the instance alpha is
between 0.12 and 0.24, a range the sim never sends. A held rat alternates the two drawings
on its own beat, at 12 a second, and the wrench twists it 0.35 rad and pulls it back
0.12 m.

**The Elite's pile** is drawn 2 m nearer the eye. Endless's camera is orthographic, so the
rats stay on the same spot of the page. Otherwise his cut, which leans up off the street,
hid all but the front few.

**Hooks**:
- `bosses/hunt.gd` `_on_died`: a Journeyman gets the lesser pile in place of the old
  0.34 shake. An Exterminator keeps the shake.
- `elites/stage.gd` `_lie`: as the Elite hits the street (`FALL[1]`), along his body.
- `crowd.gd`: a townsperson gets the least pile in `_rest()` as the body lies, along it.
  Headless, with nothing drawn, it comes at the fall instead, and an Elite gets the lesser
  one there.
- `prey.gd` `_step_carcasses`: when a cat, dog or pig carcass comes to rest with a meal.

**Probe**: `--gnaw-film` (`gnaw_film.gd`). It stages six scenes, each with a fresh Colony
and the Lead Rat held a few metres off: a townsperson, a cat, a Journeyman, an Elite,
twelve townspeople killed at once, and a stunned Executioner. It films each at 0.1 s a frame
and writes sheets, then prints `GNAW_FILM ok=...`.

Re-film with:
`./tests/run_tests.ps1 -Check endless -Rendered -Resolution 3440x1440 -Arguments @('--endless-probe','--gnaw-film','--seed=43')`

**Docs**:
- `docs/guidance/woodcut-animation.md`: a new "Lesser gnaws" row, and the tug added to the
  Colony rats row.
- The plan's lane table.

## Frames to look at first (films/)
1. `gnaw_3440_side_by_side.jpg`: the five meals side by side, 0.1 s a row (columns: boss,
   Journeyman, Elite, townsperson, cat). The boss column is a different scale of thing.
2. `gnaw_3440_lesser_elite_10.jpg`: the shorter pile over a fallen Sexton.
3. `gnaw_3440_lesser_journeyman_14.jpg`: the ring at the tug on a Journeyman, with gore.
4. `gnaw_3440_least_person_09.jpg` and `gnaw_3440_least_cat_07.jpg`: the handful at a tug.
5. `gnaw_3440_busy_07.jpg` and `gnaw_3440_busy_sheet.jpg`: twelve dead at once. Four get a
   pile, eight lie bare, and there is one jolt.
6. `gnaw_3440_boss_24.jpg` and `gnaw_3440_boss_sheet.jpg`: the big one for comparison: the
   ring builds over 4 s, then the shrug's warning, the throw and the white flash.
7. `gnaw_1080_side_by_side.jpg` and `gnaw_1080_busy_sheet.jpg`: the same at 1920x1080.

The other per-meal sheets are `gnaw_3440_*_sheet.jpg`.

## Checks
`check_flow.gd` `check_gnaws()` (after `check_fights`) adds 7 checks. Before each part it
clears the street round the test spot and waits for any piles from earlier to run out.
- A townsperson gets the least pile: 5-8 rats, held at most 0.6 s.
- A cat that comes to rest gets the least pile, at most 8 rats.
- An Elite gets the shorter pile: at least 10 rats, held for less than the boss's hold, with
  a smaller shake than his.
- A Journeyman gets the shorter pile, at least 10 rats.
- In Reduced motion the pile still comes and lands without a shake.
- Twelve dying at once give at least 2 piles, at most 4 at once, at most 72 rats and at most
  1 jolt.
- A stunned boss with the Surge on him has more rats within 1.9 m than a lesser pile draws,
  and no lesser pile.

Results at the last commit:
- **Endless check, seed 43:** 196 checks, 0 failed (189 before). The runner said FAIL only
  for the known noise, `Parameter "material" is null` or `2 resources still in use at exit`.
- **Endless check, seed 57:** 196 checks, 0 failed, on each of the last 3 runs (same noise).
- **Earlier runs** had three unrelated failures, each passing on the rerun:
  - seed 43: the Cordon (three checks), once, and "Nest Gather", once;
  - seed 57: "Black Fog", once.

  All of these run before `check_gnaws`.
- **Quick suite** (`run_checks`): 136, 0 failures.
- **Import:** PASS.
- **Films:** `GNAW_FILM ok=true` at 3440x1440 and 1920x1080.

## What is weak
- **The pile rats are drawn, not the sim's.** They are the swarm's cut laid over the body;
  the Colony does not lose them while they gnaw. The real rats near the body (corpse feeding,
  the swarm crowding the Lead Rat) go on as before, so on a Journeyman, who dies inside the
  swarm, the pile reads less apart than on an Elite or a lone townsperson.
- **Ink on ink.** On a black-clad Elite (the Sexton) the pile is black over black until his
  cut fades to bone after about a second. The rats' bone rims carry it.
- **Beasts shake more than their pile does.** A cat's, dog's or pig's death already has its
  own 0.12 shake, 0.22 punch and gore (`prey.gd`, its `BARS` kinds). The least pile's 0.05
  jolt comes about half a second later, as the carcass comes to rest, and is small beside
  it. Only a townsperson's tug is the sole jolt of its death.
- **No sound.** The piles are silent; the street's existing bite sounds are all there is.
- **The tug drawings are seen only at play size.** They have been reviewed in the films, not
  close up in a gallery. They should be looked at close up once.
- **Most bodies in a mass death get no pile**, by design: 8 of the 12 lie bare.
- **The gorge mouth is unchanged.** It is still the corpse-feeding one, shown neither on the
  boss nor on the lesser piles, as before.
- **Nothing is left to draw.** The only new art is the two tug drawings in the existing cut.
  It has no hatching and no texture filling a shape, in line with the art direction of
  2026-12-07.
