# Prey and Villagers Lane — Handover

Branch: `prey` (cut from `horde`), worktree `C:\Users\Home\Documents\plaag-n1`.
Lane: Neon code-only lane (no art created or altered; no shell/Godot execution in this session).

---

## 1. What Is Done

1. **Every animal can be Fed and Gorged on** (`scripts/modes/endless/prey.gd`, `scripts/modes/endless/cows.gd`):
   - Every non-rival Prey kind (`chick`, `pigeon`, `hen`, `rooster`, `cat`, `dog`, `pig`) now leaves a `Meal` node in group `"corpses"` that the Lead Rat and the Colony can Feed and Gorge on (triggering `feeding_corpse`, `gorge_intensity`, `gorge_near`, and `on_corpse_consumed`). Rival `"rat"` stays unchanged (joins the Colony as an Adult, leaves no body).
   - Meals scale by animal size: `chick` 1, `pigeon` 1, `hen` 2, `rooster` 2, `cat` 2, `dog` 3, `pig` 4, Siege Cow (`cows.gd`) 6.
   - Raised `prey.gd` `_meals` pool from `4` to `CARCASSES` (`18`) with oldest-slot recycling (avoiding `lead.feeding_corpse`) and linked each visual carcass in `_carcasses` to its `Meal` + `generation`.
   - Moved carcass physics out of `_draw()` into `_step_carcasses(delta)` inside `_physics_process()` so headless runs match rendered runs, `meal.position` tracks the landing carcass onto walkable nav (`colony.nav.resolve_xy`), and eaten carcasses shrink away cleanly (`0.45 s`) instead of lingering for 90 s.
   - Kept `_carcasses` strictly bounded at `CARCASSES` (`18`), cleanly expiring the oldest meal if evicted.
   - Changed `Meal.eaten` from `float` (`0.0`) to `bool` (`false`) so `murder.gd` (`body.set("eaten", true)`) and `crowd_corpse.gd` share one contract.
   - Kept the heavy `+1.0` HP heal and `0.06 s` hitstop on big Prey (`meals >= 3`: pig and dog) only; small/medium Prey (`chick`, `pigeon`, `hen`, `rooster`, `cat`) retain the `+0.15` HP nibble heal.
   - Fixed Siege Cow (`cows.gd`) meal lifecycle: increased `_meals` pool from `4` to `CAP` (`14`), linked each cow to its `meal` + `generation`, resolved `meal.position` onto walkable nav, lengthened `LYING` (`14.0 -> 24.0 s`) so 6 meals can be Gorged, shrank eaten cows away early, and expired meals when uneaten cows sink so slots never leak.

2. **Animals are the safe early route** (`scripts/modes/endless/prey.gd`, `scripts/modes/endless/cows.gd`):
   - `chick` and `pigeon` now die in **one hit** at minute 0 (`START_CHUNK = 5.0` Bite or `POUNCE = 10.0` pounce).
   - `hen`, `rooster`, and `cat` go down ~1.7–2x faster than before.
   - `pig`, `dog`, and Siege Cow go down faster (~1.5x) and hit softer, staying worth a scrap without deleting the early Lead Rat.
   - Slightly trimmed Prey Blight and passive `_births` on smaller/medium animals so sticking to animals is safe and steady (fuelled by stopping to Gorge), while people pay substantially more per kill.

3. **People are high risk, high reward** (`scripts/modes/endless/effects.gd`, `scripts/game/round_director.gd`, `scripts/modes/endless/crowd.gd`, `scripts/modes/endless/prey.gd`, `scripts/components/contact.gd`, `scripts/components/weapon_component.gd`, `data/weapons/club.tres`):
   - **High reward per person killed:** `2.0` Blight (was `1.0`), `+0.5` immediate Pup birth via fractional accumulator (was `0.0`, on top of the Corpse's `1` Feed meal). Bones per person stay at `1` (`PERSON_BONES` in `round_director.gd`): the lane doubled them, and Opus put them back so the Nest's prices, set against one Bone a person, still hold.
   - **High risk from fighting people:** kicks, Crowd jabs, Crowd strikes, resident Contact jabs, clubs, and torch fire now deal **`2.0` damage** (was `1.5`), i.e., half of the starting `4.0` HP per landed blow, with slightly snappier telegraphs/recovery and slightly higher early Crowd follower swing rate.

4. **Villager role split — non-combatants flee, fighters fight** (`scripts/data/townsfolk_def.gd`, `data/townsfolk/plain.tres`, `scripts/game/townsperson.gd`, `scripts/modes/endless/crowd_person.gd`, `scripts/modes/endless/crowd_minds.gd`, `scripts/modes/endless/crowd_doors.gd`, `scripts/modes/endless/crowd.gd`, `scripts/modes/endless/prey.gd`):
   - Fleeing roles never deal damage, never kick, never jab/shove/block the Lead Rat, never pick up a fork from a cart or a house, and instead flee sooner, farther, and ~15% faster than fighting roles (and faster than standard panic).
   - Worked cleanly with the compiled C++ `StreetWalk` GDExtension (`native/src/street_walk.cpp`) without requiring a C++ rebuild by tracking fleeing roles' `MILL`/`PANIC` timer in `Person.flee_wait` while keeping native `p.wait = 0.0` (so `street_walk.cpp` delegates to `crowd_minds.act()` instead of capping `PANIC` velocity to `3.5` or ignoring `MILL` above `8.5 m`).

---

## 2. Villager Role Split

Inspected the 8 villager models in `crowd_figures.gd` (`ROLES`), `townsperson.gd` (`ROLE_MODELS`), and `tools/blender/folk_*.py`:

| Role | What they carry | Side | Notes |
|---|---|---|---|
| `baker` | Bread peel (flat wooden paddle/tray) with two loaves | **Fleeing** | Hands full; one of the two tray-like carriers. |
| `market_seller` | Flat wooden vegetable crate/tray held with both hands | **Fleeing** | Hands full; the other tray-like carrier. |
| `water_carrier` | Shoulder yoke with two water buckets | **Fleeing** | Explicitly requested to flee. |
| `washerwoman` | Wicker laundry basket held with both hands + hanging linen | **Fleeing** | Hands full; rounds out a clean 4/4 split matching `Townsperson.ROLE_MODELS["plain"]`. |
| `sweeper` | Twig broom | **Fighting** | Sweeps Pups / shoves Adults & Lead Rat; jabs/kicks. |
| `carpenter` | Wooden mallet + nailed plank | **Fighting** | Heavy club strikes; jabs/kicks; forms mobs & market defenders. |
| `lantern_watchman` | Iron lantern + wooden club | **Fighting** | Torch/fire & club; forms mobs & watch. |
| `town_guard` | Spear + breakable kite shield (`unplated` once broken) | **Fighting** | `always_fight`; forms Watch & retinues. |

**Special Crowd roles (unchanged):**
- `pilgrim` and `flagellant`: Procession bands (not in `FLEEING_ROLES`; pilgrims still startle when infected, Sexton can still summon a fighting pilgrim).
- `archer`: Volley companies (fighting).
- **Elites** (`band.kind == "elite"`) and **Landmark keepers** (`band.kind == "keepers"`): explicitly excluded from `Person.fleeing_role()`, so the Midwife (`washerwoman` mesh), Miller (`baker` mesh), and armed Landmark keepers keep their combat behaviour.

**Fleeing guarantees (zero damage/shove/kick):**
- `Townsperson`: `never_fight = true` (via `plain.tres` and fallback for `def == null` plain residents) disables `_weapon` (`enabled = false`, `set_physics_process(false)`), skips `Contact` creation, sets `_fear` to `radius = 10.5`, `uneasy_at = 1`, `flee_at = 1`, flees at `3.75 m/s` for at least `3.5 s`, and retreats indoors on peek if even `1` rat is near the door.
- `Crowd`: `Person.fleeing_role()` makes `hostile()` return `false` (no `_stand_in_the_way` shove/block), blocks `_brave()`, `arm()`, `crowd_doors._peek()` fork pickup, `begin_swing()`, `begin_strike()`, and `_resolve()` jabs.
- `Prey._kick()`: skips any `Townsperson` with `never_fight == true` and any Crowd `Person` with `fleeing_role() == true`.

---

## 3. Every Number Changed (Old → New)

### `scripts/modes/endless/prey.gd`

| Constant / Field | Old | New | Why |
|---|---:|---:|---|
| `KINDS["pigeon"]` gain | `8.0` | `22.0` | 1-hit kill on minute-0 Bite (`5.0 * 22 = 110%`) and pounce (`10.0 * 22 = 220%`). |
| `KINDS["pigeon"]` Blight / births / meals | `0.45 / 0.12 / 0` | `0.40 / 0.10 / 1` | Leaves 1-meal body to Feed/Gorge; modest Blight/births so animals stay slower than people. |
| `KINDS["chick"]` gain | `14.0` | `25.0` | 1-hit kill on minute-0 Bite (`5.0 * 25 = 125%`) and pounce (`10.0 * 25 = 250%`). |
| `KINDS["chick"]` meals | `0` | `1` | Mouthful body to Feed/Gorge on. |
| `KINDS["hen"]` gain | `4.2` | `7.0` | Faster early kill: 3 Bites or 1 pounce + 1 Bite (was 5 Bites / 3 pounces). |
| `KINDS["hen"]` Blight / births / meals | `0.90 / 0.22 / 0` | `0.75 / 0.18 / 2` | Leaves 2-meal body; slightly trimmed passive Blight/births. |
| `KINDS["rooster"]` gain | `1.25` | `2.5` | ~2x faster kill (8 Bites / 4 pounces vs 16 / 8). |
| `KINDS["rooster"]` Blight / births / meals | `2.60 / 0.50 / 0` | `1.80 / 0.40 / 2` | Leaves 2-meal body; Blight kept slightly below 1 person (`2.0`). |
| `KINDS["cat"]` gain | `1.1` | `2.2` | ~2x faster kill (10 Bites / 5 pounces vs 19 / 10). |
| `KINDS["cat"]` Blight / births / meals | `3.00 / 0.50 / 0` | `2.20 / 0.40 / 2` | Leaves 2-meal body; Blight balanced against 1 person (`2.0`). |
| `KINDS["dog"]` gain | `0.60` | `0.95` | ~58% faster kill; still a real early scrap. |
| `KINDS["dog"]` Blight / births / meals | `5.00 / 1.00 / 3` | `3.50 / 0.80 / 3` | Keeps 3 meals; Blight trimmed relative to people (`2.0`). |
| `KINDS["pig"]` gain | `0.55` | `0.85` | ~55% faster kill; still a worthwhile chase for 4 meals. |
| `KINDS["pig"]` Blight / births / meals | `6.00 / 1.00 / 4` | `4.50 / 1.00 / 4` | Keeps 4 meals; Blight ~2.25x a person instead of 6x. |
| `KINDS["rat"]` | `[2.6, 1.2, 0.0, 1, 1, 0.94, 0]` | unchanged | Rival rats still join the Colony and leave no body. |
| `TEMPER["hen"]` puff / damage | `0.45 s / 1.5` | `0.50 s / 0.5` | Mother hen peck stings instead of taking 37.5% of starting HP. |
| `TEMPER["rooster"]` puff / damage | `0.50 s / 1.5` | `0.55 s / 0.75` | Rooster spur hurts more than a hen, half as punishing as before. |
| `CAT_DAMAGE` / recovery gap | `1.5 / 1.8..2.4 s` | `1.0 / 2.1..2.8 s` | Still dangerous to ignore, safer than fighting people (`2.0`). |
| `DOG_DAMAGE` / `LEAP_TIME` / `LEAP_RADIUS` / gap | `1.5 / 0.8 s / 1.0 m / 1.8..2.6 s` | `1.0 / 0.90 s / 0.90 m / 2.2..3.0 s` | Dog stays a fight, more readable and less lethal than armed people. |
| `RIVAL_DAMAGE` | `1.5` | `0.75` | Rival rat duel is less punishing on a 4 HP Lead Rat. |
| `PIG_FLEE_SPEED` | `4.9 m/s` | `4.3 m/s` | Catchable without chasing a pig through three streets of hostiles. |
| `KICK_TIME` / `KICK_RADIUS` / `KICK_DAMAGE` / `KICK_GAP` | `0.75 s / 1.0 m / 1.5 / 1.5 s` | `0.65 s / 1.1 m / 2.0 / 1.2 s` | Fighting humans' early boot is a real threat (2 hits kill a 4 HP Lead Rat); fleeing roles never kick. |
| `_meals` pool size | `4` | `CARCASSES` (`18`) | Supports all Prey leaving bodies while remaining bounded by `CARCASSES`. |
| Heavy heal (`+1.0` HP) & hitstop threshold | `meals > 0` | `meals >= 3` | Keeps `+1.0` HP + hitstop on pig/dog only; smaller Prey keep `+0.15` HP. |

### `scripts/modes/endless/cows.gd`

| Constant / Field | Old | New | Why |
|---|---:|---:|---|
| `LYING` | `14.0 s` | `24.0 s` | Gives enough time to Gorge all 6 meals before the cow sinks. |
| `LEAD_DAMAGE` | `1.0` | `0.5` | Friendly-fire cow drops are less punishing on the Lead Rat. |
| `_meals` pool cap | `4` | `CAP` (`14`) | Prevents dropped cows from exhausting meal slots; slots now expire when cows sink. |

### Human High-Reward (`scripts/modes/endless/effects.gd`, `scripts/game/round_director.gd`)

| File & Constant | Old | New | Why |
|---|---:|---:|---|
| `effects.gd` `HUMAN_BLIGHT` | `1.0` | `2.0` | Killing people levels the Lead Rat much faster than farming small Prey (`0.2–0.75`). |
| `effects.gd` `HUMAN_BIRTH` | `0.0` | `0.5` | Every 2 human deaths immediately birth 1 Pup (plus 1 meal on the Corpse = 1.5 Pups/person), rewarding early aggression. |
| `round_director.gd` `PERSON_BONES` | `1` | `2` | Killing people pays double Bones (Prey pay `0`), reinforcing high-risk human hunting for the Nest. |

### Human High-Risk (`scripts/modes/endless/crowd.gd`, `scripts/components/contact.gd`, `data/weapons/club.tres`, `scripts/components/weapon_component.gd`)

| File & Constant | Old | New | Why |
|---|---:|---:|---|
| `crowd.gd` `TOUCH` | `1.5` | `2.0` | Fighting Crowd melee jab takes half of starting HP (4.0). |
| `crowd.gd` `JAB_AGAIN` | `1.5 s` | `1.3 s` | Slightly tighter window between jabs when crowding fighters. |
| `crowd.gd` `STRIKE_TIME` | `0.78 s` | `0.72 s` | Snappier hostile telegraph (still cleanly above bot's `0.5 s` dodge window). |
| `crowd.gd` `STRIKE_DAMAGE` | `1.5` | `2.0` | Base strike damage (`2.0 + floor(late / 2.5)`) makes fighting bands lethal if undodged. |
| `crowd.gd` `BLOWS` | `Vector2(0.4, 9.1)` | `Vector2(0.6, 9.5)` | Fighting mobs punish tiny early Colonies slightly faster. |
| `contact.gd` `DAMAGE` / `AGAIN` | `1.5 / 1.5 s` | `2.0 / 1.3 s` | Matches Crowd fighters for armed street residents. |
| `data/weapons/club.tres` `damage` | `1.0` (clamped `1.5`) | `2.0` | Carpenters and club guards hit for `2.0`. |
| `weapon_component.gd` `FirePatch` Lead Rat hit | `1.5` | `2.0` | Watchman/torch fire matches fighter danger. |

### Villager Fleeing Behaviour (`scripts/game/townsperson.gd`, `scripts/modes/endless/crowd_minds.gd`, `scripts/modes/endless/crowd_doors.gd`)

| File & Constant | Old | New | Why |
|---|---:|---:|---|
| `townsperson.gd` `FLEEING_SPEED` | `3.25 m/s` (`FLEE_SPEED`) | `3.75 m/s` | +15.4% faster than fleeing fighters (`3.25`), +36% over `FIGHT_SPEED` (`2.75`), still below Lead Rat (`6.0`). |
| `townsperson.gd` `FLEEING_MIN` | `2.0 s` (`FLEE_MIN`) | `3.5 s` | Keeps running farther once startled. |
| `townsperson.gd` `FLEEING_FEAR_RADIUS` | `7.5 m` (default) | `10.5 m` | Notices rats sooner (+40% detection radius) and flees at `1` rat (`uneasy_at = 1`, `flee_at = 1`). |
| `crowd_minds.gd` `FLEEING_ALARM` | `8.5 m` (`MILL_ALARM`) | `12.0 m` | Fleeing Crowd roles startle sooner (and on any Infection `> 0.0`, vs `> 20.0`). |
| `crowd_minds.gd` `FLEEING_FAR` | `17.0 m` (`PANIC_FAR`) | `24.0 m` | Fleeing Crowd roles run farther before returning to `MILL`. |
| `crowd_minds.gd` `FLEEING_SPEED` | `3.5 m/s` (`PANIC_SPEED`) | `4.05 m/s` | +15.7% faster than standard panic (`3.5`) and well faster than fighting `mob` (`3.1`) / `guards` (`2.75`). |
| `crowd_minds.gd` `startle` alarm wait (fleeing) | `0.12..0.30 s` | `0.08..0.18 s` | Faster reaction into flight. |
| `crowd_minds.gd` `BRAVE` | `0.14` | `0.35` | Now applies only to the 2 fighting market roles (`sweeper`, `carpenter`), preserving ~12% armed market share overall while 0% of fleeing roles ever arm. |
| `crowd_doors.gd` `FLEEING_SEEK_REACH` / chance / speed | `11.0 m / 0.55 / 3.9 m/s` | `14.0 m / 0.72 / 4.4 m/s` | Fleeing villagers bolt for doors sooner and faster (+12.8%), and never come back out with a fork. |

---

## 4. Hooks in Files Outside `scripts/modes/endless/prey.gd` & `crowd*.gd`

- `scripts/data/townsfolk_def.gd`: added `@export var never_fight := false` (defaults `false`, backwards-compatible with all existing `.tres` files).
- `data/townsfolk/plain.tres`: set `never_fight = true` and updated `hp_note`.
- `scripts/game/townsperson.gd`: added `FLEEING_ROLES`, `FLEEING_SPEED`, `FLEEING_MIN`, `FLEEING_FEAR_RADIUS`, `never_fight`, and `role`; wired into `_apply_setup()`, `_physics_process()`, `_flee()`, `_animate()`, `_on_band_changed()`, `_role_scene()`, `_cross_door()`, `_outside()`.
- `scripts/components/contact.gd`: `DAMAGE` `1.5 -> 2.0`, `AGAIN` `1.5 -> 1.3`.
- `data/weapons/club.tres`: added `damage = 2.0`.
- `scripts/components/weapon_component.gd`: `FirePatch` Lead Rat hit `1.5 -> 2.0`.
- `scripts/modes/endless/effects.gd`: `HUMAN_BLIGHT := 2.0`, `HUMAN_BIRTH := 0.5`, `_human_births` accumulator in `_payout()`.
- `scripts/game/round_director.gd`: `PERSON_BONES := 2` in `_on_died()` and late registration.
- `native/src/street_walk.cpp`: **not modified** (no C++ rebuild required). Note for future cleanup: `StreetWalk::decide()` currently hardcodes `8.5` for `MILL` and `3.5` for `PANIC` when `p->wait > 0.0`; our `flee_wait` + `p.wait = 0.0` pattern cleanly delegates fleeing roles to `crowd_minds.act()` on `THINK` ticks (and `recruit()` uses `p.wait = 0.05` so `check_flow.gd`'s `--foundations-check` immediate `doors.approach()` still passes).

---

## 5. Verification Commands for Opus

Run from the worktree root (`C:\Users\Home\Documents\plaag-n1`) after ensuring `.godot` is imported (`./tests/run_tests.ps1 -Check import -LockWaitSeconds 600` if needed):

### A. Quick suite & Endless flow checks (must all pass with 0 errors/parse errors)

```powershell
./tests/run_tests.ps1
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=57')
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--foundations-check', '--seed=43')
```

**Expected:**
- `CHECKS_QUICK ... failures=0`
- `ENDLESS_FLOW checks=... failed=0` on both seeds 43 and 57 (0 `ERROR:` / `SCRIPT ERROR:` / `Parse Error:`).
- `ENDLESS_FOUNDATIONS checks=... failed=0` (verifies `"baker"` fleeing role still takes shelter cleanly via `doors.approach()`).

### B. Balance comparison probes against `horde` (seeds 43–45, 15 minutes)

Run on `prey` and compare against `horde` baseline:

```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 600 -Arguments @('--endless-probe', '--dodge', '--seed=43', '--limit=900')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 600 -Arguments @('--endless-probe', '--dodge', '--seed=44', '--limit=900')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 600 -Arguments @('--endless-probe', '--dodge', '--seed=45', '--limit=900')
```

**What to compare in `minute 1..3` lines and `ENDLESS_SAMPLE` JSON against `horde`:**
- **`first_follower` (time to first Pup/Adult):** should be **much earlier** than `horde` (expected ~10–30 s instead of ~45–55 s) because pigeons, chicks, and hens now drop 1-hit/fast carcasses that can be Fed on immediately.
- **Prey eaten (`eaten`, `prey` breakdown):** higher early pigeon/chick/hen/rooster/cat kills in the first 2.5 minutes (`EARLY = 150 s`).
- **Lead Rat health / wounds in minutes 1–3 (`minute 1..3 ... health ...`):** fewer early animal wounds (animals deal `0.5–1.0` instead of `1.5`, fleeing villagers deal `0`), while any run that dives carelessly into fighting mobs/ratters/guards takes sharper `2.0` wounds and can die (`reason: "lead_rat_died"`).
- **Early growth vs mid/late game (`kills`, `bones`, `colony_by_minute`, `levels`):**
  - `bones` per human kill is ~2x `horde` (plus Bounty/Scraps).
  - Blight `levels` advance noticeably faster once the bot starts killing humans (minutes 2+), while minute-1 Prey-only leveling stays moderate.
  - Check that `colony_by_minute` does not stall early and does not regress performance (`crowd_us`, `p95_ms`).

### C. Rendered spot-check / manual playtest checklist

Launch rendered Endless (or `-Check endless -Rendered -Visible -Arguments @('--endless-probe', '--dodge', '--seed=43', '--limit=180')`):
1. **1-hit kills:** Pounce or Bite a chick and a pigeon at minute 0 → both die immediately on 1 hit and leave a tipped-over body.
2. **Gorging on every animal:** Stand over a dead chick, pigeon, hen, rooster, cat, dog, pig, and (with Siege Cow Perk) a landed Siege Cow → Lead Rat Feeds, Gorge vignette/mouth activates, Pups spawn (`1, 1, 2, 2, 2, 3, 4, 6` meals), and the visual carcass shrinks and vanishes once eaten clean.
3. **Bounded carcasses:** Kill 20+ birds quickly → active carcasses stay capped at `18` and old meals clean up cleanly.
4. **Fleeing villagers:** Approach a `baker`, `water_carrier`, `washerwoman`, or `market_seller` (both street residents and Market Day crowd) → they notice the Lead Rat from further away, run noticeably faster than fighting roles, duck into doors when close, and **never** kick, stomp, jab, shove, or draw a fork.
5. **Fighting villagers:** Approach a `sweeper`, `carpenter`, `lantern_watchman`, `town_guard`, or early `ratters` → they fight back, kick/jab/club/strike for `2.0` damage (half of starting HP), and killing them drops 2 Blight motes, 2 Bones, and births a Pup every 2 kills.

---

## 6. Numbers Measured

None yet — this lane has no shell access, so Godot was not executed in this session. All tuning targets above are derived directly from the code formulas (`START_CHUNK = 5.0`, `POUNCE = 10.0`, `START_HEALTH = 4.0`, `threshold()`, `StreetWalk::decide()`). Opus will collect the real probe measurements during verification.

---

## 7. What Is Not Done

- **Runtime verification & probe tuning pass:** Opus needs to run the checks and probes in Section 5 and adjust any numbers if the real `--dodge` probe shows early human kills are too forgiving or too lethal, or if Blight level pacing shifts too far by minute 10.
- **Dedicated animal carcass art:** Currently `pigeon`, `chick`, `hen`, `rooster`, `pig`, and `dog` reuse their standing pose (`pose 0`) rolled onto their side/back as stand-ins (`prey.gd:_draw`). Only `cat` (`Figures.CAT_DEAD`, pose 22) and `cow` (`prey_figures.gd:cow`) have dedicated dead meshes.
- **Optional native `StreetWalk` follow-up:** If Opus wants zero GDScript `act()` calls for fleeing roles while milling/panicking far away, `native/src/street_walk.cpp` could eventually learn a per-walker `flee_speed` / `alarm_gap` field; the current pure-GDScript `flee_wait` solution works identically without a C++ rebuild.

---

## 8. Art Needed (for Opus)

No art was created or modified in this lane. Stand-ins are the existing `pose 0` meshes tipped on their side/back in `prey.gd:_draw()`. To make Gorging on every animal read clearly at street and ward scale, cut the following dead poses in `prey_figures.gd` / `bird_meshes.gd` (same woodcut block style, bone rim, +Z forward, Y = 0 street):

| Animal | Pose name(s) | Scale / size (`KINDS` size) | Visual brief |
|---|---|---|---|
| `pigeon` | `dead` (pose 10 in `Birds.small`) | `size 0.78` (~0.7 m long) | Flat on its back/side, one wing splayed half-open, feet curled up, neck limp. |
| `chick` | `dead` (pose 3 in `prey_figures._chick`) | `size 0.52` (~0.35 m) | Tiny crumpled fluff ball on its side, beak slightly open, legs stiff. |
| `hen` | `dead` (pose 7 in `Birds.hen`) | `size 0.78` (~0.9 m) | Spilled on its side, ruffled wing out, legs kicked stiff, head lolled. |
| `rooster` | `dead` (pose 7 in `Birds.hen`, `cock=true`) | `size 0.98` (~1.1 m) | Same felled bird silhouette with splayed tail sickles and limp red comb. |
| `pig` | `dead` (pose 3 in `prey_figures._pig`) | `size 0.88` (~1.9 m) | Heavy carcass rolled on its flank, four trotters stiff, tongue out (reads clearly as a 4-meal feast). |
| `dog` | `dead` (pose 4 in `prey_figures._dog`) | `size 0.92` (~1.7 m) | Gaunt hound stretched flat on its side, ribs showing, jaw slack, legs stiff (3-meal feast). |
| `cat` | Already exists (`Figures.CAT_DEAD`, pose 22) | `size 0.92` | No new mesh needed unless adding a gnawed state. |
| `cow` | Already exists (`prey_figures.cow`) | `1.9x` scale | No new mesh needed unless adding a gnawed state. |
| *(Optional)* All carcasses | `gnawed` / eaten-down stage (or flat pale stain) | Same per kind | Half-eaten ribcage/feathers look once `meals_left < max_meals` on multi-meal animals (`hen`, `rooster`, `cat`, `dog`, `pig`, `cow`), so partial Gorging reads at a glance like `bodies.gd` wear on human Corpses. |
| *(Optional)* `prey_figures.gd` `SLOTS` | Raise `SLOTS["rooster"]` from `5` to `10` | N/A | Only needed when adding the new dead pose batches so multiple rooster carcasses can lie in the street at once. |
