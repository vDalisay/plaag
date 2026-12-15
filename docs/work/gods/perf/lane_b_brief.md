# Brief: performance lane B (rendering, shaders, HUD, background cutting, loading)

15 December 2026 · worktree `gods-perfb` (branch gods-perfb, from gods) · for gpt-6.3-astra xhigh

## The goal

The owner's targets, on this machine at 1920x1080 in the late Endless street (`laps_late`): **frame p95 at most 8 ms and p99 at most 11 ms.** Today it runs p95 12-17 ms and p99 17-26 ms. A Neon audit measured the whole game and ranked the causes: `docs/work/gods/perf/audit.md`. Read all of it. You are **Lane B** in its section 3. Another Astra lane is doing **Lane A** (native code, physics, crowd simulation, combat, navigation) right now in its own worktree: stay inside Lane B's files so the two merge cleanly. Lane A also owns `tests/rites_flow.gd` (it is extending `LAP_COST`).

The audit is a lead, not a verdict: its numbers are measured, but its causes are read from code. Measure before and after each task, and drop a fix that measures as no gain.

## Your tasks, in this order

0. **Make boss fights measurable** (audit section 4, first row): let `probe.gd` keep sampling frames in the playground when `--profile-from=` is given, and have the playground's finish print the same percentile lines (`STREET_PROFILE`, p50/p95/p99, gpu p95, worst work) before it quits. Keep the playground's normal output and `PLAYGROUND PASS` as they are. Measure `boss_executioner` and one Town boss before task 1.
1. **F1**: background cutting and uploads off the physics frames, with a per-frame budget; scope the bosses' Foundry to the current Area (the Elites' and Church's likewise, as the audit says); defer the Abominations' cut until one is taken; spread the plates' uploads; release the Elites foundry's lock before `commit()`. A boss, Church figure, plate or Abomination must still be fully cut before it is first shown: where scoping means a cut could be late, wait for it the way the game already waits today (find how it waits before you change what is cut).
2. **F5, the UI and effects half**: stop the HUD and overlay redrawing every frame at close zoom. Read why the `camera.size < 55.0` bypass exists before removing it: marks and Damage numbers anchored to the world must still move with the camera on every frame it moves, so redraw on camera movement or changed content, and step what is drawn (a number's rise, a mark's drawing) at 12 per second as the woodcut guide says. Stop `duplicate(true)` of the boss bars per frame; warm the exact chain digit variant that is drawn (the `chain_marks.gd` cache bug); warm `meter.gd`'s textures off the main thread; skip `_stir_water` where there is no water.
3. **F8**: the shader fast paths that give bit-identical pictures only: the lantern's projection out of `fragment()`, the orthographic depth in one multiply-add with the perspective fallback, early discards before the depth and screen fetches in `vfx_area.gdshader` and the Church light. **Do not** skip the decay noise under the lantern (it can change which pixels go red).
4. **F6, non-visual**: corpses (`bodies.gd`) uploaded with `MultiMesh.set_buffer()` and culled outside the view; `character_model.gd`'s infected tint as an instance uniform instead of duplicated materials (same tint, proven with a before/after image of an infected person).
5. **F6, the Colony's rim pass** drawn from the hide and limb sub-mesh only, **only if** the result is pixel-identical: prove it with a before/after image of the swarm at close and wide zoom.
6. **F10, UI half**: the picker redraws on its 12 per second drawings only; the Nest's textures uploaded a few per frame during its fade-in.
7. **F11**: cold load: late and rare crowd roles baked off the main thread or lazily; Abomination and ship meshes built when their Perk or Patron is taken; the loading pump not forcing a full draw more than it needs. A role or mesh must exist before it is first drawn.

**Not yours, leave alone:** the corpse lifetime `KEEP` (corpses are food: a game rule), any `lod_bias`, any Colony LOD or simplified rat, the wind props' sway (batching them into a shader sway changes how they move: list it for Opus with what it would gain instead), any `*_meshes.gd`, and every Lane A file (see the audit's list). An Opus lane is cutting new boss poses in `catcher_meshes.gd`, `doctor_meshes.gd`, `piper_meshes.gd` and the Lead Rat's figure at the same time.

## Measuring

- `pwsh -NoProfile -File docs/work/gods/perf/perf_run.ps1 <preset>`: the same fixed runs the audit used, in this worktree. Presets: `pack` (export a release build; run it first, and again after any change before you measure), `laps_street`, `laps_late`, `laps_late_live`, `probe_street`, `first_night`, `boss_<kind>`. They print the timing lines. Rendered runs take the machine alone through the runner's lock, so expect to wait; keep them few: a before and an after per task, two laps each. If your sandbox cannot run a rendered preset, say so and list the commands for Opus.
- Timings vary between runs by 2-4 ms at p95: compare like with like and say how many runs a number rests on.
- For anything that could change a picture, compare a before and after frame at the same seed and frame (`-Rendered -FixedFps` with `--frames=` and the film flags in `docs/testing.md`), and keep the two images for Opus.

## How you work (Astra lane)

- Read `AGENTS.md`, the Godot tooling guidance and the Gameplay verification policy in `docs/guidance/`, `docs/testing.md`, the VFX contract in `docs/dev/`, and the "Speed" part of `docs/guidance/woodcut-animation.md`.
- Godot only through `pwsh -NoProfile -Command "./tests/run_tests.ps1 ..."` or `perf_run.ps1`, with `-LockWaitSeconds` at most 600. No `-Visible`, no import, no godot-mcp tools, one job at a time.
- If the runner fails reading Windows root certificates, a temporary worktree `override.cfg` with `network/tls/certificate_bundle_override` pointing to Git's CA bundle worked before; remove it after each job.
- Disk: the drive filled once today. A release pack is large. Before a pack or a long run, check there are at least 10 GB free; delete only your own older run folders under this worktree's `builds/test-runs` (keep the newest packed build), never anything else.
- Do not commit (your sandbox cannot reach the git folder): leave the work uncommitted, each task's files listed apart in the handover so Opus can commit them one by one.
- Never touch anything outside your worktree. Do not draw. Nothing may look different, except that things anchored to the world must keep their place.
- No game rule may change. Add the smallest tests that prove a moved computation gives the same answer.

## Checks Opus will run on your work (run them yourself as you go)

- `-Check run_checks`
- `-Check endless -Arguments @('--endless-check','--seed=43')`
- `-Check endless -Arguments @('--endless-check','--boss-review')`
- `-Check endless -Arguments @('--endless-check','--town-check','--seed=43')`
- `-Check endless -Arguments @('--endless-check','--first-night=0','--first-night-check','--seed=43')`
- Any check `docs/testing.md` names for what you touched (the Church, plates, picker, Nest, loading).

## Done means

- Each task measured before and after, with the numbers in the handover; a task that gained nothing is reverted and said so.
- All the checks above pass; before/after images kept for anything that draws.
- A handover at `docs/work/gods/perf/lane_b_handover.md`: per task, the files changed, why, the before/after numbers and run ids; risks; what is left and how much it would gain; anything that needs Opus (with the images).
