---
type: handover
title: Lane A9 regression checks
description: Feral cat bisect, regression fixes, full check results, fixed signatures and rendered First Night timing on 15 December 2026.
---

# A9 · Feral cats and the full check sweep

15 December 2026 · `gods-perfa` at `443094fb` · seed 43

## Outcome

* The swarm was biting the cat. The field fixture had depended on a Swipe. Keep the fixture change in `scripts/modes/endless/check_field_hunt.gd` with the single extra assertion in `tests/boss_review.gd`.
* The rendered quest tour exposed a shader allocation regression. Keep the paired rollback in `scripts/game/character_model.gd` and `shaders/ink/ink_surface_shared.gdshaderinc` together.
* `scripts/modes/endless/walk_on_film.gd` now samples the restored Colony at the transfer. The street continues playing during the uncover.
* All four fixed signatures match. No native, targeting, combat, timing or save changes. The broad sweep still has failures, listed with their controls below. The full rendered First Night comparison at the end reproduces the failure before either performance lane.

## What broke

The old field hunt depended on an unacknowledged hit from the Lead Rat. The **first failing merge was `0cc4695d`**, the directional Swipe, before both performance rounds. The last build before either performance round (`4c17e08d`, parent of `48b43753`) and today's build delivered **the same seven Adult Bites** to the staged cat. The follow-up authorized a fixture correction in `scripts/modes/endless/check_field_hunt.gd`. The corrected hunt passed 32 of 32 and `--boss-review` passed 215 of 215. There is no missing hit to restore in production.

The field hunt places the cat 0.4 m to the Lead Rat's right and scatters 14 Adults on a 0.7 m ring. It holds the cat still, rings the Bell for three seconds and waits four. Adults start with staggered Bite timers (`native/src/colony_sim.cpp`). They can leave the cat and bite other targets. The Bell trace saw five Bites on the cat, then different target IDs. Counting **the entire four seconds**, including the return, gives seven.

| Build | Adult hits | Lead hits | Infection before the last hit | Outcome |
|---|---:|---:|---:|---|
| `257b98a2`, parent of Swipe | 4 | 1 | 93.716634 | Killed |
| `0cc4695d`, Swipe | 7 | 0 | 80.328543 | Survives at 93.716634 |
| `4c17e08d`, before performance | 7 | 0 | 80.328543 | Same |
| `443094fb`, merged | 7 | 0 | 80.328543 | Same |

An Adult added 13.3880905794824. The old Lead Rat hit, second in the sequence, added 53.5523623179297, equivalent to four Adult Bites. Eight equivalents cross 100. In the new setup both traces printed `CAT_RANGE heading=(0.0, 0.0, 1.0) cat_dir=(1.0, 0.0, 0.0) swipe=false n=14`. The angle is 90° and the half-angle in `scripts/components/bite_component.gd` is 72°. Before this fix the fixture was unchanged across these revisions.

The cat appears in the live target list and in the Colony events. At this population `native/src/combat.cpp` uses the linear search (the indexed path starts above 128). `TownTargets` dispatches the meter by handle in event order. `StreetStrikes::bite_host` delegates this CharacterBody3D to the original Infection component. The ordinary StreetWalker shortcut does not apply. The failed run never reaches the cat's death or corpse handling.

## Bisect and evidence

I narrowed the first-parent history with a project snapshot inside this worktree. I rebuilt both historical DLLs with `./native/build.ps1 -Target both` at `4c17e08d`. The earlier two revisions have the same native sources. Current runs used the merged DLLs. I restored all diagnostic probes. To reproduce, use the field hunt command below at each revision. For the trace, record target, Lead flag, gain and meter at Bite entry, filtering to `FeralCat_3`. Ignore the earlier pouncing cat and the forced Ward kills.

All rows here ran `--endless-check --area=countryside --field-hunt-check --seed=43`. Job IDs locate the logs in `builds/test-runs/<job>/endless/godot.log`. Times are runner seconds including lock waits.

| Revision and observation | Job | Exit | s | Result |
|---|---|---:|---:|---|
| `443094fb` untouched | 20261215-135543-30236-12bd66d6 | 1 | 38.73 | `ENDLESS_FIELD_HUNT checks=32 failed=1` |
| `443094fb` Bell and dispatch | 20261215-135649-50496-b4f02097 | 1 | 38.54 | `ENDLESS_FIELD_HUNT checks=32 failed=1` |
| `4c17e08d` before performance | 20261215-135925-8744-4247683f | 1 | 18.76 | `ENDLESS_FIELD_HUNT checks=32 failed=1` |
| `257b98a2` parent | 20261215-135953-20136-8461a027 | 0 | 50.41 | `ENDLESS_FIELD_HUNT checks=32 failed=0` |
| `0cc4695d` Swipe, meter trace | 20261215-140049-49748-bb4577af | 1 | 85.11 | `ENDLESS_FIELD_HUNT checks=32 failed=1` |
| `257b98a2` gain trace | 20261215-140316-48076-14b1890f | 0 | 44.66 | `ENDLESS_FIELD_HUNT checks=32 failed=0` |
| `4c17e08d` gain trace | 20261215-140410-50716-7c5cfa8d | 1 | 13.32 | `ENDLESS_FIELD_HUNT checks=32 failed=1` |
| `443094fb` gain trace | 20261215-140424-50812-99f516af | 1 | 108.02 | `ENDLESS_FIELD_HUNT checks=32 failed=1` |

Every failed row above reported `Mother of Cats: the swarm can kill her feral cats (killed=0->0)`.

## Regression check

`tests/boss_review.gd` reuses the real Mother and her cat immediately after the pounce. One assertion requires the cat to die **and** the Mother's kill count to advance once. The check holds the Adults beside the cat five metres from the Lead Rat for at most 90 physics frames. Only positioning is staged. The real Colony, target discovery, timers, damage and kill notification run as in play. This covers the small-swarm dispatch path on every performance lane's existing `--boss-review` route. It does not assert that a roaming group always stays with a particular target.

| Diagnostic run before applying the fix | Job | Exit | s | Result |
|---|---|---:|---:|---|
| Remove the cat from `townsfolk` immediately after spawning | 20261215-144544-21500-6efcab2b | 1 | 75.66 | `BOSS_REVIEW checks=215 failed=1` |
| Hold the 14 field-hunt Adults on the cat each tick | 20261215-144701-16236-03a247ad | 0 | 211.97 | `ENDLESS_FIELD_HUNT checks=32 failed=0` |

The first control failed only `The swarm kills a feral cat without a Swipe`. The unmodified target passed all 215 checks. The second control used the existing `biters` array inside the live-cat branch after assigning `prey_cat.global_position`. I applied the same placement in `check_field_hunt.gd` at the owner's request.

```gdscript
for id in biters:
    if sim.has_rat(id):
        sim.set_rat_position(id, prey_cat.global_position)
```

This keeps the threshold, time limit and real targeting. The rerun on the final fixture was `20261215-153202-33796-407bf480` and the paired boss review was `20261215-153417-50292-875a4cd0`. The first field row of the sweep predates that edit. No other route calls this fixture.

## Two more corrections

### Rendered quest tour

The 1280×720 fixed 30 fps quest tour completed `RITES_FLOW checks=41 failed=0` on both builds. At `443094fb`, job `20261215-154849-7832-a62d1f08` also logged 783 instances of `Too many instances using shader instance variables` followed by allocation errors. The runner failed it. The identical route at `4c17e08d`, `20261215-165247-47340-af3992fe`, was clean.

Round one's `0b8f8c79` put `instance uniform vec2 actor_plague` on the shared non-Crowd shader. That consumes instance storage on ordinary scenery too, even where the material fallback is used. I restored just `scripts/game/character_model.gd` and `shaders/ink/ink_surface_shared.gdshaderinc` to their `4c17e08d` contents. Clean actors still share a material. An actor needing Infection or an explicit private slot gets its own material on demand. The seed draw, plague inputs, shader math and Crowd path are preserved. No engine setting or buffer cap changed. Restoring those two files alone cleared the errors on `20261215-172931-37192-1a127ebf`, 41 of 41. The trade-off is material copies on affected characters. Round one's lane B handover found no separate frame-time benefit from the instance parameter.

A temporary branch in the existing boss-review scene placed two real `townsperson.tscn` actors above the paused Town street, both with RNG seed 43. The right actor received `apply_direct(75.0)` after six draws, plague seed 8.27761828899384. SHA-256 of **all viewport image bytes** at 1280×720, fixed 30, matched across `20261215-172742-25072-f12187ff` (before, 47.51 s) and `20261215-172838-49060-08d60d61` (after, 51.06 s). Both exited 0. See the `TINT` lines. No new art or poses are needed. These frames only establish equivalence for the sampled states.

| Frame | Both builds |
|---|---|
| 5, clean | `a14fd767648885bf6f05204b5e98bf778b696b97bc7279cb72eae50a17019981` |
| 11, infected | `727977a82ac48d452bded49de094fad3aa4d213f8c4f636a1b7543f90b5014ed` |

### Walk on

The old film read the follower count after loading and the uncover. By then the Harbour was playing. It failed twice on the merged build with 69 → 70. In a temporary trace even the end of LoadingScreen was late. Town time went from 8.32 to 10.28 by then and the toll went from 52 to 54 (`20261215-173826-49196-1edbb3a4`). The earlier build reached the same point at 9.60 with only one additional death (`20261215-173928-42444-09d3d245`).

In `scripts/modes/endless/walk_on_film.gd`, read the real count when the restored round reports `scene_changed`, before its first physics step. Keep exact equality and still report the later live count. No pause, player rule, transfer or loading change. The same film `20261215-174045-30868-4cb5d450` now prints `WALK_ON ok   Colony carried (69 -> 69), 70 after uncover`. The transfer is exact.

## Other findings

* Direct Abbey start failed `Abbey: a routed Nun reaches her chapel and the Guard answer her handbell` at `check_areas.gd:711` on both revisions. Both reported two Nuns, zero bells and six processions. Entering by Walk on from the Countryside does not execute this fresh-start assertion. The independent Archangel checks passed.
* First Night death at lesson 0 passed its 12 assertions on both revisions. The runner correctly failed both on teardown. Both `stderr.log` files report `WARNING: ObjectDB instances leaked at exit` and `ERROR: 1 resources still in use at exit`.
* All three street studies gave matching failures on `4c17e08d` and `443094fb`. In `street`, `STREET_RESIDENT plated=false shed=true` failed the initial uniform check. In `elites` all eight cast but all eight still printed `STREET_TROPHY_MISSING` with `state=gnaw` at the stack check. In `blows` the Executioner took 60 on both revisions and the Archangel took none on either (`STREET_BLOW Archangel start=60 lost=0 wounded=0 feed=0.0 final=60`). These are old. I left all three probes and the game rules alone.

### Rendered failures and timing controls

The first pass covered 55 rendered routes, including diagnostic films. 38 exited cleanly. All 17 other routes were repeated at `4c17e08d`. Thirteen also failed there. The quest tour and Walk on corrections above account for two of the remaining four. Journeymen and Maw death are clock-sensitive, with the original failing modes still at risk. The table below describes the failing observations. All those logs are retained, including runs where a reassuring last line concealed an error.

| Observation | Disposition |
|---|---|
| Endless, 5 failures | Identical on both. Free Landmark reward, mouse Skip payment, closing the Blight hand, Bloater bystander and simultaneous spill/jolt. |
| Trade, 3 failures | Identical on both. Displayed premium, paid purple and Rib Cage price/reroll. |
| Three folk films | Both missed peasant rally/break and Reaper sweeps, thrown earth, lashes and Pit Watch hue, Sailor hook and Harbour Watch hue. The dedicated headless folk routes passed. |
| Harbour hunt | Both missed net mark and haul at fixed 30. The film waits 600 wall-clock ms against a 1.15 simulation-second mark. At ordinary speed the merged hunt passed, including both net checks. |
| Director and boss bar | Both observed Miller twice and failed both Archangel layer checks respectively. |
| Finds | Censer struck 0+0 on both. The initial merged film also read 3.1 after the Rind. The same run repeated after the material rollback read 3.0 as in the older build. The additional tenth was not reproduced. |
| Announcement flow | Both missed the real hunter announcement and street resumption. |
| Menu loop | Both printed `MENU_FILM ok=true` after reading a freed panel's `visible` in `scripts/ui/menus/menu_film.gd:454`. Both hit the 900 s execution timeout. |
| Altar site smoke | Both printed `SITE_FILM done` with invalid dictionary key `broken/altarContagion` in `cut_figures.gd:87`. This route poses the site by hand. |
| Catcher raid film | The typical-build bot lost in 12.1 s on both. This reports a played outcome. |
| Journeymen | Fixed 30 failed on the later arrivals on the merged build. The older build passed. The script runs uncapped three-wall-second measurements twice per kind. Forcing a simulation step per frame advances a machine-dependent amount of game time. Running the intended wall-clock film with no fixed step passed on the merged build. |
| Maw death | The live-clock merged run reached the 200-frame ceiling while still tallying. The older build finished on frame 200. With a fixed 30 fps clock the merged build finished cleanly in 137 frames. |

The last two are sensitive to how a film counts frames against time. The ordinary and controlled runs are shown separately below. I made no changes to those films.

## Fixed-lap equality

I checked 21.67 GiB free before packing. `pwsh -NoProfile -File docs/work/gods/perf/perf_run.ps1 pack` created `20261215-174609-33460-a03f673e` in 67.82 s. The export runner reported exit 1 for `ERROR: Failed to read the root certificate store.` even with the workaround. Its engine log ends the export with `[ DONE ] savepack`. The PCK ran both presets. Staged and worktree release DLLs both hash to `6860b7a19f05989f6b77d4a83a71d291a35c6a9a4437f4ee55bc800d4df92848` (SHA-256).

One run of each on that pack, 1920×1080 at fixed 144 fps. Each lap had 1440 frames, **600 ticks and zero missed**. All four signatures match the supplied baseline exactly. These are equality checks only.

| Preset | Job | s | Exit | Lap 1 signature | Lap 2 signature | Result |
|---|---|---:|---:|---:|---:|---|
| `laps_street_fixed` | 20261215-174719-44024-f13280d4 | 106.42 | 0 | 2577598181 | 2763012653 | `RITES_FLOW checks=9 failed=0` |
| `laps_late_fixed` | 20261215-174907-48660-c921c993 | 75.38 | 0 | 2154779250 | 2938553636 | `RITES_FLOW checks=10 failed=0` |

## Check coverage and reproduction

Godot 4.6.3 through `pwsh -NoProfile -Command "./tests/run_tests.ps1 ..."`, one job at a time, `-LockWaitSeconds 600`. The examples below show the common form. `run_checks` takes no game arguments. Use `-Check shire` for Shire and `-Check endless` for the other routes. Add `--seed=43` to each game launch. A route marked `probe` uses `--endless-probe` in place of `--endless-check`. For the rendered table add `-Rendered -Resolution` with the listed size. Fixed means `-FixedFps` at 30, the runner default for headless game checks. Durations include contention for the shared runner. Exit is the runner's exit, which can fail even when the game reports no failed assertions.

```powershell
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check endless -TimeoutSeconds 490 -LockWaitSeconds 600 -Arguments @('--endless-check','--area=countryside','--field-hunt-check','--seed=43')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check endless -TimeoutSeconds 490 -LockWaitSeconds 600 -Arguments @('--endless-check','--boss-review','--seed=43')"
```

For each sweep row see `builds/test-runs/<job>/summary.txt`, `route9.json` for the exact runner options, and `<check>/godot.log`, `stdout.log` and `stderr.log` under that job. Captures were read, hashed and removed. Where images were produced, `shots9.txt` records the filename, byte count and hash. Long diagnostic lines are shortened around the verdict. The first sweep ran on merged code with the new boss assertion. The corrected field hunt and paired boss review follow the street studies in the headless table. The last six headless rows repeat affected checks after the material and Walk on corrections. The final rendered rows show the verification runs, in chronological order. The runner used disposable saves. The temporary CA bundle override pointed at Git's CA file and was removed or restored after each job.

Town's hunt coverage is in Town and boss review. The Town area check walks on into Harbour. Starting that route directly in Harbour would contradict its fresh-Town assertion. Church has a dedicated Archangel check plus the area progression checks. Abominations are exercised inside Endless and the rites routes. There is no separate `--abominations-check` or `--town-hunt-check` in this revision. Films below include the game's self-checking films and the checks with capture-specific branches. Pure art galleries, parameterized bot runs and profiling modes have no fixed acceptance verdict and are outside the sweep.

### Headless

| Route | Job | s | Exit | Result |
|---|---|---:|---:|---|
| `run_checks` | 20261215-140814-50756-f0217f3c | 1.33 | 0 | `CHECKS_QUICK checks=138 failures=0 elapsed_ms=402` |
| `--area=countryside --field-hunt-check` | 20261215-140817-50388-86f2e708 | 12.19 | 1 | `ENDLESS_FIELD_HUNT checks=32 failed=1` |
| `--boss-review` | 20261215-140830-6692-6f920d53 | 13.12 | 0 | `BOSS_REVIEW checks=215 failed=0` |
| `--town-check` | 20261215-140844-48252-846fdb60 | 14.25 | 0 | `TOWN_FLOW checks=28 failed=0` |
| `--area=harbour --harbour-hunt-check` | 20261215-140859-17088-50151605 | 46.50 | 0 | `ENDLESS_HARBOUR_HUNT checks=38 failed=0` |
| `--area=pits --pits-hunt-check` | 20261215-140947-48496-aaffe195 | 46.57 | 0 | `ENDLESS_PITS_HUNT checks=30 failed=0` |
| `--church-check` | 20261215-141034-39588-bab795f8 | 46.40 | 0 | `ENDLESS_CHURCH checks=6 failed=0` |
| `--area=harbour --harbour-folk-check` | 20261215-141122-40028-76685c99 | 44.33 | 0 | `ENDLESS_HARBOUR_FOLK checks=14 failed=0` |
| `--area=pits --pits-folk-check` | 20261215-141207-50964-d1ee0978 | 46.10 | 0 | `ENDLESS_PITS_FOLK checks=14 failed=0` |
| `--area=countryside --field-folk-check` | 20261215-141255-29384-60d192ca | 46.68 | 0 | `ENDLESS_FIELD_FOLK checks=15 failed=0` |
| `Endless` | 20261215-141342-41016-bd715602 | 66.72 | 0 | `ENDLESS_FLOW checks=357 failed=0` |
| `--foundations-check` | 20261215-141450-8712-5e0a19b4 | 46.06 | 0 | `ENDLESS_FOUNDATIONS checks=15 failed=0` |
| `--surge-check` | 20261215-141537-39960-369a0d6d | 62.63 | 0 | `SURGE_POINT checks=4 failed=0` |
| `--glutton-check` | 20261215-141641-48144-67bc3664 | 12.72 | 0 | `ENDLESS_GLUTTON checks=10 failed=0` |
| `--first-night=0 --first-night-check` | 20261215-141654-48976-f1913872 | 93.17 | 0 | `FIRST_NIGHT_CHECK checks=61 failed=0` |
| `--first-night=0 --first-night-check=death` | 20261215-141828-34912-96100e59 | 12.68 | 1 | `FIRST_NIGHT_CHECK checks=12 failed=0` `runner FAIL` |
| `--shire-check --shire-reached=pits --shire-reveal` | 20261215-141842-33624-54480660 | 12.37 | 0 | `SHIRE PASS 0 failure(s)` |
| `--rites-check` | 20261215-141855-44968-821b3997 | 82.84 | 0 | `RITES_FLOW checks=23 failed=0` |
| `--rites-check --colony-check` | 20261215-142019-29484-a6526709 | 12.47 | 0 | `RITES_FLOW checks=13 failed=0` |
| `--rites-check --trade-check` | 20261215-142033-39924-d2830a7e | 110.06 | 0 | `RITES_FLOW checks=14 failed=0` |
| `--rites-check --beasts-check` | 20261215-142224-49256-f488f947 | 21.21 | 0 | `RITES_FLOW checks=19 failed=0` |
| `--rites-check --beasts-town` | 20261215-142246-46128-fecac793 | 31.89 | 0 | `RITES_FLOW checks=2 failed=0` |
| `--rites-check --wrath-check` | 20261215-142320-46620-07f23d3a | 76.13 | 0 | `RITES_FLOW checks=72 failed=0` |
| `--rites-check --quest-tour` | 20261215-142437-21016-01901e88 | 64.22 | 0 | `RITES_FLOW checks=41 failed=0` |
| `--rites-check --discovery-tour --area=town` | 20261215-142542-29716-ef336742 | 81.69 | 0 | `RITES_FLOW checks=20 failed=0` |
| `--rites-check --discovery-tour --area=harbour` | 20261215-142705-36720-091e2abf | 16.64 | 0 | `RITES_FLOW checks=20 failed=0` |
| `--rites-check --discovery-tour --area=pits` | 20261215-142722-1920-04a96e82 | 15.85 | 0 | `RITES_FLOW checks=20 failed=0` |
| `--rites-check --discovery-tour --area=countryside` | 20261215-142739-47492-7a839637 | 145.17 | 0 | `RITES_FLOW checks=21 failed=0` |
| `--rites-check --discovery-tour --area=abbey` | 20261215-143006-50232-6ec503f3 | 11.75 | 0 | `RITES_FLOW checks=20 failed=0` |
| `--areas-check --area=town` | 20261215-143019-3876-ad752ada | 13.96 | 0 | `ENDLESS_AREAS checks=55 failed=0` |
| `--areas-check --area=pits` | 20261215-143033-33008-dfb727bc | 12.08 | 0 | `ENDLESS_AREAS checks=21 failed=0` |
| `--areas-check --area=countryside` | 20261215-143047-12480-695011a7 | 24.20 | 0 | `ENDLESS_AREAS checks=54 failed=0` |
| `--areas-check --area=abbey` | 20261215-143112-47340-e1ebca1b | 13.45 | 1 | `ENDLESS_AREAS checks=13 failed=1` |
| `--landmark-check` | 20261215-143126-14452-89454cf9 | 14.36 | 0 | `ENDLESS_REVISIT checks=28 failed=0` |
| `--clock-review` | 20261215-143142-40384-162f42c5 | 14.11 | 0 | `CLOCK_REVIEW checks=8 failed=0` |
| `--town-check --no-numbers` | 20261215-143157-16584-d7ffe487 | 42.54 | 0 | `TOWN_FLOW checks=28 failed=0` |
| `--boss-review --boss-close` | 20261215-143241-38312-2ecec8e0 | 237.29 | 0 | `BOSS_REVIEW checks=4 failed=0` |
| `--boss-timeline --clock-small` | 20261215-143639-41628-426d399d | 250.56 | 0 | `CLOCK done ... checks=8 failures=0` |
| `--boss-timeline --clock-large` | 20261215-144051-46972-5380eb69 | 128.87 | 0 | `CLOCK done ... checks=8 failures=0` |
| `--boss-timeline` | 20261215-144302-44212-d95ad711 | 159.73 | 0 | `CLOCK done ... checks=14 failures=0` |
| `--shire-check` | 20261215-145205-47576-30fef7d1 | 445.53 | 0 | `SHIRE PASS 0 failure(s)` |
| `--shire-check --shire-reached=abbey --shire-ravage --shire-won --shire-reveal` | 20261215-150111-48468-23ef25a5 | 187.99 | 0 | `SHIRE PASS 0 failure(s)` |
| `--area=abbey --church-check` | 20261215-150421-9976-dd50e259 | 73.92 | 0 | `ENDLESS_CHURCH checks=6 failed=0` |
| `--rites-check --with-quests` | 20261215-150535-48252-f5590413 | 105.89 | 0 | `RITES_FLOW checks=64 failed=0` |
| `probe --god --street-study=street` | 20261215-150722-51112-a72b6d3a | 26.80 | 1 | `STREET_STUDY street errors=1` |
| `probe --god --street-study=elites` | 20261215-150750-8744-3c50d78b | 95.62 | 1 | `STREET_STUDY elites errors=8` |
| `probe --god --street-study=blows` | 20261215-150927-40112-8541c335 | 69.40 | 1 | `STREET_STUDY blows errors=1` |
| `--area=countryside --field-hunt-check` | 20261215-153202-33796-407bf480 | 134.61 | 0 | `ENDLESS_FIELD_HUNT checks=32 failed=0` |
| `--boss-review` | 20261215-153417-50292-875a4cd0 | 27.28 | 0 | `BOSS_REVIEW checks=215 failed=0` |
| `run_checks` | 20261215-174200-37180-dcf6fc26 | 13.66 | 0 | `CHECKS_QUICK checks=138 failures=0 elapsed_ms=417` |
| `Endless` | 20261215-174215-47832-e0ed62b3 | 73.40 | 0 | `ENDLESS_FLOW checks=357 failed=0` |
| `--area=countryside --field-hunt-check` | 20261215-174329-36060-50a3297b | 43.84 | 0 | `ENDLESS_FIELD_HUNT checks=32 failed=0` |
| `--boss-review` | 20261215-174414-41336-9a7deb83 | 27.19 | 0 | `BOSS_REVIEW checks=215 failed=0` |
| `--first-night=0 --first-night-check` | 20261215-174442-13076-a36ea570 | 30.33 | 0 | `FIRST_NIGHT_CHECK checks=61 failed=0` |
| `--rites-check --quest-tour` | 20261215-174514-35720-ad4dafda | 33.54 | 0 | `RITES_FLOW checks=41 failed=0` |

### Rendered

| Route | Mode | Job | s | Exit | Result |
|---|---|---|---:|---:|---|
| `--boss-review --film-check` | 1920x1080 fixed | 20261215-153446-47480-af1b6c3f | 99.55 | 0 | `BOSS_REVIEW checks=31 failed=0` |
| `--town-check --film-check` | 1920x1080 fixed | 20261215-153627-47716-9665472c | 82.88 | 0 | `TOWN_FLOW checks=28 failed=0` |
| `--clock-review --film-check` | 1920x1080 fixed | 20261215-153751-49372-040e4947 | 79.13 | 0 | `CLOCK_REVIEW checks=12 failed=0` |
| `--first-night=7 --first-night-check --first-night-film` | 1920x1080 | 20261215-153911-12352-499f1197 | 141.35 | 0 | `FIRST_NIGHT_CHECK checks=26 failed=0` |
| `--film-check` | 1280x720 fixed | 20261215-154134-47932-718c0650 | 133.46 | 1 | `ENDLESS_FLOW checks=357 failed=5` |
| `--foundations-check --film-check` | 1280x720 fixed | 20261215-154349-44952-7ca39649 | 72.46 | 0 | `ENDLESS_FOUNDATIONS checks=15 failed=0` |
| `--rites-check --film-check` | 1280x720 fixed | 20261215-154502-19280-ac0e9fc3 | 30.16 | 0 | `RITES_FLOW checks=23 failed=0` |
| `--rites-check --beasts-check --film-check` | 1280x720 fixed | 20261215-154533-50316-a54b3933 | 30.72 | 0 | `RITES_FLOW checks=19 failed=0` |
| `--rites-check --wrath-check --film-check` | 1280x720 fixed | 20261215-154605-38964-822e47f9 | 75.93 | 0 | `RITES_FLOW checks=72 failed=0` |
| `--rites-check --trade-check --film-check` | 1280x720 | 20261215-154722-46396-b546959e | 46.73 | 1 | `RITES_FLOW checks=14 failed=3` |
| `--rites-check --discovery-tour --area=abbey --film-check` | 1280x720 fixed | 20261215-154809-48484-67f15d78 | 38.38 | 0 | `RITES_FLOW checks=20 failed=0` |
| `--rites-check --quest-tour --film-check` | 1280x720 fixed | 20261215-154849-7832-a62d1f08 | 72.65 | 1 | `RITES_FLOW checks=41 failed=0` `runner FAIL` |
| `--rites-check --colony-check --film-check` | 1280x720 fixed | 20261215-155002-37332-d594bc9b | 39.43 | 0 | `RITES_FLOW checks=13 failed=0` |
| `--shire-film=start,land,plate,bite --shire-reached=pits` | 3440x1440 | 20261215-155042-5648-55573a1e | 55.28 | 0 | `SHIRE PASS 0 failure(s)` |
| `probe --area=countryside --field-hunt-film` | 3440x1440 fixed | 20261215-155139-46016-b0b2a1d1 | 27.81 | 0 | `FIELD_HUNT_FILM ok=true` |
| `probe --area=countryside --field-folk-film` | 1280x720 fixed | 20261215-155208-8296-2f67f746 | 32.10 | 1 | `FIELD_FOLK_FILM ok=false area=countryside rallies=0 breaks=0 ...` |
| `probe --area=pits --pits-hunt-film` | 3440x1440 fixed | 20261215-155241-28424-271a49c9 | 29.87 | 0 | `PITS_HUNT_FILM ok=true` |
| `probe --area=pits --pits-folk-film` | 1280x720 fixed | 20261215-155312-17936-8493fb9c | 35.26 | 1 | `PITS_FOLK_FILM ok=false area=pits drops=10 earth_thrown=0 ...` |
| `probe --area=harbour --harbour-hunt-film` | 3440x1440 fixed | 20261215-155348-46672-57a76474 | 30.67 | 1 | `HARBOUR_HUNT_FILM ok=false` |
| `probe --area=harbour --harbour-folk-film` | 1280x720 fixed | 20261215-155420-49008-799ab017 | 30.70 | 1 | `HARBOUR_FOLK_FILM ok=false area=harbour guts=3 lures=3 rats_lured=32 knots=3 hooks=0 hues=1 cordons=1` |
| `probe --area=harbour --harbour-sink-film` | 3440x1440 fixed | 20261215-155452-47396-a7495f61 | 30.54 | 0 | `HARBOUR_HUNT_FILM ok=true` |
| `probe --walk-on-film` | 1280x720 | 20261215-155523-9228-4641633d | 41.47 | 1 | `WALK_ON_FILM ok=false area=harbour rats=70 bones=39 toll=54 elapsed=10.5` |
| `probe --rat-burst-film` | 1280x720 fixed | 20261215-155606-50056-15f70ba1 | 26.45 | 0 | `RAT_BURST_FILM ok=true casts=1 killed=28 bursts=28 fallen_node=false elite_sign_visible=false` |
| `probe --beasts-film` | 1280x720 fixed | 20261215-155633-43508-438bf2bb | 33.64 | 0 | `BEASTS_FILM ok=true shots=44 patch_open=339/351 dead_in_row_7 dog_sprang_3 cow_lying carcasses_7` |
| `probe --gnaw-film` | 1280x720 fixed | 20261215-155708-51132-6f58d550 | 37.08 | 0 | `GNAW_FILM ok=true boss:rats_within_1.9m=19,shrugs=1 spills={ 1: 2, 2: 14 } jolts=5` |
| `probe --blight-film` | 1280x720 fixed | 20261215-155746-10076-038b65ab | 24.93 | 0 | `BLIGHT_FILM ok=true dropped_live=11 by_colony=3 by_lead=5 blight=7.67 level=1` |
| `probe --rats-film` | 1280x720 fixed | 20261215-155812-50320-ea430f85 | 32.57 | 0 | `RATS_FILM ok=true patch_open=221/247 motes_dropped_9 colony_took_9 lead_took_5 blow_hit_44 bursts_46_for_44_dead no_bodies` |
| `probe --breeds-film` | 1280x720 fixed | 20261215-155846-8180-ddbc31c3 | 30.66 | 0 | `BREEDS_FILM ok=true patch_open=273 ...` |
| `probe --evolutions-film` | 1280x720 fixed | 20261215-155917-49108-80623394 | 31.89 | 0 | `EVOLUTIONS_FILM ok=true patch_open=273 ...` |
| `probe --journeymen-film` | 1280x720 fixed | 20261215-155950-12956-ad9c0c83 | 138.55 | 1 | `JOURNEYMEN_FILM ok=false ...` |
| `probe --year-film` | 1280x720 fixed | 20261215-160210-43368-ff8499d1 | 42.36 | 0 | `YEAR_FILM ok=true ...` |
| `probe --director-film` | 1280x720 fixed | 20261215-160253-31776-7624d6bd | 42.08 | 1 | `DIRECTOR_FILM ok=false ...` |
| `probe --finds-film` | 1280x720 fixed | 20261215-160336-13900-12364dac | 65.78 | 1 | `FINDS_FILM ok=false crowd_sent=true_people ...` |
| `probe --drop-film` | 3440x1440 fixed | 20261215-160443-24828-adb56853 | 41.40 | 0 | `DROP_FILM ok=true vp=6880x2880 frames=5 ...` |
| `probe --boss-bar-film` | 1920x1080 fixed | 20261215-160525-7272-44d1707c | 84.70 | 1 | `BOSS_BAR_FILM ok=false frames=22 ...` |
| `probe --death-film` | 1280x720 | 20261215-160651-46164-95fdfaa6 | 45.98 | 0 | `DEATH_FILM ok=true variant=plain frames=200 results_from=26 ...` |
| `probe --death-film=maw` | 1280x720 | 20261215-160738-47856-d0c78d24 | 47.72 | 1 | `DEATH_FILM ok=false variant=maw frames=200 results_from=42 ...` |
| `probe --death-film --reduce-motion` | 1280x720 | 20261215-160827-26308-a450ac65 | 52.26 | 0 | `DEATH_FILM ok=true variant=plain frames=176 results_from=15 ...` |
| `probe --announce-film=flow` | 1920x1080 fixed | 20261215-160920-49068-d30755bb | 145.70 | 1 | `ANNOUNCE_FILM ok=false` |
| `probe --loading-film` | 1920x1080 | 20261215-161147-39916-1e1d2ed5 | 56.37 | 0 | `LOADING_FILM ok=true` |
| `probe --loading-film=reduced` | 1920x1080 | 20261215-161244-18168-73d5278e | 55.42 | 0 | `LOADING_FILM ok=true` |
| `probe --loading-film=twice` | 1920x1080 | 20261215-161341-13300-5fb749a0 | 51.46 | 0 | `LOADING_FILM ok=true` |
| `probe --nest-film` | 1920x1080 | 20261215-161433-6372-467e2a95 | 149.15 | 0 | `NEST_FILM ok=true` |
| `probe --nest-film=lesson` | 1920x1080 | 20261215-161703-46932-33803402 | 121.73 | 0 | `NEST_LESSON_FILM ok=true` |
| `probe --nest-pan-film` | 1920x1080 | 20261215-161906-49640-9b7f7d28 | 49.42 | 0 | `NEST_PAN_FILM ok=true` |
| `probe --menu-film=title` | 1920x1080 | 20261215-161957-48504-09df8ed4 | 55.13 | 0 | `MENU_FILM ok=true` |
| `probe --menu-film=esc` | 1920x1080 | 20261215-162054-37600-0d91133d | 41.82 | 0 | `MENU_FILM ok=true` |
| `probe --menu-film=loop` | 1920x1080 | 20261215-162137-44380-077b3b82 | 967.06 | 1 | `MENU_FILM ok=true` `runner FAIL` |
| `probe --menu-film=story` | 1920x1080 | 20261215-163745-5816-c65b87ce | 300.98 | 0 | `MENU_FILM ok=true` |
| `probe --menu-film=pad` | 1920x1080 | 20261215-164247-31772-5184219b | 92.72 | 0 | `MENU_FILM ok=true` |
| `probe --crow-awake --crow-dive-film --crow-big-flock` | 1280x720 fixed | 20261215-164421-37784-7458b37a | 60.25 | 0 | `CROW_DIVE_FILM ok=true frames=4 ...` `CROW_DIVE_FILM big_ok=true frames=4 ...` |
| `probe --bot --god --build=carrion --drain-film --limit=315` | 1280x720 fixed | 20261215-164522-8440-c5350bf6 | 64.15 | 0 | `DRAIN_FILM ok=true never_back=true end=1.0` |
| `--site-film --film-of=altar --film-view=34` | 1280x720 fixed | 20261215-164627-11164-a95c32ca | 86.30 | 1 | `SITE_FILM done` `runner FAIL` |
| `probe --raid=catcher --raid-film` | 1280x720 fixed | 20261215-164754-45672-4bbc9be1 | 41.00 | 1 | `RAID_RESULT ... "won":false` |
| `--boss-review --boss-close --film-check` | 1920x1080 fixed | 20261215-164836-30912-e296a7ac | 57.73 | 0 | `BOSS_REVIEW checks=4 failed=0` |
| `--rites-check --quest-tour --film-check` | 1280x720 fixed | 20261215-172931-37192-1a127ebf | 77.27 | 0 | `RITES_FLOW checks=41 failed=0` |
| `probe --walk-on-film` | 1280x720 | 20261215-173049-44700-c7877bb9 | 52.99 | 1 | `WALK_ON_FILM ok=false area=harbour rats=70 bones=39 toll=54 elapsed=10.6` |
| `probe --journeymen-film` | 1280x720 | 20261215-173143-42080-ac100cdf | 221.88 | 0 | `JOURNEYMEN_FILM ok=true ...` |
| `probe --area=harbour --harbour-hunt-film` | 3440x1440 | 20261215-173526-50804-a6d2cc6f | 67.78 | 0 | `HARBOUR_HUNT_FILM ok=true` |
| `probe --finds-film` | 1280x720 fixed | 20261215-173635-41304-5516dcba | 76.96 | 1 | `FINDS_FILM ok=false crowd_sent=true_people ...` |
| `probe --death-film=maw` | 1280x720 fixed | 20261215-173753-43284-e5c2b15c | 30.77 | 0 | `DEATH_FILM ok=true variant=maw frames=137 results_from=42 ...` |
| `probe --walk-on-film (trace)` | 1280x720 | 20261215-173826-49196-1edbb3a4 | 59.95 | 1 | `WALK_ON_FILM ok=false area=harbour rats=70 bones=39 toll=54 elapsed=10.3` |
| `probe --walk-on-film` | 1280x720 | 20261215-174045-30868-4cb5d450 | 73.03 | 0 | `WALK_ON_FILM ok=true area=harbour rats=70 bones=39 toll=54 elapsed=10.7` |
| `--first-night=0 --first-night-check` | 1920x1080 fixed | 20261215-181431-47404-3ad08c3b | 153.13 | 0 | `FIRST_NIGHT_CHECK checks=61 failed=0` |

### Before performance at 4c17e08d

| Route | Job | s | Exit | Result |
|---|---|---:|---:|---|
| `--areas-check --area=abbey` | 20261215-151049-37600-d6f22d62 | 56.19 | 1 | `ENDLESS_AREAS checks=13 failed=1` |
| `--first-night=0 --first-night-check=death` | 20261215-151147-38288-b7bb819b | 119.42 | 1 | `FIRST_NIGHT_CHECK checks=12 failed=0` `runner FAIL` |
| `probe --god --street-study=street` | 20261215-152918-36312-df3138fe | 46.21 | 1 | `STREET_STUDY street errors=1` |
| `probe --god --street-study=elites` | 20261215-153005-51164-9c5ea49a | 87.76 | 1 | `STREET_STUDY elites errors=8` |
| `probe --god --street-study=blows` | 20261215-153134-16256-8a38b6d2 | 26.50 | 1 | `STREET_STUDY blows errors=1` |

| Route | Mode | Job | s | Exit | Result |
|---|---|---|---:|---:|---|
| `--film-check` | 1280x720 fixed | 20261215-164936-43016-10ba9651 | 112.42 | 1 | `ENDLESS_FLOW checks=357 failed=5` |
| `--rites-check --trade-check --film-check` | 1280x720 | 20261215-165129-8148-2b02a17b | 76.88 | 1 | `RITES_FLOW checks=14 failed=3` |
| `--rites-check --quest-tour --film-check` | 1280x720 fixed | 20261215-165247-47340-af3992fe | 83.12 | 0 | `RITES_FLOW checks=41 failed=0` |
| `probe --area=countryside --field-folk-film` | 1280x720 fixed | 20261215-165411-49228-abdd12d0 | 45.26 | 1 | `FIELD_FOLK_FILM ok=false area=countryside rallies=0 breaks=329 ...` |
| `probe --area=pits --pits-folk-film` | 1280x720 fixed | 20261215-165457-8440-6f2d2db8 | 47.04 | 1 | `PITS_FOLK_FILM ok=false area=pits drops=10 earth_thrown=0 ...` |
| `probe --area=harbour --harbour-hunt-film` | 3440x1440 fixed | 20261215-165545-37352-4e4dc452 | 120.34 | 1 | `HARBOUR_HUNT_FILM ok=false` |
| `probe --area=harbour --harbour-folk-film` | 1280x720 fixed | 20261215-165747-41504-7dbf60f2 | 45.51 | 1 | `HARBOUR_FOLK_FILM ok=false area=harbour guts=3 lures=3 rats_lured=32 knots=3 hooks=0 hues=1 cordons=1` |
| `probe --walk-on-film` | 1280x720 | 20261215-165834-32784-df8dbbd3 | 70.20 | 0 | `WALK_ON_FILM ok=true area=harbour rats=69 bones=38 toll=53 elapsed=9.9` |
| `probe --journeymen-film` | 1280x720 fixed | 20261215-165945-6296-69b6dcf1 | 136.24 | 0 | `JOURNEYMEN_FILM ok=true ...` |
| `probe --director-film` | 1280x720 fixed | 20261215-170202-13620-9ddabde7 | 318.43 | 1 | `DIRECTOR_FILM ok=false ...` |
| `probe --finds-film` | 1280x720 fixed | 20261215-170722-6264-d75676e0 | 51.38 | 1 | `FINDS_FILM ok=false crowd_sent=true_people ...` |
| `probe --boss-bar-film` | 1920x1080 fixed | 20261215-170814-43324-c4aa2e20 | 29.84 | 1 | `BOSS_BAR_FILM ok=false frames=22 ...` |
| `probe --death-film=maw` | 1280x720 | 20261215-170845-48680-66f6de4e | 38.37 | 0 | `DEATH_FILM ok=true variant=maw frames=200 results_from=42 ...` |
| `probe --announce-film=flow` | 1920x1080 fixed | 20261215-170924-43520-13adb89e | 114.17 | 1 | `ANNOUNCE_FILM ok=false` |
| `probe --menu-film=loop` | 1920x1080 | 20261215-171120-22396-7eadfc58 | 916.58 | 1 | `MENU_FILM ok=true` `runner FAIL` |
| `--site-film --film-of=altar --film-view=34` | 1280x720 fixed | 20261215-172637-26388-6be8fee5 | 32.64 | 1 | `SITE_FILM done` `runner FAIL` |
| `probe --raid=catcher --raid-film` | 1280x720 fixed | 20261215-172711-42688-b068b4bb | 29.27 | 1 | `RAID_RESULT ... "won":false` |
| `probe --walk-on-film (trace)` | 1280x720 | 20261215-173928-42444-09d3d245 | 55.61 | 0 | `WALK_ON_FILM ok=true area=harbour rats=68 bones=38 toll=53 elapsed=9.6` |

## Rendered First Night from lesson 0

**The failure predates both performance lanes.** Both repeats on the merged build failed. One matched Neon's five failures, and the other passed gorging. The five failures reproduced together on `4c17e08d`. I left First Night and the preset unchanged.

I used `pwsh -NoProfile -File docs/work/gods/perf/perf_run.ps1 first_night` for the live-clock runs. The preset requests `-Rendered -Resolution 1920x1080`, timeout 420 s, lock wait 600 s and `--endless-check --first-night=0 --first-night-check --seed=43`. This starts at the tree. The shorter film starting at lesson 7 is a separate check. For the two repeats I restored the merged versions of the material and cat files temporarily. The A9 Walk on probe is inactive on this route.

I ran the same preset in the historical snapshot using the rebuilt DLLs. `48b43753` is the first parent of `cd60c03a`, the first lane A merge. That parent already includes lane B, so I also tested its first parent `4c17e08d`. The two historical revisions have identical native code. I used the runner's `summary.txt` for the exit status. The preset script itself returned 0 even on failure.

| Code and clock | Job | s | Exit | Result | Observed |
|---|---|---:|---:|---|---|
| `443094fb`, live 1 | 20261215-175024-41304-dbbebd58 | 277.35 | 1 | `FIRST_NIGHT_CHECK checks=61 failed=5` | One Swipe, gorge, five Adults, zero leaps after 14.3 s, infinite miss |
| `443094fb`, live 2 | 20261215-175503-41380-ea0c6a8c | 293.80 | 1 | `FIRST_NIGHT_CHECK checks=61 failed=4` | Same except gorge passed |
| `4c17e08d`, live | 20261215-175958-12904-ee6cc5c4 | 301.76 | 1 | `FIRST_NIGHT_CHECK checks=61 failed=5` | Same five, zero leaps after 14.2 s |
| `48b43753`, live | 20261215-180502-22356-084f9b95 | 269.44 | 1 | `FIRST_NIGHT_CHECK checks=61 failed=4` | Same four as merged repeat 2 |
| A9, live with trace | 20261215-180933-49020-bf5cb503 | 296.16 | 1 | `FIRST_NIGHT_CHECK checks=61 failed=5` | Same five as merged repeat 1 |
| A9, fixed 30 | 20261215-181431-47404-3ad08c3b | 153.13 | 0 | `FIRST_NIGHT_CHECK checks=61 failed=0` | All five passed |

### Why the live clock matters

`scripts/modes/endless/first_night/check_night.gd:34` is unchanged across these revisions. In `_until`, every `SceneTree.process_frame` subtracts a fixed `1.0 / 30.0` from the budget. At about 165 rendered frames per second the check consumes a second of budget in about 0.18 seconds. **High** frame rates shortened these waits. The trace measured the following with temporary logging only, using elapsed milliseconds and differences of `Engine.get_process_frames()` and `Engine.get_physics_frames()`.

| Predicate | Budget (s) | Process frames | Physics ticks | Wall time (s) |
|---|---:|---:|---:|---:|
| Drunkard dead | 8 | 241 | 88 | 1.461 |
| Meals gone | 40 | 1200 | 439 | 7.319 |
| Pups Mature | 15 | 451 | 164 | 2.733 |
| Gatewarden walking | 10 | 301 | 113 | 1.860 |

The Drunkard check saw one hit when it expired. Every live run subsequently printed `FIRST_NIGHT drunkard dead bites=4`. Gorging and maturation have their own truncated waits. This accounts for the fluctuating gorging result.

At the gate, `_pounce` at line 358 ignores the return from the wait for `walk`. It chose the retreat spot during `walk_in`, while the Warden was still approaching at 3 m/s. The trace shows the spot 24.14 m away initially, then only 11.99 m away when he started his 2.2 s entrance. The street was running throughout. Only in `walk` does `gatewarden.gd` count continuous time beyond 8.5 m. Closing from 11.99 m at 1.7 m/s gives about 2.05 s before he can strike. He needs **more than five** to leap. The samples show `far=1.87` at 8.82 m and then `act=chop` with `far=0.0` at 8.45 m. The outer 14 s polling loop really ran for 14.3 s. There was no `drop`, so the miss distance kept its initial `INF`. This is a timing failure in the setup. The evidence gives no sign of lost Swipes or a delayed leap.

For the rendered control I removed the trace and ran the same full route on the A9 files with a fixed 30 fps simulation clock. It passed all 61, as did the headless check. The live preset remains liable to fail. I made no change to the waits, the actors or the preset.

```powershell
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check endless -LockWaitSeconds 600 -TimeoutSeconds 490 -Arguments @('--endless-check','--seed=43','--first-night=0','--first-night-check') -Rendered -Resolution 1920x1080 -FixedFps"
```
