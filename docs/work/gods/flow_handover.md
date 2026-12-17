# Rendered Endless flow · 17 December 2026

Started clean on `gods-flow` at `3f7b1759`. The unmodified rendered seed 43 flow reproduced all 13 failures. The corrected full flow passed 359/359 both rendered and headless. All 13 failures came from the check's sequencing or setup. The game accepted the early number key after a reroll. The check sampled the stack mid-transfer, then sent both pad events between hands.

## Changes

- `scripts/modes/endless/check_flow.gd` waits for a dealt hand before pad and mouse input, and for picker close and unpause before continuing. The number key still goes in during the reroll deal. A three-second timeout reports a stuck picker. The cloud setup checks for a living person in the weapons grid at the Bite, and the spill check now also requires the falls to finish. All original assertions and thresholds remain.
- `docs/work/gods/flow_handover.md` records this work. No changes to production code, native code, art or performance. Changes left uncommitted for Opus.

## The 13 failures

Exact messages from `builds/flow/before.log`. Frame numbers below come from the focused repeats. See `trace.log` and `after.log` under `builds/flow/` and the matching numbered stills in `trace/` and `after/`. The contact sheets `trace.jpg` and `after.jpg` follow filename order. Events in one frame share its post-draw image. The log distinguishes their order.

| # | Message | Cause, change and evidence |
|---|---|---|
| 1 | `Keyboard choice` | R then 1 selected Locusts at frame 63 while the new cards were rising. At 75 the transfer had run 0.433 of 0.865 s. Wait for close and unpause. Frame 89 shows one Locusts stack and play resumed. |
| 2 | `Gamepad card navigation` | Right arrived at frame 88 with Blight 1 hidden and Blight 2 yet to open. Wait for Blight 2 to finish dealing. At 106 Right moves focus from index 0 to 1. |
| 3 | `Gamepad focused card` | A also arrived at 88 with no hand. Send A on the ready hand and await commit. It starts closing on Swift Paws at 106 and adds one stack by 132. |
| 4 | `Rare Exterminator drop` | The unanswered Blight 2 paused the Executioner's fall. Finishing the pad choice before spawning him lets him die 1.4 s after arrival. One beaten, bounty 10, Round still running. |
| 5 | `Boss death leaves the street open` | The visible picker was still Blight 2. With the pad choice complete, frame 201 shows the street open and unpaused. |
| 6 | `Boss Trophy lies near where the boss fell (state=worn, dist=44.27)` | The paused fight left the Trophy worn. After the pad fix it lies on the street at 201 and passes the original visibility and 2 m checks. |
| 7 | `Gnaw before Trophy or choice` | Walking to the undropped Trophy during the pause could not start feeding. With the fall complete, both Gnaw and feeding are active at 212 before the grant. |
| 8 | `Walk into the worn Trophy for its Perk and drop card` | The same pause prevented collection. After the pad fix Red Heels appears once at 237, with its drop card and no extra toast. An oath, if offered, also waits for its choice to commit. |
| 9 | `Take the free Landmark reward` | Clear Street was only 0.633 s into a 0.865 s transfer when the check moved on. Wait for commit before opening Blight 3. At 264 the stack is present and the prize closed. |
| 10 | `Mouse Skip reward` | The click during the deal set haste to 2 and left the hand open. Wait for the deal before clicking Skip. The existing chosen-signal sample recorded exactly two Bones at 289. |
| 11 | `One choice closes the Blight hand` | The seven-card hand was 0.433 s into a 1.735 s transfer. Wait for the prior skip and this selection to close. At 351 the picker is hidden and the selected stack increased by one. |
| 12 | `Breeds: a Plague-bearer's Bite leaves a cloud of Infection (0 ticks reached)` | The Bloater setup left a one-person grid. The same pooled node returned in another cell. Wait for a living target in range of the spatial query before emitting the Bite. The first pulse reached someone and Infection rose from 6.327 to 6.447 at 364. |
| 13 | `Every death spills without a decorative pile and simultaneous deaths share one jolt (dead=12 spills=0 jolts=0 children=0)` | At 0.3 s there were 12 in flight and zero spills. Ten rendered frames later there were zero in flight and 12 spills. Wait for the falls to clear, bounded at two seconds. The corrected repeat recorded 12 spills and one jolt at 5711. Headless spills are immediate. |

### Why these checks differed

`picker.gd` accepts number keys during the deal. A and left click during the deal accelerate it. A drawn card commits at its rarity-dependent transfer, while a headless hand has no drawn leaf and uses the 0.26 s ordinary commit. The input path stayed intact, with keys through `Input.parse_input_event` and pad and mouse through `Viewport.push_input`. No physical device or audio assessment.

`index.log` isolates the miss. The Bloater test called `arms.place([victim])` at (27.91, 3.63). A new market reused node 906842095704 at (36.83, −0.10). The node was in the prey list but absent from the query around the new point. `breeds.gd` spent the first pulse there before `street_arms.gd` refreshed the grid. The node was in range on the next frame and over 15 m away by the second pulse. The revised check waits up to 1.5 s for setup, then keeps the original 72 physics frames, cloud count, hit and Infection requirements. This covers a staged Bite. It does not guarantee every possible street Bite hits a newly recruited person before the grid refresh.

`crowd.gd` spills immediately without figures and follows a rendered fall to rest. No fall duration or jolt rule changed.

## Art needed

None. The stills show existing game assets.

## Verification

Godot 4.6.3, isolated saves, Dummy audio and the runner lock. Rendered runs used the hidden desktop at 1920×1080 and fixed 30 FPS. The worktree already had the import cache and native DLL. No new GDScript files. As in the boss handover, a temporary `override.cfg` pointed Godot at Git's CA bundle for these jobs. Runner error checks stayed enabled.

```powershell
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check endless -LockWaitSeconds 600 -TimeoutSeconds 600 -Rendered -FixedFps -Resolution 1920x1080 -Arguments @('--endless-check','--seed=43')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check run_checks -LockWaitSeconds 600 -TimeoutSeconds 600"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check endless -LockWaitSeconds 600 -TimeoutSeconds 600 -Arguments @('--endless-check','--seed=43')"
```

For each headless variant below, the extra arguments went between `--endless-check` and `--seed=43`. Logs and runner output are in `builds/flow/` as `<name>.log` and `<name>.txt`. The two failing diagnostic takes stopped at the indicated sections. Temporary logging and post-draw captures were removed before final verification.

| Name | Route | Result line | Exit | Seconds |
|---|---|---|---:|---:|
| before | Rendered baseline | `ENDLESS_FLOW checks=358 failed=13` | 1 | 150.61 |
| trace | Rendered through spills, original timing | `ENDLESS_FLOW checks=191 failed=13` | 1 | 120.88 |
| index | Rendered through Breeds, original timing | `ENDLESS_FLOW checks=57 failed=12` | 1 | 36.09 |
| trial | Headless flow before explicit timeout failures and landing guard | `ENDLESS_FLOW checks=359 failed=0` | 0 | 35.27 |
| after | Rendered through Gnaws with state waits | `ENDLESS_FLOW checks=193 failed=0` | 0 | 120.28 |
| quick | `run_checks` | `CHECKS_QUICK checks=138 failures=0 elapsed_ms=472` | 0 | 7.18 |
| headless | Headless full flow | `ENDLESS_FLOW checks=359 failed=0` | 0 | 36.49 |
| boss | `--boss-review` | `BOSS_REVIEW checks=623 failed=0` | 0 | 21.09 |
| church | `--church-check` | `ENDLESS_CHURCH checks=6 failed=0` | 0 | 100.81 |
| night | `--first-night=0 --first-night-check` | `FIRST_NIGHT_CHECK checks=61 failed=0` | 0 | 19.26 |
| town | `--town-check` | `TOWN_FLOW checks=29 failed=0` | 0 | 14.16 |
| glutton | `--glutton-check` | `ENDLESS_GLUTTON checks=11 failed=0` | 0 | 13.78 |
| rendered | Rendered full flow | `ENDLESS_FLOW checks=359 failed=0` | 0 | 146.89 |

All times are runner-reported seconds including any wait for slots. The temporary CA override and isolated run folders were removed after copying evidence. No raw frame sequences retained.
