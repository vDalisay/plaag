You are designer N = 1 on the Plaag HUD round 2. Read `docs/work/hud/round2/BRIEF.md` (direction 1, **The Parish Ledger**). You already made `design_1.html`, `design_1.png` and `src/design_1_*`; revise them. Stay strictly inside those files; other designers work in the same folder. Don't commit, don't launch Godot.

Review of your first version (I rendered the HTML in real Chrome; it matches your Pillow PNG closely):

1. The ledger is an opaque cream sheet 256 x 650 px glued over the left of the frame. That reads as a boxed side panel, which the user has rejected before, and it isn't "quieter than design 5". Remove the sheet. Rule the ledger straight onto the world's own parchment: hairline ink rules and a clerk's columns drawn on the page, as if the register is the map itself. Legibility over the darker ground should come from a hairline paper-coloured outline under the type (`paint-order: stroke`) and from placing entries over light ground, not from a backing panel.
2. With the sheet gone, consider splitting the register: the Round's state (District, year, Candle, Outcry, Vigilance) at the top-left, and the Colony accounts and abilities lower down, so less of the left edge is covered. The Exterminator entry could move to the top-right margin as a separate entry ("the Rat-catcher, Infection 23%") with a single ruled line under it, as a clerk would add a name to the register.
3. Lead Rat health "------ 6 / 8": the dashes read as a leader line, not as health. Write health as a clerk would: eight short strokes in a row with two struck through, plus "6 / 8".
4. The faint vertical bars inside the sheet near x 130-160 look like artefacts. Make every rule intentional.
5. Keep what works: old-style figures, small caps, faded red only for Infection, the column alignment, the restraint.

Render with Chrome using the profile dir `C:/Users/Home/Documents/plaag/docs/work/hud/round2/src/design_1_chrome` (delete it when done); if it is still denied, keep your Pillow path but make sure the HTML and PNG match. At least two more render-and-review rounds with zoomed crops. Final message: what changed, and anything you'd change in-engine.
