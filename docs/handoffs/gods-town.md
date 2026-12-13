# Town answers strength · 2026-12-13

Branch `gods-town`, clean start at `6e6949e8`. Changes left uncommitted for Opus. This implements the behaviour in ADR 0017 and the Town section of plan 05.

## What changed

| File | Change |
|---|---|
| `data/endless/pressure_ladder.tres` and the Harbour, Pits, Countryside and Abbey ladders | Each rung owns its Tier and break line. The Abbey overrides the rates for its three Tiers. |
| `scripts/modes/endless/pressure_ladder.gd` | Owns the default blows per Tier and starts an early Band's selection ramp at its actual arrival. |
| `scripts/modes/endless/pressure.gd` | Compares the clock with Colony weight, calls the next Hue and Cry, and offers the early Tier to ordinary draws, Feasts, Cordons and Vigilance purchases. |
| `scripts/modes/endless/breeds.gd` | `colony_weight()` uses the native Adult counters by Breed and the Giants already grown. The same weights drive local fights. |
| `scripts/modes/endless/crowd.gd` | Band data for Standards, retinues, contact, independent blows, the local Surge, Rout and losses. |
| `crowd_minds.gd`, `harbour_folk.gd`, `elites.gd` in the same directory | Fighters consult their own Band. A successful boathook pays for its swing. Helpers called by an Elite use the Area's ordinary hostile Band constructor. |
| `dev_menu.gd` | F9 shows weight, clock Tier and highest Tier coming. Adding rats refreshes weight immediately. The next street tick after closing can call the next Tier. |
| `check_flow.gd`, `tests/town_flow.gd` and its UID | One opt-in branch of the existing Endless route exercises the staircase and both responses to a Rout, breaks a line, Feeds and checks Breed weight. |
| `GLOSSARY.md`, `docs/plan/contrast-and-pressure.md`, `docs/plan/05-sworn-abominations.md`, `docs/testing.md` | Updated Tier and Rout, pressure and tuning notes, and the two Town commands. |

No changes to the Perk dealer, the Vigilance purse, WANT, RATE_WANT, Volleys, native code or DLLs. The installed debug extension ran the checks. No native build was needed.

## Decisions and limits

- The first rung waits for its clock time. The Abbey's three rungs are already due at zero. A call at 1.5 times the current line survives subsequent losses. The existing cap, placement retries, Hourglass and encounter gates still apply. The Tier enters the draw when its Hue and Cry succeeds. No second advance until the clock catches up.
- Older rungs retire on their original schedule. An early Tier can overlap the usual three and a fading rung. Individual residents still use the clock. Their separate contact component has no Band. Tier 0 carries no Standard, spends no blows and offers no line to break.
- Retinues use the Watch, Harbour Watch, Pit Watch, flail-men or Abbey Guard respectively. The flail-men are the middle ranked fork line matching the Countryside escort. An Elite travelling with a Band leaves its Tier alone. Summoned helpers use the local default, the mob in Town. The Elite's own cast and the specialist attacks keep their existing rules.
- The Standard compares total weight with the line. Breaking uses outdoor Adult weight within 3.2 m of the Lead Rat during Surge. **Bulk ≥ 2.1 works on Tiers 1–3 only**, including without Surge. A Giant contributes 10 at its own position. Knotted Giants retain their count at the Rat King's position.
- At the Crowd's five looks per second the native follower hash rejects empty stretches. A grid of fighters then lets one pass over stable follower IDs count contact within 1.4 m of any member, 2.4 m for Harbour pikes. Each Band counts a follower once, even in overlapping ranks. Two Bands touching it can both count it. Pups count for blows only. Giants contribute weight but do not spend a follower slot.
- One blow is ready on arrival. The refill multiplier is followers divided by ten, clamped to 0.3–3. Each Band banks at most a second at its current rate, with room for at least one blow. A wind-up spends a blow even on a miss. Ordinary swings can hit multiple rats. Telegraphs aimed at the Lead Rat retain their own cooldowns and can also catch followers.
- A ranked Tier 3+ Band times continuous outmatched contact during Surge. Losing contact, reaching half the line or releasing resets it. At 1.5 s the Adults still on that Band run 12 m out from its living middle using native point lures. They cannot Bite or Feed while running. The recall clock follows the street, pauses with the Hourglass and checks release every physics tick. Each survivor still out at 2 s dies at its own position via `kill_rat` and `colony.settle()`. Other attacks can kill a rat before or after recall.
- The native sim accepts up to 64 concurrent lures, shared with the Piper and other effects. It declines already claimed Adults. A single default Rout is below 40 Adults, but overlapping Routs or other lures can exhaust that pool. Excess Adults stay in the fight. Contact is sampled, so a very brief touch between looks can be missed.

## Real Round, seed 43

The Town check advances the Area clock in the starting street, protects only the Lead Rat, holds hands, unrelated hunts, Church appearances and ordinary arrivals, and clears the announced Bands between samples. These are accelerated encounters with granted Adults. The ladder, toast, movement, Bites, damage, deaths and Feed all run in the actual Round.

| Town minute | Weight | Clock Tier | Coming Tier | Observed Hue and Cry |
|---|---:|---:|---:|---|
| 3.01 | 0 | 2 | 2 | Mob |
| 3.02 | 26 | 2 | 3 | Watch, with ratters and mob still eligible |
| 4.51 | 26 | 3 | 4 | Pikemen only once the clock reached the Watch |
| 10.01 | 26 | 5 | 5 | Fire Watch |
| 10.16 | 200 | 5 | 6 | Men-at-arms |

At minute 10 the check placed fresh 15-person Bands of men-at-arms with the same line of 80, six metres out for the pointed Surges and three metres out for the moving Lead Rat. Each thin attempt began with 26 Adults. The full attempt began with 200. Loss rates below are observed ordinary kills divided by the entire encounter in game seconds, excluding Rout.

| Action | Observed result | Ordinary losses per Band |
|---|---|---|
| Hold Surge on the Band's middle | 16 scattered at 1.97 s from input, with weight 19 overall and 16 on the Band. Mean distance from its middle grew from 2.38 to 4.14 m. None of those 16 survived. 14 died to Rout, 23 followers lost in all. | 9 from swings in 4.20 s, 2.14/s |
| Release about 0.55 s after scatter | 24 scattered at 1.52 s, weight 25 overall and 24 on the Band. Mean distance out rose from 1.92 to 3.20 m. 21 remained alive after the deadline, moving from 6.45 to 3.81 m from the Lead Rat. Zero Rout deaths, 6 lost in all. | 6 in 3.73 s, 1.61/s |
| Hold Surge round the Lead Rat and move right | Local weight 121, one fighter reeled at first contact. The line broke. | 0 through the break |
| Place ten ratters and ten of the mob together, point at each for 6 s, then release for 3 s | 10 ratters and 9 of the mob fell, 29 Pups born across the street. Both Bands were placed for this fight, including ratters past their normal retirement. | Ratters 9 swing + 2 strike victims, 0.73/s. Mob 33 + 8, 2.72/s over 15.10 s. |

The final weight check added a Runner, a Plague-bearer, a Bloater, a Sewer Brute, a Brute Pup and a Giant. Together they added 17.

## Verification

Godot 4.6.3, one isolated runner job at a time. The runner took its slots normally. Durations below come from its summaries. No performance measurements were taken.

```powershell
./tests/run_tests.ps1
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -LockWaitSeconds 600 -Arguments @('--endless-check','--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -LockWaitSeconds 600 -Arguments @('--endless-check','--seed=43','--surge-check')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -LockWaitSeconds 600 -Arguments @('--endless-check','--seed=43','--areas-check','--area=countryside')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -LockWaitSeconds 600 -Arguments @('--endless-check','--seed=43','--town-check')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -LockWaitSeconds 600 -Rendered -FixedFps -Arguments @('--endless-check','--seed=43','--town-check','--film-check')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -LockWaitSeconds 600 -Arguments @('--endless-check','--seed=43','--areas-check','--area=pits')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -LockWaitSeconds 600 -Arguments @('--endless-check','--seed=43','--areas-check')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -LockWaitSeconds 600 -Arguments @('--endless-check','--seed=43','--harbour-folk-check','--area=harbour')
```

Final logs are in `builds/test-runs/<run>/endless/godot.log`, with `run_checks` in place of `endless` for quick.

| Route | Checks passed | Runner seconds | Run |
|---|---:|---:|---|
| Quick | 138/138 | 1.24 | `20261213-142923-20792-bb5a73fc` |
| Endless | 312/312 | 39.21 | `20261213-142925-12156-172a3372` |
| Surge | 4/4 | 11.00 | `20261213-143006-27928-04f069c9` |
| Areas, Countryside to Abbey | 53/53 | 22.84 | `20261213-143017-17756-df8a3b60` |
| Town headless | 14/14 | 13.52 | `20261213-143041-31704-d8885574` |
| Town rendered, private desktop | 14/14 | 40.48 | `20261213-143056-22076-277b9fbe` |
| Areas, Pits | 21/21 | 30.15 | `20261213-143411-32232-9ef226a0` |
| Areas, Town to Harbour | 51/51 | 11.73 | `20261213-143442-34596-d0c929ca` |
| Harbour folk | 14/14 | 10.33 | `20261213-143455-20680-53422893` |

During development the default flow caught a duplicate announcement after a forced Hue and Cry. The staircase now respects the existing announcement. A fixed pointer in the first feeding attempt missed the mob, so the route now aims at each Band in turn. The Harbour check caught a Sailor waiting too long to use a boathook with an empty budget. The opening blow fixed it. All existing assertions were retained.

The first quick command completed 138 checks but the runner exited 1 on Godot's `Failed to read the root certificate store` in this sandbox. For runtime checks a temporary local `override.cfg` set `network/tls/certificate_bundle_override` to the installed pip certifi PEM located with `python -c "from pip._vendor import certifi; print(certifi.where())"`. The runner's error checks stayed enabled. The separate `./tests/run_tests.ps1 -Check import -LockWaitSeconds 600` completed the editor scan and generated the test UID but exited 1 with the same certificate error (47.89 s, `20261213-142732-5920-b49b3d23/import/godot.log`). The override was removed after the game runs.

## Stills and remaining review

Both stills are original 1920 × 1080 frames in the worktree's ignored runner output. The on-screen time is elapsed Round time. The accelerated Area clock is in the log.

- `builds/test-runs/20261213-143056-22076-277b9fbe/endless/town_rout.jpg` shows Adults scattering to the right of the men-at-arms. In the rendered run 21 scattered, 18 died to Rout. In the separate recall attempt 19 of 21 lived past the deadline with zero Rout deaths.
- `builds/test-runs/20261213-143056-22076-277b9fbe/endless/town_broken.jpg` shows the Lead Rat inside the line, 0.16 s after the first fighter reeled. Local weight was 115 at the break.

Opus still has the look review, live input feel and tuning at normal pace. No new art or colours were made. The Perk lane and its files are untouched.

## Art needed

- **Standard, Opus.** Ride over `band.middle` in `crowd.bands` for living Bands of Tier 1–6. Skip Tier 0 and Bands still waiting for their first person. Use enemy ink, one notch per `band.tier`, whole and cracked poses. Crack when `band.breakable` is true. This compares the whole Colony with `band.break_line`. Keep the number off the cloth. For 10–40 people start the lower edge about 2.5 m above the middle, clear of helmets, existing retinue pennants, warnings and the Lead Rat's crown. Try 1.0 × 0.75 m at 13 m view height and 2.6 × 1.6 m at 70 m. Allow at least 0.16 m for cuts at the far end so six notches stay distinct at 1080p.
- **Rout, Opus.** The scatter moves, but the still makes it hard to see how long the player has to recall. Suggest a wavering pose over the threatened knot during the 1.5 s when `band.rout_at` is finite, then frightened Adults with heads lifted and tails out, running away until release or loss. Use the existing Adult scale, roughly 0.6–0.8 m, and try a single group cue 1.2–2.4 m across as the view widens. `crowd.scattered` maps each Adult ID to the end of its two seconds on `crowd._clock`. Let the cue drop on recall. A cracked Standard can coexist with danger when too few Adults reach the Band.
