# Astra review notes, Look v2, round 7 (final tuning)

Read `docs/work/look/astra_brief_look_v2.md`, `astra_notes_look_v2_r6.md` and the Round 6 section of
`look_v2_report.md`. The scope and rules are the same: no gameplay, camera, scale, HUD or rig
changes, and no git commits. Year 0 stays unchanged.

Round 6 is approved in structure:
- blue slate and orange-red clay tile;
- the cap tiles and knobs;
- the repair patch;
- the paving size;
- the perf result.

One tuning item remains, on the slate and the clay tile only. Compare `r6_y2_roofs_2x.png` top
against bottom.

## Slate and clay front slopes: weight from ink

On E05 the front slopes of the chapel and the inn are clearly heavier than ours. Dense dark pen
strokes cover most of each slate or tile. That pulls the slope darker and greyer, while the hue
stays blue or orange-red. Ours are brighter and cleaner, so at District zoom (`r6_district2.png`)
the Year 2 roofs pop as saturated blue and orange blocks against the brown world.

- **Strokes.** Raise the stroke density and contrast on both front slopes until their value and
  saturation match E05's front slopes within about 0.04 V and 0.05 S. Get there through ink
  strokes, as the Year 0 shingles do, not by flattening the base colour.
- **Back strips.** Bring them down too, so that they are only about 0.08–0.12 V lighter than the
  front, as on E05. Today the gap is larger.
- **Joints.** Vary the stroke spacing and joint offsets a little, so the courses look less
  machine-regular.
- **Inn caps.** The ridge cap tiles may stay a touch lighter than the slope, as on E05.

## Self-check

Re-render `r6_y2_roofs_1x`, `r6_y2_roofs_2x`, District Y1 and Y2, and the look-dev frame at stage 2.
Report value and saturation per slope against E05's chapel and inn.

Check that Year 0 is still pixel-identical, and that the metrics and perf stay within targets.

Append a "Round 7" section to `look_v2_report.md`. In your final message, list what changed and what
still differs.
