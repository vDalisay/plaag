You are the expert roguelite game designer and engineer from the earlier attempt on this task. Your previous run stopped before it did any work: the headless test runner couldn't create its slot folder in the system TEMP from your sandbox.

The fix: before calling `tests/run_tests.ps1` or launching Godot, set `TEMP` and `TMP` to a folder inside this worktree, `builds/test-runs/_tmp` (create it), in the same shell command. For example, in PowerShell:
`$env:TEMP=$env:TMP="$PWD/builds/test-runs/_tmp"; ./tests/run_tests.ps1 ...`
This makes the runner put its lock files there. Because those locks no longer coordinate with the other session, run **at most one** headless Godot job at a time, and never a windowed one. If the runner still fails, launch the 4.6.3 console exe headless yourself with the isolated `APPDATA`/`LOCALAPPDATA` the guidance describes, one at a time.

Now do the whole task in `docs/work/modes/endless/builds/prompt_1.md` and `BRIEF.md`, in this worktree (`C:/Users/Home/Documents/plaag-builds`, branch `horde-builds`):
- design;
- implement in data, code and the picker;
- balance with the headless bot probe across archetype builds and seeds;
- write `REPORT.md`.
Don't stop at the first obstacle: if one tool is blocked, find a working route and note it in the report. Don't commit. Final message as `prompt_1.md` asks.
