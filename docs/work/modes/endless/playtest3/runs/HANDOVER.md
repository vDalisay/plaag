# RUNS · Endless playtest 3

## What changed in the street

The town seed rolls two favoured families at 1.5–1.8× and one spared family at 0.4–0.7×. General stays neutral. This changes ordinary hands, which Bands come, and the kinds of streets ahead. Taking a Landmark multiplies its family by 1.30. A paid Altar trade or a collected elite Trophy multiplies it by 1.12. The combined odds stay between 0.4× and 2.6×.

The ordinary hand interval grows from 7 seconds by 1.9 seconds per hand, capped at 24. From 1:25 to 3:25, the held-card multiplier rises from 0.65 to 1.65 and the partner multiplier from 0.9 to 1.8. Each other held Perk in the family adds 10% up to four, and the final missing ingredient gets another 1.85×. A Landmark weighs its family 5×. The Altar offers three family leaves when available, with one slot for an eligible street weapon or missing partner, prioritising a recipe already started.

From 1:50 every third ordinary hand has room for one favoured weapon a player has started, or a favoured compatible branch once a weapon has evolved. From 4:05 every second hand can offer three compatible roads. From 5:15 every ordinary hand can. The first branch chosen in a banked hand keeps its slot at later crossroads. Two other roads can still appear. From 5:50, already invested alternatives take priority in those slots. From 4:25 a player with two or more ingredients invested can get help finishing a weapon even before the first compatible Evolution. The dealer checks the whole banked hand against the 2:30 Abomination floor, including a reserved lean leaf and leaves already chosen before a reroll.

## Rites and rewards

- **Landmarks.** One always stands, among two sites from 0:12 and three from 2:30. Their keepers hold position until approached. The Brood cellar has a lifted leaf and rats looking through the mouth. When a Landmark falls, its timber sign topples and leaves both printed halves on a persistent low ruin. The surrounding houses keep their own destruction rules.
- **Rat Altars.** Stand still for 0.9 seconds to offer one reversible Perk and 12% of the Adults, rounded up and clamped to 6–40. The Altar checks that the price can be paid. The chosen Adults run in two staggered files, climb the slab and die. Candles and the crown-shaped board show the payment. The given leaf returns to the Altar and the family hand opens after the last Adult. Walking away from the first hand is free.
- **Plague Bonfires.** Deaths within 9.5 m feed the timber pyre. The cost starts at 12 and rises by five per minute to 60. Bodies fly to the stake and bank around a slumped victim. The fire has three separate cut drawings. Burning a leaf chars it from the bottom and removes that Perk from the run. The heap holds at most 14 visible bodies, with up to 24 in flight across sites.
- **Trophies.** A townsperson wears the exact Perk on a bleached, scalloped hide. It swings from its staff, drops in stepped poses and folds towards the Lead Rat when collected. The player can pass it by. An Exterminator wears a rare Perk, which becomes the first leaf of its hand when still eligible. The same carved print appears on the hand. The Midwife spills Pups, the Sexton buries Corpses, the Leper spreads panic and the Butcher hunts.
- **Finding them.** Crowns, flames, gables and hides keep their cut outlines in the yard, at the edge and on their hands. Edge marks use the projected board and the HUD’s actual scale. They leave the Colony count and the other corners clear. There are at most three site marks and one Trophy.

## Measurement

The simulator deals a recorded schedule of Blight levels through the production dealer. It models Landmark hands, collectible Trophies and a chance to trade a reversible stack at an Altar every 145 seconds. That exchange assumes enough Adults to pay. It omits bonfires and combat. The street sample runs the actual Endless scene with the native Colony, travel, kills, banked hands, Altars and bonfires. God mode isolates draft and route timing from Lead Rat mortality. Each follow/force pair shares a town seed. The probe supplies movement, Surge, card choices, rerolls and rite decisions.

Follow takes the closest street-weapon Evolution it can see in its hands without reading the hidden dice. After 1:30 it can reroll for an ingredient of a started weapon. Force chooses a named form and a recipe row before the town is seen. It seeks the two ingredient families, bypasses unwanted Trophies and spends rerolls. All eight named forms in this checkout get five attempts. A different form, including the reverse-order result from the same ingredients, counts as a miss. The deadline is 7:00. Play stops two seconds after awakening or at 7:05. Time percentiles use observed events. A spared ingredient takes precedence in the lean split, then a liked ingredient, then neutral.

### Draft simulator

| Dealer and policy | Seeds | First Evolution p10 / p50 / p90 | Abomination p10 / p50 / p90 | Own by 7:00 | Wrong | No form by 10:00 |
|---|---:|---|---|---:|---:|---:|
| Inherited weights, follow | 80 | 1:21 / 1:50 / 2:35 | 2:46 / 3:08 / 3:56 | 80 | 0 | 0 |
| Inherited weights, force | 80 | 1:20 / 1:35 / 2:26 | 2:46 / 3:56 / 6:20 | 66 | 4 | 7 |
| Before the banked-hand fix, follow | 80 | 1:50 / 2:11 / 2:34 | 2:34 / 2:58 / 3:46 | 80 | 0 | 0 |
| Before the banked-hand fix, force | 80 | 1:50 / 2:25 / 2:58 | 2:58 / 4:34 / 5:46 | 77 | 2 | 0 |
| Final dealer, follow | 80 | 1:50 / 2:11 / 2:34 | 2:34 / 2:58 / 3:46 | 80 | 0 | 0 |
| Final dealer, force | 80 | 1:50 / 2:25 / 2:58 | 2:58 / 4:34 / 6:10 | 79 | 0 | 0 |

The inherited time percentiles include wrong forms and its force policy rotated recipe rows. The final time percentiles count the requested named form. Its model rotates the eight names evenly, lets either policy spend its rerolls, and includes the family pull from a collected Trophy and a paid Altar trade. In the final model the force median was 3:46 for a liked ingredient and 5:22 for a spared ingredient. The final simulated follow median was 2:58. The street sample below is the acceptance measurement.

An intermediate street dealer gave 14 paired seeds a follow median of 2:24 / 3:41. Force got its own form by the deadline on 11/14, with medians of 2:47 / 3:55. Early crossroads offered too many branches and the follow policy saved every reroll. One calibration batch also caught a delayed Bite number reading a freed target. The overlay now validates the target before using it. Those trials are excluded from the final table.

The next 40-pair street sample reached 2:37 / 3:13 on follow and 2:47 / 4:54 on force, with 35/40 requested forms by 7:00. Follow seed 6 exposed a 2:21 Drowned God. A reserved lean card and a second leaf that were individually legal could finish both Evolutions together. All priority leaves now pass the same check as the rest of the hand. A regression deals this exact pair before and at the floor. After 5:50, the dealer also favours already invested alternatives in the two free branch slots. All 40 paired seeds and both simulator policies were repeated after these changes.

### Real streets

| Policy and ingredient families | Seeds | First Evolution p10 / median / p90 | Own Abomination p10 / median / p90 | Own by 7:00 | Wrong form | None at 7:05 |
|---|---:|---|---|---:|---:|---:|
| Follow | 40 | 1:59 / 2:23 / 2:58 | 2:42 / 3:16 / 4:20 | 40 | 0 | 0 |
| Force | 40 | 2:17 / 2:58 / 4:12 | 3:25 / 5:05 / 6:16 | 39 | 0 | 1 |
| Force, liked | 18 | 2:12 / 2:55 / 4:12 | 2:54 / 4:11 / 5:54 | 18 | 0 | 0 |
| Force, spared | 20 | 2:17 / 2:58 / 4:52 | 4:22 / 5:30 / 6:20 | 19 | 0 | 1 |
| Force, neutral | 2 | 2:52 / 3:00 / 3:08 | 3:08 / 3:27 / 3:46 | 2 | 0 | 0 |

Force reached the named form by 7:00 on 39/40 seeds (97.5%).
Follow reached its first Evolution inside 2:00–3:30 on 33/40 seeds and its Abomination inside 3:00–5:00 on 24/40.
The earliest observed Abomination was 2:36 on follow seed 19.
The first evolved street weapon in the follow sample came from a liked family on 36 seeds, a neutral family on 4 and the spared family on 0.
Among 39 pairs with both intended forms observed, forcing took a median 99 seconds longer and was later on 32 pairs.

| Named form | Follow woke | Force requested | Own by 7:00 |
|---|---:|---:|---:|
| Rat Wheel | 1 | 5 | 5 |
| Hellmouth | 2 | 5 | 5 |
| Danse Macabre | 3 | 5 | 5 |
| Bell Foundry | 2 | 5 | 5 |
| Ossuary Clock | 3 | 5 | 5 |
| Plague Ship | 0 | 5 | 5 |
| Great Bubo | 16 | 5 | 5 |
| Drowned God | 13 | 5 | 4 |

Follow produced 7 of the eight forms. Its most frequent result was Great Bubo on 16/40 seeds. Both The Great Bubo and The Drowned God have five recipe rows in this catalog.

| Street events | Landmarks taken | Altars traded | Bonfires used | Elites felled | Boss Trophies fell |
|---|---:|---:|---:|---:|---:|
| Follow | 127 | 28 | 8 | 80 | 1 |
| Force | 235 | 50 | 14 | 94 | 17 |

<details><summary>Each town seed, in game time</summary>

| Seed | Follow Evolution | Follow form and time | Force Evolution | Wanted | Ingredients | Forced result and time |
|---:|---:|---|---:|---|---|---|
| 1 | 1:24 | Great Bubo 3:48 | 2:17 | Rat Wheel | spared | Rat Wheel 5:05 |
| 2 | 2:23 | Drowned God 4:18 | 2:03 | Hellmouth | spared | Hellmouth 6:25 |
| 3 | 2:32 | Danse Macabre 3:44 | 3:01 | Danse Macabre | liked | Danse Macabre 4:13 |
| 4 | 2:44 | Great Bubo 2:44 | 2:43 | Bell Foundry | liked | Bell Foundry 2:43 |
| 5 | 2:48 | Drowned God 2:48 | 2:01 | Ossuary Clock | spared | Ossuary Clock 6:20 |
| 6 | 2:20 | Hellmouth 2:46 | 3:21 | Plague Ship | spared | Plague Ship 4:33 |
| 7 | 1:57 | Great Bubo 4:20 | 3:08 | Great Bubo | liked | Great Bubo 5:32 |
| 8 | 2:27 | Bell Foundry 3:39 | 4:52 | Drowned God | spared | Drowned God 6:08 |
| 9 | 2:42 | Drowned God 3:30 | 2:58 | Rat Wheel | spared | Rat Wheel 5:22 |
| 10 | 3:06 | Hellmouth 3:54 | 2:49 | Hellmouth | liked | Hellmouth 3:37 |
| 11 | 2:07 | Great Bubo 4:05 | 2:37 | Danse Macabre | spared | Danse Macabre 5:49 |
| 12 | 2:34 | Great Bubo 4:34 | 3:06 | Bell Foundry | liked | Bell Foundry 5:54 |
| 13 | 2:15 | Great Bubo 4:13 | 3:01 | Ossuary Clock | liked | Ossuary Clock 3:25 |
| 14 | 2:04 | Great Bubo 2:50 | 2:03 | Plague Ship | liked | Plague Ship 4:01 |
| 15 | 2:48 | Drowned God 3:43 | 3:53 | Great Bubo | spared | Great Bubo 5:53 |
| 16 | 2:18 | Drowned God 3:06 | 2:33 | Drowned God | liked | Drowned God 4:09 |
| 17 | 2:39 | Drowned God 3:27 | 2:33 | Rat Wheel | liked | Rat Wheel 3:55 |
| 18 | 2:23 | Ossuary Clock 2:47 | 2:58 | Hellmouth | spared | Hellmouth 5:47 |
| 19 | 2:14 | Great Bubo 2:36 | 2:26 | Danse Macabre | liked | Danse Macabre 4:26 |
| 20 | 1:53 | Drowned God 3:03 | 2:24 | Bell Foundry | spared | Bell Foundry 5:12 |
| 21 | 2:26 | Drowned God 3:14 | 3:59 | Ossuary Clock | spared | Ossuary Clock 5:11 |
| 22 | 2:01 | Great Bubo 2:47 | 4:12 | Plague Ship | liked | Plague Ship 5:48 |
| 23 | 2:22 | Great Bubo 3:56 | 2:52 | Great Bubo | neutral | Great Bubo 3:46 |
| 24 | 2:02 | Drowned God 3:27 | 4:41 | Drowned God | liked | Drowned God 6:17 |
| 25 | 2:00 | Bell Foundry 2:47 | 2:40 | Rat Wheel | spared | Rat Wheel 5:32 |
| 26 | 2:18 | Great Bubo 2:42 | 2:18 | Hellmouth | spared | Hellmouth 5:30 |
| 27 | 2:03 | Great Bubo 2:49 | 3:56 | Danse Macabre | spared | Danse Macabre 5:09 |
| 28 | 2:32 | Drowned God 2:56 | 2:17 | Bell Foundry | spared | Bell Foundry 6:16 |
| 29 | 2:27 | Drowned God 3:39 | 2:35 | Ossuary Clock | liked | Ossuary Clock 4:35 |
| 30 | 2:31 | Drowned God 3:18 | 3:20 | Plague Ship | liked | Plague Ship 4:57 |
| 31 | 3:12 | Rat Wheel 3:36 | 3:08 | Great Bubo | neutral | Great Bubo 3:08 |
| 32 | 2:28 | Great Bubo 3:40 | 4:55 | Drowned God | spared | — |
| 33 | 2:00 | Great Bubo 2:38 | 2:22 | Rat Wheel | spared | Rat Wheel 4:22 |
| 34 | 2:16 | Ossuary Clock 2:40 | 3:00 | Hellmouth | spared | Hellmouth 4:12 |
| 35 | 1:59 | Danse Macabre 2:41 | 2:28 | Danse Macabre | liked | Danse Macabre 3:41 |
| 36 | 2:55 | Great Bubo 4:31 | 3:45 | Bell Foundry | spared | Bell Foundry 5:45 |
| 37 | 2:27 | Danse Macabre 3:07 | 3:05 | Ossuary Clock | spared | Ossuary Clock 4:41 |
| 38 | 2:58 | Ossuary Clock 2:57 | 2:12 | Plague Ship | liked | Plague Ship 2:54 |
| 39 | 1:36 | Great Bubo 2:42 | 3:49 | Great Bubo | liked | Great Bubo 5:08 |
| 40 | 3:30 | Drowned God 4:45 | 3:12 | Drowned God | liked | Drowned God 4:00 |

</details>

## Evidence and integration

Four sheets pair the whole game view with crops of the same captured frames. The original `round2.jpg` remains for comparison.

- [Rat Altar](rat-altar.jpg) follows the crowned pall from the yard to the paid hand. The six Adults wear short burial ribbons, run in staggered files and vault onto the slab. The Colony count falls from 36 to 30.
- [Plague Bonfire](plague-bonfire.jpg) shows the street dead in flight, a body slumped at the stake, the heap alight and the selected leaf charring. The fire stays readable with reduced motion and effects enabled.
- [Landmarks and edge marks](landmarks-and-signs.jpg) shows the Brood cellar mouth, family yards, the fallen sign and the same shapes at the margin. A partially visible board keeps its edge mark off.
- [Trophies](trophies.jpg) follows the carved Perk from bearer to body to reward. The elite hide is at head height. The Exterminator carries it on a pole outside the shoulder to clear the hat and shield.

Early boards crowded their props. The next cut separated board from timber, but the cellar read as ears and the pyre became a dark lump. The third round put bodies into the flame, carried the marks onto the hands and showed the Trophy falling. The reduced-motion round exposed the cellar's black opening and the boss sign competing with the shield. The last pass cut two rats into the opening, marked the Altar's runners and moved the boss staff. The first two review passes used a 1920×1061 window client. The last three passes and the late-crowd benchmarks used a verified 1920×1080 client.

The five visual rounds contained 15, 28, 38, 44 and 44 captures. Every frame was reviewed. At normal zoom a single Altar runner can still disappear into the Colony. In a heavy kill burst, health bars and hit marks can cross a falling Trophy. The boss sheet shows Black Death on the Rat-catcher's shoulder, on the ground, and on the first rare leaf.

**Hooks outside RUNS.** `chunk.gd` registers the rite yard and frees detached yard meshes if the scene exits between streaming frames. `crowd.gd::_pick_kind` consults the lean. `plates.gd` supplies the family ruin motifs, `vfx_layers.gd` the sign layer, and `meter.gd` gives the old Landmark arrow’s job to the rite marks. `check_flow.gd` holds automatic sites during its revisit and checks a banked hand on both sides of the 2:30 floor. The hidden rendered runner and probe cooperate on the requested client size. The world overlay checks that a Bite target still exists before converting it to a typed node. All balance, picker, Trophy and board behaviour lives in Endless.

The populated late-street performance target remains open. These are uncapped, hidden-desktop samples at 1920×1080 with at least 400 live people. “Visible” counts people inside the camera footprint. The benchmark preceded the final boss-staff placement and banked-hand correction. The two control passes retained live sites, rewards, keepers and trades while suppressing rite art and edge marks.

| Seed | Rite art | Timed frames | FPS | p95 frame, ms | Median GPU, ms | Visible people, median / peak |
|---|---|---:|---:|---:|---:|---:|
| 43 | On | 206 | 45.0 | 33.92 | 2.14 | 211 / 235 |
| 43 | Off | 118 | 58.0 | 27.19 | 1.91 | 235 / 263 |
| 44 | On | 101 | 32.0 | 36.87 | 2.21 | 279 / 284 |
| 44 | Off | 273 | 43.5 | 31.71 | 1.95 | 278 / 292 |

An earlier 48-second run with rite art on gave 51.3 FPS / 32.28 ms and 45.0 FPS / 34.41 ms p95 on those seeds. Both controls also miss 60 FPS and 20 ms p95. Crowd visibility and sample length vary across passes, so the difference does not isolate a per-frame cost for the rites. Rite poses and bearings step at 12 Hz. Timed frames include ordinary rendering and gameplay.

The final smoke checks are `-Check run_checks` and `-Check endless -Arguments --endless-check`. This checkout has four families eligible for the town lean and eight named forms. Glutton, The Living Tide and the shared hostile-ink integration need another pass when their lanes merge. God mode leaves survival pacing unverified. A first-time player's recognition of the prints remains untested.

The Landmark revisit check passed 27/27. The longer multi-seed launches reported one ObjectDB warning at process shutdown, also present in the calibration samples.


## Reproducing the measurements

From this worktree in PowerShell, each launch uses one isolated test-run directory. A slot timeout means another lane holds the engine. Retry the same batch.

```powershell
$common = @{
    Check = 'endless'
    TimeoutSeconds = 1780
    LockWaitSeconds = 600
}
foreach ($cohort in @(@(1,28), @(15,26), @(28,26))) {
    $start, $runs = $cohort
    $options = @('--endless-probe', '--god', '--policy=both', "--seed=$start", "--runs=$runs", '--limit=425', '--until-awake')
    if ($start -eq 1) { $options += '--draft-sim=80' }
    ./tests/run_tests.ps1 @common -Arguments $options
}
```

The probe alternates policies on each seed. `ENDLESS_SAMPLE` records the ordered awakenings, rolled families, pulled weights, requested recipe row and rite outcomes. A matching town seed fixes the family roll and target assignment. Street timings can vary between replays.

The late-crowd benchmark uses the hidden 1920×1080 desktop, uncapped rendering, 220 staged Adults, Piper, one evolved Tail Flail and an additional street weapon. The clock starts at 10:00. The probe records frames only with at least 400 live people and samples how many are in the camera footprint once a second.

```powershell
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 240 -LockWaitSeconds 600 -Arguments ('--endless-probe --god --seed=43 --perf-crowd=400 --perf-adults=220 --grant=piper,heart,skin,lash,lash,lash,sinew,mortar --start-at=600 --limit=648 --runs=2' -split ' ')
```

For the paired art control, use the same rendered command with `--limit=638 --runs=4 --perf-compare-rites` in place of `--limit=648 --runs=2`. Each seed runs once with the complete art and once with the rite drawing suppressed.
