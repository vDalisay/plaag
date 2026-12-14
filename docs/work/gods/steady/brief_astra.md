# Lane "Steady": the bosses stop twitching (Plaag Endless)

You build behaviour on Plaag, a Godot 4.6.3 game whose one mode is Endless. Opus orchestrates, draws all art and reviews your work. **You draw nothing**: no new meshes, poses, marks or colours (`AGENTS.md`, "Only Opus draws").

Work only inside this worktree: `C:\Users\Home\Documents\plaag\.claude\worktrees\gods-steady` (branch `gods-steady`). Do not touch any other checkout or worktree; above all not `C:\Users\Home\.codex\worktrees\plaag-clarity`, the main checkout `C:\Users\Home\Documents\plaag`, or `gods` (Opus works there at the same time).

**Do not commit.** Leave your work uncommitted. Opus reviews the diff and commits it.

## The user's request (their words)

> Im also notificing that the bosses seem so struggle with focussing on an enemy and then jiggle a lot. Have their behavior be less jiggling and twitching.

## Read first

1. `AGENTS.md`, `scripts/AGENTS.md`, `tests/AGENTS.md`.
2. `docs/guidance/godot-tooling.md`, `docs/guidance/gameplay-verification.md`, then `docs/testing.md`.
3. The bosses:
   - `scripts/modes/endless/bosses/hunt.gd`: the shared hunt loop. Look at `_physics_process`, `approach()`, `aim()`, `travel()`, the walk branch with `defence.knot`, and `_apart()`.
   - `scripts/modes/endless/defence.gd`: when the Lead Rat is out of reach, the boss turns on the densest knot of rats (feedback_beta B3).
   - `scripts/game/exterminator.gd`: `walk()`, `_slide_dir()`, `face()`, `_apart()`. Shared by every townsman, not only the bosses.
   - `scripts/modes/endless/bosses/figure.gd`, `pose()`: how `heading` becomes the drawing's yaw (`_yaw`, `_side`, `TURNED`, `FAR`) and which walk drawing shows (`stride`).
   - The hunters that extend `hunt.gd` (`executioner.gd`, `catcher.gd`, `doctor.gd`, `piper.gd` and the rest in `scripts/modes/endless/bosses/`).

## What Opus suspects (confirm or refute each by measuring)

1. **The knot hops.** `Defence.step` re-picks the densest cell every 0.15 s with no memory. Two knots of nearly equal count on either side of him trade places, and he turns from one to the other.
2. **Stop and go at the knot.** The walk branch approaches the knot while farther than 1.4 m and stands still inside it, with no gap between the two. A knot that drifts a few centimetres flips him between walking and standing each frame. The walk drawing (`stride = velocity / 3`) flickers with it.
3. **Heading snaps.** `approach()` sets `heading` straight to the target every physics frame. `executioner.gd`'s `travel()` walks onto the Lead Rat with no stopping distance, so the heading swings round as the rat passes through or around him.
4. **Wall sliding.** `walk()`'s `_slide_dir()` near a wall or corner may alternate sides from frame to frame.
5. **The figure's turn.** `figure.gd` turns `_yaw` up to 0.62 rad per drawing towards the heading. `_side` may flip when the heading passes behind him.
6. **Two hunters pushing.** `_apart()` shoves hunters apart in the walk. Two bosses at once may shove each other back and forth.

There may be other causes. Find them.

## What to make

The bosses commit to a target and move like heavy men. In detail:

- **Hold a target.** A knot or the Lead Rat stays the target until another is clearly better:
  - a knot at least half again as dense;
  - the old knot is gone;
  - the Lead Rat comes back in reach.

  Ease the target's position rather than snapping it.
- **Arrive and stay.** Stop within one distance and walk again only beyond a larger one: a gap of about a metre.
- **Turn at a rate.** While walking, the heading turns at most about 3-4 rad/s.
  - `aim()` at the start of an attack still locks at once. The telegraph and the blow must point where they always did.
  - The Executioner's `travel()` gets a stopping distance near the Lead Rat.
- **No flicker of drawings.** A boss does not change between a walk and a stand drawing, or flip his facing side, more often than about twice a second, unless an attack starts.
- Keep it to the bosses and their Journeymen. Change `exterminator.gd` only where a fix to it is plainly right for every townsman too, and say so in the handover.

Do not change:

- attack timings, damage, reach, telegraphs, warnings, or barrage choice;
- what the swarm and the Lead Rat feel;
- the art;
- the drawing choice in `*_meshes.gd`.

### Files Opus is changing at the same time

- `executioner.gd`, `executioner_meshes.gd`, `charge_lane.gd`, `barrage.gd`;
- in `figure.gd`, the drawing choice and the hurt squash;
- in `hunt.gd`, the `enter("barrage_rest", ...)` line.

If you must change one of these, change as few lines as you can and list them in the handover.

## Measure before and after

Write a small headless probe (a flag on the existing endless probe route, like the other `--...` probes in `scripts/modes/endless/`). For each Town boss, and a pair of them at once, staged against a swarm:

- **Counts:**
  - heading reversals (more than 90 degrees within 0.5 s) per minute outside attacks;
  - walk/stand toggles per minute;
  - facing-side flips per minute.
- **Raids to stage:**
  - `--raid=<boss>:typical:120` with `--raid-endurance` (see `scripts/modes/endless/bosses/raid_probe.gd`);
  - the Lead Rat kept out of reach, so the knot rule runs.

Report the before and after numbers in a table.

## Checks

| Check | How | Must show |
|---|---|---|
| Quick suite | `pwsh -NoProfile -Command "./tests/run_tests.ps1 -TimeoutSeconds 300 -LockWaitSeconds 600"` | PASS |
| Endless | `-Check endless -Arguments @('--endless-check','--seed=43')` | 357/357 |
| Boss review | `-Check endless -Arguments @('--endless-check','--seed=43','--boss-review')` | 28/28 |
| Your probe | headless | the before and after table |

How to run them:

- The runner needs PowerShell 7, with `-LockWaitSeconds 600` at most.
- Run one Godot job at a time; Opus's runs share the lock.
- Never pass `-Visible`; never open a foreground or exclusive-fullscreen window.
- Use no godot-mcp tool that launches the game or the editor.

## Handover

Write `docs/handoffs/steady-astra.md`. It needs:

- each cause you found, with its measured share;
- what changed, by file, and why;
- the before and after table;
- the check results with run ids;
- anything left undone.
