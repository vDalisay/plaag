# The Lead Rat's Whip and the feel

16 December 2026 · gods-fb3a · uncommitted for Opus

## Lane A status

All six gameplay changes are in place. Both native DLLs were rebuilt. All seven required checks passed on the final gameplay code. The rendered takes cover both cameras, the shortened gnaw, both lashes, a miss, the deal, the ring, the numbers and the bars. The fixed late street comparison and the real-time laps are complete. No requested gameplay check, take or measurement is outstanding.

The export wrapper still reports a Windows root certificate error. It finished writing the pack, and that pack passed both fixed runs and the real-time run. I did not test a physical pad, the owner's Steam executable or their saved settings. Pad events were injected through Godot. Opus still owns the lash drawing, the new entry plate and the rebuild and review on gods after the lanes merge.

## What the camera and numbers were doing

I traced the clamped goal, focus, speed, hold and snaps while recording the original game. All run IDs below are directories in `builds/test-runs/`. Look in `<id>/<check>/godot.log` for the trace and `<id>/summary.txt` for the runner result. Times include waiting for the shared lock.

* Shire, `20261215-231320-52920-a11061a1/shire/shire/03_conga_03_1280x720.jpg`, 88.39 s. The rat ran east at 6 m/s with a gap of 1.06–1.09 m near frames 516–528, about 27 px on the 28 m view.
* Round, `20261215-231449-49284-31797a6a/endless/f000090.jpg`, 43.97 s. The seed 43 bot ran at 6 m/s. At frame 84 the gap was 0.98 m on the 13 m view. Both routes passed. In both, hold was zero while running. The setup snaps did not repeat in motion. At speed the small gap changed very little, which could feel locked. The shared follow now eases at 4/s. Pixel rounding only affects placement. Holds, punch, shake, lunge and teleport snap keep their own paths.
* The same Round frame shows a faint +20% to the left of the crown on pale ground. The default switch was on. The 23 px bone Swipe had a parchment halo (`UiKit.OUTLINE`) and faded out. The 18 px swarm numbers also waited 0.35 s, combined hits, suppressed neighbours and dropped small resisted hits. The old short fan often missed. This reproduces a visibility problem without a settings change. The Steam release script uses git rev-list --count. The first-parent revision with count 1277 is `1c25672b`. Its overlay, settings, HUD, UI kit, native DLLs, infection, Swipe and camera sources match the baseline here. I did not read the owner's save or run the Steam binary, so their saved preference is unknown.

## Files and decisions

* `scripts/game/follow_camera.gd` changes the time constant for both views.
* `scripts/modes/endless/shire/shire.gd` sets 0.5 s to enter, one third of a second to heal, and 0.03 s between bites. `shire_check.gd` in the same folder checks the new duration and samples the film more often. Opus owns the plate.
* `scripts/components/bite_component.gd` remembers the last horizontal side (right at spawn). A Glutton locks the opposite direction for the return and samples fresh positions from its current feet 0.15 s later. One successful beat still emits one bit signal for Rage, even with two successful lashes. `scripts/modes/endless/colony.gd` keeps the Perk additions, beat and damage. Normal bulk in code is 1.0. Each extra point adds 0.62 m length and 0.40 m width. `scripts/game/lead_rat.gd` uses that side for the eyes and renews the Surge mark. The Endless subclass already steps the Swipe after movement.
* `native/src/street_strikes.cpp` and `.h` test the strip at each person's feet, keep the eligibility tests and send each native hit straight to the overlay before retirement. The setup signature stays compatible with the adjacent lane's StreetArms. `native/src/area_sheet.cpp` and `scripts/vfx/vfx_recipes.gd` place and scale the existing TEETH cut along the strip. Other claw effects retain their arcs. Rebuilt `bin/plaag_native.windows.template_debug.x86_64.dll` and `bin/plaag_native.windows.template_release.x86_64.dll` with `native/build.ps1 -Target both` using the checkout's existing godot-cpp headers and libraries copied into this worktree.
* `scripts/modes/endless/first_night/first_night.gd` teaches the side Swipe. Its sibling `check_night.gd` approaches from the correct side. `tests/glutton_flow.gd` exercises the strip edges, vertical movement, growth, turn during the delay and single Rage credit.
* `scripts/modes/endless/picker.gd` accepts left click, Space, Esc and pad A/B for haste. It consumes those presses during the deal and exit. The HUD opens pause only on unhandled input. Outside the deal Esc still disarms lock/banish or backs out of the Murder's flight choice.
* `scripts/vfx/vfx_areas.gd` keeps a single Surge mark between physics ticks. In-range Colony hits kick its displayed radius by 8% for one 12 fps pose with 0.12 s between starts. The actual reach never changes. Damage numbers can be switched off independently.
* `scripts/components/infection_component.gd` distinguishes the town's own kills from Colony hits for the ring. It and `scripts/modes/endless/crowd_infection.gd` retire the old per-life window key. `scripts/modes/endless/siege_engine.gd` reports each wear increment and removes the bar query.
* `scripts/ui/world_overlay.gd` drops both street bars, retains boss emblems and leaves the top HUD alone. It uses 128 reusable slots, evicts oldest first, and submits all visible glyphs together from a single cached sheet of existing font and outline draws. Numbers show the amount without the old plus and percent signs. Small values use decimals or <0.1. The Swipe keeps the larger bone type with the game's dark ink rim. Nearby hits spread out. The pop settles from 122% through 108% to full size, rises 0.6 m in 0.6 s and cuts away. Reduced motion skips the overshoot.
* `tests/town_flow.gd`, `docs/testing.md` and `docs/dev/vfx_contract.md` check or describe the new behavior. `scripts/ui/cut_bar.gd` and `scripts/ui/hud.gd` correct comments on the bars. The glossary already agrees. This file records the evidence.

## Rendered evidence

The temporary camera trace and staged Glutton film driver are removed. Stills are under `builds/test-runs/20261215-235523-37556-2cfdb67a/endless/` (216.20 s including the lock, exit 0). The earlier staging run at `20261215-232452-31756-573064f0` took 213.91 s and also exited 0. The driver used the real Glutton route with seed 43, Cannibal granted, the rat invulnerable and the clock for hands held back. It ran right, stopped, held Surge at its feet and recruited ratters on both sides. It set bulk to 1 then 3 and advanced the next beat to 0.1 s away. These are staged contacts, not a paced run.

* `follow0.jpg` through `follow5.jpg` show the camera trailing. At 6 m/s the gap grew from 0.67 to 1.39 m at fixed 30 fps (0.23 s).
* `whip1_02.jpg`, `whip1_04.jpg`, `whip1_07.jpg` show a hit for 21 on the right, the ring's outer edge moving from about 327 to 353 px from centre and back. Compare `whip1_19.jpg` and `whip1_21.jpg` for the cut-away.
* `whip3_05.jpg`, `whip3_08.jpg` and `whip3_10.jpg` show the two directions. See ticks 359 and 368 for the right and left contacts of the same beat. A return from a preceding beat also hit left at tick 354. The ring stayed on cooldown at 359. `pack09.jpg` shows individual 5s beside the larger Swipe after adding 35 Adults and eight ratters.
* During a real deal, W kept haste at 1 and Esc set it to 2. Both left the picker visible, closing false and pause closed. See the DEAL log and `deal87.jpg`, `deal4194305.jpg`.

The final Shire film is in `20261215-234452-54148-23d9d4a8/shire/shire/`. Compare `03_conga_03_1280x720.jpg` with the original eastward walk. The rat is now roughly 38 px ahead of centre. Frames `23_bite_pits_00_1280x720.jpg` through `30_bite_pits_07_1280x720.jpg` show the shortened gnaw with the old plate.

The follow-up Glutton take in `20261216-023316-49564-76217f08/endless/` used the same staged route. It passed 13 checks without warnings. The driver was temporary.

* `miss.jpg` shows the right cut with zero targets and zero numbers. In `no_numbers.jpg` a recruited ratter took a Bite while Damage numbers was off. The ring kicked out, and the pool stayed empty. With numbers back on, submitting amounts 1 through 129 in one frame left 128 slots starting at 2.
* During the deal I reset haste between input pairs and sent a fresh press and release via `Input.parse_input_event`. W, right click and pad X kept it at 1. Left click, Space, Esc and pad A and B each set it to 2. All eight left the picker dealing, visible and open with pause closed. See the eight DEAL lines.
* `journeyman_siege.jpg` shows a Doctor Journeyman after the two-second arrival ward, a mustered trebuchet and separate 8 and 7 from a staged Bite and wear increment. The shield remains. Neither figure has a bar. `boss_hud.jpg` shows the Executioner with his top bar and a hit for 34. I moved him into view, cleared the arrival announcement and set his meter to 16 before the hit.

## Checks

Runs used Godot 4.6.3 through `pwsh -NoProfile -Command "./tests/run_tests.ps1 ..."`, one at a time with `-LockWaitSeconds 600` and a 320 s execution limit except for the noted repeat, private user data and hidden rendered desktops. I used the temporary Git CA bundle override. PASS means exit 0. For the Endless rows use `-Check endless -Arguments @('--endless-check','--seed=43',...)` and the indicated extra flags. For Shire use `-Check shire` with `--shire-reached=pits` plus either `--shire-check --shire-reveal` or `--shire-film=conga,bite`. All films used `-Rendered -FixedFps -Resolution 1280x720`. The two baseline films were `--shire-film=conga` and `--endless-probe --god --bot --seed=43 --frames=200 --limit=8`.

| Route | Checks | Runner result and elapsed time | Run ID |
|---|---:|---|---|
| `run_checks` | 138 | PASS run_checks 60.04s | `20261215-231918-26928-a2347f0b` |
| `--glutton-check` | 11 | PASS endless 121.25s | `20261215-232020-42324-77410bbc` |
| `--town-check` | 28 | PASS endless 147.03s | `20261215-232222-35728-f498c0c9` |
| `--seed=43` | 357 | PASS endless 151.45s | `20261215-232827-53684-2eb975ca` |
| `--boss-review` | 522 | PASS endless 130.82s | `20261215-233100-8876-b23531dc` |
| `--first-night=0 --first-night-check` | 61 | PASS endless 188.56s | `20261215-233311-57196-9f42e7cf` |
| `--church-check` | 6 | PASS endless 82.30s | `20261215-233621-23700-da94d6ca` |
| `--area=pits --pits-hunt-check` | 30 | PASS endless 170.70s | `20261215-233745-55852-40803417` |
| `--rites-check --wrath-check` | 72 | PASS endless 38.05s | `20261215-234036-50004-eb2629e0` |
| `--town-check --no-numbers` | 28 | PASS endless 138.58s | `20261215-234115-54196-ddab392a` |
| `Shire check` | — | PASS shire 75.91s | `20261215-234335-53704-79f09c0f` |
| `Shire film` | — | PASS shire 273.15s | `20261215-234452-54148-23d9d4a8` |
| `release_pack` | — | FAIL release_pack 78.34s | `20261215-234926-16632-0e2049c6` |
| `First fixed on` | 10 | PASS endless 110.20s | `20261215-235047-49124-eef41043` |
| `First fixed off` | 10 | PASS endless 116.13s | `20261215-235238-45260-23671ec2` |
| `Final film (staging only)` | 0 | PASS endless 216.20s | `20261215-235523-37556-2cfdb67a` |
| `Final run_checks` | 138 | PASS run_checks 19.23s | `20261215-235901-54932-05b3fd97` |
| `Final Town` | 28 | PASS endless 62.95s | `20261215-235921-46128-f15bcb8f` |
| `Final Glutton` | 11 | PASS endless 101.06s | `20261216-000026-23072-ea7fc611` |
| `Final release_pack` | — | FAIL release_pack 26.12s | `20261216-000209-41472-6d3c3744` |
| `Final fixed on (timeout)` | — | FAIL endless 386.74s | `20261216-000238-49464-a42d9b44` |
| `Final fixed off` | 10 | PASS endless 326.47s | `20261216-000906-11076-eb7b0850` |
| `Final fixed on (repeat)` | 10 | PASS endless 171.59s | `20261216-001434-50428-4a7fad21` |
| `Final --seed=43` | 357 | PASS endless 38.50s | `20261216-022637-30064-d7bc3cf2` |
| `Final --boss-review` | 522 | PASS endless 19.08s | `20261216-022716-49932-36d1391e` |
| `Final --first-night=0 --first-night-check` | 61 | PASS endless 52.41s | `20261216-022736-54884-ed4a9a26` |
| `Final --church-check` | 6 | PASS endless 12.97s | `20261216-022829-48240-92b45290` |
| `Final --area=pits --pits-hunt-check` | 30 | PASS endless 13.34s | `20261216-022843-55948-ab8ed3bb` |
| `Final --rites-check --wrath-check` | 72 | PASS endless 17.60s | `20261216-022857-55636-b92b7908` |
| `Final --town-check --no-numbers` | 28 | PASS endless 13.62s | `20261216-022916-57296-b3529c7f` |
| `laps_late` | 5 | PASS endless 58.92s | `20261216-022937-44240-dbe3e820` |
| `Follow-up film, first staging` | 10 | PASS endless 39.99s, 1 warning | `20261216-023040-50412-6a423a6f` |
| `Follow-up film, during arrival ward` | 12 | PASS endless 32.79s | `20261216-023159-22928-43719de1` |
| `Follow-up film, after arrival ward` | 13 | PASS endless 38.28s | `20261216-023316-49564-76217f08` |

The Shire check observed 0.57 s from pressing Surge to detecting the break, including input and frame sampling. It opened the Pits at step 2, returned to the Shire, entered and left the Nest, then entered First Night. The progress calculation itself uses 0.5 s.

The first follow-up driver reused a pressed event for release in the same frame. Godot warned once. Both retakes used separate event objects. The second caught the Journeyman during arrival protection. Waiting for the ward to end confirmed that a damaging hit prints. I deleted 122 spare captures from my runs, retaining the 32 cited frames. C: had over 19 GiB free after cleanup.

## Late street cost

I used the runner arguments from `docs/work/gods/perf/perf_run.ps1` for `pack` and `laps_late_fixed`. Use the same staged exe twice with `-Check endless -PackedEndless -Godot <pack>/release_pack/Plaag.exe -Rendered -FixedFps -FixedFpsRate 144 -Resolution 1920x1080` and `-Arguments @('--endless-check','--rites-check','--street-laps','--seed=43','--fixed-laps','--late-build')`. Add `--no-numbers` to the array for the control. This preset requires 1080p and advances a fixed simulation. These timings describe matched workloads, not live-play FPS. Each lap had 1,440 frames, 600 ticks, 660 followers, 437 or 438 Crowd at the finish and no missed population targets.

| Final lap | Hit reports per frame, mean / peak | Spawn + batch CPU per frame | Draw calls on / off | Frame p95 on / off | Signature both |
|---|---:|---:|---:|---:|---:|
| 1 | 47.87 / 462 | 0.095 + 0.354 = 0.449 ms | 2032 / 2031 | 13.28 / 12.67 ms | 92936960 |
| 2 | 100.98 / 840 | 0.192 + 0.387 = 0.579 ms | 2139 / 2138 | 18.75 / 17.25 ms | 2727023946 |

The mean costs are `number_spawn` and `numbers` in LAP_COUNTERS group=all. They cover insertion after the setting check, projection, formatting and batch submission. They exclude the common hit reporting path, Surge, and GPU execution. Whole-frame means from RITES_STREET rose by 0.43 and 0.81 ms respectively. One pair cannot isolate small changes in machine load. The first implementation averaged 0.591 and 0.796 ms in those counters, including repeat submissions between physics and idle. The final version redraws numbers on one shared canvas after the camera update and formats only visible survivors. The other HUD callbacks can redraw independently.

I also ran the same release pack with numbers on using the `laps_late` arguments, omitting `--fixed-laps`, `-FixedFps` and `-FixedFpsRate 144`. At 1080p on the RTX 3070 with 660 followers, lap 1 ran at 150.16 FPS (11.80 ms p95, 1,502 frames) and lap 2 at 138.47 FPS (12.70 ms p95, 1,385 frames). These are ten-second real-time samples. The population and frame counts vary, so I used the fixed pair above to measure number cost.

The two export jobs each logged the Windows root certificate store error and the runner returned 1 even with the worktree override. Both completed savepack and staged the release files. The final staged release DLL and the working DLL have SHA-256 `4E8D850BAA233A16017BBF966967CE7886A9FCA68CF437D77577E78828A07677`. I restored the private pack's application override after adding the CA setting for replays. The first final on run timed out at 320 s during heavy contention (lap 1 GPU p95 354 ms). The repeat allowed 650 s. Only the completed matched pair above is used. Free space on the shared drive temporarily fell below 10 GB, reaching about 4.7 GB despite less than 1 GB of local run output. I cleared superseded captures and the first pack binaries from my own run folders. It recovered above 18 GB.

## Risks and Opus review

* Hits use the incoming chunk after multipliers, including finishers that exceed remaining Infection. Passive plague gains still report per step. At peak load more than 128 reports can arrive before a draw. The oldest disappear early or before presentation, and dense hits can overlap. No hits are summed. Normal unpressured lifetime is 0.6 s.
* The final rows include the presentation optimization and the explicit extra-bulk condition. The temporary film drivers are gone. Only Glutton and Town gained permanent test changes under `tests/`.
* On gods, rebuild both DLLs after merging the native lanes. Repeat the requested seven rows plus Glutton, Town with and without numbers, the Shire check and the fixed late pair. Look at a wide street, a lone Adult, a missed Swipe, a turn between Glutton lashes, the shield on a Journeyman, siege wear and the top boss bar. Check the new lash beside warnings and the new entry plate with short holds and releases. Verify A/B haste with a pad.

## Art needed

Opus should replace the existing curved teeth cut with the Whip's long thin claw stroke. **Start** at the Lead Rat's near flank, **middle** at full extension across the townsfolk beside him, **end** at the far tip with the root gone. Mirror left and right. Read the struck strip on a miss as well as a hit. It starts at the rat's centre and reaches 3.5 m, 1 m wide. **Glutton** needs the same poses at 4.74 × 1.8 m at bulk 3, up to 6.48 × 2.92 m at test bulk 5.8 before reach Perks. The second side starts while the first is ending. The two directions and the crown must stay distinct. The Shire bar is already in Opus's lane.
