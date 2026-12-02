You are doing a quality and game-feel pass on the visual effects, chimney smoke and animations of the Godot 4.6 game Plaag, in this checkout (branch `horde`).

Read `AGENTS.md`, then `docs/work/look/fx/BRIEF.md` and follow it exactly. It maps where every effect lives; confirm in the code before changing anything. Also read `docs/dev/vfx_contract.md`, `docs/dev/ux_contract.md` (juice sections), `docs/adr/0002-concept-sheet-art-direction.md`, and the guidance on Godot tooling and gameplay verification.

The user's words: chimney smoke looks too cartoony; improve all FX (gorging/feeding, killing, and the rest) and the animations, for better quality and game feel. Start by capturing the before frames the brief lists and judging them at game zoom yourself, then work from the weakest and most visible things first: smoke, kill/bite, feeding/gorging, human death, house falling, then the rest and animations. Check each stage in rendered frames.

An earlier pass changed the town dressing and ground (uncommitted work in `scripts/town/`, `scripts/world/ground_scatter.gd`, `Assets/kit/`); leave those files alone except the smoke emitter hook the brief allows. Don't touch `docs/work/hud/` or `scripts/ui/hud.gd`. Don't commit. Final message: what changed per effect/animation, files touched, checks run with results, perf numbers, anything still weak, matching `docs/work/look/fx/REPORT.md`.
