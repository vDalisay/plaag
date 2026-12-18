# Brief: finish the last performance round (Neon alone)

Worktree `C:\Users\Home\Documents\plaag\.claude\worktrees\gods-neon8`, branch gods-neon8, from gods at da26f900. Written 18 December 2026.

You are the same performance engineer as in the earlier rounds, and you work alone; no other agent is running. Your round three was reviewed, merged and released on the Steam beta as 9925b7e8. Your quota ran out at its step 4.

## What changed since your round three

| Commit | What it did |
|---|---|
| fef09474 | Camera lunge floor, the Inquisitor lattice, and check timing |
| 1efd86b4 | Opus's drawings: Bell team straps, the siege stone resting in a new `boulder_bed` pool with no shadow, smaller pack cats |
| da26f900 | Test timing only |

**Because of 1efd86b4, the lap draw counts went down by 5. The signatures are unchanged.** The baseline is now:

| Lap | Lap 1 signature / draws | Lap 2 signature / draws |
|---|---|---|
| late (`laps_late_fixed`) | 1756053479 / 1998 | 4131856030 / 2320 |
| street (`laps_street_fixed`) | 1584323344 / 1432 | 2947112335 / 1669 |

Every run you make must match these exactly.

## The goal

Give late lap 2 its margin under the 50 % line. Keep `thread_model = 1`.

- **Opus's 3 + 3 median at the end of round three:** late lap 2 was **10.08 / 11.61 ms**; gods measured 10.23 in the same hour. The 50 % line is 10.15 / 12.2 against audit2's 20.30 / 24.43.
- **Aim for late lap 2 at 9.8 / 11.6 or better, as a 3 + 3 median.**
- **Street lap 2 must not get worse.** It was 6.87 / 8.14.

## Read first

1. Your round-three handover, `docs/work/gods/perf/neon7/handover.md`:
   - section 4 "Step 4", which is your plan for the work you did not finish;
   - section 6, where the frame goes;
   - section 8, Opus's review. The six departures listed there are now rules, below.
2. Your unbuilt step 4, kept in `docs/work/gods/perf/neon8/step4/`:
   - `street_death_queue.{h,cpp}`, `street_strikes.{h,cpp}`;
   - `step4.diff`, which is that work against 36da7aeb.

   It calls GDScript methods that were never written: `_pox_sow_native`, `_carts_death_native`, `_danse_death_native`, `_tide_death_native`, `_runner_death_native`, `_lancet_bite_native`. Either write each one, keeping every branch of the code it replaces, or drop that part.
3. `AGENTS.md`, `docs/testing.md` ("Measuring a crowded Round on Windows"), and the Godot tooling guidance and Gameplay verification policy in `docs/guidance/`.

## Rules learned in the earlier rounds

1. **Unbound native methods.** In a packed release build, a call to a native method missing from `_bind_methods` fails silently.
   - After every native change, `quick` and `endless` must pass with no SCRIPT ERROR before you measure.
2. **Keep every branch.** A path moved to native code must keep every branch of the old one:
   - every perk, upgrade and status;
   - Elites, bosses, the Church and the First Night;
   - indoor residents;
   - `died` hooks;
   - the 100 / 1000 death toll;
   - Finds;
   - anything read later in the same frame;
   - the source of a death (`colony` or `town`).

   Before you build, list the branches in your handover.
3. **Order and RNG.** Keep the order of things and the RNG draws exactly.
   - No swap-remove where order was kept.
   - One `randf()` for every `randf()` the old code drew, in the same order.
4. **Floats.** Native float maths must multiply in the same order as the GDScript it replaces, so the values agree to the last bit.
5. **No caches that are only approximately the same.** A cache must give bit-identical meshes, transforms and values. It must also survive `duplicate()` and re-entry into the tree.
6. **No skipping work that someone else reads.** Do not skip work whose result another system reads in the same or the next frame. Examples: a hidden light's energy, a `PrintBudget` slot.
7. **Drawing flags.** A flag that decides what is drawn is a picture. Change it only where the old code did.
8. **Quota.** Write `docs/work/gods/perf/neon8/handover.md` first, and update it after every measured step.

## What to try, by size

1. **Your step 4,** finished and built:
   - the native `StreetDeathQueue` death dispatch;
   - lancet bites counted natively;
   - `StreetStrikes::crush` and the swipe fast paths;
   - the `InkMotes` block-max;
   - `TownTargets` `is_walker`;
   - `ImpactRing::draw`.

   Build it in parts and measure each part. Keep only what pays and passes.
2. **`crowd`'s unmeasured ~1 ms of per-tick GDScript** (your section 6). Count it first, then move it.
3. **`proc_deferred` and `residents`:** node churn and deferred calls.
4. **`carry_us`, `effects` / `pulse_us`:** anything else your counters show.

## Never build

These are not approved:
- `thread_model = 2`, the render thread. Opus tried it on 18 December: it races Godot's font atlas, and the owner had it reverted.
- 30 Hz physics.
- `msaa_2d` off.
- Fewer plague areas per tick.
- 12 Hz movement.
- `lod_bias` or Colony LOD.
- A shorter corpse keep.
- The Mobile renderer.
- A fitted shadow distance.
- Any cadence change.

**No art:** no figure, mark, colour or pose is added or changed.

## Files

- Edit only inside this worktree.
- Do not touch `.git`, `.agents`, `bin` or `override.cfg`. `bin` is rebuilt by the build command.
- Delete nothing. List any file Opus should delete.

## Commands

Only the commands below run, typed exactly; every other command is refused. Run, check and build wait for the shared lock and retry by themselves.

| Purpose | Command |
|---|---|
| **Search** | `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon8_search.ps1` |
| **Measure** | `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon8_run.ps1 <preset>` |
| **Check** | `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon8_check.ps1 <route>` |
| **Native build** | `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon8_build.ps1` |
| **Free disk** | `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon8_clean.ps1` |

- **Search:** first write `docs/work/gods/perf/neon8/query.txt`.
  - Line 1 is `search`, `list` or `files`.
  - Line 2 is a regex, a folder or a glob.
  - Line 3 is optional: the folder to search in.
- **Measure:** run `pack` first after any change, because the laps run the newest pack.
  - Presets: `pack`, `laps_late_fixed`, `laps_street_fixed`, `laps_late`, `laps_street`, `probe_street`, `first_night`.
  - Bosses: `boss_<kind>`, where kind is net_caster, field_burner, bone_burner, rat_knotter, fumigator, mother_of_cats, gravedigger_captain or executioner.
- **Check:** the routes are `quick`, `import`, `endless`, `boss_review`, `church`, `abbey`, `wrath`, `beasts`, `town`, `night`, `pits`, `field`, `harbour` and `glutton`.
- **Native build:** builds both DLLs. Run it after any change under `native/`.
- **Free disk:** C: must stay above 10 GB. Run this whenever `FREE_GB` drops under 10.5, and after reading each set of laps.

## Method

1. **Baseline:** run `pack`. Then run three `laps_late_fixed` and three `laps_street_fixed`, alternating. Record the medians, spreads, signatures and draws in the handover at once.
2. **Each step:**
   - if it touched `native/`, build;
   - run `quick` and `endless`, with no SCRIPT ERROR;
   - run `pack`, then 3 + 3;
   - update the handover.
3. **Finish:**
   - Run every check route on the final tree, `import` first.
   - Run a final 3 + 3 on the final pack.
   - Finish the handover, with:
     - each step, giving late lap 2 and street lap 2 p95 / p99 against the baseline and against audit2;
     - the signatures from every run;
     - each check's result line;
     - for each moved function, the branch list;
     - where the frame goes now.

Leave everything uncommitted; Opus reviews, pixel-checks and commits. Do not stop to ask.
