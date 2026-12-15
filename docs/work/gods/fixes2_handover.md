# Drawing lane follow-ups

15 December 2026 · `gods-fixes2` from `97a9e8e8` · left uncommitted for Opus.

## 1. Hostile Great Bubo

- `scripts/modes/endless/bosses/wrath.gd` changes the burst call alone.
- `scripts/vfx/vfx_recipes.gd` handles it where `vfx.gd` dispatches the existing effects. `enemy_rupture` reuses the 0.42 s rupture at the marked radius with the selected enemy pigment, plus the black, trim and bone flame from `enemy_flame`. The print bypasses merging so a nearby red rupture cannot absorb it. The player's Great Bubo and the other plague callers still use `endless_rupture` with red puffs.
- `tests/boss_review.gd` checks the enemy flame pool on the original burst in the existing Wrath turns.

## 2. The Saint's Hand

- `scripts/modes/endless/church/reliquary.gd` shares the shrine and arm transforms with the toss. On the first fling tick, after the bearers sway, it reads the last sleeve bend and hand direction from `THROWS`. The palm is 0.46 arm units beyond the wrist, scaled by `ARM_SIZE`. The same roof root, aim at the locked spot, tilt, lift and squash apply to both. The velocity still accounts for gravity on the first tick.
- `tests/boss_review.gd` turns the shrine across the throw and checks the palm's reach towards the original spot. Headless Church skips creating flying bits.

## 3. Bell of Saint Roch

- `scripts/modes/endless/church/bell.gd` chooses the rail during the simulation while the ringer is at his post. The drawing and the ground point use the same `BellMeshes.out_at` offset. The bait follows him when hanging. The rope's vertical lift and small sway stay visual. Climbing and the opening for Bites keep their timing.
- A Ward pauses the normal step and holds him at his post. `raid_pose()` returns the Bite point there even when a Ward interrupts the drop.
- `tests/boss_review.gd` checks the ground point on `ringer_drop` after the Knell and again 0.31 s later. The ordinary toll uses the same return. The cart run also checks a Ward interrupting that return.

## 4. Plague Pits

- `scripts/modes/endless/bosses/fumigator.gd` replaces eight separate circular stomps with the existing warning's own burnt edges. Retiring the patch leaves the inner and outer outlines in ash. The single Impact now lands midway across the band, 3.4 m out towards the foot of the pot in `censer_hit`. Without a figure the direction defaults to his aim. The Jet keeps its own centre.
- `scripts/modes/endless/bosses/bone_burner.gd` rocks the skull up to 0.4 radians about its tilted face and back on each flight.
- `scripts/modes/endless/bosses/gravedigger_captain.gd` rolls each clod through 0.9 radians about its face, the middle one the other way. Both throws keep their double size, sockets, paths, speeds and deadlines.
- `tests/boss_review.gd` checks the Censer patch's radius and half width and that the same patch goes to ash.

## 5. Gatewarden

- `scripts/modes/endless/first_night/gatewarden.gd` checks the closest point of each haul step to each FirePatch. Checking the destination alone could skip an edge or cross a whole patch in a long tick. The first unsafe step cancels the remaining pull. Other warnings keep their exact endpoint checks.
- `tests/boss_review.gd` uses the real lantern oil on the review Square. The first 0.05 s of the haul are clear, then a single 0.20 s step would cross oil to clear ground. It also sends Burrow across the line at contact and places the First Night's closed gate on the Square. The Hook still wounds on the marked line and movement stops against the solid gate. Beside it the Lead Rat steps from 5.5 m back to 3.5 m after the second Knock and takes no wound from the third.

## Playground files

`docs/testing.md` adds seven focused replays to Playground. All requested move names were already supported. No playground script changed.

## Checks

Godot 4.6.3 headless, one job at a time through `pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -TimeoutSeconds 420 ..."`. Use `-Check run_checks` or `-Check endless -Arguments @(...,'--seed=43')`. Logs are in `builds/test-runs/<run>/<check>/godot.log`. Durations include lock waits. The initial quick job failed reading Windows root certificates. My first override had a split path and failed too. Subsequent jobs used the Git CA bundle in a temporary worktree `override.cfg` removed after each invocation.

All accepted runs below exited 0. `git diff --check` passed. C: had over 28 GiB free at handover. The game checks used `--endless-check` with the listed options.

| Route | Passed | Seconds | Run |
|---|---:|---:|---|
| `run_checks` | 138/138 | 32.38 | `20261215-194148-37936-cdb1c9f6` |
| Endless, seed 43 alone | 357/357 | 44.92 | `20261215-194222-51140-6f0913d6` |
| `--boss-review` | 522/522 | 57.02 | `20261215-193911-11044-75fa6d81` |
| `--church-check` | 6/6 | 46.76 | `20261215-194010-41348-ac519e0b` |
| `--area=pits --pits-hunt-check` | 30/30 | 30.02 | `20261215-193810-36496-f57f251f` |
| `--first-night=0 --first-night-check` | 61/61 | 20.98 | `20261215-193447-14380-5f388664` |
| `--rites-check --wrath-check` | 72/72 | 18.90 | `20261215-193410-44496-31906740` |
| `--rites-check --beasts-check` | 19/19 | 15.09 | `20261215-193431-26580-eaf6e3d0` |

Boss review passed the tells and printed `CHURCH CUTS PASS over=0`. No warning shortened against the base. The following times are at the first encounter. No changes to damage, reach, mark geometry, recovery, Journeyman choices, hitstop or sound.

| Blow | Warning in seconds | Footprint in metres | Lead Rat loss |
|---|---:|---|---:|
| Burst | 1.35 | radius 5 × Bubo size | 1.6875 |
| Hand | 1.40, release at 55% | radius 2.4, burns for 2 s | 0.75 per wound |
| Toll | 1.70 | expanding to 25 with gaps, half width 0.95 | 1.25 |
| Censer | 1.65 | 2.2–4.6 | 1 |
| Skull | 1.40, 1.65, 1.90 | radius 1.6 at 3.5, 6.5, 9.5 | 1 per contact |
| Spadeful | 1.40 | three circles of radius 1.8 at 7 | 1 |
| Hook | 1.10 | 9, half angle 0.16 radians | ⅓ maximum |
| Knock | 0.95 each, lands at 0.95, 1.55, 2.15 | 0–2.5, 2.5–4.5, 4.5–6.5 | ⅓ maximum once |

The full First Night finished the fight on the openings and paid 110 Bones once. The Pits hunt beat all three masters. Wrath exercised the forms and rewards. The checks use real game state with accelerated setup.

### Playground

Every row logged the requested starts and `PLAYGROUND PASS`. Use the flags in Playground in `docs/testing.md`, with `--limit=8` for the first three and `--limit=12` for the rest. The Area clock stayed at zero. The `--steady` repeats run the figure code headless, including `fly()`.

| Hunter and move | Start in game seconds | Seconds | Run |
|---|---:|---:|---|
| `wrath:great_bubo` burst | 3.883 | 33.85 | `20261215-192839-23656-92d8cead` |
| `reliquary` hand | 0.033 | 27.67 | `20261215-192915-13820-4fb906ac` |
| `bell` toll | 0.033 | 47.42 | `20261215-194059-48788-24b72d70` |
| `fumigator` censer | 3.700 | 29.51 | `20261215-193027-24016-0505b2bb` |
| `bone_burner` skull | 3.117 | 60.19 | `20261215-193058-41252-53431c2e` |
| `gravedigger_captain` spadeful | 4.050 | 29.06 | `20261215-193200-44152-335f2946` |
| `gatewarden` hook, knock | 4.317, 6.583 | 13.96 | `20261215-193307-48900-dd4ef6ba` |
| Skull with `--steady` | 3.117 | 30.92 | `20261215-193600-34056-59f022da` |
| Spadeful with `--steady` | 4.050 | 30.24 | `20261215-193632-10076-c64c07e6` |
| Censer with `--steady` | 3.700 | 23.23 | `20261215-193707-50336-0973f2b6` |

## Opus review and risks

- Film the seven rows in Playground at fixed 30 fps on the hidden desktop. Inspect full and reduced effects and a second enemy pigment. Compare Wrath with the player's red burst, including overlapping prints.
- Check the relic from both sides with bearers missing and reduced motion on. The 0.46 palm distance follows the current cut in `Meshes.arm()`. Recheck it if the wrist or palm changes. Check the first 0.3 s of the ringer's return on both rails with Adults close by.
- Look for the Censer's two ash edges and a clear centre. Check the skull's sockets on each bounce and the clods at the apex. Headless checks cannot establish silhouette, pigment coverage or camera feel.
- In the First Night yard try the Hook against oil and the shut gate and step back into the spent band. Check clipping of the outer ring at the wall and camera response on hits and misses. The review uses accelerated ticks and the real gate collider on the Square. Only a rendered run can establish the projection against the yard.

## Art needed

No new drawings needed for the fixes. At this base the following fallbacks remain on the affected bosses.

- Gatewarden, about 4.8 m to the crown beside the Lead Rat. Hook still borrows `draw`, `coil`, `coil3`, `coil2`, `recoil`, `recoil2` and `guard`. The pending keys are `hook0`, `hook1`, `hook2`, `hooked`, `hooked2` and `haul` for the low 9 m reach and yank to his knees.
- Knock borrows `roar`, `roar2`, `plant` and `spent0`–`spent2`. Pending are `knock_lift0`, `knock_lift1`, `knock1`, `knock2`, `knock3`, `knock_rest0` and `knock_rest1`. Show the three contacts at 2.5, 4.5 and 6.5 m and the open rest. Update the drawing expectations in boss review when these land.
- The Great Bubo's separate Spatter still lacks `sore` in token `POSES` and `ASKED`. Only its circles bite. The Wrath handover suggests 0.8 m across, flying at 1.8× over the three 3.6 m spots. Hostile body cuts remain with Opus. The Bell, Reliquary and these Pits moves have their own poses and tokens.
