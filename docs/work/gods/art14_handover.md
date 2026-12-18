# Art 14 handover (Opus, 18 December)

Worktree gods-art2 (from gods at fef09474). Nothing is committed.

## 1. Bell team hauling strap: done, kept

- **Files:** `church/people.gd`, `church/bell_meshes.gd`.
- **What changed:**
  - `people.gd` gains `_strap` and `STRAP`. It is a broad bone band from the left shoulder, over the cape, down across the back to the right hip.
  - It is laid 0.012 m over the cape, because any higher and the page inks its edges away.
  - It is cut as trim, so it stays bone and adds no colour.
  - `pose.strap` sets the slack: 0 is taut, 1 sags.
- **Poses:** `TEAM_BASE` carries `strap: 0`, so pull_brace, pull_heave0–1 and pull_run0–1 all have it; pull_spent has it slack. The church pull0–3 poses have it as well.
- **Left out:** `tired_cone`, because the pikemen share it. The ringer is still the only lit figure.
- **Evidence:** `builds/art14/bell_strap_before_after.jpg` and `bell_strap_55m_play.jpg`.
- **Measured** (share of the team's black turned to bone):

  | View | f1 | f75 | f120 | f170 | Team still black |
  |---|---|---|---|---|---|
  | 34 m | 6.2 % | 5.5 % | 5.7 % | 8.1 % | 86–90 % |
  | 55 m | 2.4 % | 4.0 % | 2.4 % | 4.3 % | 91–94 % |

- **Judgement:**
  - Close and at 34 m, every back carries a bold band that parts each man from the next in the 2×2 block. The cape folds break the band, which reads as cut.
  - At 55 m it is only a 3–4 px bone dash per man: a modest gain.
  - From the game's high camera the shoulder-to-hip diagonal reads nearly level.
  - I tried a yoke instead. At 34 m it read as collar crescents, which was worse, so I reverted it.

## 2. Siege stone rim: done, kept

- **Files:**
  - `trebuchet_meshes.gd`: `boulder(figures, bedded)` and `STONE_RIM := 6.0`.
  - `siege_engine.gd`: a new pool `boulder_bed` (16, no shadow) is used only for the resting stone in `draw()`. The flying stone is unchanged.
  - New shaders `shaders/ink/ink_titan_bedded.gdshader` and `ink_titan_bedded_rim.gdshader`.
  - `ink_titan.gdshaderinc` gains a `BEDDED` define, so no other shader changes.
- **Cause:** seen from above, a rim lies on the far side of what it rims. The stone sits bedded to its middle in its pit, so its rim lay under the street round its flanks and foot. Its black ran into the pit's black.
- **Fix:**
  - Body and rim under the pit's face (y 0.1) are lifted just under it, in depth only and in their order. The rim now shows all round, and the sunk half stays black on black.
  - The rim never goes below 6 px per 1080 lines.
  - The crater mesh and its ledges are untouched.
  - Without the shadow change, the stone's shadow drew a hatched band across the pit.
- **Evidence:** `builds/art14/siege_stone_before_after.jpg` (34 m ×4, 55 m ×5, 16 m crops) and `siege_stone_play.jpg`. All takes are seed 11, with the stone on open paper.
- **Measured** at rest (f129), rays from the stone centre:

  | View | Rays with a bounded bone rim | Median width | Share ≥ 2 px | Rim tone (min / median) |
  |---|---|---|---|---|
  | 34 m | 41 % → 73 % | 2.5 px | 62 % | 0.69 / 0.77 |
  | 55 m | 31 % → 70 % | 2.0 px | 71 % | 0.69 / 0.86 |

  The rim tone is cream, with no mid-grey line.
- **Judgement:**
  - The stone now stands parted from its pit by a broken bone ring, broken at its facets and cracks. Before, only its upper half showed a rim.
  - At 16 m the stone sat in the frame's vignette corner, so its rim prints greyer there. That darkening comes from the vignette, not the rim.

## 3. Pack cat smaller: done, kept

- **File:** `bosses/feral_cat.gd`.
  - `CAT_SCALE` goes from 0.96 to 0.79, so the cat measures 1.34 m → 1.10 m nose to rump.
  - `HELD` scales the carried rat (size and place in the jaws) and the dead cat's lift to match.
  - This covers every pose: sit, run, sink, wiggle, coil, leap, reach, pin, arch and dead.
- **Not changed:** `cat_meshes.gd`, which the town's cats share. Speed, pounce, the catch radius, the ward ring and every rule are as they were.
- **Evidence:** `builds/art14/pack_cat_before_after.jpg` and `pack_cat_play.jpg`.
- **Judgement:**
  - At play zoom the pour reads better. Five cats leap from the skirts with paper between them, the count is easy, the Mother dominates, and the unchanged pounce ring stands clearly larger than its cat.
  - Running cats on open paper keep their teal rim, ears and tail.
  - Caveat: inside the black swarm a cat is a little harder to find than before (it is now about a rat's length). There it is found by its teal rim alone.

## Checks (after the last change)

All six checks passed.

| Check | Runner result | Check log |
|---|---|---|
| `-Check import` | `PASS import 4,07s` | none |
| `run_checks` (quick) | `PASS run_checks 1,38s` | `CHECKS_QUICK checks=138 failures=0` |
| `--endless-check --boss-review` | `PASS endless 20,48s` | `BOSS_REVIEW checks=623 failed=0` |
| `--endless-check --church-check` | `PASS endless 13,09s` | `ENDLESS_CHURCH checks=6 failed=0` |
| `--endless-check --area=countryside --field-hunt-check` | `PASS endless 13,19s` | `ENDLESS_FIELD_HUNT checks=47 failed=0` |
| `--endless-check --seed=43` | `PASS endless 34,30s` | `ENDLESS_FLOW checks=359 failed=0` |

## Nothing left undone

All three items are kept. Raw frames and run folders are deleted; the evidence is in `builds/art14/`, each sheet 3.1 MB or less.

## Opus review (18 December 2026)

All three sheets were checked at full size and are kept:
- **The strap** parts the team close up and at 34 m; the gain at 55 m is small.
- **The stone's cream ring** separates it from the pit at both play views.
- **The smaller pack** reads as many weak cats round the Mother. Inside the black swarm a cat is marked mainly by its teal rim; that is the owner's call to keep.
- `CAT_SCALE` is used only by the drawing (`_build_visual`, `force_die`). No rule reads it.
