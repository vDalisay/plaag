# Clock handover, 14 December 2026

Uncommitted in `gods-clock`. Opus owns the merge, art review and wording of the decisions. All paths below are relative to this worktree. The new scripts include Godot-generated UID sidecars. No picker changes.

## What changed

Unless qualified, script names here are under `scripts/modes/endless/`.

| Files | Behaviour |
|---|---|
| `area_clock.gd`, `arrivals.gd`, `church/schedule.gd`, `church/hanged_tree.gd`, `round.gd` | One table of Area seconds. Actor placement starts the 60 s gap. The next hunter and Church hour compete in deadline order. Oaths take Elite slots. Walk on starts another table and carries the last placement time. Manifestation no longer advances or adds hunters. |
| `scripts/game/round_director.gd`, `scripts/game/spawner.gd`, `scripts/data/mode_config.gd`, `data/endless/config.tres` | The Year and damage can still accelerate. Residents and hunters read Area time. Removed the independent hunter period. |
| `pressure.gd`, `pressure_ladder.gd`, the five `data/endless/*pressure_ladder.tres` resources | Clocked Tiers, halved per-Band blow rates and the Watch Cordon. Existing break lines, weights, retirement, scatter and recall stay. |
| `vigilance_director.gd`, `elite_roster.gd`, `rites.gd`, `probe.gd`, `street_study.gd` | Ordinary Bands still borrow heads. Credit income uses Area minutes. No Elite purchases or second promotion timer. A separate seeded deck chooses the wearers. The probe keeps a zero in the old chest column. |
| `crowd.gd`, `crowd_person.gd`, `crowd_minds.gd`, `harbour_folk.gd`, `pits_folk.gd`, `field_folk.gd`, `abbey_folk.gd`, `guarded_chest.gd`, `prey.gd` | Populate the opening, send patrols, assign permission on every recruitment and check it before attacks and impact. Keep harmless people out of lines and Routs. Gate special attacks including hooks, earth, scythes and censers. |
| `scripts/game/townsperson.gd`, `scripts/components/contact.gd`, `scripts/components/weapon_component.gd` | Residents flee even in guard dress. Block windups and landings. |
| `elites.gd` | Walk at the Lead Rat. Defence redirects blows. The Midwife hits her target. Cerberus warns and lands a three-part fan or volley, and calls dogs every third cast. |
| `announce/announcer.gd`, `plates.gd`, `scripts/ui/hud.gd`, `chain_marks.gd` | Each actor owns its intro and bar visibility. Preserve the Run's intro ledger. The number above the crown and the numerator at upper left use the same follower count. Only the upper left shows the cap. |
| `slayer.gd`, `lead_rat.gd`, `scripts/game/impact.gd`, `scripts/game/colony.gd` | Snapshot attacker kind, instance when available, move and display name at damage time. Carry the opener with the bleed and settle the cause only after the last Revival. |
| `bosses/{barrage,catcher,charge_lane,executioner,quarantine_master,rat_knotter,shrug,ward_cast,wrath}.gd`, `doctor.gd`, `church/{encounter,great_blow,inquisitor,shield}.gd`, `siege_engine.gd` | Pass the attacker or attack into shared damage. Map the cow to “the Siege of Caffa”. |
| `death_plate.gd`, `colony.gd`, `gnaws.gd`, `gnaw_film.gd`, `bosses/hunt.gd`, `elites/stage.gd` | The Lead Rat and fallen crown stay. The crown draws last over the passing swarm. The two corpse rings are gone. Landing still spills blood and shakes the camera, with the existing jolt limit on mass kills. Feeding, the gorge, Trophy gnawing and the live Ward pile remain. |
| `scripts/ui/results_panel.gd`, `scripts/ui/nest/nest.gd`, `scripts/game/run.gd` | Remove feeding rats. Name the killer with an existing head when available. Guard payout and Run count once. Carry the first Area through a Nest visit. Try again uses fresh start, and leaves pending Shire reveals intact. Wins and First Night keep their exits. |
| `scripts/ui/loading.gd` | Reuse both sets of gallop cuts, advance on the construction pump and correct the ring for the final canvas stretch. Reduced motion keeps the still poses. |
| `check_flow.gd`, `check_areas.gd`, `check_{field,harbour,pits}_folk.gd`, `tests/{town_flow,boss_review,boss_timeline}.gd` | Exercise real attacks, clocks, death, settlement and scene transitions. The clock review also produces stills. |

### Merge with Beasts 2

Only small hooks in the other lane's files. In `prey.gd` preserve the two checks for leave to kick and the attacking person on circle damage. In `bosses/executioner.gd` preserve the actor on the sweep and slam, including the Journeyman case. In `siege_engine.gd` keep `f.shot` on impact. Reconcile those lines with the incoming attacks. No edits to the other lane's figures, projectiles, cow, Perks or picker.

## Playtest choices

- The gap governs named encounters. Ordinary population, Tier announcements and Cordon rules are independent. The purse opens with 80 credits. Town opens with minimum ratters and mob and six market people. Elsewhere the local first rung opens, followed by local armed rungs. The Abbey keeps its stocked rooms and processions. Its six calls cycle Reliquary, Inquisitor and Bell twice, then the Archangel.
- Outside the Abbey one or two unranked Watch figures patrol every 30 s from 0:30 until the Watch takes over at 3:20. Permission belongs to the recruit. A harmless opening recruit stays harmless. Local armed fighters may rally from the Watch minute. Cordon requires the first hunter or Abbey procession to have actually arrived.
- An Elite minute blocked by a fight is spent. A free minute can still be used once the 60 s gap clears inside it. Older bosses win over Elites. At 14:00 clear overdue calls for the End boss. If a fight still runs at 15:00, place the End boss as soon as it ends. Oaths use order of eligibility. Wrath has no extra 20 s delay. The signet holder must still be under the tree when the Forsworn comes.
- No extra appointments for Anointed or Journeymen. Existing explicit spawns still work. A full street can give up an offscreen unheld ordinary walker for an Elite. If no wearable Perk is available, the fallback Trophy uses Reach. Archer company thresholds are 3:30, 5:30, 7:30, 9:30 and 11:30.
- Shared approach speed follows the Lead Rat's maximum with existing slows. Stop at 96% reach. Midwife reach, tell and base recovery are 5 m, 0.72 s and 2.4 s. Knight uses 4.8 m, 0.70 s and 2.2 s. Cerberus bites within 4 m, throws up to 11 m and calls two dogs on his third turn. Overlapping circles resolve as one blow for the Lead Rat.
- The Run already records `started_in`. The result keeps its own copy. Bests are recorded when the results are built, then either button finishes the Run once. Retry context is transient and the Nest defaults to Try again after death. The loading ring advances 12 poses/s and turns 0.72 radians/s.

## Documentation for Opus

ADR 0017 and the Crowd paragraph of ADR 0004 still describe early Tiers or kill-rate growth. The independent blow budgets and ranked break lines remain. ADR 0011 needs an ordinary-death exception to its return to the Shire. Feel-and-telling decisions 11 and 13 still describe the corpse rings and the rats at the crown. The Town check description in `docs/testing.md` still says to advance Vigilance.

In the glossary review Crowd, Tier, Vigilance, Band, Cordon, Elite, Journeyman, Anointed, Wrath, Forsworn and the after-death wording for Run, Nest and Shire. The Year no longer buys or hastens encounters. Cerberus has three moves. Oaths substitute for Elites, and ordinary death can bypass the Shire repeatedly. Exterminator, Area, Walk on, Rout and First Night keep their core meanings.

## Verification

The runner's Windows certificate validation failed at startup on the first quick run. Subsequent invocations used a temporary project `override.cfg` pointing to pip's bundled CA file, removed in `finally`. Runner diagnostics stayed enabled. The optional `./tests/run_tests.ps1 -Check import -LockWaitSeconds 600 -TimeoutSeconds 160` scan generated the two script UIDs. It was still flagged **FAIL** on the editor’s Windows root certificate read (`20261213-235221-4940-1ad957ed`). No other editor errors were reported. The runtime override works on game checks. One job at a time, under the runner’s shared lock. Rendered work used its own desktop.

Reproduction from this worktree in PowerShell 7 follows. This is the CA workaround used here. Omit the override on a machine with a working system bundle.

```powershell
if (Test-Path override.cfg) { throw "Existing override" }
$ca = (python -c "from pip._vendor import certifi; print(certifi.where())").Replace('\','/')
try {
    Set-Content -Path override.cfg -Value @('[network]',('tls/certificate_bundle_override="'+$ca+'"'))
    ./tests/run_tests.ps1 -LockWaitSeconds 600
    function Invoke-ClockCheck([string[]]$Route, [int]$Limit) {
        ./tests/run_tests.ps1 -Check endless -LockWaitSeconds 600 -TimeoutSeconds $Limit -Arguments (@('--endless-check','--seed=43') + $Route)
    }
    Invoke-ClockCheck @() 160
    Invoke-ClockCheck @('--town-check') 95
    Invoke-ClockCheck @('--surge-check') 150
    Invoke-ClockCheck @('--areas-check') 150
    Invoke-ClockCheck @('--areas-check','--area=countryside') 270
    Invoke-ClockCheck @('--church-check') 240
    Invoke-ClockCheck @('--field-folk-check','--area=countryside') 125
    Invoke-ClockCheck @('--pits-folk-check','--area=pits') 125
    Invoke-ClockCheck @('--boss-review') 180
    Invoke-ClockCheck @('--boss-timeline') 500
    Invoke-ClockCheck @('--boss-timeline','--clock-small') 450
    Invoke-ClockCheck @('--boss-timeline','--clock-large') 380
    Invoke-ClockCheck @('--clock-review') 100
    ./tests/run_tests.ps1 -Check endless -LockWaitSeconds 600 -TimeoutSeconds 250 -Rendered -FixedFps -Resolution 1280x800 -Arguments @('--endless-check','--seed=43','--clock-review','--film-check')
} finally {
    Remove-Item -LiteralPath override.cfg
}
```

`git diff --check` passed. The CA override was removed. Logs are in `builds/test-runs/`. Each row gives the directory for the named route.

| Route | Result | Run |
|---|---|---|
| Quick | 138 passed | `20261213-235342-6968-0a6d13e6` |
| Endless | 356 passed | `20261213-235251-43056-3ebcbf66` |
| Town | 26 passed | `20261213-235407-1676-021fedf1` |
| Surge | 4 passed | `20261213-233647-42188-1cb0a951` |
| Areas, Town through Harbour | 54 passed | `20261213-234635-42668-e59eddc1` |
| Areas, Countryside through Abbey | 54 passed, Forsworn at Area second 80 and six Abbey processions | `20261213-233948-16636-21bceeaf` |
| Countryside folk | 15 passed | `20261213-235421-12480-b8087ac5` |
| Pits folk | 14 passed | `20261213-235433-43040-d07cc25a` |
| Church | 6 passed | `20261213-234017-31252-2024298b` |
| Boss review | 26 passed | `20261213-235329-40456-92109f82` |
| Long boss timeline | Passed | `20261213-234804-6396-f78336eb` |
| Small | 8 passed | `20261213-234431-40012-2d687284` |
| Large | 8 passed | `20261213-235017-44740-b57b5b71` |
| Clock review, direct retry | 8 passed | `20261213-234622-42132-7beb5d2d` |
| Clock review, rendered Nest retry | 9 passed | `20261213-234727-36672-0c54f314` |

### Seed 43 Town log

The two opening runs use real game physics through 8:00 with 6 and 100 starting Adults. The check replenishes losses at minute boundaries, gives the Lead Rat extra Health with damage enabled, closes choices and ends surviving fights after 36 seconds. It compares actor placements, not warning times. Both recorded zero hits from harmless people before 3:20.

| Actor | Small, seconds | Large, seconds |
|---|---:|---:|
| Miller | 80.025 | 80.025 |
| Knight | 140.025 | 140.025 |
| Executioner | 200.025 | 200.025 |
| Torchbearer | 260.038 | 260.038 |
| Reliquary | 320.038 | 320.038 |
| Houndmaster | 380.038 | 380.038 |
| Plague Doctor | 440.038 | 440.038 |

The long run manifested the Maw and held the Doctor's Infection through 578 s. No 500 s Elite. Inquisitor at 578.038, Midwife at 638.052, Piper at 698.052, Sexton at 758.065, Bell at 818.065 and sealed Reliquary at 900.032. No overlap, no placement in the final minute before the End boss.

### Stills and death route

All seven JPEGs are 1280 × 800 under `builds/test-runs/20261213-234727-36672-0c54f314/endless/`.

- `cerberus_bite.jpg` and `cerberus_fire.jpg` show the three warnings at 3 and 7 m and the existing brands in flight.
- `death_landed.jpg` shows the body and crown. `death_last.jpg` is the last drawing before the results take over, with the crown above the moving swarm.
- `slain_by.jpg` shows the Executioner and both choices. `retry_nest.jpg` shows Try again in the Town beside The Shire. `loading.jpg` shows the running circle. The bright outer pixels of the runners span 431 × 435 px on this final frame, excluding the stone and progress groove.
- The Executioner opened the wound in Town, Walk on carried it and a Perk to Harbour, and an arrow intervened. The bleed killed the Lead Rat. Both the direct and Nest routes reached a fresh Town with one new Run counted and Harbour's reveal still pending. The shot uses an already taught Nest. The review forces the attack distances, the pending intro gate and the last bleed tick. The actual opening and closing of a first-seen boss movie still needs Opus's in-game judgement.

### Earlier runs

The first Town fixture timed out on a paused choice. An early Clock review had a duplicate local and a later one quit before cleanup. The revised checks wait for the real transitions. Previous failures also exposed the obsolete Tier and Church expectations, an aim left on a corner after ratters fled, guards and sailors recruited before the Watch, and Breed samples taken after the target could leave. Sampling the first burst and cloud tick retained the damage assertions. The first long-fight setup let the Colony kill the Doctor too early. A later guard fixture expected a kill from a single wound. It now checks the follower’s Health directly. Previous stills caught text over the remains and a loading overlay over a staged death. Use the directory above.

## Art needed

- Cerberus already has his walking body. Replace the three existing ground circles with left, centre and right jaw warnings. Centres are 2.1 m ahead at −0.84, 0 and +0.84 radians. Each circle is 3.86 m across, closing together after 0.72 s. Three existing flying brands stand in for fireballs. Muzzles are 1.6 m high, 0.72 m apart. Provide a compact flying flame for each head, about 1 m long, pointing along flight, with a matching 2.96 m impact warning. Check mouth alignment and the bite and spit poses against the existing Houndmaster at scale 1.60.
- Slain by has a 54 × 54 page-unit slot. Supply square, readable head profiles, facing the line, preferably at least 108 × 108 source pixels. The twelve Exterminators and their Journeymen reuse HUD heads. Church bosses including the Forsworn use their existing stamps and Wrath uses the ten manifestation emblems. The rival rat, archers and trebuchet can use existing marks. A dedicated archer portrait would distinguish the killer from the volley mark.
- Missing named Elite heads are Butcher, Leper, Sexton, Midwife, Miller, Knight, Cerberus and Torchbearer. Missing street heads are the lone guard, Watch, pikeman, Fire Watch, man-at-arms, retinue, sailor, Harbour Watch, Press Gang, Harbour pikeman and warden, gravedigger, Pit Watch, mattock man, pyre keeper, pit warden, pitchfork levy, reaper, harvest reaper, flail man, Shire Muster, peasant, monk, lay brother and Abbey guard. Local Chest guardians can reuse the corresponding Watch, gravedigger, reaper and Abbey heads.
- Missing animal or hazard marks include the pig, dog, terrier, cat, feral cat, hen, rooster, the Siege of Caffa, the Wild Hunt, the Blazing Star and environmental fire. Use an animal profile or the source of the hazard at the same size. No new marks were cut. The crown is visible over the passing swarm by draw order alone. Opus to judge the overlap.
