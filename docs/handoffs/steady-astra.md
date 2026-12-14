# Steady | 14 December 2026

Uncommitted in `gods-steady` on `62d48d6e`. Only hunt behaviour and its probe changed. No changes to the Lead Rat, Colony, townsman movement, attack clocks, reach, damage, warnings, barrage selection or drawings.

## What moved

The largest cause was a close Lead Rat. In the five ordinary raids, **1,433 of 1,448 reversals (99.0%)** occurred inside the old Catcher sidestep distance of 2.8 m or within 1.4 m for the other three. All 1,448 were on the Lead Rat. The pair contributes one track per hunter. These counts describe the staged runs and overlap where noted.

| Suspect | Baseline evidence |
| --- | --- |
| Close pursuit and instantaneous heading | The solo Catcher supplied 860 of 1,448 (59.4%). His sidestep took the perpendicular to the last step every physics tick. 857 were within 2.8 m. The Executioner walked onto the rat and accounted for 543 (37.5%) across both appearances, all within 1.4 m. His peak turn was 188.5 rad/s. The Piper supplied 30 (2.1%) at close range as his retreat direction swung around. The paired Catcher supplied the remaining 15. |
| Competing knots | With the Lead Rat away, 185 of 185 reversals were on knots. 167 (90.3%) came within 0.5 s of a knot jumping over 2.6 m. The two groups traded a small majority and the density grid itself moves with the hunter. |
| Arrival | 57 of the 63 gait changes (90.5%) in the away runs happened on knots. 21 of the 63 followed another change in under 0.49 s. Crossing the same boundary in both directions made it easy to restart immediately. |
| Wall slide | 143 changes of the slide preference in ordinary raids, just one coincident with a reversal (0.07% of 1,448), none in the away runs. Slide can change foot travel, but heading is set before the slide. These runs cover an open Square. Corners need separate testing. |
| Figure | 253 ordinary side flips, 217 within 0.49 s of another. 49 (19.4%) had the heading towards the back half of the page. Only 74 yaw sign crossings. The 0.62 rad step already filtered many flips. The side can change near the front or as the heading comes out of the rear sector. |
| Two hunters | In the ordinary pair, 12 of 165 reversals coincided with separation pressure. In the away pair it was 33 of 38. No consecutive pushes reversed direction in either pair over 39.35 combined hunter-seconds of pressure. This measures the separation vector at sample time. It does not isolate indirect effects on position. |

## Changes for review

- `scripts/modes/endless/defence.gd` compares the held and proposed knots using the same two fine counts. A challenger needs at least 3 rats for every 2 in the old group. A lost local group (fewer than two rats or outside the local search) releases immediately on sampling. Returning to reach still clears defence immediately. The hunt opts in. Church and Elites keep their previous selection.
- `bosses/hunt.gd` eases the walking destination with exponential weight, plants at 1.4 m and resumes beyond 2.4 m. The turn is capped at 3.1 rad/s. A sharp turn shortens the step. The first walk-in sets the initial direction. Walk retries keep their state. The half-second gait hold starts on a drawing. `aim()` still takes the live point immediately. The Executioner's existing `travel()` gets the shared stop without editing `executioner.gd`. The `barrage_rest` line is untouched.
- `bosses/catcher.gd` plants at his old 2.8 m sidestep threshold and resumes beyond 3.8 m. `bosses/piper.gd` treats his one-metre direction as a retreat or orbit so the arrival rule cannot pin him.
- **Opus overlap** in `bosses/figure.gd` is confined to the new side timer and the `_side` update in `pose()`. A walking turn holds its side for half a second and ignores sign noise within 0.1 rad of straight ahead. Aimed poses bypass the hold. Drawing choice, hurt squash, yaw step and all meshes are untouched.
- `bosses/raid_probe.gd` and `bosses/steady_probe.gd` stage and observe the raids. `hunt.gd` enables the existing Figure headlessly with `--steady`. No shared `exterminator.gd` edits.

## Before → after

Events per **minute of eligible walk time**. Durations are seconds. Two rows marked Pair are simultaneous tracks in one raid, stopped when the Executioner fell or the stage ended. Short observations magnify single events.

| Setup | Hunter | Walk s | Reversals/min | Walk ↔ stand/min | Facing flips/min |
| --- | --- | ---: | ---: | ---: | ---: |
| Raid | Catcher | 28.9 → 25.8 | 1784.4 → 0 | 8.3 → 4.6 | 338.2 → 0 |
| Raid | Doctor | 16.5 → 16.4 | 0 → 0 | 10.9 → 14.6 | 0 → 0 |
| Raid | Executioner | 14.0 → 12.8 | 1682.3 → 0 | 42.8 → 28.2 | 312.5 → 0 |
| Raid | Piper | 10.9 → 15.5 | 165.9 → 0 | 5.5 → 11.6 | 77.4 → 42.6 |
| Raid | Pair, Executioner | 11.4 → 11.6 | 793.0 → 0 | 47.6 → 20.7 | 5.3 → 5.2 |
| Raid | Pair, Catcher | 11.5 → 10.8 | 78.5 → 0 | 15.7 → 11.1 | 10.5 → 0 |
| Away | Catcher | 20.0 → 21.4 | 143.8 → 0 | 35.9 → 8.4 | 3.0 → 0 |
| Away | Doctor | 15.6 → 15.6 | 142.6 → 0 | 38.5 → 7.7 | 0 → 0 |
| Away | Executioner | 13.6 → 14.2 | 88.6 → 0 | 70.8 → 8.5 | 4.4 → 0 |
| Away | Piper | 13.9 → 12.4 | 181.3 → 0 | 8.6 → 4.9 | 4.3 → 0 |
| Away | Pair, Executioner | 14.2 → 14.2 | 59.2 → 0 | 84.6 → 8.5 | 4.2 → 0 |
| Away | Pair, Catcher | 19.9 → 21.3 | 72.4 → 0 | 9.0 → 11.3 | 0 → 0 |

Across 190.2 → 191.8 observed hunter-seconds, reversals went from **1,633 to 0**, gait changes from **93 to 35** and facing flips from **257 to 12**. No repeat gait or side change under 0.49 s remained. Peak walking turn speed was 3.10 rad/s. In the away stages large knot jumps went from 176 to 2. In ordinary raids slide-side changes fell from 143 to 2. The ordinary Doctor and Piper and away paired Catcher had more total gait changes, all spaced out. The raids followed different paths once the hunters moved differently. These associations come from seed 43. They cannot establish each cause independently.

## Reproduce

PowerShell 7, Godot 4.6.3, isolated with Dummy audio. One runner invocation at a time. Use both Endless flags together to select the probe with the pinned clock. The fourth raid field names the partner. The Raid rows use the ordinary endurance driver, which replenishes Lead Rat health when hurt. The Away rows use a controlled 45 s stress case. From 2.2 s the probe positions the Lead Rat 21 m east of the primary and prevents Wards. From 6.1 s it tops up the real Colony to at least 120 and places two groups 5.9 m apart with roughly 54/46 majorities changing three times a second. From 26 s it places one group at 1.4 ± 0.2 m from the primary. Away success means reaching the time limit.

```powershell
$raids = 'catcher:typical:120,doctor:typical:120,executioner:typical:120,piper:typical:120,executioner:typical:120:catcher'
$steady = @('--endless-probe','--endless-check','--seed=43','--raid-endurance',"--raid=$raids",'--steady')
$run = @{TimeoutSeconds=300; LockWaitSeconds=600}
./tests/run_tests.ps1 @run
./tests/run_tests.ps1 @run -Check endless -Arguments @('--endless-check','--seed=43')
./tests/run_tests.ps1 @run -Check endless -Arguments @('--endless-check','--seed=43','--boss-review')
./tests/run_tests.ps1 @run -Check endless -Arguments $steady
./tests/run_tests.ps1 @run -Check endless -Arguments ($steady + '--steady-knots')
```

`STEADY` lines record raw counts (absent events are zero). Divide by `seconds` and multiply by 60. Count only uninterrupted, unheld `walk` actions. A reversal means over 90° from any heading in the last half-second. Start a fresh window at each reversal so the same swing is not counted every tick. Sample existing Figure frames at 12 Hz for stride crossing 0.12 and changes of `_side`. The Doctor cycles his drawings independently of stride, so his gait column measures the input only. `fast_toggle` and `fast_flip` count repeat changes under 0.49 s, allowing a small timing tolerance. The probe observes the velocity-derived stride before and the latched stride after. The baseline used the same staging and existing Figure with the observer reading raw stride.

## Checks

All rows below passed (exit 0). Logs in `builds/test-runs/<id>/endless/godot.log`, or `run_checks/godot.log` for quick. Times are runner seconds.

| Run | Result | Seconds | ID |
| --- | --- | ---: | --- |
| Before raid | 5 raids | 61.22 | 20261214-152125-40692-7eda13d7 |
| Before away | 5 stages | 46.92 | 20261214-152037-16124-36d15e8a |
| After raid | 5 raids | 58.44 | 20261214-152811-42920-4a66b44a |
| After away | 5 stages | 41.74 | 20261214-152911-8740-8e3e7e82 |
| Quick | 138/138 | 1.25 | 20261214-152809-41912-5dd4362e |
| Boss review | 28/28 | 13.46 | 20261214-152752-22488-a7564e24 |
| Endless | 357/357 | 52.18 | 20261214-152954-45452-98cd1a6d |
| Rendered pair | Both Wards cleared | 51.82 | 20261214-153055-12420-ca16dad7 |

For the rendered check I ran the ordinary Executioner–Catcher pair alone with `-Rendered -FixedFps -Resolution 1280x720` on the hidden desktop. The Executioner fell at 59.9 s. Both hunters peaked at 3.10 rad/s with zero reversals and zero rapid gait or side changes. I measured the running scene without filming it.

At the start of that run a temporary diagnostic put the real 120 followers 3 m either side of the Executioner and sampled his defence with the Lead Rat 20 m away. He chose left at 70/50, stayed left at 49/71, switched right at exactly 48/72, and returned left at 120/0. Moving the supplied Lead Rat point into reach cleared the knot. The diagnostic restored follower positions before the raid and was removed afterwards. The probe's UID came from Godot's `ResourceUID.create_id()` in that run.

Boss review still locked the Executioner onto the nearby knot at 4.217 s and reduced the count from 48 to 33. All five ordinary raids ended with the primary defeated before and after.

Two early runs exited 1 on the sandbox's Windows certificate store. `20261214-151831-17248-26dc2549` selected the normal Endless flow (357 passed) and `20261214-151916-45500-703fd4a9` was an initial raid observer. I used a temporary worktree-local `override.cfg` setting `network/tls/certificate_bundle_override` to Git's installed CA bundle, reran the baselines and removed the override after validation. Runner diagnostics stayed on.

## Art needed and limits

None. All existing poses and sizes carry over. Opus retains the final visual review. Only the four Town masters and one pair were measured. Journeymen and other hunters inherit the shared changes but were not separately measured. No commits.
