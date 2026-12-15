# Lane B measurements, 15 December 2026

Worktree `gods-perfb`, uncommitted. Isolated Windows runner jobs, Godot 4.6.3. Rendered profiles use an RTX 3070 at 1920×1080. The street is the packed `laps_late` preset with two ten-second laps per run. Each pair is p95 / p99 in ms. The clocks, kill counts and visible population vary between runs. Adjacent rows share a boundary run. Do not add these differences or attribute them entirely to the patch.

## Outcome

**8 ms p95 and 11 ms p99 were not reached.** Final pack `080430-33232-ac6133c5`, run `080504-10728-b17d9e49`, two laps. Against the three-run median, p95 improved by 2.27 / 3.46 ms and p99 by 2.29 / 4.87 ms. These are differences between runs, close to the observed jitter. The final lap 2 still exceeds target by 10.24 ms p95 and 15.41 ms p99.

On the final run physics p95 was 19.64 / 20.25 ms, idle p95 8.74 / 8.93 ms, render CPU p95 2.29 / 2.80 ms and GPU p95 3.67 / 3.88 ms. These overlap and percentiles do not add. Merge Lane A before judging residual work. Repack and repeat `laps_late` on the same machine, verifying which pack the preset used. The two removed experiments are F8 and the rim split.

## Measurement notes

Logs and pictures live in `builds/test-runs/<id>/endless/` in this worktree. Each ID below omits the common date prefix `20261215-`. The bracketed times are runner wall seconds including lock waits. Seed 43 for street and films. Boss presets supply no explicit seed. One job at a time, hidden desktop, Dummy audio and isolated data, 600-second lock limit.

The Windows template copies share an identical LastWriteTime. The supplied preset sorts by that field and initially selected the first export even after a new pack. The first three street results below therefore count as **three baseline runs**. I then marked the intended staged copy's LastWriteTime and verified the preset's sort selected it before launching. Reproduce by touching only your staged copy of Plaag.exe or retaining only the intended pack.

The sandbox cannot read the Windows root certificate store. Git's CA bundle in a temporary override worked for game and check jobs. I restored the runner's packed scene override or removed the worktree override after each job. The editor export still logged the certificate error. The runner flagged the packs FAIL even though savepack finished, the engine returned zero and the runner staged the release template and DLL. I used the resulting local packs only for profiling. Do not treat these as clean release exports. First pack `070531-44492-687c6aee`, retry `070701-45276-953eeec5`.

| Build or change | Run (s) | Lap 1 | Lap 2 | GPU p95 L1 / L2 | Over 8.33 ms L1 / L2 |
|---|---|---|---|---|---|
| Baseline | 071028-46920-f1453a34 (57.29) | 18.56 / 27.20 | 21.70 / 31.28 | 3.86 / 4.01 | 55.6% / 67.4% |
| Baseline repeat | 071406-37348-c56f2fb8 (57.60) | 16.60 / 24.21 | 22.34 / 36.98 | 3.45 / 3.61 | 47.6% / 54.9% |
| Baseline repeat | 071613-8820-60265a52 (85.55) | 21.13 / 30.97 | 20.01 / 30.58 | 3.42 / 3.92 | 51.4% / 64.7% |
| F1 | 071913-32272-a4ab01c2 (90.71) | 17.23 / 24.32 | 22.65 / 30.82 | 3.20 / 4.03 | 47.6% / 75.4% |
| F5 | 072045-43312-e398bc70 (85.62) | 13.94 / 19.24 | 16.76 / 27.37 | 3.30 / 3.61 | 35.5% / 56.1% |
| F8 including depth trial | 072241-44480-cfc33842 (49.28) | 14.78 / 21.74 | 15.89 / 25.90 | 3.41 / 3.48 | 39.5% / 46.2% |
| F8 without depth shortcut | 072707-7532-a481da5f (114.98) | 17.29 / 27.48 | 17.11 / 28.12 | 3.53 / 3.71 | 47.8% / 55.6% |
| F6 bodies and actor tint | 073135-45148-5e6a17c9 (88.17) | 25.44 / 39.34 | 21.16 / 32.65 | 4.73 / 4.22 | 73.1% / 76.4% |
| F6 rim experiment only | 073545-31956-a0177758 (89.50) | 22.61 / 32.02 | 19.82 / 31.92 | 4.02 / 4.30 | 61.7% / 65.7% |
| Final retained changes | 080504-10728-b17d9e49 (44.10) | **16.29 / 24.91** | **18.24 / 26.41** | 3.67 / 3.88 | 44.2% / 58.3% |

## 0. Boss profiles

`scripts/modes/endless/{probe,playground}.gd`. The normal bot and clock stay out of the playground. When profiling is requested, sample on playground age and print from its finish path before quitting. The game clock stays at zero. Read STREET_WORST from godot.log since the preset filters that line. Before the patch neither boss run produced percentiles. One sample per boss after instrumentation and before F1, on the ordinary playground path without an uncapping flag. Don't compare the frame times below directly with uncapped laps.

| Preset | Run (s) | Frames | p50 / p95 / p99 ms | GPU p95 ms | Worst ms at s |
|---|---|---:|---|---|---|
| boss_executioner | 070711-41812-99e6a756 (72.11) | 2383 | 15.46 / 16.29 / 16.92 | 6.59 | 351.81 at 9.22 |
| boss_catcher | 070824-26388-64a6d755 (123.24) | 2395 | 15.44 / 16.41 / 16.87 | 5.68 | 17.76 at 25.77 |
| boss_executioner final | 080549-35872-62f8100f (71.59) | 6081 | 6.06 / 6.75 / 7.08 | 2.43 | 319.11 at 9.22 |
| boss_catcher final | 080754-46616-5af2abff (83.93) | 6104 | 6.04 / 6.99 / 7.31 | 2.34 | 7.75 at 15.72 |

One final repeat per boss. All four printed PLAYGROUND PASS at age 45.02, clock 0, 80 rats, 0 crowd and finds. In both final runs the baseline frame cadence changed markedly, from about 64 to 164 fps. No change to the driver or cap was made between the two measurements. The samples do not isolate the cause. The Executioner still had a large outlier at 9.22 s, just after Ward at 9.083. Reported worst work in the two runs was only 23 and 22 µs of streaming respectively and zero reinforcement, weapons, tests, hits or flights. Profile first-use work around Ward with the owning lane. Catcher's Ward at 6.517 was outside the measured window.

## 1. F1

Pack `071304-16456-504f0d49`. Under `scripts/modes/endless/` group `print_budget.gd` and its uid, `bosses/foundry.gd`, `elites/foundry.gd`, `church/schedule.gd`, `plates.gd`, `picker_emblems.gd`, and the Mother scheduling hunks of `street_figures.gd`. Four shared starts at most per idle frame, stop at the next millisecond of the game clock. This is a soft budget. A single upload can take longer. CPU workers may still execute concurrently with physics. First use is allowed to wait.

The boss roster comes from the current pool, playground roster or first night. Forced calls can still cut the exact pose immediately. Elites already ask for individual kinds on arrival. Both Foundries publish the finished mesh under the mutex after committing outside it. Church warming follows the actual area endings including the Countryside's Cherub. The Ward and forced figures retain a first-use path. Plates upload a print at a time and finish required art on demand. The Mother's set waits for ownership. Independent Young remain available to other callers.

Compared with the median of three baseline runs, lap 1 p99 fell 2.88 ms, lap 2 fell 0.46 ms. Lap 2 p95 worsened by 0.95 ms. One after run, mixed and within normal variation on most measures. Kept for reduced unneeded work, the bounded upload burst and first-lap tail. No claim that this alone fixes sustained lap 2.

## 2. F5

Pack `071538-31568-7904cbab`. Group `scripts/ui/{hud,hud_marks,world_overlay}.gd`, `scripts/modes/endless/{chain_marks,meter}.gd`, `scripts/vfx/vfx.gd`. Redraw on movement or a changed drawing. Anchor projection tracks the camera between the 12 Hz drawings. The HUD passes fresh bar data directly, with one group lookup. The chain warms the actual red 5.5 rim digits. The meter starts raster work on a worker and joins when needed. Empty water lists skip stirring. Against F1, one run each, p95 fell 3.29 / 5.89 ms, p99 fell 5.08 / 3.45 ms. Different populations and worker timing still matter.

Fixed 1920×1080 Town, seed 43, 36 frames, zoom 1:0.22, --endless-probe --endless-check --god --perf-adults=220 (100 actual). Temporary instrumentation saved lossless post-draw PNGs in the job directories. Before F1 `071146-37356-47b71989` (58.57), after F5 `071740-26872-c0f54a1b` (88.05). RGB equality on still_09 and still_24. On still_33, 4,839 differing pixels around the stepped numbers. Opus should check their cadence during camera motion.

## 3. F8 trials reverted

Tried `shaders/ink/page.gdshader`, `shaders/vfx_area.gdshader`, `shaders/church/light.gdshader`. No decay noise skipped. First trial pack `072224-29496-812ae03d`, film `072331-29568-acf06713` (70.68). Orthographic multiply-add with perspective fallback changed 11 / 15 / 28 pixels against F5 on still_09 / 24 / 33. Removed it. Second trial pack `072516-33832-4b13f5ca`, film `072534-46876-186f562e` (91.81). Zero differences on those frames. Moving the projection and rejecting empty VFX and outlying Church samples early did not improve either GPU p95 or frame p95 versus F5 in the street. Removed those edits too. The street is weak evidence for Church-only cost. No F8 files to commit.

## 4. F6 bodies and infection

Pack `073031-41420-c96375ce`. Group `scripts/modes/endless/bodies.gd`, `scripts/game/character_model.gd` and `shaders/ink/ink_surface_shared.gdshaderinc`. The latter was explicitly approved. The body renderer already applied view.grow(3). Keep it after feeding and expiry. Use the existing native StreetPoseBuffer, which compares 16-float rows and calls MultiMesh.set_buffer only for changed nonempty data. Reuse the still transforms, invalidating on placement or movement and recalculating throughout wear and sinking. Skip unused trailing slots without changing ring order. KEEP and all food bookkeeping stay the same.

Temporary microsecond counter around the full 12 Hz body step in packed laps. Before `a481da5f`, 247 samples averaging 763 lying, median 1110, p95 1734 µs. After `5e6a17c9`, 239 samples averaging 817 lying, 1170 / 1647 µs. Modest tail improvement at higher body count. Follow-up `a0177758` with the rim trial, 245 samples averaging 746 lying, 988 / 1288 µs. Whole-game tails got worse in the first after run, including unrelated physics and GPU work. No evidence of a frame-time win from tint alone. Infection now creates zero private materials per actor. Explicit material edits retain their own copy path. Negative instance coverage selects the original plague and plague_seed inputs for props, boats and lookdev. Crowd shader inputs stay separate.

Lossless comparison for Opus, `072534-46876-186f562e` vs `073057-47424-9a0def63` (35.32). See **still_35.png** in each. Same paused street, two original townsperson.tscn instances placed above street clutter, seed 43, left clean, right Infection.apply_direct(75), right shader seed 8.755672574. Zero differing RGB pixels out of 2,073,600, including the surrounding street. Also zero differences on 09, 24 and 33. A temporary probe placed the actors and saved the PNGs. The early frames have few or no bodies, so the corpse evidence comes from the laps.

## 5. F6 rim trial, needs joint integration

Temporary pack `073334-40868-202ee362`. The two surfaces used the original pose columns, the full body indices followed by just triangles with role 0 or 1 for the edge. For Opus compare `073057-47424-9a0def63` vs `073402-3728-872141fd` (100.34), **still_09.png** wide, **still_33.png** close. All four PNGs matched exactly. The plain Adult rim went from 649 to 323 triangles, the Pup from 519 to 323, Bloaters from 793 and Plague Bearers from 865 to 323. One late run on each side. Total primitives 2,400,786 / 2,556,078 to 2,048,178 / 2,180,578. GPU p95 down 0.71 ms on lap 1, up 0.08 ms on lap 2.

The fixed-swarm trial cleared the renderer override and assigned the materials on two private mesh surfaces. **Removed the test hook.** The node-level material_override in scripts/game/colony.gd applies to every surface. The live code in scripts/modes/endless/colony.gd and round.gd replaces and updates that override and next_pass for new Breeds, ground throws, body field and Rage. Bypassing the node would leave the body copy stale. Those owners are outside Lane B. A safe merge should keep a private material pair per batch, update both together, remove the override in the owners, and slice the original index array by role in colony_cut.gd. Retest Rage, Breeds and ground throws. No LOD or silhouette edits.

## 6. F10

`scripts/modes/endless/picker.gd` and `scripts/ui/nest/nest_page.gd`. One fixed-fps film each side per route. Arguments --endless-probe --endless-check --seed=43 --god, plus --picker-film or --nest-film=lesson. Packs `073726-44228-baee9354` and `073958-36816-cc6e2b9a`. Temporary counters measured redraw requests per animation tick and microseconds in each batch of ImageTexture uploads.

* Picker `073802-45480-dc35f87d` (39.61) to `074011-19780-2649d968` (34.30). 342 / 342 calls to 145 / 342, 58% fewer redraw groups over all rarities and haste. Keep selection, events, transforms, timers, the haste key and transition shader running each tick. 45 of 75 JPEG files identical, including four of five dealt hands. First trial also held the full-screen scrim's fade between drawings so changed opacity to a continuous CanvasItem modulation.
* Nest `073843-12644-c2a0f4e7` (44.94) to `074046-36180-c4ce43ba` (42.77). Peak 12,279 µs for 174 textures together to 3,245 µs with five at a time in 36 batches. Art ready 537 to 598 ms. This trades 61 ms more until the complete first page for a 9.03 ms smaller single upload burst. All three lesson JPEGs byte-identical including hover and purchase. The previous page stays in place on resize. Stage current tones first, then drain alternate tones during fade with immediate promotion for newly requested ones.

The repeat after moving scrim opacity to CanvasItem modulation was `074623-35988-965bff45` (45.57). Four of five dealt images were byte-identical with baseline. The common dealt hand differed on 3,819 pixels out of 2,073,600, mean max-channel error 0.05 of 255 across the frame. 39 of 75 files matched exactly. The largest changed region during selection fell from 2,038,800 to 449,807 pixels. The burst still samples at different times between drawings. Review picker_t2_11.jpg and picker_t0_dealt.jpg for cadence. No new art or assets.

## 7. F11

Group `scripts/modes/endless/crowd_figures.gd`, the deferred-role setup and ordering hunks in `bodies.gd`, the remaining pool changes in `street_figures.gd` and `scripts/ui/loading.gd`. The native crowd holds buffer references from setup. Reserve the hidden batches then. At the first nonzero flush, sleeper, death or Drowned God material access, ensure the exact mesh before exposure. Reuse the base rig's skinned vertices, excluding exactly the omitted surfaces in each costume. A worker copies the matching rows and generates LOD indices with the existing settings. Join on use, cache clear and exit. Material and texture creation stays on the main thread.

The street builds the universal beam and the two plague dead enumerated by the beasts film. The ship, wheel, bell and clock can warm on awakening. Restores, isolated powers, torn cloth and direct films have a synchronous first-use route, including the native wheel's four poses and bone bar. Deferred meshes can still cost time on acquisition. The loading pump waits at least one drawing interval between forced draws.

Unpinned --loading-film=twice, one job each, seed 43. The title clears caches once. Ready and step numbers below refer to the first and second Play after that, excluding the initial route through the probe. Times in ms.

| Version | Run (s) | First / cached ready | First arms / crowd | Forced draws first / cached | First Play to street |
|---|---|---|---|---|---|
| Before | 074129-47288-c22b6053 (42.13) | 4139 / 460 | 743 / 2279 | 43 / 4 | 8522 |
| Lazy trial | 074511-36408-284724e1 (71.23) | 3095 / 463 | 466 / 1520 | 30 / 4 | 7540 |
| Worker | 074957-29496-f908bee3 (126.40) | 3093 / 499 | 462 / 1514 | 29 / 4 | 7657 |

Cold readiness improved by 1046 ms (25%). Worst forced-draw gap 231 to 219 ms. Cached readiness worsened by 39 ms, cached Play to street 3006 to 4067 ms, much of that after build while settling. The lazy trial's cached time was 2995 ms. Do not promise faster repeat loads. The total draw reduction also reflects the shorter build.

Films before `074213-37352-a4f8dfd6` (80.49), lazy `074431-22188-f04782c4` (39.18, pack `074349-33248-4d824d69`), worker `074817-6856-bedbf50c` (99.56, pack `074730-46488-33666c3b`). All three street PNGs identical. After capture a temporary probe requested the four sleepers and compared mesh arrays, LOD tables, fallen samples and both pose textures via Godot hashes, plus the first surface of nine street meshes. All matched. In order pilgrim, flagellant, archer, unplated, the first sleeper call went from 55.65 / 21.85 / 10.75 / 9.52 ms lazy to 14.93 / 4.10 / 4.03 / 3.03 ms worker. Previously already paid during load, 0.02–0.03 ms on use. A first-use stall remains possible.

## Small equivalence checks

These are executable against the retained evidence from the worktree root. The extra counters, role probes and PNG capture hook were removed before acceptance. The film files and godot.log files are local evidence, outside version control.

```powershell
$ErrorActionPreference = 'Stop'
function Test-LaneBPair([string]$before, [string]$after, [string[]]$names) {
    foreach ($name in $names) {
        $a = (Get-FileHash -Path "builds/test-runs/*-$before/endless/$name").Hash
        $b = (Get-FileHash -Path "builds/test-runs/*-$after/endless/$name").Hash
        if (!$a -or $a -ne $b) { throw "Mismatch $name in $before and $after" }
    }
    "Matched $($names.Count) images in $before and $after"
}
$street = 'still_09.png','still_24.png','still_33.png'
Test-LaneBPair '47b71989' 'c0f54a1b' $street[0..1]
Test-LaneBPair 'c0f54a1b' '186f562e' $street
Test-LaneBPair '186f562e' '9a0def63' ($street + 'still_35.png')
Test-LaneBPair '9a0def63' '872141fd' ($street + 'still_35.png')
Test-LaneBPair 'c2a0f4e7' 'c4ce43ba' 'lesson_dig.jpg','lesson_dig_hover.jpg','lesson_dug.jpg'
Test-LaneBPair 'dc35f87d' '965bff45' ('t1','t2','t3','haste' | ForEach-Object {"picker_$($_)_dealt.jpg"})
function Get-LaneBCuts([string]$id) {
    Get-Content "builds/test-runs/*-$id/endless/godot.log" |
        Where-Object { $_ -match '^(ROLE|POOL) ' } | ForEach-Object { $_ -replace ' us=\d+', '' }
}
$expected = Get-LaneBCuts 'a4f8dfd6'
foreach ($id in 'f04782c4','bedbf50c','af22c4d7') {
    Test-LaneBPair 'a4f8dfd6' $id $street
    if ($expected.Count -ne 13 -or (Compare-Object $expected (Get-LaneBCuts $id))) { throw "Changed cuts in $id" }
    "Matched 4 roles and 9 pools in $id"
}
$poses = Select-String -Path 'builds/test-runs/*-af22c4d7/endless/godot.log' -Pattern '^ELITE_FIRST_USE .* ok=true$'
if ($poses.Count -ne 3) { throw 'First demand did not return the exact committed mesh' }
```

## Remaining review and ownership

* Wind props stayed on their node sway. The audit's 3–5 candidates per house across 50 houses suggests roughly 150–250 individual props before grouping. Visible count, material splits and shadow passes determine calls saved. There is no isolated millisecond estimate. The audit's 0.5–0.9 ms render CPU and 0.8–1.4 ms GPU estimates cover its **entire** geometry bundle, including changes this lane specifically excludes. Opus would need to approve the motion before any shader sway experiment.
* No gameplay lifetime, feed query, native, crowd simulation, navigation, combat, LOD bias, Colony LOD, mesh source or Lane A test edits. No art requested or made. The release pack generated untracked uid sidecars for picker_film.gd, rider_meshes.gd, tests/boss_review.gd and tests/boss_timeline.gd. Keep those out of these commits. The brief and perf_run.ps1 were already here. Older Lane B release_pack directories were retired for disk space. Timed runs, logs and images were kept.
* The four-start limit is shared across producers. When a render frame always includes physics, warming can be starved. Demand paths remain necessary. Stage reads Elite poses by meshes.get("kind/pose"). Its read-only lookup now requests the exact pose even with no idle frame. On a coordinated merge this could be simplified by calling Foundry.now directly from elites/stage.gd. That caller is outside this lane.
* For fast review, open the [original infection](../../../../builds/test-runs/20261215-072534-46876-186f562e/endless/still_35.png) and [instance infection](../../../../builds/test-runs/20261215-073057-47424-9a0def63/endless/still_35.png). The swarm pairs are [wide before](../../../../builds/test-runs/20261215-073057-47424-9a0def63/endless/still_09.png), [wide trial](../../../../builds/test-runs/20261215-073402-3728-872141fd/endless/still_09.png), [close before](../../../../builds/test-runs/20261215-073057-47424-9a0def63/endless/still_33.png) and [close trial](../../../../builds/test-runs/20261215-073402-3728-872141fd/endless/still_33.png).

## Acceptance

One run of each unless indicated. Full paths use the prefix above. Working-tree debug checks are separate from the release laps.

| Check | ID (s) | Result |
|---|---|---|
| run_checks | 075213-37560-07230a62 (84.57) | PASS 138 |
| --endless-check --seed=43 first attempt | 075338-33780-1cf4eacf (63.53) | FAIL runner, 357 game assertions passed but headless meter requested uninitialized textures. Fixed the zero-scale sentinel and skipped headless drawing. |
| --endless-check --boss-review | 075443-18292-018379fa (34.25) | PASS 63 |
| --endless-check --town-check --seed=43 | 075518-42628-d2536db5 (13.59) | PASS 27 |
| --endless-check --first-night=0 --first-night-check --seed=43 | 075533-46124-4c23766c (56.47) | PASS 61 |
| --endless-check --rites-check --trade-check --seed=43 | 075630-44860-cb54a8ac (67.89) | PASS 14 |
| --endless-check --areas-check --area=countryside --seed=43 | 075739-44548-ddebcd77 (193.82) | PASS 54, including Church hours and Abbey arrival |
| --endless-check --first-night=7 --first-night-check=death --seed=43 | 080054-42572-cab96abf (55.72) | PASS 12, ObjectDB leak warning on exit, origin unconfirmed |
| shire --shire-check --shire-reached=pits --shire-reveal | 080150-32660-8cda8f52 (56.98) | SHIRE PASS |
| Last fixed Town capture and forced Elite lookup | 080320-29276-af22c4d7 (28.38) | PASS film with trial pack 080302-26564-ca728d2d. Three street images, 13 asset groups, and Butcher walk1, walk1+a, dead on demand all matched. |
| run_checks cleaned rerun | 080350-28424-fb7ece71 (1.24) | PASS 138 |
| --endless-check --seed=43 cleaned rerun | 080353-32668-d82098e9 (36.66) | PASS 357 |
| --endless-check --town-check --no-numbers --seed=43 | 080705-36332-f889221c (47.66) | PASS 27 |

Final pack `080430-33232-ac6133c5` (30.48) has the certificate diagnostic above. The staged executable was selected explicitly through its timestamp and the supplied preset confirmed RITES_FLOW checks=5 failed=0. The source used for that pack has no temporary counters, test hooks or worktree TLS override after the job. The staged scene override is the runner's own.

Other limits worth checking in a combined build include the shared rat mesh family on first request, an individual large texture exceeding the soft budget, and water materials retained across Runs. The stir guard checks the actual material cache because wells and canals use water too. A previously wet scene can leave cached materials on a dry street.
