# Brief: the final performance pass (Neon alone)

16 December 2026 · worktree `C:\Users\Home\Documents\plaag\.claude\worktrees\gods-neon5` (branch gods-neon5, from gods at 10186526: the boss pass, finished and live on the Steam beta as 0.1.0.1393)

The owner's words: "let a single gemini neon high do it by themselves at the end". You are that agent. You work alone; no other lane is running.

## The goal

The owner wants the late Endless street at least 50 % faster than audit2 measured. Audit2 put late lap 2 at 20.30 / 24.43 ms p95 / p99, so the target is about **10.15 / 12.2 ms**. The standing target for the whole game is p95 8 ms and p99 11 ms at 1920×1080. Today's build measured late lap 2 at about 18.4 / 21.7 and street lap 2 at about 10.2 / 12.1.

## Read first

- `AGENTS.md`.
- `docs/testing.md` ("Measuring a crowded Round on Windows").
- The Godot tooling guidance and the Gameplay verification policy in `docs/guidance/`.
- **The plan:** `docs/work/gods/perf/audit3/opus.md`, all of it. It is the Opus audit of today's build: where the frame goes, seven plan items that need no approval, the hitches, and what needs approval. `audit3/neon.md` and `audit3/astra.md` are the two earlier audits.
- **Work already done, in this folder** (`docs/work/gods/perf/neon5/`). Three lanes started on the plan and were stopped by the owner before their work was merged. Their diffs against your start and their handovers are here; reuse what is good. Their handovers report Late lap 2 as start → result (p95 / p99, ms).
  - `gods-perf4a.diff` with `lane_a10_handover.md` and `fixed_laps.md`.
    - **Built:** hits beyond a tick's budget land on the next tick, and the Colony's rats steer on alternate ticks.
    - **Result:** 18.75 / 22.40 → 17.03 / 19.02.
    - **Its mistake:** it raised the ordinary Crowd's decisions from 10 Hz to 30 Hz. Undo that; the owner approved 30 Hz in place of 60, never faster than before.
    - **Also in the diff:** an unfinished, unreviewed native impact ring (audit item 1).
  - `gods-perf4b.diff` with `lane_b4_handover.md`.
    - **Built:** small crowd figures near the edge of the view cast no shadow, proven pixel for pixel in the middle of the frame.
    - **Result:** 18.86 / 21.86 → 17.46 / 20.22, not clearly from the shadows.
    - **Also in the diff:** the unfinished `LAP_TOP` instrumentation.
  - `gods-perf4c.diff` with `lane_c4_handover.md`.
    - **Built:** poses are cut ahead of need and never twice, the next Elite is cut before it is worn, the HUD redraws by block, and the torch pools read a cached list.
    - **Result:** a live Round showed no main-thread stall over 4 ms; the frame gain was within noise.
    - **Found but not fixed:** the Net-caster's first net and the Burning Rider's first gallop freeze a frame for about 390 ms in the playground. Find and remove that freeze; first-use shader or pipeline compilation is the suspect.

## What may change

- **Approved by the owner.** These three may change the fixed-lap signatures; record the new ones and prove they repeat:
  - hits spread over two ticks when many land at once;
  - Crowd and Colony decisions at 30 Hz instead of 60, never faster than before;
  - small crowd figures near the edge of the view lose their shadows.
- **Without approval:** anything that keeps every pixel and every rule, which is the plan items of `opus.md`. Prove it with equal signatures and the census pixel comparison.
- **Not approved, never build:** `thread_model = 2` (the render thread), 30 Hz physics, `msaa_2d` off, fewer plague areas per tick, 12 Hz movement for the crowd, prey or effects, `lod_bias` or Colony LOD, a shorter corpse keep, the Mobile renderer, a fitted shadow distance. The render thread's two preconditions (the empty-image texture update, and harness pacing independent of render signals) are bug fixes, and you may fix them. Do not switch the thread model on.

## How you work here

**Edit files** only inside this worktree. Do not edit `.git`, `.agents`, `bin` or `override.cfg`. `bin` is rebuilt by the build command.

**Shell:** only these commands run, typed exactly. Every other command is refused. The run, check and build commands wait for and retry the shared lock themselves.

- **Search:**
  - Write `docs/work/gods/perf/neon5/query.txt`:
    - line 1 is `search`, `list` or `files`;
    - line 2 is a regex, a folder or a glob;
    - line 3, optionally, is a folder to search in.
  - Then run `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon5_search.ps1`.
- **Measure:** `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon5_run.ps1 <preset>`. Use `pack` first after any change; the laps run the newest pack. The presets are:
  - `pack`;
  - `laps_late_fixed`, `laps_street_fixed`, `laps_late`, `laps_street`;
  - `probe_street`;
  - `first_night`;
  - `boss_net_caster`, `boss_field_burner`, `boss_bone_burner`, `boss_rat_knotter`, `boss_fumigator`, `boss_mother_of_cats`, `boss_gravedigger_captain`, `boss_executioner`.
- **Check:** `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon5_check.ps1 <route>`. The routes are `quick`, `import`, `endless`, `boss_review`, `church`, `abbey`, `wrath`, `beasts`, `town`, `night`, `pits`, `field`, `harbour`, `glutton`. Run `import` after adding a `.gd` file.
- **Native build:** `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon5_build.ps1` rebuilds both DLLs after any change under `native/`.
- **Free disk:** `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon5_clean.ps1` deletes your test-run folders and packs. C: must stay above 10 GB: run it whenever `FREE_GB` drops under 10.5, and after reading each set of laps.

## Method

1. **Baseline:** run `pack`, then three `laps_late_fixed` and three `laps_street_fixed`, alternating. Record each lap's p95, p99 and signature. Quote medians with their spread.
2. **Build the plan in this order,** measuring each step the same way. Keep what pays and take out what doesn't.
   1. Lane A's hit budget and Colony alternation, with the Crowd's 10 Hz cadence restored.
   2. Lane C's hitch fixes, then the Net-caster and Rider first-blow freeze.
   3. Audit items 1 and 2: the native hit path, then cheaper deaths. Item 1 has the most to gain.
   4. Item 5: the meter's hot fields made native.
   5. Items 4 and 3: scenery merged per chunk behind its pixel gate, then the overlay.
   6. Items 6 and 7.
   7. Lane B's edge shadows.
3. **Checks after your last change:** every route in the check list passes.

## Handover

Write `docs/work/gods/perf/neon5/handover.md`. It covers:

- every step, with its late lap 2 and street lap 2 p95 / p99 against your baseline and against audit2;
- the final signatures and the repeat proof;
- the pixel proofs for the no-approval items;
- each check's result line;
- what is left, and what it would take.

Leave everything uncommitted; Opus reviews and commits. Do not stop to ask.
