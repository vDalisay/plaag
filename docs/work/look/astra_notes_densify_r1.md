# Astra review notes, densify, round 1

Read `docs/work/look/astra_brief_densify.md` and `densify_report.md` again. The scope and hard limits
are the same: no change to the play space, house slots, gameplay data, camera, scale, HUD, rigs or
shaders, and no git commits.

Opus reviewed `densify/after_y0.png`, `y2_comparison.jpg` and `se_comparison.jpg`.

**Keep:**
- the back rows of roofs (the southeast edge now reads as a packed town, as on E02);
- the gap fillers (woodpiles, wattle, shrubs);
- the handcart and notice board;
- the verification work: doors reachable, nav grids identical, perf.

Fix these:

## 1. Awnings read as flat paper cards

At gameplay zoom, the shopfront awnings read as flat, unshaded rectangles laid on top of the
scene. The plain one is a blank white card (top row, beside the middle house). The blue and
striped ones are flat colour blocks, and on the bottom row they seem to sit on top of the roof
edge. They must look like the market stall awnings, which are approved, and like E02's shop
awnings:

- **Form.** A sloped canvas sheet: high at the wall, under the eave, dropping outwards towards the
  street at about 20–30°. Add a scalloped or straight hem with a darker hem band, and two thin
  poles at the outer corners or wall brackets. Make the awning shallower (about 1.2–1.6 m deep) and
  narrower than the house front: one bay, not the whole wall.
- **Drawing.**
  - an ink outline;
  - fold or sag lines running down-slope;
  - stripe edges inked;
  - the lit top a step lighter than a shaded underside, which shows as a thin dark band at the hem;
  - a hatched cast shadow on the ground beneath.
- **Plain canvas.** Use a warm cream (`#e6d6b4`) with fold lines, a few stains and a darker hem.
  Never a blank white.
- **Placement.** Attach each awning to the house's street-facing wall, under the roof eave, so it
  reads as coming out from under the roof. It must never draw on top of the roof surface. On the
  bottom row, check that it does not poke out above the roof from the camera's view; lower or
  shorten it if needed.

## 2. Goods at the doors

In the default view the shopfront goods are hard to see. E02 shows clear clusters at every
shopfront: sacks, baskets, barrels and crates in groups of 3–6. Make the clusters a little larger
and denser at each front, still within the 2.5 m strip against the wall and clear of the door.

## Self-check

Re-render the six frames (Y0, Y1, Y2, Decay, NW, SE) and their comparisons. Add a 2× crop of one
top-row and one bottom-row shopfront beside E02's shopfronts. Re-run the Y0 and Y2 bot smoke runs,
the door reachability check and perf.

Append a "Round 1" section to `densify_report.md`. Delete any temporary copies. In your final
message, list what changed and what still differs.
