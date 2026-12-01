# Astra brief: modes Phase 0 (shared foundation)

Plaag is a Godot 4.6.3 game at `C:\Users\Home\Documents\plaag`. Godot is at
`C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe`.

Implement **Phase 0** of `docs/work/modes/modes_plan.md`. Read the whole plan first, then read:
- `GLOSSARY.md` (use its terms exactly, including Prospect, Endless, Zone, Wisp, Blight, Perk
  and Landmark);
- `docs/adr/*`, `docs/game_concept.md`, `docs/horde_build_plan.md` and `docs/dev/*_contract.md`;
- `scripts/game/run.gd`, `round_director.gd`, `spawner.gd`, `district.gd`, `swarm_sim.gd`,
  `colony.gd` and `nav_field.gd`;
- `scripts/ui/title.gd`, `hud.gd` and `results_panel.gd`, plus `data/` (districts, upgrades,
  townsfolk, year_table).

## Deliverables

### 1. Mode select and save slots

- `Run` gains a `mode` (`"candle"`, `"prospect"`, `"endless"`).
- The title screen offers New Plague / Continue (Candle, as today), **Prospect** and **Endless**,
  in the existing title style.
- Each mode has its own save slot or file. Candle's existing save keeps working and is never
  rewritten by another mode.
- Add the dev flags `--mode=prospect|endless`.
- Add a stub scene for each new mode that starts a playable Round using the pieces below:
  - Prospect: a bounded Zone, with the 45 s Candle and the existing tree stats for now.
  - Endless: the streaming town, running until the Lead Rat dies.

  Both stubs end in the existing results panel.

### 2. Mode config

`RoundDirector` and `Spawner` read a mode config resource (a new class in `scripts/data/`) instead
of hard-coded rules:
- the timer kind (Candle length, or none) and the end reasons;
- the spawn schedule (by Vigilance, or by minute curve);
- the townsfolk mix over time;
- the Outcry and Exterminator rule (Outcry-gated, or every N seconds).

Candle's config must reproduce today's behaviour exactly.

### 3. Chunk town generator (`scripts/town/`)

- Refactor `district.gd`'s Market Square kit building into a reusable builder: house placement,
  `_kit_prop`, colliders and nav blockers, the densify dressing, ambient registration (smoke,
  signs, laundry, water) and House bodies with doors and residents. The Candle Districts must
  still render **pixel-identically**; prove it with a diff against fresh captures taken before
  your change.
- Add chunk kinds of 24–32 m with matching street openings on their edges:
  - alley
  - market
  - churchyard
  - riverside
  - merchant row
  - square
  - Landmark chunks: well, chapel and granary

  Use only existing kit assets, or simple new kit pieces drawn to the kit standard (see
  `docs/work/kit/README.md` and `tools/blender/kit_*.py`, and audit with `kit_review.py`).
- Two entry points:
  - **Bounded build:** a fixed rectangular patch from a seed and a theme list, for Prospect
    Zones.
  - **Streaming build:** loads chunks in a radius around the Lead Rat and frees those beyond a
    larger radius, with a deterministic seed per chunk coordinate.

  Each chunk owns its nav-field region, Scraps, residents, decor and ambient entries, and
  frees them cleanly. Check the nav and flow field across chunk seams, so rats and townsfolk
  path across them.
- Chunk streaming must not hitch: spread the work over frames or prebuild. There must be no frame
  above 33 ms while walking at Lead Rat speed.

### 4. Swarm at scale

The sim runs at about 6 fps at 3,500 rats today, with physics 22–28 ms per tick. Profile it and
cut the cost:
- budgeted or staggered updates;
- spatial hashing reuse;
- a cheaper LOD for far rats;
- a display cap with "+N" stacking if needed.

Targets at 3440 × 1440 on the RTX 3070:
- Candle at 1,500 rats: ≥ 100 fps, no worse than today;
- Endless at 3,000 rats: ≥ 60 fps.

Candle behaviour must not change.

## Rules

- **Keep the look and gameplay.** Don't change the look, the Candle gameplay, Candle balance,
  the camera, the HUD layout, the rigs or the art. A small additive HUD hook is fine.
- **Phase 1 hooks.** Leave clean hooks for the two Phase 1 jobs. They will work in parallel only
  inside:
  - Prospect: `scripts/modes/prospect/`, `data/prospect/` and `scenes/modes/prospect/`;
  - Endless: `scripts/modes/endless/`, `data/endless/` and `scenes/modes/endless/`.

  Document the hooks in `docs/work/modes/phase0_hooks.md`: mode config fields, generator API,
  how to add a perk picker or tree, HUD extension points, and results panel fields.
- **Glossary.** If you add a domain term, add it to `GLOSSARY.md` in its format.
- No git commits.

## Verify

- **Pixel diff:** Candle District Y0 and Y2, against pre-change captures, outside moving actors.
- **Bot runs:**
  - Candle `--bot --god` for 120 s: same behaviour, no errors;
  - Prospect stub for 120 s;
  - Endless stub for 5 minutes of walking, which also measures chunk-stream frame times.
- **Perf table:** Candle at 1 and 1,500 rats, and Endless at 1,500 and 3,000 rats (3 runs each,
  medians).
- **Report:** write `docs/work/modes/phase0_report.md`. Delete any temporary copies.
