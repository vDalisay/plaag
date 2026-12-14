# Testing the game with a small feedback loop

Use native Godot checks while editing, then exercise the affected flow in the game before handing off a completed gameplay change. A headless engine runs actual GDScript, state and physics without a game window. It cannot establish appearance, input feel, audio quality or controller usability. Read the Godot tooling guidance first; it owns the engine path, Godot MCP restrictions and isolation rules.

## Local commands

Requires Windows, PowerShell 7.2+ and an imported Godot 4.6.3 checkout. Select the exclusive import route once before running checks.

```powershell
$env:GODOT_EXE = 'C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe'
./tests/run_tests.ps1 -Check import -LockWaitSeconds 600
./tests/run_tests.ps1                    # quick suite
./tests/run_tests.ps1 -Check run_checks  # one named check
./tests/run_tests.ps1 -Check run_checks -Rendered  # same check with a window
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 340 -Arguments @('--endless-probe', '--bot', '--build=carrion', '--seed=43', '--limit=315')
./tests/run_tests.ps1 -Check shire -Arguments @('--shire-check', '--shire-reached=pits', '--shire-reveal')
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--surge-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--town-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -Rendered -FixedFps -TimeoutSeconds 240 -Arguments @('--endless-check', '--town-check', '--film-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -Arguments @('--endless-check', '--first-night=0', '--first-night-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -Rendered -TimeoutSeconds 400 -Arguments @('--endless-check', '--first-night=7', '--first-night-check', '--first-night-film', '--seed=43')
./tests/run_tests.ps1 -Check shire -Rendered -Resolution 3440x1440 -Arguments @('--shire-film=start,land,plate,bite', '--shire-reached=pits')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 200 -Arguments @('--endless-check', '--rites-check', '--quest-tour', '--seed=43')
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1280x720 -TimeoutSeconds 180 -Arguments @('--endless-check', '--rites-check', '--trade-check', '--film-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -Rendered -FixedFps -TimeoutSeconds 240 -Arguments @('--endless-check', '--rites-check', '--discovery-tour', '--area=abbey', '--film-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -Arguments @('--endless-check', '--areas-check', '--area=countryside', '--seed=43')
./tests/run_tests.ps1 -List
```

| Route | Purpose | When to use it |
|---|---|---|
| `quick` (default) | Small real-state contracts and a boot of the main scene | Normal edit feedback |
| A named `-Check` | One affected component or diagnostic route | Changes with a specific risk; use `-List` for names |
| `-Rendered` | The same check in a window at `-Resolution` (default 1920x1080) | Presentation checks; takes the machine alone |

The opt-in `shire` route opens the Shire (scenes/modes/endless/shire.tscn) and needs `--shire-check` or `--shire-film=<names>` (scripts/modes/endless/shire/shire_check.gd says what each does). `--shire-reached=<id>` makes that Area the furthest reached for the launch, and `--shire-reveal` plays its reveal again. The check bites through the furthest Area's threshold with the real Surge, follows the run it starts, comes back through the results' way home and bites into the Nest.

`--surge-check` holds Surge with the pointer away from the Lead Rat in a real Town Round: the Adults go to the pointer and Bite on the way, the Lead Rat walks on, and letting go brings them back (`SURGE_POINT checks=`).

`--town-check` plays the starting street of a real Town Round (`tests/town_flow.gd`). It sees ratters and the mob there from the first second, and that residents, ratters and the mob cannot wind up or land a blow on the Lead Rat or a follower while a lone guard can. It raises the Year and grants Adults to see that neither calls the Watch, then moves the Area clock on to each Tier's minute and watches its Hue and Cry come there. It holds and releases Surge against men-at-arms, sees 200 Adults fail to call the last Tier, breaks the line, Feeds on ratters and the mob and weighs the Breeds and Giants. The log reports `TOWN_FLOW checks=`. With `--film-check` on a rendered run, look for `town_rout.jpg` and `town_broken.jpg` in the run's `endless` folder.

With `--rites-check`, choose one route. `--quest-tour` plays through the recurring sites and the Altar trade. `--trade-check` spends a Colony of Bloaters and tries a blind Chest redraw and a paid recipe. `--discovery-tour` visits a guardian and a signature quest in the chosen Area. Use seed 43 and one of `town`, `harbour`, `pits`, `countryside` or `abbey`. These routes shorten downtime and supply a Colony. Add `--film-check` to a rendered run for local stills. To check progression, `--areas-check` from the Countryside takes Walk on into the Abbey. Starting it in the Abbey checks the final Area and the end of the road.

`--first-night=<lesson>` starts the First Night (docs/adr/0013) at that lesson, 0 the hen to 7 the gate, with what a player would have had there. With `--first-night-check` the real night plays from that lesson to its end: each lesson's goal is met by moving the Lead Rat and Surging at the pointer, each hand is taken from the fixed cards, the Gatewarden is fought until the gate opens, and the night pays its Bones once (scripts/modes/endless/first_night/check_night.gd; `FIRST_NIGHT_CHECK checks=`). `--first-night-check=death` kills the Lead Rat in that lesson instead, sees the Nest teach on its first visit and comes back to the same lesson. `--first-night-film`, rendered only, saves stills of the Mauled (`mauled`), the road's dead (`road_<x>`), the gate's yard, the fight's moves (the Watch and the drop among them) and the Nest's lesson in the run's `first_night/` folder. The gate's check also takes the Mauled's page and its Perk, and sees the Gatewarden go over the wall, call the Watch and come down on the Lead Rat. The Shire's check also bites the First Night's tree, skips the night from it and comes back to the tree.

The opt-in `endless` route runs the actual Endless Round. Its headless probes use fixed 30 FPS and take both runner slots. `-FixedFps` gives a rendered `endless` run the same fixed 30 FPS, so the probe's `--frames=<n>` recorder (`scripts/modes/endless/frame_film.gd`, any probe mode, the raid driver too) saves every drawn frame however slowly it renders and quits after n. `--frames-zoom=<start>[:<end>]` draws the picture closer (a push-in) without the Round seeing the closer view, and `--frames-slow=<from>:<to>:<scale>` slows the Round's clock between those Round seconds. `tools/steam/trailer.ps1` films the Steam trailer that way. (Godot's Movie Maker is no use here: it fixes its size when the engine starts, and on the hidden desktop the window starts at 1280x720 until the probe resizes it.)

`--endless-check` is pinned (`Run.pinned`): the common dice follow `--seed`, `Run.now_ms()` counts the frames' own time instead of the wall clock, worker results (nav bake, scenery, crowd paths, sign prints) are taken at the first asking, and no budget reads the machine's speed. One seed then plays out the same way on a loaded machine as on an idle one. New code that times by the wall clock or polls a worker should use `Run.now_ms()` and `Run.task_done()` so that it stays pinned too. A script the quick suite compiles (`tests/run_checks.gd` is a `--script` run, compiled before the autoloads exist) cannot name `Run`: it preloads `scripts/game/run_clock.gd` as `RunClock` and calls the same two through it. See docs/work/tests/STEADY.md.

Each invocation writes logs and private user data beneath a unique `builds/test-runs/` directory (`-OutputRoot` changes it). The runner keeps a `.gdignore` in `builds/` and the output root so the editor never imports run output. It sets `APPDATA`, `LOCALAPPDATA` and the XDG folders before Godot starts, so a check cannot overwrite the player's settings or saves, and passes `--audio-driver Dummy` unless `-Audible` is given.

At most two headless engine processes run concurrently through the runner; rendered runs are exclusive. The runner bounds lock waits and execution, returns nonzero on failure, and kills its child engines on timeout or exit. A script printing PASS before crashing is still a failed run: the runner scans the engine log and both output streams, and any `ERROR:`, `SCRIPT ERROR:` or parse error fails the check. Warnings are counted and shown. Add `-Verbose` to include the engine’s shutdown diagnostics in `stdout.log`.

## Measuring a crowded Round on Windows

Install the Godot 4.6.3 Windows release templates and build both native targets. Use the same DLL and pack throughout a comparison. The runner exports the current checkout into a private directory and stages its template and native library there. Only that directory has the Round override. Choose the run directory printed by the pack step. The example uses its name in place of `<run>`.

```powershell
./native/build.ps1 -Target both
./tests/run_tests.ps1 -Check release_pack -TimeoutSeconds 160
$exe = (Resolve-Path 'builds/test-runs/<run>/release_pack/Plaag.exe').Path
$lap = @('--endless-check','--rites-check','--street-laps','--late-build','--seed=43')
./tests/run_tests.ps1 -Check endless -PackedEndless -Godot $exe -Rendered -Resolution 1920x1080 -TimeoutSeconds 160 -Arguments $lap
./tests/run_tests.ps1 -Check endless -PackedEndless -Godot $exe -Rendered -Resolution 1920x1080 -TimeoutSeconds 160 -Arguments ($lap + '--live-stream')
```

The first route pins worker completion in the same way as other checks. The second uses the game's ordinary worker schedule during the laps. Removing `--late-build` gives the original populated street without the staged Rat Wheel kit. With the kit, the driver grants 20 Perks, seeds Bloaters and repeatedly aims and holds Surge. The camera, elapsed time, population replenishment and scripted movement make this a stress measurement. Each lap is ten wall-clock seconds. Never use `-FixedFps` to time it. Adding `--film-check` captures the action for visual inspection and invalidates timing comparisons.

Read `RITES_STREET` for throughput and p95 frame time. In `LAP_COST` the first fraction is the share of frames slower than 8.33 ms. The times after p99 are median and p95 in milliseconds. Physics and idle classify complete frame intervals by whether any physics step occurred. The other columns sample subsystems and can overlap. A passing check establishes the setup and a clean run. It does not impose a speed threshold.

## Adding or changing a check

A check is a `tests/<name>.gd` script that `extends SceneTree`, prints one summary line and calls `quit(failures)`. Register its name in the runner's `$suites` or `$extra` list; there is no discovery. Keep one small check only when it protects an important invariant, concrete regression or difficult edge case, and use real production scenes and components rather than mocks.

For the handoff, record starting state, command or actions, observed result, process exit, duration, log location and remaining limitations. Run the affected flow in the actual game at the end.
