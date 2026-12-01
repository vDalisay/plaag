# Phase 1 integration

Each job owns its matching folder under `scripts/modes/`, `data/` and `scenes/modes/`. The entry scene is `round.tscn`, an instance of the existing District scene with the mode's `round.gd` attached. The title and `--mode=prospect` or `--mode=endless` use the same entry scene.

## Round and save configuration

Edit the mode's `config.tres`. The script for these resources is `scripts/data/mode_config.gd`.

| Field | Meaning |
| --- | --- |
| `round_scene` | Round entry point for the title, restart and next Round |
| `tree_scene`, `upgrades_dir` | Between-Round screen and directory of UpgradeNodeDef resources |
| `candle_seconds` | Base Candle in seconds. Zero selects the elapsed-time HUD. The Upgrade Tree adds its normal round-length effects to a positive base. |
| `end_reasons` | Accepted reasons for RoundDirector.end_round. Built-in events use `timer`, `lead_rat_died` and `exterminator_beaten`. |
| `calm_interval`, `hunting_interval`, `full_vigilance` | Interpolation endpoints in seconds and the Vigilance at which the minimum interval is reached |
| `minute_intervals` | Spawn interval in seconds in each minute, starting at minute zero. The final entry persists. Empty selects Vigilance and the Year-based ramp. |
| `minute_types` | IDs from data/townsfolk. Entry zero is available immediately. Each subsequent minute adds another eligible type. The picker weights eligible types by base weight and Vigilance. Empty uses the current YearTable row. |
| `outcry_deaths` | Zero uses the District resource. A positive count overrides the Outcry threshold. |
| `exterminator_period` | Zero uses Outcry once per Round. A positive interval schedules recurring hunts from Round start. |

`Run.select_mode(id)` selects and loads the slot. Candle uses its original v2 file. Prospect and Endless have independent wallets, levels, best results and `Run.mode_progress`, a dictionary for Zone gates, task counters or permanent Endless ranks. Update the dictionary and call `Run.save_run()` for purchases. The results panel calls `finish_round` once on Continue. Keep current-round Wisp stacks, Blight and Perks on the mode scene. Put a custom Upgrade Tree or Endless meta screen in the mode scene directory and set `tree_scene`. Call `Run.start_round()` from its play button.

## Zone and streaming builds

Override `configure_town()` in the mode's Round script. It runs once during scene setup. Connect any chunk signals here before selecting a build.

- `bounded_build(zone_seed, Vector2i(columns, rows), theme_list)` creates a centred rectangular Zone with physical boundary walls. Supply positive dimensions and at least one valid kind.
- `streaming_build(town_seed, theme_list)` creates the starting neighbourhood synchronously, loads within one chunk of the Lead Rat and retires chunks beyond two. Each coordinate deterministically chooses its kind and street facing from the seed.
- Kinds are `alley`, `market`, `churchyard`, `riverside`, `merchant_row`, `square`, `well`, `chapel` and `granary`. The last three are Landmark kinds. The stub includes them in its theme list. Override `themes_at(coordinate)` to return a one-element array for a reserved Landmark coordinate, or the ordinary street themes elsewhere. Use the world seed and coordinate so revisiting a street preserves its layout.
- Chunks measure 28 m per side. `coordinate_at(world_position)` uses the centre of the origin chunk as world zero. `chunks` maps resident coordinates to their chunk nodes. `chunk_loaded(coordinate, chunk)` fires after furnishing and population. `chunk_unloading(coordinate, chunk)` fires before retirement.
- A chunk exposes `kind`, `coordinate`, `origin`, `bounds` and its baked `region`. Chunk roots use the District's world frame. Parent Wisp and Landmark interaction nodes to the chunk and place them using its world-space origin. Keep fallen Landmark coordinates on the Round so unloading and revisiting can restore their state.

## HUD, Perks and results

After `super()` in the mode's `_ready()`, access the scene's HUD and RoundDirector. Use `HUD.add_mode_control(control)` for an anchored meter, Wisp counter or Landmark arrow inside the existing scaled HUD. For a full-screen Perk picker add a mode-owned Control to the HUD CanvasLayer, give it `PROCESS_MODE_ALWAYS`, pause the tree on opening, focus the first choice and restore the pause state on selection.

Use the director's `payout(kind, amount, world_pos)`, `bite_landed`, `house_fallen`, `outcry_full` and `round_ended` signals. Both first Infection and Scraps can pay Pestilence. For Blight based on first infections use the change in `pestilence - scrap_pestilence`. Apply Perks through the live Colony and Lead Rat, for example `Colony.set_bite_stats` and the Lead Rat's Miasma properties. Initial Round stat application also initializes health and the starting Colony.

The mode scene's `configure_results(result, info)` runs before the existing panel opens. Set the scene’s `round_title` for the HUD and results. Override `info.district_title` to the Zone or mode name, `info.title` for the heading, and append numeric or text rows as `info.rows = [{"label": "Distance (m)", "value": metres, "icon": ""}]`. Use `result.stats` for mode-specific metrics. The standard result has `reason`, `pestilence`, `bones`, `colony_size`, `dead_houses`, `bounty` and `stats`. Standard stats include elapsed seconds, infections, deaths, population, fallen houses, peak Colony, Bites, Pups born, Outcry, Scraps and Exterminator victory.
