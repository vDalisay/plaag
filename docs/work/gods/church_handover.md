# Church street behaviour handover

15 December 2026 · `gods-churchb` from `7931a8c3` · left uncommitted for Opus. Church script names below are relative to `scripts/modes/endless/church/`. This file is `docs/work/gods/church_handover.md`.

## Playground files

- `playground_church.gd` registers the six turns and names their phases. A forced move uses the actual encounter's attack start, skipping the ordinary rotation, distance choice and cooldown. It waits out the preceding recovery. A stationary probe backs out for a close run, the shrine waits for two bearers, and a repeated Sentence waits for three free cross slots. Forced Blaze starts the original opening explicitly so another turn cannot take its place. The old `strike` cue now names the tick the cross actually lights.
- `docs/testing.md` lists the names and marks under Playground. Use the three sequences below on the Town square. These street bosses bypass the Exterminator roster and have no Journeyman variants.

## 1. Inquisitor

`inquisitor.gd` gives each cross its own dimensions and burn duration. The same values feed the print, hit test and steering circles. The old cross keeps its refuge shift, 9.5 m arms, 1.15 m half-width and 4.2 s burn. New crosses stay where marked. All light with the existing knockback, four spears, sear and 0.9 s Lead Rat rest. The new crosses burn for 2 s at 0.75 per pass. The Ward clears them all through the existing hush path.

I kept every third chain because breaking it opens him to Bites. Brand can replace either cross within 6 m, with 8 s between starts. Sentence replaces the second cross beyond 12 m up to the design's 20 m. Its arms lie at 45 degrees to the line so no early arm reaches the next centre. He reels from the first lighting and the next two jolt on their own ticks. The script asks for the new keys on the existing drive, read and return timings. The current drawing helper has no Sentence strike branch, so the encounter selects the slam and returns to the book.

## 2. Bell of Saint Roch

`bell.gd` gives Knell priority within 6 m, 8 s apart. The Bell uses its deep haul to about −2.4 radians and swings through at +0.94. The closed ring has zero gaps. The cart runs on turn three of three at 7–14 m with four pullers. Actual tolls still count separately for the counter. Its warning now starts counting down on the tick after the first toll, preserving the full 1.15 s. Both tolls set the forward swing immediately.

I took the front as the end of the bed, 2.5 × 1.48 m ahead of the pivot. A 1 m strip there sweeps the 13 m print as the cart rolls 12 m in 0.8 s. The hit test includes the full distance covered since the previous tick. The Lead Rat can take one hit. The team runs with the shafts and stays spent for 1.6 s. Both moves leave the ringer open for the full 2.8 s.

## 3. Reliquary

`reliquary.gd` gives Set Down priority within 5 m, 8 s apart. The shrine heaves higher than the blaze, drops with the existing stomp, bounces and returns in two steps. The bearers keep their shared meter. The Saint's Hand takes turn three of three at 8–16 m with at least two poles held. It locks the spot at the start. At 55% the roof throws the existing `relic` at 1.8× with flight time equal to the warning left. Damage follows the mark even when the headless renderer or effects budget supplies no bit. The light burns independently through recovery and walking for 2 s, 0.75 per pass with 0.9 s rest. Hush clears the mark, flight and burn.

## 4–5. Shared files and impact

- `schedule.gd` includes the six states in the page and Hourglass holds so a hand waits and an attack already underway can finish. No arrival times changed.
- `film.gd` appends the state names to the three street tables. Otherwise `--church-film` would index past their ends.
- `encounter.gd` adds ring steering circles, an optional shove on a wound and a contact helper pairing `Impact.shake` with `Impact.jolt`. The shared death round calls `cut()` with the same radius and 0.34 s timer. No shader or pool edits.
- `great_blow.gd` keeps the distance-scaled impact and disturbance on the strike, including misses. The freeze request moved into `burn()` and requires actual health loss. The Lead Rat's own wound already requests the higher-priority stop. Ordinary Church attacks rely on that same wound path. I removed redundant ordinary stop calls on the chain, snap, toll, clang and burst. `GameFeel` already filters untagged stops. The schedule's distinct `BOSS_DEATH` pause is unchanged.
- The three encounter scripts use the impact helper for heavy contacts, including the old cross, chain, toll and blaze. The pyre already uses `Impact.boom`. No new sound, drawings, colours or effect recipes. No sealed fight, Archangel, mesh, token, native or performance edits.

## 6. Checks

`tests/boss_review.gd` uses real encounters on the review Square. It selects ordinary turns, checks the first and strike keys before fallback, samples just before release, tests marks, wounds, caught and spared followers and recovery, and follows the three lightings, cart travel and bone landing. The original drawing checks and `tests/church_cuts.gd` still run there.

| Turn | First visit warning (s) | Mark (m) | Base hit / shove (m) | Recovery (s) |
|---|---:|---|---|---:|
| Brand | 1.4 | At his boots, arms 7 × 1.15 half | 1.0 | 1.5 |
| Sentence | 1.4, 1.7, 2.0 | At 6, 10, 14, arms 4.5 × 1 half | 1.0 each, shared rest | 1.3 |
| Cart Runs | 1.8 plus travel | Lane 13 × 2.4 half | 1.25 / 1.5 | 2.8 |
| Knell | 1.8 | Ring 2.2–6.5 | 1.25 / 1.2 | 2.8 |
| Saint's Hand | 1.4, release at 0.77 | Radius 2.4 | 0.75 | 0.8 |
| Set Down | 1.4 | Ring 2–5 | 0.75 / 1.0 | 1.5 |

The first-visit floors remain 1.25 s for the cross, 0.75 + 0.42 for the chain, 1.7 for the toll, 1.15 for the counter, 1.3 for the blaze and 2.2 for all great charges. New warnings follow the existing pilgrimage haste rule. Sentence's 0.3 s spacing, cart travel and the 8 s cooldowns stay fixed.

### Headless evidence

Godot 4.6.3, one isolated job at a time. Each accepted run exited 0. Durations include waiting for the runner lock. Logs are at `builds/test-runs/<run>/<check>/godot.log`. I used `pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -TimeoutSeconds 320 ..."` with `-Check run_checks` or `-Check endless -Arguments @(...,'--seed=43')`.

The first quick invocation failed Windows root certificate loading. I used the Git CA bundle in a temporary worktree `override.cfg` and removed it after each subsequent job. I discarded the initial Inquisitor rehearsal because the runner caught type inference errors in the new review. I typed the vectors explicitly and reran. The only code change after boss review and quick was the repeated Sentence playground guard.

The main flow calls `check_archangel()`, the sealed end checks and `check_great_blows()`. The two `--church-check` runs exercise `church/check.gd`, including both lulls, victory and the saved win after reload. There is no separate Archangel flag in this checkout's testing guide.

| Route | Result | Seconds | Run |
|---|---|---:|---|
| `--endless-check --boss-review` | `CHURCH CUTS PASS over=0 / BOSS_REVIEW checks=259 failed=0` | 32.18 | `20261215-160318-15932-a861ba61` |
| `run_checks` | `CHECKS_QUICK checks=138 failures=0` | 13.18 | `20261215-160351-46604-ba34d27a` |
| `--endless-check` | `ENDLESS_FLOW checks=357 failed=0` | 110.84 | `20261215-160405-41704-d8967efd` |
| `--endless-check --church-check` | `ENDLESS_CHURCH checks=6 failed=0` | 25.57 | `20261215-160557-16100-14f47188` |
| `--endless-check --area=abbey --church-check` | `ENDLESS_CHURCH checks=6 failed=0` | 37.06 | `20261215-160624-16276-8bf5f567` |
| `--endless-check --town-check` | `TOWN_FLOW checks=28 failed=0` | 48.38 | `20261215-160702-8620-c495d5a1` |
| `--endless-check --first-night=0 --first-night-check` | `FIRST_NIGHT_CHECK checks=61 failed=0` | 52.41 | `20261215-160751-48520-8c9359a6` |
| `--playground=inquisitor` | `PLAYGROUND PASS reason=limit age=50.02` | 47.01 | `20261215-160844-49768-f96f5173` |
| `--playground=bell` | `PLAYGROUND PASS reason=limit age=50.02` | 145.91 | `20261215-160932-50464-4552f51a` |
| `--playground=reliquary` | `PLAYGROUND PASS reason=limit age=50.02` | 57.58 | `20261215-161159-23768-22976b1f` |

Playground runs used `--endless-probe --god --rats=0 --playground-no-intro --playground-frame --limit=50`. All 28 logged cues matched the requested `--playground-moves` lists in order. The Area clock stayed at zero.

- `inquisitor` — `raise,strike,cast,haul,pull,stagger,brand,sentence,great,walk=2,bite,death`
- `bell` — `ring,toll,run,knell,great,walk=2,bite,death`
- `reliquary` — `bearers,blaze,hand,setdown,great,walk=2,bite,death`

One extra Inquisitor rehearsal used the same flags with `--rats=80 --limit=12 --playground-moves=sentence,sentence,brand`. The two readings began at 0.033 and 3.450 s, after the first cross had time to close. Brand followed at 6.150 s. `PLAYGROUND PASS` at 12.00 s, exit 0 in 34.83 s, run `20261215-161317-13664-b9e1d3c4`.

### What Opus should run and risks

- Repeat boss review after cutting the keys. Include the new team and shrine drawings in the cut budget when they exist. Repeat the three takes through the isolated runner, rendered on the hidden desktop with fixed FPS and frame recording. Compare the first tell, contact and returns at 12 drawings per second. Inspect the cart bed against the lane, the feet and rope through the run, the relic leaving the roof at 55%, and the shrine meeting the street. Check the death rounds for bone strokes at all three falls.
- Try close hits, safe centres, distance misses, a Ward during the warnings and a moving Lead Rat with followers in the Abbey. Check normal and reduced motion. The straight cart line is locked at the tell and does not steer around intervening scenery. The normal bit budget can suppress a thrown token under load. Review the roof hand against the specified release offset when the new poses exist.
- Headless runs establish timing and gameplay state. They cannot establish rendering, release alignment, camera feel or input feel. The attack checks use accelerated ticks and controlled positions. The playground takes use god mode.

## Art needed

All names below are requested before fallback. Keep the existing figure scales and sockets.

- Inquisitor beside the pikes, about 7.6 m to his hood anchor (3.1×). `inq_drive0`, `inq_drive1`, `inq_drive_hold` gather and lift the cross over his hood at 1.3× then 1.6×. `inq_driven`, `inq_driven_past` plant it at his boots and drop him to a knee. `inq_read0`, `inq_read1`, `inq_read_hold`, `inq_sentence` turn pages, hold and slam the book. These use the existing gather, high, hold, brand, past and book drawings via `Meshes.STAND_IN`.
- Cart team, roughly 3 m people beside the shafts (1.35×). `pull_brace`, `pull_heave0`, `pull_heave1`, `pull_run0`, `pull_run1`, `pull_spent` need a low brace, flat backs, running feet and knees down. Only the ringer had a fallback table. Remove the matching `TEAM_STAND_IN` entries in `bell.gd` as the team keys replace `pull0–3`. `ringer_over`, `ringer_over_hold` currently use reach and down. Show the ringer hauling above the beam, at the existing 1.35× people scale again (roughly 4–5 m).
- Shrine, 1.72× on 1.98 m shoulders, about 8 m from poles to fingers. `shrine_cock`, `shrine_fling` use strain and burst until the roof hand can grip and fling the bone. `bearer_drop`, `bearer_up` use sag and lift until the roughly 3 m bearers can kneel and take up the poles. The actual `relic` is already cut in `works.gd` and flies at 1.8× (about 2.8 m). No token fallback or new death drawing is needed.
