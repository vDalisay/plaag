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
./tests/run_tests.ps1 -Check shire -Rendered -Resolution 3440x1440 -Arguments @('--shire-film=start,land,plate,bite', '--shire-reached=pits')
./tests/run_tests.ps1 -List
```

| Route | Purpose | When to use it |
|---|---|---|
| `quick` (default) | Small real-state contracts and a boot of the main scene | Normal edit feedback |
| A named `-Check` | One affected component or diagnostic route | Changes with a specific risk; use `-List` for names |
| `-Rendered` | The same check in a window at `-Resolution` (default 1920x1080) | Presentation checks; takes the machine alone |

The opt-in `shire` route opens the Shire (scenes/modes/endless/shire.tscn) and needs `--shire-check` or `--shire-film=<names>` (scripts/modes/endless/shire/shire_check.gd says what each does). `--shire-reached=<id>` makes that Area the furthest reached for the launch, and `--shire-reveal` plays its reveal again. The check bites through the furthest Area's threshold with the real Surge, follows the run it starts, comes back through the results' way home and bites into the Nest.

The opt-in `endless` route runs the actual Endless Round. Its headless probes use fixed 30 FPS and take both runner slots.

`--endless-check` is pinned (`Run.pinned`): the common dice follow `--seed`, `Run.now_ms()` counts the frames' own time instead of the wall clock, worker results (nav bake, scenery, crowd paths, sign prints) are taken at the first asking, and no budget reads the machine's speed. One seed then plays out the same way on a loaded machine as on an idle one. New code that times by the wall clock or polls a worker should use `Run.now_ms()` and `Run.task_done()` so that it stays pinned too. A script the quick suite compiles (`tests/run_checks.gd` is a `--script` run, compiled before the autoloads exist) cannot name `Run`: it preloads `scripts/game/run_clock.gd` as `RunClock` and calls the same two through it. See docs/work/tests/STEADY.md.

Each invocation writes logs and private user data beneath a unique `builds/test-runs/` directory (`-OutputRoot` changes it). The runner keeps a `.gdignore` in `builds/` and the output root so the editor never imports run output. It sets `APPDATA`, `LOCALAPPDATA` and the XDG folders before Godot starts, so a check cannot overwrite the player's settings or saves, and passes `--audio-driver Dummy` unless `-Audible` is given.

At most two headless engine processes run concurrently through the runner; rendered runs are exclusive. The runner bounds lock waits and execution, returns nonzero on failure, and kills its child engines on timeout or exit. A script printing PASS before crashing is still a failed run: the runner scans the engine log and both output streams, and any `ERROR:`, `SCRIPT ERROR:` or parse error fails the check. Warnings are counted and shown.

## Adding or changing a check

A check is a `tests/<name>.gd` script that `extends SceneTree`, prints one summary line and calls `quit(failures)`. Register its name in the runner's `$suites` or `$extra` list; there is no discovery. Keep one small check only when it protects an important invariant, concrete regression or difficult edge case, and use real production scenes and components rather than mocks.

For the handoff, record starting state, command or actions, observed result, process exit, duration, log location and remaining limitations. Run the affected flow in the actual game at the end.
