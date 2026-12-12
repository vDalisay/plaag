---
type: handoff
title: The Abbey at the end of the road
description: Live Endless checks for the fifth Area, Church processions, Shire access and local captures.
---

# The Abbey at the end of the road

On 12 December 2026 the Abbey opened both through Walk on after the Cherub and as a separate Shire start. The nave runs between stone piers and crosses the refectory, cloister, scriptorium and ossuary. Side rooms give a lone Lead Rat pigeons or hens to hunt. Nuns flee to the chapel. A Nun carrying a handbell can summon the Abbey Guard there if the Colony leaves her unbitten. The Bell Tower quest directs its own marked ringers separately.

Each feeding room now keeps its flock number until the last bird leaves. If the Prey population is full, an empty room stays eligible for the next pass. After a rout, side-room Nuns resume their flight towards the altar.

The Abbey uses the Area clock. At 3, 7 and 11 minutes the Reliquary, Inquisitor and Bell each bring Monks and Lay brothers. Between visits the Abbey Guard can answer a Hue and Cry or form a Cordon. No Exterminators enter. At 15 minutes the Archangel closes the road.

## Live checks

The following runs used Godot 4.6.3 and isolated saves. The Endless checks used seed 43. Run folders below are under `builds/test-runs/`.

| Route | Observed result | Run folder |
|---|---|---|
| Countryside through Walk on | 52 of 52 checks passed. The Cherub sealed the green. Staging its defeat and pressing Walk on carried the Colony and elapsed time into the Abbey with a fresh Church clock. The earlier exit warning in `20261212-004924-16980-0ed98fe0` was traced to an active Cordon holding its Band. The rerun exited cleanly. | `20261212-013036-29484-8e801b6c` |
| Fresh Abbey | 12 of 12 checks passed. The nave was open and a pier blocked movement. The check gave one of the two opening Nuns a handbell and brought the Lead Rat close. A rout interrupted her flight. She reached the altar, rang once and the Abbey Guard arrived in a Hue and Cry. Three processions arrived and the Archangel gave warning. The victory page ended the road. | `20261212-012551-19732-0de7f12b` |
| Lone Lead Rat | In 80 seconds the bot ate 14 pigeons, three hens and four chicks. The first follower joined after 24.03 seconds. The Colony ended at 29 rats. No Hue and Cry or procession interrupted this opening. | `20261212-010837-8636-e3fa6ff0` |
| Shire reveal | The fifth patch took 1.53 seconds to gnaw through. Starting there entered the Abbey at step 4, counting from zero. | `20261212-005855-28944-272aa8ec` |
| Rendered Reliquary fight | The procession entered from the direction of the Square. Monks swung their censers 11 times and the simulation reported eight pushes. A forced Hue and Cry and Cordon brought the Guard into the same fight. | `20261212-005741-24124-0dc1fe6f` |
| Rendered Chest and Bell Tower | The Abbey Guard guarded the Chest and three marked ringers staffed the tower. All 19 checks passed. See [the discovery routes](discoveries.md) for staging and retries. | `20261212-004901-8284-c6d7a97d` |

The Area checks advanced the clock to each appointment and cleared the earlier fights. The rendered fight protected the Lead Rat, supplied a Colony and forced pressure early. Ordinary calls for the Guard pause around Church encounters. The solo opening predates the flock tracking change. The latest check exercised the opening population but did not force the Prey cap. A human run still needs to judge the quiet intervals, the difficulty of rebuilding after losses and how clearly the Bell Tower stands apart from the Year bell and the Archangel's warning.

## Local captures

- The opening nave and side rooms are in `builds/shots/abbey_001.00.jpg`.
- The procession and Guard are in `builds/shots/abbey_final_006.00.jpg` and `builds/shots/abbey_final_012.00.jpg`.
- The quest approach, ringers and Chest guardian are in `builds/test-runs/20261212-004901-8284-c6d7a97d/endless/` as `quest_approach.jpg`, `quest_active.jpg` and `guardian.jpg`.
- The Shire card is in `builds/test-runs/20261212-004904-28772-97ce659f/shire/shire/05_plate_abbey_1280x720.jpg`. This capture predates the final cuts in the towers.
