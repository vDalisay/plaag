# Review brief: Executioner round 5, the giant Ward axe and the one-motion dash (read-only)

You are reviewing uncommitted changes in the worktree `C:/Users/Home/Documents/plaag/.claude/worktrees/gods` (branch `gods`). Do not edit, commit, stash or launch Godot. Read `AGENTS.md` first. Report findings only.

Run `git diff` to see the changes. They answer this playtest feedback (2026-12-15):

1. "For the first triple charge attack, make the axe grow way way bigger like almost comically overblown." The Ward (`ward_cast.gd`, kind "executioner"): its three swings now use giant drawings. `executioner_meshes.gd`: new POSES "wgather", "whold", "wunwind", "wsweep", "wpast", "whit", "wstuck" are `{"giant": [base pose, blow, long]}`; `cut()` swaps in the base pose and merges `blow` and `long`; `axe()` gained `long` (the haft drawn out); the sweep's streak is scaled out to the giant head; the "whirl" drawing uses the giant names; the tell's "ready0..2" grow in steps. The swing's printed cut (`&"ward_swing"`) now runs 17 m (the danger still reaches `REACH` 28 m).
2. "The dash attack into a slash should be 1 continuous attack and motion. Not 2 separate ones." `barrage.gd`: `SLASH_WARN` is gone; the slash wave is shown at `Charge.HOP_TO` (with the lane, once he lands) and lands `SLASH_LAG` (0.08 s) after the run stops; `step()` no longer returns while the lane runs, so waves are shown and ticked during the lane. `hunt.gd`: the Executioner's pose is "dash" for the whole barrage. `executioner_meshes.gd` "dash" drawing: the last drawings of the run are skid, wind0, wind1, then "dash_rest" sweeps. The old "skid" action and the "rush" pose are gone (`figure.gd` blow list). `charge_lane.gd` `Trail.follow`: the sparks and groove stop for good once the iron is lifted (`groove_done`). `tests/boss_review.gd`: the two dash checks now test the new design.

Look for, in order:

- `cut()` with a giant: does every path (AIMED quarters `"pose@q"`, the quarter special cases keyed on `name`, `eye`, the Foundry's pose and quarter lists, the gallery's `--gallery-poses` prefixes, reduce-motion drawings) handle a POSES entry that holds only `"giant"`? Does anything else read `POSES[name]` fields directly (e.g. `.bend`, `.grip`, `.blow`) and crash or misbehave on a giant entry? Check `executioner.gd`, `foundry.gd`, `figure.gd`, any anchor or hand lookup, and the Journeyman's file if it shares POSES.
- `axe(... long)`: the "iron" meta and `head` use `long`; anything else that assumes the head sits at `grip + axis * 2.55 * sqrt(blow)`?
- Barrage timing: with waves ticking during the lane, can the slash's zone be shown, struck or cleared while the lane is still live in a way that double-hits the Lead Rat (the shared `hit` flag), strikes before the run ends, or leaves a zone behind if the barrage is cancelled (`clear()`, boss beaten, lead lost, Hourglass) during the hop or the run? Does `_show()` setting `boss.heading = wave.dir` during the hop or run fight the lane? Is `length` (now `DRAW + RUN + SLASH_LAG`) still right for `hunt.gd`'s `duration`, `barrage_rest`, and the master's "dash_rest" timing?
- The other users of `barrage.gd` and `charge_lane.gd` (`wrath.gd`, `elites.gd` Butcher charge, the Executioner Journeyman): did removing the early `return` in `step()` or `groove_done` change them?
- `hunt.gd`: the Executioner's barrage phase is now `elapsed / duration`; is the Journeyman's "dash" drawing (`executioner_journeyman_meshes.gd`) still sensible over the whole barrage, and does anything still expect a "skid" or "arc" pose during the barrage?
- `figure.gd`: "skid" removed from the blow list; anything that still enters or compares "skid"?
- `Trail.follow` `groove_done`: can it end the groove early (a stale mesh with no "iron" mid-run, the drawing not yet cut), and is that harmless?
- Headless safety and anything that breaks the dev playground or a normal Round.

Report each finding as: file:line, what is wrong, the concrete failure (inputs → wrong result), and a suggested fix. Say plainly if you find nothing. Keep it short.
