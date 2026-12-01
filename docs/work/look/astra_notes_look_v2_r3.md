# Astra review notes, Look v2, round 3

Read `docs/work/look/astra_brief_look_v2.md`, `look_plan_v2.md`, `astra_notes_look_v2_r2.md` and the
Round 2 section of `look_v2_report.md`. The scope and rules are the same: no gameplay, camera, scale,
HUD or rig changes, and no git commits.

Opus reviewed `roofs_2x_pair.png`, `G_look_pair.png`, `props_pair.png` and `G_district.png`.

**Keep these as they are:**
- the ground wash and pebbles;
- the ruts;
- the fences;
- the shaft;
- the trough water;
- the bucket;
- the Decay look;
- the perf result.

Roofs fill most of the screen. They are now the main thing that keeps the game from reading like
the sheets, so most of this round is about them. Compare `roofs_2x_pair.png` top against bottom.

## 1. Shingle roofs: dark wooden shakes, not lavender cobbles

Three problems remain:

- **Colour.** The front slope reads lavender or purple-grey. Measure the roof hue: it must sit in
  the orange-brown range (hue 20–40°), as E05's does. Find what pushes it blue. Candidates are the
  pigment, the split-tone grading, the paper multiply, or ink lines mixed over a cool base. Fix the
  cause rather than adding a tint.
- **Value.** On E05 the big front slope is the **darker** one, a deep warm brown about `#5a4a3d`
  with dark ink strokes over most of every shake. The narrow back strip above the ridge is
  **lighter**, about `#7d6b5a`. Ours is inverted: a light front and a dark back. Make the front
  slope dark, either through the material or through the hatching density. Do not change the sun
  or the camera.
- **Shape.**
  - Today's shingles are squat rounded rectangles that read as cobblestones or bricks. E05 draws
    wooden shakes: each is taller than it is wide (about 1 : 1.4), packed tightly, and covered in
    2–4 dark vertical grain strokes.
  - Each course casts a dark shadow line onto the course below.
  - The rows are slightly ragged, with some shakes tilted.
- **Ridge and eaves.**
  - Draw a ridge beam as a light wooden log with end caps along the ridge, and along the gable
    edges (the verge boards), as on E05.
  - Draw the eave as a strong dark line.
- **Repairs.** Pale shakes that follow the rows (the stepped tan patch is right; keep it).

## 2. Thatch: one rounded straw mass, not a skirt

Today the thatch reads as a pale yellow curtain:
- a trapezoid with vertical pleat lines;
- a sawtooth top edge;
- a separate dark ragged back band;
- a row of X pegs that reads like a fence.

E05's thatch is a single puffy, rounded mass, like a loaf.

- **Form.** Hip the thatch so it wraps round the gable ends with rounded corners. The silhouette is
  a soft scalloped, fur-like edge on all four sides. No triangular teeth, no hard corners.
- **One material.** The back slope and the front slope are the same straw. The back is only
  slightly darker and carries the same strokes; it is not a different-coloured band.
- **Layers.** Horizontal wavy layers of lumps run along the length, each lump drawn with dense fur
  strokes. Each layer's lower edge is a darker shadowed groove, as on E05.
- **Eave.** A thick rolled edge with a dark undercut and stroke ends fanning outwards.
- **Colour and value.**
  - The body is warmer and slightly darker than today: `#c4925a`, lit `#d4a86c`, grooves
    `#8f6838`.
  - Stroke contrast must be strong enough that the straw texture reads at gameplay scale.
- **Ridge.** One ridge pole along the top with curved hoop pegs (staples) over it, as on E05. Draw
  a single line of pegs on the ridge, not a row of X marks lower on the slope.
- **Patches.** Sewn on, with stitches and an outline. Keep them.

## 3. Well ring and paving (E06b)

- **Well stones.** The ring still reads near-white with faint outlines, and its geometry looks
  blurry. Make the stones cream (`#e6d0a4`, shaded lower edge `#c8ae80`), with clear dark outlines
  between blocks as on E06b, and the ring reading as one round drum. Add leaf sprigs round the base.
- **Paving.** Draw the blocks as cream rounded rectangles with clear ink outlines and slight tone
  variation, as on E06b.
- **Loose stones.** The loose stones around the paved area read as floating light paper squares
  or confetti. Cut their number by about two thirds. Make them smaller and stone-coloured, with a
  shaded edge, and keep them near the paving edge.

## 4. Market stalls

The blue awning still reads as a flat block at District scale. Strengthen the fold lines and the
darker underside edge so they read at gameplay zoom, matching the red-and-white one.

## Self-check

Render the same frames as round 2: `roofs_1x_pair`, `roofs_2x_pair`, the look-dev frame, District Y0
and Y2, the Decay frame and the props pair.

Measure the roof hue and value per slope on both the sheet and the game, and put them in the report.
Keep the image metrics within the round 1 targets and the perf within 10 % of baseline.

Append a "Round 3" section to `look_v2_report.md`. In your final message, list what changed and what
still differs.
