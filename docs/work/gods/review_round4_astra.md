# Review brief: Executioner round 4, the charge (read-only)

You are reviewing uncommitted changes in the worktree `C:/Users/Home/Documents/plaag/.claude/worktrees/gods` (branch `gods`). Do not edit, commit, stash or launch Godot. Read `AGENTS.md` first. Report findings only.

Run `git diff` to see the changes. They answer this playtest feedback:

1. The Ward's three thirds are now marked one after another, in the order they are struck, not all at once. (`ward_cast.gd`: `SHOWN`, `sectors`, `lamp`, `_tell()`; the sectors are opened lazily and appended to `marks`.)
2. The charged attack (the barrage dash, `charge_lane.gd` + `barrage.gd`): while he sets after the hop back, the axe is drawn back further and grows in steps (`executioner_meshes.gd` "drag0".."drag3", the "dash" drawing; `DRAW` went from 1.65 to 2.05 s).
3. The lane is marked only once he has landed from the hop (`charge_lane.gd` `marked`, `_show()`, `step()`), and its sides are barbed, the barbs leaning forward (`vfx_areas.gd` passes seed 1.2 for zones with meta `barbed`; `shaders/vfx_area.gdshader` `lane()`).
4. He drags the axe on the run: sparks off the edge and a groove that lies 4 s (`charge_lane.gd` `Trail.follow(... iron)`, `_iron()`; `executioner_meshes.gd` `axe()` sets meta "iron"; `vfx_recipes.gd` `_sparks`, `&"groove"`). The Butcher's charge (elites.gd) uses the same Trail without an iron.
5. The slash at the end of the run now goes forward (`barrage.gd` `slash.dir = lane.direction`), from the dragged axe brought round from behind: new drawings "skid" (wind-up over `SLASH_WARN`) and "dash_rest" (sweep, lodged, then the stuck cycle), chosen in `hunt.gd` for the master's figure only; `figure.gd` lists both as blow actions.
6. The snap when he walks again after the rest: the end of "stuck" now goes yank, hoist, walk1 (`executioner_meshes.gd`), and `executioner.gd` `travel()` starts a new scored line when he is far from the last point.
7. The run now ends `PAST` (4.5 m) beyond the Lead Rat rather than at the view edge, and the hop back is at most `HOP_MOST` and leaves `AXE_ROOM` to the view edge behind (`_edge()` gained `most` and `room`).

Look for, in order:

- Ward correctness: with the sectors opened lazily, can `_whirl()` or the close loop read `sectors[k]` before it exists (null) or after it was closed and freed? Is every sector opened before its swing lands for any `left`/`delta` (a long frame skipping past `SHOWN[k]`)? Does anything else iterate `marks` expecting three entries from the start (retire, reduce-motion, cancel, the Journeyman path)? Is `lamp` valid for the whole cast?
- `Light.Patch` API use in `_tell()`: `mode`, `WARN`, `dying`, `warn()`; do these exist and mean what the code assumes?
- The lane: `prepare()` no longer marks; `mark()` adds the zone to the tree in `_show()`. Can `retire()`, `clear()`, `danger_time_left`, `nearest()`, `cross_front()` or the barrage's own checks touch the zone before it is in the tree or marked? What if the barrage is cancelled during the hop (boss beaten, lead gone, `clear_zone()`)? Does `barrage.gd` or `hunt.gd` read `zone.global_position`/telegraph state before `_show()`?
- Is `finish` still valid for `barrage.gd`'s checks (the `(finish - from).dot(direction)` test, the 6 m minimum) now that it is capped at `PAST` past the focus? Can the run now stop short of the Lead Rat?
- `_iron()`: `boss.get(&"figure")` on the Journeyman, the Wrath and anything else that steps a `charge_lane`; `figure.block.transform` while the figure is hidden or calm; meshes without the "iron" meta.
- `Trail.follow`: the groove's straight-line projection (`groove_side`), the end-of-run flush (`at.is_equal_approx(last)`), stroke pool load from `_sparks` (5 pairs per physics tick at 60 Hz, `STROKE_CAP` 480) with other effects running; `&"groove"` in `TEST_SCALE` and the layer table.
- Shader: the barb profile in `lane()` (division by `sqrt(1 + slope*slope)`, the `seed > 1.0` test against friendly prints that add 2.0 to the seed); any other `Kind.LANE` user whose seed could exceed 1.0.
- `hunt.gd` pose choice: "skid"/"dash_rest" only when `figure.drawn == "executioner"`; the Journeyman's meshes have no such drawings. Any other code that compares the pose name to "turn" or "stuck" for the Executioner (edge stroke in `executioner.gd during()`, `figure.gd` `braced`)?
- Headless safety and anything that breaks the dev playground or a normal Round.

Report each finding as: file:line, what is wrong, the concrete failure (inputs → wrong result), and a suggested fix. Say plainly if you find nothing. Keep it short.
