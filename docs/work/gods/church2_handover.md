# Church sealed fights, behaviour handover

15 December 2026 · `gods-church2b` from `82c376d2` · left uncommitted for Opus. Church filenames are relative to `scripts/modes/endless/church/`. This handover is `docs/work/gods/church2_handover.md`.

## Playground files

- `playground_church.gd` registers all six names and calls the real attacks. It accepts a queued follow-up when the normal pattern has already begun it. The Archangel uses the first plan containing the cast. The three sealed fights bypass the hunter roster and have no Journeyman variants.
- `docs/testing.md` lists each new move, its mark and its follow-up in Playground. The forced moves skip the normal choice of pattern. They still wait for openings and recoveries.

## 1. Cherub

`cherub_sealed.gd` adds both patterns to repeated faces, uses the existing drawing actions, and feeds the same lane geometry to the warning, danger checks and wounds.

- **Ran and Returned.** After the last stoop of a raised Eagle, it flies to the nearer end of the diameter through the target chosen at takeoff. The full diameter is marked 3 m wide. The hooves stop 2.6 m inside the flames as for the plough. It waits 1.9 s, crosses in 0.35 s, skids, tells the same lane back for 0.8 s and crosses in 0.35 s. Each pass tests the entire interval swept since the last tick, for a 0.60 wound share and the sweep's follower ceiling. I treated the short return as a continuation of the marked lane, with no change of aim or unmarked frame. The first 1.2 s of the full 6.2 s Eagle opening use `land1`.
- **Four Ways.** Between the last sweep of a raised Man and the name, four 2.6 m lanes follow the faces to the seal. The first breath warns 1.6 s. The diagonals are marked when it lands, so the strikes are 1.6 s apart. Each set burns 1.2 s with the roar's fire and follower dwell, 0.46 of maximum health per second, without the roar's push. The face turns and gathers again as the first fire clears. It bows for 1 s before the normal name. Faces already put out stay dark.
- Times here and below are at haste 1. First tells use pilgrimage haste. I kept the 0.8 s return and the 1.6 s between breaths fixed so haste cannot erase the skid or overlap the two fires.

## 2. Forsworn

- `forsworn_sealed.gd` follows a repeated Ward I cut sequence with **The Champion's Round**. It warns for 1.8 s and strikes a gapless 2.5–10.5 m band for 0.3 s, wound share 0.70. He turns once with the sword at 1.3×, then wrenches. I took “open” to mean the next intact oath seal can be bitten for 1.2 s. This does not advance the count of plants, change the normal eight-second kneel or open his heart through the Ward.
- The same file adds **The Hooks** between gaze and reach in Ward III. With no separate hook spread specified, I used the five-lane reach fan to the seal, 1.5 m either side and 0.7 radians apart. All five warn 1.6 s and strike for 0.25 s. Each becomes a haul on its original line, with the full 0.6 s warning after the outward strike ends and the usual 0.3 s burn. Out and back each use 0.60. The outward contact rest allows the return to connect, subject to the Lead Rat's own protection. He recovers for 0.8 s before the normal gap. The existing hook flies at 1.8× on the existing chain from the pose's fist.
- `forsworn_cast.gd` reserves 45 hook and chain slots apiece, up from 44. Forty stay on the seal while five fly.

## 3. Archangel

`archangel.gd` adds two casts. Both use the normal stroke group, 0.20 wound share and existing seraph drawings.

- **The Wings Close** enters phases II and III. Two slabs cover the left and right thirds of the seal's diameter. The middle third stays safe. It gathers and holds on the call with the sword suspended, overrides the usual arm lift, and shuts the wings high to low on the strike. Warning 2 s, burn 0.3 s, recovery 0.8 s.
- **The Cleaving** enters phase III. The single 3 m lane runs down the page through the target locked at the tell. It warns 1.8 s and burns for 1 s, with one wound per exposed Lead Rat. The cross's quills drive in along only those two directions, without sideways knockback. The normal recall starts 1.6 s after the strike, warns 1.05 s and keeps the original stroke group. Recovery follows the phase III cross.

## Shared impact and checks

- `sealed_fight.gd` adds only a helper for one impact at the closest point of a lane or simultaneous fan. The three encounter files use the existing `encounter.gd` impact helper for heavy contacts, including the old blows. It pairs distance-scaled shake and jolt even on a miss. Attack-level unconditional stops are gone. The Lead Rat's own wound handles the freeze after shielding. No changes to the common impact service, drawings, sounds, effect recipes or other bosses.
- `tests/boss_review.gd` extends `sealed_tells()` and checks real turns on the review Square. It places a bare Lead Rat eight metres away, steps to just before release and through the strike, checks the print, actual wound and pose, then samples the return, safe space, opening or recall. The original `sealed_blows()`, `sealed_cuts()` and `tests/church_cuts.gd` checks still run.

## Headless evidence

Godot 4.6.3, isolated and serialized. Commands used `pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -TimeoutSeconds 460 ..."` with `-Check run_checks` or `-Check endless -Arguments @(...,'--seed=43')`. Durations include runner lock waits. Logs are under `builds/test-runs/<run>/<check>/godot.log`. The first quick launch reported 138 checks but the runner rejected Windows root certificate loading. I used the Git CA bundle in a temporary worktree `override.cfg` and removed it after each subsequent invocation.

All rows exited 0. For the check routes below, add `--endless-check`. Both bot routes used `--endless-probe --church=archangel --church-start=250 --church-bot`.

| Route | Result | Seconds | Run |
|---|---|---:|---|
| `run_checks` | `CHECKS_QUICK checks=138 failures=0` | 39.38 | `20261215-173714-25408-c143ccce` |
| Main flow | `ENDLESS_FLOW checks=357 failed=0` | 79.05 | `20261215-174242-48240-366a341f` |
| `--boss-review` | `BOSS_REVIEW checks=293 failed=0`, `CHURCH_SEALED short []`, `CHURCH CUTS PASS over=0` | 47.74 | `20261215-173755-26492-2bde504e` |
| `--church-check` | `ENDLESS_CHURCH checks=6 failed=0` | 151.82 | `20261215-174402-41564-0a109fc9` |
| `--area=abbey --church-check` | `ENDLESS_CHURCH checks=6 failed=0` | 25.64 | `20261215-174635-1708-5b22197b` |
| `--town-check` | `TOWN_FLOW checks=28 failed=0` | 55.87 | `20261215-173101-24292-521c9927` |
| `--first-night=0 --first-night-check` | `FIRST_NIGHT_CHECK checks=61 failed=0` | 314.77 | `20261215-173158-15108-3406b918` |
| Cherub, `--limit=94` | `PLAYGROUND PASS` at 94.02 s, 11 cues | 56.80 | `20261215-173843-296-94735fe4` |
| Forsworn, `--limit=65` | `PLAYGROUND PASS` at 65.02 s, 11 cues | 57.45 | `20261215-173941-23756-15134d44` |
| Archangel, `--limit=108` | `PLAYGROUND PASS` at 108.02 s, 19 cues | 15.75 | `20261215-174040-32324-2da06b4c` |
| Archangel bot, `--limit=600` | Runner passed with one warning. Lead Rat died in phase III after two Wings Close casts. | 104.72 | `20261215-174056-11360-80e618f9` |
| Archangel bot, `--spared --limit=270` | Reached phase IV. Three Wings Close, one Cleaving, nine recalls overall. No warning. | 48.20 | `20261215-174705-42184-4bab3d00` |

I compared the 41 `PLAYGROUND move=` entries with the three sequences below. All matched in order and the Area clock stayed at zero. Boss review recorded wounds of 3.0, 2.3, 3.5, 3.0, 1.0 and 1.0 against maximum health 5, in spec order. The largest drawings had 4054, 5670 and 1747 triangles. Town ran before the final shared lane helper and extra review assertion. The full flow, both Church routes, quick, review and all three playgrounds were repeated or run on the final revision.

The unprotected probe began with 101 in the Colony after the cap. The runner reported `ObjectDB instances leaked at exit`, also recorded on the base in the earlier lane II handover. I did not independently test the base. The protected follow-up exercised both new casts in the real plan. It reached Last Light at 204.1 s and did not defeat the Archangel. The review separately checked the Cleaving recall against its own stroke group.

The main Endless flow includes `check_archangel()` and the sealed end checks. The testing guide has no separate Archangel check switch. I used the additional Archangel bot probe from the lane II notes.

The playground runs used `--endless-probe --god --rats=0 --playground-no-intro --playground-frame` on the Town square with the following `--playground` and `--playground-moves` values.

- `cherub` — `plough,roar,rise,stoop,dart,sweep,name,ways,walk=2,bite,death`
- `forsworn` — `drag,cut,round,plant,split,gaze,hooks,reach,walk=2,bite,death`
- `archangel` — `sweep,fan,cross,rain,wheel,eyes,judge,eyeline,close,field,fan2,star,sweep2,wheel_eyes,tempest,cleave,walk=2,bite,death`

## Risks and what Opus should run

- The headless playground checks cue order and game state. It cannot verify the rendered pose, hand and chain alignment, camera feel or physical input. The review uses accelerated ticks. The forced sequence does not measure encounter balance or how often a player sees the repeated wards.
- After cutting the poses, update the expected keys in `sealed_blows()` and `sealed_turns()`, repeat boss review and film the three takes through the isolated rendered runner at fixed FPS. Inspect the skid, diagonal gather, sword reach, both fists and all five chains beside the seal, the wings on the contact drawing and the recalled feathers. Compare normal and reduced motion.
- In the real fights try a moving Lead Rat with followers, deliberately leave faces and seals intact for a repeat, and try a close miss, bare wound and fully shielded blow. Check the Eagle's bite location by the fire and the brief seal opening near the trunk. The flights and lanes lock straight across the ring, without bending around scenery.

## Art needed

- **Cherub** at the existing 1.35× scale, about 7 m to the standing neck beside the flames. `dart0`, `dart1` crouch on the hooves with closed wings and the sword low behind, currently `tuck0`, `tuck1`. `dash` stretches across the 3 m lane on `stoop` and `skid` brakes on `land1`. `ways0`, `ways1` lift all four faces round an upright two-handed sword, currently `inhale0`, `inhale1`. `ways_hit` should show the simultaneous breath along all four lanes, currently `roar`.
- **Forsworn** at 1.45×, about 13 m beside the tree and seal. `round0`, `round1` wind low behind his turned back on `heave`, `heave2`. `round_hit` turns at full length on `cut`. Keep the sword socket and the existing `cut2` and `wrench` returns. `hooks0`, `hooks1` tear hooks from his helm on `clench0`, `clench1`. `hooks_hit` flings both fists wide on `reach`. Keep the `right` and `left` fist sockets for the flight to the seal and back to `haul`.
- **Archangel** uses finished `call_g`, `call`, `raise_g`, `raise`, `down_hit` and wing keys `high`, `low`. No new drawing or token fallback. The hook, chain, sword, fire and quill tokens are already cut.
