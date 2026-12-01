# Astra review notes, Look v2, round 6

Read `docs/work/look/astra_brief_look_v2.md`, `astra_notes_look_v2_r5.md` and the Round 5 section of
`look_v2_report.md`. The scope and rules are the same: no gameplay, camera, scale, HUD or rig
changes, and no git commits. Year 0 stays approved and unchanged.

Your `r5_y2_roofs_2x.png` pair shows that **E05 does have a blue slate roof (the chapel) and an
orange-red clay tile roof (the inn)**. My round 5 note ("no saturated blue", "muted terracotta") was
wrong. The sheet wins: **match E05's chapel and inn roofs**. Approved from round 5:
- the drawn course structure;
- the verges, eaves and darker front slopes;
- the inn wing fix;
- the Year 2 paving patches;
- the perf result.

## 1. Slate (Y1 and Y2 houses): E05 chapel

- **Colour.** Today it is a dull flat grey. E05's chapel slate is a clear blue:
  - back strip lit about `#6b7aa0`;
  - front slope about `#4a5878`;
  - ink `#1f2433`.
  Sample E05's chapel yourself and match its hue, value and saturation per slope.
- **Strokes.** Today the slates carry a few faint marks. E05 covers each slate on the front slope
  with dense, fine, dark vertical strokes, the same treatment that made the Year 0 shingles work.
  The back strip is lighter, with fewer strokes. Draw the slates as rectangles in staggered
  courses, slightly taller than wide, as on the sheet.

## 2. Clay tile (the Y2 inn): E05 inn

- **Colour.** Today it reads mauve or pink. E05's inn tile is orange-red:
  - back strip lit about `#c0603a`;
  - front slope about `#9a4426`;
  - ink `#3a1d12`.
  Sample E05's inn and match its hue (about 15–20°), value and saturation.
- **Shape and strokes.** Draw the tiles as small, rounded-bottom tiles in tight rows, with dense
  dark strokes on the front slope, as on E05. Today the tiles are large fish scales with faint
  lines.
- **Ridge and hips.** Make them rounded **cap tiles**: a row of curved ridge tiles with joints and
  a knob at each end and hip junction, in the same clay colour with ink outlines. Today they are a
  pale wooden beam.
- **Hip lines.** The pale diagonal hip lines on the back strip should read as the same cap tiles.
- **Repairs.** One pale tile patch, as on E05.

## 3. Year 2 paving (minor)

The patches and their coverage are right. Inside a patch, the stones look smaller and busier than
the Year 0 well paving, and read as a fine noisy grid at District zoom. Use the same stone size as
the Year 0 well paving, which you measured at about 14 px in District Y0.

## Self-check

Re-render `r5_y2_roofs_1x`, `r5_y2_roofs_2x`, the look-dev frame at stage 2, and District Y1 and Y2.
Report hue, value and saturation per slope for E05's chapel and inn against the game.

Check that Year 0 is still pixel-identical outside the touched materials, and that the metrics and
perf stay within targets.

Append a "Round 6" section to `look_v2_report.md`. In your final message, list what changed and what
still differs. Remove `docs/work/look/r5_comparison_tmp` if your tooling allows it.
