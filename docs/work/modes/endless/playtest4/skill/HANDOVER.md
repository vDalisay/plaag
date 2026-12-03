# SKILL lane: handover

## Done

- Skill `woodcut-art` (`SKILL.md`, `figures.md`, `effects.md`, `ui.md`, `review.md`, `examples.md`), force-added because `.claude/` is ignored, as the other project skills are. AGENTS.md, scripts and docs AGENTS.md and the animation guidance send every agent to it.
- `hand_against_hand.jpg`: top row rejected, bottom row loved, with shares counted inside hand outlines (in the skill).

## Large flat roofs

Not Astra's. The same slab is in the playtest 1 sheet `town/bosses_close_r7.jpg`. They are the merchant row's fronts (`chunk.gd`, `warm_merchant_front`): a bought kit roof whose texture `medieval_assets.gd` `_harmonize_mat` drops, and whose faint normal map the ink shader does not read. One flat colour lands in the middle of the grey tier, so only the kit's creases show, and those go at wide views. `wide_street.gd` (37caa30) draws the same mesh and material; it takes no tile line away.

Fixed in Endless only: the batched roof gets UVs along the ridge and slope once per Year stage, and the existing slate drawing with near-black lines (`_slated`, `_slate_ink`). One texture, no new draw call. **Not seen on screen**: no merchant row came by in the film (seed 43). By the page's tone thresholds lines come out about 80 % black on solid grey. Look at one first.

Same trap waiting: `Tile_BLUE` and `Tile_STONE` (gabled houses, Year stages 1 and 2) have grey ink on a grey wash. Endless shows stage 0 only, where they are shingles. Small lean-tos and the hipped roofs over wells are plain too.

## What the crowd lost

| Commit | Lost |
|---|---|
| a3405cb | Mesh detail levels cut from the standing pose only, shared by every pose and by the dead. At 45 m a level may move a point 1 px (4 cm): brims, hands, straps and hems collapse, and other poses stretch |
| 37caa30 | From 36 m of view: crowd drawn 24 times a second instead of 60; townsfolk drawn from the batch (idle, walk, run); ground straw and scraps, lamp pools and torch sticks hidden; sun shadows in one split, so coarser |
| e311326 | No drawing. Uniform writes batched |
| 59225fb | No drawing. Takes back a packed trial |
| de2bb6d | Fallen rats and the dead keep their last drawing while nothing changes; no shape lost |

Fixed: `lod_bias` 3 on the living, 1.5 on the dead (`crowd_figures.gd`), so a level may move a point a third of a pixel. **Left**, because each buys speed that was measured: 24 Hz drawing and one shadow split, and what hides at 36 m. If wanted back, try the straw and scraps first; with the new zoom (34 m at 100 rats) the limit now falls early in a run, so 45 may suit better than 36.

## Numbers and limits

- `--endless-check` passes. Two rendered runs, not one: the first lacked `--town-probe` and saved no pictures.
- GPU median 2.1 ms (437 people at peak, 301 in view) and 1.7 ms. Frame rate read 57 in both with a median of 16 ms, most likely a 60 Hz cap or the other lanes' load, so **90 fps is not shown**, and there is no before/after of the `lod_bias`. Measure it with the machine free; set the bias back to 1 if it costs.

## Hooks in others' files

`scripts/town/chunk.gd`, `scripts/world/medieval_assets.gd` (`roof_slates`), `scripts/modes/endless/crowd_figures.gd` (`_batch`).
