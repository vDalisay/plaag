# Wrath behaviour handover

15 December 2026 · `gods-wrathb` from `c252e58b` · left uncommitted for Opus. Script paths below start in `scripts/modes/endless/`. This handover is `docs/work/gods/wrath_handover.md`.

## 1. The fall in the Run

- `round.gd` sets `falls` at spawn. Infection reaching 100% still clears the oath's Wrath, wakes the Perks and drops the Trophy immediately. The Wyrm still loses levels, leaves an Egg and pays three Bones. The Round keeps `wrath_boss` for the hunt's 1.3 s death, then frees it and calls `resume` at `beaten`. Only hatching resumes the Wyrm.
- `street_arms.gd` separates reclaiming the Manifest, its order and growth at death from ticking its body again. The returning Titan sits out the fall, including the shared Crow and Tide. The Rat King's separate Giants tick waits too. Ownership is available for a pickup, save or Renounce during the fall. A first Manifest acquired while asleep still gets its announcement.
- `bosses/wrath.gd` keeps the Tide page drawing the dying wave even after ownership returns. The existing release resets the Crow and leaves the reclaimed Tide page available.
- Renounce still removes the form immediately, including during a fall. The sworn check rehatches the Wyrm, renounces it, then looks for the Rider on the same physics tick the Wyrm's fall would finish. Before this exception the check picked up the departing Wyrm as the next boss. The ordinary fall and Trophy timing are unchanged by this exception.

## 2. Impact

`bosses/wrath.gd` uses the existing Pits hunt helper for `Impact.land` plus `Impact.jolt`, including the old rushes and slam. `Impact.land` alone shakes without the lunge. `Impact.boom` and `Impact.sweep` already provide both at these sizes. Spatter has one impact for all three sores. Bound has one per landing. No new freeze, sound or effect recipe.

## 3. Ten turns

`bosses/wrath.gd` counts committed ordinary attacks. After two it tries the new attack, falling back to another ordinary attack if the ground or range fails. The Tide only returns after a missed break, measured by the lane's Lead Rat hit flag. It waits out the break's rest and reverses the actual endpoints before walking. A hit makes it break again. Every new mark locks at the tell, uses the same base wound of 1.6875 before Area and Vigilance, kills followers in its path and leaves 1.75 s exposed after the action.

| Form | Old warning before and after (s) | New warning (s) | Contact and choices |
|---|---:|---:|---|
| Great Crow | 1.35 + first 26% of dive | 1.60 | Stoop from the Sun locks a 3 m radius circle. Two FOLD drawings end in FLARE, then the bird mantles until 1.4 s into the rest. |
| Living Tide | 1.35 | 1.35 | Undertow retraces the break at half-width 3.5 m in 0.72 s. A wound pulls the Lead Rat along the return by the ordinary Impact throw of 1.1 m. |
| Great Bubo | 1.35 | 1.50 | Spatter releases at 1 s from 1.6 m high. Three 1.8 m circles across the line of aim, centres 3 m apart. Overlaps wound once. |
| Danse Macabre | 1.35 | 1.60 | Six Young close together. The ring spans 1.2–4 m around the original spot. They return during the exposed `close`. |
| Maw King | 1.20 | 1.35 | Bellow fills on 0–2 and hits on the actual open drawing 7, then wheezes on `retch` 5 onward. Reach 6 m, half angle 0.55 radians. |
| Drowned God | 11/12 | 1.20 | Sweep holds the limb just before its first sweeping drawing, hits the 9 m arc once, then finishes crossing. Half angle 0.7 radians. The limb lies for 12 drawings at the far side and uses the slam haul. Both this and Bellow use the usual 0.5 m at the feet. |
| Rat Wheel | 1.35 | 1.35, 1.65, 1.95 | Bound lands in three 2.45 m circles. The first is Lead distance minus 4 m clamped to 2–4 m. The other two are 4 m apart down the lane. The whole path must be clear. |
| Rat King | 1.35 | 1.50 | Crush winds to 1.2×, crosses to the locked 4 m circle in the last quarter second, lands there and gathers back. |
| Bone Wyrm | 1.35 | 1.50 | Wide Breath starts 1.4 m ahead at the jaw. The front covers the 7 m arc, half angle 0.6 radians, in nine gout drawings. The skull turns by the owned Wyrm's ARC and the gout uses its wide foe key. |
| Pale Rider | 1.35 | 1.50 | Reaping Ring leaves the centre safe. He rides onto the 3.2 m midline, rears, then runs the 2–4.4 m ring clockwise in 1 s with the right hand inside. |

Original reach, marks and damage stay in the original code. In particular Wrath extends its lanes by up to eight half-metre steps, shorter at walls. The notes' 4.5 m past the Lead Rat and fixed 9 m slam differ from this checkout. Only the new Sweep fixes the limb's reach at 9 m.

`tests/boss_review.gd` adds `wrath_blows()` on the real square. It steps the hunt clock through a stationary hit, a dodge and the new attack for each form. It checks the warning floors, locked geometry, strike phases and drawing selectors, the instant before impact, moving fronts, all three landings, exposed recovery and the actual Lead Rat and follower outcomes. It allows queued departures to clear before the next hunter.

## Playground files

- `playground_duel.gd` takes the new names from Wrath. It requests the same turns and can queue a later phase alone. Forced turns skip the rotation, retaining range checks and the missed-break requirement. A queued Undertow supplies its own break if needed.
- `docs/testing.md` lists the moves, marks, warning times, Tide setup, fall and check routes under Playground.

## Checks

Godot 4.6.3 headless, one isolated job at a time through `pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -TimeoutSeconds 340 ..."`. Each job used the temporary Git CA bundle override and removed it afterwards. Logs live under `builds/test-runs/<run>/<check>/godot.log`. Durations include the lock wait. All Endless jobs used seed 43.

| Route | Checks passed | Runner seconds | Run |
|---|---:|---:|---|
| `--endless-check --boss-review` | 452 | 60.24 | `20261215-191046-25452-18dac6e0` |
| `run_checks` | 138 | 1.45 | `20261215-191147-20788-2a5c544f` |
| `--endless-check` | 357 | 72.25 | `20261215-191150-50768-0c9e7434` |
| `--endless-check --rites-check --wrath-check` | 72 | 37.46 | `20261215-191303-47928-98e1be1f` |
| `--endless-check --rites-check --beasts-check` | 19 | 26.76 | `20261215-191341-35700-16754225` |
| `--endless-check --rites-check --beasts-town` | 2 | 45.27 | `20261215-191408-47056-54a1db5f` |
| `--endless-check --town-check` | 28 | 37.87 | `20261215-191454-8100-16714099` |

All exited 0. Boss review logged 1.6875 on each new blow. The sworn Endless route staged the Perks and the next free Elite minute, forced a single Patron's Temptation roll, stood in the first marked attack and accelerated the last Bite. It logged 1.6875 on all ten original blows. The nine Trophy pickups were teeth, carrion, plague_bearers, belly, wave, miasma, milk, sewer_brutes and runner. The Wyrm check verified the Egg and a single restored form after rehatching. The three Bones are the existing code path and have no separate balance assertion in that check.

Earlier development runs caught the Renounce overlap, a missing type annotation, a job that compiled during the boss review edit and a follow-on hunter blocked by queued departures. All were corrected before the runs listed here.

### Playground

Each used `--endless-probe --god --rats=0 --playground-no-intro --playground-frame --seed=43 --limit=21` on the Town square. All ten exited 0 with `PLAYGROUND PASS reason=limit age=21.00 clock=0.00 rats=0 crowd=0 finds=0`. All 71 logged cues matched the requested sequences in order.

| `--playground=wrath:` form | `--playground-moves` | Runner seconds | Run |
|---|---|---:|---|
| `great_crow` | `warn,rush,stoop_sun,drop,walk=2,bite,death` | 27.59 | `20261215-191533-45468-0d2441aa` |
| `tide` | `warn,rush,undertow,drag,walk=2,bite,death` | 27.27 | `20261215-191601-19648-fea6a038` |
| `great_bubo` | `burst,spatter,walk=2,bite,death` | 27.55 | `20261215-191629-49740-5b8de36c` |
| `danse` | `warn,rush,ring,close,walk=2,bite,death` | 26.45 | `20261215-191657-16092-c0dbd98b` |
| `maw` | `pounce,bellow,walk=2,bite,death` | 26.20 | `20261215-191724-35244-988639d1` |
| `drowned` | `warn,slam,sweep,walk=2,bite,death` | 26.30 | `20261215-191751-11044-3d5d315d` |
| `rat_wheel` | `warn,rush,spin,bound,leap,walk=2,bite,death` | 14.08 | `20261215-191818-51080-b556dc77` |
| `rat_king` | `warn,rush,crush,fall,walk=2,bite,death` | 13.59 | `20261215-191833-3796-f2eb4eef` |
| `wyrm` | `warn,gather,rush,gape,roar,wide,gout,walk=2,bite,death` | 14.34 | `20261215-191848-49548-72e10a19` |
| `rider` | `warn,rear,rush,ride,reap,ring,walk=2,bite,death` | 14.06 | `20261215-191903-42416-5cf0dff4` |

## Checks for Opus and risks

- After merging the foe cuts, rerun the quick, boss review, sworn, owned beasts and Town routes above and the ten takes. Update the Rider strike expectation in `wrath_blows()` when `strike_in` replaces its fallback.
- Film the same sequences on the square, then try a moving Lead Rat and a large Colony. Check Crow height and shadow, the wheel at each contact, the limb's last rise and haul, the Wyrm's jaw against the sides of the arc, and the Rider on all four quarters. Try actual misses at different distances, reduced motion and a wound without god mode. Check interruptions during a throw and both rings. A full Light pool skips an unprintable ring.
- Film the sworn route and watch the 1.3 s falls and first friendly tick, especially the shared Crow, Tide and knot. Headless checks establish gameplay state and timings. They cannot establish colour, actual print alignment, camera or control feel.

## Art needed

No meshes, inks or effect recipes changed. Keep the existing hostile sizes beside the Lead Rat.

| Form | Remaining keys and fallback |
|---|---|
| Great Crow | `mantle0`, `mantle1` over the 6 m diameter spot, wings spread about 7.4 m, head down shaking. The current six-key pool uses GLIDE tipped 0.2 radians after FLARE. Wire the two keys in `_sun_pose` once the foe and shadow pools carry them. |
| Great Bubo | Token `sore` in enemy ink. Suggest about 0.8 m across at life size, 1.44 m in flight above the 3.6 m diameter circles. Add both POSES and ASKED. The throw already asks for 1.8× when both exist. Until then only the three circles bite. |
| Rat Wheel | `wheel_squash`, `wheel_up` at the current 1.95 size beside 4.9 m diameter marks. The wheel API has no pose argument yet. Currently sunk 0.25 m during the tell and lifted up to 1.2 m between contacts. |
| Pale Rider | `strike_in`, `ride_in0`–`ride_in3` at 1.62×, leaning into a 3.2 m radius turn, edge inward across the 2.4 m band. Uses `strike` and `ride0`–`ride3` until the inward keys exist. |

Spec item 4 remains with Opus for hostile ink on the shared figures. Item 5 remains with the Gatewarden lane for the hostile Bubo's red `endless_rupture`. The shared VFX, recipe and weapon files are untouched.
