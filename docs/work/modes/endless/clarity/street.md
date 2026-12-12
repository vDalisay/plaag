---
type: handoff
title: Late Town pressure, walls and frame times
description: Live Cordon dispatch, a crowded Executioner pursuit, and two repeat measurements of the 45 m street walk.
---

# Late Town pressure, walls and frame times

12 December 2026 · Godot 4.6.3 stable · Windows x86-64 · Vulkan Forward+ · GeForce RTX 3070

Checks ran in the linked worktree. All runs used the isolated project runner with a 600-second slot wait, disposable saves and dummy audio. Rendered checks ran at 1920 × 1080 on the runner’s private desktop. Run folders are under `builds/test-runs/`. Durations use the creation and last update of `endless/godot.log` and exclude waiting for the runner. Unless marked as failed, all runs exited with code 0 without warnings. The two local game libraries stayed unchanged during this cycle. Their SHA-256 prefixes were `42E01955` for template_debug and `4A1F33C3` for template_release.

## A way past the Watch

The Crowd now considers the actual standing ranks, the same body clearance the Lead Rat encounters and the walkable line along each direction. A closing Cordon alone is enough to prompt that check. Ordinary hostile Bands still wait once for 0.6 seconds if every direction is blocked. With a last exit to spare, the director excludes approaches facing it. Without an eligible entry the send waits before borrowing credits. Timed pressure and the Cordon’s own orders keep their schedules.

On Town seed 43 at 29.4 seconds, the pressure check formed 15 Guards. For this comparison 12 of them briefly stood at the minimum Cordon radius of 3.2 m around the Lead Rat at x 40.73, z 13.61. Moving the east Guard away opened a gap.

| Case | Result | Run ID |
|---|---|---|
| Earlier lane selection | Both arrangements returned the same unrestricted result. | `20261212-014517-29748-0ba7028c` |
| Revised lane selection | The closed ring selected a deferral. With one opening the Crowd reserved the eastward direction. | `20261212-014622-37724-8632a17a` |
| Actual dispatch | Sending four Guards with the lane reserved returned false. Credits stayed at 8.39617. After the staged positions were restored, the Cordon broke on four deaths as usual. The flow passed all 299 checks including the temporary ones. | `20261212-014800-9912-219ace21` |

The dispatch result confirms the purse stayed intact on a declined send. This case did not compare the same send without a lane reservation. These three headless checks took 35.6, 35.7 and 36.9 seconds. The map-specific staging was removed.

## Around a corner with the Executioner

The rendered pursuit on seed 57 started at 480 seconds with the typical kit and 999 followers. It settled the streamed district first, let the Lead Rat run up to the nearest street and turn east, then watched the Executioner follow. Health replenishment was enabled. The Lead Rat took no wounds. The Colony lost 119 followers. The Executioner covered 35.8 m east from the Square and came within 11.98 m of the Lead Rat after 10.7 seconds. The 35.4-second route passed in `20261212-015254-12160-22f3ac36`.

Temporary counters sampled outdoor followers in the navigation field roughly every quarter second. Of 39,974 position samples, 3,427 had a blocked cell within 0.75 m along a cardinal axis. In 151 samples, representing 39 distinct rats, this was true on both axes. No sampled outdoor follower occupied a blocked cell. Across the route 913 distinct followers crossed the line 28 m east of the Square’s centre. The Executioner occupied no blocked cell in 42 samples. All 168 view-corner samples had loaded paving. These samples cover one pursuit and can miss a brief collision between observations.

## Two 10-second street laps

The unpinned profiler in `20261212-013750-9324-184b1a19` used the ordinary gates and a changing view near 41 m. Over 20 seconds it recorded 109.37 fps and a 15.64 ms 95th percentile frame. The Crowd’s 95th percentile physics callback took 5.17 ms, rendering CPU 1.88 ms, GPU 3.78 ms, streaming 0.94 ms and weapons 0.32 ms. These timings overlap. A separate instrumented 45 m walk in `20261212-013953-18388-9e2f6dee` put the largest share of the Crowd callback in street walking and decisions. In the busiest intervals the fire checks alone took about 0.5 ms per physics tick.

The Crowd now reads imminent Volley centres once per tick, skips the hazard search when there is no lasting fire and asks for a nearby rat only when a person needs a target to steer or swing. The ordinary aim, warning and movement timings are unchanged. During the first rerun, `20261212-014712-2220-3ad625d7`, the stress driver inserted extra people into a Cordon that had no slots for them. They kept asking for orders after their host had gone. That run failed and its timings are excluded. The stress driver now excludes Bands with a host when topping up the Crowd.

The following pinned checks used the same Town seed 43, 45 m camera, minute-20 start, live sites, uncapped presentation and two square laps. Each run passed four checks. The fixed view and scripted population top-ups differ from the unpinned profiler.

| Run ID | Lap | fps | 95th percentile ms | Followers at end | Crowd at end | Mean visible people |
|---|---:|---:|---:|---:|---:|---:|
| `20261212-013857-3956-80a5f934` before | 1 | 72.67 | 27.16 | 999 | 381 | 432.1 |
| | 2 | 63.38 | 29.56 | 1,002 | 387 | 314.4 |
| `20261212-015046-17276-b424aec7` after | 1 | 95.21 | 22.09 | 999 | 460 | 438.4 |
| | 2 | 106.09 | 17.89 | 1,004 | 430 | 415.3 |
| `20261212-015602-8320-d1e34037` repeat | 1 | 91.80 | 19.78 | 999 | 451 | 442.2 |
| | 2 | 63.21 | 32.58 | 999 | 419 | 417.9 |

**Sustained 90 fps remains open.** Compared with the earlier pair, the first corrected pair gained 22.54 and 42.71 fps, with 95th percentile times down 5.07 and 11.67 ms. The repeat gained 19.13 fps then lost 0.17 fps. Its 95th percentile times fell 7.38 ms and rose 3.02 ms. Including setup, the runs took 41.9, 42.3 and 44.3 seconds.

These are directional comparisons. The corrected top-up changes who can enter. Crowd composition, visible people and travel distance varied between laps. The runner serialized jobs in this worktree. Another Godot process on the computer was observed close to the first corrected run and during the repeat’s warm-up. Only the timing game was present at the observed samples between 02:56:28 and 02:56:40 CET. The repeat ended at 02:56:47. The numbers do not isolate a speedup from one code change.
