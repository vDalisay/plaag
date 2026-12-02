# Town liveliness pass (2026-12-01)

## What the user said

> I find the map to be a bit "empty" and dull looking. It's just sand and some
> houses and doesn't look lively at all. Please add more models from the
> medieval era to make it look and feel more alive. And better ground
> texture, paths etc.

Baseline frames (seed 43, before this pass): `before_prospect.png` and
`before_endless.png` in this folder. What they show:

- **Ground:** the ground is a flat sand `PlaneMesh`. The streets are large
  uniform fields of identical cobbles with hard edges, and they cover most
  of the frame. There is no dirt, no wear, no mud, no grass, no kerbs or
  gutters, and nothing marks where people walk.
- **Props:**
  - Between the houses there are only a few crates, barrels and carts, and
    each street has one torch.
  - Nothing tells you this is a medieval town in 1347 where people live,
    trade, keep animals, launder, build, pray and bury their dead.
  - The empty sand around the lots reads as unfinished.

## Goal

The town should read at a glance as a lived-in, cramped medieval town, still
in the signed-off ink-on-parchment look (ADR 0002,
`docs/adr/0002-concept-sheet-art-direction.md`, and the concept sheets it
names). It applies to both modes that use the chunk town, **Prospect** and
**Endless**, through `scripts/town/chunk.gd`, `scripts/town/kit_builder.gd`
and `scripts/world/ground_scatter.gd`. If a shared change (the ground shader,
the scatter, new kit props) also improves the classic Candle District
(`scripts/game/district.gd`), that's welcome, but the chunk town comes first.

### 1. Ground and paths

- **Streets that look walked:**
  - packed-earth lanes with cart ruts;
  - cobbles mainly where a street is important (market, square, merchant
    row), with broken, sunken and missing setts;
  - cobble fields that fade into dirt at the edges instead of ending in a
    hard rectangle;
  - kerbs and gutters with a central drain where there are cobbles.
- **Off the streets:**
  - trodden footpaths between doors, wells and stalls;
  - mud and puddles near troughs and wells;
  - grass, weeds and nettle tufts along walls and in corners nobody walks;
  - straw and dung where animals are;
  - small kitchen gardens or vegetable plots behind houses.
- **Variety by theme.** The chunk themes (alley, square, market, churchyard,
  chapel, riverside, merchant_row) should each have their own ground
  character, e.g.:
  - churchyard: grass and graves;
  - riverside: wet mud and planks;
  - market: worn cobbles and spilled goods.
- **Detail that suits the camera.** Keep it subtle under the swarm. The rats
  and the people must stay the most readable things. Mind the sub-pixel
  shimmer note (`scripts/game/follow_camera.gd`; avoid thin, dense, fine
  detail that shimmers when the pixel-snapped camera moves).

### 2. More medieval models

Add a good batch of new kit props through the existing pipeline. A starting
list:

| Kind | Props |
|---|---|
| Trade and work | market stall with goods (fish, bread, cloth, pots), a butcher's block with hanging meat, a smithy anvil and quench tub, a cooper's barrels in progress, a loom or spinning wheel by a door, a sawpit or trestle with planks, scaffolding against a half-built wall |
| Daily life | a well with a bucket and rope (exists, use it more), laundry lines strung between houses, a woodpile, hay bales and a hay cart, sacks, a privy, washtubs, a rain barrel, benches, a stone horse trough, a hitching post |
| Animals | chickens, a pig in a pen, a goat, a dog, a tethered horse or donkey with a cart. Animals idle and peck in place; simple and cheap |
| Faith and plague | a wayside shrine or cross, candles at a doorstep, a plague cart with shrouded bodies, a boarded-up door with a painted cross, a pillory or stocks in the square |
| Town fabric | low stone walls, wattle fences around plots, gates, a market cross, hanging shop signs, lanterns, banners or pennants, small trees and shrubs, a cesspit grate |

Place them with intent, by theme and by building:
- a smithy's anvil by a workshop;
- laundry between neighbouring houses;
- animals in pens behind cottages;
- stalls in the market and the square.

Clusters with gaps read as life; even sprinkles read as noise.

### 3. Life and motion (cheap)

A few things that move or animate at low cost: laundry and banners in the
existing wind (`_bind_wind`), chickens pecking, smoke already exists. Keep it
small.

## Hard constraints

- **Pipeline and look:**
  - Follow `docs/dev/ink_model_contract.md` exactly: ≤ 800 triangles per prop,
    ≤ 4,000 per building, nothing thinner than 0.06 m, `<Surface>_<Swatch>`
    materials from the 17-swatch palette, line art in the base-colour
    texture.
  - Generate kit props with the Blender generators in `tools/blender/`
    (`kit_props.py` etc.; `docs/work/kit/README.md` has the commands and the
    audit) where you can. Procedural GDScript meshes are fine for simple
    pieces, as `town_props.gd` does.
  - The ink look is applied automatically (`scripts/style/ink_style.gd`).
- **Gameplay must not change:**
  - Decorative props must not block rats unless they are clearly an obstacle
    in the world. Use `solid=false` / `_market_detail` for dressing.
  - Solid props go only where they don't seal off doors, alleys or chokepoints.
    The NavField feeds the C++ Colony; keep doors reachable (see the clearance
    check in `docs/work/look/densify_report.md`).
  - Don't move houses or change lot layout, seeds or chunk bounds.
- **Performance:**
  - Endless streams one build stage per frame. Keep per-chunk cost small,
    batch with `MeshBatcher.merge`, and use MultiMesh for scatter.
  - Compare against the performance baseline in
    `docs/work/look/densify_report.md`; no frame-time regression beyond a few
    percent.
  - Pre-build new themes in Endless `_warm_furnishings`.
- **Godot rules:**
  - Read `docs/guidance/godot-tooling.md` and
    `docs/guidance/gameplay-verification.md` before launching Godot.
  - Use only the 4.6.3 executable (`GODOT_EXE`). Never use godot-mcp
    `run_project`, the editor or imports through godot-mcp.
  - Pass `--audio-driver Dummy` and an isolated `APPDATA`/`LOCALAPPDATA` under
    `builds/test-runs/`.
  - Never exclusive fullscreen: pass `-- --windowed`, or run headless.
  - Run at most two headless jobs at once and serialize rendered runs.
  - Import once after adding assets (`--headless --path . --editor --import`).
  - Other Godot processes (4.6.1, the user's) may be running. Never stop or
    touch them.
- **Scope:** don't touch the HUD (`scripts/ui/`), the beach tests, or
  `docs/work/hud/`. Don't commit.

## Verify

1. **Headless checks.** Run the affected checks
   (`./tests/run_tests.ps1 -Check run_checks`; see `docs/testing.md`) plus
   the kit audit.
2. **Rendered frames.** Take windowed shots at 1920x1080 with the same seed as
   the baseline, into this folder:
   - `after_prospect.png`:
     `scenes/modes/prospect/round.tscn -- --windowed --mode=prospect --seed=43 --no-hud --screenshot=...`
   - `after_endless.png`: the Endless round, seed 43.
   - Two or three more frames of other themes, e.g. `--lead-at=x,z` into a
     churchyard, a riverside and a market chunk.
3. **Self-review.** Crop and zoom. The town must read as lived-in, the ground
   must no longer be a flat sand plane with brick fields, and the rats and
   people must still read clearly.
4. **Report.** Write `REPORT.md` in this folder:
   - what you added;
   - before/after;
   - the triangle audit;
   - performance numbers;
   - the checks you ran;
   - anything still weak.
