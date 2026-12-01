You are designer N = 2 on the Plaag HUD round 2. Read `docs/work/hud/round2/BRIEF.md` (direction 2, **The Bleed**). Revise your `design_2.html`, `design_2.png` and `src/design_2_*` (stay strictly inside those files; other designers work in this folder; don't commit, don't launch Godot).

Review of your second version (rendered in real Chrome; matches your librsvg PNG):

Better: the type now has one voice (spaced small caps labels, italic values) and the burning wick on the right edge with its small flame reads well. Keep both.

Still wrong:
1. **The bleed is now too timid.** The two blooms are faint blurry brown smudges half off the left edge, ~90 px across; at 1080p you can't tell they are ink, let alone count two. The bleed is the whole idea of this design and the only strong image on screen, so it has to be unmistakable:
   - Each bloom is ~220-300 px, entering from the left screen edge.
   - Each has a near-black wet core.
   - Each has a visibly *textured* feathered edge, with fibrous tendrils wicking along the paper grain. Build it from layered fractal-noise masks with hard thresholds, not a Gaussian blur.
   - Each has a darker tide-line ring at the wet edge, plus a few satellite droplets.
   - The two blooms are separate and countable, one above the other, and sit just beside the "Lead Rat 6 / 8" label so the eye links them.

   Imagine what it looks like at 4 of 8: four blooms, the left edge nearly drowned. Draw the 6-of-8 state convincingly.
2. **The abilities moved toward the play area** (x 1450-1810, y 500-560, just above the Colony's row of houses). Move them back to an edge: bottom-left or bottom-right corner, in one compact row. Over the dark roofs, use your hairline paper-coloured outline under the type, the way the left column already does.
3. Right column: tighten the vertical spacing so the Candle, District, Outcry/Vigilance and Exterminator read as one column hanging from the wick, top-right, ending above y ≈ 470.

Chrome is denied in your sandbox; keep the librsvg path, but use only SVG features Chrome renders the same way (I check the HTML in real Chrome). At least two render-and-review rounds with zoomed crops. Final message: what changed.
