# Review brief: Executioner round 3 (read-only)

You are reviewing uncommitted changes in the worktree `C:/Users/Home/Documents/plaag/.claude/worktrees/gods` (branch `gods`). Do not edit, commit, stash or launch Godot. Read `AGENTS.md` first. Report findings only.

Run `git diff` to see the changes. They answer this playtest feedback:

1. In the first hits of his execution, the axe was stuck in the ground the wrong way round; the big sharp side must be down. (`executioner_meshes.gd` `_arms` edge choice for lodged/split poses, `axe()` stone placement, the "stuck" drawing.)
2. Dust particles smaller and grittier: sand and small stones thrown about. (`scripts/vfx/vfx_meshes.gd` `grit()`, `vfx.gd` Grit pool, `vfx_recipes.gd` `_ge`, `_grit`, `_settle`, and their use in `_dust_ring`, `_run_dust`, `_giant_land`, `_great_crater`.)
3. His Ward (the Axe AoE) no longer does a two-pose dance: he turns his back to the gap, hoists, plants and coils the axe through the 2.5 s tell, then makes three huge swings, each through a third of the circle, leaving the gap untouched. (`executioner_meshes.gd` "ready0/1/2", "ward" and "whirl" drawings, WHIRL_SWING/WHIRL_CUT; `ward_cast.gd` `whirls`, `THIRD`, three Light sectors, `_whirl()`; `executioner.gd` `pose_action()`.) Journeymen keep the old flying-axe Ward.
4. More spectacular Ward effects: each sector's light burns as its swing lands, then chars; a `ward_swing` effect (cleave print, grit, stones, settling dust) per swing; shakes and a jolt; the last swing bites the stone (`axe_scar`). (`vfx_recipes.gd` `_ward_swing`.)
5. Dev tool changes in `gallery.gd` (`--gallery-quarters`, `--gallery-gap`) and the `vfx_film.gd` marks scene.

Look for, in order:

- Correctness: the Ward's damage. `_whirl()` returns the slice index fed to the existing `sweep_from`/`sweep_to`/`_strike()` logic. Check every part of the circle outside the gap is struck exactly once, at the moment its swing cuts, and nothing inside the gap (±0.56 rad around `axis`) is struck. Check the slice index never goes backwards and that the strike's end (`left <= -duration`) is reached after the third swing has finished striking.
- `marks` indexing: three sectors for the Executioner, one for Journeymen. Anything that assumes `marks[0]` is the whole cone for kind "executioner"? `close()` on a patch already dying or gone?
- `pose_action()` reading `raid.cast.left`: can `raid` or `raid.cast` be null or a different kind there? Does the figure's `since` reset correctly when "ward" turns to "whirl"?
- The lodged edge rule in `_arms`: any pose with `lodged` or `split` where the new edge choice puts the blade up or sideways, for any of the four quarters?
- Particles: the grit pool's cap and cost; `_grit` with `_n()` counts; floor handling; colours passing the page's tone gate (lines near black or near cream).
- Headless safety: every Vfx/Impact call guarded or harmless when headless.
- Anything that breaks the dev playground (`--playground=...`, `scripts/modes/endless/playground.gd`) or a normal Round.

Report each finding as: file:line, what is wrong, the concrete failure (inputs → wrong result), and a suggested fix. Say plainly if you find nothing. Keep it short.
