# Astra review notes: final residuals

Read `docs/work/look/astra_brief_look_v2.md`, `astra_brief_densify.md`, `astra_notes_look_v2_r8.md`,
`astra_notes_densify_r1.md`, the Round 8 section of `look_v2_report.md` and `densify_report.md`.

All earlier scopes and hard limits still apply:
- no change to the play space, house slots, gameplay data, camera, scale, HUD or rigs;
- doors stay reachable and the nav grids stay identical;
- Year 0 roofs and materials stay pixel-identical, except where item 4 or 5 touches them;
- no git commits.

Close every residual difference your own reports listed. Each item has a measurable target.

1. **Slate front saturation.** E05's chapel front measures S .057, V .430; ours is S .101, V .425.
   Bring the front to S ≤ .07 with V within ±.02. The roof should still read as blue-grey slate,
   but no bluer than E05.
2. **Clay course regularity.** E05's inn rows vary in tile width, course height and joint offset.
   Measure the coefficient of variation of tile width and course spacing on E05 and on the game,
   using the 2× crops, and match E05 within about 20 %.
3. **Inn wing slopes.** On E05 the inn's right wing slope is clearly darker than its left. Ours are
   equal. Sample E05's two wing slopes and reproduce their value difference (within ±.03 V)
   through the stroke density on the shaded slope.
4. **Awning folds.** E02's shop awnings sag in broad, irregular folds: a few large soft catenary
   swags with fold lines radiating from the poles and fixing points, not regular vertical panels.
   Redraw the awning canvas (geometry sag and line art) that way for all three variants.
5. **Goods on counters.** E02's shopfronts show wares on raised wooden counters or trestles under
   the awning: loaves, baskets, produce. Give about half of the 18 fronts a small counter (one bay
   wide, at most about 0.9 m deep, against the wall, clear of the door) carrying wares. Use the
   existing stall wares or new small kit pieces drawn to the kit standard. Keep the 2.5 m wall
   strip limit, and keep doors reachable.

## Self-check

Re-render:
- `r8_y2_roofs_1x` and `r8_y2_roofs_2x`;
- `densify/r1_shopfronts_2x`;
- the Y0, Y1, Y2, Decay, NW and SE District frames.

Report every target above with the sheet value next to the game value.

Re-run the door reachability check, the nav-grid control, the Y0 and Y2 bot smoke runs, the kit
audit and perf.

Append a "Final residuals" section to `densify_report.md`. Delete any temporary copies. In your final
message, give each item a pass or fail with its numbers, and list anything that still differs.
