You are designing one HUD mockup for the game Plaag. You are designer N = 2: your direction is **The Plate in the corner** (direction 2 in the brief).

Read `docs/work/hud/round5/BRIEF.md` first and follow it exactly; it overrides anything in older briefs. Then open `docs/work/hud/round4/design_1.png`, `design_2.png`, `design_3.png`, `design_5.png` (what the user half-liked) and `docs/work/hud/frame_nohud.png`, and skim the round 4 generators in `docs/work/hud/round4/src/` for drawings and hand-lettering code you may copy.

The user's words this round: "still too cluttery, minimalize it", with Nodebuster-like games (Nodebuster, Astro Prospector, Vampire Survivors, Brotato, 20 Minutes Till Dawn) as the model for how a run's HUD presents information. Think hard about what a player of a 2-minute swarm run actually needs to see, and cut everything else. The result must still look like a shipped game's HUD at real fidelity, in Plaag's ink-and-rubric voice, not a generic flat mobile UI.

Five other designers draw the other five directions in the same folder at the same time, so stay strictly inside your own files: `docs/work/hud/round5/design_2.html`, `design_2.png`, `design_2_stress.png` and `docs/work/hud/round5/src/design_2_*`. If they already exist, they are your own earlier attempt: continue from them. Don't edit `round5/tools/`, `BRIEF.md` or any other round's files.

Render with `python docs/work/hud/round5/tools/render.py 2`, check with `tools/contrast.py 2` and `tools/footprint.py 2`. At least three render-and-review rounds with zoomed crops on both frames. Don't commit, don't launch Godot. Final message as the brief's Deliver section asks.
