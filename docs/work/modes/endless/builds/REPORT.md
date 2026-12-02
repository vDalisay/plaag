# Endless build handoff

Brood turns births into pressure, Contagion keeps a street infectious after the Lead Rat passes, Carrion pays for finishing a Corpse, and Frenzy rewards keeping the Colony in contact during Surge. The 52-Perk pool includes seven Evolutions and three Cursed Perks. [Full catalogue, numbers and pairing rules](DESIGN.md)

A player can spot both ingredients in the picker. Two stacks of a base Perk and one partner awaken the Evolution on the final pick. A player with Last Meal II and Feed on Touch can run across a Corpse to finish it, recover two Lead Rat health, birth four Pups and spread Infection. Adding Colony Feeding gives Adults another way to start that sequence.

## Files changed

| Area | Files | Change |
|---|---|---|
| Design | `DESIGN.md`, `GLOSSARY.md`, `docs/adr/0004-endless-perk-evolutions.md` | Catalogue, language and durable acquisition rules |
| Data | `data/endless/perks/*.tres` | 49 existing cards classified, three new curses, recipe and effect values |
| Draft and picker | `scripts/modes/endless/{round,perk_def,picker}.gd` | Opening hands, weighted draws, steering charges, recipe previews and activation |
| Street effects | `scripts/modes/endless/{effects,colony,lead_rat}.gd`, `scripts/vfx/vfx_recipes.gd` | Event-driven births, bursts, lingering Infection, damage trade-offs and pooled ink effects |
| Verification | `scripts/modes/endless/{check_flow,probe}.gd`, `tests/run_tests.ps1`, `docs/testing.md` | Production picker checks, build policies, kill counts and an isolated runner route |

The street can hold up to 48 active areas. Secondary bursts enqueue their work, which bounds a crowded street and lets deaths trigger later bursts without re-entering the current Bite. Forked Teeth refreshes a grid of nearby townsfolk four times per second while held. The fourth-Pup hook runs on successful births through the Endless Colony subclass. The added litter, rupture and wave recipes use the existing particle pools. The native simulation and shared campaign rules received no edits. The new text resources loaded from the copied cache without an import.

## Development pilots

Non-preview, four-minute runs of the existing walking probe. A plus sign marks a run still alive at the limit. Colony includes the Lead Rat. Kills per minute divides counted townsfolk deaths by active Round time.

| Seed | Build | Survival | Final / peak Colony | Kills | Kills/min |
|---:|---|---:|---:|---:|---:|
| 17 | Frenzy | 4:00+ | 17 / 17 | 90 | 22.50 |
| 17 | Scattered | 4:00+ | 7 / 7 | 64 | 16.00 |

Both reached the first hunt. Frenzy cleared 41% faster. These two observations predate final verification and do not establish later survival. Logs are under `builds/test-runs/pilot-17-*`.

## Balance method

The final comparison uses the real Endless Round, 30 fixed frames/s, the native `--bot` Lead Rat and fresh progression for every run. The picker chooses only from the actual hand. Each focused policy prioritizes its named ingredients and can spend a reroll on a hand outside its archetype. Scattered prioritizes its least-invested archetype, breaks ties against owned Perks and redraws an entirely owned hand. The same Lead Rat movement policy runs in all five cases. World seeds are matched, but timing, local actor randomness and moves after each pick can diverge.

The five-minute-fifteen-second limit includes the first Exterminator at four minutes and fifteen seconds at Vigilance 5. Colony counts include surviving Adults, Pups and a living Lead Rat. The rate uses total counted deaths divided by elapsed active Round minutes. The probe records minute-by-minute kills and Colony counts, picks, Evolutions, peak size, encounters and the death trace. A capped run proves survival only through the specified time.

The first native Carrion pilot died at 2:15 with four kills after its fighting Adults disappeared. Last Meal now raises two Adults on acquisition. Plague Litters and Blight Litter also give an immediate litter. Low-health bot steering releases its request to Hide in Endless so it can still Surge. A separate seed-17 scattered pilot reached 189 rats with singles across the catalogue. Carrion Tide now pays a Pup every third, second and first death at successive ranks, while Firstborn rewards completed litters as well as Blight. Surge Shockwave has a three-second recharge to bound rapid button tapping. These changes apply through the production picker and Colony.

On seeds 43 and 89, the first Contagion pass completed both pairs but died at 4:38 and 3:33. Second Breath now leaves a cloud every two seconds, gives 28 Infection per tick and restores one Lead Rat health on the first living target reached by each cloud. Frenzy initially cleared 14.1 and 17.5 kills/min on those seeds. Drumbeat now adds 3 m to the wave and repeats every 1.5 s, and Jawbreaker strikes for 80 Infection in 7 m. The affected builds were selected for repeat measurement on both seeds.

## Matching a measured run

From PowerShell 7 in the worktree, use the headless runner with the coordinator's normal shared TEMP. Substitute any build and seed from the table. Omit the preview flag for balance runs.

```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 340 -Arguments @('--endless-probe','--bot','--build=carrion','--seed=43','--limit=315')
```

The measured logs are in `builds/test-runs/balance-<seed>-<build>/<run>/endless/godot.log`. Use the latest completed sample for each pair. The town and offer draws have separate random streams, so spending a reroll does not move a future Landmark. Native actors, streaming and the Lead Rat's route introduce some variation even with the same town seed.

## Measured builds

A plus sign marks a run alive at the cutoff. The detailed table reports each seed separately. The summary pools kills over active Round time.

| Build | Runs | Alive at 5:15 | Mean observed time | Median final Colony | Kills/min | First Exterminators beaten |
|---|---:|---:|---:|---:|---:|---:|
| Brood | 3 | 3 | 5:15 | 245 | 14.0 | 3 |
| Contagion | 3 | 3 | 5:15 | 29 | 20.1 | 3 |
| Carrion | 3 | 3 | 5:15 | 358 | 21.9 | 3 |
| Frenzy | 3 | 3 | 5:15 | 82 | 17.4 | 3 |
| Scattered | 3 | 2 | 4:15 | 99 | 13.8 | 2 |

| Build | Seed | Survival | Final / peak Colony | Kills | Kills/min | Evolutions at exit |
|---|---:|---:|---:|---:|---:|---|
| Brood | 17 | 5:15+ | 334 / 334 | 78 | 14.9 | Burrow Feast, Firstborn |
| Brood | 43 | 5:15+ | 245 / 245 | 85 | 16.2 | Firstborn |
| Brood | 89 | 5:15+ | 124 / 124 | 57 | 10.9 | Firstborn |
| Contagion | 17 | 5:15+ | 29 / 35 | 108 | 20.6 | Second Breath, Black Orchard |
| Contagion | 43 | 5:15+ | 28 / 30 | 124 | 23.6 | Black Orchard, Second Breath |
| Contagion | 89 | 5:15+ | 39 / 46 | 84 | 16.0 | Second Breath, Black Orchard |
| Carrion | 17 | 5:15+ | 386 / 390 | 125 | 23.8 | Marrow Nest |
| Carrion | 43 | 5:15+ | 358 / 358 | 118 | 22.5 | Marrow Nest |
| Carrion | 89 | 5:15+ | 345 / 345 | 102 | 19.4 | Marrow Nest |
| Frenzy | 17 | 5:15+ | 76 / 76 | 82 | 15.6 | Drumbeat, Jawbreaker |
| Frenzy | 43 | 5:15+ | 98 / 98 | 96 | 18.3 | Jawbreaker, Drumbeat |
| Frenzy | 89 | 5:15+ | 82 / 82 | 96 | 18.3 | Jawbreaker |
| Scattered | 17 | 2:17 | 0 / 7 | 2 | 0.9 | None |
| Scattered | 43 | 5:15+ | 99 / 100 | 80 | 15.2 | None |
| Scattered | 89 | 5:15+ | 104 / 104 | 94 | 17.9 | Marrow Nest |

## Second hunt on seed 43

Five separate fresh runs used the same draft policies and an 11-minute cutoff. These runs include the cap on later Exterminator resistance.

| Build | Survival | Final / peak Colony | Kills | Kills/min | Exterminators beaten / met | Evolutions at exit |
|---|---:|---:|---:|---:|---:|---|
| Brood | 8:24 | 616 / 974 | 163 | 19.4 | 2 / 2 | Firstborn |
| Contagion | 11:00+ | 42 / 42 | 367 | 33.4 | 2 / 2 | Black Orchard, Second Breath |
| Carrion | 9:03 | 13 / 436 | 217 | 23.9 | 1 / 2 | Marrow Nest |
| Frenzy | 8:44 | 77 / 88 | 177 | 20.2 | 2 / 2 | Jawbreaker, Drumbeat |
| Scattered | 11:00+ | 396 / 396 | 299 | 27.2 | 2 / 2 | Firstborn, Jawbreaker, Black Orchard |

Second Breath supported a small Colony through both hunts. Brood peaked at 974 and beat both Exterminators, but the Lead Rat still died with 616 rats left. Carrion was the strongest early clearing build across the three seeds. Its dependence on nearby Corpses left it vulnerable late. Reproduce these runs with the headless command above using `--seed=43` and `--limit=660`. Logs are in `builds/test-runs/hunts-43-<build>/<run>/endless/godot.log`.

## Checks and limitations

The eleven-minute seed-43 baseline exposed peak-based resistance in the second hunt. Carrion reached 1,189 rats, had 273 kills at minute eight, and finished with 41 rats, 309 kills and one Exterminator beaten. Scattered had 161 kills at minute eight and finished with 567 rats, 319 kills and both Exterminators beaten after awakening Firstborn and Black Orchard. Both were alive at 11:00. Later hunts now cap the Colony-size contribution to resistance at 2×, reached at a peak of 128 rats. The separate hunt-number multiplier still grows. These two runs measured the previous uncapped rule.

Godot 4.6.3 runs with Dummy audio and isolated APPDATA, LOCALAPPDATA and XDG directories. The local TEMP/TMP fixed slot creation. Both quick assertions and the initial 18 flow assertions succeeded, but the runner classifies Godot’s Windows root certificate store diagnostic as a failure. A direct isolated console run confirmed the scene could run. The new opt-in runner route then handled the real scene and serialized all measured probes. Initial duplicate probe declarations caused a parse error and were consolidated. An earlier curse check hit during invulnerability. With the fixture cleared for a landed hit, the 23-assertion flow passed. The final flow then passed all 25 assertions, including the movement penalty from Cradle of Lead and the delayed Pup maturity from Rotten Milk.

The final 15 five-minute logs and five extended logs all contain complete samples. Their engine errors came from the Windows certificate store and the dummy renderer's material-storage lookup. The baseline had the same diagnostics. The runner reports FAIL when either appears. The final flow log is `builds/test-runs/20261202-003345-40664-b4ce69b1/endless/godot.log` (25 checks, zero failures). One Brood run timed out waiting for the two slots and completed on retry. The static audit matched all 52 catalogue rows to their resources, including text and caps. Every recipe names an existing partner. `git diff --check` passed. No import, windowed run or commit was performed.

Three seeds measure the starting curve and one extended seed exercises the second hunt. The policies can produce hybrids. Scattered naturally evolved Marrow Nest on seed 89. Brood reliably grows the Colony but has only a small pooled clearing-rate advantage over scattered. Rendered readability at four cards, ink visibility near danger telegraphs, and frame-time budgets at a large Colony still need the coordinator's rendered pass.

## Coordinator views

For the coordinator's rendered pass, run each line from the worktree in a fresh PowerShell 7 shell with the normal shared runner slots. These previews grant both stacks and the partner at launch, use the native Lead Rat bot to move and the probe to pick, and end after 100 active seconds. A preview is for observing the effect.

```powershell
./tests/run_tests.ps1 -Check endless -Rendered -TimeoutSeconds 240 -Arguments @('--mode=endless','--endless-probe','--bot','--build=brood','--preview-build','--seed=43','--limit=100')
./tests/run_tests.ps1 -Check endless -Rendered -TimeoutSeconds 240 -Arguments @('--mode=endless','--endless-probe','--bot','--build=contagion','--preview-build','--seed=43','--limit=100')
./tests/run_tests.ps1 -Check endless -Rendered -TimeoutSeconds 240 -Arguments @('--mode=endless','--endless-probe','--bot','--build=carrion','--preview-build','--seed=43','--limit=100')
./tests/run_tests.ps1 -Check endless -Rendered -TimeoutSeconds 240 -Arguments @('--mode=endless','--endless-probe','--bot','--build=frenzy','--preview-build','--seed=43','--limit=100')
```

Watch the next Blight for the four Firstborn Adults, the Lead Rat's previous position for Second Breath, the last meal on a Corpse for Marrow Nest, and a sustained Surge for Drumbeat's repeated rings. Compare the card wrapping in ordinary and four-card hands. Rendered frame time and readability remain coordinator checks.
