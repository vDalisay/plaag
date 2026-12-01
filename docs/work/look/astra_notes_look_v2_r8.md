# Astra review notes, Look v2, round 8

Read `docs/work/look/astra_brief_look_v2.md`, `astra_notes_look_v2_r7.md` and the Round 7 section of
`look_v2_report.md`. The scope and rules are the same: no gameplay, camera, scale, HUD or rig
changes, and no git commits. Year 0 stays pixel-identical.

Close the residual gaps your Round 7 report listed for the Year 1 and Year 2 slate and clay roofs.

1. **Pen marks.** Today they are shorter and more tightly grouped than E05's. Make them longer,
   running most of a slate or tile's height. Space them more loosely, with varied lengths, and
   with some strokes crossing course lines, as on E05's chapel and inn front slopes.
2. **Front value.** Both game fronts are now slightly darker than E05. Lift each one to E05's V
   within ±0.02, keeping the saturation where it is. Do this by thinning the strokes rather than
   lightening the base.
3. **Slate back strip.** Today it is bluer than E05's near-neutral sample. Bring its saturation
   down to E05's (about 0.06–0.10), so that only the front slope carries the clear blue.
4. **Inn back strip and hips.** The back strip and the hip triangles show a busy, noisy speckle at
   2×. Give them E05's lighter, cleaner tile rows with sparse marks.

## Self-check

Re-render `r7_y2_roofs_1x`, `r7_y2_roofs_2x` and District Y1 and Y2, then report S and V per slope
against E05. Confirm that Year 0 is pixel-identical and that perf stays within targets.

Append a "Round 8" section to `look_v2_report.md`. In your final message, list what changed and what
still differs. Delete any temporary copies you make before finishing.
