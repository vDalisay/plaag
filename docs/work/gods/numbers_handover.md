# Damage numbers in Endless

15 December 2026 · gods-numbers · uncommitted for Opus

## What changed

A street hit opens a 0.35 s window for that person. A Swipe anywhere in the sum gives it 23 px bone type (f4e6c3) alongside the usual 18 px. The font, dark rim, 20 px rise and 0.7 s lifetime stay. Resisted sums keep the sage decimal style and 0.8% threshold. In a press a Swipe can take a nearby ordinary number's place. At 24 live numbers the oldest goes first.

I included Prey as small enemies. Siege wear measures a machine and stays. The Exterminator HUD bar, Journeyman's bar under the emblem and the house Bite effect stay.

## Files

Code paths below start in `scripts/`.

| Files | Change |
|---|---|
| components/infection_component.gd | Report positive chunks before death from bite, catch_plague and apply_direct, plus ongoing gains. Attribute shared hits to the bearer. Retire the bar group and timers. Keep bitten for gameplay. |
| modes/endless/crowd_infection.gd | Renew the life ID to separate consecutive people on one meter. Forward the bearer. |
| ui/world_overlay.gd | Sum by life before formatting. Keep the last impact through death or reuse. Select Swipe emphasis and enforce limits. Remove small bars, skulls, flicker and the extra canvas. |
| ui/hud.gd, ui/settings.gd | Disconnect the duplicate Bite input and describe all street hits. |
| ui/crowd_strips.gd and its .uid, ui/cut_bar.gd | Remove the obsolete batch and update remaining uses in comments. |
| modes/endless/crowd.gd | Remove bar queries and Band fill and depth tracking. Keep figure timing, flash and the First Night's bitten count. |
| modes/endless/crowd_person.gd, modes/endless/elites/play.gd | Reuse positions for carried people, roofs, Elites and Anointed. |
| modes/endless/finds.gd | Keep one Censer hit per shared meter and report it at the bearer. |
| modes/endless/prey.gd | Drop timers and final strips. Preserve large animal effects. |
| modes/endless/church/encounter.gd, cherub_sealed.gd and forsworn_sealed.gd in the same folder | Reuse head positions and retire bar group changes. |

At the root, `GLOSSARY.md` defines Damage number and `docs/dev/vfx_contract.md` describes the current overlay. `tests/town_flow.gd` and `docs/testing.md` exercise and document mixed hits, a held victim's last hit on a reused node and the off switch. This handover records the results.

## Verification

Opus can repeat the boss HUD checks, general Endless flow, focused Town checks and staged stress probe from the worktree with Godot 4.6.3, one job at a time.

```powershell
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check run_checks -LockWaitSeconds 600"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-check','--seed=43') -LockWaitSeconds 600"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check endless -TimeoutSeconds 200 -LockWaitSeconds 600 -Arguments @('--endless-check','--town-check','--seed=43')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check endless -TimeoutSeconds 200 -LockWaitSeconds 600 -Arguments @('--endless-check','--town-check','--seed=43','--no-numbers')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check endless -TimeoutSeconds 200 -Arguments @('--endless-probe','--bot','--spared','--fixed-kit','--grant=manifest_tide','--rats=1000','--perf-adults=1000','--limit=18','--seed=43') -LockWaitSeconds 600"
```

All final headless runs below exited 0. Logs are under `builds/test-runs/<id>/<check>/godot.log`. Durations come from runner summaries.

| Run | Observed | Seconds | ID |
|---|---|---:|---|
| run_checks | 138 checks, including boss bar layout and layers | 1.34 | 20261215-021249-38872-5443a4f6 |
| endless | 357 checks, including Crowd pressure, Exterminators, Church fights and Harbour | 40.20 | 20261215-021254-18292-3207b486 |
| Town | 27 checks. Two Bites, one flagged as a Swipe, and plague combined on one walker. Its next life was seized and killed with direct Infection. The numbers appeared at separate positions with different emphasis. | 13.96 | 20261215-021424-26316-f0b92254 |
| Town with --no-numbers | 27 checks. Both the pending and live lists were empty. | 13.88 | 20261215-021403-37208-0c3ccb30 |
| Living Tide probe | 1,000 Adults granted. In 18 simulated seconds, 208 gain reports produced 70 numbers, peak 14 alive. No Swipe recorded on this run. | 14.05 | 20261215-021106-12480-f23b424e |
| Town with temporary Censer step | 28 checks. At 1,000 Adults, a Censer hit 68 ordinary targets in view. 68 windows opened and 24 numbers went live. | 14.43 | 20261215-021342-37952-18c47c1d |

The probe used temporary counters. The Censer step cleared the street at the end of the Town route, allowed 1,200 followers, topped up to 1,000 Adults, recruited 64 ratters in an 8 by 8 grid 2.5 m apart and fired the real Censer. It counted after one window plus 0.05 s. Both diagnostics were removed. The commands above rerun the permanent checks and probe without that instrumentation. `git diff --check` passed.

The first quick run failed reading Windows root certificates. Later runs used a temporary worktree `override.cfg` with `network/tls/certificate_bundle_override` pointing to Git's installed CA bundle, removed after each job. An early assertion ran ahead of the number window during hit-stop, so the check now waits on game time. One Town invocation failed writing stdout on a full disk and was rerun. I used NTFS compression on the ignored `.godot/editor/filesystem_cache10` in this worktree. Its content hash stayed the same. The drive lacked space to undo compression.

## Risks and review

The number uses the incoming chunk after multipliers. A finishing blow can exceed remaining Infection. Queued chunks print on impact, once. The Town check stages the Lead Rat flag. The other lane's Swipe code was left untouched. After merging Swipe, review a real Swipe mixed with Adult Bites, a lone Adult, a house, Cleanse, and legibility around the crown at 1,000 rats. Headless checks cannot establish the visual result. For the visual pass Opus can use the Town command above with `-Rendered -FixedFps -TimeoutSeconds 240` in place of its timeout and `--film-check` in the arguments. Review `town_rout.jpg` and `town_broken.jpg`. Use the separate stress probe at wide zoom for 1,000 Adults. No rendered jobs ran here.

## Art needed

None. The existing number drawing supplies the font, motion and rim.
