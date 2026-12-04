# STREET · Endless playtest 4

## Armed people and Elites

Torch and fork bearers take half their former Infection per Bite. The ordinary club-carrying resident uses the same armed resistance. The Watch and the retinue take one fifth until 50% Infection, then one third. This costs about four times their former Bite damage over a whole fight. Recruits inherit the street's current minute scaling. A newly armed resident gets the weapon resistance when they pick up their weapon. The first wound exposes the existing small Infection bar. Plated residents and Crowd wearers drop the existing pavise at half Infection. A Crowd wearer also changes to the unarmoured Watchman figure.

The first Elite is due at 1:02. Successful arrivals are 32–48 seconds apart, provided the street has room. The simultaneous living limit is one at the start, two from 3:00, three from 6:00 and four from 9:00. An eight-name shuffle bag cycles through every kind. The wearer comes from outside the view and carries an eligible Perk, preferably from its family. Killing it drops its Trophy. Walking into the Trophy gives its Perk through the existing pickup and banner. If the Perk became ineligible while the Trophy was on the street, the existing fallback pays three Bones. A wearer’s Infection rises at up to 26 points per second so a large Colony still has time to see the attack.

| Elite | Ground warning | What lands |
|---|---|---|
| Butcher | Four circles toward the Lead Rat, 0.9 s | Charges down the marked path. Overlapping marks deal one blow per rat. |
| Leper | Circle at the Lead Rat, 1.2 s | The cloud holds there for 2.5 s and pulses every 0.75 s. |
| Sexton | Circle on a nearby Corpse or grave, 1.4 s | Raises an armed pilgrim. An existing Corpse used for the cast is spent. |
| Midwife | Muster circle, 1.3 s | Calls two armed townsfolk into the street. |
| Miller | Circle around the sack, 1.15 s | Slams everything inside 4.1 m. |
| Knight | Frontal arc, 1.15 s | Strikes once, then holds a shield wall that pushes the Lead Rat out for 1.6 s. |
| Houndmaster | Kennel circle, 1.1 s | Calls two dogs. Kennel dogs hunt even a strong Colony. |
| Torchbearer | Four circles along the trail, 1 s | Advances down it and leaves fire for 2.5 s. |

All eight warnings appeared in the rendered Round. Each wearer completed its cast, died, dropped its Trophy and gave its carried Perk when walked into. The Sexton raised one pilgrim, the Midwife called two helpers and the Houndmaster called two dogs. The cap course admitted 1, 2, 3 and 4 wearers at the four thresholds. Bottomless Gullet and the Winding Dance also skip Elite wearers. Before that fix, the ten-minute build could carry a Miller out of targeting and leave it alive at 98.5% Infection for 150 seconds. With the same build and the capture checks in place the Miller died after 3.95 seconds of contact. The two line attacks share the four-circle warning. The borrowed props and the moving fire trail help distinguish them after contact. [Eight warnings and their impacts](elite-encounters.jpg)

## Feeding, wounds and movement

A fresh Adult survives one positive-damage hit and dies to the second. A fresh Pup dies to one. Health Perks can add protection. Exterminator blasts wound through the native sim, and a Church blow spends each strike on a distinct exposed follower. Both Windows GDExtension targets were rebuilt.

Standing within 3.5 m takes one meal from **each** available Corpse on a Feed. The base Feed takes 0.75 s, with 0.5 s between litters. The birth allowance grows at 14 Pups per second and can hold 60, up from 7 and 30. Pups Mature in 7.5 s. The moving touch Perk takes a single Corpse within 1 m. Gorge shortens feeding by 0.12 s per stack. Second Helping shortens the gap by 0.1 s per stack. Milk Teeth lets Pups take meals independently, removing five seconds from their remaining maturation. Up to 144 Crowd meals remain available for 90 s, with the oldest replaced first when the pool fills.

Swift Paws adds 0.45 m/s per stack. Long Stride adds 8% per stack. After two seconds without Surge, a Bite or a wound, running speed rises by 35% and the followers narrow into a file. Clear Street adds 12 percentage points to that quiet bonus per stack. Red Heels gives 20% per stack for 1.5 s after a kill or Feed. Further kills or meals refresh the timer.

In the live street course, overlapping area marks killed the Pup and left the Adult on one hit. Two separated Corpses were both eaten on the same stationary Feed. Milk Teeth let the isolated Pup eat and Mature within four seconds. The walking Lead Rat skipped food until touch feeding was granted. Surge, quiet running and a wound with Long Stride produced speed factors of 1.00, 1.35 and 1.08. Killing with Red Heels then raised 1.08 to 1.296. Over a 38.31 m run on a clear street, 24 followers formed a file 8.19 m long and 1.13 m wide. [Street encounters](street-encounters.jpg)

## The Well

The first two stacks need a well, canal or puddle within 8 m of the Lead Rat. The third can also open a hole on dry paving within 6 m. The fourth and the Drowned God reach 10 m. Collateral Bite damage observes the radius around the Lead Rat, including when a hole acts again after the Lead Rat has moved. The Well's power coefficient drops from 30 to 19.5 per stack and the Drowned God's from 40 to 26. Ordinary Crowd wearers can still be taken under. Elites and bosses receive the strike where they stand.

## Real-game measurements

The riverside course lifted an ordinary person with one Well stack. On dry paving the first two stacks did not cast, the third reached a target at 4 m, and the fourth reached one at 9.5 m. The resulting strikes raised Infection on both the Miller and the Executioner. The Executioner moved 0 m. The Drowned God took an ordinary target at 9.9 m, left another at 10.1 m and struck the two larger targets in place.

### Contact times

Each target starts fresh, at the same distance. The four Colony sizes and loadouts come from a single seed-43 ten-minute run with ordinary Perk draws and an invulnerable Lead Rat. The sampling run preceded the Gullet capture fix. The corrected encounter replay holds the sampled level and lets the followers settle for two seconds before the Lead Rat Surges. The table gives simulated seconds from contact to death. A single physics tick is about 0.017 seconds.

| Minute | Adults including Lead Rat | Pups | Level | Baker | Torch bearer | Watchman | Miller (Elite) |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 2 | 0 | 4 | 3.90 s | 9.63 s | 31.23 s | 52.68 s |
| 3 | 16 | 1 | 11 | 0.05 s | 0.22 s | 2.60 s | 9.73 s |
| 6 | 1,401 | 0 | 26 | 0.03 s | 0.03 s | 0.05 s | 4.20 s |
| 10 | 1,384 | 17 | 39 | 0.03 s | 0.03 s | 0.03 s | 3.95 s |

A second seed-43 build reached minute 3 with 352 Adults including the Lead Rat and 86 Pups. With that Colony, a baker and a torch bearer fell in 0.03 seconds, a Watchman in 0.05 and a Miller in 4.18. Armed resistance is apparent in a small Colony. Several hundred followers can still overwhelm it on contact.

### Rebuilding after one boss blow

| Single blow | Starting followers | Killed | Wounded survivors | Feeding to regain 60 |
|---|---:|---:|---:|---:|
| Executioner axe sweep | 36 Adults, 24 Pups | 2 | 7 | 0.77 s |
| Archangel lane strike | 36 Adults, 24 Pups | 3 | 4 | 0.77 s |

Seed 43, fresh unupgraded followers interleaved within 0.9 m of the Lead Rat, an invulnerable Lead Rat and one attack per trial. The course placed one edible Crowd Corpse per lost follower, 2.6 m from the stationary Lead Rat. The time runs from the start of feeding until the lost headcount returns as Pups. The wounded Adults still have one hit left. Gathering bodies or waiting for the new Pups to Mature adds time in a moving fight. [Boss blows and the recovery frames](boss-recovery.jpg)

### Limb kills

Seed 43, from 2:00 to 4:00, starting with two stacks of What Is in the Well, one Tail Flail and an invulnerable Lead Rat. The fixed-kit bot suppresses card hands. Trophies remain collectible and routes can diverge. The numerator counts direct Limb kills credited by the RoundDirector. The denominator counts all credited townsfolk deaths, excluding Prey. The baseline at `876b728` recorded 239 of 405 (59.0%) and finished with a third Well stack. The final comparison recorded **44 of 167 (26.3%)**, down 32.7 percentage points. It finished with two Well stacks, Tail Flail and Quarantine. Earlier passes recorded 0 of 134 and 47 of 156. The route and the Trophies collected affect the share. Both fixed-kit rounds exited successfully and Godot reported an ObjectDB cleanup warning on shutdown in both. The riverside course separately checks that the first-stack weapon still takes a target beside water.

### Reproducing the measurements

Run the repository's `tests/run_tests.ps1` with `-Check endless -LockWaitSeconds 600`. Start with `--endless-check --seed=43` and a 40-second execution timeout. Add `-Rendered` for films and the 1080p lap.

- `--endless-probe --bot --god --dodge --repeatable --policy=follow --seed=43 --limit=601` plays through ten minutes and prints the four `STREET_BUILD` records. The single-target replay accepts those four arrays as a JSON array encoded in UTF-8 Base64 with `--street-study=cohorts --street-builds=<data>`. It uses the sampled levels, Perk stacks, follower counts and the Lead Rat’s swallowed weight and bulk. The exact four arrays behind the table are in [cohorts.json](cohorts.json). The trials hold a fresh target 0.85 m from the Lead Rat through displacement effects, and include Bite cooldowns. Each trial clears previous Corpses and restores the sampled weight and bulk. The replay reconstructs the Colony and its Perks with fresh followers. It preserves live weapon cooldowns between targets and resets the Lead Rat’s Bite for first contact. They do not include the time spent pursuing it across town.
- Add `--street-study=elites`, `--street-study=street` or `--street-study=blows` to `--endless-probe --god --seed=43` for individual encounters. Rendered courses save their frames inside the isolated run directory.
- `--endless-probe --bot --repeatable --seed=43 --god --grant=deep,deep,lash --fixed-kit --start-at=120 --limit=240` reproduces the Limb comparison. Compare `limb_kills` and `kills` in the final `ENDLESS_SAMPLE`.
- `--endless-probe --god --seed=43 --profile-1080 --uncapped --street-study=lap` measures rendered frames against wall time over two ten-second laps at minute 20.

From the project root, replay the recorded Colony samples with the following command after the short check.

```powershell
$streetBuilds = Get-Content docs/work/modes/endless/playtest4/street/cohorts.json -Raw
$streetEncoded = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($streetBuilds))
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 250 -LockWaitSeconds 600 -Arguments @('--endless-probe', '--god', '--seed=43', '--street-study=cohorts', "--street-builds=$streetEncoded")
```

The last short seed-43 Round check completed all 38 cases. The rendered Elite, street and boss-recovery courses each finished with zero failed observations. The street course covers both resident and Crowd plate, all four Well stacks, overlapping attack marks, feeding, movement and the Drowned God.

## Late-street performance

At minute 20 the rendered Round walked two ten-second squares, topping back up to 999 followers and at least 384 Crowd actors every half second. The camera settled near 45 m. The numbers use presented frames divided by wall time over both laps. The viewport measured 1920 × 1080 with VSync off.

| Run | FPS | p95 frame time | Mean followers / Crowd | Mean GPU / physics time |
|---|---:|---:|---:|---:|
| First profiled walk | 29.88 | 60.03 ms | 990 / 412 | 2.5 / 18.6 ms |
| Walk during host memory pressure | 4.86 | 250.59 ms | 991 / 402 | 3.3 / 36.3 ms |
| Final build, first walk | 35.04 | 50.03 ms | 985 / 405 | 4.1 / 16.7 ms |
| Final build, repeat | **43.89** | **44.64 ms** | **986 / 419** | **3.4 / 16.1 ms** |

The 90 FPS target remains open. The final repeat spent 2.75 ms per physics tick in the Colony and 4.64 ms in the Crowd. It submitted 2,429 draw calls and 1.23 million primitives per frame. Other running engine processes and paging make the difference between the two runs unsuitable for attributing a cost to an individual STREET change. STREET skips the Corpse transfer to native code when followers cannot eat, queries the small-bar registry for bitten targets and handles overlapping Elite circles in a single native pass.

## Art needed

Use the existing Crowd ground origin and footprint. The sizes below are multipliers of the ordinary figure. The timing in the attack table is the gameplay contract for the warning and strike. Draw for 12 fps and check the warning and contact silhouettes at the wide camera distance.

| Elite | Borrowed figure and prop | Scale | Poses for Opus |
|---|---|---:|---|
| Butcher | Carpenter, hunter’s weapon | 1.65× | Carry cleaver, wind up, charge, follow through |
| Leper | Flagellant, cross | 1.55× | Limp, gather cloth, release cloud, recover |
| Sexton | Sweeper, fork | 1.60× | Carry spade, plant, dig, raise |
| Midwife | Washerwoman, standard | 1.55× | Walk, beckon, call, lower arm |
| Miller | Baker, town grain sack | 1.80× | Shoulder sack, lift, slam, recover |
| Knight | Town guard, standard and pavises | 1.70× | March, brace, hold shield wall, release |
| Houndmaster | Lantern Watchman, hunter’s weapon | 1.60× | Lead hounds, whistle, loose leads, recover |
| Torchbearer | Lantern Watchman, torch | 1.65× | Carry, lower torch, sweep along paving, recover |

The Watch and retinue need intact plate, a cracked plate, shed fragments and an unarmoured figure on the ordinary Crowd rig. Align the shield drop to the half-Infection transition. The existing falling pavise, club impact and lantern Watchman carry this transition for now. Each Elite also needs an idle, walk and fall that fits its listed size. The Trophy follows the carried Perk and uses the existing family sign.

Perk emblems use the picker's 100 × 100 design window. Each entry currently uses the complete existing emblem listed beside it.

| Perk key | Title | Borrowed emblem key |
|---|---|---|
| `long_stride` | Long Stride | `swift` |
| `clear_street` | Clear Street | `heel` |
| `red_heels` | Red Heels | `frenzy` |
| `pup_table` | Milk Teeth | `maturing` |
| `second_helping` | Second Helping | `gorge` |

## What remains

Opus owns the finished Elite figures, armour break and five Perk emblems listed above. The late-street 90 FPS acceptance check is open. The contact table uses one naturally drawn build. Run-level balancing still depends on the opening and hand cadence that FEEL brings to the merge.

## Merge hooks

- **RITES** · In `rites.gd`, keep the site and offer work from RITES. The Elite clock, `wear`, `post`, `_wear` and `_unwear` dispatch to the STREET roster and attack controller. Keep the existing Trophy pickup contract when reconciling banners. Exterminator Trophies retain their separate path.
- **FEEL** · In `prey.gd`, keep the kennel flag reset, the dog bravery exception, the Corpse lifetime and the kill notification. In the Lead Rat’s wound handler retain the quiet-running reset on an accepted wound. The shared Bite and payout callbacks notify movement. The stationary wound check clears any unfinished test Pounce.
- **RAIDS** · In `church/encounter.gd`, `sear` calls the Endless Colony's `sear_followers`. Its two counts are strikes spent and followers lost. Keep the RAIDS attack's own geometry and quotas. The shared Impact pin hook only nails followers that actually die.
- **Glutton and the dance** · The victim filters in `glutton.gd` and `vitus.gd` call the Well’s `Grabs.can_lift` rule so a capture cannot strand an Elite off the street.
- **Shared game** · The shared Lead Rat selects the Endless gorge radius and calls the Endless Colony for neighbouring bodies. The shared townsperson delegates resistance and plate shedding in Endless. The native sim uses explicit Endless parameters for wounds and Pup feeding. The shared Colony consumes meals taken by Endless followers. The Endless Round applies its follower health, Feed and maturation defaults after district setup.
