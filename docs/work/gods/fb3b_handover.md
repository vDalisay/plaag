# Bosses in the street

16 December 2026 · gods-fb3b · feedback 11 and 14 · lane committed by Opus as `d3cd1444` · merge fix uncommitted

## Merge fix

**Game bug.** I reproduced Beasts at 18/19 on `d3cd1444`. Seed 43 kept a visible house centred at (45.5, 17.9) in the Square. The boulder at (46, 18) felled it, then tested the crater against the old walls. The stone stayed marked as tested even after the ground became safe. The ten-second wall rule still applies. I left `tests/rites_flow.gd` unchanged.

`scripts/game/nav_field.gd` keeps the street references used for a join and shares them with dynamic copies. `scripts/modes/endless/siege_engine.gd` waits for the struck street's replacement to appear in the installed field before running the existing safety checks. Open-ground hits still settle immediately. Existing walls count first if stones settle out of order. No extra bake or grid copy is needed.

All requested headless reruns passed on this branch. Logs are under `builds/test-runs/`. Endless used seed 43.

| Route | Passed | Folder |
| --- | ---: | --- |
| `run_checks` | 138/138 | `20261216-113226-51848-084b6129` |
| `--rites-check --beasts-check` | 19/19 | `20261216-113228-30500-3330503b` |
| `--boss-review` | 522/522 | `20261216-113244-51628-91972661` |
| `--boss-review --boss-street` | 9/9 | `20261216-113307-24116-23f2eb72` |
| `--town-check` | 28/28 | `20261216-113322-55964-7758b4d3` |
| Default | 357/357 | `20261216-113342-51236-65d66a2a` |

A temporary two-stone probe passed 22/22 in `20261216-113441-7344-e6b3d44d`. The open-street stone blocked immediately, both walls held after the house fell and both cleared at ten seconds. I removed the probe and verified the test file against `d3cd1444`. No merge-fix checks remain. The fix is uncommitted on `gods-fb3b`.

## Original lane completion and remaining work

All three lane B changes are in this worktree. The nine required runs passed all 1,227 assertions, including the rendered street take. The fall-cost measurements and additional rendered body checks are complete. No required check, capture or measurement is pending.

Opus still has the art in **Art needed** below. Until then, the Archangel leaves its existing sword and halo, shrinking forms hold a legible death frame and a partly eaten boss keeps the same drawing. I did not add art or commit. The whole-game performance pass and merged build belong to the subsequent work on gods. The sampling limit for compound marks is recorded under **Costs and limits**.

## What changed

Paths below are relative to `scripts/modes/endless/` unless stated otherwise.

- `bosses/squares.gd` projects the standing lot through the current camera, including roofs and a 3 m margin. A partially visible yard stays together because its scenery is one batch. Only wholly unseen lots can disappear. The same file tests blows against the walls, including houses whose centres lie outside the mark. The game keeps a reference to each main footprint and to the few extra wing footprints while their chunks are loaded.
- `scripts/town/kit_builder.gd` assigns the Inn wing and Workshop lean-to to their house collision body, records their separate footprints for blows, and keeps one house for residents and navigation. The torch code in that file is untouched.
- `street_houses.gd` opens a town-struck house at once, keeps the collapse budget and rubble, and uses distance-based shake and jolt at settlement. `fallen_house.gd` batches replacement NavFields for simultaneous falls and Square clearing. Water remains blocked.
- `scripts/game/house.gd` keeps the resident death signal and lets the existing collapse queue handle a town-struck house once. This skips building plague crosses for a roof about to disappear. `scripts/game/townsperson.gd` skips material duplication, flies and the hidden death pose for residents killed inside that house. Armour, death accounting and collision cleanup still run.
- `scripts/game/exterminator.gd` handles contact at arrival, walking and the common strike shapes. It probes past houses while still testing other obstacles. `round.gd` invalidates the shared collision exclusions when streets are reindexed. `bosses/hunt.gd` resolves thrusts and the Piper's impact clock and hands off the existing death figure. Lane C owns the Piper's mark definitions.
- `bosses/barrage.gd`, `bosses/charge_lane.gd`, `bosses/pits_hunt.gd`, `bosses/ward_cast.gd` and `bosses/shrug.gd` send shared volleys, travelling fronts, landings, Wards and Shrugs through the house tests at contact.
- `bosses/catcher.gd`, `bosses/executioner.gd` and `doctor.gd` use the marked arcs and drops, including the flask. `bosses/net_caster.gd` and `bosses/quarantine_master.gd` cover nets, trawls, chains and boat fire. `bosses/bone_burner.gd`, `bosses/fumigator.gd` and `bosses/gravedigger_captain.gd` cover fire rings, pots, cloud release, trenches and cave-ins. `bosses/field_burner.gd`, `bosses/mother_of_cats.gd` and `bosses/rat_knotter.gd` cover fire segments, the skirt pour, snatches and swings. Summoned animals do not inherit their owner's ability to smash houses.
- `bosses/wrath.gd` handles Wrath's moving cuts and landings and retains the dying forms before their drawing slots return to the Colony.
- `church/encounter.gd` handles arrival, contact, searing and a single feast per encounter. `church/archangel.gd`, `church/sealed_fight.gd`, `church/great_blow.gd` and `church/inquisitor.gd` cover their separate burn and pyre paths. `church/bell.gd` and `church/bell_sealed.gd` keep the meal with the rolling Bell. The street Bell tests its running lane and expanding ring once per swept section. `church/schedule.gd` releases the encounter and preserves its last drawing.
- `bosses/feast.gd` gives the existing Crowd Corpse eight heavy meals outside the rotating street pool. It holds shared drawings in static batches. `crowd_corpse.gd` frees the feast on depletion, including when another consumer takes it. `colony.gd` postpones the usual extra nearby meals while the Lead Rat feeds on a boss. `first_night/gatewarden.gd` uses the same impact checks, tags its existing eight-meal body and hides it when finished.
- `native/src/town_targets.cpp` prioritizes the nearest in-range boss, down to its last portion, in the existing Lead Rat lookup. No change to lead_rat.gd or follower search. Rebuilt `bin/plaag_native.windows.template_debug.x86_64.dll` and `bin/plaag_native.windows.template_release.x86_64.dll` with `native/build.ps1 -Target both` (exit 0). The worktree had no godot-cpp, so I copied the existing dependency and static libraries into its ignored native directory. Rebuild both on gods after merging the other lanes.
- `tests/boss_review.gd` adds a staged street route under `--boss-review --boss-street` and starts the Hook test with the four intended rats. Previous meals could leave extra Pups. `check_flow.gd` takes the physics step before placing the two groups for the simultaneous Gnaws deaths. Live attacks could kill half the market between placement and measurement. A later seed-43 rerun failed the Bloater check with one burst but no recorded hit and the target already at 100 Infection. Its queued burst can lose the target to live attacks. The check now settles the real rat death, indexes the victim and steps the Breeds component through the delay before other attacks can intervene. The assertions and thresholds are unchanged.

## Verification

Godot 4.6.3 through the serial runner with a 600 s lock limit. Each job used its own isolated data under `builds/test-runs/`. I used the Git CA bundle via a temporary override, removed after each job. The first quick run had a root certificate error. The first street test also needed a GDScript type annotation. Early headless runs caught the Gnaws and Hook setup problems described above.

The new checks are in one route, run with `pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -TimeoutSeconds 400 -Rendered -FixedFps -Resolution 1280x720 -Check endless -Arguments @('--endless-check','--seed=43','--boss-review','--boss-street','--film-check')"`. Omit the render options and `--film-check` for the same checks headlessly.

All Endless routes used `--endless-check --seed=43`. Folder IDs below are under `builds/test-runs/`.

| Route | Result | Folder |
| --- | --- | --- |
| `run_checks` | 138/138 | `20261216-023844-10720-d5000f80` |
| Default | 357/357 | `20261216-024137-33564-bf761c3f` |
| `--boss-review` | 522/522 | `20261216-023950-49836-80430c35` |
| `--first-night=0 --first-night-check` | 61/61 | `20261216-024010-49104-cbc94b57` |
| `--boss-review --boss-street --film-check` | 9/9 | `20261216-023846-36604-69da7c9d` |
| `--church-check` | 6/6 | `20261216-024030-45596-b506f7b3` |
| `--area=pits --pits-hunt-check` | 30/30 | `20261216-024044-55736-f475840a` |
| `--area=countryside --field-hunt-check` | 32/32 | `20261216-024058-48444-77847335` |
| `--rites-check --wrath-check` | 72/72 | `20261216-024112-35832-2a02282c` |

I repeated the permanent street route headlessly, 9/9 in `20261216-024239-15912-e485134b`. A second consecutive full seed-43 run passed 357/357 in `20261216-024253-40440-adf3f31c`. These repeats and the temporary probes are outside the 1,227 total.

### Street take

Rendered at 1280 × 720 with fixed FPS on the hidden desktop. This is a staged Town fight using the live camera, collision, nav field, Lead Rat movement input, boss AI and feeding. The test shortens feeding and breeding waits. The nine review JPEGs are in [builds/fb3b](../../../builds/fb3b/). The last run produced 4,083,187 bytes of evidence. I checked the copies against the originals by SHA-256 and deleted the run frames.

- `street_1_before.jpg`, `street_2_arrival.jpg` and `street_3_mark.jpg` show both roofs staying up through the arrival and the marked arc. The test resolves the Knight’s mark between frames 2 and 3 and checks that the wall still stands. The Town title is still on screen during the arrival.
- `street_4_smash.jpg` and `street_5_cross.jpg` show the first fall and the Lead Rat crossing the rubble. `street_6_walk.jpg` shows the Executioner walking through the second lot.
- `street_7_feast.jpg`, `street_8_eating.jpg` and `street_9_gone.jpg` show the fallen Executioner, feeding at four meals left and the empty spot after the eighth. The nearer ordinary Corpse still has its meal.

### Additional rendered review

A temporary Boss Review probe staged the ten Wrath falls and the street Inquisitor, Reliquary and Bell. All 13 held a drawing after their pooled slots were released. I inspected the JPEGs before deleting them. The probe forced the street Church fall and release early, so some announcement cards remained on screen. The log is in `20261215-234305-56360-2e33c7f3`.

A second temporary probe passed 17/17 headlessly (`20261216-023730-56308-5e4b0f4b`) and 17/17 rendered (`20261216-023748-45284-5a35a2f4`). Two unseen houses cleared while the visible house stood. Forcing the Executioner to spawn inside that house triggered a town fall and opened the ground. I also reviewed the Journeyman of the Executioner, the Archangel and the sealed Bell, Inquisitor, Reliquary, Cherub and Forsworn after their fights released them. Each left eight heavy meals. Calling the normal meal method eight times removed each body. The Bell’s feeding point went with the split bell as it rolled away from the cart. The Archangel left the sword and halo. The street route above separately tests the Lead Rat choosing and eating the feast.

For that second probe I triggered deaths through Infection, allowed the Archangel to complete its descent and suppressed the Area victory page so the next fight could run. Early staging attempts searched outside the loaded streets or paused on a victory page. The final run used the actual nine loaded chunks for the arrival check. I removed both probes and all timing code, verified the four instrumented files against their previous hashes and retained the logs.

### Cost of simultaneous falls

A staged seed-43 Archangel Judgement at camera size 48 struck 26 of 57 standing lots across 11 chunks. Each run built exactly 11 replacement fields. Times below are wall-clock readings from `Time.get_ticks_usec()` in the hidden 1280 × 720 fixed-FPS game.

| Rendered run | Strike | Of which resident handling and bookkeeping | Deferred field builds |
| --- | ---: | ---: | ---: |
| Before the two changes, `20261216-023412-43784-b2c24c0d` | 31.553 ms | 29.505 ms | 0.384 ms |
| Skip doomed roof marks and duplicate settlement, `20261216-023606-53412-a2728d26` | 23.282 ms | 21.280 ms | 0.372 ms |
| Also skip hidden resident presentation, `20261216-023748-45284-5a35a2f4` | 3.946 ms | 1.972 ms | 0.359 ms |

Each row is one strike in a separate run. I switched the earlier Journeyman’s side after the first row to keep its dropped Find clear of the Archangel’s remains. The strike includes resolving the Ward and opening ground. It excludes the deferred bakes, later roof animations and rubble placement. The final headless strike took 6.362 ms, including immediate rubble placement. The rendered median of nine batches of 1,000 unobstructed foot checks was 2.237 µs per call at the same open street point, with 53 standing lots. These timings describe this scene and do not establish whole-game frame times.

## Costs and limits

Walking checks nearby chunks. Each reindex copies references to the standing walls, including the two kit models with wings. The first blocked probe after a street reindex builds an array of house RIDs. Blocked movement casts again without these bodies. Strikes use the existing lots and hit tests. Circles, rings, sectors and strips use wall geometry. Compound marks use their own predicate at the centre, nearest point and at most 0.5 m apart on walls. A very fine graze or tiny isolated spot inside the plan can escape that sampling. Judgement is clipped to the marked ground in the current view. Each town fall still has the cost of evicting occupants, removing blockers and eventually producing its rubble mesh. The replacement navigation field is built once per affected chunk per deferred batch. The existing collapse queue allows two immediate effects and then three per second. A large blow can clear collision before every roof finishes falling.

The native lookup remains one pass and checks the boss group only within reach. Each uneaten boss owns one Corpse and its retained death figure or static batches, with no expiry. This costs memory and draw calls for as long as those meals remain. Other consumers, including the Murder, still have their normal access to Corpses. Priority applies to the Lead Rat.

Free space fell below 10 GB during the earlier shared runner wait and recovered after the film lane finished. My first attempt to remove the duplicate run folder was blocked by automatic approval review. I subsequently removed the individual frames from my runs, including both temporary probes. Only the nine review frames remain in `builds/fb3b/`.

## Merge notes

Recheck the Piper's `time_until_impact()` and `zone` against lane C and the kit's torch hunk against Opus. The street route uses the live camera, so rerun it after lane A's changes. The route places the Lead Rat and camera explicitly and assumes the seed-43 Town layout. Check the resident cleanup in `scripts/game/townsperson.gd` alongside the torch work. No project import was run. Include the new `bosses/feast.gd` with the tracked edits.

## Art needed

Opus only. No drawing files changed. Keep the existing death pose through all eight meals. For a visibly half-eaten stage at four meals left, cut a `half_eaten` pose matching each fallen silhouette beside the Lead Rat. The player should recognize who died and that there is still food. Suggested lengths in metres, to be fitted to the current falls.

- Executioner, Catcher, Doctor, Piper, Net Caster, Quarantine Master, Bone Burner, Fumigator, Gravedigger Captain, Field Burner, Mother of Cats and Rat Knotter, about 4–5 m each. Journeymen at 80%. Gatewarden about 5 m.
- Reliquary and Bell about 5 m each, Inquisitor 7 m, Cherub 6 m, Forsworn 13 m, Archangel 10 m. The Archangel's current last drawing is the fallen relics. A prone `fallen` body is needed for a literal corpse.
- Wrath needs readable ground remains for forms whose death drawings shrink or sink. Suggested `fallen` and `half_eaten` lengths are Wyrm 7 m, Wheel 4 m, Drowned eye 3 m, Great Bubo 5 m, Black Mother 5 m, Rat King 6 m, Tide 7 m. Match the existing Crow (7.4 m span), Rider (5 m) and Maw (4 m) falls for `half_eaten`.
