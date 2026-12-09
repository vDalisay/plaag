# The Shire (2026-12-09)

Built from docs/plan/shire.md (decision docs/adr/0011). Branch `claude/shire-30aa96`, started at bd38c37a. Art and code by Opus. Not merged into horde.

## What was built

- **The Shire scene**, `scenes/modes/endless/shire.tscn` with `scripts/modes/endless/shire/shire.gd`. It has the district's own nodes (environment, sun, follow camera with the page overlay in four inks), the real Endless Lead Rat with its woodcut figure and crown, and the real Colony sim (`shire_colony.gd`, Endless's colony whose Surge has the gnawed threshold as its one target). No enemies.
- **The land**, `shire_land.gd`: the Countryside's own field streets (`field_chunk.gd`), five by three, hand-set and the same every visit. Open streets are their ground alone, so thresholds can stand in the open. This table holds every place's door, landing spot and patch. Names, steps, Exterminators and order still come only from `areas.gd` ROAD.
- **The thresholds**, cut as 3D blocks in `shire_marks.gd`, every one facing the camera:
  - Town: a town wall with merlons, two towers, an arch with a boarded door, roofs behind and a spire.
  - Harbour: a tarred net-shed with lit weatherboards and a boarded door, nets, coil, anchor, black water with a jetty, and a moored boat with its mast.
  - Plague Pits: a lych-gate with gates of pales, low walls, rows of graves, a burning pyre with smoke and fire light, and a mound.
  - Countryside: a field gate in a hedge, with stubble and stooks behind.
  - Nest: a burrow mouth in a bank, with a bone-lit lip, roots and spoil with bones.
  - Starstone: a red stone (its face printed in our red) in a ring of seven black standing stones, one of them fallen.
  - Each leaf (door, pales, rails, root plug, stone) is drawn in 4 gnawed stages.
- **The black page**, `shire_page.gd`: torn black chips over every unreached patch and round the land's edge, lifted over the hedges, with bone gouges along the edge. A reveal cuts one patch away chip by chip, nearest the walked land first, each chip jerked up and thrown over two drawings (12 a second, no fade). Reduced motion takes it away in four drawings. Unreached patches are walled for the Lead Rat and the Colony.
- **The plate**, `shire_plate.gd`: the picker's bone-window leaf. It shows the name, "Step N   Best m:ss" and the Exterminators' stamps in the window. The Nest shows Bones, the Starstone the Telling. Under it, in plain grey, "hold Surge to gnaw through". It rises in 4 drawings, sinks the same way and jolts with each bite.
- **Bite**: hold Surge within reach of a door. The Colony packs round it, door dust and nibbles fly, the leaf breaks in stages, and after 1.5 s it bursts (boss break, camera shake). Let go or walk off and the damage heals over 1 s. Through an Area, `Run.start_in(id)` starts a fresh run there through the loading screen (`carry = {area_id, fresh}`, so round.gd starts that Area at its step with only the Nest's boosts). Through the burrow, `Run.open_nest()`. Through the Starstone, the Telling with `story_after = "shire"`.
- **Flow changes**:
  - The title is now Play, Settings and Quit. The first Play ever is still the Telling, then a Town run; every later Play opens the Shire.
  - The results' Continue and the Nest's Play/Back go to the Shire.
  - The Lead Rat lands in front of the threshold it left from.
  - ESC on the Shire goes to the title.
  - `story.gd` knows `"shire"`.
  - `menu_film.gd` follows the new title.
- **Save** (`run.gd`): `[run] shire_revealed`, `[run] shire_at` and `[run] area_bests` (best seconds per Area, for every Area from the one a run started in to the one it reached). `Run.started_in` is kept in memory.
- **Flags**:
  - `--shire` opens it from the title.
  - `--shire-reached=<id>` makes that Area the furthest reached for the launch (the Areas before it count as already revealed).
  - `--shire-reveal` plays the furthest Area's reveal again.
  - `--shire-check` and `--shire-film=<names>` are the check and the film.
  - `--rats=<n>` sets the swarm size.
  - Run-starting flags (`--area=`, `--endless-*`) still skip the title and the Shire.
  - Runner route: `-Check shire`.

## Tuned defaults

| What | Plan default | Built |
|---|---|---|
| Land | about 120 × 80 m | 140 × 84 m (five by three 28 m field streets) |
| Camera | the run's 100-rat view, 34 m | 34 m (`least_view`). The view may go 4 m past the edge, and 12 m to the north, so a threshold on the north edge stands mid-picture |
| Swarm | 30 rats | 30 (`START_RATS`, `--rats=`) |
| Plate near | 6 m | 6 m (`PLATE_NEAR`) |
| Bite reach | none given | 3.4 m from the door (`BITE_NEAR`) |
| Gnaw | 1.5 s (owner) | 1.5 s; heals over 1 s; measured 1.53 s at 30 fps |
| Reveal | about 2.5 s, skippable | 0.6 s camera turn + 1.6 s cut + 0.3 s hold + 0.6 s turn back, about 3.1 s. Any key, mouse or pad press finishes it |
| Save keys | as named | `[run] shire_revealed`, `[run] shire_at`, `[run] area_bests` |

## Verification

All runs used `tests/run_tests.ps1` with Godot 4.6.3 console, `-LockWaitSeconds 600`; rendered runs on the hidden desktop.

- `-Check import`: PASS (83 s).
- Quick suite (`run_checks`): PASS.
- `-Check shire --shire-check --shire-reached=pits --shire-reveal`: PASS 0 failures, 11 s. It checks:
  - Thresholds are shown exactly for the reached Areas, and the unreached patches lie under the page.
  - The Pits reveal plays, a key press finishes it, and it is saved; no reveal is left over, and none plays on the next visit.
  - Surge in the open gnaws nothing.
  - The plate near the Pits door is the Pits'.
  - Surge on the Pits door gnaws it through in 1.53 s, then the round opens with `area_id = pits` and `area_step = 2`, and `shire_at = pits`.
  - `Run.open_shire()` (the results' way home) lands the rat in front of the Pits.
  - Biting the burrow opens the Nest, and the Nest's Back lands the rat in front of the burrow.
- `-Check shire --shire-check` on a fresh save (Town only): PASS. `--shire-reached=countryside`: PASS.
- Films, `--shire-film=start,land,plate,bite --shire-reached=pits` and `--shire-film=reveal --shire-reached=pits --shire-reveal`, rendered at 1920x1080 and 3440x1440: PASS, no errors. Sheets and key stills are in `docs/work/shire/` (`sheet_1920.jpg`, `sheet_3440.jpg`, `sheet_reveal_*.jpg`).
- Menu films through `-Check endless -Rendered --endless-probe --menu-film=<name> --seed=43`, all `MENU_FILM ok=true`:
  - `loop` (42 s): an older save, the title, Play, the run, ESC, End, the results, then Continue goes back to the Shire, with the run counted and saved.
  - `title` (34 s): the three entries, Settings, and Play opens the Shire.
  - `story` (200 s): the first Play tells the cold open, then the run.

## What is left

- **The user's own look and playtest.** Not done yet: the thresholds, page, plate and land are first cuts, reviewed only by me on the sheets.
  - The Nest's bank reads flat in grey.
  - The Town's door is small inside its arch at 34 m.
  - At the door, the swarm covers most of the leaf; that is how biting looks.
- The **Abbey** patch stays black page with no threshold until its streets exist (plan).
- The **Countryside** threshold was only seen in a headless check (`--shire-reached=countryside`), not filmed.
- The **Starstone → Telling → Shire** path relies on `story.gd`'s new `"shire"` branch and was not filmed.
- The film's stand-ins move the Lead Rat and its Colony across the land at once (`_stand_at`). Walking there with the keys was not filmed.
- The plate's Exterminator stamps for the Pits and Harbour are the existing stamps; nothing new was drawn for them.
