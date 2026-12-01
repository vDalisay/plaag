# Astra brief: dress the Market Square toward E02 (densify)

Plaag is a Godot 4.6.3 game at `C:\Users\Home\Documents\plaag`. Blender 4.4 is at
`C:/Program Files/Blender Foundation/Blender 4.4/blender.exe` (run it with `--background
--python-exit-code 1 --python <script>`). Godot is at
`C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe`.

The look pass (`docs/work/look/look_plan_v2.md` and `look_v2_report.md`, rounds 1–8) is approved:
materials, ink, paper and props now match E05 and E06b. The user has decided to **keep the 62°
camera** and close the remaining gap to `docs/concept/E02_market_square.webp` by **densifying the
square**. In E02:
- the square is enclosed and lived-in;
- buildings are packed tightly with no empty gaps;
- every shopfront carries an awning, a hanging sign, sacks, baskets, barrels or crates;
- trees and bushes fill the corners;
- carts, benches and the notice board sit at the edges;
- more roofs show behind the front row.

Read these first:
- `docs/concept/E02_market_square.webp` and `E07_market_square_plan.png`, at full resolution;
- `docs/adr/0002-concept-sheet-art-direction.md` and `docs/dev/ink_model_contract.md`;
- `docs/work/kit/README.md` and `tools/blender/kit_*.py`;
- `scripts/game/district.gd`, in particular `_build_market_square`, `_place_kit_house`,
  `_kit_prop` and `_slum_house_specs`;
- `scripts/game/district_decor.gd`.

## What to do

1. **Shopfronts.** Give the houses facing the square shopfront dressing as on E02:
   - a canvas awning over the door or window (plain, striped or coloured; new kit pieces drawn to
     the approved kit standard);
   - hanging signs on brackets (the existing bread and tankard signs, plus one or two new ones);
   - goods at the door: sacks, baskets, barrels, crates, a bench.
   Vary them per house, so no two fronts are identical.
2. **Close the gaps.** Fill the gaps between neighbouring houses with low pieces: a lean-to shed,
   a stone or wattle wall with a gate, a woodpile, or a bush, so the rows read as continuous
   street fronts.
3. **Back rows.** Add a second row of roofs behind the top and bottom house rows, outside the
   playable rectangle (`bounds`). Use the existing kit houses at the current Year's roof, with no
   gameplay body (no `_add_house_body`, no door, no townsfolk). They exist only to be seen at the
   screen edges when the camera reaches the district edge. Keep their cost low: no colliders, and
   shadows only if they are cheap.
4. **Greenery.** Put trees and bushes in the corners and in a few gaps, plus grass tufts and
   flowers or weeds at wall bases, as on E02 and E06b. New kit bushes or shrubs are allowed.
5. **Edge dressing.** Add a handcart with goods, a second notice board or a hay pile, and a few
   more barrel or crate clusters along the edges, never in the open centre.

New kit props go through the existing Blender kit generators (`tools/blender/kit_props.py`,
`kit_generate.py`). They must meet the approved kit standard and pass
`tools/blender/kit_review.py --audit-only`.

## Hard limits (gameplay must not change)

- **Open space.** Keep the open play space of the square and the streets as it is. New pieces sit
  within about 2.5 m of a house wall, a fence or the outer edge, or outside `bounds`. Nothing new
  goes in the central open area or across streets and paths.
- **Collision.** Anything solid inside `bounds` must be small, placed against walls, and must not
  block a door, a path, a townsfolk route or the rat colony's movement. When in doubt, make it
  non-solid (`solid = false`).
- **House slots.** Do not move or remove house slots, the well, stalls, drains, fences or
  grain spots. Do not change `_slum_house_specs`, gameplay data, the camera, scale, HUD, rigs or
  shaders.
- **Code.** Write only in `district.gd` (the market-square dressing functions and new helpers),
  `district_decor.gd` (dressing only), `tools/blender/kit_*.py`, `Assets/kit/` and
  `docs/work/look/`.
- **No git commits.**

## Verify

- **Renders.** District Y0, Y1 (`--stage=1`) and Y2 (`--stage=2`) at the default start, the
  `--decay=1` frame, and a frame with the camera panned to the top-left and bottom-right edges.
  Compare each with E02.
- **Smoke run.** Run the bot (`--bot --god --start-colony=250`) for at least 90 seconds in Y0 and
  Y2. Check the log for errors, rats or townsfolk stuck on new pieces, and doors still reachable.
- **Perf.** Three interleaved runs each at `--start-colony=1` and 1500, Y0 and Y2. Stay within 10 %
  of the Round 8 medians in `look_v2_report.md`.
- **Report.** Write `docs/work/look/densify_report.md` with before and after frames beside E02,
  the list of pieces added, the perf table and what still differs. Delete any temporary copies.
