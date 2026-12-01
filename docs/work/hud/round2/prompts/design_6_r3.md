You are designer N = 6 on the Plaag HUD round 2. Read `docs/work/hud/round2/BRIEF.md` (direction 6, **Rotting Marginalia**: disturbing). Revise your `design_6.html`, `design_6.png` and `src/design_6_*` (stay strictly inside those files; other designers work in this folder; don't commit, don't launch Godot).

Review of your second version (rendered in real Chrome; matches your PNG):

Better: the sidebar is gone. The thin vine border around the screen with glosses in the corners is the right layout, and the bitten initial M and the Rat-catcher's slip bottom-right work. Keep that structure.

Still wrong: **it's pretty, not rotten.** At 1080p the border reads as a clean, charming vine frame with a few dark specks; nobody would call it disturbing. The decay must be the first thing you notice in the border and the readout of the Outcry. Concretely:
1. Split the border into the rotted 9/12 and the clean 3/12. Run the rot clockwise from the top-left; the last clean quarter is the lower part of the left edge.
   - In the rotted stretch, the vine and gilt are *gone* in places. Break the rule lines, and punch ragged wormholes clean through the border to the darker vellum underneath (dark holes with lighter chewed rims, 4-14 px, in clusters and short tunnels).
   - Brown-black foxing and green-grey mould blooms (textured, fractal-noise masks with hard thresholds, never blurred blobs) grow over the vine and creep 20-60 px inward from the edge.
   - Petals have wilted to grey-brown husks, and gilt has flaked to dull ochre.
   - Gradually worse toward the start of the rot, so the progression reads.
2. Replace the large rat sitting on the top-left roof: it floats over the world and reads as a sticker. Put a small rat drollery *inside* the border at the rot front (where rot meets the clean vine), head buried in the vellum, gnawing it. Its tail hangs out. That rat is the "now" of the Outcry.
3. Add 3-5 small flies (tiny black bodies, pale wings) clustered on one mould stain, and one dead drollery creature (a small bird or snail) half-dissolved into the rot. Unsettling, not gory; no red except Infection.
4. The Outcry readout row of 12 dots (top-left) duplicates the border; remove the dots and keep "Outcry 9 / 12" as text: the border is the gauge.

The middle of the screen stays clear. Chrome: profile dir `C:/Users/Home/Documents/plaag/docs/work/hud/round2/src/design_6_chrome` (delete it when done); otherwise keep librsvg with Chrome-safe SVG (I check the HTML in real Chrome). At least three render-and-review rounds with zoomed crops of the border. Final message: what changed.
