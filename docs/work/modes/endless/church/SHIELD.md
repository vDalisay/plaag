# The Colony shields its Lead Rat: handover

Lane `shield` (code only, branch `shield`), implementing Decision 14's item **"The Colony shields its Lead Rat"** (`docs/plan/contrast-and-pressure.md`) against the weakness noted in `docs/work/modes/endless/church/ARCHANGEL_SEALED.md`.

## What is done

1. **Reusable shield helper — `scripts/modes/endless/church/shield.gd`**
   - Named tunables as `const`s with comments:
     - `SHIELD_R := 3.0` — radius (m, XZ) round the Lead Rat within which followers shield him.
     - `SHIELD_FULL := 30` — exposed followers within `SHIELD_R` needed to absorb a blow completely (`0.0` wound).
     - `SHIELD_COST := 6` — followers within `SHIELD_R` burned to ash when the shield absorbs all or part of a blow.
   - `count_near(colony, center, radius := SHIELD_R) -> int`: counts exposed (`rat_state(id) < ColonySim.STATE_FUNNEL_IN`) followers inside `radius` on the XZ plane.
   - `strike_lead(encounter, damage, origin, cause := "Church light") -> Dictionary`:
     - Skips if the Lead Rat is dead, hidden, untouchable (`movement.untouchable()`), airborne (`leap_left > 0.0`), or in wound invulnerability (`_invulnerable_left > 0.0`).
     - Counts `near` exposed followers within `SHIELD_R`.
     - If `near > 0`, kills up to `SHIELD_COST` of those followers through `colony.sear_followers(in_shield, SHIELD_COST, encounter.dice, encounter.ash)` (so every sacrificed rat burns to ash through the exact same kill/ash/settle path as `sear_followers()`), and adds `spent` to `encounter.taken`.
     - With `near >= SHIELD_FULL`, `wound = 0.0` and `lead.hit()` is not called.
     - With `0 < near < SHIELD_FULL`, `wound = damage * (1.0 - float(near) / float(SHIELD_FULL))` and `lead.hit(wound, origin, cause)` delivers the reduced wound.
     - With `near == 0`, `wound = damage` and `lead.hit(damage, origin, cause)` delivers the full bare wound.
     - Returns `{"hit", "near", "spent", "wound", "shielded", "blocked"}`.
   - Zero autoload names (safe if ever preloaded in autoload-free checks). Boss-agnostic so the Reliquary, Bell, Inquisitor, and Cherub can call `Shield.strike_lead()` when rebuilt as sealed fights in step 8.

2. **Archangel integration & probe telemetry — `scripts/modes/endless/church/archangel.gd`**
   - Preloads `Shield := preload("res://scripts/modes/endless/church/shield.gd")`.
   - `_burn()` routes Lead Rat hits through `Shield.strike_lead(self, _wound(b), global_position, "Church light")` *before* `colony.sear_followers(inside, ...)` runs for the blow's shape, so the rats packed round the Lead Rat when the blow lands are counted before the blow sears the surrounding street, and the sacrificed rats are not double-killed.
   - Because every Archangel blow (sword sweeps, feather fans, lanes, crosses, stars, recalls, wheel, eyes, eyelines, judgement, field, Last Light beams, shades' blows, and lull landings) goes through `_burn()`, the shield covers the entire fight.
   - Raised bare blow wounds from `WOUND_REST := 1.2` / `WOUND := {"judge": 1.6}` to `WOUND_REST := 3.0` / `WOUND := {"judge": 4.0}` (both remain `const`).
     - **Why:** in `ARCHANGEL_SEALED.md`, the 60-rat dodging bot on seed 57 only took 4 Lead hits and survived 5/5 runs with 8 max health (`4 * 1.2 = 4.8 < 8.0`). Adding a shield that reduces damage without raising bare wounds makes a bare Lead Rat *harder* to kill, so the 60-rat bot could not die on seed 57. Raising bare wounds makes an unshielded Lead Rat die in 2–3 hits while a packed 250-rat Colony absorbs blows for 0 wound (6 rats spent instead).
   - Added three keys to `rec` (`church.get_meta(&"archangel")`), which `probe.gd` already writes verbatim into `ENDLESS_SAMPLE["archangel"]`:
     - `shield_blows`: count of blows where at least one follower shielded the Lead Rat (full or partial).
     - `shield_rats`: total followers burned to ash shielding the Lead Rat.
     - `wounds_through`: summed wound damage (rounded to 0.01) that got past the shield to `lead.hit()`.

3. **Visual and feel cue (existing effects only) — `scripts/modes/endless/church/shield.gd` & `scripts/modes/endless/lead_figure.gd`**
   - Each sacrificed follower gets `encounter.ash(p)` (ash puffs + shard) plus `colony.settle()`'s existing rat death bursts right round the Lead Rat.
   - `_show_shield()` triggers:
     - `game.figure.flash_shield()` — a 140 ms bone flash on the Lead Rat (`lead_figure.gd`, reusing existing `_wound_materials[0]`, yielding automatically to a real wound flash on partial hits).
     - `InkEffects.play(tree, &"endless_litter", at, Vector3.ZERO, SHIELD_R)` — existing red tick ring + expanding ink ring at the shield's 3 m radius.
     - On a full block (`wound == 0.0`): light camera shake (`encounter.shake(0.22)`) and short micro-hitstop (`GameFeel.hitstop(tree, 0.04, 0.14, 1, GameFeel.Stop.WOUND)`), distinct from the heavier wound hitstop/shake/red HUD rim.

4. **Checks — `scripts/modes/endless/check_flow.gd`**
   - Added two checks inside `check_archangel()` (total Endless flow checks: 82, keeping the existing 80 intact):
     - **Packed Colony:** packs `SHIELD_FULL + SHIELD_COST` (36) adults at 1.2 m around the Lead Rat (inside `SHIELD_R`, outside a 0.01 m point-blow on the Lead Rat), invokes `angel._burn()`, and checks that `lead.health` is unchanged, exactly `SHIELD_COST` (6) rats died, and `rec["shield_blows"]` / `rec["shield_rats"]` incremented.
     - **Bare Lead Rat:** clears all followers within `SHIELD_R + 0.5`, invokes `angel._burn()`, and checks that `lead.health` drops, 0 rats died, and `rec["wounds_through"]` increased.

## Decisions

- **Live `sim.rat_ids()` count instead of `sim.query_crowd()`:**
  - `ColonySim::query_crowd(center, radius)` (used by `colony.query_crowd()` in `encounter.gd` and `inquisitor.gd`) reads the spatial hash built during the last `step_colony()`. In `native/src/colony_step.cpp`, `step_colony()` returns early when `r.count == 0` without clearing `c.hash`, and `kill_rat()` / `add_rat()` do not update `c.hash` mid-tick (`combat.cpp` line 161). Using `sim.query_crowd()` directly could therefore disagree with `colony.sear_followers()` after same-tick deaths or when `rat_count() == 0`.
  - Since `strike_lead()` runs only when a blow actually catches the Lead Rat (at most once per 0.6–1.1 s), scanning live `sim.rat_ids()` with `rat_state(id) < ColonySim.STATE_FUNNEL_IN` matches `colony.sear_followers()` identically and costs negligible CPU.
  - Suggested native helper signature for after `breeds` merges is listed under **Hooks outside this lane** below.
- **`god_mode` during `--god` films/probes:** `strike_lead()` intentionally still runs shield absorption and telemetry when `lead.god_mode` is `true` (`lead.hit()` itself ignores health loss in god mode), so god-mode films show the shield firing and log accurate shield counts.
- **No `probe.gd` edit needed:** `ENDLESS_SAMPLE` already reads `game.church.get_meta(&"archangel", {})` directly (`probe.gd` line 1372).

## Numbers measured

Not executed in this lane (no shell available). Opus should run the commands below to verify and tune.

### 1. Automated checks (must all pass, zero errors)

```powershell
# Quick suite (verifies main scene boots & autoload-free compile)
./tests/run_tests.ps1

# Endless flow checks on seeds 43 and 57 (expect 82 checks, 0 failed)
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -Arguments @('--endless-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -Arguments @('--endless-check', '--seed=57')

# Church Ward / pilgrimage check (expect 9 checks, 0 failed; note pre-existing occasional headless "material is null" engine log)
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -Arguments @('--endless-check', '--church-check', '--seed=43')
```

### 2. Archangel bot probes (mortal, target verification)

```powershell
# Good Colony (250 rats), dodging bot — target: WINS on both seeds 43 and 57
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-probe', '--seed=43', '--church=archangel', '--church-start=250', '--church-bot', '--limit=600')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-probe', '--seed=57', '--church=archangel', '--church-start=250', '--church-bot', '--limit=600')

# Poor Colony (60 rats), dodging bot — target: DIES on both seeds 43 and 57
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-probe', '--seed=43', '--church=archangel', '--church-start=60', '--church-bot', '--limit=600')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-probe', '--seed=57', '--church=archangel', '--church-start=60', '--church-bot', '--limit=600')

# Naive bot (250 rats, walks through everything) — sanity check: still DIES on both seeds
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-probe', '--seed=43', '--church=archangel', '--church-start=250', '--church-bot', '--church-naive', '--limit=600')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-probe', '--seed=57', '--church=archangel', '--church-start=250', '--church-bot', '--church-naive', '--limit=600')
```

### What to look for in `ENDLESS_SAMPLE`

- **Top-level fields:**
  - `reason`: `"archangel_beaten"` for good (250) dodging on 43 & 57; `"lead_rat_died"` for poor (60) dodging and naive (250) on 43 & 57.
  - `lead_health` / `max_health`: `> 0` for good (250) dodging; `0` for poor (60) dodging and naive (250).
  - `last_wound`: `"Church light"` on poor/naive deaths.
- **`sample["archangel"]` (`rec`) fields:**
  - `fell` / `fight`: positive (~190–220 s) on good (250) wins; `-1` on poor/naive deaths.
  - `lead_hits`: total blows that caught the Lead Rat.
  - `shield_blows`: blows absorbed in full or in part by the Colony. On good (250) runs, most early/mid hits should be shielded (`shield_blows` close to `lead_hits`).
  - `shield_rats`: followers burned shielding (`<= 6 * shield_blows`).
  - `wounds_through`: total pre-armour wound damage that got through. Should stay low (below `max_health`) on good (250) runs, and climb past `max_health` on poor (60) and naive runs once their pack thins below `SHIELD_FULL`.
  - `colony_at_seal` / `colony_at_fall` / `lulls`: confirm the good Colony is not drained too aggressively by `SHIELD_COST = 6`.
- **Tuning levers if a seed misses the target:**
  - If **poor (60) still survives on seed 57**: raise `WOUND_REST` (e.g. `3.0 -> 3.6`, `WOUND["judge"]` `4.0 -> 4.6`) or raise `SHIELD_FULL` (`30 -> 36`) / `SHIELD_COST` (`6 -> 8`) so a 60-rat pack strips faster and bare hits kill in 2–3 blows.
  - If **good (250) dies in Phase III/IV on seed 57** (where the good Colony historically dropped to 16 at lull 3): widen `SHIELD_R` (`3.0 -> 3.5`), lower `SHIELD_FULL` (`30 -> 24`), or lower `SHIELD_COST` (`6 -> 4`–`5`) while keeping `WOUND_REST` high.

## What is not done

- No Godot runs, films, or live tuning (shell disabled in this lane).
- Other Area end bosses (Reliquary, Bell, Inquisitor, Cherub) do not use `church/shield.gd` yet; wire them in when each is rebuilt as a sealed fight in step 8.
- Native `ColonySim` query not added (left `native/` untouched for the `breeds` lane).

## Hooks in files outside this lane's core area

- `scripts/modes/endless/lead_figure.gd`: added `var _shield_until := 0`, `func flash_shield() -> void`, and a fallback `elif _shield_until > now: pose = 0` in `_flash_wound()` (reuses existing `_wound_materials[0]` bone overlay; no new material, colour, or shader).
- **Suggested native query for `native/src/colony_sim.h` / `colony_sim.cpp`** (after `breeds` merges, optional optimization):
  ```cpp
  // Live count of exposed (state < FUNNEL_IN) followers within `radius` (XZ) of `center`
  // without relying on the previous-step spatial hash.
  int count_followers_in_circle(const Vector3 &center, float radius) const;

  // Kills up to `most` nearest exposed followers within `radius` (XZ) of `center`
  // and returns their positions so GDScript can toss ash bits on each.
  PackedVector3Array sacrifice_followers_near(const Vector3 &center, float radius, int most);
  ```
  `shield.gd` currently uses `sim.rat_ids()` + `colony.sear_followers()` as the exact live equivalent.

## Art needed

Existing stand-ins used: `encounter.ash()` puffs/shards, `lead_figure.gd` bone flash (`_wound_materials[0]`), and `Vfx` `&"endless_litter"` tick ring at `SHIELD_R`.

1. **Shield-absorb ground ring (`vfx_areas.gd` / `vfx_area.gdshader`, e.g. `Kind.SHIELD` or dedicated recipe `&"colony_shield"`):**
   - **Look:** a broken woodcut ring of hunched/bracing rat backs or radial bone-and-red shield cuts encircling the Lead Rat so it reads immediately as the Colony catching the blow rather than a generic litter pop.
   - **Size & timing:** world diameter `6.0 m` (`SHIELD_R = 3.0 m`), 4 poses at 12 fps (`0.33 s`), player red + bone rim (no enemy ink).
2. **Sacrificed-rat ash wisp (`church/works.gd` / `church/bits.gd`):**
   - **Poses:** `"ash_rat0"`, `"ash_rat1"` (2 frames at 12 fps, curled rat silhouette breaking into ash flecks).
   - **Size:** `~0.9 m` world length, bone-and-ink woodcut block, drifting up and slightly away from the Lead Rat where each shielded follower dies, distinguishing rats that died *for* the Lead Rat from ordinary light-seared rats.
3. **HUD Colony shield jolt (optional, `scripts/ui/hud_marks.gd`):**
   - A small bone/red slash or notch (`~18x18` logical px) flashing for `0.25 s` beside the Colony adult counter whenever `shield_rats` are spent, reinforcing the link between the Lead Rat staying unhurt and the Colony count dropping by 6.
4. **Audio (when sound pass lands):**
   - A muffled, papery thump + hiss of burning ash on a shielded hit, clearly distinct from the sharp Lead Rat wound sound.

## Measured and tuned by Opus at review (2026-12-07)

Neon's first numbers (3 m, 30 rats, flat wounds 3.0 and judge 4.0) did not separate the builds. The Lead Rat grows in the fight by eating its pilgrims (max health about 25-28 by its end), so a flat wound came to little, and 30 rats inside 3 m is easy even for 60 rats. The poor Colony won seed 43.

Changed at review:
- `SHIELD_R` is 5 m and `SHIELD_FULL` is 90.
- A bare wound is a share of the Lead Rat's greatest health: `WOUND_REST` 0.2, the judgement 0.3 (`archangel.gd` `_wound()`).

The dodging bot, one run each (`--church-start` is the Colony's stock):

| Seed | Colony | Result | Colony seal to end | Hits (shielded) | Rats spent shielding | Wound through |
|---|---|---|---|---|---|---|
| 43 | 250 | died in IV | 250 to 0 | 10 (10) | 49 | 30.5 of 25.4 |
| 57 | 250 | won, 196.9 s | 250 to 1 | 8 (8) | 48 | 8.2 of 8 |
| 43 | 60 | died | 60 to 0 | 6 (5) | 26 | 29.2 of 29.8 |
| 57 | 60 | died | 60 to 0 | 5 (4) | 19 | 6.6 of 8 |
| 57 | 250, naive | died in III | 250 to 0 | 7 (7) | 42 | 3.4 |

Also tried: shares of 0.16 and 0.25. The good Colony then won 2 of 3 runs. The poor one died twice on seed 43 but won seed 57 with 2.2 health left.

**What is left (for a balance pass after the Breeds land):** the fight still grinds every Colony down to a handful of rats by phase IV. Even a good Colony then stands bare and loses its Lead Rat. The shield now separates the builds early, but the Colony's losses per pattern, especially the field, and how much the lulls give back decide the end. Runs vary a lot: tune on several runs a seed.
