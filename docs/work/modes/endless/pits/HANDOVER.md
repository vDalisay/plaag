# Handover: the Plague Pits' streets

Branch `pitstreets` (worktree `C:\Users\Home\Documents\plaag-pitstreets`, cut from `horde`).
Opus lane: the Pits' ground, pits, planks and banks, pyres, graves, earth, props and hooks, in code and in the woodcut.
Not here: the Pits' townsfolk and Exterminators' own figures, the Inquisitor, the Pits' own buildings (the town's kit houses stand in).

## What a player sees

The Pits are rows of lanes of trodden earth, each with its houses and sheds at the back and a band of open pits in front, the pits' far bank beyond. Rows face the camera and away by turns, as the Harbour's do, so two pit bands face each other across one bank and two lanes meet back to back behind their houses.

A pit is a ragged black hole in the earth. Its corners have fallen in, its lip is broken by clods and spilt lime, and the wall the camera looks at is run with lime from the lip and gouged by spades, the cuts lifted out in bone. The dead lie on its floor: three to five shrouds side by side, head to foot by turns, one thrown askew on the row's end, others apart, a skull and a long bone. Planks cross the pits; banks of earth cross the pit band between the pits and at every street's ends.

| Street (`areas.gd PITS_STREETS`) | Known by |
|---|---|
| `lime_pits` | the gravediggers' yard: three lime pits, mounds of thrown earth with a spade left in one, lime sacks, barrows, the diggers' shed and tools |
| `great_pit` | one great pit the length of the street (23.6 x 6.8 m, 9 dead) with two planks; the dead-cart backed up to its lip, a laden bier |
| `pyre_ground` | two pyres burning on the pit band in black scorches, a cold one built on the far bank, a pit, a bier, a log pile |
| `charnel_row` | the charnel house (a warehouse stands in) with bones and skulls stacked at its door; two pits |
| `dead_carts` | two dead-carts in their ruts, a bier waiting, two pits |
| `pest_house` | the pest-house (the inn stands in), a lych-gate, seven graves fresh and old with crosses, stakes and rags, a shed, shrouds on a trestle, a pit |
| `pits_square` | no pits: three trenches cut across it with their spoil, the great pyre, the gibbet, the bell post, two graves |
| `pits_rite` (a rite's yard) | two pits, the lane's middle left open for the rite |

The houses are the town's kit houses (cottage, workshop, gabled houses, warehouse, inn), so roof cutaway, falling houses and Landmarks are the town's and work unchanged.

## Files

- `scripts/town/pits_kit.gd` (new): the cut pieces, built in code into one mesh per street side, in the Harbour kit's material and inks (`harbour_kit.gd` `Cut`).
  - The pit (`pit_outline`, `pit`, `_wall_cuts`, `_the_dead`, `shroud`, `lip`): its ragged mouth, black floor, tarred walls; on the wall facing the camera the lime run and spade cuts, lit by their own normal (`lit`, `lit_tri`, `lit_quad`: the sun's direction in the street's frame), so they print bone; the dead.
  - Earth (`heap`, `_heap_light`, `mound`, `grave`, `trench`): black heaps rising in rings, lit in one bone shape on the turn of the foot toward the sun.
  - Fire (`pyre`, `scorch`, `charred`): stacked logs with the dead on them, a black ragged scorch with ash blown off it.
  - Timber and props: planks with sleepers, the lych-gate and the shed (board roofs, `_roof`), the bell post, the gibbet, dead-cart, bier, barrow, sacks, spade, mattock, crosses, stakes, bone stacks, skulls.
- `scripts/town/pits_chunk.gd` (new): one Pits street.
  - `design()` is the table of layouts. `pits_plan()` throws the street's theme as the town does; the facing is by row.
  - The cut is cached per kind and facing (`_cut_of`); the ground mesh per kind (`_ground_mesh`: the town's paper pigment as trodden earth, the pits' mouths clipped out of it a metre's square at a time).
  - The pits' walls (`_add_pit_walls`), the pyres' flames and lights (`_light_pyres`), the hooks the round reads (below).
- `scripts/modes/endless/round.gd`: `pits_ground` (set from `Areas.ground_kit_of(area_id) == "pits"`), `_new_chunk()`, the Pits' furnishings pre-cut while loading, `square_cell` and `street_kind_at` for the Pits, and the hooks.
- `scripts/modes/endless/areas.gd`: `PITS_STREETS`; the Pits entry's `ground_kit` and `streets` lines.
- `scripts/modes/endless/lean.gd`: the run's leaning in the Pits' own streets (Brood: charnel row, Carrion: great pit, Contagion: pest-house, Frenzy: pyre ground, Glutton: dead-carts).
- `scripts/modes/endless/pits_film.gd`, `probe.gd`: `--endless-probe --pits-film [--pits-tour] [--area=pits]` is the film; `--pits-perf` measures the frame.
- `scripts/modes/endless/check_areas.gd`: the Pits' checks (below).

Nothing in `bosses/` changed; `squares.gd` needed no edit (it keeps blockers flagged `water`).

## Nav

- An open pit is a wall to everything that moves:
  - The pit's rect, less the planks' gaps (2.1 m open; the drawn plank is 1.8 m), is cut into rectangles (`PitsChunk.open_of`).
  - Each rectangle, shrunk 0.2 m a side, is a box blocker 0.8 m high flagged `water` and `pit`. It goes into the Colony's field (which the Crowd's walk also reads) and into physics, which stops the Lead Rat and the townsfolk.
  - Because it is flagged `water`, a Square and a falling house leave it standing (the Harbour's seams).
- The drawn mouth lies inside the rect, 0.04 to 0.62 m in (corners fallen in, teeth). The wall stands 0.2 m in. So along a straight lip the wall and the black meet; at a deep tooth a rat may stand a little over the black.
- Banks: every pit stands at least 1.6 m from its street's ends and from its neighbours, so a bank of earth crosses the pit band at every seam and between pits.
- Squares: `square_cell` gives the Pits the Harbour's rule: a Square takes a back-to-back seam, whole ground with its houses cleared and the pits 17 m off at its north and south.
- The pits' square has no pits. Its three trenches are drawn only and walkable; they are not the Gravedigger Captain's.
- The Gravedigger Captain's trenches are his dynamic blockers as before. Beside a pit he may cut across a plank's lane end, and his own pocket rule (`would_seal_pocket`) refuses the far end that would shut the Lead Rat on the plank; the check proves both.
- The Bell's seal: the ring's middle lands on open ground; penitents stand only where the field is open, so where the ring runs over a pit, the pit is the seal.

## Hooks for the next lanes (round.gd, over the streets that stand)

All return empty (or null) outside the Pits.

- `pits() -> Array[Dictionary]`: the open pits. `{"rect" (Rect2, the whole pit; its wall stands 0.2 m inside it), "poly" (the ragged mouth the eye sees, x and z, inside the rect), "open" (Rect2s of the rect less its planks), "planks" ([{"a" on the lane's side, "b" on the far bank}]), "depth", "street", "cell"}`.
- `pit_edge(p: Vector3) -> Dictionary`: the point of a pit's rect nearest `p`. `{"at", "out" (unit, from the lip into the pit), "distance", "inside" (p over the rect, planks included), "cell"}`.
- `is_in_pit(p: Vector3) -> bool`: true over an open pit; false on a plank or a bank.
- `pyres() -> Array[Vector3]`: the pyres standing, burning or cold, on the ground. `pyre_info()` tells them whole: `{"at", "burning", "radius" (of the scorch), "cell"}`. A Square that clears a street takes its pyres with it (none are listed there).
- `pits_trenches() -> Array[Dictionary]`: the trenches cut across the pits' square, as segments at ground level: `{"a", "b", "width", "cell"}`.
- `pits_square_cell(p: Vector3) -> Variant`: the cell of the pits' square street standing nearest `p`, or null. It is not `square_cell`: `square_cell(cell, ahead)` is where an Exterminators' Square may straddle four streets (any seam where two lanes meet back to back); `pits_square_cell` finds the street kind `pits_square`, the Inquisitor's square with its trenches and great pyre.
- Shared with the Harbour: `street_kind_at(cell)`, `square_cell(cell, ahead)`.

For the Corpse-bearers: carry the dead to `pit_edge(p).at`, and tip them in at `at + out * 1.0` (over the black, walled).
For the Pit Watch and the Bone-Burner: `pyre_info()` with `"burning"`.
For the Inquisitor: `pits_square_cell()`, then `pits_trenches()` in that cell for Ward II's fire.

## Checks

Added to `check_areas.gd`, which runs with `--areas-check`. With `--area=pits` it runs the Pits section once its streets and field stand:
- The Pits stand on their own street kinds.
- Every pit's ragged mouth lies inside its walls' rect.
- 51 points over open pits: all shut in the Colony's field, all walled in physics, all known to `is_in_pit`, all put back on the earth by `resolve_xy`.
- All 8 planks open end to end; all 18 banks beside the pits cross the pit band.
- The Gravedigger Captain beside a pit, the Lead Rat on a plank: he may cut across the plank's lane end, he may not cut its far end too (a pocket rejection), and the trench he chooses next never shuts the Lead Rat in.
- A Square opened over the Pits lies on open ground, at least 6 m from a pit, and leaves the pits by it shut.
- The Bell of Saint Roch lands at 15:00, seals on open ground, its penitents chain the ring on the earth (24 of 24, none in a pit).

Results (on `pitstreets`; each judged by its own lines):

| Run | Result |
|---|---|
| `--endless-check --areas-check --area=pits --seed=43` (the Pits section) | ENDLESS_AREAS checks=21 failed=0 |
| `--endless-check --seed=43` | ENDLESS_FLOW checks=253 failed=0 |
| `--endless-check --seed=57` | ENDLESS_FLOW checks=253 failed=0 |
| `--endless-check --areas-check --seed=43` | ENDLESS_AREAS checks=49 failed=0 |
| `--pits-folk-check --area=pits` | ENDLESS_PITS_FOLK checks=14 failed=0 |
| `--pits-hunt-check --area=pits` | ENDLESS_PITS_HUNT checks=30 failed=0 |
| quick suite | CHECKS_QUICK checks=138 failures=0 |

The Pits section's lines:
- PITS_STREETS: 9 streets standing; of 10 pits, the 9 inside the field were checked and all 9 mouths lie inside their walls; holes 51 (shut, walled, known and back all 51); planks 8/8; banks 18/18.
- PITS_TRENCH: the first cut true, the second false (pocket), the next true, sealed false.
- PITS_BELL: the square at (70, -14), the ring at (47, -14), penitents 24/24, none in a pit.

The town and the Harbour are unchanged:
- The fork point `ec3c4a37` was run the same way: flow 43 gave 253 checks with 1 failed (the known Evolutions flake, "Black Fog joins the Bites"), and flow 57 gave 253 with 0 failed.
- With the numbers stripped, its flow 43 lines and this branch's are the same, line for line.
- The Harbour's `HARBOUR_STREETS` lines, printed by the flow and areas runs, match the Harbour handover's. Water, quay, decks and planks are 77/77, 80/80, 6/6 and 12/12 on seed 43, and 71/71, 89/90, 8/8 and 16/16 on seed 57.
- Every run printed only the known `Parameter "material" is null` noise.

The three Pits runs above were run again on the last art change (`6a9d5da5`: one lime pool to a pit, the heaps' light kept low). Their lines were the same.

## Frame cost

`--endless-probe --pits-perf` (probe.gd), seed 43, 61 Adults about the Lead Rat. Each run measures two shots, rendered off screen:
- `game`: the game camera, about 390 frames;
- `wide55`: the 55 m wide shot, about 260 frames.

Town is the town's streets; Pits is the Pits' own streets with the same seed and swarm. frame_ms is held by vsync at about 15.4 ms in every run, so the measures are the GPU's time (the median of its frames) and the CPU's render time. At 1920 the GPU's time jumps between about 1.7 and 3.5 ms from one run to the next in both areas (its clocks), so five pairs were run there.

| Shot | Town GPU ms | Pits GPU ms | Pits against town | Draws town / Pits | Primitives town / Pits | CPU ms town / Pits |
|---|---|---|---|---|---|---|
| 1920x1080 game (5 pairs) | 3.12 mean, 3.42 median (1.78 to 3.61) | 2.73 mean, 3.24 median (1.72 to 3.54) | -12% mean, -5% median | 953-982 / 656-700 | 367k / 288-298k | 0.68-0.75 / 0.52-0.54 |
| 1920x1080 wide55 (5 pairs) | 4.62 mean, 4.38 median | 4.24 mean, 4.24 median | -8% mean, -3% median | 1327 / 817-827 | 954k / 578-582k | 1.20-1.38 / 0.69-0.70 |
| 3440x1440 game (2 pairs) | 5.43 | 5.42 | -0.2% | 1071-1080 / 766 | 423k / 344k | 0.74-0.78 / 0.57 |
| 3440x1440 wide55 (2 pairs) | 5.36 | 5.44 | +1.6% | 1489 / 899 | 1075k / 633k | 1.36-1.45 / 0.78 |

The Pits cost no more than the town; the brief allows 10% more. They draw fewer, larger meshes: one cut mesh per street side, and one ground mesh per kind. A burning pyre has one shadowless `FireLight.fire`, and no street has more than two burning (the pyre ground; the square has its great pyre).
The two 1920 pairs before the last art change and the three after it agree; that change only took geometry away (one lime pool to a pit, smaller lit shapes on the heaps).

## Films

In `films/`, at 3440x1440 (`_3440_`) and 1920x1080 (`_1920_`), seed 43, rendered off screen:
- `--endless-probe --pits-film --area=pits` (`pits_film.gd`);
- add `--pits-tour` for one shot of each street kind (3440 only).

`before_*` is the fork point's Pits (`ec3c4a37`: the town's streets standing in, no hooks); `after_*` is this branch.

| Shot | What it shows |
|---|---|
| `wide55`, `wide34` | the wide shots: rows of pits, banks and lanes |
| `street23` | one street at play distance |
| `edge13`, `edge_close` | a pit's edge at 13 m: the ragged mouth, the lime and spade cuts on the far wall, the dead |
| `pyre13` | the pyre ground: two pyres burning in their scorches |
| `swarm_plank`, `swarm_plank13` | 49 rats crossing a pit on a plank |
| `swarm_bank`, `swarm_bank34` | the swarm crossing the pit band on a bank |
| `pits_square23` | the Pits' square: trenches and spoil, the great pyre, the gibbet, the bell post |
| `folk13` | the swarm on the Pits' townsfolk in a lane (in Rage) |
| `work_trench13` | the Gravedigger Captain marking a trench beside a pit and the pest-house's graves |
| `square34` | the Gravedigger Captain's Square opened over the Pits: open ground, its houses cleared |
| `street_<kind>` | the tour: `lime_pits`, `great_pit`, `pyre_ground`, `charnel_row`, `dead_carts`, `pest_house`, `pits_square` |

The before shots are `wide55`, `wide34`, `street23`, `swarm_ready`, `swarm_street34`, `folk13`, `work_trench13` and `square34`. The town has no pit, plank or pyre to film.

## Art (woodcut)

- Each piece was cropped and judged at full 3440x1440.
- The sun comes from the screen's lower left (`district.gd`: -50, -45), so a face that looks at the camera or to the left is lit. The cuts that must print bone carry that direction as their normal (`lit`), whatever their geometry; everything else is black or tarred and prints black.
- What was cut away after looking:
  - a stone ring round each pit, now a ragged mouth with fallen corners, clods and spilt lime;
  - lime and spade cuts on the far wall that printed grey, now lit by their own normal;
  - the dead laid out like a table, now a row head to foot with one thrown askew;
  - a bright quad at a fallen corner, now left out of the wall's run;
  - mud and ash halos washed into the ground (a smear), now cut pieces: lime spills on the lip, a black ragged scorch with ash blown off it;
  - a grey star of a scorch;
  - heaps printing as hollow grey rings (the earth's ink too light), now black;
  - the light on heaps, in turn: a crest sliver (read as a bean), strokes hung from it (a jaw), ribs across it (teeth), slivers along it (faces); now one bone shape on the turn of the foot toward the sun, fattest at the sun's end and dying into black (kept low on the foot: drawn up the whole near slope, it printed a ring);
  - two lime pools above a row of shrouds (a skull's face), now one pool to a pit;
  - roofs as boxes, now board slopes with gouges and a broken band under the ridge.
- The page is black where the pits are. The large bone shapes are the lime, the planks, the shrouds and the flames' hearts.

## Weak spots

- **Art:**
  - Long spoil heaps along the trenches can still read a little like upturned boats.
  - Away from the lantern's pool the earth and the heaps print grey-hatched rather than black.
  - The flames print grey and bone, not red: the page has no colour for them (ADR 0008).
- **Pits:**
  - The wall is the pit's rect, the black its ragged mouth. At a deep tooth or a fallen corner, a rat can stand a little over the black.
  - `pit_edge` measures to the rect, not to the drawn mouth.
  - Beside a plank, the pit's halves are plain black with no dead in the plank's shadow.
- **Streets:**
  - Some lanes are sparse: `dead_carts` and the rite's yard are mostly earth and pits.
  - The town's kit houses stand in for the charnel house, the pest-house and the diggers' hut (see below).
  - The bell post has no roof.
  - `squares.pave_ahead` lays the town's paving as a stand-in under a street not yet built. In the Pits that stand-in shows for a moment, without pits, before the street stands.
- **Squares and the road:**
  - A Square opened over the Pits clears the pyres and graves with the houses, but keeps the pits and their lime. They are walls flagged `water`, as the Harbour's are.
  - The Harbour still ends the road. A player reaches the Pits only by `--area=pits` until the Pits' end boss exists and the Harbour's `next` names them (areas.gd; not this lane's lines).

## Art needed later (Opus)

The town's kit houses stand in for these. Each should keep the kit's door, roof cutaway and fall (a kit house's parts), seen from the 62 degree camera, sun at the lower left:
- The charnel house: a long low stone house about 10 x 6 m, eaves 3 m, its gable end on the lane with a bone-stacked window (skulls in rows behind a grille), a black door low in the long side with the bone stacks at it (`charnel_row`, today a warehouse).
- The pest-house: a lazaretto about 14 x 6 m, one storey, shuttered windows with a red plague cross on the door, a lean-to on its back (`pest_house`, today an inn).
- The gravediggers' hut: about 5 x 4 m, boarded, a turf roof, spades and a ladder against it, a lime bin by the door (`lime_pits`, today a cottage and a workshop).
- A tall lime kiln or bone-house chimney (one per few streets) to give the wide shot one high mark of its own.
- The Inquisitor's fire along the square's trenches (his lane), and the Corpse-bearers tipping a body into a pit (their lane), as drawings of those figures.


## Opus review (2026-12-08)

Merged into horde as is, after looking at the films at full size and rerunning the checks there.
- **What works.** The pits read as the burial ground at once: big black mouths with lime lips, shrouded dead on the floor, planks resting on both banks, graves with their crosses. The wide shot is unlike the town and unlike the Harbour.
- **Weakest piece: the pyres' flames.** They are smooth bone teardrops, and at 13 m they look like bulbs rather than fire. Recut them as tongues with ink between them, with the shared enemy fire (`FirePatch`), which has the opposite fault: black tongues that read as stones.
- **Next.** The Pits' end boss (the sealed Inquisitor) is being built now on `pits_trenches()`. Walk on from the Harbour to the Pits waits for him.