# Harbour behaviour handover

15 December 2026 · `gods-harbourb`, from `3379e4b8` · left uncommitted for Opus. Script paths are relative to `scripts/modes/endless/` unless stated otherwise.

## Playground files

- `playground.gd` lists the four moves under `MASTER_MOVES`. The two `playground_move` overrides in `bosses/quarantine_master.gd` and `bosses/net_caster.gd` call the same starts as the ordinary turns. They refuse a Journeyman and use the existing walk retry to reach the Lead Rat. A forced move bypasses normal rotation and cooldown.
- `docs/testing.md` lists the moves and marks under Playground. The Harbour ground, framing, original moves and Ward controls are unchanged.

## 1–2. The two masters

Every new blow locks the mark on entry, deals 1.0 base damage once at the end of the tell and opens the named `_rest` for Bites. Then the ordinary walk resumes. The Lead Rat takes no extra stun or throw. Followers in the first three marks die. Trawl releases them alive.

| Action | Mark in metres | Warning | Open rest |
|---|---|---:|---:|
| `gavel` | 3.4 radius at his feet | 1.45 s | 1.30 s |
| `cordon` | 9 × 0.9 starting 1.2 ahead, no wall | 1.50 s | 1.40 s |
| `bolas` | 3.4–5.0 ring, safe inside | 1.30 s | 1.20 s |
| `trawl` | 8 × 2.2 from his feet | 1.30 s | 1.40 s |

- **1.** `bosses/quarantine_master.gd` flies the brand at 2×. On ordinary walk turns Order! takes precedence within 3.6 m, six seconds between starts. Occupied boats then keep priority. Every fourth remaining turn with no occupied target boat lays the Cordon toward the Colony's focus, using the Lead Rat when there is no cluster. The pen keeps its own trailing fallback. On Ward pursuit the figure's drawing clock restarts with each new set of pens. Their 1.05 s clock and the Ward rules stay intact.
- **2.** `bosses/net_caster.gd` opens the ordinary flying net from 0.7× to 1.4×. Ward nets keep 0.45× to 1.15×. Within 6 m he uses Bolas. The spec leaves Trawl frequency open. Outside 6 m he alternates net then Trawl on turns when the chosen patch is within 8 m. Longer casts stay nets.
- **Both.** New `bosses/harbour_mark.gd` connects the existing Light lanes and ring to the hunt's DangerZone. One shape determines the print and the Lead Rat and follower hit tests. Retiring a zone also closes the patch on interruption. Order! uses the ordinary Barrage circle. Both scripts use the existing impact and effect calls, including a distance-scaled jolt alongside the shake on the old pens, boats and nets. No new freeze or sound.

## 3–4. Shared behaviour

- **3.** `bosses/barrage.gd` adds these two kinds to the existing jolt call. `Impact.land` itself shakes and throws chips. Only the Town kinds previously got the separate jolt here. No wave, pose or timing edits.
- **4.** No changes to `figure.gd`, flinches, the Journeyman roster or any mesh. Both Harbour Journeymen still wear their master's drawings at 0.8× in the playground.

## 5. Checks

`tests/boss_review.gd` checks the ordinary pen and net, the Barrage warning times and the four ordinary choices on a real Square. It steps just short of contact and then to impact, checking the mark, one wound, caught and spared followers and open recovery. `check_harbour_hunt.gd` reads the boat and Ward warning times on the quays. This handover is `docs/work/gods/harbour_handover.md`.

All runs used Godot 4.6.3 headless via `pwsh -NoProfile -Command "./tests/run_tests.ps1 ..."`, one job at a time, `-LockWaitSeconds 600 -TimeoutSeconds 320`. Times below include the slot wait. Each row exited 0. Logs are in `builds/test-runs/<run>/<check>/godot.log`, using `endless` except for `run_checks`.

| Route, seed 43 for Endless | Result | Seconds | Run |
|---|---|---:|---|
| `run_checks` | `CHECKS_QUICK checks=138 failures=0` | 22.85 | `20261215-095831-47940-80f58873` |
| `--endless-check --boss-review` | `BOSS_REVIEW checks=151 failed=0`, including Harbour blows and tells | 26.09 | `20261215-100145-49008-6f3857dc` |
| `--endless-check --area=harbour --harbour-hunt-check` | `ENDLESS_HARBOUR_HUNT checks=38 failed=0` | 193.11 | `20261215-100212-21312-ba748dc7` |
| `quarantine_master` | `PLAYGROUND PASS`, Cordon at 13.933, Order! at 19.000 | 19.84 | `20261215-100530-43428-4ae98e30` |
| `net_caster` | `PLAYGROUND PASS`, Bolas at 9.800, Trawl at 13.767 | 62.35 | `20261215-100550-46292-07536ed8` |
| `quarantine_master:journeyman` | `PLAYGROUND PASS`, pen and boat | 32.48 | `20261215-100653-47196-bcdfa59f` |
| `net_caster:journeyman` | `PLAYGROUND PASS`, net | 22.31 | `20261215-100726-43428-82dcfdb0` |
| `--endless-check` | `ENDLESS_FLOW checks=357 failed=0` | 105.14 | `20261215-100749-44060-c290170e` |
| `--endless-check --town-check` | `TOWN_FLOW checks=28 failed=0` | 95.29 | `20261215-100935-27896-ca4bc437` |
| `--endless-check --first-night=0 --first-night-check` | `FIRST_NIGHT_CHECK checks=61 failed=0` | 54.69 | `20261215-101111-31952-0361d722` |
| Boss review after the Light pool guard | `BOSS_REVIEW checks=151 failed=0` | 24.80 | `20261215-101227-12712-ac9a675e` |
| Quarantine Master after the guard | `PLAYGROUND PASS`, same move times | 65.52 | `20261215-101253-35832-b65ecbe5` |
| Net-Caster after the guard | `PLAYGROUND PASS`, same move times | 55.89 | `20261215-101359-47320-1d7b365b` |

Playground arguments were `--endless-probe --god --seed=43 --area=harbour --limit=55` with the following `--playground`, `--rats` and `--playground-moves` values. All four logs show every move starting in order and finish at age 55.02 with the Area clock at zero, the requested followers, no crowd and no finds.

| Hunter | Rats | Moves |
|---|---:|---|
| `quarantine_master` | 20 | `walk=2,pen,boat,cordon,gavel,barrage,ward=3,ward,exhausted,bite,death` |
| `net_caster` | 30 | `walk=2,net,bolas,trawl,barrage,ward=3,ward,exhausted,bite,death` |
| `quarantine_master:journeyman` | 20 | `walk=2,pen,boat,barrage,ward=3,ward,exhausted,bite,death` |
| `net_caster:journeyman` | 30 | `walk=2,net,barrage,ward=3,ward,exhausted,bite,death` |

The existing warnings are unchanged. Pen and boat keep 1.35 s, Ward pens 1.05 s and Ward boats the same 1.35 s boat mark. The ordinary and Ward nets keep 1.15 s and 1.00 s. Posts keep 1.6 s, weights 1.3 s per pair with 0.55 s between pairs. The new minima of 1.45 s and 1.30 s clear the respective floors of 1.35 s and 1.15 s.

Two preliminary runs failed. Windows refused the certificate store on the first quick run, so subsequent jobs temporarily used the Git CA bundle in `override.cfg` and removed it after each job. I stopped my first boss review launcher after a GDScript type inference error in the new check, typed the loop variable and reran successfully.

## Checks for Opus

1. Rerun the headless checks above and the same playground sequences after cutting the poses. Include the new `harbour_mark.gd` when staging. No import ran in this lane.
2. Film the masters on the quays with fixed 30 FPS and `--playground-frame`. Compare at 12 drawings per second. Check the last tell drawing against the mark vanishing, the overshoot and two returns, the boat's watch, the net snap and both Barrage landings 0.55 s apart. Compare the brand and flying net against their hands and destinations.
3. Check all four headings for the two lanes. Verify the safe centre of Bolas, the Cordon's near gap, a Trawl through Adults and Pups, and a pursued Ward's second staff blow. Try near and distant misses, a live hit without god mode and reduced motion. Check the highest hold against the bar at street zoom and the mark edges under a dense Colony.

## Decisions and risks

- Trawl uses the haul's direct positioning step for all exposed followers, including Pups, resolving his feet onto dry stone. The pull and release happen in one tick. The native Adult lure has rounded ends, excludes Pups and caps at 64 lures. Using it here would change who is caught. No lasting lure, net, water haul or drowning is created. Existing holds retain ownership.
- The two lane widths are full widths. Cordon follows the detailed spec toward the focus. The shared Barrage schedule still takes its turns before either ordinary rotation. Ward boat marks use the same 1.35 s code as normal boats.
- If the Light pool has no drawable slot, lanes can still use the ordinary priority strip. Bolas needs a visible safe centre, so he retries after half a second of walking. The pool limit only applies with rendering enabled. Check it in a crowded scene.
- Headless runs cannot establish print quality, animation contact, camera feel or crowded readability. The Ward restart reads the existing figure clock directly and needs a pursued Ward in a film.

## Art needed

Keep the present figures beside the Lead Rat and their existing marks. The Quarantine Master stands about 5 m high and the Net-Caster about 4.65 m at his 1.12× figure scale. Step 4 still needs the following poses and their overshoot and returns.

| Actions and current fallback | Poses for Opus | Read at contact |
|---|---|---|
| `gavel`, `gavel_rest` use the pen and its recovery | `gavel0`, `gavel1`, `gavel2`, `gavel_hit`, `gavel_past`, `gavel_back` | Both fists high, knob and flag growing, then the staff strikes the stone inside the 3.4 m circle. He shakes his hand. |
| `cordon`, `cordon_rest` use the pen and its recovery | `cordon0`, `cordon1`, `cordon2`, `cordon_hit`, `cordon_past`, `cordon_back` | Two growing loops lay the chain along the 9 m strip from 1.2 to 10.2 m. He puts it back on. |
| `bolas`, `bolas_rest` use the Barrage whirl and slam, then `snap1` and `blown` | `whirl0`, `whirl1`, `whirl2`, `lash`, `lash_past`, `coil0`, `coil1` | The rope sweeps the 3.4–5 m band. Leave his feet clearly safe. |
| `trawl`, `trawl_rest` use `measure0/1/2` and `haul2`, then `snap1` and `blown` | `trawl0`, `trawl1`, `trawl_heave`, `trawl_past`, `trawl_back`, reuse `blown0/1` | Net low across the 2.2 m width, heave back down the 8 m lane, then a heap at his boots. |
