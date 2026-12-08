# Handover: the Harbour's boats go down, and every Area's Exterminator has an announce page

Branch `hull` (worktree `C:\Users\Home\Documents\plaag-hull`, cut from `horde` at `e1963d5d`). An Opus code lane did the work from the brief Opus (the director) set for a Neon lane. No art was made: the boat going down uses the existing hull, moved, tilted and darkened with the ink surface's existing blotches, and the eight announce pages are stand-ins built from the existing HUD heads. What is to be drawn is under "Art needed".

## What a player meets

### A burnt boat goes down

The Quarantine Master's deck fire burns for 7.5 s, as before.
- **While it burns.** The boat's hull chars: the ink surface's blotches (`plague`) grow over its wood, and the wood darkens, over the whole 7.5 s.
- **When it burns out.** The boat goes down where it burned.
  - `list` (1.5 s): it rocks once, then the stern settles 8° and the hull heels 15° with its near side (the camera's side) down, sinking 0.45 m. Smoke rises from it as it starts. From the first moment the water inside its waterline opens: the foam keeps only a faint line along where the hull met the water, so the hull goes down into water rather than through a solid shape.
  - `gone` (2 s): it heels on to 26° and trims to 16° as it goes under, faster as it goes. At 78% of the way a ring of bone (the WAVE area mark) spreads over the place, and the boat's waterline leaves the foam. Then the boat is hidden.
- **It stays gone.** A boat that went down stays gone for the rest of the Area. It is never set alight again, and when its street is built again (after being unloaded) it is not built.
- **A fire put out before it burns through** (the Master beaten, or gone) leaves the boat moored and as charred as it got. Only a fire that burns out sends a boat down.

### The rule for the burnt deck's nav

**The deck was never closed, so it stays open, and the hull is a picture only.**
- No part of the deck fire, from the mark through the 7.5 s burn to its end, ever put a blocker on the deck or its gangplanks. It sends a "BurningBoat" danger zone to the Colony for as long as it burns, and the zone is retired when the fire burns out. The deck rect stays in the street's walk list, so the water walls (`open_water`) leave it open, and so does `is_open_water`.
- So after a boat has gone down, its deck and its gangplanks are as open as they were before the fire. The swarm, the Lead Rat and the townsfolk may still stand on the deck's rect over the water where the boat was.
- **Rats on the deck as it goes down** keep today's behaviour: the wounds stop when the fire burns out (the danger zone and the dwell wounds end with it), so a rat that stands on the deck while the boat lists and goes under is unharmed. It stays standing where it was, now over the water.
- The cog's mast keeps its post blocker (0.44 m) after the cog has gone, as before; it stands where the mast was.

### Every Area's Exterminator has an announce page

All eight Exterminators outside the town lacked one: the Quarantine Master and the Net-Caster (Harbour); the Fumigator, the Gravedigger Captain and the Bone-Burner (Plague Pits); the Field-Burner, the Mother of Cats and the Rat-Knotter (Countryside).
- Each now has a page in `announce` PLATES, keyed by its `dress_kind()` as the town's are. It is wired the same way: `plates.gd` calls `announce.arrive(kind, title, boss, card)` when the boss is presented.
- **The page is a stand-in** (`announce/stand_in.gd`): the head plate at the size of the page. A black sheet; his HUD head (`portraits.gd`) struck on big, past its stop and still, with a jolt; rays of the hunter's ink breaking out behind it; his name under it. It tears down the middle and the halves fall away. It lasts 2.6 s (tear at 2.24 s; the reduced-motion print is the drawing at 1.5 s).
- The head is his own for the Harbour's two. For the other six it is the head their stand-in figure wears (`figure.gd` STAND_IN): the Fumigator and the Mother of Cats the Plague Doctor's, the Gravedigger Captain and the Field-Burner the Executioner's, the Bone-Burner and the Rat-Knotter the Rat-catcher's.
- Each kind has a small file of its own (`announce/quarantine_master.gd` and the rest), so its own page can replace the stand-in one at a time.
- As before, the card alone is shown when announcements are off, when headless, and under `--endless-check`.

## Files

- `scripts/town/harbour_boat.gd` (new): a moored boat as a node. Its pivot is at the boat's middle on the waterline. Its child `Hull` holds the boat's own mesh, cut in the street's frame, so at rest it stands exactly where the waterside mesh had it, with the same local coordinates and the same origin: the same look. It has the stages `moored`, `list`, `gone`, the char and the sinking.
- `scripts/town/harbour_chunk.gd`:
  - Each boat is cut into a mesh of its own (hull, deck, cargo, rig and its mooring lines), with the same random numbers in the same order as before.
  - Its gangplanks stay in the waterside mesh with the stone.
  - `_build_waterside` hangs the boats under the `Harbour` node.
  - `boat_list()` gives each boat its `index` and `stage`.
  - New: `boat_node()` and `boat_stage()`.
  - The water mesh is cached per gone and sinking boats too. A gone boat's waterline leaves the foam; a sinking boat's waterline is kept only as a ring (`_water_of`, `_refresh_basin`).
  - The nav (`_add_water_walls`, `open_water`, the walk rects) is unchanged.
- `scripts/town/harbour_kit.gd`: `water()` takes `rings`, outlines whose foam is measured to their edge only, so the water inside them is open water.
- `scripts/modes/endless/round.gd`:
  - `boat_fates`, per Area: street, boat → {stage, char}.
  - `boat_node()`, `boat_fates_of()`, `char_boat()`, `quench_boat()` and `sink_boat()`.
  - `boats()` documents `index` and `stage`.
- `scripts/modes/endless/bosses/quarantine_master.gd`:
  - Only a moored boat is chosen or set alight.
  - The pending and burning entries carry their boat.
  - Ignition chars the hull over the burn. A burn-out sinks the boat (counted in `boats_sunk`). Any other end of the fire quenches the char.
- `scripts/modes/endless/announce/stand_in.gd` (new) and eight kind files (new). `announcer.gd` PLATES gains the eight. `film.gd` TITLES gains them too, with the card's head taken from the page's HEAD.
- `scripts/modes/endless/check_harbour_hunt.gd`: seven checks added (below).
- `scripts/modes/endless/harbour_hunt_film.gd`: `--harbour-sink-film`. `probe.gd` lets that flag start the same film node (one line).

## Decisions taken without asking

- **A fire put out early leaves the boat afloat.** Only a burn-out sinks a boat. The Master beaten, gone, or his Ward ending while he leaves all quench the fire, and the boat keeps the char it got.
- **A gone boat stays in `boats()`** with `stage` "gone", because its deck rect is still in the nav. Nothing targets it.
- **The mooring lines go down with the boat**, because they are cut into its mesh. The gangplanks stay with the stone.
- **The ring is the existing WAVE area mark**, which spreads outward. It stands in for a ring of water closing over the place.
- **The water opens inside the waterline from the start of the list**, not when the boat is gone. While the water still counted the hull as solid, its foam filled the hull's old outline, and bright streaks showed through the hull as it went under (film 1).
- **The brief's "about 4 x 1.6 m" is the rowing boat.** Only the lighters (9 x 3.4 m) and the cogs (12 x 4.6 m) have a deck that can burn, so the art sizes below are theirs.

## Checks (on `hull` after merging horde at `245361ec`)

Every endless run below is `./tests/run_tests.ps1 -Check endless -TimeoutSeconds 1800 -LockWaitSeconds 600 -Arguments @(...)`, called through `pwsh -NoProfile -Command`.

| Arguments | Result |
| --- | --- |
| `--endless-check --area=harbour --harbour-hunt-check --seed=43` | `ENDLESS_HARBOUR_HUNT checks=35 failed=0` (28 before this lane). `HARBOUR_BOATS boats=20 nodes=20 in_place=20`. `HARBOUR_HULL charred_mid_burn=0.33 stages=["moored", "list", "gone"] listed=gone fate=gone sunk=1 refused_again=true deck_before=[true, true, true] deck_after=[true, true, true] rat_on_deck_unharmed=true`. `ANNOUNCE_PAGES kinds=12 missing=[] blank=[] arrived=["quarantine_master", "net_caster"]` |
| `--endless-check --area=harbour --harbour-folk-check --seed=43` | `ENDLESS_HARBOUR_FOLK checks=14 failed=0` |
| `--endless-check --areas-check --seed=43` | `ENDLESS_AREAS checks=50 failed=0`; `HARBOUR_STREETS ... decks=6/6 planks=12/12` |
| `--endless-check --areas-check --area=countryside --seed=43` | `ENDLESS_AREAS checks=46 failed=0` |
| `--endless-check --seed=57` | `ENDLESS_FLOW checks=293 failed=0` |
| `--endless-check --seed=43`, three runs | `ENDLESS_FLOW checks=293`. The first run had 3 failures (the Cordon trio in `check_pressure`) and the second had 2 (Inquisitor end's chain and Cherub end's late strike). The third had 0. |
| the quick suite, `./tests/run_tests.ps1 -LockWaitSeconds 600` | `CHECKS_QUICK checks=138 failures=0` |
| `--endless-probe --area=harbour --seed=43 --limit=25` (the build time) | `STREET_BUILD total_ms=1507 chunks_ms=1040`, against `1550` / `1052` on `e1963d5d` before this lane. It is no slower, within the noise of one run each. |
| `--endless-probe --dodge --seed=43 --limit=900` | PASS, no errors. The Lead Rat dies in minute 9 (15,693 kills). |
| `--endless-probe --dodge --seed=44 --limit=900` | PASS, no errors. The Lead Rat is alive at 15:00 (21,246 kills). |
| `--endless-probe --dodge --seed=45 --limit=900` | PASS, no errors. The Lead Rat dies in minute 11 (20,679 kills). |

**The runner marks the full checks FAIL even at 293 / 0.** The cause is the dummy renderer's `Parameter "material" is null` (`material_get_instance_shader_parameters`). On seeds 43 and 57 it prints 3 to 9 times in the town, at about 170 s, before the Harbour is built.

**That error and the seed 43 flakes are on horde too:**
- Today's `--endless-check` runs in the main checkout and in the steady lane show the same `material` lines, 3 to 13 a run.
- Those runs also have the same 0 to 3 town checks failing. The steady lane is on those.
- This lane changes no town code. Under `--endless-check` the new pages fall back to the card, as the town's do.

## Film

`--endless-probe --area=harbour --harbour-sink-film --seed=43`, rendered with `-Rendered -Resolution 3440x1440 -TimeoutSeconds 600` on the hidden desktop: `HARBOUR_HUNT_FILM ok=true`. The film:
- holds the camera on the boat the Master sets alight (a lighter);
- lets it burn out;
- shoots the stages, each pose printed as `HARBOUR_SINK_SHOT`: s0 moored; s1 burning (charred 0.27); s2 charred (0.94); s3 and s4 list (heel 14.5°, trim 7.9°, drop 0.44 m); s5 and s6 gone; s7 ring; s8 after; s9 wide.

The frames kept are in `films/hull/`:
- `harbour_hunt_sink_s0_moored`, `s2_charred`, `s4_list`, `s6_gone_late`, `s7_ring` and `s9_wide`, all `_3440x1440.jpg`;
- two of the stand-in pages from `--endless-probe --god --seed=43 --announce-film=quarantine_master,net_caster,fumigator,gravedigger_captain,bone_burner,cut --announce-times=0.3,0.9,1.5,2.35` (rendered, 3440x1440): `announce_quarantine_master_1500` and `announce_bone_burner_1500`. Each stand-in page costs 4 to 10 ms to cut in full (`ANNOUNCE_CUT`), with frames at 17.8 ms at worst while it plays.

**What the film shows:**
- **Moored and charred.** At rest the boat looks as it did before. Mid-burn the fire tokens cover the deck. Burnt through, the hull is grey with black blotches.
- **The list.** It reads: the stern goes under first, and the near side drops.
- **Gone.** The hull sinks into open black water, and only a faint line of foam is left where it lay.
- **After.** A ring of bone spreads over the place. In the wide shot the gangplanks lead to nothing.

## Weak spots

- **The mooring lines** tilt and sink with the hull, so during the list they run down into the water rather than parting.
- **Rats can stand on the water** over a gone boat's deck: the deck stays in the nav (the rule above). The swarm and the townsfolk can walk there.
- **The gangplanks lead to nothing** once the boat is gone.
- **The char is grey and black on black water**, so a charred hull is quieter from the game camera than a fresh one.
- **The ring spreads; it does not close.** It is the WAVE mark, a stand-in.
- **The heel is shallow from the camera.** The stern trim and the drop carry the list more than the 15° heel does.
- **A gone cog's mast post** (0.44 m) still blocks where the mast stood, as before.
- **Six of the stand-in pages wear a town Exterminator's head.** The Pits' and the Countryside's Exterminators read as the Plague Doctor, the Executioner or the Rat-catcher until their own heads are drawn.
- **A gone boat staying gone after its street is rebuilt** is checked through `boat_fates` and `_fates()`. No check unloads and rebuilds the street.
- **A boat shares the street's material until it chars.** The first char gives it a copy of its own, one per boat that burns. At the list its `mottle` wash is set to 0, because `object_wash` hashes the node's position and would flicker as the boat moves.

## Art needed (Opus)

**The boat going down.** For each of the lighter (9 x 3.4 m) and the cog (12 x 4.6 m, a stern castle at +x, mast 7.6 m), on the woodcut surface:
1. **list**: the stern down about 8°, the near side down 15°, the waterline cutting across the hull, with broken and charred planks at the stern;
2. **gone**: the bow alone above the water, tipped up to about 16°, with the mast (on the cog) leaning over;
3. **charred deck planks**: broken, black with bone edges, two or three of them floating free (about 1.5 x 0.3 m each) to drift where the boat went down for a few seconds.

**The water.**
4. **A closing water ring**: a ring that draws in over the place. It is about 1.2 times the boat's length across, and closes in about 0.6 s, to replace the WAVE mark.
5. **Parted mooring lines**: two rope ends, about 1 to 2 m, hanging from the bollards once the boat has gone.
6. **A gangplank to nothing**: its far end broken off and hanging. It is as wide as today's (2.1 m of walk) and as long as the gap from the stone to the deck.

**The eight announce pages.** Each is a full page like the town's (the page is 720 tall; about 3.2 s, the tear at 2.84 s), drawn as its own `draw` / `pieces` / `away` in its file under `announce/`:
7. the Quarantine Master;
8. the Net-Caster;
9. the Fumigator;
10. the Gravedigger Captain;
11. the Bone-Burner;
12. the Field-Burner;
13. the Mother of Cats;
14. the Rat-Knotter.

**HUD heads** (`bosses/portraits.gd` HEADS) for the six without their own:
15. the Fumigator;
16. the Gravedigger Captain;
17. the Bone-Burner;
18. the Field-Burner;
19. the Mother of Cats;
20. the Rat-Knotter.

Each page's `HEAD` then names its own.
