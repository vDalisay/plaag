# Earlier feedback, lane D, 16 December 2026

Items 17 to 22 are complete for lane D, uncommitted on `gods-fb3d`. All requested checks passed. No native changes, DLL rebuild, drawing or import.

## What remains

No lane D implementation, test, rendered take or requested measurement remains outstanding. The Town check cancelled for disk space was rerun successfully. Two things remain outside this lane.

- Opus still needs to cut The Flagellants emblem. The rendered card still shows the ribs and heart.
- The merged lash still needs the Town check after integration. This checkout has the fan Swipe. There was no lane A handover here or on `gods` when checked. The measured five Swipes apply to this checkout. The later performance pass belongs to the combined build.

## Changes by file

Perk resources are in `data/endless/perks/`. Scripts are in `scripts/modes/endless/` unless prefixed with a different directory.

- `crowd.gd`, `crowd_infection.gd` and `scripts/components/infection_component.gd` give the opening Town Watch a Swipe multiplier, reset on pool reuse. Lone guards are the ordinary attackers before the Watch turns out. Ratters and mobs cannot strike. The guard takes 0.6 of a hit divided by five in plate, then by three after the shield breaks at 50. A 7.5 multiplier gives 18 per Swipe for three hits, then 30 for two. It applies to guards recruited before the Watch minute for the rest of that life. Adult Bite stays 5 and the Lead Rat's base chunk stays 20. The First Night, other targets, Movement hits and later recruits keep their old damage.
- `tests/town_flow.gd` steps only the Lead Rat's Swipe against the same patrol guard that just jabbed him. `tests/boss_review.gd` packs 300 real Adults across the Square and holds the Colony still while the Gatewarden, Executioner and street Inquisitor walk from 12 m away to within 7.5 m of the Lead Rat.
- In `data/endless/perks/`, `long_stride.tres`, `nose.tres`, `rend.tres`, `heart.tres` and `litters.tres` are parked. `picker_emblems.gd` drops their card lookups and summaries. The underlying cuts and the existing rib emblem remain.
- `swift.tres` uses the existing stride effect, 8% each up to five. `skin.tres` raises Iron Pelt to five levels of +6 health and healing. `red.tres` takes the blue Black Mother slot of Plague Litters, keeping its 2 immediate Pups and Red Litter's +3 per Feed, three levels. Parked `upgrade_litters.tres` now references Red Litter.
- `bell.tres` makes Funeral Bell a grey Colony Perk. Bell Foundry is parked. Using a different source from Great Bubo makes the existing prerequisite rule require Bubo Rupture instead of giving it away, keeping two cards per god Ring. `forsaking.gd` protects the last required level at the Altar and `effects.gd` only bursts with an active Bubo, including during Wrath or after renouncing it.
- `rib.tres` keeps the id and mechanics of The Flagellants and uses the owner's text. `magnet.tres` adds Bone Magnet's next level and flavour.
- `round.gd` folds old Long Stride, Heart and Litters into Swift Paws, Iron Pelt and Red Litter at the surviving caps. It carries locks, burned cards, pending Trophies, Litters Temptations and Heart's health change. Already held Rend and Keen Nose remain playable through old saves. New hands exclude them.
- `arsenal.gd` opens Burrow. The existing draw samples three of the four base moves. `nest_upgrades.gd` renames The Flagellants and keeps the 250-Bone Burrow node, id, art and tree position as Quick Burrow. `movement.gd` deducts one second from Burrow's eight before Practice and cooldown bonuses. Previous buyers get the benefit automatically.
- `first_night/first_night.gd` puts Iron Pelt in the Hen hand. `first_night/mauled.gd` gives Gnaw in place of Rend and `first_night/check_night.gd` checks the Mauled's page. The fixed Scurry, Burrow and Pack Leap hand is unchanged.
- `probe.gd`, `bosses/raid_probe.gd`, `elites/gallery.gd` and `street_study.gd` use surviving cards in kits, priorities and Trophy setups. `check_areas.gd` and `walk_on_film.gd` carry Bone Magnet instead of Rend.
- `tests/run_checks.gd` covers the ten remaining Arsenal locks. `check_flow.gd` checks the base Movement deal, Quick Burrow purchase, Bell and Red Litter gates, an active Elite reward and legacy Swift Paws restoration. `tests/rites_flow.gd` updates health, payment and late-build setups.
- `GLOSSARY.md` records the curse and Movement hand. In `docs/work/gods/`, `perk_review.md` and `curse_review.md` record the answers, `card_text.md` matches the cards and this handover records the work.

## Headless checks

Headless Godot 4.6.3 via `pwsh -NoProfile -Command "./tests/run_tests.ps1 ..."`, one invocation at a time with `-LockWaitSeconds 600`. Durations include contention for the runner slots. Logs under `builds/test-runs/<run>/<check>/godot.log`, with process status in the run's `summary.txt`. Run names below omit `20261216-`. Each Endless route uses `-Check endless -Arguments @('--endless-check','--seed=43',...)`.

Baseline `000052-45008-74ca30d9` measured **34 Swipes** with the new assertion before tuning, exit 1 in 59.28 s. Windows also failed to read its root certificates. Subsequent jobs used the temporary Git CA override, removed after each job. Cancelled one queued job when other work consumed disk space and stopped a run after the parser caught a missing colon in the new getter. Fixed before the following passes.

| Route | Checks | Runner seconds | Run |
|---|---:|---:|---|
| --town-check | 29 | 49.40 | 001849-46916-c7ea33cd |
| --boss-review | 536 | 95.14 | 001939-19676-04c17e44 |
| --endless-check, seed 43 | 358 | 70.37 | 002116-48180-0d71b4d4 |
| --first-night=0 --first-night-check | 61 | 58.08 | 002228-25648-0b152b5f |
| --rites-check | 23 | 49.96 | 002328-50740-9626db53 |
| --rites-check --wrath-check | 72 | 55.50 | 002419-47996-2696439a |
| --rites-check --beasts-check | 19 | 54.86 | 002517-51252-b41b2b0e |
| -Check shire --shire-check --shire-reached=pits --shire-reveal | PASS | 52.27 | 002613-45740-37201999 |
| --clock-review | 9 | 49.42 | 002707-41028-6de0a47d |
| --rites-check --trade-check | 14 | 51.67 | 002759-34996-be9bf352 |
| -Check run_checks | 138 | 1.73 | 002852-50896-1aee0302 |
| --first-night=3 --first-night-check=death | 12 | 29.10 | 002909-1836-1c1f0540 |

The same guard died on **Swipe 5** with the opening kit. The log still reads chunk 20, Adult 5. All 300 Adults were still present as the Gatewarden reached 7.495 m, the Executioner 7.487 m and the Inquisitor 7.486 m. No boss movement fix was needed.

All listed passes exited 0. The main flow exercised the Nest migration, purchase, save reload, retry, Perk gates and Walk on. Clock review carried Long Stride into the Harbour as Swift Paws at 8%. Movement dealt three cards and all six moves completed 200 uses apiece without getting stuck. The First Night finished through the Gatewarden and paid the wallet once. The Flagellants charged 12 Adults on a hand reroll. The Chest charged once.

## Rendered follow-up after disk space recovered

Run `20261216-022733-45064-37feb465` passed **10 checks**, exit 0 in 36.86 s, with no warnings. Godot 4.6.3 ran the Endless scene on the hidden desktop through the same runner, seed 43, with `-Rendered -FixedFps -Resolution 1280x720` and `--film-check`. A temporary review block in `check_flow.gd` drove the real picker, Movement and Nest. The block and temporary certificate override were removed. The seven JPGs were deleted after inspection. The log remains at `builds/test-runs/20261216-022733-45064-37feb465/endless/godot.log`.

- With an empty Nest and the base Arsenal, the deal showed Tail Swing, Burrow and Pack Leap. Selected Burrow and activated it. Base recovery was 8.0 s. Bought Max Health and Quick Burrow, reloaded the isolated save, cleared the remaining wait and activated Burrow again. Recovery was 7.0 s.
- Granted Tail Flail, Blight Litter and Bubo Rupture for eligibility. Staged two three-card hands. Focused Swift Paws, The Flagellants, Bone Magnet, Iron Pelt, Red Litter and Funeral Bell in turn. All six titles fit. The full descriptions and flavour lines were readable above the controls, including the complete Flagellants text. Bone Magnet read “Even the bones come when he calls.” The card faces use short summaries and the details appear on focus.
- Selected Swift Paws and Iron Pelt, then granted extra levels to exercise the caps. Five Swift Paws gave 1.4 times base speed, five Iron Pelt gave 30 extra health, three Red Litter gave 9 extra Pups per Feed, and one Funeral Bell with one Bubo Rupture gave 48 burst Infection.

## Risks and cost

The death route returned via the Nest to lesson 3 and passed, with one `ObjectDB instances leaked at exit` warning in stderr. Earlier performance handovers report a similar warning on other lessons. Its origin is unconfirmed here. Free disk space fell below 10 GB during concurrent work elsewhere. No other lane's files were removed. The final check ran with over 18 GB free.

No new per-frame loops, nodes or allocations. One scalar per Infection meter, a branch when reading a Bite multiplier and a multiplication for a qualifying Swipe. A death with burst bonuses checks for active Bubo. Other work is at recruitment, choice, move activation or restore. No frame-rate claim is based on the fixed-rate review. The test scripts accelerate beats or hold rats still. They do not measure hand control or normal fight timing.

## Art needed

Opus only. The Flagellants (`rib`), single static pose, bowed rat beneath a scourge with three knotted thongs. Match the other cursed cards and make the thongs and the Adult paying for a reroll legible at a glance. Use the existing 100 by 100 emblem coordinates in the 264 by 430 picker leaf. This UI mark has no world size in metres. The old ribs and heart remain until replaced.
