# Brief: the second performance audit, a drastic one (Neon, read and measure only)

The owner (2026-12-15) asked for a second, drastic audit after the first round: **at least another 50 % off the frame time**, and help with whatever it finds. Two Astra lanes will build your plan and Opus reviews. You write the audit; you change no game code.

## Where the first round left it

Read these first, in this folder (`docs/work/gods/perf/`): `audit.md` (your first audit), `lane_a_handover.md` and `lane_b_handover.md` (what was built from it, what was tried and dropped, and why). Both lanes are merged in this worktree.

- Lane A made the laps repeatable: the `*_fixed` presets step the game a fixed 1/144 s a frame, steer and refill by frame count, so every run plays the same street; frame times stay real microseconds. Three runs repeat within 0.8 ms at p95. **Judge only on the fixed presets.** The old wall-clock presets vary by 2 to 10 ms run to run.
- Fixed-lap reading before lane B was merged (lane A's handover, "Fixed-step follow-up"): late lap 2 p95 20.3 ms, p99 24.4 ms; street lap 2 p95 10.5, p99 18.9.
- A frame with a physics tick costs 9.3 ms more than one without on late lap 2: 7.5 ms in script physics callbacks (Crowd 2.8, Effects 2.0, Colony 1.0, the rest spread), 0.5 ms the native Colony step, under 0.1 ms the physics server itself.
- The p99 frames are mostly **not** physics: between idle processing and the draw they spend 15 to 19 ms. Nobody has found out what that is yet.
- The GPU is not the limit (GPU p95 about 4 ms). The game is CPU-bound on the main thread.

## The goal

1. First measure the baseline on this worktree as it is: `pack`, then three runs each of `laps_late_fixed` and `laps_street_fixed`, alternating. Report each lap's p95 and p99, their medians and spread.
2. The plan must take **at least 50 % off p95 and p99 of both late laps** against that baseline (half the milliseconds), and keep the street laps at least as good. The owner's standing targets are p95 8 ms and p99 11 ms at 1920x1080 in the late street; say how far your plan gets toward those too.
3. Be drastic. The first round tuned what was there; this one may change how the work is done:
   - move whole GDScript hot paths into the native extension (`native/src/`, C++, already holds ColonySim, the contact weighing, StreetPoseBuffer, the nav flood);
   - run independent work on Godot's `WorkerThreadPool` or a thread of the native side, overlapping the render, with the results applied on the main thread;
   - spread work that need not land on one frame over several (amortise round-robin), instead of doing all of it on the tick;
   - replace per-person nodes with server-side or batched objects (RenderingServer/PhysicsServer direct, MultiMesh) where the person is only drawn or only moved;
   - engine and project settings (render thread model, physics on its own thread, `physics_ticks_per_second` interpolation, VSync and frame pacing, shader cache, the rendering method), with what each costs;
   - anything else the numbers point at.
4. What must not change without the owner's approval, so mark any such idea **Needs approval** and rank it apart from the main plan: a game rule (damage, reach, warnings and their length, the physics tick rate, how many people and rats there are, corpses staying as food, how fast things move), and the look (drawings step at 12 a second, no blur or alpha, no `lod_bias` change, no Colony LOD, nothing drawn simpler). The main plan should reach the goal without them if it can; if it cannot, say how much is left and which approval items would close it.

## What you may do

- **Read files** with your file tools. Write only two files, both in `docs/work/gods/perf/`: `query.txt` (for searches) and your report, `audit2.md`.
- **Search** (you have no other search tool). Write `docs/work/gods/perf/query.txt`, then run exactly this command:

  `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon_search.ps1`

  `query.txt` takes up to three lines:
  1. `search`, `list` or `files`;
  2. for `search`, a regex (git grep -E); for `list`, a folder; for `files`, a file ending such as `.gdshader`;
  3. for `search` only and optional, the folder or file to search in (default `scripts`; `native/src` for the C++).
- **Measure** by running exactly one of these commands at a time (each prints the run's result, then the timing lines from its logs, `LAP_PHASE`, `LAP_COST`, `RITES_STREET`, `STREET_PROFILE` and the like, and the log paths, which you can read in full with your file tools):
  - `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon_run.ps1 pack`: exports a release build. Run it first; the laps need it.
  - `... neon_run.ps1 laps_late_fixed`: the late street (20 Perks, 660 followers, Surge), fixed step, packed release, 1080p. **The goal is judged here.**
  - `... neon_run.ps1 laps_street_fixed`: the populated street without the late kit, fixed step.
  - `... neon_run.ps1 laps_late` and `... laps_street`: the old wall-clock laps, only to compare with the first audit.
  - `... neon_run.ps1 probe_street`: a debug-build Endless probe profiled from 60 s at 1080p.
  - `... neon_run.ps1 first_night`: the First Night played through, rendered.
  - `... neon_run.ps1 boss_<kind>`: one boss fight in the dev playground; `<kind>` is one of executioner, catcher, doctor, piper, quarantine_master, net_caster, fumigator, gravedigger_captain, bone_burner, field_burner, mother_of_cats, rat_knotter.

  (`...` stands for `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon_run.ps1`; type the whole command.) Every other shell command is refused; a refused command does not end your run, so carry on with your file tools.
- **Know the noise.** Another lane may run tests on this machine meanwhile; runs wait for each other through the runner's lock. Repeat a run before you quote it. "Measuring a crowded Round on Windows" in `docs/testing.md` explains the lap lines; lane A's handover explains `LAP_PHASE`.

## What to find out

- **The p99 frames.** What runs between idle processing and the draw for 15 to 19 ms: `_process` callbacks (which ones, by name), deferred calls, signal storms, tree changes (`add_child`/`queue_free` bursts), mesh or texture uploads, shader compiles on first use, `RenderingServer` sync waits, GC of big arrays. If the existing lines cannot tell, say exactly which counter to add, where (file and function), and what it would print, so an implementer can add it first.
- **The tick frames.** Crowd (2.8 ms), Effects (2.0), Colony (1.0) and the rest: what in each costs, line by line, and how much of it could be native, threaded or amortised.
- **The whole frame on the main thread**: how many nodes `_process` or `_physics_process` every frame (count them from the code: groups, scenes, what each townsperson, rat, prop and HUD part runs), and which of them need to.
- Read the C++ in `native/src/` as well as the GDScript; say what the native step already does and what it could take over.

## The report: `docs/work/gods/perf/audit2.md`

1. **Baseline**: the table of the fixed runs above, with run ids and log paths.
2. **Where the frame goes**: the late lap 2 frame split into its parts (tick and non-tick frames, p95 and p99 frames), as far as the measurements allow, and what is still unknown.
3. **The plan, ranked by expected gain** at late lap 2 p99, then p95. Each item gives:
   - the evidence (numbers, or code with `path:line`);
   - why it costs;
   - the change, concrete enough to build (which functions move where, what data crosses the thread or native boundary, how the main thread applies the result);
   - the expected gain in ms at p95 and p99 of late lap 2, and how sure you are;
   - the risk to rules and look, and how an implementer proves nothing changed (equal results, the existing checks, pixel comparisons);
   - how to verify the gain with the fixed presets.
   The items' gains must add up, with your stated overlap, to at least half the baseline. If they cannot, say so plainly and what is missing.
4. **Needs approval**: the items that would change a rule or the look, each with its gain, ranked.
5. **Work split for two implementers**: two lanes whose files do not overlap, each in order, the first step of each being any instrumentation the rest depends on. All native C++ work goes to one lane, since both cannot rebuild the extension. Do not give either lane `scripts/modes/endless/elites/` or `elites.gd`; another lane is working there.
6. **What you could not measure**, and the counter or probe that would.

Do not edit any file other than `query.txt` and `audit2.md`. Do not run Godot any other way.
