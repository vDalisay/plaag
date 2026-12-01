# Astra notes: wind/cloth round 1 (Opus review)

Plaag is a Godot 4.6.3 game at `C:\Users\Home\Documents\plaag`. Godot is at
`C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe`.
Read `docs/work/look/cloth_wind_report.md` and `docs/work/look/water_report.md` first. This round
contains three small fixes. Change nothing else.

## 1. Trough water is too bright and saturated

I measured the blue pixels:
- The trough in `cloth_y0.png` has a median of **#7d96b5** at HSV saturation **0.32** and value
  0.71.
- The concept water in `docs/concept/E06b_street_details_topdown.webp`, `E06_street_details.webp`
  and `E02_market_square.webp` has a median of about **#626b7b** at saturation **0.18–0.19** and
  value about 0.48. It is a dark, grey, slate blue with pale broken strokes on top.

Fix: retune the trough's `Water_` material, or the `ink_water` parameters it uses, so that the
trough's body reads at a median of about **#606a7a–#6c7686**, with saturation ≤ 0.22. Keep the
pale stroke and ripple marks. They should be lighter than the body, but no brighter than about
#a3acb8.

Rules:
- Leave the well alone. Its dark water is right.
- Decay should still darken it further.
- Report the before and after medians, measured the same way: pixels with hue 0.52–0.68,
  saturation > 0.15 and RGB sum > 200, inside the trough rectangle.

## 2. Stall cloth folds look angular

The stall canopies use a coarser grid than the laundry, so the broad folds facet at close range.
Fix:
- Subdivide the stall cloth meshes enough that a gust fold reads as a smooth curve at the 2×
  close-up, about the laundry's density.
- Or smooth the deformation itself (lower-frequency displacement across the panel and
  interpolated normals).

Constraints:
- Keep the pin weights. The frame edges must stay fixed.
- Keep the 12 fps stepping.
- Re-export through `tools/blender/kit_*.py` if the meshes change, and re-run `kit_review.py`.

## 3. Laundry strip framing

`cloth_motion_laundry_{calm,gust}.png` barely shows a sheet. The frame is mostly stone and a
house edge, so I can't judge the laundry motion. Re-capture both strips with a sheet centred and
filling about half the frame, from the same gameplay-pitch diagnostic view.

## Verify

- Re-capture:
  - `cloth_y0.png` and `cloth_y2.png`;
  - `cloth_motion_stall_gust.png` and `cloth_motion_laundry_{calm,gust}.png`;
  - a 2× crop of the trough before and after, saved as `docs/work/look/trough_pair_2x.png`.
- Check that all 18 doors are still reachable in both Years, and that the nav hash is unchanged.
- Perf: no other Godot game should be running. Check `Get-Process Godot*`. If any Godot process
  that isn't yours is running, **do not close it**; just note it. Run Y0 at 1,500 followers,
  3 runs, median. It must stay within 5% of the 152 fps / 1.879 ms in `cloth_wind_report.md`.
- Append a "Round 1 fixes" section to `cloth_wind_report.md`. Delete temporary files.
- No git commits.
