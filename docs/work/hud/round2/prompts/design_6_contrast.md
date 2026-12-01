You are designer N = 6 on the Plaag HUD, design **Rotting Marginalia**. The user liked it and picked it for the next round; now make it legible everywhere.

Read `docs/work/hud/round2/CONTRAST.md` and follow it exactly, then `docs/work/hud/round2/BRIEF.md` for the values and glossary. Revise `docs/work/hud/round2/design_6.html` (and `design_6.png`, a new `design_6_stress.png`, `src/design_6_*`). Stay strictly inside those files; other designers work in this folder at the same time. Don't commit, don't launch Godot.

What I found looking at the current render (open `design_6.png` and crop these):

- Cream type with dark outlines over mid-brown ground is low contrast everywhere except on the scroll. That covers:
  - the top-right block (Candle 0:53, the Lead Rat diamonds, Colony, Pestilence · Bones);
  - the top-left Outcry and Vigilance row;
  - the bottom-left *Hold Left Mouse / E / Ready / 40%*.
- *The* and *YEAR 1347* by the initial are tiny.
- The Rat-catcher's scroll bottom-right is the one block that reads well. Use that idea:
  - Give each corner gloss a small piece of bitten, worm-eaten vellum or a pasted slip, rotten to match its stretch of border.
  - Write on it in dark ink (manuscript glosses are dark ink on vellum), or use a firm halo.
- Lead Rat diamonds: the lost two must read as lost at a glance.
- Keep:
  - the rotting border as the Outcry gauge;
  - the gnawing rat at the rot front;
  - the clean lower-left vine;
  - the bitten initial M.

Do at least three render-and-review rounds on both the normal and the stress frame, with zoomed crops. Final message: what changed, the contrast table, and anything still weak.
