# Astra review notes, Look v2, round 2

You implemented `docs/work/look/look_plan_v2.md` and round 1 (`astra_notes_look_v2_r1.md`). Read
both again, with `docs/work/look/astra_brief_look_v2.md` and `look_v2_report.md`. The scope and
rules are the same: no gameplay, camera, scale, HUD or rig changes, and no git commits.

Opus reviewed the round 1 frames against E05, E06b and E02. This round is clearly closer.

**Keep:**
- the quiet ground;
- the ruts;
- the slope values;
- the cream well blocks;
- the dark shaft with ripples;
- the trough's corner blocks;
- the Decay look (`decay.png` is good);
- the perf result.

The remaining gaps are about *hand-drawn character*: the kit now reads as clean tiled textures,
while the sheets read as pen drawings. Work in this order.

## 1. Shingle roofs: warmer, irregular, drawn

Today they are a cool blue-grey grid of identical rectangles. E05 and E02 roofs are different:

- **Hue.** Warm brown-grey. Lit slope around `#7a6655`, shade around `#57493d`, ink lines `#2a211b`.
  Keep the round 1 values (V 0.47 lit, 0.36 back), but move the hue to warm brown and remove the
  blue cast. Mean roof saturation should be about 0.18–0.28.
- **Per-shingle tone.** Each shingle gets a slight random value shift (±6 %), and a few are clearly
  lighter or darker.
- **Irregular shape.** Joint offsets vary per course, widths vary ±25 %, some lower edges are
  chipped or rounded, and courses sag a little. No two neighbouring courses may share a repeating
  pattern, and the texture must not visibly tile across a roof.
- **Fine strokes.** Short pen strokes run down-slope inside many shingles (wood grain or slate
  texture), as on E05. The shaded slope also takes the diagonal hatching.
- **Repairs.** They are pure white today. Make them pale tan wood (about `#cdb08a`), with their own
  ink outlines and grain, following the courses. Use one to three per roof, of varied shapes.
- **Silhouette.** A heavier ink outline round the whole roof, about 2 px at 1080p, and a clear dark
  eave overhang line with a thin shadow beneath.

## 2. Thatch: continuous straw, not stamped motifs

The front slope today is a pale yellow field with a repeated "W" motif, so it reads as wallpaper.
The back slope is a dark band with no straw. E05's thatch is different:

- **Strokes.** Dense, fine hairline straw strokes (about 1 px at gameplay zoom) cover the whole
  roof, flowing down-slope. Lengths vary, they overlap, and they curve slightly. Draw them as a
  continuous field, never stamped repeating bundles.
- **Lumps.** Bundles show only as soft lumps in value: darker grooves between them.
- **Colour.** Ochre body `#c69a5c`, lit `#d6ae70`, shade `#9c7444`. It is a little more saturated
  than today, but not yellow.
- **Eave.** A thick, lumpy, ragged eave with a dark undercut fringe line all along the front. The
  silhouette is irregular on every side, not a box.
- **Ridge.** A ridge pole with crossed pegs, clearly visible from the gameplay camera, as on E05.
  Today the back slope hides it, so place it where the camera sees it.
- **Back slope.** Same straw strokes, shaded tone plus hatching. Not a flat dark band.
- **Patches.** The red and pale patches carry straw or cloth strokes and an ink outline. Today
  the white patch reads as a hole.

## 3. Ground pebbles

The pebbles are now uniform outlined ovals, all about the same size, so the ground looks
bubbly or cellular.

- Cut their number by about half.
- Vary the size strongly: many tiny dots or specks, some small pebbles, a few medium stones.
- Give them irregular rounded shapes with a darker shaded underside, rather than perfect rings.
- Cluster them along walls, fences, ruts and the paving edge, with open areas between.
- Add sparse short grass tufts at house walls and fence posts, as on E02 and E06b.

## 4. Well and trough (E06b)

- **Well blocks.** Warm cream (`#e9d6ac`) with tan shading (`#cdb68a`), not cool grey-white.
  Outlines should be lighter in weight than the shaft edge, as on E06b.
- **Water.** Lighter, softer blue (about `#7d97b8`), with fine short white dashes running along the
  trough rather than chunky blobs.
- **Bucket.** Add the small wooden bucket at the base, drawn as a ring with planks.

## 5. Everything else

Check the market stalls, crates, barrels and cart against E06b and E02. Each needs the same
standard:
- an ink outline;
- plank or weave lines;
- warm wash colours;
- a striped or plain canvas awning with fold lines.

The blue stall awning today is a flat block. Give it fold lines and a darker underside edge.

## Self-check

Re-render `G_look.png`, `G_district.png` (Y0 and `--stage=2`), `decay.png` and the three pairs.
Keep the metrics within the round 1 targets and the perf within 10 % of baseline.

Add a close crop pair for the roofs at **the same on-screen scale** as the gameplay camera, and
one at 2× for detail. Judge against E05, E06b and E02 themselves.

Append a "Round 2" section to `look_v2_report.md`. In your final message, list what changed and
what still differs.
