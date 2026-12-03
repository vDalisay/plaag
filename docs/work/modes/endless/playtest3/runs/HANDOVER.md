# RUNS lane: handover (note 14)

Stopped early on request. The code is whole and playable; the odds are not measured.

## Done

Lean (`scripts/modes/endless/lean.gd`)
- Families are read from the catalog, so Glutton joins by itself. Two liked (1.5 to 1.8), one spared (0.4 to 0.7), rolled from the seed, hidden.
- General is never leaned, spared, or given a Landmark or Altar.
- `pull()` raises a family: Landmark 1.30, Altar or elite's Trophy 1.12; `of()` clamps at 0.4 and 2.6.
- It tints Bands (`band()`, used in `crowd.gd _pick_kind`) and streets (`streets()`, used in `round.gd configure_town`).

Weights (`round.gd`: `offer_weight`, `_recipe_slots`, `deal`, `shuffled`, `open_perk`)
- Was: held x2, same family x3, partners x4 / x3.5.
- Now: lean, then held x1.5, +10 % per other Perk of the family held (at most 4), recipe partner x1.5, last missing ingredient x1.5.
- Crossroads slots come only in every third ordinary hand after 135 s. A Landmark's hand weighs its own family x5. Earliest Abomination is still 150 s.
- These numbers are reasoned, NOT tuned or measured.

Rites (`rites.gd`, meshes in `rite_meshes.gd`)
- Two places stand from 12 s, three from 150 s, 78 to 128 m off, spread round the compass, of different families (`reserve`, `_family_for`, `_next_kind`). Always a Landmark among them. A centrepiece stands off the chunk's middle, on chunk kind "rite" (`dress`).
- Landmark: keepers 5 + 1.7 per minute, at most 22, POST until the Lead Rat is within 9 m (`_keep`, `_send`, `post`). Falls when all are dead (`_fall`, `round.gd landmark_fell`). It no longer breaks houses (Gnawed Foundations decision).
- Rat Altar: stand still 0.9 s; give one Perk and 12 % of Adults (6 to 40); real rats run in and die (`_sacrifice`); then choose 1 of 3 of its family. Reversal in `forsaking.gd`, which excludes weapons, Evolution halves in use, curses, Glutton, hooks and irreversible keys (`FIXED`).
- Plague Bonfire: deaths within 9.5 m feed it (12 + 5 per minute, at most 60); once lit, burn one Perk for the run (`round.gd burnt`). Free to leave.
- Trophies: a person out of the picture is promoted about every 40 s (`_promote`, `wear`), one alive, two after 6 min. `_wander`: the Midwife runs and spills Pups, the Sexton buries Corpses, the Leper scares the Crowd and bursts, the Butcher hunts, the Miller is huge and slow. Walk over the fallen Trophy to take it, round it to refuse. Exterminators wear a rare Perk; it is the first card of their hand (`dress_boss`, `round.gd _victory`).

Seen: `rite_sign.gd` and `shaders/ink/rite_sign.gdshader` (gable, crown, flames, hide; red climbs with progress), `rite_marks.gd` (edge marks, replace the meter's arrow). `picker.gd present(..., terms)`: title, mark, free, must.

Tools in `probe.gd`: `--policy=follow|force[:form]|both`, `--until-awake`, `--runs=<n>` (many runs in one launch), `--draft-sim=<runs>` (`draft_sim.gd`), `--rites=kind:family:seconds:step+...` (films, needs a window). `builds/bench.ps1` and `builds/film.ps1` are local only.

Hooks in other lanes' files: `chunk.gd KINDS` ("rite"), `crowd.gd _pick_kind` (one line), `plates.gd RUINS` and `MOTIFS`, `vfx_layers.gd SIGN`, `meter.gd` (arrow removed), `check_flow.gd` (`rites.paused`, keepers in `revisit`).

## Passed

`--endless-check --seed=43`: 32 checks, 0 failed (includes three Archetypes in the opening hand). `--landmark-check`: 27, 0 failed. The second was run again on the committed code; the first was not, after the last edits to boards, edge marks and the probe.

## Unverified

- The whole measurement. Baseline only: 13 runs of the OLD code in `builds/res-a` (follow 1 to 7, force 1 to 6; local, not committed). No result yet for the new code.
- `run_checks`, performance at 1920x1080 late, reduced motion, boss Trophy and the burn and give hands on screen, the bot's rite choices over a full run, `draft_sim.gd` (never run), `--runs` with more than film specs.
- Verdigris stakes: the page prints them only once the ink lane's `KEY` is merged (`rite_meshes.gd stake` reads it when present).

## Seen in frames and still wrong

`round2.jpg` here is from before the last board move.
- Boards covered their own object. Moved north and up in `rites.gd _draw`; not re-rendered.
- A place half at the edge shows both board and edge mark: skip it in `rite_marks.gd _draw` when the board itself is in view.
- A mark in the bottom left falls behind the Colony count: `rite_marks.gd _clear`.
- An elite's board is lost in a full crowd; try `wear` `_board(t, 2.2)`.
- The burrow landmark, ruins and the lit bonfire want a close look.

## Next

1. Headless: `--endless-check`, `--landmark-check`, `run_checks`.
2. `--endless-probe --draft-sim=80`, tune `HELD`, `KIN`, `PARTNER`, `NEARLY`, `CROSSROADS`, `OWN`. Target: follow about 3:45 to 5:00, force about 5:30 to 7:30 and at least 90 % by 9:00, never before 2:30.
3. `--endless-probe --god --policy=both --runs=10 --seed=1 --limit=540 --until-awake`, four launches for 40 seeds; table of first Evolution, Abomination, which forms, and forced runs split by `lean.liked` and `lean.spared` (each ENDLESS_SAMPLE carries `policy`, `awoke`, `lean`, `rites`).
4. When windows are allowed again: fix the list above over two more critical rounds, then performance.
