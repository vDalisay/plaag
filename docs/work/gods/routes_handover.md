# Endless routes in the rendered game · 18 December 2026

**All 17 rendered runs passed in one sweep** (2,088 checks). All ten required headless runs passed (1,384 checks). Zero engine or script errors in the passing set. Both real-time repeats and the fixed-FPS run passed 359/359. See `builds/routes/rendered_sweep_pass.txt` for the sweep output and [verification](#verification) below for every result.

Started clean at `36da7aeb` on `gods-routes`. Changes left uncommitted for Opus. The worktree already had the import cache and native DLL. No new GDScript files, changes to native code, project settings or performance work.

## Boss review

The shipped renderer reproduced all seven assertion failures in `before2.log`. The original threaded log is separate. All log and still names below are relative to `builds/routes/`. `errors.txt` groups identical errors **with their full backtraces** and gives the count for each log. The original logs preserve every occurrence in order. Stills are post-draw samples, so several synchronous moves can share one picture. Use the trace for order and contact.

| Symptom | Classification, cause and change | Evidence |
|---|---|---|
| Invalid dictionary key in `CutFigures.place` | Review setup. Normal `Schedule.spawn` calls `_print(true, kind)` before setup. The review built actors directly, ahead of the background upload. It now requests the existing full cast for this multi-boss run. No fallback or missing-key suppression. | 1,035 errors in `before2.log`, 2,161 at fixed FPS in `trace2.log`. The latter pairs each `TRACE source` stack with a `TRACE missing` key. `trial2-bits.jpg` and `trial2.log` show the prepared cast with zero errors. |
| `Camera3D.set_size` rejects a nonpositive size | Real camera bug exposed by compressed attacks. Each impact subtracted a lunge from the same distance before follow easing ran. Bound the combined lunge at the existing minimum gorging height, converted through the camera FOV. | Two errors in `before2.log`. `trace2.log` shows Archangel impacts driving distance through zero, then −13.07 after Wrath. `trial2.log` bottoms out at 12.675 distance, giving 10.5 m of view. |
| `Next band opens 0`, `Knock waits 0`, `Knock lands 0` and index 1 out of bounds | Review timing. The compressed fights left 117 patches against 96 Light slots. The Gatewarden correctly aborted an unprintable ring. The check then tested the cancelled blow and indexed a missing band. Close spent street marks and wait for recycling before the sealed turns. A missing band now fails explicitly and cleans up the actor. | `trace2.log` frames 1053 onward. `trial2.log` confirms that letting the pool recycle restores Knock. The final review moves that cleanup ahead of the sealed turns so they have slots too. |
| `danse third turn`, `rider third turn`, `Wrath blows on their drawings` | Same exhausted pool. Both third turns need a ring with a safe middle. Without ink they retry, which also failed the aggregate assertion. | `trace2.log` has 118 patches before Wrath. `trial2.log` records both ring and reap contacts. |
| `executioner walks through a packed Colony` | Consequence of the script abort. The orphaned Gatewarden repelled the walking Executioner through `_apart()`. The normal cleanup now runs. The 235 ticks, 300 rats and 7.5 m requirement remain. | `trace2-swarm_executioner.jpg` shows both bosses. The trace shows 2.85 m/s commanded as position levels off at 7.726 m from home. `trial2-swarm_executioner.jpg` and its log show one walker, 300 rats, 7.487 m. |
| `dart strike dash` | Review setup, first headless verification. During the added fade wait a Follower could come within shielding distance. Clear the staged rats after the wait and before testing unshielded damage. | `head2.log` reports the correct dash but 2.9666667 damage. That is exactly 3 × (1 − 1/90) under `church/shield.gd`. The unshielded requirement is still 3. |

The first absent key was **puff1**. The Inquisitor's crosses (Brand and Sentence) sear rats and emit ash (`puff0`, `puff1`, `shard`) and `spear`. The Bell's Run throws wheel dust including `puff2` and `puff3`. The Reliquary's Hand flings `relic`. The Archangel's Cleave recall throws `feather`. All eight already exist. In the baseline the four branches at bits.gd lines 72, 77, 80 and 82 logged 132, 772, 32 and 99 errors respectively.

The first sweep (`first2.log`) restored Dart to 3.0 and fixed the script and camera errors, but Knock and Wrath still ran short of marks. `Missing Knock band 1` replaced the index error and the Executioner could walk. The first cleanup deadline was three wall seconds. At the end of moving blows `trial2.log` records a 0.03 time scale. Ash needs 1.6 **game** seconds to fade. The corrected wait checks the live patch list with a three-second deadline on the same scaled process clock as Light.

The supplied `boss_review_rendered.log` starts with the experimental separate-thread warning. Its extra empty-image error is from `_texture_2d_update` and has no script stack. It did not reproduce on the shipped setting. No change to rendering threads.

## Other routes

### Wrath and the Egg

- **Great Crow hits a stationary Lead Rat** — check timing, likely healing. The supplied sweep failed once. Both baseline repeats passed. In `trial5.log` the Lead Rat stayed at (238, 0, 42). The Crow drove health from 4 to 3.5, then health rose to 3.65 by the old sample. Prey kills can restore 0.15 or a full point. This shows the interference, though I did not see the entire wound erased. Sample the hurt signal for the specific Patron's actor ID over the same 125 ticks. Require an actual fall below the initial health. An unrelated hit cannot pass the check. See `trial5-tell.jpg`, `trial5-crow.jpg` and the separate fixed run in `trace5.log`.
- **Took the Egg from a Blight hand** — check timing. The 0.7 s wait expired with the hand paused at 0.582 of its 0.865 s close. The card was still travelling in `before7-egg.jpg`. Use the flow's existing waits for the deal and the choice to finish. Select the Egg normally and verify the Wyrm stack before granting anything else.

### The two hunts

- **Mother of Cats takes the edge Follower home** and **grows larger and harder to infect** — check setup. Resolving the centre still left the Follower one metre east on blocked ground. At landing the cat reached x=41.783 and the Colony pushed the Follower to x=43.532, outside the 1.2 m catch. Changing tick order in `trial9` allowed a catch but left the cat unable to deliver. Reverted that experiment. The check now finds a nearby clear line for the same pounce and four-metre return. It still requires the mark, carry, loss, delivery, growth and both resistance changes. See `before9-cat1.jpg`, `before9-cat4.jpg` and `open9-cat3.jpg`. In `open9.log` the line was three metres farther along z and the cat caught the rat at frame 439.
- **Quarantine Master kills rats staying aboard and spares shore rats** — check setup. In `before13.log` the two-HP rat had already lost one point at ignition. It died before the first fire wound. Holding the Crowd still made no difference in `trial13`. Holding Prey during the boat sequence alone allowed both fire wounds and one kill in `open13.log`. Restore Prey processing after the boat sinks. The check still runs 96 physics frames and checks the burned ID and kill count. Now it also requires the shore rat to survive. See the `before13` and `open13` deck and fire stills.

### Glutton

**One Cannibal stack can grow from ten followers** and **Lone Lead Rat Feeds, births and gains Royal Table weight** — check timing. The original 3.4 s elapsed during eight physics frames, with only 0.126 s of director time and 0.874 s of feeding still to go. The next meal was also uneaten, with zero Followers. Wait for eating and then for all three recovery conditions, keeping the original limits on the physics clock. In `trial15.log` the first meal finished by frame 85 with bulk 1.1 and nine Followers left. The recovery meal produced a Follower. See `before15-meal.jpg` and `trial15-meal.jpg`.

## Real-time seed 43

**Walk on carries Perks and Colony** — check timing. The owner saw 45/43 once. I did not reproduce that count. In `before1.log` all 43 rats reached the snapshot, restore, scene change and arrival. The old count came after Harbour simulation had already advanced 0.118 s. The check now meets the new scene at the physics-frame signal and reads the count before its first simulation step. It still compares exact counts and verifies the Perks. `trial1.log` records 43 rats at time zero with zero births. See `trial1-depart.jpg` and `trial1-arrival.jpg`. There is no evidence here of a duplicate restore.

The real-time baseline exposed three more failures and the first sweep exposed Black Fog. The old compound assertions did not log each predicate, so the two timing diagnoses below are inferred from the code and the observed passing sequence.

- **Area end boss announcement and toast fire before 900 s town-time** — check timing. Two display frames can miss the warning or another street toast can displace the title. Record HUD titles at the announcement and allow the event to arrive within the warning window. Still require one announcement, the right title, warning active and no boss landed. `trial1-announcement.jpg` and `trial1.log` show The Reliquary at 895.015 s alongside two other notices.
- **Inquisitor end shows its lattice gaps first and spares them** — real game bug. The baseline had just one gap. With eight or more nodes the preferred separation of 1.9 grid steps can exclude every candidate around a central gap. When this happens, keep the first gap and take the farthest node for the second. With at least three nodes this leaves at least one cross. `trial1-lattice.jpg` and its log show four gaps and all predicates true. That draw did not exercise the fallback directly.
- **Ordinary death offers retry and names the killer** — check setup. Other attackers had an opening between staged Executioner strikes after Lard. Protect the Lead Rat while setting up and between blows. Each real hit is unprotected, with the original limit of 12. `trial1-killer.jpg` and its trace show retry after two blows and the recorded killer attack `executioner_arc`.
- **Black Fog joins the Bites into one fog that sickens** — check timing. The first sweep's real-time `first16.log` recorded four patches, zero successful ticks and zero people sickened. Breeds updates its one-second deadline in physics time. The old hold expired after 1.3 wall seconds, which could miss that deadline entirely. Hold the people for the same 1.3 seconds of physics time and still require growth, no extra clouds, a successful tick and more people sickened.

## Verification

Godot 4.6.3, isolated saves, hidden desktop, shipped render-thread setting. The sweep ran with `builds/routes/rendered_sweep.ps1 -Tree C:\Users\Home\Documents\plaag\.claude\worktrees\gods-routes -Tag sweep`. Each game ran through `pwsh -NoProfile -Command "./tests/run_tests.ps1 ..."` with a 600-second lock wait. Each route below except `run_checks` used `-Check endless` and `--endless-check` plus the listed arguments. Rendered runs used `-Rendered -Resolution 1920x1080`. Only rows marked fixed used `-FixedFps`. Times include runner lock waits.

The evidence name gives both the runner output (`.txt`) and the full Godot log (`.log`) in `builds/routes/`. Error counts include assertion errors. `errors.txt` also covers the supplied boss log. The supplied `rendered_sweep_thread1.txt` only shows the engine line for the original Crow and 45/43 failures. No complete script stacks were available for those two.

Temporary sweep instrumentation copied logs before cleanup and checked disk space and paths. The original script was restored byte for byte. The only temporary project override pointed TLS at Git's CA bundle. It and the isolated run folders were removed. Free space at completion was 27.7 GB. No raw frame series retained. No new art, poses or sizes needed.

### Passing rendered sweep

| Evidence | Route | Result line | Exit | Seconds | Errors |
|---|---|---|---:|---:|---:|
| sweep1 | `--seed=43` (fixed) | `ENDLESS_FLOW checks=359 failed=0` | 0 | 142.67 | 0 |
| sweep2 | `--boss-review` | `BOSS_REVIEW checks=631 failed=0` | 0 | 69.26 | 0 |
| sweep3 | `--church-check` | `ENDLESS_CHURCH checks=6 failed=0` | 0 | 40.17 | 0 |
| sweep4 | `--area=abbey --church-check` | `ENDLESS_CHURCH checks=6 failed=0` | 0 | 36.10 | 0 |
| sweep5 | `--rites-check --wrath-check` | `RITES_FLOW checks=82 failed=0` | 0 | 120.73 | 0 |
| sweep6 | `--rites-check --beasts-check` | `RITES_FLOW checks=19 failed=0` | 0 | 40.64 | 0 |
| sweep7 | `--rites-check --beasts-town` | `RITES_FLOW checks=2 failed=0` | 0 | 139.61 | 0 |
| sweep8 | `--town-check` | `TOWN_FLOW checks=29 failed=0` | 0 | 52.10 | 0 |
| sweep9 | `--area=countryside --field-hunt-check` | `ENDLESS_FIELD_HUNT checks=47 failed=0` | 0 | 39.96 | 0 |
| sweep10 | `--area=pits --pits-hunt-check` | `ENDLESS_PITS_HUNT checks=42 failed=0` | 0 | 41.27 | 0 |
| sweep11 | `--first-night=0 --first-night-check` | `FIRST_NIGHT_CHECK checks=61 failed=0` | 0 | 256.48 | 0 |
| sweep12 | `--first-night=7 --first-night-check` | `FIRST_NIGHT_CHECK checks=26 failed=0` | 0 | 107.86 | 0 |
| sweep13 | `--area=harbour --harbour-hunt-check` | `ENDLESS_HARBOUR_HUNT checks=38 failed=0` | 0 | 46.67 | 0 |
| sweep14 | `--boss-review --boss-street` | `BOSS_REVIEW checks=11 failed=0` | 0 | 40.71 | 0 |
| sweep15 | `--glutton-check` | `ENDLESS_GLUTTON checks=11 failed=0` | 0 | 38.60 | 0 |
| sweep16 | `--seed=43` | `ENDLESS_FLOW checks=359 failed=0` | 0 | 263.19 | 0 |
| sweep17 | `--seed=43` | `ENDLESS_FLOW checks=359 failed=0` | 0 | 263.14 | 0 |

### Passing headless checks

The quick suite, seed 43 and boss review ran again after the last timing changes. The other seven headless routes were unaffected.

| Evidence | Route | Result line | Exit | Seconds | Errors |
|---|---|---|---:|---:|---:|
| checked0 | `run_checks` | `CHECKS_QUICK checks=138 failures=0 elapsed_ms=521` | 0 | 32.76 | 0 |
| checked1 | `--seed=43` | `ENDLESS_FLOW checks=359 failed=0` | 0 | 34.83 | 0 |
| checked2 | `--boss-review` | `BOSS_REVIEW checks=623 failed=0` | 0 | 20.53 | 0 |
| head3 | `--church-check` | `ENDLESS_CHURCH checks=6 failed=0` | 0 | 74.50 | 0 |
| head5 | `--rites-check --wrath-check` | `RITES_FLOW checks=82 failed=0` | 0 | 35.16 | 0 |
| head6 | `--rites-check --beasts-check` | `RITES_FLOW checks=19 failed=0` | 0 | 56.78 | 0 |
| head9 | `--area=countryside --field-hunt-check` | `ENDLESS_FIELD_HUNT checks=47 failed=0` | 0 | 25.72 | 0 |
| head13 | `--area=harbour --harbour-hunt-check` | `ENDLESS_HARBOUR_HUNT checks=38 failed=0` | 0 | 34.15 | 0 |
| head15 | `--glutton-check` | `ENDLESS_GLUTTON checks=11 failed=0` | 0 | 26.54 | 0 |
| head11 | `--first-night=0 --first-night-check` | `FIRST_NIGHT_CHECK checks=61 failed=0` | 0 | 31.04 | 0 |

### Investigation and earlier runs

`before` is the rendered baseline, with diagnostic sampling where needed. `trace` records fixed-FPS reproductions. `trial` and `open` are focused rendered experiments, including the two unsuccessful hunt setups described above. The first headless boss review exposed the shielded Dart. `repeat2` checked the clear after the fade.

| Evidence | Route | Result line | Exit | Seconds | Errors |
|---|---|---|---:|---:|---:|
| before1 | `--seed=43` | `ENDLESS_FLOW checks=359 failed=3` | 1 | 280.52 | 3 |
| before2 | `--boss-review` | `BOSS_REVIEW checks=611 failed=7` | 1 | 80.74 | 1045 |
| before5 | `--rites-check --wrath-check` | `RITES_FLOW checks=82 failed=0` | 0 | 154.92 | 0 |
| before7 | `--rites-check --beasts-town` | `RITES_FLOW checks=2 failed=1` | 1 | 143.70 | 1 |
| before9 | `--area=countryside --field-hunt-check` | `ENDLESS_FIELD_HUNT checks=47 failed=2` | 1 | 77.41 | 2 |
| before13 | `--area=harbour --harbour-hunt-check` | `ENDLESS_HARBOUR_HUNT checks=38 failed=1` | 1 | 123.35 | 1 |
| before15 | `--glutton-check` | `ENDLESS_GLUTTON checks=11 failed=2` | 1 | 51.39 | 2 |
| trace2 | `--boss-review` (fixed) | `BOSS_REVIEW checks=611 failed=7` | 1 | 69.39 | 2176 |
| trace5 | `--rites-check --wrath-check` (fixed) | `RITES_FLOW checks=82 failed=0` | 0 | 87.99 | 0 |
| trial1 | `--seed=43` | `ENDLESS_FLOW checks=359 failed=0` | 0 | 265.76 | 0 |
| trial2 | `--boss-review` | `BOSS_REVIEW checks=631 failed=0` | 0 | 80.54 | 0 |
| trial5 | `--rites-check --wrath-check` | `RITES_FLOW checks=82 failed=0` | 0 | 135.71 | 0 |
| trial9 | `--area=countryside --field-hunt-check` | `ENDLESS_FIELD_HUNT checks=47 failed=2` | 1 | 66.37 | 2 |
| trial13 | `--area=harbour --harbour-hunt-check` | `ENDLESS_HARBOUR_HUNT checks=38 failed=1` | 1 | 63.41 | 1 |
| trial15 | `--glutton-check` | `ENDLESS_GLUTTON checks=11 failed=0` | 0 | 52.54 | 0 |
| open9 | `--area=countryside --field-hunt-check` | `ENDLESS_FIELD_HUNT checks=47 failed=0` | 0 | 43.56 | 0 |
| open13 | `--area=harbour --harbour-hunt-check` | `ENDLESS_HARBOUR_HUNT checks=38 failed=0` | 0 | 139.43 | 0 |
| head0 | `run_checks` | `CHECKS_QUICK checks=138 failures=0 elapsed_ms=438` | 0 | 41.00 | 0 |
| head1 | `--seed=43` | `ENDLESS_FLOW checks=359 failed=0` | 0 | 91.48 | 0 |
| head2 | `--boss-review` | `BOSS_REVIEW checks=623 failed=1` | 1 | 63.52 | 1 |
| repeat2 | `--boss-review` | `BOSS_REVIEW checks=623 failed=0` | 0 | 33.52 | 0 |

### First rendered sweep

`first_sweep.txt` preserves this full run. Its two failures led to the scaled Light deadline and the physics-time Black Fog hold. The passing sweep above ran with both fixes throughout.

| Evidence | Route | Result line | Exit | Seconds | Errors |
|---|---|---|---:|---:|---:|
| first1 | `--seed=43` (fixed) | `ENDLESS_FLOW checks=359 failed=0` | 0 | 157.57 | 0 |
| first2 | `--boss-review` | `BOSS_REVIEW checks=612 failed=7` | 1 | 81.05 | 7 |
| first3 | `--church-check` | `ENDLESS_CHURCH checks=6 failed=0` | 0 | 52.92 | 0 |
| first4 | `--area=abbey --church-check` | `ENDLESS_CHURCH checks=6 failed=0` | 0 | 49.37 | 0 |
| first5 | `--rites-check --wrath-check` | `RITES_FLOW checks=82 failed=0` | 0 | 127.50 | 0 |
| first6 | `--rites-check --beasts-check` | `RITES_FLOW checks=19 failed=0` | 0 | 45.56 | 0 |
| first7 | `--rites-check --beasts-town` | `RITES_FLOW checks=2 failed=0` | 0 | 212.98 | 0 |
| first8 | `--town-check` | `TOWN_FLOW checks=29 failed=0` | 0 | 78.89 | 0 |
| first9 | `--area=countryside --field-hunt-check` | `ENDLESS_FIELD_HUNT checks=47 failed=0` | 0 | 71.48 | 0 |
| first10 | `--area=pits --pits-hunt-check` | `ENDLESS_PITS_HUNT checks=42 failed=0` | 0 | 78.92 | 0 |
| first11 | `--first-night=0 --first-night-check` | `FIRST_NIGHT_CHECK checks=61 failed=0` | 0 | 292.18 | 0 |
| first12 | `--first-night=7 --first-night-check` | `FIRST_NIGHT_CHECK checks=26 failed=0` | 0 | 139.35 | 0 |
| first13 | `--area=harbour --harbour-hunt-check` | `ENDLESS_HARBOUR_HUNT checks=38 failed=0` | 0 | 78.04 | 0 |
| first14 | `--boss-review --boss-street` | `BOSS_REVIEW checks=11 failed=0` | 0 | 79.00 | 0 |
| first15 | `--glutton-check` | `ENDLESS_GLUTTON checks=11 failed=0` | 0 | 76.37 | 0 |
| first16 | `--seed=43` | `ENDLESS_FLOW checks=359 failed=1` | 1 | 294.75 | 1 |
| first17 | `--seed=43` | `ENDLESS_FLOW checks=359 failed=0` | 0 | 296.30 | 0 |

## Opus review (18 December 2026)

Every check change was read against its old assertion. None is weakened. Two are stronger:
- the harbour check now needs the shore rat to be alive;
- Wrath now counts only a wound from that Patron.

Two game changes were adjusted:
- **`follow_camera.gd` `lunge`:** Astra's floor stopped the view at the gorging minimum (10.5 m), so a bite at the closest gorging view would no longer lunge at all. The floor is now half that view. It still stops stacked impacts going through zero, and every single bite (1.1 to about 3 units) lunges as before.
- **`inquisitor_sealed.gd` `_lattice`:** the second-gap fallback now runs only when the old rule wanted two or more gaps (`mini(LATTICE_GAPS, nodes.size() - 1) >= 2`). A small lattice therefore keeps at least one cross.

The evidence in `builds/routes/` was copied to the gods worktree's `builds/routes/`, which git ignores.
