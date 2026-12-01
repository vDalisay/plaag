You are designing one HUD mockup for the game Plaag. You are designer N = 1: your direction is **Cut-outs** (direction 1 in the brief).

Read `docs/work/hud/round4/BRIEF.md` first and follow it exactly; it overrides anything in older briefs. Then open `docs/work/hud/round3/design.png` (what the user reacted to), `docs/work/hud/frame_nohud.png`, and skim `docs/work/hud/round3/src/build.py` for the drawings and the hand-lettering code you may copy.

Five other designers draw the other five directions in the same folder at the same time, so stay strictly inside your own files: `docs/work/hud/round4/design_1.html`, `design_1.png`, `design_1_stress.png` and `docs/work/hud/round4/src/design_1_*`. If they already exist, they are your own earlier attempt: continue from them. Don't edit `round4/tools/`, `BRIEF.md` or any other round's files.

The user's message for this round, in short: too much text, too cluttered, the paper patches feel like UI panels; keep the drawings and the vibe. So say less. Push your direction hard so it is unmistakably different from the other five, while still being a restrained, shippable game HUD at real fidelity.

Render with `python docs/work/hud/round4/tools/render.py 1`, check with `tools/contrast.py 1` and `tools/footprint.py 1`. Do at least three render-and-review rounds, cropping and zooming every cluster on both frames. Don't commit, don't launch Godot. Final message as the brief's Deliver section asks.
