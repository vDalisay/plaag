# Brief: the third performance audit, three independent auditors (read and measure only)

15 December 2026 · worktree `gods-audit3` (branch gods-audit3, frozen at gods `443094fb`)

The owner asked for three independent performance audits of the same build, by three different models, "to see how we can keep optimizing performance". You are one of them. The other two audit this same worktree at the same time. **Work alone**: in `docs/work/gods/perf/audit3/` open only this brief and your own files, and do not look for the others' notes. The owner wants three opinions to compare, not one. Two Astra lanes will build what is chosen from the three and Opus reviews it. You write a report. You change no game code.

## The goal

- The owner's standing target: **p95 8 ms and p99 11 ms at 1920×1080 for the whole game**, the late Endless street being the hardest place.
- The round's target: **at least 50 % off p95 and p99 of late lap 2** against the second audit's baseline (`audit2.md`: late lap 2 p95 20.30 ms, p99 24.43 ms), so about **10.15 / 12.2 ms**.
- Where it stands: after both lanes' work (below), the last fixed-lap medians on gods were late lap 2 **15.30 / 17.61**, late lap 1 11.87 / 14.72, street lap 1 7.48 / 9.36, street lap 2 8.38 / 9.63 (three runs each). About 25 % / 28 % so far.

## What has been done since the second audit

Read these in `docs/work/gods/perf/`: `audit.md`, `audit2.md` (the plan the lanes built from), `lane_a_handover.md`, `lane_a2_handover.md`, `lane_a3_handover.md`, `lane_a6_handover.md`, `lane_b_handover.md`, `lane_b2_handover.md`, `lane_b3_handover.md`. In short:

- **Lane A (native and simulation):** native nav joins, one native target grid, the Crowd's Infection loop native (A0–A2); the Crowd's minds native (`street_minds`), the Colony step on a worker thread at 400 rats or more (`begin_step` / `finish_step` with a barrier), motes, bodies and Prey native, the rim on a second surface (A3–A5); the hits native (`street_strikes`: the Swipe and bites), the pulse catch native, pooled falls (`street_heap`) (A6–A8).
- **Lane B (streaming, draw, settings):** the probes, streaming spread over frames, an overlay guard (B0–B2); measurement only after that (B3/B4): `PerfCounters` made thread-safe, `LAP_DEVICE`, `LAP_PIPELINES`. **Tried and dropped:** a 12 Hz manager for drawing steps, shader pre-warming, `thread_model = 2` (texture errors and changed replays). The handovers say why.
- The rule the lanes kept: **the four fixed-lap replay signatures stay equal** (street 2577598181 / 2763012653, late 2154779250 / 2938553636), no hit delayed, no look change.

## What is being built now (do not propose these again)

The owner approved three changes that change feel or look a little. Other lanes are building them now:

1. **Spread hits over two ticks** when more land in one physics tick than a budget allows. The rest resolve on the next tick, at most 1/60 s late. Hits on the Lead Rat, boss blows and the Lead Rat's own Swipe and Bite stay immediate.
2. **Crowd and Colony decisions on alternating ticks.** Two cohorts each decide every other tick (30 Hz decisions). Movement, collisions and hits stay at 60 Hz.
3. **Shorter shadows.** Small crowd figures near the edge of the view stop casting shadows. The centre of the view is unchanged, and bosses, the Lead Rat and buildings keep theirs.

Assume all three land. Estimate what each is worth if you can, and **critique them** if you see a better way or a trap. Your plan is what comes **after** them.

**Not approved:** 30 Hz physics, `msaa_2d` off, fewer plague areas per tick, 12 Hz movement for the crowd, prey or effects, `lod_bias` or Colony LOD, a shorter corpse keep, the Mobile renderer. You may rank these (and new ones) under "Needs approval" with their gains, but the main plan must not depend on them.

## New since the second audit, not yet measured by anyone

The game changed a lot today. Anything here may have added cost, so look at it:

- **Damage numbers** on every hit from every source, summed per person. The Swipe's numbers print bolder.
- **The Swipe:** the Lead Rat's attack fires by itself every 1.2 s ahead of it and hits everyone in its arc (1.6 m reach).
- **Bars:** health bars are gone from every enemy except bosses, Exterminators and Journeymen.
- **Bosses redrawn:** the Elites, the Harbour, the Pits and the Countryside have more drawings each (27 to 32 per master). The drawings are cut in code when a boss spawns, and some masters' cut times are near 20 ms, which is a possible spawn hitch. New attacks, oversized thrown tokens, a view jolt on heavy blows and a freeze when a blow hits the Lead Rat were also added.
- The playground can now spawn every boss, including the Church's six, the Gatewarden and Wrath's forms, so their fights can be measured.

## What to do

1. **Baseline on this worktree as it is.** Run `pack` once, unless `laps_late_fixed` already finds a packed build. Then three runs each of `laps_late_fixed` and `laps_street_fixed`, alternating. Report every lap's p95, p99, signature, medians and spread. If a signature differs from the four above, say so first: that would be a determinism break.
2. **Where the frame goes** on late lap 2:
   - tick and non-tick frames;
   - the p95 frame and the p99 frame;
   - the main thread against the worker threads against the GPU;
   - script against native against the engine.

   Use the existing lines (`LAP_PHASE`, `LAP_COUNTERS`, `LAP_TOP`, `LAP_PEAK`, `LAP_DEVICE`, `LAP_PIPELINES`, the street trace; "Measuring a crowded Round on Windows" in `docs/testing.md` explains them). Say what is still unknown.
3. **Hitches:** single-frame spikes from spawning, streaming, cutting drawings, first-use shaders or tree changes. Find where they happen and how long they last.
4. **Beyond the late street.** The target is for the whole game. Measure what you can of:
   - a boss fight or two, both a redrawn master and a Church boss or the Gatewarden;
   - the First Night;
   - anything else that looks heavy.
5. **The plan.**

## The report: `docs/work/gods/perf/audit3/<your name>.md`

Your name is `neon`, `astra` or `opus`.

1. **Baseline:** the table, with run ids and log paths.
2. **Where the frame goes**, and what is still unknown.
3. **The plan, ranked by expected gain** at late lap 2 p99, then p95. Each item gives:
   - the evidence (numbers, or code with `path:line`);
   - why it costs;
   - the change, concrete enough to build: what moves where, what crosses a thread or the native boundary, how the main thread applies it;
   - the expected gain in ms at p95 and p99, and how sure you are;
   - the risk to rules and look, and how an implementer proves nothing changed: equal signatures where they must stay equal, the checks, pixel comparisons;
   - how to verify the gain with the fixed presets.

   Say how far the plan gets toward 10.15 / 12.2 and toward 8 / 11, with the in-flight three counted separately.
4. **The in-flight three:** your estimate of each and any critique.
5. **Hitches and beyond the late street:** what you found, with fixes.
6. **Needs approval:** ranked, with gains.
7. **Work split for two implementers:**
   - two lanes whose files do not overlap, each in order;
   - the first step of each is any instrumentation the rest depends on;
   - all native C++ work goes to one lane, since both cannot rebuild the extension;
   - the bosses' folders (`bosses/`, `elites/`, `church/`, `first_night/`) are being worked on by drawing lanes; touch them only with a small, named change.
8. **What you could not measure**, and the counter or probe that would.

## Rules for everyone

- **Read anything** in this worktree. Write only your own files in `docs/work/gods/perf/audit3/`. Edit no tracked file. Add no `override.cfg`. Rebuild nothing native. Other auditors share this worktree, and any change would spoil their measurements.
- **Run Godot only** through `docs/work/gods/perf/perf_run.ps1 <preset>` or `pwsh -NoProfile -Command "./tests/run_tests.ps1 ..."` with `-LockWaitSeconds 600` at most, on the hidden desktop.
  - Never `-Visible`, fullscreen, or the godot-mcp run, launch or import tools.
  - The runner's lock is shared with every lane on this machine, so expect waits.
  - Read the Godot tooling guidance in `docs/guidance/` before your first run.
- **Know the noise.** Other lanes compile, film and test on this machine. Repeat a run before you quote it, quote medians with their spread, and drop a run whose spread says it was disturbed.
- `perf_run.ps1 boss_fumigator` fails because the Fumigator has no barrage. Use another kind.
- Keep C: above 10 GB free. Delete only files you made.
- Do not stop to ask. Your report is the handover.

## Neon's tools (if you are Neon)

You have no shell but these exact commands. Any other is refused, and a refusal does not end your run.

- **Search:** write `docs/work/gods/perf/audit3/query.txt`, then run `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon_search3.ps1`.

  `query.txt` takes up to three lines:
  1. `search`, `list` or `files`;
  2. a regex (git grep -E), a folder, or a file ending;
  3. optional, for `search` only: the folder or file to search in. The default is `scripts`; use `native/src` for the C++.
- **Measure:** run `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon_run3.ps1 <preset>`, typed whole, one at a time. Each prints the result, the timing lines and the log paths, which you can read in full.

  The presets:

  | Preset | What it runs |
  |---|---|
  | `pack` | Builds the release pack |
  | `laps_late_fixed` | The late street, where the goal is judged |
  | `laps_street_fixed` | The populated street |
  | `probe_street` | A debug-build street probe, profiled from 60 s |
  | `first_night` | The First Night |
  | `boss_<kind>` | A boss in the playground, for executioner, catcher, doctor, piper, quarantine_master, net_caster, gravedigger_captain, bone_burner, field_burner, mother_of_cats or rat_knotter |
  | `duel_<kind>` | A boss fighting freely with 80 rats, profiled from 8 s, for archangel, cherub, inquisitor, gatewarden, wrath_rat_king, wrath_wyrm or wrath_drowned |
- **Write** only `audit3/query.txt` and `audit3/neon.md`.
