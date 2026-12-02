You are implementing a visual liveliness pass on the town map of the Godot 4.6 game Plaag, in this checkout (branch `horde`).

Read `AGENTS.md`, then `docs/work/look/town/BRIEF.md` and follow it exactly. Look at the two baseline frames `docs/work/look/town/before_prospect.png` and `before_endless.png` first. Then read the code the brief names (`scripts/town/chunk.gd`, `scripts/town/kit_builder.gd`, `scripts/world/ground_scatter.gd`, `scripts/town_props.gd`, `tools/blender/kit_props.py`, `docs/dev/ink_model_contract.md`, `docs/work/kit/README.md`, `docs/work/look/densify_report.md`) before changing anything.

This is a large pass: plan it, then implement it in stages (ground and paths first, then props by theme, then cheap motion), checking each stage in a rendered frame. Make the town feel alive and medieval while keeping the signed-off ink look, gameplay navigation and performance intact.

Another agent edits HUD mockups under `docs/work/hud/` at the same time; don't touch that folder or `scripts/ui/`. Don't commit. If your sandbox can't open a game window, say so and do everything else (headless checks, the kit audit, code); I'll take the rendered frames myself. Final message: a summary of what changed, the files touched, checks run with results, and anything still weak, matching `docs/work/look/town/REPORT.md`.
