# Handover: the Harbour's streets

Branch `harbour` (worktree `C:\Users\Home\Documents\plaag-harbour`, cut from `horde` at `bc03569b`).
Opus lane: the Harbour's ground, water, quays, gangplanks, moored boats and buildings, in code and in the woodcut.
Not here: the Harbour's townsfolk (the dockers lane), the Quarantine Master, the Net-Caster, the Plague Pits.

## What a player sees

The Harbour is rows of quays along black basins. Every street is a strip of quay with its buildings at the back and a basin in front of them, with a mole on the far side of the basin. Rows face the camera and away by turns. Two basins therefore meet across one mole, and two quays meet back to back behind their buildings. A basin runs on into the next street along its row, unless that street is the harbour square, where the basin ends at a landing with steps.

| Street (`areas.gd HARBOUR_STREETS`) | Known by |
|---|---|
| `quay` | a lighter moored with gangplanks to the quay and to the mole, a fishing boat and a skiff; the tavern sign |
| `wharf` | a cog with a castle and a mast, a timber jetty across the basin, warehouse and grain sacks |
| `warehouses` | two warehouses with hoists, a treadwheel crane on the quay's edge, a lighter |
| `boatyard` | a hull on stocks (stern ceiled black, frames standing in pairs, bare at the bow), a slipway into the basin, timber stacks, a jetty |
| `fish_market` | fish boards, racks and stalls on the quay, landing steps down to the water, two fishing boats and a lighter |
| `net_lofts` | nets hung to dry, coils, an anchor, shipped oars, a lighter |
| `harbour_square` | no water: open ground with the shrine, the well, a stall, the notice post, the stocks and the pennon; the basins on either side end at it |
| `quay_rite` (a rite's yard) | a quay with its middle left open for the rite |

The houses are the town's kit houses: warehouse, cottage, gabled houses, inn and workshop, with a hoist or a sign added. They stand in as warehouses, lofts and a tavern, so roof cutaway, falling houses and Landmarks are the town's, and they work unchanged.

Every basin can be crossed somewhere in every street except the square, over gangplanks and decks, a jetty, or the mole.

## Files

- `scripts/town/harbour_kit.gd` (new): the cut pieces, all built in code as one mesh per street side.
  - The quay's edge: coping with broken corners, one grey course, black joints.
  - Bollards, ropes, coils, crates, nets, an anchor, oars, timber stacks, the crane.
  - The hull (`hull`, `half`, `reach`): pointed, bluff or transom plans with sheer, black sides with bone laps, and an optional deck.
  - Gangplanks, jetties, landings.
  - The water mesh, whose vertex colour carries the distance to the stone and the decks.
- `scripts/town/harbour_chunk.gd` (new): one Harbour street.
  - `design()` is the table of layouts.
  - The cut is cached per kind and facing (`_cut_of`).
  - Water walls are `_add_water_walls`.
  - The hooks the round reads (below).
- `shaders/ink/ink_water.gdshader`: a Harbour branch, chosen by vertex `COLOR.b < .5`. The town's canals write 1.0, so they are untouched.
  - Black water, with a few long tapered slivers in bone and grey that drift slowly.
  - A broken lap line along the stone and one further out.
- `scripts/modes/endless/round.gd`:
  - `harbour` (set from `Areas.ground_kit_of(area_id) == "harbour"`) and `_new_chunk()`.
  - The Harbour's furnishings are pre-cut while loading.
  - The hooks: `harbour_runs`, `square_cell`, `street_kind_at`, `water_edge`, `quays`, `boats`, `is_open_water`.
- `scripts/town/chunk_round.gd`, `chunk.gd`: the `_new_chunk()` and `wander_spot()` seams (the town returns what it did before).
- `scripts/modes/endless/bosses/squares.gd`:
  - In the Harbour, a Square takes a quay-to-quay seam (`square_cell`).
  - A Square never clears the water walls.
- `scripts/modes/endless/fallen_house.gd`: a falling house never opens the water.
- `scripts/game/nav_field.gd`: blockers flagged `push_z` push out along z only (see Nav). No town blocker carries the flag.
- `scripts/modes/endless/areas.gd`, `lean.gd`: the Harbour's street list. The run's leaning doubles the Harbour's own streets (Brood: net lofts, Carrion: fish market, Contagion: wharf, Frenzy: quay, Glutton: warehouses).
- `scripts/modes/endless/harbour_film.gd`, `probe.gd`:
  - `--endless-probe --harbour-film [--harbour-tour] [--area=harbour]` is the film.
  - `--harbour-perf` measures the frame cost.
- `scripts/modes/endless/check_areas.gd`: the Harbour's checks (below).

## Nav

- Open water is a wall to everything that moves:
  - The basin, less the decks, planks and jetties, is cut into rectangles (`HarbourChunk.open_water`).
  - Each rectangle is a box blocker flagged `water`. It goes into the Colony's field, which the Crowd's walk also reads, and into physics as a static box 0.8 m high, which stops the Lead Rat and the townsfolk.
  - Mooring posts in the water are blockers too.
- The water is cut in strips between decks and planks. A strip's shortest way out was often sideways into the next strip, which left `resolve_xy` points (and rats) standing on water. Water blockers now push along z only, so a push always ends on the quay, the mole, a plank or a deck. This also keeps the Living Tide's leaps and goals (`resolve_xy`) out of the basins.
- Decks (`walk` rectangles, 0.9 of the hull's beam in), gangplanks (2.1 m open; the drawn plank is 1.8 m) and jetties are left open.
- Squares keep the water. The Square's rect (56 x 40) at a quay-to-quay seam has 34 m of stone between the basins, so 3 m of water stays at its north and south edges. Gates and Crowd Bands find stone as they did.
- The Bell's seal:
  - The Bell lands on its Square, which is 17 m from water each way.
  - The ring centres on the Square, or near the Lead Rat when the Lead Rat is far from it (`sealed_fight._ring_aim`, shared with the town). Either way its middle is dry.
  - The ring (17-26 m) runs out over the basins. Penitents stand only where the field is open (`_build_ring_kit` already skips blocked spots), so where the ring is over water, the water is the seal.
  - The tolls run out over the water as drawn rings.

## Hooks for the next lanes (round.gd, over the streets that stand)

- `water_edge(p: Vector3) -> Dictionary`: the nearest open-water edge.
  - Returns `{"at", "out" (unit, towards the water), "distance", "kind" ("lip" quay wall, "mole" mole wall, "end" a basin's end), "cell"}`.
  - Empty where no water stands.
- `quays() -> Array[Dictionary]`: the quay edges as segments, `{"a", "b", "out", "kind", "cell"}`.
- `boats() -> Array[Dictionary]`: the moored boats, `{"at", "yaw", "half" (half length, half beam), "kind" ("lighter", "cog", "fisher", "rowing"), "gangplanks" ([{"a" on the stone, "b" on the deck, "to" "lip"/"mole"}]), "cell"}`.
  - Boats one may board (lighters, cogs) also carry `"deck"` (a world Rect2 one may stand in).
- `is_open_water(p: Vector3) -> bool`: true over open water; false on decks, planks and jetties.
- `street_kind_at(cell)`, `harbour_runs(to, from)`, `square_cell(cell, ahead)`.

For the Net-Caster:
- To drown a rat, haul it to `water_edge(p).at + out * 1.5`. That point is over water and walled. Put it back with `resolve_xy`, which lands it on the stone.

For the Quarantine Master:
- `quays()` "lip" segments are the quay walls, which can be chained into pens.
- `boats()` with `"deck"` are the boats rats can be aboard. The deck rect gives the fire's footprint.
- Nothing in the street remembers a boat on fire yet. Its art and state are for that lane.

## Checks

Added to `check_areas.gd`, which runs inside `--endless-check` and with `--areas-check`. It runs after Walk on into the Harbour, once its streets and field stand:
- The Harbour stands on its own street kinds.
- 77 points 1.6 m out from every quay edge over open water:
  - all are shut in the Colony's field;
  - all are walled in physics;
  - all `resolve_xy` back onto land or a deck.
- 80 points 1.6 m behind the edges stay open on the quay.
- All 6 decks and all 12 gangplanks standing are open end to end.
- When the Bell lands:
  - its Square lies on stone 17 m from water;
  - its seal closes on dry stone;
  - its penitents stand on stone only (12 of 24 in the check: the ring closed near the Lead Rat, 4.5 m from a quay).

Results, on the final commit:
- `--endless-check --areas-check --seed=43`: `ENDLESS_AREAS checks=31 failed=0`.
- `--endless-check --seed=43`: `ENDLESS_FLOW checks=235 failed=0`.
- `--endless-check --seed=57`: `ENDLESS_FLOW checks=235 failed=0`. In the Harbour on this seed:
  - 71 of 71 water points shut and walled, and all 71 put back on land;
  - 89 of 90 quay points open;
  - 8 of 8 decks and 16 of 16 gangplanks open.
- Quick suite: `CHECKS_QUICK checks=138 failures=0`.

Notes on these runs:
- On both seeds the runner marks the run FAIL only for the known headless `Parameter "material" is null`, which is horde's.
- Earlier runs on seed 43 twice failed "Black Lightning leaps the Runners", with different numbers each time. The fork point `bc03569b` fails it too (225 checks, 1 failed): a timing flake older than this lane.
- The town's log matches the fork point's line for line, except for the two `HARBOUR_` lines (compared with the numbers stripped).

The town is unchanged on seeds 43 and 57:
- No town blocker carries `water` or `push_z`.
- `square_cell` returns the town's cell.
- `_new_chunk()` and `wander_spot()` return what the town built before.
- `lean.streets()` adds the same town streets.
- Only `--area=harbour` and Walk on build Harbour streets.

## Frame cost

Measured with `--endless-probe --harbour-perf --seed=43` (with `--area=harbour` for the Harbour), rendered on the hidden desktop:
- 61 Adults.
- "game" is the game's own camera for 6 s; "wide55" is 55 m of street for 4 s.
- Values are medians of the GPU render ms. The whole frame is vsync-held at 15.4 ms in every run.

| | town | Harbour | |
|---|---|---|---|
| 1920x1080 game (two runs each) | 3.83, 3.41 (mean 3.62) | 3.39, 3.58 (mean 3.49) | -4% |
| 1920x1080 wide55 | 4.28, 5.07 (mean 4.68) | 4.94, 3.81 (mean 4.38) | -6% |
| 3440x1440 game | 5.43 | 5.44 | +0.2% |
| 3440x1440 wide55 | 5.32 | 5.43 | +2.2% |

The Harbour is also cheaper elsewhere:
- Draw calls: 980 against 705-741 at 1920 in the game view; 1489 against 1304 at 3440 wide.
- Primitives: 954k against 704k at 1920 wide.
- CPU render time: 0.72 against 0.56-0.63 ms.

The water shader is the one cost the town lacks. It runs only over basins, and the pieces cut away from the water make up for it. GPU timings vary by about 15% from run to run at 1920.

## Films

The films are in `docs/work/modes/endless/harbour/films/`:
- `before_*`: the town's stand-in, filmed first.
- `after_<size>_<tag>.jpg`: the Harbour, at 3440 and 1920, seed 43.

| Tag | Shows |
|---|---|
| `wide55`, `wide34` | the wide shots |
| `street23` | a quay street |
| `edge13`, `edge_close` | the water's edge |
| `boat13` | a moored lighter and its planks |
| `swarm_gangplank`, `swarm_deck` | 49 Adults crossing a gangplank onto a deck |
| `swarm_quay`, `swarm_quay34` | 50 running along a mole between two basins |
| `harbour_square23` | the harbour square |
| `mark_boatyard`, `mark_warehouses` | two of the streets' signatures |
| `square34` | an Exterminators' Square at a seam |

## Art (woodcut)

- Each piece was cropped and judged at full 3440x1440.
- What was cut away after looking:
  - flag grids and pale rectangles;
  - grey, busy water, now black with a few slivers;
  - oval boats, now pointed or transom plans with sheer;
  - a black-lens hull on the stocks, now frames;
  - net slits, now a lattice;
  - the slipway cage, now a ramp;
  - jetty rails;
  - the stocks' even rib cage, now pairs at uneven gaps with the stern ceiled black.
- The stone is bone with grey courses and black joints. The quay walls are the one grey course with bone arris chips.
- The water is the darkest thing on the page, so the quays and decks read as the large bone shapes.

## Weak spots

- The skiffs and fishing boats far from the lantern go grey. Their rim reads as an outline round the whole boat at 13 m.
- Lighters' decks are large pale shapes; at 55 m they read as pale ovals.
- The cog's castle is plain.
- The crates are plain boxes with three lid boards.
- The harbour square is furnished with town kit props. It reads as a market square rather than as the Harbour's.
- When the Square paves ahead (`squares.pave_ahead`), it lays the town's paving.
- The Square's rect takes 3 m of water at its north and south edges. The water stays and the waterside mesh stays, so nothing breaks, but a Square there is a little shallower than in the town.
- The Bell's ring can close near the Lead Rat by a quay, as it did in the check: half its penitents stood, and the water stood for the other half. The fight's own logic is unchanged and passed.
- The Drowned God's `_seat` is unchanged. Its eyes already avoid blocked ground, so they rise on the stone and the decks, not in the basins.
- The Harbour's Exterminators and townsfolk are still the town's (other lanes).

## Art needed later (Opus)

- The Harbour's own buildings: warehouses with loading doors, net lofts, the chandler's, the tavern. The town's kit houses stand in.
- A burning boat (for the Quarantine Master): fire on a deck and a hull going down.
