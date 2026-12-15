# Elites and Anointed behaviour handover

15 December 2026 · `gods-elitesb` · left uncommitted for Opus. Script paths below are relative to `scripts/modes/endless/` unless they start with `tests/`. No art, audio, shared performance systems or engine settings changed.

## 1. Playground files

- `elites/playground_elites.gd` extends the existing driver. Both halves of an Anointed contribute move names. The driver waits for the correct turn, walks the Lead Rat into the requested range and sets a one-turn override. `strike` selects the original move, with Cerberus choosing normally. `jaws` requests his bite and `bite` still requests a flinch. Named blows log both the requested and actual move. The existing `playground.gd` hooks sufficed.
- `docs/testing.md` lists the seven names, range behaviour and an Anointed example. The override is consumed by `elites.gd` in item 4.

## 2–8. Behaviour and checks

| Item | Files and changes |
|---|---|
| 2 | `elites/play.gd` applies the specified holds, returns, rests and Butcher strike. The first Miller ring uses `Elite.KINDS["Miller"][5]`. `elites.gd` exposes the elapsed time across both rings. `elites/stage.gd` takes it from the fight and refreshes the drawing on contact even within the same phase and drawing tick. |
| 3 | `elites.gd` takes standing time from the drawn kind's last applicable `after` row via `elites/play.gd`. Recovery stops velocity immediately. Walk waits for rest, and the next tell waits for the original cooldown. An Anointed still uses the incoming kind's cooldown after swapping. |
| 4 | `elites.gd` records the drawn kind, the acting kind and its move. `elites/stage.gd` passes the move to ordinary and borrowed poses. `elites/play.gd` selects specific rows first, handles both Miller blows and keeps the 0.25 s borrowed strike. It excludes missing drawings from the flared set. `check_flow.gd` uses `move` in both Cerberus references. |
| 5 | `elites.gd` flies the hurl with `Marks.toss` for the final 0.6 s, scales flying brands to 1.6×, boils fire and leaves scorch. The sack turns along the lane for 0.5 s with a stomp per crossed circle. `elites/stage.gd` leaves the original cloud and blaze to the acting kind and skips them for bowl and hurl. |
| 6 | `elites.gd` pairs distance-scaled shake and jolt on hit or miss. `Impact.land` supplies shake and chips, so jolt is explicit. Miller retains the two original shake weights. The Butcher has the specified 0.18 first contact and 0.12 finish, and the dig borrows only the Ward swing's grit. No extra freeze. |
| 7 | `elites.gd` implements choices, marks, contacts and recovery. Each alternating kind counts its own turns, starting with the original attack. Only turns beyond 4.5 m advance hurl. The dig chooses the nearest meal within 4 m, otherwise the free spot 1.8 m ahead, and keeps facing the pit. `slayer.gd` adds all seven causes. |
| 8 | `tests/boss_review.gd` exercises natural choices with real wearers, checks timings, radii, damage, standing recovery, available poses and the explicit fallback list. It stages the old bleeding charge at 3.5 m because 3 m now selects chop. It also checks the two rings, the dig at 4 m and the hurl's one-wound limit. This handover is `docs/work/gods/elites_handover.md`. |

## Decisions and risks

- The binding one-hit rule takes priority where the hurl table also asks for sweep ticks. Its 2.5 s fire checks every 0.75 s and can catch a late entrant. A Lead Rat already wounded by that hurl cannot take another wound from it. The original sweep and cloud keep recurring damage.
- The Midwife's bell in the checkout locks directly to the target, despite the table saying 2.4 m ahead. The original code's target and radius stay intact. The Miller still casts within 4 m and the Knight within 4.8 m even when the new marks extend farther. No warning shortened.
- The hurl uses a 3 m release height pending the actual hand. The timetable holds through the warning, then shows `throw` on impact. Check this against the brand leaving at 0.40 s. For the chop, coffin and thrust the contact lasts 0.12 s before the specified overshoot. The embrace lands 0.12 s into travel and stays down until 0.60 s from contact.
- Temporary traces, removed after measurement, showed `thump` at 1.15 s on the first ring in the Miller playground. The Sexton ate **0 of 1** digs in the empty square (no meal selected). Seed 43 Endless saw **0 digs** and thus no meals. In boss review he faced and ate **1 of 1** deliberately placed corpses at 4 m. These are small staged samples, not a rate for a populated street.
- Headless results establish the fight clock and pose selection only. Contact on screen within 1/12 s, prop alignment, camera feel, hitstop, the gallery cut time and first frame still need rendered review.

## Runs

All runs used the isolated PowerShell runner headless, one at a time with `-LockWaitSeconds 600`. The first quick run failed the Windows root certificate read despite 138 clean assertions. Later jobs used a temporary worktree `override.cfg` with the Git CA bundle, removed after each job. Durations include lock waits. Logs live under `builds/test-runs/<run>/<check>/godot.log`.

The following runs passed with exit 0. Each row gives the latest log for that case. The first run with the certificate error exited 1 after 20.66 s in `20261215-083520-47360-58dc4aa2`.

| Check | Passed | Seconds | Run |
|---|---:|---:|---|
| `CHECKS_QUICK` | 138 | 1.35 | `20261215-084503-3640-cd49b128` |
| `BOSS_REVIEW` | 126 | 18.66 | `20261215-084505-42096-1f40238a` |
| `ENDLESS_FLOW` | 357 | 113.04 | `20261215-084525-46016-33a5bbee` |
| `TOWN_FLOW` | 28 | 13.17 | `20261215-084339-43852-c33be5e5` |
| `FIRST_NIGHT_CHECK` | 61 | 68.00 | `20261215-084353-46488-fc0b2be4` |

Every playground printed `PLAYGROUND PASS` after the requested moves, with the Area clock at zero and no strangers or Finds. Use `--endless-probe --god --seed=43 --rats=8` with the listed `--playground`, `--limit` and `--playground-moves=walk=2,<blows>,bite,death`.

| Playground | Blows in order | Limit | Seconds | Run |
|---|---|---:|---:|---|
| `miller` | `strike,bowl` | 28 | 12.12 | `20261215-084719-46900-e2a815c3` |
| `sexton` | `strike,coffin` | 24 | 11.66 | `20261215-084732-46580-02cb282c` |
| `butcher` | `strike,chop` | 24 | 12.40 | `20261215-084745-44180-5cdcab62` |
| `leper` | `strike,embrace` | 24 | 22.97 | `20261215-084100-48064-224a1d34` |
| `midwife` | `strike,cup` | 24 | 22.56 | `20261215-084124-46232-b660f8cd` |
| `knight` | `strike,thrust` | 24 | 11.48 | `20261215-084147-19216-51dc3a85` |
| `torchbearer` | `strike,hurl` | 24 | 60.05 | `20261215-084200-39140-493a6b64` |
| `houndmaster` | `dogs,jaws,fire,strike` | 34 | 11.95 | `20261215-084301-25484-68965375` |
| `miller:knight` | `strike,strike,bowl,thrust` | 34 | 11.61 | `20261215-084313-41192-c23561a2` |
| `knight:butcher` | `strike,chop,thrust,strike` | 34 | 11.79 | `20261215-084326-39780-42eda2cc` |

The temporary traces quoted above are in `20261215-083615-38096-d528804c` (Miller), `20261215-083811-30032-4a17445f` (Sexton), `20261215-083906-27664-72d285ab` (Endless) and `20261215-083720-42260-34c1bf60` (boss review before the extra hurl check).

## Checks for Opus

After adding the poses, repeat the headless checks and use the rows above for the playground. The last command illustrates a single take.

```powershell
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check run_checks -LockWaitSeconds 600"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -LockWaitSeconds 600 -Arguments @('--endless-check','--seed=43')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -LockWaitSeconds 600 -Arguments @('--endless-check','--boss-review','--seed=43')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -LockWaitSeconds 600 -Arguments @('--endless-check','--town-check','--seed=43')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -LockWaitSeconds 600 -Arguments @('--endless-check','--first-night=0','--first-night-check','--seed=43')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -LockWaitSeconds 600 -Arguments @('--endless-probe','--god','--seed=43','--rats=8','--playground=knight:butcher','--playground-moves=walk=2,strike,chop,thrust,strike,bite,death','--limit=34')"
```

For Opus's rendered pass, use the same playground with `-Rendered -FixedFps -Resolution 1280x720 -TimeoutSeconds 600` and add `--frames=720` (1020 for the longer paired takes). Film one at a time and check disk space. Verify the Miller's first ring, the Knight's short holds, Cerberus's spit at 0.32 s, the brand and sack, and the glory through a borrowed attack. Compare near and far misses with hits without `--god`, then repeat with reduced motion. For the gallery use `-Check endless -Rendered -LockWaitSeconds 600 -TimeoutSeconds 600` with `--endless-probe --god --elite-gallery=sheets --gallery-kinds=Butcher,Leper,Sexton,Midwife,Miller,Knight,Houndmaster,Torchbearer --gallery-anointed=Miller:Knight,Knight:Butcher`. Record `GALLERY cut` separately from first-frame time. The spec requests under 20 ms, while its earlier total for 194 drawings was 1,594 ms.

## Art needed

`Play.pose` in `elites/play.gd` uses `FALLBACK` only for missing keys. New `POSES` entries take precedence automatically. Keep the existing wearer sizes beside the Crowd.

| Wearer | Missing keys | What should read |
|---|---|---|
| Butcher | `chop_raise`, `chop_hold0`, `chop_hold1`, `chop`, `chop_stuck`, `chop_wrench0`, `chop_wrench1` | Raise the cleaver 1.3–1.6×, bury it 2.2 m ahead and wrench it free. |
| Leper | `lurch_gather`, `lurch_hold0`, `lurch_hold1`, `lurch_air`, `lurch_land`, `lurch_up0`, `lurch_up1` | Open wide across the leap of up to 3 m, shut the arms and get up on the crutch. |
| Sexton | `box_shrug`, `box_hold0`, `box_hold1`, `box_slam`, `box_lid`, `box_hoist0`, `box_hoist1` | Coffin overhead, lid down 2.6 m ahead, then heave it up. |
| Midwife | `cup_lift`, `cup_hold0`, `cup_hold1`, `cup`, `cup_after` | Bell grows from 1.6× to 2.4×, mouth over the mark 2 m ahead. |
| Miller | `bowl_back`, `bowl_hold0`, `bowl_hold1`, `bowl`, `bowl_haul0`, `bowl_haul1` | Swing back, release down the 7.5 m lane and haul the rope. |
| Knight | `thrust_couch`, `thrust_hold0`, `thrust_hold1`, `thrust`, `thrust_over`, `thrust_back` | Level point, 1.6× blade down the 5.4 m line, return behind the shield. |
| Torchbearer | `throw_pull`, `throw_light`, `throw_hold0`, `throw_hold1`, `throw`, `throw_after` | Light the stick, draw back and release toward the 1.5 m radius mark. |
| Cerberus | `snarl0`, `snarl1`, `breathe0`, `breathe1`, `spit`, `bayed` | Low jaws over the three 2.1 m bites, heads up for fire, all three forward to spit, then look back for the dogs. |
| Tokens | `sack0`, `sack1` in `bosses/token_meshes.gd` | A 1.2 m rolling sack centred on its pivot, two turns at 12 drawings/s. Register both in `POSES` and `ASKED` at 1.0. There is no stone token. The existing block is scaled to 1.2 m while `sack0` is absent. |
| Anointed | `+R` | The optional longer second flare remains Opus work in `anoint.gd` and the Foundry. Current behaviour uses the existing `+a` and `+r` only. |
