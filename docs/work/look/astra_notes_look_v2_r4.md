# Astra review notes, Look v2, round 4

Read `docs/work/look/astra_brief_look_v2.md`, `astra_notes_look_v2_r3.md` and the Round 3 section of
`look_v2_report.md`. The scope and rules are the same: no gameplay, camera, scale, HUD or rig
changes, and no git commits.

Opus reviewed the round 3 frames. **The shingle roof now matches E05 well. Do not change it.** The
ground, ruts, fences, trough, bucket, awnings, Decay look and perf are approved too.

Three items remain.

## 1. Thatch: crisp ink straw, ochre, fuzzy edge

The loaf form, hips, layers, staples and patches are right; keep them. Compare `roofs_2x_pair.png`
right column with E05.

- **Strokes.** Today the straw is soft blurred streaks: a painted gradient with no pen lines. E05's
  straw is thousands of crisp, fine, dark brown pen strokes (`#5a3f22`-ish), each about 1 px,
  densely packed and flowing down-slope. Within a lump they are sparse on the lit top and dense in
  the groove below.
  - Draw them as true ink lines: a line-art texture through `line_ink`, or the same mechanism the
    shingles use, with sharp, anti-aliased edges, not mip-blurred.
  - Make sure they survive at gameplay zoom (check `roofs_1x_pair`): use mip bias, a texel size
    matched to the screen, or a procedural line in the shader.
- **Colour.** Today it reads peach or pale pink-orange. E05 is ochre straw.
  - Lit `#d3a462`, body `#c08a4c`, grooves `#8a6234`.
  - Measure the hue: it must be 30–40° (yellow-orange), not about 25° peach.
- **Edge.**
  - Replace the heavy continuous dark outline round the thatch with a fuzzy edge of stroke ends
    fanning outwards, as on E05.
  - Keep only a thin dark undercut line at the eave.
- **Ridge pole.** Give it a slight sag or bend, with hoop staples, as on E05.

## 2. Paving round the well (E06b, E02)

The paving is now a regular grid of large, saturated yellow-orange bricks, a "yellow brick road".
On E06b and E02 it is different:

- **Stone size.** About half the width of a well-ring stone. Today they are larger than the well
  stones.
- **Colour.** Pale cream (`#e8d3aa`, shaded edges `#cdb487`), with tone varying a little per stone.
  Use the paper-like saturation the sheets have, not yellow.
- **Shape.** Irregular rounded rectangles in staggered courses. Sizes vary, and some stones are
  missing or broken.
- **Edge.** The paved area thins out at its edge into loose stones and dirt, as on E02. It does not
  end in a hard rectangle.
- **Lines.** Thin, crisp dark ink outlines per stone, lighter in weight than the building outlines.

## 3. Well drum

The top ring of stones is right. The drum wall seen below it still reads near-white with faint
joints.
- Give it the same cream stone and joint lines as the top ring.
- Shade it a step darker than the top, since it is a vertical face.
- Make sure its silhouette is round, not polygonal, at gameplay zoom.

## Self-check

Render the same frames as round 3. Measure the thatch hue and value, and the paving hue,
saturation and stone size in pixels, on both the sheet and the game. Keep the metrics and perf
within the targets.

Append a "Round 4" section to `look_v2_report.md`. In your final message, list what changed and what
still differs.
