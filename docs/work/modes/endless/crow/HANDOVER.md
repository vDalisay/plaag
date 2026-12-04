# Crow Build — Code Handover

Branch: `crow-code` (worktree `C:\Users\Home\Documents\plaag-p3-runs`).
Scope: code-only behaviour for the **Crow build** in Endless (four Crow Perks, two Crow Evolutions, the **Murder**, the **Great Crow** Abomination, blinding/disarming, and probe/filming flags). No art was made or altered; no native C++ code was edited or rebuilt; no shell commands were run (shell was denied in this session).

---

## 1. What Is Done

### Four Crow Perks (`data/endless/perks/`)
| File | ID | Title | Archetype | Max Stacks | Partner / Evolution | Role |
|---|---|---|---|---|---|---|
| `crow_call.tres` | `crow_call` | **Carrion Call** | Carrion | 3 | `crow_wings` → **The Murder Dives** (`crow_call_evolved`) | Murder crows wheel over the Lead Rat and dive on people for Infection. Evolved: coordinated black volleys sweeping tight knots of the Crowd. |
| `crow_wings.tres` | `crow_wings` | **Black Wings** | Carrion | 3 | *(partner of `crow_call`)* | Murder carries the plague from roof to roof; landing on a roof spreads Infection to people near the house (and living occupants) and thickens the flock. |
| `crow_peck.tres` | `crow_peck` | **Eye-Pecker** | Contagion | 3 | `crow_feast` → **The Star's Eyes** (`crow_peck_evolved`) | Crows peck eyes; blinded people stumble and drop hostile weapons for a while. Evolved: blinded victims take heavier Infection and draw swift follow-up dives. |
| `crow_feast.tres` | `crow_feast` | **Carrion Feast** | Contagion | 3 | *(partner of `crow_peck`)* | Crows descend on Corpses and strip them directly into Blight. |

**Key design decisions:**
1. **`Gorge` renamed to `Carrion Feast` (`crow_feast`)**: `data/endless/perks/gorge.tres` (`id = "gorge"`, `"Gorge"`, Carrion, Feed speed) already exists as `deep`'s partner. Using `crow_feast` avoids an ID/title collision and keeps `round.gd`'s `recipes[partner]` map collision-free (each of the two Crow Evolutions has its own distinct base and partner Perk).
2. **Archetypes (`Carrion` + `Contagion`)**: Placed `crow_call`/`crow_wings` in `"Carrion"` and `crow_peck`/`crow_feast` in `"Contagion"` rather than creating an un-drawn `"Crow"` archetype. This preserves `lean.gd`, `rites.gd` Landmark art, `picker_cuts.gd` frames, and `check_flow.gd`'s opening-hand three-archetype rule, while letting both Crow weapons pair cleanly across openings and existing families.
3. **Stand-in art & batched rendering**: Zero new meshes, shaders, icons, or textures. All Murder crows and the Great Crow draw through `street_arms.gd`'s `street_figures.gd` batched `MultiMeshInstance3D` pools (`"crow0"`..`"crow9"`, 180 slots/pose, reusing `scene.prey.figures.crows[0..9]` from `bird_meshes.gd` / `prey_figures.gd`). Never one node per bird. Ground cues use existing `Vfx.areas` (`Kind.SWIPE`, `Kind.CLOUD`, `Kind.WAVE`, `Kind.LANE`) and `InkEffects` (`&"bitten"`, `&"infect"`, `&"contagion"`, `&"gnawed"`, `&"endless_wave"`), all rendering below `Layers.TELEGRAPH` so enemy attacks remain readable.

### The Great Crow Abomination (`scripts/modes/endless/abominations.gd`, `great_crow.gd`)
- Registered `"crow_call"` and `"crow_peck"` in `Abominations.WEAPONS`.
- Registered `"great_crow"` (`["crow_call", "crow_peck"]`) and `"great_crow:2"`..`"great_crow:9"` pairing `crow_call` and `crow_peck` with existing Evolutions (`deep`, `march`, `pox`, `mortar`, `lash`). No existing row mirrors these pairs, so acquisition order never conflicts.
- Growth across `titan.STAGES` (`[35, 140, 400, 900, 1800]`):
  - **Stage 0**: Tight wheeling Murder flock (22 crows) orbiting overhead.
  - **Stages 1–2**: Central Great Crow coalesces and grows (`3.6×` → `5.6×` stand-in scale), flanked by 26–34 wheeling crows.
  - **Stages 3–5**: Great Crow swells (`8.0×` → `11.2×` → `15.0×`) and a sky canopy of 46–76 broad-winged gliding crows blacks out the outer page while keeping a `7.2 m` clear eye directly over the Lead Rat so threats and enemy telegraphs stay readable.
- **Surge Dive**: Pressing **Surge** sends the Great Crow diving down the street the Lead Rat faces (`scene._colony.heading`), telegraphed by an `Areas.Kind.LANE` mark. During the dive it deals heavy Infection, blinds survivors along the corridor, batters/fells houses via `titan.break_house(house, true)` (respecting Gnawed Foundations), and sweeps non-held Crowd people forward along its line (lifting slightly in the slipstream, resolving walls via `nav.resolve_xy`, and settling cleanly back to `y = 0.0` on pull-up or `round_ended`). An automatic fallback dive timer also fires during wheeling if Surge is not pressed.

### The Murder (`scripts/modes/endless/murder.gd`)
- Owned by `street_arms.gd`, hard-capped at `64` active Murder crows (`141` worst-case combined instances with Stage 5 Great Crow canopy across 10 `MultiMeshInstance3D` draw calls).
- **Dive**: Swoops on targets via `arms.any` / `arms._hit` (or `arms._sweep` in volleys under **The Murder Dives**), respecting `HIT_BUDGET`, `TEST_BUDGET`, and `DEPTH`.
- **Eye-Pecker**: Calls `crowd.blind()` / `townsperson.blind()` on dive victims. Blinded people cancel active wind-ups (`STRIKE`/`SWING`/`JAB`, automatically retiring `DangerZone`s), drop hostile weapons (`torch`, `fork`, `stick`, `hunter` on Crowd; `Grip1` item + torch flame/light on Townsfolk) for the duration, and stumble erratically at reduced speed. Elites and Exterminators are immune to disarming; Guards/Retinue take shorter blind duration (`0.65×`). Under **The Star's Eyes**, blinded targets draw priority follow-up dives and take bonus Infection (`1.55×`–`1.65×`).
- **Black Wings (Roof-to-Roof Plague)**: Refreshes nearby standing houses every `0.45 s` (ignoring `has_meta("broken")`, using `Pox.roof_of(house)` with a headless fallback when `house.visual == null`). Crows fly roof to roof, perch briefly, spread Infection around each house (`arms._sweep` + `house.living_occupants()`), and chain across `1 + stacks` roofs.
- **Carrion Feast (Eat the Dead -> Blight)**: Scans `"corpses"` every `0.25 s`, claims uneaten corpses, pecks and consumes them cleanly (`CrowdCorpse`, `Townsperson`, and prey corpses) without triggering rat `Feed` births, and grants direct `scene.blight` scaled by `rank_of("blight")` and `ink`.

### Probe & Filming Support (`scripts/modes/endless/probe.gd`)
- Added `--crow-awake` (and `--crow-awake=<stage>`, `0..5`): starts the run with the full Crow build (`crow_call` ×3, `crow_wings` ×1, `crow_peck` ×3, `crow_feast` ×1) and **The Great Crow** awake immediately (compatible with `--hold-stage=<n>`, `--fixed-kit`, `--surge-at=<s>`, `--film-awake=...`, `--film-every=...`).
- Added `"crow"` priority entry in `PRIORITIES` for `--build=crow`.
- Added `"crow": [dives, blinds, roof_jumps, corpses_eaten, blight_gained]` and `"crow_dives": [dives, surge_dives, carried_count]` telemetry fields to `ENDLESS_SAMPLE`.

---

## 2. Numbers Measured & Commands for Opus to Run

Because shell/Godot execution was denied in this session, **no runtime numbers could be measured here**. All GDScript files were statically audited line-by-line for Godot 4.6 typing, `null`-safety (including headless mode where `arms.figures == null`, `house.visual == null`, and `get()` returning `null`), and leak-free cleanup.

Please run the following commands from the worktree root via `./tests/run_tests.ps1` (or `godot --path .` per `docs/guidance/godot-tooling.md`):

### A. Flow & Draft Checks (Seeds 43 and 57)
```powershell
./tests/run_tests.ps1 -Run -- --headless --endless-check --seed=43
./tests/run_tests.ps1 -Run -- --headless --endless-check --seed=57
./tests/run_tests.ps1 -Run -- --headless --endless-probe --draft-sim=500 --seed=43
```
**Expected**: Zero parse errors, zero runtime errors, all `check_flow.gd` assertions pass (including granting all 4 new Crow Perks and opening-hand 3-archetype invariant), and `draft_sim` reports healthy awakening rates including `great_crow`.

### B. Balance Bot Runs (Crow Build vs. Two Existing Builds)
```powershell
# Baseline mixed follow policy (6 runs from seed 43)
./tests/run_tests.ps1 -Run -- --headless --endless-probe --repeatable --dodge --policy=follow --seed=43 --runs=6

# Crow build forced (drafting into Great Crow) vs Drowned God and Plague Ship
./tests/run_tests.ps1 -Run -- --headless --endless-probe --repeatable --dodge --build=great_crow --seed=43 --runs=6
./tests/run_tests.ps1 -Run -- --headless --endless-probe --repeatable --dodge --build=drowned --seed=43 --runs=6
./tests/run_tests.ps1 -Run -- --headless --endless-probe --repeatable --dodge --build=ship --seed=43 --runs=6

# Fixed-kit head-to-head (awake from t=0, no extra Perks)
./tests/run_tests.ps1 -Run -- --headless --endless-probe --repeatable --dodge --crow-awake --fixed-kit --versus=drowned,3 --seed=43
./tests/run_tests.ps1 -Run -- --headless --endless-probe --repeatable --dodge --crow-awake --fixed-kit --versus=ship,3 --seed=43
```
**Expected**: Compare `kills` (Death Toll), `seconds` (survival time), and `kills_per_minute` from `ENDLESS_SAMPLE`. Verify `crow` telemetry shows non-zero `[dives, blinds, roof_jumps, corpses_eaten, blight_gained]` and `crow_dives` shows non-zero `[dives, surge_dives, carried_count]`. Target band: Death Toll and survival time within ~±20% of `drowned` and `ship`.

### C. 1080p Performance Probe (≥ 90 fps Late Street)
```powershell
$env:PLAAG_TEST_RESOLUTION = "1920x1080"
./tests/run_tests.ps1 -Run -- --endless-probe --crow-awake=5 --full-crowd --uncapped --dodge --start-at=240 --profile-from=250 --limit=280 --seed=43
```
(Or run the pace lane's walk probe with `--crow-awake=5` added.)
**Expected**: `STREET_PROFILE` `fps >= 90.0` at 1920×1080 with Stage 5 Great Crow canopy + full late-street Crowd active; `weapons_us` p95 remains small (Murder + Great Crow share 10 batched `MultiMeshInstance3D` draw calls).

### D. Filming the Crow Build & Great Crow Stages + Surge Dive
```powershell
# Film Great Crow awakening plate, wheeling flock, and a Surge Dive carrying the Crowd
./tests/run_tests.ps1 -Run -- --endless-probe --crow-awake=2 --fixed-kit --god --start-at=120 --surge-at=126 --film-awake=1,4,6.3,6.6,7.0,9 --limit=134 --seed=43

# Film Stage 0 (flock) vs Stage 2 (great crow) vs Stage 5 (sky blacks out the page)
./tests/run_tests.ps1 -Run -- --endless-probe --crow-awake=0 --fixed-kit --god --start-at=120 --film-awake=3,6 --limit=128 --seed=43
./tests/run_tests.ps1 -Run -- --endless-probe --crow-awake=5 --fixed-kit --god --start-at=120 --surge-at=125 --film-awake=3,5.4,5.8,8 --limit=130 --seed=43
```
**Expected**: Captures saved to `PLAAG_TEST_ROOT` showing:
1. Stand-in Awakening plate for "The Great Crow".
2. Stage 0 tight wheeling flock, Stage 2 central Great Crow + orbiting Murder, Stage 5 page-blacking sky canopy with open readable eye over the Lead Rat.
3. Red `Areas.Kind.LANE` dive telegraph on Surge, Great Crow + Murder V-wedge diving along `heading`, Crowd swept along the dive line, and enemy red telegraphs remaining crisp above all ground marks.

---

## 3. What Is Not Done

- **Runtime verification & balance pass**: Because Godot could not be launched in this session, none of the commands in Section 2 have been executed yet. If bot runs show Crow killing notably faster or slower than `drowned`/`ship`, tune base dive power (`murder.gd` `_on_dive_hit` / `great_crow.gd` `dive_power`) and corpse-to-Blight gain (`murder.gd` `_consume_corpse`).
- **Custom art**: All visuals currently reuse existing crow meshes (`prey_figures.gd` `crows`), existing `PickerCuts.MOTIFS`, and existing `InkEffects`/`Vfx.areas`. See Section 5 for everything Opus needs to cut.

---

## 4. Hooks in Files Outside the Crow Area

| File | Hook / Change |
|---|---|
| `data/endless/perks/crow_call.tres` | New Perk (`crow_call`, Carrion, evolves with `crow_wings` → *The Murder Dives*). |
| `data/endless/perks/crow_wings.tres` | New Perk (`crow_wings`, Carrion, roof-to-roof plague). |
| `data/endless/perks/crow_peck.tres` | New Perk (`crow_peck`, Contagion, evolves with `crow_feast` → *The Star's Eyes*). |
| `data/endless/perks/crow_feast.tres` | New Perk (`crow_feast`, Contagion, Corpses → Blight). |
| `scripts/modes/endless/murder.gd` | New script: Murder flock controller, dive/blind/roof-plague/corpse-feast AI, shared `"crow0"`..`"crow9"` MultiMesh pool helpers. |
| `scripts/modes/endless/great_crow.gd` | New script: Great Crow Abomination stages 0–5, sky canopy with open eye, Surge Dive telegraph/damage/Crowd-carry/house-battering. |
| `scripts/modes/endless/abominations.gd` | Added `"crow_call"`, `"crow_peck"` to `WEAPONS`; added `GREAT_CROW_TEXT` and `"great_crow"`..`"great_crow:9"` rows in `PAIRS`. |
| `scripts/modes/endless/street_arms.gd` | Instantiates `murder`, activates on Crow Perk keys in `gain()`, calls `murder.tick(delta)` in `_process()`. |
| `scripts/modes/endless/titan.gd` | Instantiates `great_crow.gd` in `awaken("great_crow")` and ticks it in `tick()`. |
| `scripts/modes/endless/crowd_person.gd` | Added GDScript-only `blind_left` and `dropped_prop` fields (no native C++ changes). |
| `scripts/modes/endless/crowd.gd` | Resets `blind_left`/`dropped_prop` in `recruit()` and `_send_off()`; added `blind(p, duration)` cancelling wind-ups and dropping hostile props. |
| `scripts/modes/endless/crowd_minds.gd` | Handles `blind_left > 0.0` at top of `act()` (stumbling movement, suppressed cooldown/touch, weapon restoration on expiry). |
| `scripts/game/townsperson.gd` | Added `blind_left`, `blind(duration)`, stumbling loop in `_physics_process()`, and hiding/restoring `Grip1` weapon + torch flame/light. |
| `scripts/modes/endless/picker_emblems.gd` | Added stand-in `EMBLEMS` (from existing motifs) and no-number `SHORT` lines for the 4 Crow Perks. |
| `scripts/modes/endless/awakening.gd` | Added stand-in `"great_crow"` entry in `PLATES` (from existing motifs). |
| `scripts/modes/endless/probe.gd` | Added `--crow-awake` / `--crow-awake=<stage>`, `"crow"` in `PRIORITIES`, and `"crow"` / `"crow_dives"` fields in `ENDLESS_SAMPLE`. |

---

## 5. Art Needed (for Opus)

**All of this was cut on 2026-12-04; see "Crow art lane" at the end.** The table below is kept as the brief it was.

The stand-ins reused `prey_figures.gd`'s small crow meshes (`Birds.small(pose, true)`) and existing `PickerCuts.MOTIFS` (`locust`, `godeye`, `comet`, `skull`, `house`, `corpse`, `claw_marks`, `drop`).

| Asset | Location / Consumer | Poses / Variants | Target Size / Scale | Notes |
|---|---|---|---|---|
| **Perk Emblem — Carrion Call** | `picker_cuts.gd` / `picker_emblems.gd` (`crow_call`) | 1 cut motif | 100×100 picker window units | Diving crow / black murder descending on a street. Replaces `locust` + `skull`. |
| **Perk Emblem — Black Wings** | `picker_cuts.gd` / `picker_emblems.gd` (`crow_wings`) | 1 cut motif | 100×100 picker window units | Crows perched on and leaping between roofs with plague trails. Replaces `house` + `locust`. |
| **Perk Emblem — Eye-Pecker** | `picker_cuts.gd` / `picker_emblems.gd` (`crow_peck`) | 1 cut motif | 100×100 picker window units | Crow beak striking an eye / Starstone glint; dropped torch or fork. Replaces `godeye` + `claw_marks`. |
| **Perk Emblem — Carrion Feast** | `picker_cuts.gd` / `picker_emblems.gd` (`crow_feast`) | 1 cut motif | 100×100 picker window units | Crows tearing at a fallen Corpse rising as ink/Blight. Replaces `corpse` + `locust` + `drop`. |
| **Awakening Plate — The Great Crow** | `awakening.gd` (`PLATES["great_crow"]`) | 1 full plate composition | 164×164 plate units (`BOX := Rect2(-32, -32, 164, 164)`) | Enormous woodcut crow with Starstone eye(s) and outstretched wings blotting out the sky above a tiny street. Replaces `godeye` + `comet` + `locust`. |
| **Great Crow 3D Woodcut Meshes** | `great_crow.gd` (dedicated mesh pool in `street_figures.gd`) | 6 poses: `UP`, `LEVEL`, `DOWN`, `FOLD`, `GLIDE`, `FLARE` | Authored at ~1.0 m wingspan unit; scaled `3.6×` (Stage 1) to `15.0×` (Stage 5) | Distinct ragged-pinion, heavy-beaked Abomination silhouette (with Starstone eye glint / torn feathers) instead of scaled-up small street crow. |
| **Murder Crow Variant / Starstone Eye Cue** | `murder.gd` (optional swap for `crow0`..`crow9`) | Same 10 `Birds` poses (`STAND`, `PECK`, `LOOK`, `CROUCH`, `UP`, `LEVEL`, `DOWN`, `FOLD`, `GLIDE`, `FLARE`) | ~0.45 m body / `1.1–1.4×` scale | Distinguishes Colony's Murder crows (e.g., sharper red Starstone eye speck when **The Star's Eyes** is awake) from ambient roof crows. |
| **Sky Blackout Canopy / Wing Veil (Stages 3–5)** | `great_crow.gd` | Optional high-altitude ragged wing-band or shadow sheet with open `EYE_CLEAR` (`7.2 m`) window over `endless_lead_at` | Covers viewport perimeter (`radius 7.5–32 m`) | Currently composed of 46–76 gliding stand-in crows; a dedicated woodcut feather/wing veil or shader pass (like `ink_titan.gdshader`'s `window_radius`) would black out the page edge even more dramatically at lower overdraw. |
| **Blinded Person Cue** | `crowd_figures.gd` / `vfx_recipes.gd` | Small circling red-ink peck/blind mark over a blinded person's head (and optional dropped-weapon decal) | ~0.5 m over head (`y = 1.9 m`) | Currently uses a one-shot `&"infect"` burst + weapon disappearing from hand; a subtle lingering pecked-eye cue would make blinded state readable at a glance. |
| **Great Crow Dive Feather/Shadow Trail** | `vfx_recipes.gd` | Black woodcut wing-shadow slash + heavy feather burst along dive corridor | Corridor width `3.4–8.5 m`, length `22–44 m` | Currently reuses `Areas.Kind.LANE`, `&"endless_wave"`, and `prey_figures.puff()`. |

## Opus review, 2026-12-04

- Merged horde (one game). Fixed four parse errors (untyped locals from Birds enum and arrays), the removed townsperson _speed_mult, and a crash when a perched crow's house was freed (_pick_roof got a freed Node3D).
- --endless-check passes on seeds 43 and 57; --crow-awake=2 and =5 films run to their end without script errors.
- Not yet: balance runs, 1080p frame rate, draft sim.
- Look: the stand-in small crows scaled 3.6x to 15x and the 46-76 canopy crows bury the whole page in black and red hatching, hiding the Lead Rat and enemy telegraphs. Not mergeable as it looks. The Crow art lane must cut the Great Crow and the canopy properly and bring the number and size of birds over the street down until the street, the Lead Rat and enemy warnings read (effects black and red under about 15 % of the screen, woodcut-animation guidance).

## Crow art lane (Opus), 2026-12-04

### What was cut

- **The Great Crow** (`great_crow_meshes.gd`): its own blocks, six drawings UP, LEVEL, DOWN, FOLD, GLIDE, FLARE. Each wing is one black plate with a sawn trailing edge and five broad, blunt-ended pinions, one torn short. It has a heavy hooked beak, a mane of three hackles, a ragged tail wedge and talons for FOLD and FLARE. One red Starstone eye sits under a bone brow, and the beak opens on red in FLARE. A few bone cuts follow the leading edge, the beak and the back. The body uses flat inks with a bone rim (0.13). Wingspan is 7.1 m at size 1, at 0.85 to 1.80 by stage. It is drawn up to 1.37 times larger as the view opens (`wide` in `_draw`), and its wingspan is capped at 34 % of the view height. It is cut on a worker thread.
- **What it does on screen** (`great_crow.gd`): it wheels with a heavy beat, one drawing every three frames, then glides. The street beat is GLIDE, LEVEL, DOWN, LEVEL; UP read as a splash from over the roofs. It rears in FLARE to telegraph, stoops in FOLD and strikes in FLARE. A court of 3 middling crows flies with it, and from stage 3 small crows peel off the wingtips. Stage 0 is a flock of 10, and a dive is led by a wedge of 6.
- **The wing-shadow slash** (`shaders/vfx_crow_shadow.gdshader`): the bird's own body laid flat on the street as a hatched shadow. It opens a torn 4 m hole round the Lead Rat. In the telegraph, three FOLD shadows print forward down the corridor. In the dive, its last four drawings stay printed behind it, shrinking. The red LANE rectangle is gone.
- **The sky veil, stages 3 to 5** (`shaders/vfx_crow_veil.gdshader`, `VEIL` layer 1 in `vfx_layers.gd`): one screen quad, not birds. It shows three great wings of 2 to 5 black pinions (one more while diving) with bone rims, nicks and shafts. They reach in from the screen edge towards the Lead Rat and leave a window of 0.30 screen heights round it, with a hatched band at the page edge. It is drawn under every printed mark, so telegraphs (6), cuts, signs and marks all print over it. The 46 to 76 canopy crows are gone.
- **The Murder** (`bird_meshes.gd` `small(..., murder)`, `murder.gd`): a heavier INK beak, a grey culmen and one red Starstone speck on the crown in place of two eyes. The wings are swept, with the wrist forward and the hand back (`MURDER_WINGS`), so a crow from above is a bent bow, not a cross. They flap GLIDE, LEVEL, DOWN, LEVEL. There are at most 28 (was 64), each 0.60 to 0.80 in size, scaled 0.72 to 1.55 with the view.
- **Feathers** (`murder.gd` `throw_feathers`): black vanes with a bitten edge, a bone shaft and a red quill tip. They tumble at 12 fps and lie where they land, at most 56. They are thrown on dive hits, roof landings, corpses and the Great Crow's stoop, replacing the prey puffs.
- **The blind cue**: two feathers circle 2.15 m over each blinded person, for up to 24 people.
- **The four Perk emblems and the plate** (`docs/work/modes/endless/picker/src/crows.py`, exported into `picker_cuts.gd`): `crow_stoop` (Carrion Call: the Murder stooping on a hooded man who throws up an arm), `crow_roofs` (Black Wings: one on the ridge, one off it, red drops roof to roof), `crow_peck` (Eye-Pecker: the head, with someone's eye on the point of the beak), `crow_tear` on `corpse` (Carrion Feast: standing on the dead, pulling a red strip), and `great_crow` with `crow_up` and `crow_down` (the plate: the crow of crows, wings past the page over a row of tiny gables). The compositions are in `picker_emblems.gd` `EMBLEMS` and `awakening.gd` `PLATES`. When re-exporting, `export.py` rewrites the `fork` motif with a different jitter. I kept the committed `fork` line.
- `--crow-gallery` (probe) holds the Great Crow beside the Lead Rat and turns through its six drawings at three headings.

### Numbers

All runs used `tests/run_tests.ps1 -Check endless`.

- **Flow**: `--endless-check` passes on seeds 43 and 57.
- **Draft sim** (`--draft-sim=500 --seed=43`): with follow, the Great Crow forms 110 times in 500 drafts. That is the second most after the tide (112), against drowned 41 and ship 17, so it may be too easy to fall into. With force it forms 49 times in 500, in line with the others.
- **Balance, fixed kit, head to head** (`--crow-awake --fixed-kit --versus=X,3 --repeatable --dodge --seed=43`):
  - Against the ship: Death Toll 5671 against 5597 (+1 %), survival 465 s against 456 s (+2 %).
  - Against drowned: Death Toll 4165 against 1800 (+131 %), survival 439 s against 388 s (+13 %).
  - The ship is itself three times the drowned here, so no setting is within 20 % of both. The crow matches the ship. `dive_power` and the corpse Blight gain are left as they were.
- **Balance, forced build bots** (`--build=X --runs=6 --seed=43`): Death Toll and survival means are 759 / 197 s for the crow, 596 / 178 s for drowned and 1294 / 170 s for the ship. Half the bots of every build die in the first two minutes and none awaken, so these numbers say little.
- **Frame rate, 1080p** (`--crow-awake=5 --full-crowd --uncapped --dodge --start-at=240 --profile-from=250 --limit=280`):
  - Three runs gave 72.7, 90.5 and 87.9 fps, about 84 on average. The target of 90 is not met reliably.
  - The stand-in version on the same probe gave 60.9 fps.
  - The arms, crows included, take about 1.1 ms a frame, down from 2.0. The crowd of 440 takes 4.3 to 4.8 ms. GPU p95 is 4.5 to 5.3 ms.
- **Ink**: solid black, counted as areas 7 px or wider with the HUD included, is 7 to 9.5 % at stage 5 at 1080p and 6 to 7.7 % at 3440x1440. It is 2 to 6 % at stages 0 to 2. Red is at most 1.7 %. The Lead Rat's crown and enemy telegraphs read in every frame.

### Known issues

- **Headless error**: headless bot runs can end in a FAIL with `ERROR: Parameter "material" is null` (`material_get_instance_shader_parameters`, dummy renderer).
  - It also happens in runs with no crows: the drowned run on seed 43 and the ship run on seed 45 in the versus runs.
  - The art lane draws nothing headless, so this is not from the crow art. It looks like something already in the branch.
  - When it happens, the samples are still written.
- The Great Crow at a 34 m view (stage 2) is still a busy black shape. It is a crow in GLIDE, LEVEL and DOWN, but the page's own contour lines on every pinion edge make it scratchy. If playtest finds it noisy, a next pass would merge pinions 4 and 5 into the hand plate.
- The Great Crow wheels 6 to 11 m from the Lead Rat. Over a big Colony it can sit over the swarm. The growth with the view helps but does not separate it.
- 90 fps at 1080p is not reliably met (see above). Most of the frame is the crowd, and the Murder's targeting logic is next.

### Frames (`docs/work/modes/endless/crow/films/`)

- `great_crow_plate_3440.jpg`: the awakening plate.
- `crow_perks_3440.jpg`: the leaves with Carrion Call, Black Wings and Eye-Pecker.
- `stage0_murder_1080.jpg`: the gathered Murder at stage 0, with the boss's telegraph over it.
- `stage2_dive_1080.jpg`: the Great Crow's stoop and slash at stage 2.
- `surge_3440.jpg`: a Surge dive.
- `stage5_veil_1080.jpg` and `stage5_veil_3440.jpg`: the sky veil at stage 5, with the window over the Lead Rat.
