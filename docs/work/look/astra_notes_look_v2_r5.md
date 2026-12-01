# Astra review notes, Look v2, round 5

Read `docs/work/look/astra_brief_look_v2.md`, `astra_notes_look_v2_r4.md` and the Round 4 section of
`look_v2_report.md`. The scope and rules are the same: no gameplay, camera, scale, HUD or rig
changes, and no git commits.

Opus reviewed round 4. **Year 0 is now approved.** That covers:
- the shingle roof;
- the thatch;
- the paving;
- the well and trough;
- the ground;
- the Decay look;
- the perf result.

Do not change their look. Round 4 only reviewed Year 0, though, and **Year 2 (`y2.png`) is far from
the sheets.** This round is about the later-year variants and one leftover kit face.

## 1. Year 1 and Year 2 roofs (`Roof_Y1`, `Roof_Y2` in the kit houses)

In `y2.png`, several houses have flat, saturated **royal-blue** and **bright-red** roofs with faint
regular lines. They look like a different game. Bring every later-year roof material up to the
Year 0 shingle standard:
- drawn courses;
- shakes, tiles or slates with ink outlines and grain or texture strokes;
- a ridge beam;
- verge boards;
- a dark eave;
- the darker front slope.

**Colour.** Muted and warm, as on the sheets. Use the sheets themselves: look through
`docs/concept/` (E02, E05 and any sheet with tiled or slate roofs) for the colours they use.
Without a sheet reference, use:
- **Clay tile:** muted terracotta. Lit about `#a8664a`, front slope about `#82503c`. Drawn as rows
  of curved tiles with outlines.
- **Slate:** warm grey. Lit about `#7a7570`, front about `#5d5955`. Drawn as small overlapping
  slates. **No saturated blue.**

Roof saturation stays within about 0.15–0.35. A Year 2 town should read as the same drawn world as
Year 0: wealthier, not repainted.

Render the look-dev frame with `--stage=1` and `--stage=2` as well. Compare the variants with E05
and E02.

## 2. Year 2 paving

In `y2.png` the paving covers almost the whole square as a dense, uniform cobble grid. It is busy
and mechanical. On E02 the paving:
- comes in **irregular patches**, around the well, along the main routes and in front of shops;
- leaves open dirt showing between patches;
- thins out at its edges into loose stones, as your Year 0 well paving already does.

Use the Year 0 well-paving style everywhere. Cover about 35–50 % of the square in Year 2, not
about 90 %. Keep the stones' tone and joints as light as in Year 0.

If the paved area comes from gameplay data rather than the dressing, change only the drawn
dressing and leave the gameplay data untouched. Report what you found.

## 3. Warehouse wing

In the look-dev frame, the third building (the warehouse) has a side wing whose roof includes a
plain cream panel with no line work. Next to it is a large blank, dark-lined triangle. Give it
the same drawn shingle or board treatment as the main roof, or the gable-end planking, whichever
the geometry is.

## 4. Small Year 0 polish (only if it costs nothing elsewhere)

The thatch's lit front is still a little brighter and yellower than E05. You may lower its value
by about 5 %.

## Self-check

Render:
- the look-dev frame at stages 0, 1 and 2;
- District Y0, Y1 (`--stage=1`) and Y2;
- the Decay frame;
- a Y2 roof pair at 1× and 2× against the sheets.

Keep Year 0 visually unchanged; diff it against round 4. Keep the metrics and perf within targets
for all years.

Append a "Round 5" section to `look_v2_report.md`. In your final message, list what changed and what
still differs.
