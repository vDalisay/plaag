You are designing one HUD mockup for the game Plaag. You are designer N = 6: your direction is **The rat's own mark** (generation 6 in the brief).

Read `docs/work/hud/round6/BRIEF.md` first and follow it exactly; it overrides older briefs. Then open `docs/work/hud/round5/design_4.png`, `docs/work/hud/round5/closeups.png` and `docs/work/hud/frame_nohud.png`, and read `docs/work/hud/round5/src/design_4_build.py`: you are iterating on that design, so copy its drawings and lettering code into your own files and grow them.

The user's words: they like #4, but it causes information fatigue, ability cooldowns don't belong on the HUD, and it got too small. Think hard about what a player in a 2-minute swarm run needs to see at this moment, cut the rest, and make what stays bigger and bolder. Real shipped-game fidelity, woodcut voice.

Five other designers draw the other five generations in the same folder at the same time, so stay strictly inside your own files: `docs/work/hud/round6/design_6.html`, `design_6.png`, `design_6_stress.png` and `docs/work/hud/round6/src/design_6_*`. If they already exist, they are your own earlier attempt: continue from them. Don't edit `round6/tools/`, `BRIEF.md` or other rounds.

Render with `python docs/work/hud/round6/tools/render.py 6`, check with `tools/contrast.py 6` and `tools/footprint.py 6`. At least three render-and-review rounds with zoomed crops on both frames. Don't commit, don't launch Godot. Final message as the brief's Deliver section asks.
