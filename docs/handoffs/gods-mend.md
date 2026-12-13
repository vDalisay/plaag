# Mend · 2026-12-13

Started clean at `5308dc3b` on `gods-mend`. Left uncommitted for Opus. The baseline is the merged game immediately before this change. It keeps Rings, the per-Band rules, the same native DLL and the same 336 checks on both sides.

## Seed 43

The unmodified Endless route failed 2 of 336 in 45.07 s (`20261213-150008-17988-57d0c8c9`, exit 1). Two repeats with temporary prints traced staged rat IDs, Band decisions and the death event stack. Both exited 1 with the same two failures (`20261213-150143-6060-f10e56c4`, 39.49 s and `20261213-150251-27568-41dc6420`, 39.92 s).

**Gnaws.** The check cleared people from the boss's spot. A Trebuchet barrel had left three lethal fires there. At (88.54, 13.56) on the street, 33 of the 48 staged Adults were inside 1.9 m. The spatial hash still described the preceding step. On the first tick the three patches killed 20, 8 and 5 via `FirePatch._physics_process` → `kill_followers_in_circle`. Only 15 staged Adults survived that tick. The Surge had yet to acquire the boss. Rout had taken zero. The measured peak was 15, with zero lesser-pile frames.

- In `scripts/modes/endless/check_flow.gd` the setup now uses the existing `_put_out_fires()` after the previous meals settle, before calling the Catcher. This helper retires every active fire patch in the staged Round. That restores the cleared street the encounter assumes. ADR 0017 and plan 05 give no immunity to burning ground and leave boss piles unchanged. This is a setup change only. All damage rules and assertions remain intact. With 48 staged Adults the same 1.9 m query peaked at 42 in the 1.6 s window. The check still requires strictly more than 16 and zero lesser-pile frames.

**Sailors.** The merged route brought 54 followers, 25 of them Adults, to the staged knot. The first Sailor swung at 0.33 m. The next had a rat 2.34 m away but only 0.004 blows. At 2.3 s the Band had another blow, by which point every Sailor's nearest rat was closer than 1.4 m. The next swing went to a rat 0.39 m away. Counting the whole hook reach alone raised contact from 7 to 27 at 0.3 s, yet close swings still took every available blow (`20261213-150715-8716-be134ace`, 40.57 s, exit 1, Gnaws passed).

- In `scripts/modes/endless/harbour_folk.gd` a Sailor whose Band has a blow tries to pull an Adult 1.4–4.6 m away before committing to a close swing. The nearest body could be underfoot, a Pup or the Lead Rat. A point lure claims an eligible Adult at the tested position. The previous 1.4 m search around the nearest body could select a different rat outside hook range. A successful hook pays one blow and keeps its cooldown. A failed hook still permits a close swing. The observed opening pull was 1.56 m and left zero blows. The Harbour check is unchanged.
- In `scripts/modes/endless/crowd.gd` Sailors and the Press-gang count followers they can actually reach, up to 4.6 m including close swings. Harbour Watch pikes keep 2.4 m and other fighters keep 1.4 m. The Tier rates, multiplier and cap from plan 05, break lines and Rout clocks are unchanged.

## Timing and equivalence

Within each contact cell, `crowd.gd` packs fighter positions by Band. Every fighter in a Band shares its reach. The nearest point in each nonempty group (`TownTargets.nearest_slot`, already native) gives the same answer as testing everyone until one is in range. A follower counts once for each Band it touches. Its position is read before looking up Breed, Pup and state. A rat outside all marked cells and the local Surge needs none of those calls. The native outdoor count lets a fully outdoor Colony skip individual state reads. The stable ID order, scattered exclusions and Giant positions are preserved. Every rat is considered on the same tick.

A temporary comparison ran both walks on the **same physics tick** with the same marked fighters and reaches, including the corrected Harbour reach. It compared Surge weight and every Band's follower count, weight and ordered Adult ID list before Rout. There were no differences across 465 active looks in the full flow (`20261213-151302-32616-ca4f4bf9`, 90.22 s, 336/336) or 129 active looks in the denser rendered probe (`20261213-151432-32616-317d3b47`, 50.49 s, exit 0). That probe used the 1,000 command below without `--crowd-gates`, placing recruits around the Lead Rat. Across its active looks including warmup, mean 999 followers, the old walk took **13.76 / 17.34 ms** median / p95 and the new walk **2.65 / 4.02 ms**. Its 79.54 fps includes both passes, the comparison and logging. Use the single-pass runs below for game throughput.

### Late street

The older grant-based command (`--endless-probe --god --seed=43 --perf-crowd=400 --perf-adults=220 --grant=piper,heart,skin,lash,lash,lash,sinew,mortar --start-at=600 --measure-from=608 --profile-from=608 --profile-1080 --limit=638` with the same rendered runner) peaked at only 291 people, recorded no qualifying frames and hit an unrelated `picker_ink.gd:122` polygon triangulation error (`20261213-150338-6552-a46cbd51`, 79.57 s, exit 1). The comparison keeps the Crowd full via the regular Band entrances, pauses Perk hands and outside hunts, and replenishes losses to the chosen Colony size. The probe grants Adults at the start. Replenishment counts Pups too. These are accelerated rendered stress runs, with movement and Surges under the probe's control. Each starts at minute 10, allows eight game seconds of warmup and times the next 20 at 400 or more people. Godot 4.6.3, Forward+, RTX 3070, 1920 × 1080 on the runner's private desktop. No fixed FPS and no film.

```powershell
foreach ($n in 1000,220) {
    $flags = "--endless-probe --god --seed=43 --repeatable --perf-crowd=400 --perf-adults=$n --church-rats=$n --full-crowd --crowd-gates --fixed-kit --street-only --start-at=600 --measure-from=608 --profile-from=608 --profile-1080 --limit=628"
    ./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -LockWaitSeconds 600 -Rendered -Resolution 1920x1080 -Arguments ($flags -split ' ')
}
```

All four runs exited 0. Times in ms. Crowd is the measured physics tick (`crowd.last_us`). Look includes building the grid and the rest of `_look`. Weigh isolates `_weigh_contacts`. Look and Weigh use active looks only. Crowd and Weigh show median / p95. Frame times and throughput come from `STREET_PROFILE`. Runner seconds include any slot wait.

| Adults granted | Run | Runner s | People mean | Adults mean | Frames | fps | Frame p95 | Crowd | Look median | Weigh (looks) |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 220 before | `20261213-150601-33276-f7664981` | 50.40 | 442 | 203 | 2,312 | 115.51 | 14.90 | 3.31 / 8.06 | 5.14 | 3.02 / 5.05 (93) |
| 1,000 before | `20261213-150511-33276-3edd4024` | 49.42 | 443 | 990 | 2,295 | 114.57 | 15.49 | 2.23 / 9.15 | 8.70 | 6.53 / 12.26 (94) |
| 220 after | `20261213-151617-15352-39156813` | 49.48 | 441 | 198 | 2,134 | 107.83 | 15.80 | 3.56 / 6.52 | 3.51 | 0.74 / 0.94 (91) |
| 1,000 after | `20261213-151527-15352-5084c17e` | 49.21 | 442 | 989 | 2,346 | 117.18 | 14.34 | 2.28 / 6.48 | 4.74 | 2.09 / 2.64 (93) |

Both sizes cleared 90 fps on average. Throughput fell at 220 despite the cheaper pass. These are separate real-time runs. Movement, hostile density, worker completion and other frame costs vary. At 1,000 the mean marked cell count on active looks was 49.9 before and 49.3 after. The median frame interval on active looks dropped from 20.86 to 16.67 ms, compared with 10.91 to 10.85 ms on physics ticks without a look. Overall frame p99 went from 25.74 to 18.47 ms. **There is still a periodic cost and the dense 1,000-rat pass is above 1 ms.** The current version keeps one exact snapshot for the whole fight. For a further reduction I would batch per-Band contact inside ColonySim. No native files or DLLs changed. A standalone `git ls-remote` for the missing godot-cpp build dependency could not reach GitHub from the sandbox.

I also tried one packed list for an entire Band. It took 2.47 / 3.23 ms at 1,000 (`20261213-151912-30012-7f4cfe2b`, 121.82 s, 96.62 fps) and 0.54 / 0.73 ms at 220 (`20261213-152114-30012-cf063a47`, 50.11 s, 107.54 fps). Both exited 0 with the same commands. I kept the per-cell version for the larger fight.

Each test's logs are in `builds/test-runs/<run>/<route>/godot.log` (`run_checks` for quick, `endless` otherwise). Temporary `Time.get_ticks_usec()` readings bracketed the two functions. The timing runs wrote those samples under the run's private `endless/appdata/Godot/app_userdata/Plaag/mend.json`. Its first array holds process frame number, Adults, followers, Crowd µs, Look µs, Weigh µs, active flag, cell count and Surge flag per physics tick. The second pairs process frame numbers with the probe's frame intervals. Negative timings mark ticks with no look. All diagnostic code was removed.

## Final checks

These use the existing PowerShell runner. Every job ran serially with isolated data and Dummy audio, and rendered probes used the private desktop. For the sandbox's Windows certificate issue, a temporary local `override.cfg` pointed `network/tls/certificate_bundle_override` to the installed CA bundle from `python -c "from pip._vendor import certifi; print(certifi.where())"`. It was removed in `finally`. No error filters changed.

```powershell
./tests/run_tests.ps1 -LockWaitSeconds 600
$base = @('--endless-check','--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -LockWaitSeconds 600 -Arguments $base
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -LockWaitSeconds 600 -Arguments ($base + '--town-check')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -LockWaitSeconds 600 -Arguments ($base + '--surge-check')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -LockWaitSeconds 600 -Arguments ($base + '--harbour-folk-check' + '--area=harbour')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -LockWaitSeconds 600 -Arguments ($base + '--areas-check')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -LockWaitSeconds 600 -Arguments ($base + '--areas-check' + '--area=countryside')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -LockWaitSeconds 600 -Rendered -Resolution 1920x1080 -FixedFps -Arguments ('--endless-check --seed=43 --harbour-folk-check --area=harbour' -split ' ')
```

| Route | Passed | Runner s | Run |
|---|---:|---:|---|
| Quick | 138/138 | 8.69 | `20261213-152215-27356-d71e3ae4` |
| Endless | 336/336 | 41.13 | `20261213-152224-27356-bc9389d6` |
| Town | 14/14 | 13.76 | `20261213-152305-27356-f5849371` |
| Surge | 4/4 | 11.20 | `20261213-152319-27356-0b3f8d33` |
| Harbour folk | 14/14 | 10.72 | `20261213-152330-27356-8e19890c` |
| Areas, Town to Harbour | 52/52 | 12.76 | `20261213-152341-27356-49ba4627` |
| Areas, Countryside to Abbey | 53/53 | 64.46 | `20261213-152353-27356-de2cb3f5` |
| Harbour folk, rendered | 14/14 | 81.18 | `20261213-152502-34436-9e513949` |

All eight exited 0. In the actual Town Round the accelerated clock and granted Adults called the Watch at 3.02, pikemen at 4.51 and men-at-arms at 10.16 Town minutes. Holding the thin Surge scattered 16 and lost 14 to Rout. In the second attempt 24 scattered before release. Of those, 21 lived past the deadline with no Rout deaths. With 200 Adults, local weight 121 broke the line of 80. The pointed Surge check passed. The rendered Harbour Round exercised the Fishwife lure, the Sailor knot and successful hook, then the Watch's Cordon broke at 4 of 22 killed.

## Left for review

- The remaining contact cost is above the 1 ms guide at 1,000. The 1080p timings are for Town. There was no separate thousand-rat Harbour timing. A ready hook checks packed Adult positions until it can claim one. The Press-gang uses the same reach and hook preference as Sailors. Check that balance in ordinary play.
- The picker triangulation error from the discarded pilot remains outside this lane. No art, manual input review or tuning was done. No new poses or assets are required by Mend.
