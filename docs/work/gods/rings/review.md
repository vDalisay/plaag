# Rings review · 13 December 2026

Worktree `gods-rings` started clean at `6e6949e8`. Changes are uncommitted. The evidence paragraph in `docs/handoffs/gods-rings.md` records the Town runs.

## Review frames

These 1280 × 720 frames come directly from isolated rendered Endless runs. The hands, grants and street stage were set up for inspection.

- [Oath and two missing prerequisites](oath-and-brings.jpg) shows Black Wings swearing to the Great Crow and bringing Carrion Call. Millwheel brings Tail Flail.
- [Temptation](temptation.jpg) shows Weeping Sores while sworn to the Rat Wheel and Great Crow. Both show 1 in 20.
- [The Great Crow and the Rat Wheel](two-forms.jpg) shows both at stage two at 3.4 s.
- [The smallest Rat King](rat-king-at-zero.jpg) shows the first charge alongside the Maw King. The base Arsenal was in force. At 9 s there were no loose Giants, mass was zero, and the Rat King was active.

## Files

Paths below start in `scripts/modes/endless/` except where noted.

| Files | Changes |
|---|---|
| `data/endless/perks/*.tres`, `perk_def.gd`, `abominations.gd` | 39 grey Colony Perks including the Forsworn's Sword, 56 Perks for the eight gods, four deferred and 41 parked. Eight new legendary resources and The Giants' Table. Removed 55 pair resources. Prices derive from Rings. |
| `sources.gd`, `round.gd`, `lean.gd` | Eligibility, automatic bases, oaths, Temptation limits, Wrath rolls, weighting, priority, Run snapshots, results and arrival plates. |
| `arsenal.gd`, `nest_upgrades.gd`, `scripts/ui/nest/{nest_cuts,nest_film}.gd` | Removed four god unlocks from the Nest and reused existing positions. All eight choices of Starting Lean, new Luck copy. |
| `picker.gd`, `picker_emblems.gd`, `picker_leaf.gd`, `scripts/ui/menus/gnaw_menu.gd` | Existing Ring paper, oath tab, missing base banner, both Wrath lines, accessible text. |
| `rites.gd`, `site_offers.gd`, `forsaking.gd`, `first_night/first_night.gd` | Projected trade and Chest inventory, price bands, Gallows, optional consequential Trophies, tutorial hand. |
| `street_arms.gd`, `titan.gd`, new `street_houses.gd`, `giants.gd`, `colony.gd`, `breeds.gd` | Active forms in Manifest order, separate growth, shared street damage, Giant feeding and knotting, five Breed levels. |
| `living_tide.gd`, `drowned_god.gd`, `great_crow.gd`, `great_bubo.gd`, `glutton.gd`, `murder.gd`, `grabs.gd`, `well.gd`, `pox.gd`, `sickness.gd`, `open_graves.gd`, `hellmouth.gd`, `plague_ship.gd` | Controller, weapon and house references. Removed combination-only effects. |
| `pair_powers.gd` and UID, `effects.gd`, `calamities.gd`, `siege_engine.gd`, `prey.gd`, `bosses/squares.gd`, `church/schedule.gd` | Deleted pair controller and hooks. Shared house service, form-aware readers and victory names. |
| `dev_menu.gd`, `probe.gd`, `draft_sim.gd`, `bosses/raid_probe.gd`, `art_film.gd`, `crow_dive_film.gd`, `evolutions_film.gd`, `tide_film.gd`, `street_study.gd` | Form-aware tools, first Manifest timing in the draft simulator, accelerated real hands and per-pick records. |
| `check_flow.gd`, `check_areas.gd`, `tests/{run_checks,rites_flow}.gd`, `GLOSSARY.md`, `docs/handoffs/gods-rings.md` | Updated existing scenarios, language and evidence. |

## Decisions to review

- Carrion Feast fell outside both lists. It is the 41st parked Perk. Unspecified parked Rings are green for bases and purple for upgrades. The deferred roster is `HELD_FOR_LATER`. Developer-only diagnostics can still exercise old effects. Removed unlock ranks survive. A saved Lean pointing to an unavailable god is off. Curse opens Revival using the first two existing chambers. The Rat King shares the Frenzy streets and Bands. Starting Lean retains its original world influence.
- The opening Blight hand reserves a Colony Perk. Every explicit level chosen counts toward that god's Lean, even after trade. A free prerequisite grants level one and its effects. It adds no second oath, Wrath roll or Lean increment. Giving up a Temptation removes its contribution to the odds. A Banish closes a missing base and does not skip a Ring. A Breed's five levels can account for 75% of births before normalization.
- Ordinary and marked hands count for the two-hand legendary guarantee, including fresh deals on reroll. A locked card is first. Overdue legendaries follow in longest-waiting order. A single Temptation slot takes precedence when multiple outsiders compete. Paid offers and fixed reward pools retain their price rules. Gallows pays the highest available earned band. An early boss can wear a lower Ring while purple is still closed. An oath or Temptation Trophy offers a free choice to leave it. Other Trophies still apply on contact. The First Night's second hand uses Blight Litter so it stays green.
- Both Patrons keep a Manifest place even if an outsider manifests first. All forms receive Surge. They keep their individual timers and share the street's hit budgets and house damage. Each replaces its own base weapon. A rearing Living Tide takes the front and the Rat King charges on the flank. Each active form counts deaths from its own arrival. The Rat King grows by fed mass alone. His existing figures are prepared on holding a Rat King Perk. The Maw King's drawing in `king.gd` is unchanged.
- Wrath uses the exact chance for each roll, rounded reciprocal odds up to 50%, then percentages. A turned Patron is marked once and announced through the HUD. The Wrath fight, sleeping Perks, its Trophy and renouncing await the next lane. Human-paced balance, controller feel and final art review are open.

## Art needed from Opus

All nine are static 100 × 100 emblem designs. The existing picker scales them to about 230 × 230 on a 264 × 430 leaf. Legendary emblems need to read as the whole god arriving. No new animation poses are required for these eight forms.

| Perk | Reused Perk ID | Motif and intended reading |
|---|---|---|
| The Giants' Table | `sewer_brutes` | Giants hunched over a litter at a low table. Feeding starts at 200. |
| The Rat Wheel | `lash` | Two wheels of braided rats rolling together. The flails have joined. |
| The Great Crow | `crow_call` | One diving crow with a Murder gathering at its wings. |
| The Great Bubo | `pox` | One swelling sore with branching veins cracking the street. |
| The Maw King | `pounce` | A crowned Lead Rat, jaws spread to swallow the Crowd. |
| The Living Tide | `press` | A crest of rats breaking forward in a Surge. |
| The Drowned God | `deep` | An eye above water with limbs reaching into the street. |
| The Black Mother | `march` | The horned Mother leading her young. |
| The Rat King | `crown` | Giants facing outward around a single knot of tails. Also needs a distinct insignia in the 100 × 100 Landmark mark on the existing board. |

## Isolated runner record

Every command ran in this worktree on Godot 4.6.3. Jobs were serialized. Each run ID below locates its own logs under `builds/test-runs/<ID>/<check>/godot.log`. PASS means exit 0. Failed invocations returned 1. Durations include slot waits. The first job was run as written. For each later job I used this temporary CA override around the listed command and removed it in the finally block.

```powershell
$ErrorActionPreference = 'Stop'
if (Test-Path -LiteralPath 'override.cfg') {throw 'Existing override file'}
$bundle = (python -c "from pip._vendor import certifi;print(certifi.where())").Replace('\','/')
if (-not (Test-Path -LiteralPath $bundle)) {throw 'No CA bundle'}
try {
  Set-Content -LiteralPath 'override.cfg' -Encoding utf8NoBOM -Value @('[network]',('tls/certificate_bundle_override="' + $bundle + '"'))
  ./tests/run_tests.ps1 <arguments below>
  $result = $LASTEXITCODE
} finally { Remove-Item -LiteralPath 'override.cfg' }
exit $result
```

### 20261213-141958-32864-4938b2c2 · FAIL run_checks 11,09s Unexpected Godot error: ERROR: Failed to read the root certificate store.

Quick. Windows root store unavailable. 138 checks passed, runner rejected the engine diagnostic.

```powershell
./tests/run_tests.ps1
```

### 20261213-142100-14612-5eab3842 · FAIL endless 125,20s Execution timed out after 125 seconds. [warnings: 81]

Preload failed on a duplicate local variable in check_flow.gd. Renamed it and reran.

```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 125 -Arguments @('--endless-probe','--bot','--seed=43','--limit=4')
```

### 20261213-142312-30376-48f18517 · PASS endless 24,42s

Two oaths, Temptations, two forms from actual picker choices.

```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 45 -Arguments @('--endless-probe','--bot','--quick-hands','--seed=43','--limit=35','--nest=wide_hand:2,grasp:2','--spared')
```

### 20261213-142354-28144-90aaf2f8 · PASS endless 43,25s

Rat King path with supplied followers.

```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 110 -Arguments @('--endless-probe','--bot','--quick-hands','--seed=43','--build=rat_king','--rats=340,600','--limit=35','--nest=wide_hand:2,grasp:2','--spared')
```

### 20261213-142449-31584-9885ea8b · PASS endless 38,41s

The first draft repeated the odds over the controls. Removed duplicate footer lines.

```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 420 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--bot','--seed=43','--spared','--fixed-kit','--grant=teeth,sinew,march','--film-hand=milk,upgrade_lash,swift','--film-hand=pox,upgrade_lash,litters','--grant-at=10:upgrade_lash,upgrade_march,manifest_danse','--grant-at=12:manifest_rat_wheel','--film=12.3,12.5,15.2,15.4','--limit=16')
```

### 20261213-142613-27668-c74a2a88 · PASS endless 40,18s

Final hand stills.

```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 360 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--bot','--seed=43','--spared','--fixed-kit','--grant=teeth,sinew,carrion','--film-hand=crow_wings,upgrade_lash,swift','--film-hand=pox,upgrade_lash,crow_peck','--grant-at=10:upgrade_lash,upgrade_crow_peck,manifest_great_crow','--grant-at=12:manifest_rat_wheel','--rats=65','--film=12.2,12.4,12.6,15.1,15.3,17.8,18.1','--limit=19')
```

### 20261213-142723-28860-c97cceb6 · PASS endless 44,09s

335 checks.

```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 315 -Arguments @('--endless-check','--seed=43')
```

### 20261213-143134-32720-1b463a08 · PASS endless 33,48s

Final street still.

```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 360 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--bot','--seed=43','--spared','--fixed-kit','--grant=teeth,sinew,carrion,crow_wings,upgrade_lash,upgrade_crow_peck,manifest_great_crow','--grant-at=3:manifest_rat_wheel','--rats=90','--hold-stage=2','--film=3.2,3.4,3.6,6.0,6.3,8.9,9.1','--limit=10')
```

### 20261213-143212-26096-d8c44c91 · PASS endless 10,71s

14 trade checks.

```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 180 -Arguments @('--endless-check','--rites-check','--trade-check','--seed=43')
```

### 20261213-143236-12976-7a29ad3b · PASS endless 17,23s

Two initial forms, bot takes the third as a Temptation.

```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 200 -Arguments @('--endless-probe','--bot','--quick-hands','--seed=43','--build=rat_king','--grant=press,numbers,upgrade_press,manifest_tide,deep,quarantine,upgrade_deep,manifest_drowned','--rats=230','--nest=wide_hand:2,grasp:2','--limit=50','--spared')
```

### 20261213-143355-33944-1fbf9617 · FAIL endless 36,00s exit 1

The old 29 m retreat fell inside the scaled Landmark boundary. Changed the test to use the site's radius.

```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 200 -Arguments @('--endless-check','--rites-check','--quest-tour','--seed=43')
```

### 20261213-143551-34460-4592b4d5 · PASS endless 32,25s

41 quest checks.

```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 200 -Arguments @('--endless-check','--rites-check','--quest-tour','--seed=43')
```

### 20261213-143628-15388-624e6906 · PASS endless 39,46s

336 checks including Walk on.

```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 315 -Arguments @('--endless-check','--seed=43')
```

### 20261213-143811-7268-ad7a0c98 · PASS endless 19,57s

61 First Night checks.

```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -Arguments @('--endless-check','--first-night=0','--first-night-check','--seed=43')
```

### 20261213-144051-24600-92f28fc6 · PASS endless 39,81s

336 checks after the Trophy changes.

```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 155 -Arguments @('--endless-check','--seed=43')
```

### 20261213-144145-30388-3dc64063 · PASS endless 136,93s

Small Rat King and Maw King on the base Arsenal.

```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 190 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--bot','--seed=43','--arsenal=base','--spared','--fixed-kit','--grant=pounce,belly,upgrade_pounce,manifest_maw,crown,king,giants_table','--grant-at=4:manifest_rat_king','--rats=30','--film=4.2,4.4,7.3,7.5','--limit=9')
```

### 20261213-144407-26668-ddd26b60 · FAIL import 160,94s Unexpected Godot error: ERROR: Failed to read the root certificate store.

Editor scan completed, generating street_houses.gd.uid. The runner flagged the Windows certificate error even with the project override. No script or resource errors.

```powershell
./tests/run_tests.ps1 -Check import -LockWaitSeconds 600
```

### 20261213-144655-22048-5de062fb · PASS run_checks 1,36s

138 checks passed.

```powershell
./tests/run_tests.ps1
```

### 20261213-144718-30860-f39c5362 · PASS endless 37,80s

Same two oaths and timings at 4.3 and 15.5 s, the same Temptations at 16.6 and 17.7 s, both forms at 21 s. At 35 s the Black Mother had 51 kills at stage one and the Great Bubo 31 at stage zero. Two Giants, mass 133. Combat outcomes varied across runs.

```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 130 -Arguments @('--endless-probe','--bot','--quick-hands','--seed=43','--limit=35','--nest=wide_hand:2,grasp:2','--spared')
```

### 20261213-144806-22924-f076dcf3 · PASS endless 11,17s

Base Arsenal, drafts only. Each of eight targeted builds reached its own first Manifest by 261 seconds. The follow policy also reached a first Manifest in all eight drafts.

```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 100 -Arguments @('--endless-probe','--bot','--seed=43','--arsenal=base','--draft-sim=8')
```

### 20261213-144921-33248-7719fbf2 · PASS run_checks 1,36s

138 checks passed after the final Nest wording change.

```powershell
./tests/run_tests.ps1
```

`git diff --check` exited 0. No work was staged or committed.
