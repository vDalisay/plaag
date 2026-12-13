# Beasts · 13 December 2026

Uncommitted in `gods-beasts`, based on `e2991eb0`. Opus has the look and play review. All work, including the clean `gods` measurement, took place in this worktree. I used the meshes already here and changed no art.

## What changed

Script names in this table are relative to `scripts/modes/endless/` unless given in full.

| Files | Change |
| --- | --- |
| `data/endless/perks/wyrm.tres`, `wyrm_hoard.tres`, `wyrm_embers.tres`, `wyrm_pyre.tres`, `wyrm_brimstone.tres`, `manifest_wyrm.tres` | The Wyrm's Skull and its dependents. Saint Anthony's Fire was already in this green Ring. |
| `data/endless/perks/rider.tres`, `hell_follows.tres`, `rider_sickle.tres`, `manifest_rider.tres` | The Pale Horse and its dependents. Powder Pups, Bloaters and Split Litter already had the right source and Rings. Bloaters still needs the Nest unlock and Split Litter brings Powder Pups. |
| `abominations.gd`, `sources.gd`, `lean.gd`, `dev_menu.gd`, `nest_upgrades.gd` | Offer ten Abominations, register the two signatures and forms, expose them in the dealer and developer menu and update the Bloaters description. I chose Contagion for the Wyrm and Carrion for the Rider. The Hellmouth stays parked. |
| `picker.gd`, `picker_emblems.gd`, `awakening.gd` | Short lines, oath warning and existing legendary emblems on arrival. |
| `round.gd`, `movement.gd`, `scripts/ui/hud_skill_slot.gd` | Oath changes the current input and its caption. Preserve the underlying choice and clocks, carry both companions in the Run snapshot and clear the figure cache between streets. |
| `scripts/game/colony.gd`, `colony.gd`, `forsaking.gd` | Report actual Adult falls. Settle pending events and remove only the chosen Adults from the native simulation without paying ordinary deaths twice. Keep the final companion level while a dependent Perk or Sacrifice needs it. |
| `bone_wyrm.gd`, `pale_rider.gd`, `beast_figures.gd` and their `.gd.uid` files | Two companions from the first green level. The same controllers handle their legendary changes. Pool each pose on first use in the street figures and cache the mesh. |
| `effects.gd`, `street_arms.gd`, `titan.gd` | Physics ticks, Surge, shared cut geometry and burning line, street placement, Manifest, sleep and wake. Neither companion gains stages from the generic kill counter. |
| `hellmouth.gd` | The existing maw controller can follow a ride with one jaw and pay Pups at its throat. |
| `bosses/wrath.gd` | Add the stationary Wyrm's gout and the Rider's charge to the existing warning, attack and recovery sequence. |
| `probe.gd` | Seed `--wyrm-held=N` and report held and swallowed counts in `ENDLESS_SAMPLE`. |
| `tests/run_checks.gd`, `check_flow.gd`, `tests/rites_flow.gd` | Update the catalogue and unlock expectations. Keep three checks in the existing live Round route. |
| `GLOSSARY.md`, `docs/handoffs/gods-beasts.md` | Sacrifice, held, hellfire and this evidence. |

## Decisions and tuning

| Level | Gout from the jaw | Breaths start every | Rider Infection before Might | Swallowed per Pup |
| --- | --- | --- | --- | --- |
| 1 | 6 m | 4.0 s | 180 | 3 |
| 2 | 7 m | 3.6 s | 240 | 2 |
| 3 | 8 m | 3.2 s | 300 | 1 |
| 4 | 9 m | 2.8 s | 360 | — |
| 5 | 10 m | 2.4 s | 420 | — |

- The Wyrm and Rider follow on opposite sides, 3.2 and 3 m out and 0.8 m behind. They catch up at 11 and 10 m/s and rejoin directly across gaps over 30 m. Their moving poses run at 12 drawings per second.
- A blue Wyrm Perk brings the Skull if the green was Fire. Swearing before the 90 s Movement offer defers the choice. While sworn, Practice and Mastery stay out of hands. The underlying Movement clock continues. Sacrifice sleeps in Wrath. Renouncing restores the choice or lets the pending offer come up. Held Adults remain with the Wyrm for this Run, including after a new oath.
- Sacrifice takes Adult followers of any Breed within 6 m, including the boundary. It consumes the 5 s wait only if it takes at least one. Pups and the Lead Rat stay. The Pyre takes nearby actual falls, excluding Altar payments. Stage is derived from held at 40, 120 and 300. The new stage shows immediately while the rats close the final distance to its chest at about 12.9 m/s.
- The Wyrm looks for the nearest live townsfolk within jaw plus reach, retrying every 0.12 s if the street is empty. The jaw is 1.4 m forward. Gather, gape and roar take 3, 9 and 3 drawings at 12/s. The gout plays 0, loops 1 and 2, then ends on 3 and 4. Each person takes one hit per gout. Power is 12 × Might × (1 + 0.01 × held × Charnel Hoard level). The burning Sword in this checkout is the Champion's Sword in `effects.gd`. I shared its geometry, fire and Might. Saint Anthony's Fire keeps its existing contagious dance.
- Embers lasts 3 s after the gout. It pulses the same fire times its level every 0.35 s, counting each person once per pulse across overlapping parts of that sweep. Brimstone doubles the 2.4 m width to 4.8 m and sweeps 60° centred on the heading. Manifest lifts the Wyrm 4 m. The winged set supplies all flight poses even before 300 held. Actual growth stays tied to held. The tip descends to full ground reach. A tap of Surge points the next breath, holding steers the ongoing gout, and without a direction it still hunts.
- The Rider starts from the Lead Rat on each eligible press. He takes the pointed spot, falling back to 12 m along the Colony heading for a target within half a metre. He rides at 18 m/s, rears for one third of a second and returns to the moving Lead Rat. The 3 s wait runs from launch. Each leg can hit a person once, across 2.4 m or 7.2 m with The Sickle. A fresh legendary Surge redirects immediately from the Lead Rat at 36 m/s.
- The jaw retraces the cut 4.5 m behind. The existing maw is placed at 0.43 size and hidden inside 2.5 m of the horse to keep him legible at the turn. Claimed bodies cannot become meals. The normal kill and Chain rewards still apply. The jaw carries leftovers across rides. Legendary supplies the jaw even without And Hell Followed, at the first ratio, and also takes surviving ordinary people in the lane. Wards and the limits on elite Infection still apply.
- Wrath shares the announcement, 1.25 multiplier, Trophy and return rules. Each marks a 2.4 m lane for 1.35 s through the Lead Rat and Colony, up to 4 m beyond unless a wall stops it. The Wyrm stays in place as the front crosses in 0.75 s. The Rider crosses at 18 m/s. Base wound is 1.35 × 1.25 before the usual modifiers.
- The Run snapshot saves held, breath and Sacrifice waits, the Rider's rest and partly paid Pup, the underlying Movement choice and cooldown, and the existing ordered forms and Patrons. A new street starts with fresh positions. An active cut, scattered rats in transit, a burning patch and an unfinished ride belong to the old street.

## Live acceptance

I used the existing `--rites-check` route in the real Endless Round, seed 43. Temporary controls placed the Lead Rat at a town square, suspended the ordinary spawner, Vigil and Church schedule and enabled god mode. I used the Hourglass to keep market folk in position. The staged Perks, market people and accelerated setup exercise specific interactions. Physical controls, natural draft pacing and audio still need a human playthrough. The extended controls were removed after capture.

### Bone Wyrm

1. Choose Scurry, give the Skull, then show Charnel Hoard, Embers and The Pale Horse in the picker. Scurry remained on green. Select Charnel Hoard. The blue cards showed the exchange and the slot changed to Sacrifice on `endless_movement`.
2. Hold follower movement for placement. Keep a Pup nearby and one Adult 6.2 m out. Add 40, 80 and 180 Adults in successive groups 2.2–5.6 m from the Wyrm. Press and release the Movement action after each wait. The native sim retained just the two controls each time. Held went 40 → 120 → 300 and stages 1 → 2 → 3. The next immediate use was refused.
3. Raise Skull to five, add Embers and The Pyre. The reach and wait changed from 6 m and 4 s to 10 m and 2.4 s. Twelve market folk at 4–10.6 m from the Wyrm, up to 0.8 m either side, all took 48 Infection. A later arrival on that line reached 100. One nearby Adult death brought held to 301.
4. Resume the Colony. Give Brimstone and Manifest. Point Surge at offset (−12, 0, 4). The flying Wyrm's heading halfway through the sweep matched Surge to a dot product of 1.000. Give the Rider's form too, use Sacrifice again and take Walk on to Harbour. The restored list was `[wyrm, rider]` with 303 held, wings and Sacrifice. The breath had 1.12 s left from 1.15 s and Sacrifice 4.97 s from 5. Renounce restored Scurry and left the Rider alone. Swearing again kept 303 and wings.

### Pale Rider

1. In a fresh Round give The Pale Horse and And Hell Followed. Stage twelve market folk 3–12.9 m along the line, alternating 0.65 m either side, with a thirteenth 2.4 m aside. Point Surge 14 m out. After 0.30 s he was 5.4 m out. He reared at 14 m with twelve down. He returned to the Lead Rat with 1.10 s left to rest. A press during rest failed and a press once it cleared sent him out again.
2. The bystander lived. The jaw counted twelve swallowed and no remainder. Thirteen births comprise six ordinary, three from reaching the first Chain tier, and four from the jaw. I corrected the first trial's expected count after observing the Chain births.
3. During that second ride give The Sickle and Manifest, aim 13 m the other way and press again. He rode 10.8 m in 0.30 s with no rest. The jaw took a survivor with 0.05 Infection gain 3 m off centre, bringing swallowed to thirteen. The rendered run added a short 7 m ride before And Hell Followed for clear views of the sickle and turn.

### Wrath

The existing tour provoked all ten Patrons in succession and stood in each telegraph. The Bone Wyrm came after 20.07 s and the Pale Rider after 20.03 s. Each hit the Lead Rat for 1.6875. Their Perks slept, both returned on defeat, and the Trophies were `fire` and `runner` respectively.

## Runner evidence

Every job ran serially through `./tests/run_tests.ps1 -LockWaitSeconds 600` with isolated saves and logs in `builds/test-runs/<id>/`. The rendered jobs used the runner's private desktop. A per-run `override.cfg` pointed `network/tls/certificate_bundle_override` at the installed pip certifi bundle. The wrapper removed it in `finally`.

The headless Endless command was `./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 320 -Arguments ('--endless-check --seed=43' -split ' ')`. The table gives additions to the argument string. Quick and import use the same runner with their own switches.

| Run | Result | ID |
| --- | --- | --- |
| `-Check import -TimeoutSeconds 360` | Runner failed in 4.67 s on the Windows root certificate store. Script registration completed. The initial import had the same error. | `20261213-155850-34952-3660487a` |
| Quick, no `-Check` | 138/138 in 1.26 s | `20261213-155857-35700-5306e7c3` |
| Seed 43, no additions | 346/346 in 39.88 s | `20261213-160028-35556-3d8a6c17` |
| `--rites-check --beasts-check` | 3/3 in 11.63 s | `20261213-155859-23852-369a8a21` |
| `--rites-check --trade-check` | 14/14 in 11.67 s | `20261213-155912-36688-2e7518fb` |
| `--rites-check --quest-tour` | 41/41 in 35.66 s | `20261213-155926-33832-bb47187d` |
| `--rites-check --wrath-check` | 72/72 in 23.02 s | `20261213-160003-8956-7ade853c` |
| Temporary `--rites-check --beasts-review` | 14/14 in 12.65 s including the second oath | `20261213-155823-34900-2089a33f` |
| Temporary `--rites-check --beasts-review --ride` | 7/7 in 11.34 s | `20261213-155732-36308-28f40adf` |
| Wyrm film | 13/13 in 41.80 s | `20261213-155231-17492-09a23bc1` |
| Rider film | 8/8 in 31.70 s | `20261213-155057-35456-2ebdfc19` |

The films added `-Rendered -FixedFps -Resolution 1920x1080` and `--film-check` to the respective temporary runs. Early trials also exposed a premature picker sample, quitting before Harbour finished loading, and the jaw and stage wave obscuring the action. The final runs wait for the picker's dismissal and Harbour, space the jaw out and use a stage toast. See `endless/godot.log` in each run for the observations. The small permanent route checks the six-metre limit and ribs, the two ends of the level curve, and a hit and a miss on the same Surge.

## Late street

The clean worktree matched `gods` before edits. Both jobs used Godot 4.6.3, Vulkan Forward+, RTX 3070, 1920×1080 uncapped. The runner commands were

```powershell
./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 260 -Rendered -Resolution 1920x1080 -Arguments ('--endless-probe --god --seed=43 --repeatable --perf-crowd=400 --perf-adults=220 --church-rats=220 --full-crowd --crowd-gates --fixed-kit --street-only --start-at=600 --measure-from=608 --profile-from=608 --profile-1080 --limit=628' -split ' ')
./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 260 -Rendered -Resolution 1920x1080 -Arguments ('--endless-probe --god --seed=43 --repeatable --perf-crowd=400 --perf-adults=220 --church-rats=220 --full-crowd --crowd-gates --fixed-kit --street-only --start-at=600 --measure-from=608 --profile-from=608 --profile-1080 --limit=628 --wyrm-held=300 --grant=wyrm,wyrm_hoard,wyrm_embers,wyrm_brimstone,manifest_wyrm,rider,hell_follows,rider_sickle,manifest_rider' -split ' ')
```

| Run | fps | Frame p95 | Render CPU / GPU p95 | Qualifying frames | Mean / peak crowd | Kills |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Clean `gods`, `20261213-153849-33716-db688cf3` | 100.38 | 16.27 ms | 2.14 / 2.91 ms | 1,991 | 441.51 / 446 | 224 |
| Both forms, `20261213-155558-24156-1680f814` | 117.20 | 14.47 ms | 2.08 / 2.75 ms | 2,345 | 440.15 / 446 | 183 |

Both passed, in 50.08 and 70.01 s respectively. The second sample recorded both Patrons, both forms, Wyrm stage 3, 300 held and 95 swallowed. The reported street weapons p95 rose from 0 to 242 µs, while crowd p95 fell from 6,568 to 5,833 µs. The weapons counter measures the street batch. The companions also run on the physics clock. Treat this as a workload comparison. The starting Lean and kills differed, the original had no beasts, and the 220-follower top-up includes Pups after the initial 220 Adults. A single pair cannot establish a speedup.

## Stills for Opus

29 original 1920×1080 captures in the ignored build directory, including `builds/gods-beasts/oath.jpg` for the picker.

| Moment | 13 m | 34 m |
| --- | --- | --- |
| skull | `builds/gods-beasts/skull_13.jpg` | `builds/gods-beasts/skull_34.jpg` |
| sacrifice | `builds/gods-beasts/sacrifice_13.jpg` | `builds/gods-beasts/sacrifice_34.jpg` |
| ribs | `builds/gods-beasts/ribs_13.jpg` | `builds/gods-beasts/ribs_34.jpg` |
| legs | `builds/gods-beasts/legs_13.jpg` | `builds/gods-beasts/legs_34.jpg` |
| wings | `builds/gods-beasts/wings_13.jpg` | `builds/gods-beasts/wings_34.jpg` |
| gout | `builds/gods-beasts/gout_13.jpg` | `builds/gods-beasts/gout_34.jpg` |
| flight | `builds/gods-beasts/flight_13.jpg` | `builds/gods-beasts/flight_34.jpg` |
| flight gout | `builds/gods-beasts/flight_gout_13.jpg` | `builds/gods-beasts/flight_gout_34.jpg` |
| walk | `builds/gods-beasts/walk_13.jpg` | `builds/gods-beasts/walk_34.jpg` |
| sickle | `builds/gods-beasts/sickle_13.jpg` | `builds/gods-beasts/sickle_34.jpg` |
| turn | `builds/gods-beasts/turn_13.jpg` | `builds/gods-beasts/turn_34.jpg` |
| gallop | `builds/gods-beasts/gallop_13.jpg` | `builds/gods-beasts/gallop_34.jpg` |
| jaw | `builds/gods-beasts/jaw_13.jpg` | `builds/gods-beasts/jaw_34.jpg` |
| rear | `builds/gods-beasts/rear_13.jpg` | `builds/gods-beasts/rear_34.jpg` |

## Art needed

- **Sacrifice HUD.** The caption, binding, seconds and ready flash work. `move_sacrifice` resolves to the existing Scurry rat until Opus cuts `skill_sacrifice`, a 60×46 mark on the 84×70 skill block. It needs to read ready and during the rising cooldown fill.
- **Sacrifice in the street.** Existing running rats converge from 6 m into the chest, or rise to it 4 m up in flight. If the motion is unclear, the missing beat is entry into the jaw or ribs at normal rat size, within about 0.6 s. Check both `sacrifice` views.
- **Embers.** Existing scorch marks and flame pulses serve for 3 s. If too faint, review a 6–10 m burning strip 2.4 m across, or 4.8 m across the 60° Brimstone sweep.
- **The cut.** The gallop carries the low sickle. I used the existing swipe every 2.4 m for 0.14 s. If a continuous cut is needed, it should follow the 2.4 or 7.2 m lane at 18 or 36 m/s. The jaw is the parked Hellmouth's own.
- **Wrath.** Both bosses use their ordinary meshes and the existing charge mark and skull announcement. Enemy ink is still for Opus. The Wyrm uses crawl, gather, gape, gout and roar at its held stage at scale 1. The Rider uses walk, ride and rear at 1.3. Preserve the 2.4 m warning width.
- **Perk and arrival marks.** The new cards use their own existing cuts and the two legendary emblems double as arrival plates. In this checkout `upgrade_runner` has no separate entry in `EMBLEMS`. Split Litter follows the existing upgrade rule and prints Powder Pups. I added no borrowing rule. A separate 100×100 picker composition is needed if Opus wants it distinct.
