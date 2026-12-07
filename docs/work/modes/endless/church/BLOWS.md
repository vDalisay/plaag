# BLOWS Lane Handover — Screen-Wide Blows for Street Church Foes

- **Branch / worktree:** `blows` (`C:\Users\Home\Documents\plaag-blows`), cut from `horde`
- **Decision:** `docs/plan/feel-and-telling.md`, Decision 10 (2026-12-07)
- **Scope:** Code only, using existing art and `church/light.gd` patches as stand-ins. Sealed end bosses (`reliquary_sealed.gd`, `bell_sealed.gd`, `sealed_fight.gd`, `archangel.gd`) were not touched.
- **Shell status:** No shell available in this session; changes are left uncommitted in the worktree for Opus to run checks, films, art pass and commit.

---

## What is done

### 1. Shared controller: `scripts/modes/endless/church/great_blow.gd`
New `RefCounted` helper owning everything shared across the three open-street Church foes:
- **Charge:** `CHARGE_TIME := 2.2` s (`Phase.CHARGING` -> `Phase.STRIKING`).
- **Cadence & gating:** `FIRST_DELAY := 40.0` s after arrival, then `CADENCE := 45.0` s between blows while alive.
  - `blocked()` refuses casting while the foe is dead (`over`), warded (`raid.active`), exhausted (`raid.exhausted > 0.0`), open to bites (`raid_open()`), shrugging (`shrug.active` or `raid.shrug.active`), or within `SHRUG_GRACE := 6.0` s after any shrug strike (tracked across both `foe.shrug.strikes` and `foe.raid.shrug.strikes` via `sync_timers(delta)`).
  - `begin_charge()` re-checks `blocked()` and `advance()` aborts a charge if the foe becomes blocked mid-charge.
- **Reach from camera view:** `view_rect(game)` reads `game.crowd.view` (with `game.view_rect()` fallback if unpopulated). `reach_from(game, origin)` computes the farthest distance from `origin` (XZ) to all four corners of `game.crowd.view` (guaranteed `>= view_half_diagonal(game)`) plus `REACH_MARGIN := 10.0` m, so every blow crosses past every edge and corner even at 3440x1440 ultrawide or when the foe stands off-centre.
- **Harm & Colony cap:**
  - `COLONY_CAP := 0.12` (`max_seared(colony_size) = floori(COLONY_CAP * float(colony_size))`, matching `bosses/shrug.gd`'s floor convention so a blow never exceeds 12%).
  - Snapshots `before = foe.colony_size()` at the moment the charge completes (`"strike"`), caps cumulative follower sears via `colony.sear_followers(inside, room, dice, ash)` (guarded by `if room > 0:` because `sear_followers` treats `most <= 0` as unlimited).
  - Lead Rat hit: `usual_lead_damage * LEAD_MULT` (`LEAD_MULT := 1.5`), at most once per great blow (`hit_lead`), respecting `_lead_rest` (`LEAD_REST := 0.9` s), `is_dead`, `is_hidden`, and `lead.hit()`'s own guards.
- **Impact feel:** `impact_cue()` fires on strike with `SHAKE := 0.4`, `HITSTOP_TIME := 0.06`, `HITSTOP_SCALE := 0.10` (priority 2) and `InkEffects.disturb_at(tree, origin, DISTURB_RADIUS)` — matching `scripts/game/exterminator.gd` `_on_warded()`.
- **Film flag:** Reads `--church-great` from `OS.get_cmdline_user_args()` in `setup()`; sets `film_fast = true` and `cool = FILM_DELAY` (`3.0` s) so the foe casts its great blow 3 s after arrival.

### 2. Shared encounter wiring: `scripts/modes/endless/church/encounter.gd`, `schedule.gd`, `film.gd`
- `encounter.gd`:
  - Added optional `var great: GreatBlow = null` (stays `null` on all sealed bosses, so `archangel.gd`, `sealed_fight.gd`, `reliquary_sealed.gd`, and `bell_sealed.gd` are completely unaffected).
  - Added `init_great_blow(usual_lead_damage)`.
  - `tick(delta)` calls `great.sync_timers(delta)` right after `raid.tick(delta)` / `shrug.tick(delta)` (and also when `raid.tick(delta)` returns `true`), so shrug strikes are captured before `step(delta)` runs and cadence/shrug grace never miss a Ward shrug.
  - `hush()` and `fall()` cancel `great`.
- `schedule.gd`:
  - `holds_page()` returns `true` while any active foe's `great.active()` is true (so Perk hands wait until the blow finishes, matching normal tells).
  - `_held()` (Hourglass) returns `false` while `e.great.active()` is true (so an already-begun great blow plays out whole).
- `film.gd`:
  - Extended `STATES` for `reliquary`, `inquisitor`, and `bell` with `"great"` so `--church-film` never indexes out of bounds.
  - Added `great-charge` (captured at 1.1 s into the 2.2 s charge) and `great-strike` (captured at 0.45 s into the strike) exposures when `foe.great.active()`.

### 3. The three street Church foes
Each foe defines only its own shape, existing stand-in pose, danger zones, dev-bot `bait()` dodge, and existing strike visual cues:

- **Reliquary — "the doors thrown wide" (`scripts/modes/endless/church/reliquary.gd`):**
  - Stops walking in `GREAT` state when `great.ready() and held >= 2` (aborts if `held < 2`).
  - Uses `Light.CONE` with `ARMS = 3`, `GREAT_HALF = 0.34` rad (~39° per arm, ~81° dark wedge between arms), `GREAT_HOLE = 1.8` m, length `great.reach`.
  - Starts with the Lead Rat centred in a dark wedge (`atan2(off.z, off.x) + PI / ARMS`).
  - During `CHARGE_TIME` (2.2 s): `patch.warn(u)` thickens the enemy-ink strokes inward; holds existing `shrine1` -> `shrine2` open pose while bearers brace in `heave1`/`heave3`.
  - On strike: burns for `GREAT_BURN = 4.4` s, sweeping `GREAT_TURN = TAU / 3.0` (exact one-third turn at ~0.476 rad/s), with Reliquary's existing blaze rock, kneeling escort, and blaze spears.
  - Lead Rat hit: `LEAD_DAMAGE = 0.75` × `1.5` = `1.125`.

- **Inquisitor — "the great cross" (`scripts/modes/endless/church/inquisitor.gd`):**
  - Enters `GREAT` state from `STALK` when `great.ready()`.
  - Centres the cross near the Lead Rat (`lead.global_position + lead.velocity.limit_length(4.0) * 0.35`, flat on XZ), alternating cardinal (`0`) and saltire (`PI/4`) on successive casts.
  - Uses `Light.CROSS` with `size = Vector2(great.reach, GREAT_HALF)` (`GREAT_HALF = 1.45` m half-width; the four quarters between arms are the dodge).
  - During `CHARGE_TIME` (2.2 s): `patch.warn(u)` shows the full-screen cross outline in enemy ink while its centre spine thickens; holds existing `inq_raise0` -> `inq_raise1` pose facing the Lead Rat.
  - On strike: burns for `GREAT_BURN = 2.6` s, searing on the cross first (then hub knockback at `r = 3.4` m + 4 long spears along the arms, matching his existing cross-burn cues), using `inq_strike` -> `inq_pray0/1`.
  - Lead Rat hit: `LEAD_DAMAGE = 1.0` × `1.5` = `1.5`.

- **Bell of Saint Roch — "the great toll" (`scripts/modes/endless/church/bell.gd`):**
  - Enters `GREAT` state from `ROLL` when `great.ready()`.
  - Computes one generous dodge gap (`GREAT_GAP_HALF = 0.44` rad, ~50° opening, scaled gently by `pilgrimage`) offset from the Lead Rat and validated via `_keep_gap_reachable(_great_gaps, GreatBlow.CHARGE_TIME)`.
  - During `CHARGE_TIME` (2.2 s): opens two `Light.RING` patches with the same gap — `_great_preview` spanning `r = 2.0..great.reach` so the full screen-wide shape and gap wedge are visible from `t = 0`, and `_great_charge` around the bell thickening from half-width `0.25` m to `1.40` m as `u` goes `0..1`. Bell pulls back to `swing = -0.95` while the ringer holds `ring0`/`ring1`/`ring2`.
  - On strike: closes previews and launches `_great_ring` (`Light.RING`, `GREAT_THICK = 1.35` m, `GREAT_SPEED = 16.0` m/s) expanding from `r = 1.5` m past `great.reach`, using Bell's 12-spear toll cue and swept-band hit testing (`[_great_prev_r - GREAT_THICK, _great_r + GREAT_THICK]`) every tick so fast rings cannot tunnel past stationary rats. After clearing `great.reach`, finishes the blow and enters `HANGING` (`left = HANGS`) so the player can punish the ringer.
  - Note: Does not call `squares.fell()` at screen-wide reach so it does not demolish dozens of houses across chunks.
  - Lead Rat hit: `LEAD_DAMAGE = 1.25` × `1.5` = `1.875`, plus `1.5` m outward knockback.

### 4. Checks: `check_great_blows()` in `scripts/modes/endless/check_flow.gd`
Awaited immediately after `await check_fights()` in `exercise()`. For each of `reliquary`, `inquisitor`, `bell`:
1. Spawns the foe in a cleared Square and moves the Lead Rat beside it.
2. Places the foe in its open/exhausted window (`raid.exhausted = 2.0` for Reliquary; `OPEN` for Inquisitor; `HANGING` for Bell) with `cool = 0.0` and confirms `blocked()`, `not ready()`, `not begin_charge()`, and `casts` stays unchanged over 6 physics frames. Also confirms `shrug_cool = SHRUG_GRACE` blocks casting.
3. Releases the blocker and confirms the blow enters `CHARGING` with `strikes == 0` and `charge_progress() > 0.0` before striking.
4. Confirms `great.reach >= GreatBlow.view_half_diagonal(scene)`.
5. Places 20 plain Adult rats in a walkable dodge spot and `>= 36` (always strictly `> 12%` cap) plain Adult rats on a walkable spot on the shape, advances through the strike, and confirms:
   - All 20 dodge rats survive (`dodge_alive == 20`).
   - Shape rats are seared to the exact 12% cap (`seared == cap == GreatBlow.max_seared(before)`), `shape_killed == cap`, and remaining shape rats survive (`shape_alive > 0`).
6. Cleans up test rats, foe, light patches, and queued plates before restoring scene state.

---

## Numbers & design decisions (code-verified; runtime measurement pending Opus)

| Constant / Value | Value | File |
|---|---|---|
| `CHARGE_TIME` | `2.2` s | `church/great_blow.gd` |
| `FIRST_DELAY` / `CADENCE` | `40.0` s / `45.0` s | `church/great_blow.gd` |
| `SHRUG_GRACE` | `6.0` s | `church/great_blow.gd` |
| `FILM_DELAY` (`--church-great`) | `3.0` s | `church/great_blow.gd` |
| `REACH_MARGIN` | `10.0` m past farthest view corner | `church/great_blow.gd` |
| `COLONY_CAP` | `0.12` (`floori(0.12 * colony_size)`) | `church/great_blow.gd` |
| `LEAD_MULT` | `1.5` (Reliquary `1.125`, Inquisitor `1.5`, Bell `1.875`) | `church/great_blow.gd` |
| `SHAKE` / `HITSTOP_TIME` / `HITSTOP_SCALE` | `0.4` / `0.06` s / `0.10` (matches `exterminator.gd` `_on_warded`) | `church/great_blow.gd` |
| Reliquary great blaze | 3 arms, `GREAT_HALF = 0.34` rad, `GREAT_HOLE = 1.8` m, sweeps `TAU/3` over `4.4` s | `church/reliquary.gd` |
| Inquisitor great cross | 4 arms, `GREAT_HALF = 1.45` m, burns `2.6` s | `church/inquisitor.gd` |
| Bell great toll | 1 gap (`GREAT_GAP_HALF = 0.44` rad), `GREAT_THICK = 1.35` m, `GREAT_SPEED = 16.0` m/s | `church/bell.gd` |

**Decisions taken without asking:**
- **Reach from off-centre bosses:** Used `maxf(half_diagonal, farthest_view_corner_from_origin) + 10.0` so the light genuinely crosses past every edge of a 3440x1440 screen even when the boss stands near one side of the frame.
- **Film flag priority:** Under `--church-great`, each foe holds off starting its ordinary attack before its first great blow (`not (great.film_fast and great.casts == 0)`) so the great blow reliably starts right at 3.0 s after arrival instead of being delayed behind a 5–8 s normal attack cycle.
- **Bell post-toll recovery:** After the great toll clears `great.reach`, Bell transitions to `HANGING` (`left = HANGS`), matching its ordinary toll-then-punish rhythm (and leading naturally into its shrug + 6 s grace).
- **Bell house felling:** Skipped `squares.fell()` on the screen-wide toll to avoid demolishing dozens of houses across multiple chunks.
- **Colony cap rounding:** Used `floori(COLONY_CAP * float(colony_size))` (same as `bosses/shrug.gd`) so a blow never sears more than 12% of the Colony.

---

## What is not done

- **No runtime execution in this session** (shell disabled): Godot parse/run, `--endless-check` on seeds 43 and 57, bot runs, 3440x1440 films, and git commit remain for Opus.
- **Custom charge art** (listed below) remains for Opus.

---

## Hooks in files outside `scripts/modes/endless/church/`

- `scripts/modes/endless/check_flow.gd`: Added `GreatBlowScript` preload, `check_great_blows()`, and `await check_great_blows()` after `await check_fights()` in `exercise()`.
- `scripts/modes/endless/probe.gd`: Added a one-line comment documenting `--church-great` next to `--church-rats=`.

---

## Art needed (for Opus)

All three blows currently hold existing poses (`shrine1`/`shrine2` + `heave`, `inq_raise0`/`inq_raise1`, `ring0`/`ring1`/`ring2`) and existing `church/light.gd` patches. Dedicated charge drawings that would sell each 2.2 s build-up better:

1. **Reliquary — `shrine_wide` (doors thrown past 180°, saint's arm flared):**
   - **Where:** `scripts/modes/endless/church/works.gd` (`Works.list()`, `Works.SLOTS["shrine_wide"] = 2`), swapped into `reliquary.gd` `draw()` during `state == GREAT`.
   - **Size / scale:** Same shrine footprint and `BIG := 1.72` scale at `POLE := 1.98` as `shrine2`, with door leaves swung wider (`open ~ 1.35`–`1.45` so leaves fold flush against the casket flanks), stronger bone/enemy-ink doorway rays tearing past the eaves, and the saint's two-fingered hand on the roof framed by sharp enemy-ink radial nicks so it reads at 3440x1440 zoom.
   - **Current stand-in:** `shrine1` (first 35% of charge) -> `shrine2` (rest of charge and burn), bearers in `heave1`/`heave3`.

2. **Inquisitor — `inq_great_charge` and `inq_great_strike` (two-handed high cross-plant):**
   - **Where:** `scripts/modes/endless/church/people.gd` (`_inquisitor()`), swapped into `inquisitor.gd` `draw()` during `state == GREAT`.
   - **Size / scale:** Same Inquisitor figure scale `BIG := 2.35` (`HIM` base + `cross_staff` at `1.22`x).
   - **Poses:**
     - `inq_great_charge`: Both hands gripping the cross staff raised straight overhead (taller silhouette than `inq_raise1`, hood tipped back, sleeves flung wide, enemy-ink rim on the cross catching the eye).
     - `inq_great_strike`: Deep two-handed downward slam driving the foot of the cross into the cobbles (more dramatic forward lean than `inq_strike`).
   - **Current stand-in:** `inq_raise0` -> `inq_raise1` during charge, `inq_strike` -> `inq_pray0/1` during burn.

3. **Bell of Saint Roch — `ring_great` (ringer hanging off the taut rope at peak backswing) & bell crown flare:**
   - **Where:** `scripts/modes/endless/church/people.gd` (`ring_great`) and optional `bell_toll` / clapper pose in `works.gd`, swapped into `bell.gd` `_draw_ringer()` / `draw()` during `state == GREAT`.
   - **Size / scale:** Ringer at `SIZE := 1.35` mounted on the cart (`BIG := 1.48`, `RINGER_AT := Vector3(0, 1.2, -1.55)`).
   - **Poses:** `ring_great` — ringer lifted off the planks, both feet off the bed, hauling with full body weight while the bell hangs nearly inverted (`swing = -0.95`) with its pale clapper/tongue cocked visibly against the enemy-ink lip.
   - **Current stand-in:** `ring0` -> `ring1` -> `ring2` during charge, `ring2`/`ring3` during the toll.

4. **Optional visual polish for `Light.RING` warning during charge:**
   - Currently `bell.gd` pairs a full-reach `Light.RING` (`_great_preview`) with an inner thickening `Light.RING` (`_great_charge`) around the bell because `shaders/church/light.gdshader` does not vary `RING` `WARN` stroke thickness with `fill`. If Opus wants a single-patch thickening ring outline or louder screen-wide enemy-ink edges on `CONE`/`CROSS`/`RING`, that belongs in Opus's art/shader pass.

---

## Verification commands & probe flags for Opus

Run from the `C:\Users\Home\Documents\plaag-blows` worktree root (after ensuring `.godot` is imported per `docs/guidance/godot-tooling.md`):

### 1. Headless flow checks (seeds 43 and 57)
```powershell
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=57')
```
**Expected:**
- Clean parse, zero `ERROR:` / `SCRIPT ERROR:` lines, exit code `0`.
- `ENDLESS_FLOW ... failed=0`, including all `Great blow (reliquary|inquisitor|bell): ...` checks:
  - `spawned with GreatBlow`
  - `never cast while open`
  - `blocked within 6 s after a shrug`
  - `charges before it strikes`
  - `reach <X> m >= view half-diagonal <Y> m`
  - `rats in dodge survive (20/20 alive, strikes=1)`
  - `rats on shape seared up to cap and no further (seared==cap==killed, survived>0)`

### 2. Quick regression suite & Church check
```powershell
./tests/run_tests.ps1
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--church-check', '--seed=43')
```
**Expected:** Exit `0`, zero regressions on sealed bosses (`reliquary_end`, `bell_end`, `archangel`) and quick checks.

### 3. Rendered 3440x1440 films for each street Church foe (`--church-great`)
```powershell
# Reliquary — "the doors thrown wide"
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 3440x1440 -TimeoutSeconds 120 -Arguments @('--endless-probe', '--bot', '--church-bot', '--church=reliquary', '--church-great', '--church-film', '--church-rats=120', '--seed=43', '--limit=18')

# Inquisitor — "the great cross"
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 3440x1440 -TimeoutSeconds 120 -Arguments @('--endless-probe', '--bot', '--church-bot', '--church=inquisitor', '--church-great', '--church-film', '--church-rats=120', '--seed=43', '--limit=18')

# Bell of Saint Roch — "the great toll"
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 3440x1440 -TimeoutSeconds 120 -Arguments @('--endless-probe', '--bot', '--church-bot', '--church=bell', '--church-great', '--church-film', '--church-rats=120', '--seed=43', '--limit=18')
```
**Expected in each run's `builds/test-runs/<run>/` output:**
- `<kind>-great-charge.jpg`: Full-screen enemy-ink telegraph reaching past every edge of the 3440x1440 frame while the foe holds its charge pose (`shrine2`, `inq_raise1`, `ring2` + cocked bell), with the dodge clearly legible (3 dark wedges / 4 quarters / 1 ring gap).
- `<kind>-great-strike.jpg`: Lit white/enemy-ink blow extending past every edge of the 3440x1440 frame, with camera shake and the foe's blaze/cross/toll spears.
- Add `--film-every=0.5` if a continuous frame strip of the 2.2 s thickening charge and Reliquary's 1/3-turn sweep / Bell's expanding ring is wanted.

### 4. Headless endurance bot run (natural 40 s / 45 s cadence & shrug grace)
```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -Arguments @('--endless-probe', '--bot', '--church-bot', '--church=reliquary,inquisitor,bell', '--church-rats=140', '--spared', '--seed=43', '--limit=240')
```
**Expected:** All three street foes spawn in turn, fight normally, cast their great blows on the 40 s / 45 s cadence without crashing or leaking light patches, and never cast while open/exhausted/shrugging.

## Films

`films/blows/` holds contact sheets from `--church-bot --church=<kind> --church-great --church-film --church-rats=120 --seed=43` at 3440x1440, one frame every 0.5 s. The film bot stands in the gap each blow leaves (between the Reliquary's arms, in the Bell's gap wedge), so the strike lights the rest of the street around it. The Inquisitor's cross reads plainest; the Reliquary and the Bell are often struck from off the screen, so their charge shows as long edges coming in from the side.
