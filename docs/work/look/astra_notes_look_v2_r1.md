# Astra review notes, Look v2, round 1

You implemented `docs/work/look/look_plan_v2.md` and wrote `docs/work/look/look_v2_report.md`. Read
both again, together with `docs/work/look/astra_brief_look_v2.md` (same tools, scope and rules: no
gameplay, camera, scale, HUD or rig changes, and no git commits).

Opus reviewed `G_district.png`, `G_look_pair.png`, `props_pair.png` and `district_pair.png` against
E05, E06b and E02. The paper colour, the saturation, the well shaft, the hatched cast shadows and
the cobbles are improvements; keep them. Several things now move away from the sheets. Fix them in
the order below.

## 1. Open ground: remove the speckle (biggest problem)

The ground reads as sandpaper or granite: dense, dark, high-frequency specks everywhere. The sheets'
open ground is quiet paper. Your own measurement confirms this: the open-ground luma SD is 5.9
(E05), 9.2 (E06b) and 18.5 (E02). The plan's 25–40 target was wrong, and chasing it produced the
speckle. **New target: 6–18.**

- Make the ground a smooth warm tan wash, `#e4c49c`, varied only by soft, low-frequency watercolour
  blooms 0.5–3 m across, with a few percent of value change and a faint darker edge.
- Draw sparse pen marks on top, as the sheets do: small pebbles drawn as outlined ovals, short
  dashes, the odd grass tuft near walls and fences. Coverage is about 5–10 %, never a uniform
  noise field.
- Paper fibre and granulation must be barely visible at gameplay zoom. The report already notes
  they are stronger than the sheets.
- Add a high-frequency metric to `tools/look_metrics.py`: the open-ground luma SD after
  subtracting a Gaussian blur of about 6 px. Measure it on the three sheets and match their range.

## 2. Grey bars across the District

Long, flat, grey horizontal bars run across the map. They sit near the house rows (y ≈ 175, 400
and 710 in the 2000-wide downscale of `G_district.png`) and along the outer edges. They read as
render artefacts, not as drawn objects.

- Find which objects they are (fences, ruts or kerbs).
- If they are fences, draw them as on E02 and E06b: warm brown posts and rails with ink outlines,
  and a woven wattle pattern drawn in strokes.
- If they are ruts, draw them as paired pen lines on the wash with soft shading.
- Nothing should be a flat grey band.

## 3. Shingle roofs

The roofs are too dark and too flat: a near-black slab with faint courses. Target the E05 shingle
roof.

- **Value.** The lit slope is a mid grey-brown, V about 0.42–0.50. The shaded or back slope is
  clearly darker but not black, V about 0.30–0.36. Today both slopes read as one plane.
- **Courses.** At gameplay zoom, every course is a clear ink line. The vertical joints are
  staggered and the shingle sizes vary slightly, so the rows look hand-drawn rather than a regular
  grid. E05 shows about 10–14 courses across the front slope. Enlarge the shingles if they blur at
  play scale.
- **Ridge and eaves.** A drawn ridge beam (a log with end caps) along the top, and a darker
  overhang line with a thin shadow at the eave.
- **Repairs.** Light cream or pale wood shingle patches with strong contrast, following the courses
  as on E05 (the light block on the long house's lower slope).

## 4. Thatch

The thatch is saturated yellow and speckled, so it reads like cheese. Target E05's thatched
cottage.

- **Colour.** Ochre tan, lit about `#d3a96b`, shade about `#a77b45`, body around `#c39557`. Mean
  saturation on the roof should be no higher than the sheet's.
- **Strokes.** Dense, directional straw strokes in bundles running down-slope, not specks.
- **Eave and ridge.** A lumpy, wavy eave with a dark undercut line. A ridge pole with pegs
  (stakes) along the ridge, as drawn.
- **Patches.** Muted brick red (`#a9543b`) and pale straw, with outlines and stroke texture.

## 5. The green roof (lower-left workshop)

It is a flat green with almost no line work. If no sheet shows a green roof, give it a roof
material the sheets do show (clay tile or shingle per E05 or E02) and draw it to the same standard
as section 3.

## 6. Well, trough and paving (E06b)

- **Well ring.** It reads grey and blurry. Make it cream sandstone blocks (about `#e6d3a8`), each
  block outlined in ink with a slight shaded lower edge, warm, as on E06b. Add a few leaf sprigs
  at the base.
- **Trough.** Draw the frame with corner blocks and outlined planks. The water is blue with white
  ripple dashes.
- **Paving.** The edge of the paved area should break up irregularly, with scattered stray stones,
  not a rectangular field.

## 7. Acceptance and perf

- **Mean value.** The sheets measure mean V 0.71–0.81. Use **0.70–0.78** as the target.
- **Dark pixels.** Use a dark-pixel limit of ≤ 1.6 % measured with the HUD hidden or masked. You
  showed the overlay alone gives 1.45 %, so mask it.
- **Perf.**
  - Before measuring, check that no other Godot process is running (`Get-Process Godot*`). Then
    repeat the 1,500-rat run three times and report the median against the 121.5 FPS baseline.
  - Target ≤ 10 % slower. If it is still slower, profile and cut the cost.

## Self-check

Re-render `G_look.png`, `G_district.png` (Y0 and `--stage=2`), `decay.png` and the three pairs.
Compare them against the sheets themselves, not your previous frames. Append a "Round 1" section to
`look_v2_report.md` with the before and after metrics, including the new high-frequency one, and
the perf medians. In your final message, list what changed and what still differs.
