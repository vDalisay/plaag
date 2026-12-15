# Brief: performance lane A (simulation, crowd, combat, navigation)

15 December 2026 · worktree `gods-perfa` (branch gods-perfa, from gods) · for gpt-6.3-astra xhigh

## The goal

The owner's targets, on this machine at 1920x1080 in the late Endless street (`laps_late`): **frame p95 at most 8 ms and p99 at most 11 ms.** Today it runs p95 12-17 ms and p99 17-26 ms. A Neon audit measured the whole game and ranked the causes: `docs/work/gods/perf/audit.md`. Read all of it. You are **Lane A** in its section 3; another Astra lane will do Lane B (rendering, shaders, HUD, background cutting, loading) after you start. Stay inside Lane A's files so the two merge cleanly.

The audit is a lead, not a verdict: its numbers are measured, but its causes are read from code. Measure before you rebuild something large, and drop a fix that measures as no gain.

## Your tasks, in this order

0. **Measure the hidden physics work first.** `LAP_COST` in `tests/rites_flow.gd` leaves 2-4 ms of each physics tick unattributed (audit 1.2 and the last row of section 4). Extend it with `phys_engine` (`Performance.TIME_PHYSICS_PROCESS` or the engine's physics step), `residents` (the streamed `Townsperson`s), `effects`, `breeds`, `motes`, `bodies`, as med/p95 like the others. Then run `laps_street` and `laps_late` once each and write down where the hidden time is. That decides how far F2 goes.
1. **F4**: the Crowd's contact weighing (`crowd._weigh_contacts()`) as one native `ColonySim` call, and `walk.set_walls()` only when the nav field's revision changes.
2. **F3**: `street_arms` per-frame work. The weapons' hits must stay the same: a sweep must not skip anyone it would hit today at a lower step rate (sweep the arc swept since the last step, not the current angle), and no weapon's damage per second may change. Reuse the scratch array in `around()`, cache Infection refs in the index, step the figures at 12 per second (the woodcut rule).
3. **F7**: `Colony._sync_params()` only when something changed; a kept corpse list instead of the group scan; motes batched.
4. **F2**: the streamed residents, as far as your step-0 measurement says it pays. Start with the cheap parts: no animation or fear ticks for residents that the wide street draws or that are out of view. Moving them off `CharacterBody3D` is allowed only if they keep every rule they keep today (walls, doors, fleeing, being Bitten, being Swiped, Contagion) and the checks below prove it.
5. **F9**: the nav pocket test without cloning the field, and incremental dynamic blockers (Gravedigger Captain, Siege engine).
6. **F10, simulation half**: Contagion reuses a spatial index; the Bone-Burner pools its fire patches.

**Not yours, leave alone:** F5 (the Crowd's and Prey's 24 Hz draw at close zoom; Opus will decide), every Lane B file, any `*_meshes.gd`, and the corpse lifetime `KEEP` in `bodies.gd` (corpses are food: that is a game rule, not a cost).

**Another Astra lane is building the Town bosses' attacks at the same time**, in `catcher.gd`, `doctor.gd`, `piper.gd`, `figure.gd`, `hunt.gd`, `playground.gd`, `barrage.gd`, `scripts/game/impact.gd`, `vfx_recipes.gd`, `journeymen_film.gd` and their tests. Do not edit those.

## Measuring

- `pwsh -NoProfile -File docs/work/gods/perf/perf_run.ps1 <preset>`: the same fixed runs the audit used, in this worktree. Presets: `pack` (export a release build; run it first, and again after any change before you measure), `laps_street`, `laps_late`, `laps_late_live`, `probe_street`, `first_night`, `boss_<kind>`. They print the timing lines. Rendered runs take the machine alone through the runner's lock, so expect to wait for the lock; keep them few: a before and an after per task, two laps each, is enough. If your sandbox cannot run a rendered preset, say so and list the commands for Opus.
- Timings vary between runs by 2-4 ms at p95; compare like with like (same preset, same lap) and say how many runs a number rests on.
- The native library: `./native/build.ps1 -Target both` (see `docs/testing.md`). The DLLs in `bin/` are tracked; rebuild both targets so they match the source.

## How you work (Astra lane)

- Read `AGENTS.md`, the Godot tooling guidance and the Gameplay verification policy in `docs/guidance/`, and `docs/testing.md`.
- Godot only through `pwsh -NoProfile -Command "./tests/run_tests.ps1 ..."` or `perf_run.ps1`, with `-LockWaitSeconds` at most 600. No `-Visible`, no import, no godot-mcp tools, one job at a time.
- If the runner fails reading Windows root certificates, a temporary worktree `override.cfg` with `network/tls/certificate_bundle_override` pointing to Git's CA bundle worked before; remove it after each job.
- Disk: the drive filled once today. A release pack is large. Before a pack or a long run, check there are at least 10 GB free; delete only your own older run folders under this worktree's `builds/test-runs` (keep the newest packed build), never anything else.
- Do not commit (your sandbox cannot reach the git folder): leave the work uncommitted, each task's files listed apart in the handover so Opus can commit them one by one.
- Never touch anything outside your worktree. Do not draw. Nothing may look different.
- No game rule may change: speeds, reaches, damage, timings, who can be hit. Add the smallest tests that prove a moved computation gives the same answer (for F4, the native contact weights against the old GDScript on a fixed street).

## Checks Opus will run on your work (run them yourself as you go)

- `-Check run_checks`
- `-Check endless -Arguments @('--endless-check','--seed=43')`
- `-Check endless -Arguments @('--endless-check','--town-check','--seed=43')`
- `-Check endless -Arguments @('--endless-check','--surge-check','--seed=43')`
- `-Check endless -Arguments @('--endless-check','--glutton-check','--seed=43')`
- `-Check endless -Arguments @('--endless-check','--first-night=0','--first-night-check','--seed=43')`
- The Pits bosses for F9 (`perf_run.ps1 boss_gravedigger_captain`) and any check `docs/testing.md` names for what you touched.

## Done means

- Each task measured before and after on `laps_late` (and `laps_street`), with the numbers in the handover; a task that gained nothing is reverted and said so.
- All the checks above pass.
- A handover at `docs/work/gods/perf/lane_a_handover.md`: per task, the files changed, why, the before/after numbers and run ids; risks; what is left and how much it would gain; anything that needs Opus.
