---
type: handoff
title: Guarded Chests and signature quests
description: Live Endless checks, retry behaviour and local captures for the five detours.
---

# Guarded Chests and signature quests

On 12 December 2026 the rendered `--discovery-tour` passed in all five Areas on seed 43. The live Round ran at 1920 × 1080 with a 34 m camera. The route shortened travel, disabled the boss spawner and ordinary Blight hands, protected the Lead Rat, and supplied Adults and a fast Bite. It drove movement and Surge through the game, chose the free prize in each picker and checked that a second claim failed.

| Area | Chest guardian and warning | Signature quest and reward family | Checks passed |
|---|---|---|---|
| Town | Town Watch, forward sweep | Keep moving and aim Surge into both Granary doors. Glutton | 19 |
| Harbour | Harbour Watch, narrow thrust | Gnaw three knots along the quay to free the Captive Boat. Brood | 20 |
| Plague Pits | Gravedigger, falling earth underfoot | Hold the Last Pyre for 12 seconds and stop three torch bearers. Carrion | 20 |
| Countryside | Reaper, wide sweep | Start at the first sheaf and reach four more ahead of the Harvest Fire. Frenzy | 21 |
| Abbey | Abbey Guard, shield bash | Interrupt three marked ringers before they sound the Bell Tower. Contagion | 19 |

Familiar sites keep the same objective and sign across the road. Look for broken barrel staves in the Town, coiled rope on the quay, fallen grave markers in the Pits, sheaves in the fields and pointed arches in the Abbey.

Each Area rolls zero through four Chest opportunities once. A nearby clue gives a direction. Spotting the Chest adds a return mark. Retreat cancelled the warning and returning restored the same guardian. In the Harbour, Plague Pits and Countryside the Lead Rat also left the opened Chest, returned and collected it without another fight. On a reversed street in the Pits the sign now stands opposite the guardian, clear of the warning circle.

Each quest gives at least 1.25 seconds to read the instructions. Failure resets its progress for another attempt after 2.75 seconds while the Year advances. The location and reward key persist. Only collection rolls the hand. In the Countryside the Lead Rat waited for the fire to catch up, then finished the race on the second attempt.

## Final gameplay rerun

The final headless route also left and returned to the unclaimed Chest prize in the Town and Abbey. All five runs used seed 43, exited with code 0 and completed 101 checks. This rerun verifies state and collection after the eligibility and Area cleanup changes. The rendered evidence above covers the earlier 99 checks.

| Area | Checks | Runner seconds | Run folder |
|---|---:|---:|---|
| Town | 20 | 11.50 | `20261212-013431-38772-821dff35` |
| Harbour | 20 | 11.78 | `20261212-013443-27948-ca5066d5` |
| Plague Pits | 20 | 11.96 | `20261212-013455-22448-5e79bc48` |
| Countryside | 21 | 11.95 | `20261212-013508-27408-786c0af1` |
| Abbey | 20 | 9.92 | `20261212-013520-2284-7bbee9ea` |

## Local captures

These images are in the isolated run folders under `builds/test-runs/`. Earlier captures precede small changes to sign positions and the picker.

| Case | Run folder | Images in `endless/` |
|---|---|---|
| Granary | `20261212-004827-32704-c33a604f` | `quest_approach.jpg`, `quest_reward.jpg` |
| Quay and Chest | `20261212-010109-9264-4b70ff19` | `chest_clue.jpg`, `chest_return.jpg`, `chest_reward.jpg`, `chest_offer.jpg`, `quest_approach.jpg` |
| Gravedigger and pyre | `20261212-010735-23068-914dca76` | `guardian.jpg`, `quest_approach.jpg`, `quest_active.jpg`, `quest_offer.jpg` |
| Harvest | `20261212-005327-25348-b8913d13` | `quest_failed.jpg`, `quest_active.jpg` |
| Ringer | `20261212-004901-8284-c6d7a97d` | `quest_active.jpg`, `quest_offer.jpg` |

A human-paced run with ordinary reinforcement pressure is still needed to judge travel cost, controller aiming and difficulty with few Adults. The scripted route exercises the free choices. Paid alternatives and blind rerolls belong to the separate trade checks.
