# Brief: the second performance round (Neon alone)

17 December 2026 · worktree `C:\Users\Home\Documents\plaag\.claude\worktrees\gods-neon6` (branch gods-neon6, from gods at cc9c69ae). That commit is your first round, reviewed by Opus and live on the Steam beta as 0.1.0.1394.

You are the same single performance engineer as in round one, working alone. No other lane is running.

## The goal

Reach late lap 2 at **10.15 / 12.2 ms** p95 / p99 or better with `thread_model = 1`. That is 50 % below audit2's 20.30 / 24.43.

Opus measured cc9c69ae, as medians of three fixed laps:

| Lap | p95 | p99 |
|---|---:|---:|
| Late lap 1 | 12.12 | 14.81 |
| Late lap 2 | 13.23 | 15.32 |
| Street lap 1 | 8.11 | 9.75 |
| Street lap 2 | 8.32 | 9.57 |

The signatures are Late `1756053479 / 4131856030` and Street `1584323344 / 2947112335`. **Every change in this round must keep these four signatures exactly.** Nothing here needs the owner's approval, and nothing may change a rule or a pixel.

## Read first

- `docs/work/gods/perf/neon5/handover.md`. Your own section 7 found where late lap 2 now goes. Section 9 is Opus's review, with two fixes to note.
- `docs/work/gods/perf/audit3/opus.md`, items 1 and 2 (the hit path and the deaths).
- `AGENTS.md`, `docs/testing.md` ("Measuring a crowded Round on Windows"), and the Godot tooling guidance and Gameplay verification policy in `docs/guidance/`.

## The work, in order

Measure each step as below. Keep what pays; take out what doesn't.

1. **One native death queue per tick.** About 24 townsfolk die in a single late tick. Each one runs `bodies.lay`, `gnaws.gnaw`, `Vfx._bite`, the RoundDirector signal and the payout separately in GDScript. That costs `death_us` of about 2.0 ms at p99: `fall` 1.0, `rest` 0.65, `payout` 0.52, `retire` 0.15.
   - Queue the per-death body stamp, corpse placement and payout natively.
   - Flush them once per tick, in the same order and with the same results as now.
2. **Hit application in native code.** `carry_us` is about 2.0–2.2 ms at p99 (about 40 hits) and `pulse_us` about 1.0–1.1 ms (about 230 hits). The spatial query is already native; the per-hit status and damage application still crosses into GDScript.
   - Apply them natively.
   - Keep the order of every hit and every meter write.
3. **`arms_body` `strike_us`,** about 1.3–1.4 ms at p99 in `_process`. These are weapon strikes killing targets. Use the same native route as steps 1 and 2 where it fits.
4. If time remains, the rest of section 7's list, by size.

## Rules

- **Not approved, never build:**
  - `thread_model = 2` (the render thread);
  - 30 Hz physics;
  - `msaa_2d` off;
  - fewer plague areas per tick;
  - 12 Hz movement;
  - `lod_bias` or Colony LOD;
  - a shorter corpse keep;
  - the Mobile renderer;
  - a fitted shadow distance;
  - any cadence change.
- **No art.** No figure, mark, colour or pose is added or changed.
- **Files:**
  - Edit files only inside this worktree. Do not touch `.git`, `.agents`, `bin` or `override.cfg`; `bin` is rebuilt by the build command.
  - Delete nothing. List any file Opus should delete in the handover.

## Commands

Only these run, typed exactly. Every other command is refused. Run, check and build wait for the shared lock and retry by themselves.

| Purpose | Command |
|---|---|
| **Search** | `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon6_search.ps1` |
| **Measure** | `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon6_run.ps1 <preset>` |
| **Check** | `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon6_check.ps1 <route>` |
| **Native build** | `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon6_build.ps1` |
| **Free disk** | `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon6_clean.ps1` |

- **Search:** first write `docs/work/gods/perf/neon6/query.txt`.
  - Line 1 is `search`, `list` or `files`.
  - Line 2 is a regex, a folder or a glob.
  - Line 3 is optional: the folder to search in.
- **Measure:** run `pack` first after any change, because the laps run the newest pack. The presets are the same as in round one: `pack`, `laps_late_fixed`, `laps_street_fixed`, `laps_late`, `laps_street`, `probe_street`, `first_night`, and `boss_<kind>` for net_caster, field_burner, bone_burner, rat_knotter, fumigator, mother_of_cats, gravedigger_captain and executioner.
- **Check:** the routes are `quick`, `import`, `endless`, `boss_review`, `church`, `abbey`, `wrath`, `beasts`, `town`, `night`, `pits`, `field`, `harbour` and `glutton`.
- **Native build:** run it after any change under `native/`.
- **Free disk:** C: must stay above 10 GB. Run this whenever `FREE_GB` drops under 10.5, and after reading each set of laps.

## Method

1. **Baseline:** `pack`, then three `laps_late_fixed` and three `laps_street_fixed`, alternating. Quote medians with their spread.
2. **Each step:** after each step, `pack` and the same 3 + 3. The signatures must equal the baseline's in every run.
3. **Finish:**
   - Run every check route on the final tree.
   - Then run a final 3 + 3 on the final pack.

## Handover

Write `docs/work/gods/perf/neon6/handover.md` with:

- every step, with late lap 2 and street lap 2 p95 / p99 against your baseline and against audit2;
- the signatures in every run;
- each check's result line;
- where the frame goes now;
- what is left.

Leave everything uncommitted; Opus reviews, pixel-checks and commits. Do not stop to ask.

## Resume (Opus, 17 December 01:45)

Your first run in this round stopped when your quota ran out, partway through step 1.

**Do not rerun the baseline.** Use what you recorded: late lap 2 at 13.45 / 15.85 ms (lap 1 12.24 / 14.67) and street lap 2 at 8.48 / 9.86. All four signatures were exact in every run.

Your unfinished step-1 edits are still in the tree, uncommitted and not yet built. They change `native/src/` in these files:

- `blight_field.{h,cpp}`
- `ink_motes.{h,cpp}`
- `street_body.{h,cpp}`
- `street_heap.{h,cpp}`
- `street_stains.{h,cpp}`
- `street_walk.h`
- `town_targets.{h,cpp}`

Read them first (`git diff` is not available, so read the files). Then finish step 1, build, and carry on with the brief as written.
## Resume 2 (Opus, 17 December 06:20)

Your second run stopped at 06:06 when your quota ran out again. You were partway through Step 4c's 3 + 3. Your context is gone, so here is your record, from your own log and the run folders still in `builds/test-runs`.

### What you reported

| Step | What it did |
|---|---|
| 1 | The native `StreetDeathQueue`, native `StreetBand` / `StreetMeal`, deferred `StreetHeap` pixel and `StreetStains` transform flushes, `BlightField::drop_kill`, `InkMotes::emit_bite`, `TownTargets::tick_areas_native`. You fixed the signature drift (`effects_clock`, the `chain` sync order, `director_elapsed`) and the missing `sync_death_queue()` in `street_arms.gd` `on_death`. |
| 2 | Native Miasma (carry / pulse). |
| 3 | Cordon native death and `StreetArms` batching. The temporary `strike_us` / `crowd` microsecond diagnostics were taken out in a clean build: **check that none are left.** |
| 4a | `Crowd._look` / `count_pressed` and `Colony._refresh_surge_targets` made native; per-tick allocations removed in Colony, PreyFigures, Volleys and WideStreet; dead indoor or dissolving residents stop `_physics_process`; the `PreyWalker::pack` `_used_keys` fix. |
| 4b | The target cleared. |
| 4c | In progress: native full-perk `try_handle_bitten`, batched `StreetStrikes` tick / overlay cache, `AreaSheet::surge_hit` short-circuit. |

### Measured

Late lap 2 is p95 / p99; Street lap 2 likewise.

| Step | Late lap 2 | Street lap 2 | Runs |
|---|---|---|---|
| Baseline | median 13.45 / 15.85 (lap 1 12.24 / 14.67) | 8.48 / 9.86 | 3 + 3 |
| Step 1 | 11.27 / 13.28 (lap 1 10.39 / 12.27) | 7.61 / 8.82 (lap 1 7.61 / 9.36) | late #1 and street #1 recorded |
| Step 4a | 10.07 / 12.03 (lap 1 9.92 / 11.82) | 7.22 / 8.32 and 7.29 / 9.01 | late #1; street #1 and #2 |
| Step 4b | 10.10 / 11.80, 10.14 / 11.74, 10.22 / 11.90, **median 10.14 / 11.80** | 7.05 / 8.13, 7.25 / 8.31, 7.28 / 8.70, **median 7.25 / 8.31** | 3 + 3 (runs `a5ab1581` … `5799f2d0`) |
| Step 4c | 10.19 / 11.70 (`bdcdef5a`), 10.04 / 11.67 (`b73cb6d2`) | 7.13 / 7.99 (`73fa6ed0`), 6.95 / 7.96 (`5e95e39c`) | 2 + 2 |

- **Not recorded:** your Step 2 and Step 3 numbers, and the other Step 1 and 4a runs. Leave them blank in the handover and say so; do not rerun old steps.
- **Signatures and draws:** every run listed here kept them exact (2003 / 2325 late, 1437 / 1674 street).

### What is left, in this order

1. **Write `docs/work/gods/perf/neon6/handover.md` now,** from this record. Update it after each step below, so a third quota stop loses nothing.
2. **Finish Step 4c:** run one more `laps_late_fixed` and one more `laps_street_fixed`. Keep 4c if its medians are no worse than 4b's.
3. **Clean up:**
   - Make sure no temporary timing or diagnostic code is left in any file, native or GDScript.
   - Make sure no file outside `native/`, `scripts/` and `docs/work/gods/perf/neon6/` is changed, apart from the two DLLs the build wrote.
4. **Checks:** run every check route on the final tree. `import` comes first; it has to pass after a native change.
5. **Final 3 + 3** on the final pack.
6. **Finish the handover.** Stop after that; take on no new optimisation.
### Fix first: the debug build breaks (found by Opus, 06:40)

Opus ran the late census in the editor, which uses the debug DLL. It failed with:

`SCRIPT ERROR: Invalid call. Nonexistent function 'can_rest_native' in base 'StreetDeathQueue'`

repeated on every death. The late signatures came out `2357857794 / 2363298709`, and the draws were 2002 / 2102.

- **The cause:** `scripts/modes/endless/crowd.gd:2113` calls `death_queue.can_rest_native()`. That method is a C++ inline in `street_death_queue.h:256` and is never bound in `_bind_methods`.
- **In the editor** (debug), the call throws and `_rest` returns early, so no body is laid.
- **In the packed release build,** GDScript does not check call errors. The call returns null and `_rest` silently takes the old GDScript branch. That is why your packed laps kept the signatures: **4c's numbers were measured with the old `_rest` path.**
- **The lesson:** the packed laps cannot catch an unbound native method. Only the editor check routes can.

Fix it in one of two ways:

- **(a)** Bind `can_rest_native` (or a public equivalent). Then the native rest path really runs, so measure it and check the signatures again.
- **(b)** Remove the call and keep the GDScript branch.

Pick whichever keeps the signatures exact. Then look for any other GDScript call to a native method that is not bound: compare each `death_queue.` / native call against the `bind_method` lists. After that, `quick` and `endless` must pass with no SCRIPT ERROR before the final laps.
### Fix next: behaviour the laps don't cover (Opus review, 06:30)

An independent read of your diff against HEAD found these. Fix 1–4 before the checks, keeping the four signatures exact. For each item under 5, change it back or show in the handover that play is unchanged. Note each fix in the handover.

1. **Plate shed fires on people whose plate is off.**
   - **Where:** the new `crowd.gd` `_shed_plate` gates on `p.plated`. The old code gated on `Armour.shed`, which checks `infection.has_meta("plated")`.
   - **Who is hit:** `elite_roster.gd:146-148` (`promote` → `wear`) and `scripts/modes/endless/first_night/gatewarden.gd:622` remove only the meta and leave `p.plated == true`.
   - **What players see:** an Elite promoted from the Watch, and the First Night guard, now shatter iron, play the club burst, turn "unplated" and take ×5/3 infection at 50.
   - **Fix:** gate on the meta as before, or clear `p.plated` at both sites.
2. **The First Night guard no longer dies into a litter.**
   - **Why:** `street_death_queue.cpp` `try_handle_death` (about 464-472) and `street_strikes.cpp:190` take every colony death of a watched crowd person natively and never emit `died`.
   - **What players see:** `gatewarden.gd` `_hook` (632-634) connects `inf.died` to `_litter` (one shot), so the lesson guard dies with no pups and no litter.
   - **Fix:** send any person with extra `died` connections (or a flag) down the GDScript path.
3. **The 100th or 1000th death toll can be missed.**
   - **Why:** native `known_dead` is bumped per native death and resynced only in `update_frame_state` or `sync_counters`. A GDScript-path death earlier in the same frame (`round_director._on_died`: `dead_count += 1; _toll_marks()`) leaves native one behind. Native then calls `_toll_marks` at 100 or 1000 while `dead_count` is already 101 or 1001, and the crown or rope is never earned.
   - **Fix:** have `_on_died` update the queue's count, or make the toll a `>=` with a one-shot latch.
4. **Finds spacing reads stale positions while Gather pulls Finds.**
   - **Why:** `finds.gd` moves `f.pos` every frame, but `sync_death_queue()` runs only on drop, clear, street or take. Native `finds_near` therefore spaces against old spots, which also shifts the Finds dice.
   - **Fix:** sync while any Find is moving, or read live positions.
5. **Small differences: fix where a player could see them.**
   - `drowned_god.gd` `_wading` strides `crowd.people` by 3. With `set_defer_retires(true)`, dead entries stay in the array, so the sampled subset changes.
   - The Sickness carts flag (`street_arms` `_last_carts_active`) is cached per frame, so a new cart's load can be missed for a frame.
   - `titan.gd` `_rat_wheel` takes the hub count, orbit and size before the loop. A kill that evolves the stage mid-loop draws the old layout for a frame.
   - `select_surge_targets` uses `std::stable_sort` where Godot's `sort_custom` is unstable; the two differ only on exact distance ties.
   - `apply_bites` adds `bites_landed` after the loop instead of per bite.
   - `crowd.gd` `_draw_standards`: the early break can hand on a Standard a frame late.
6. **Latent, mention in the handover only:** `cut_figures.gd` (about 90-165). A key placed outside a begin/finish window while its count is 0 is never reset or shown. No current caller does this.
### Order for this run

1. Write the handover draft.
2. Fix the `can_rest_native` debug break.
3. Fix review items 1–4, and settle each item under 5.
4. Run 3 + 3 fixed laps on the fixed tree. The signatures must be exact; these replace 4c's partial numbers.
5. Clean up.
6. Run every check route, `import` first, with no SCRIPT ERROR.
7. Run the final 3 + 3.
8. Finish the handover.

If the fixes cost the margin and late lap 2 goes above 10.15 / 12.2, say so plainly. Do not trade a rule away to win it back.