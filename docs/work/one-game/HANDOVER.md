# One game: handover (2026-12-04)

Branch `one-game` in the `plaag-p3-glutton` worktree, from `horde` at 5452939 (tagged `pre-one-game-removal`). Plaag is now one game, Endless; the decision is docs/adr/0007-plaag-is-one-game.md. Nothing was pushed.

## Commits

| Commit | What |
| --- | --- |
| 771c46c | Delete Prospect |
| d1c33be | Delete Candle, and the Run.mode branches of shared code |
| 6fd2f7a | A loop film (`--menu-film=loop`) through the whole game |
| 770fa45 | Fix: the merchant fronts' slate check still read the dropped mode flag |
| a2fbfea | Glossary, ADR 0007, README and guidance |
| this one | This handover |

## What was removed

- **Prospect** (771c46c): `scenes/modes/prospect`, `scripts/modes/prospect`, `data/prospect`. 140 files deleted (129 without `.uid`), 2,457 lines out, 7 in.
- **Candle** (d1c33be): 77 files deleted (61 without `.uid`), 6,708 lines in deleted files; 9,246 lines out and 368 in, counting the edits. Deleted:
  - the Scroll Map, the Upgrade Tree and the Year cutscene (scenes and scripts);
  - the Year table and its entry type;
  - `data/upgrades/` (36 Upgrade Tree nodes) and the node type;
  - the Candle config;
  - `data/districts/merchant.tres`;
  - the HUD Candle (`hud_candle.gd`) and the Candle pause menu (`pause_menu.gd`);
  - the old District bosses `plague_doctor` and `rat_catcher` (scene and script; Endless has its own under `scenes/modes/endless`);
  - the Outcry's ambient, Decay and wind debris (`scripts/world/ambient.gd`, `decay.gd`, `wind_debris.gd`, `shaders/ink/wind_scrap.gdshader`);
  - the Candle check (`check_candle`);
  - the unregistered legacy suite `tests/run_tests.gd`.
- **Total from the tag to the handover:** 217 files deleted, 284 files changed, about 11,800 lines out and 580 in.
- **In code that stayed:**
  - `district.gd` lost about 1,200 lines that only its own `_ready` reached. Endless's `chunk_round.gd` replaces that `_ready`: the slums and merchant builders, decoration, layout store, ambient, townsfolk, scraps, the spawner setup, and the `--raid-test`, `--hide-test`, `--kill-house`, `--fill`, `--knock-test` and `--no-residents` flags.
  - `run.gd` went from 629 non-empty lines to 157. It lost `mode` and `select_mode`, the Year, Districts, levels, best Rounds, layouts, the map and tree hooks, and the signals.
  - `RoundDirector` lost the Candle timer, the Outcry and the Year.
  - `Spawner` lost the Year table and the Outcry fallback.
  - `Townsperson` and `Cat` lost the Year's speed, wind-up and Hygiene.
  - `results_panel.gd` lost the Outcry rows, the Year block, the Best Round seal and the next-District note.
  - `hud.gd` lost the Candle, the Outcry tally and the District text.
  - `hud_marks.gd` lost the Outcry tally.
  - `DistrictDef` shrank to `id` and `exterminator_scene`.
  - Every `Run.mode` check lost its dead side, in: `infection_component`, `weapon_component`, `contact`, `colony`, `game_feel`, `lead_rat`, `chunk`, `kit_builder`, `tree_meshes`, `hud`, `hud_marks`, `world_overlay`, `vfx`, `vfx_areas`, `vfx_recipes` and `menu_film`.
  - `contact.gd` asked `run.get("mode") == "endless"` duck-typed. It now asks only that the Run exists. Without that, the Endless touch attacks would have silently switched off.
  - Every `Run.select_mode("endless")` call is gone, from the title, the Nest, `meta` and the Endless round.

## What was kept, and why

- **Code names that outlived their words.** `scripts/game/district.gd`, `scenes/game/district.tscn`, `DistrictDef`, `data/districts/slums.tres`, `round.gd`, `RoundDirector`, `Run.finish_round`/`start_round`/`round_seed` all still carry their old names. Endless builds on all of them, and renaming them would touch every scene and probe for no change in behaviour. ADR 0007 says they name parts of Endless.
- **The save.** `Run` reads and writes the same `user://plaag_endless.cfg`, at the same SAVE_VERSION 2 and with the same `[mode] progress` key, so the Nest ranks and the Church's tally carry over.
  - Keys of the old games in that file (year, district, levels, beaten, best_stats and others) are ignored and dropped at the next save.
  - `plaag_run.cfg` (Candle) and `plaag_prospect.cfg` are never read.
  - A save of another version is wiped, as before.
- **The spawner's seed base** stays 1424 (77 + the old Year 1347), so seeded runs spawn as before.
- **The date line "Year of Our Lord 1347"** stays on the HUD title card and the results subtitle. Endless always showed it, and it is a date on the page, not the Year mechanic.
- **What Endless showed before and no longer does:**
  - the results' "THE YEAR / The Year holds at 1347" block;
  - the Best Round seal, which could appear after the first Endless run that beat an Exterminator.

  Both are Year or District mechanics.
- **Endless behaviour is otherwise unchanged.** For Endless, every removed branch was the Candle side of a `Run.mode` check, and the Year 1347 slums row held only defaults (speed 1, wind-up 1, Hygiene 0). Endless's `upgrades_dir` pointed at a folder that never existed, so `Run.stat()` always returned the base stats.
- **`scripts/vfx/gorge_vignette.gd`** stays, because the Endless `gorge_mouth.gd` extends it.
- **Shared art and shaders are untouched.** This includes the page shader's Decay uniforms, the church and site `candle` props (real candles) and the `tally` stamps. No art was made or changed.
- **`native/`** is untouched. Nothing there was Candle- or Prospect-only.
- **`docs/work/`** notes stay as history.
- **The Candle-era plans and contracts** (`docs/game_concept.md`, both build plans, `docs/dev/*`) now open with a dated note that they are history. ADR 0001 is marked superseded.

## Docs

- **GLOSSARY.md:**
  - The intro now describes Endless.
  - **Run** is the term for one game; **Endless** is "the game".
  - A **Retired** list holds Candle, Round, District, Scroll Map, Upgrade Tree, Year, Outcry, Decay, Carry-over, Hygiene and Prospect.
  - Feed, Bite, Miasma, Vigilance, Exterminator, Guard, Scraps and Abomination no longer mention the old games.
- **ADR 0007** is new: Plaag is one game, and the tag `pre-one-game-removal` is the old version.
- **AGENTS.md** gained one sentence.
- **README.md** has a new game section.
- **docs/guidance/woodcut-animation.md** lost the Burning Candle row and the gorging mouth's non-Endless line.
- **The woodcut-art skill's `ui.md`** no longer lists the candle among HUD marks.
- **The test runner's check list** (`quick = run_checks`, plus `endless` and `import`) never named the old modes and is unchanged.

## Checks run (all through `tests/run_tests.ps1`, pwsh 7)

- **Import** (`-Check import`): PASS, with no missing-resource or parse errors in the log. Run after every checkout.
- **Quick suite:** PASS (`run_checks`).
- **`--endless-check`:** seed 43 PASS and seed 57 PASS, each with `ENDLESS_FLOW checks=41 failed=0`.
  - The first try on seed 43 failed on a parse error in `chunk.gd` (`kept.y`, the old mode flag folded into a key). It was fixed in 770fa45.
- **Whole-project compile:** every `.gd` under the project was loaded once headless, through a throwaway film mode that was not committed. All compiled except `scripts/game/colony_rat.gd`.
  - That file is an orphan nothing loads, it is unchanged since the tag, and it already failed to parse there.
- **Rendered loop:** `-Check endless -Rendered -Arguments --endless-probe,--menu-film=loop,--seed=43` ran on the hidden desktop. PASS, `MENU_FILM ok=true`. The film:
  - loads an older Endless save holding the Year, District, levels and best-Round keys, and checks that the wallet and Nest ranks survive;
  - opens the title, presses Play and plays 6 s with the Lead Rat kept alive;
  - opens ESC, arms and confirms End the run;
  - waits for the results, tallies them and presses Continue;
  - checks that the Nest opens, that the run was counted and saved (and the save has no `year` key), and that Back returns to the title.
- **Pictures I looked at** are in `builds/test-runs/20261204-152911-66444-940207c2/endless/loop_*.jpg`:
  - the title;
  - the run, with the health mark, Colony count and Blight tail, and no Candle;
  - the gnawed ESC half, then "End the run?";
  - the results: "Endless · Year of Our Lord 1347", the Endless rows, earnings and wallet;
  - the Nest with 40 Bones;
  - the title again.
- **A/B on the tag:** the same film with `--loop-mortal` was run on `pre-one-game-removal`. The idle Lead Rat dies there after 5.7 s of play too, at seed 43, so the quick death without `--god` is not a regression.
- **Final grep** for prospect, candle, district, scroll map, upgrade tree, year, YearEntry, `Run.mode` and `select_mode`, outside docs/work and the marked history. What is left is intentional:
  - the Retired list and ADR text;
  - the save note in `run.gd`, the seed note in `spawner.gd`, the date line, and the old-save fixture in the loop film;
  - code names (district, DistrictDef);
  - real candles in the church and site art;
  - "district" used as a plain word for the town in comments.
- **Logs:** my run folders were deleted, keeping only the loop pictures above.
- **`playgame.bat`** is unchanged and still launches the project's main scene, the title.

## Left for later

- **`scripts/game/colony_rat.gd`** is an orphan with a parse error it already had at the tag. It is a candidate for deletion with the other old orphans: `vine_border.gd`, `colony_rat.*`, `lookdev.*`, `model_gallery.*`, `main.gd`/`demo_town.gd` and `hud_film.gd`, which is loaded by a string.
- **Dead code left as harmless:**
  - `vfx.gd` still has a `_paved_all` that nothing sets now (it was the merchant District's);
  - `tree_meshes.gd` still has its non-calm branch inside `_build`;
  - `AreaSheet.set_endless()` is now always called with true;
  - `district_decor.gd` and `ground_scatter.gd` still take a `style` argument that is always "slums".

  Each could be folded away in a later tidy.
- **Dev tools now get the Endless side** of the removed checks. These are scenes that never called `select_mode` (the VFX film, lookdev): they used to see the Candle side.
- **Renaming** district/round/DistrictDef to Endless words would be a separate, mechanical change if wanted.
