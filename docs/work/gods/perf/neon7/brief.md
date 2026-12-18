# Brief: the last performance round (Neon alone)

17 December 2026 · worktree `C:\Users\Home\Documents\plaag\.claude\worktrees\gods-neon7` (branch gods-neon7, from gods at 36da7aeb)

You are the same single performance engineer as in rounds one and two, working alone. No other agent is running. Your round two (3f7b1759) is reviewed, merged and live on the Steam beta.

Two commits came after it:
- **871a880a:** test timing only.
- **36da7aeb:** Opus's drawings for Cerberus, the Bear, the Bell and the siege crater.

## The goal

Give late lap 2 a safe margin under the 50 % line, with `thread_model = 1`.

On 3f7b1759, Opus's 3 + 3 median for late lap 2 was **10.17 / 11.98 ms**, 0.02 ms over the p95 line of 10.15. Yours was 10.12. The audit's figure was 20.30 / 24.43.

**Aim for late lap 2 at 9.8 / 11.6 or better,** so that anyone's median clears 10.15 / 12.2. Street lap 2 must not get worse.

## Read first

- Your round-two handover, `docs/work/gods/perf/neon6/handover.md`. Read especially section 6, "Where the frame goes now", and Opus's review in section 8.
- `AGENTS.md`, `docs/testing.md` ("Measuring a crowded Round on Windows"), and the Godot tooling guidance and Gameplay verification policy in `docs/guidance/`.

## Lessons from round two: these are rules now

1. **Unbound native methods.** A GDScript call to a native method that is not bound in `_bind_methods` fails silently in a packed release build: the call returns null and the script goes on. In the editor it throws.
   - The packed laps cannot catch this.
   - After every native change, `quick` and `endless` must pass with no SCRIPT ERROR before you measure.
2. **The laps cover one build, one seed and one street.** Any path you move into native code must keep every branch of the old one:
   - every perk, upgrade and status;
   - Elites, bosses, the Church and the First Night;
   - indoor residents;
   - anyone with their own `died` hook;
   - the 100 / 1000 death toll;
   - Finds;
   - anything read later in the same frame.

   Before you build, list the old function's branches in your handover and say how each is kept.
3. **Pixels and the drawing flag.** A flag that decides what is drawn (such as `plated`) is a picture. Change it only where the old code did.
4. **Quota.** Your quota has run out mid-round twice. Write `docs/work/gods/perf/neon7/handover.md` early, and update it after every measured step, so nothing is lost.

## What to try, by size

These are taken from your section 6. Measure each step and keep only what pays.

1. `crowd`: 1.4–1.8 ms at p99. Of that, only about 0.45 ms is `act`, `walk`, `volleys` and `draw`. Find and move the remaining per-tick GDScript work.
2. `arms_body` `strike_us`: 0.6–0.9 ms. Also the StreetArms sweep and the titan step, on dense Rat Wheel frames.
3. `proc_deferred` (0.6–0.8 ms) and `residents` (0.3 ms): cut node churn and deferred calls.
4. `carry_us` (0.6–0.9 ms at p99) and `effects` / `pulse_us`.
5. Anything else your counters show.

## Rules

- **Not approved, never build:**
  - `thread_model = 2` (the render thread; the owner has not answered);
  - 30 Hz physics;
  - `msaa_2d` off;
  - fewer plague areas per tick;
  - 12 Hz movement;
  - `lod_bias` or Colony LOD;
  - a shorter corpse keep;
  - the Mobile renderer;
  - a fitted shadow distance;
  - any cadence change.
- **Signatures and draws:** your baseline records the late and street signatures and draw counts at 36da7aeb. Every later run must equal them exactly.
- **No art.** No figure, mark, colour or pose is added or changed.
- **Files:**
  - Edit only inside this worktree. Do not touch `.git`, `.agents`, `bin` or `override.cfg`; `bin` is rebuilt by the build command.
  - Delete nothing. List any file Opus should delete.

## Commands

Only these run, typed exactly. Every other command is refused. Run, check and build wait for the shared lock and retry by themselves.

| Purpose | Command |
|---|---|
| **Search** | `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon7_search.ps1` |
| **Measure** | `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon7_run.ps1 <preset>` |
| **Check** | `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon7_check.ps1 <route>` |
| **Native build** | `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon7_build.ps1` |
| **Free disk** | `pwsh -NoProfile -File C:/Users/Home/AppData/Local/Temp/claude/s/441356720603/scratchpad/neon7_clean.ps1` |

- **Search:** first write `docs/work/gods/perf/neon7/query.txt`.
  - Line 1 is `search`, `list` or `files`.
  - Line 2 is a regex, a folder or a glob.
  - Line 3 is optional: the folder to search in.
- **Measure:** run `pack` first after any change, because the laps run the newest pack. The presets are `pack`, `laps_late_fixed`, `laps_street_fixed`, `laps_late`, `laps_street`, `probe_street`, `first_night`, and `boss_<kind>` for net_caster, field_burner, bone_burner, rat_knotter, fumigator, mother_of_cats, gravedigger_captain and executioner.
- **Check:** the routes are `quick`, `import`, `endless`, `boss_review`, `church`, `abbey`, `wrath`, `beasts`, `town`, `night`, `pits`, `field`, `harbour` and `glutton`.
- **Native build:** builds both DLLs. Run it after any change under `native/`.
- **Free disk:** C: must stay above 10 GB. Run this whenever `FREE_GB` drops under 10.5, and after reading each set of laps.

## Method

1. **Baseline:** `pack`, then three `laps_late_fixed` and three `laps_street_fixed`, alternating. Record the medians, spreads, signatures and draws in the handover at once.
2. **Each step:**
   - build if it touched `native/`;
   - run `quick` and `endless` with no SCRIPT ERROR;
   - `pack`, then 3 + 3;
   - update the handover.
3. **Finish:**
   - Run every check route on the final tree, `import` first.
   - Run a final 3 + 3 on the final pack.
   - Finish the handover. It must have:
     - each step, with late lap 2 and street lap 2 p95 / p99 against the baseline and against audit2;
     - the signatures in every run;
     - each check's result line;
     - for each moved function, the branch list;
     - where the frame goes now.

Leave everything uncommitted; Opus reviews, pixel-checks and commits. Do not stop to ask.
