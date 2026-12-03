# BASE lane handover (notes 1, 2, 3, 4, 6, 7, 8, 9, 12)

## Done and looked at in frames
- View: `scripts/game/follow_camera.gd` (`swarm_view`, `_swarm_height`, `_ease_steady`). Measured 13.0 / 17.1 / 24.9 / 32.1 / 45.0 at 2 / 10 / 100 / 300 / 1000 rats. Reads `girth` from the Lead Rat if it exists.
- Gorge: `lead_rat.gd` `_snatch`, `colony.gd` `on_lead_snatched`. Moving gorge 0.20 (no zoom, no vignette), standing 0.96.
- Lead Rat: `scripts/modes/endless/lead_figure.gd`, `shaders/ink/lead_mask.gdshader`, `lead_outline.gdshader`. Crown drawn in `chain_marks.gd` `_draw_crown`.
- Rat King wheel: `giants.gd` `_king`, `_draw_king`, `wheel()`, `hub()`; rim `rat_meshes.gd` `KING_RIM`.
- Animals, cat, hit feedback: `prey.gd` (`_guard`, `_chick`, `_cat`, `_bitten`, `_fall`, `bars`), `prey_figures.gd`, `cat.gd` hands itself to `prey.adopt`, bars in `world_overlay.gd`.
- Chain and Death Toll: `chain_marks.gd`; seen at 1080p, 720p and 2.39:1.
- Trees: `tree_meshes.gd` (`TRUNK`, `_calm_lobe`, `_blob`), `kit_builder.gd` trunk-only collider; Endless only.

## Not verified
- Last edits have no rendered frames: `follow_camera.least_view` set by `giants.gd` `_king` (view floor of `wheel() * VIEW`, about 28, so a Rat King never fills the picture); the wider hen puff in `prey.gd` `_draw`; `RED_FAR` 3.6 was seen only in the 2.39:1 run; `results_panel.gd` `dead_label`.
- Performance. One late run measured 53 fps, p95 32 ms, but it is not the target case: 5 exterminators at once, 382 Crowd, a dead Colony, a 17-unit view and `--preview-build=frenzy`, vsync off. No base-commit comparison was made, so it is unknown whether this lane costs anything. No measurement exists at 45 units with a full late Crowd.
- Real 3440x1440 (the window is clamped to the screen; only the aspect was seen).
- Rendered probe runs end with "1 resources still in use at exit". Headless `--endless-check` does not. Not traced: could be film quitting or `lead_figure.gd`. It makes the runner report FAIL on rendered runs.
- Reduced motion paths were written, not watched. No sounds exist, so the squeal is drawn.

## Next steps
1. Perf: `film_base.gd.txt` here holds `_perf` / `_measure` (1000 rats, exterminators removed; full, old view, and without prey and figure). Copy to `builds/film_base.gd`, run with `--vfx-scenes=perf --vfx-script=res://builds/film_base.gd --start-at=1200`, then compare against 2454247.
2. Trace the leak with a short rendered probe without a film and `--verbose`; then with `lead_figure.gd` `attach` skipped.
3. Film a Rat King over a small Colony at `least_view`; `KING_RIM` 0.15 was heavy at 17 units.
4. Prey warnings use `DangerZone` with `vfx_areas` RED: the INK lane's verdigris must reach them through `prey.gd` `_telegraph`.
5. `crowd_paths.gd` `REACH` 46 is inside the half width at 45 units on ultrawide (about 54): people past it path by fallback. Not changed (other lane).
6. Two or more animals plus a person's kick still stack rings on the Lead Rat (`_strikes.size() < 2` guards, kick separate).

## Hooks in other lanes' files
`round.gd`: `swarm_view`, `figure`, `info.dead_label`. `rat_meshes.gd`: `KING_RIM`, knot pool 4. `vfx.gd`: `--vfx-script`. `results_panel.gd`: `dead_label`.
