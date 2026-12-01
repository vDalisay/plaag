# Phase 1a Â· Prospect

On the verification campaign the bot bought 4 nodes after its first Round and beat The Cathedral Close in Round 22. Total active play was 19.4 minutes. A separate tuning run cleared Zone 6 in Round 22. These are bot measurements. Human pacing has not been measured.

## The Round

Prospect opens from the title screen and uses its own save slot. The Candle starts at 45 s. The 17 Candle nodes add 60 s in total. The short Zone title fades away in 0.9 s while the Lead Rat can already move. The usual Surge, Hide and Raid inputs carry over. The Candle burning out, Lead Rat death and Exterminator defeat use the existing Round end reasons.

A Wisp spawns at a free location 10â€“16 m from the Lead Rat every 4â€“6 s. Its ground ring, tapered ink curl and chimney smoke atlas animate at 12 fps. A Wisp lasts eight seconds and fades over its last second. Each pickup gives 12% more Bite rate and loot, stacking additively for that Round. Fractional earnings accumulate separately for Pestilence and Bones and settle on results. Every fifth Wisp gives the Colony three seconds of Frenzy. The counter uses the additive HUD hook.

## Zones

Each Zone uses nine bounded 28 m chunks. The profile selects the theme list, seed, townsfolk mix, Hygiene, arrival interval, Outcry requirement, Exterminator and payout premium. Reaching 100% Infection on the Exterminator opens the next Zone. The picker preserves the selected Zone across Rounds and permits revisits.

| Zone | Seed | Themes | Townsfolk mix | Hygiene | Outcry | Extra payout | Exterminator |
|---|---:|---|---|---:|---:|---:|---|
| The Alleys | 3719 | alley, alley, square | plain | 0% | 3 | 0% | The Rat-catcher |
| The Market Square | 4552 | market, square | plain, broom | 6% | 5 | 45% | The Rat-catcher |
| The Churchyard | 5385 | churchyard, chapel | plain, broom, club | 12% | 7 | 90% | The Plague Doctor |
| The Riverside | 6218 | riverside | plain, broom, club, club guard | 18% | 9 | 135% | The Plague Doctor |
| The Merchant Row | 7051 | merchant row | plain, broom, club, club guard, torch guard | 24% | 15 | 180% | The Ratcatcher General |
| The Cathedral Close | 7884 | chapel, square, merchant row | plain, broom, club, club guard, torch guard, torch guard | 30% | 19 | 225% | The Inquisitor |

The Rat-catcher in The Alleys takes more Infection per Bite. The Ratcatcher General brings two terriers, whistles more often and sets more traps. The Inquisitor combines Cleanse with more frequent, longer-burning alchemy fire. Both late variants use the existing rigs, telegraphs and private ink materials with a different colour.

## Upgrade Tree

103 UpgradeNodeDef resources form a central Colony root and six branches of 17. Twelve nodes have task gates. Each branch shows its locked capstone and description on inspection from the first visit. The inherited parchment screen supports drag, wheel zoom, keyboard and controller navigation. Overview fits the whole tree. The table gives the first price in Pestilence and Bones. Further levels use the resourceâ€™s cost growth.

Biters, Runners and Bruisers use Colony-wide stat tiers. The shared swarm simulation applies one set of Bite and movement stats across followers. Bruisers improve Adult health. The Lead Rat retains Miasma as its own attack.

Scout rats return Scrap value every six seconds. Nests earn Bones for real time between the previous results and the next Round start, credited in the next results. Base storage is five minutes. Storage upgrades extend the cap. Auto-Surge checks for living prey near the Lead Rat.

### Colony

| Node | Effect per level | Levels | First price P / B | Task |
|---|---|---:|---:|---|
| Colony | Two more Adults join the Lead Rat. | 1 | 1 / 0 | â€” |

### Teeth

| Node | Effect per level | Levels | First price P / B | Task |
|---|---|---:|---:|---|
| Milk Teeth | Each Bite passes on more Infection. | 2 | 2 / 0 | â€” |
| Biters | The Colony leaves less time between Bites. | 1 | 10 / 2 | â€” |
| Long Incisors | Rats can Bite from farther away. | 1 | 15 / 3 | â€” |
| Swift Paws | The Lead Rat and its followers run faster. | 1 | 20 / 4 | â€” |
| Bruisers | Adults can take more hits. | 1 | 25 / 5 | â€” |
| Wide Hunt | A Surge reaches prey farther down the street. | 1 | 30 / 6 | â€” |
| Runners | Rats run faster during a Surge. | 1 | 35 / 7 | â€” |
| Hooked Teeth | Each Bite passes on more Infection. | 2 | 40 / 8 | Collect 8 Wisps |
| Second Wind | The Lead Rat can take more hits. | 1 | 44 / 9 | â€” |
| Deep Bite | Each Bite passes on more Infection. | 2 | 49 / 10 | â€” |
| Hard Pelt | Adults can take more hits. | 1 | 54 / 11 | â€” |
| Quick Blood | The Colony leaves less time between Bites. | 1 | 59 / 12 | â€” |
| Long Hunt | A Surge reaches prey farther down the street. | 1 | 64 / 13 | â€” |
| Split Bite | Adult Bites reach farther and raise Infection faster. | 1 | 69 / 14 | â€” |
| Gnawing Pack | Every twelve Bites bring another Adult into the street. | 1 | 74 / 15 | Reach 20 rats |
| Breaking Cleanse | Bites build Infection faster through Cleanse. | 1 | 79 / 16 | â€” |
| Crown of Teeth (capstone) | Each rat in the Colony makes Bites stronger. | 1 | 83 / 17 | â€” |

### Brood

| Node | Effect per level | Levels | First price P / B | Task |
|---|---|---:|---:|---|
| First Litter | More Adults start the Round. | 2 | 3 / 0 | â€” |
| Hungry Pups | The Colony finishes a Feed sooner. | 1 | 10 / 2 | â€” |
| Quick Weaning | Pups grow into Adults sooner. | 1 | 15 / 3 | â€” |
| Nestmates | More Adults start the Round. | 2 | 20 / 4 | â€” |
| Warm Bedding | Pups can take more hits. | 1 | 25 / 5 | â€” |
| Full Bellies | Each Feed leaves a larger litter. | 1 | 30 / 6 | â€” |
| Old Blood | A larger share of the Colony returns. | 1 | 35 / 7 | â€” |
| Milk Kin | Each Feed leaves a larger litter. | 1 | 40 / 8 | Raise 15 Pups |
| Crowded Den | More Adults start the Round. | 2 | 44 / 9 | â€” |
| Shared Meal | Followers can Feed on corpses. | 1 | 49 / 10 | â€” |
| Early Teeth | Pups grow into Adults sooner. | 1 | 54 / 11 | â€” |
| Thick Fur | Pups can take more hits. | 1 | 59 / 12 | â€” |
| Nursery | Each Feed leaves a larger litter. | 1 | 64 / 13 | â€” |
| Cradle Guard | The Lead Rat can take more hits. | 1 | 69 / 14 | â€” |
| Homeward Trail | A larger share of the Colony returns. | 1 | 74 / 15 | Reach 50 rats |
| Carrion Litter | Two Pups crawl out of each fallen townsperson. | 1 | 79 / 16 | â€” |
| Mother Colony (capstone) | A larger share of the Colony returns. | 1 | 83 / 17 | â€” |

### Plague

| Node | Effect per level | Levels | First price P / B | Task |
|---|---|---:|---:|---|
| Miasma | The Lead Rat sheds pulses of Miasma. | 1 | 9 / 2 | â€” |
| Fever Ring | Miasma reaches farther into the street. | 1 | 10 / 2 | â€” |
| Sour Breath | Each pulse of Miasma gives more Infection. | 2 | 15 / 3 | â€” |
| Short Breath | Miasma pulses more often. | 1 | 20 / 4 | â€” |
| Fleas | Adults carry Fleas to nearby townsfolk. | 1 | 25 / 5 | â€” |
| Far Carriers | Fleas reach townsfolk farther from an Adult. | 1 | 30 / 6 | â€” |
| Black Fleas | Fleas spread Infection more readily. | 1 | 35 / 7 | â€” |
| Contagion | Infected townsfolk spread Infection to their neighbours. | 1 | 40 / 8 | Kill 30 townsfolk |
| Bubo Burst | Dying townsfolk spread Infection in a wider burst. | 1 | 44 / 9 | â€” |
| Ripe Buboes | Each burst carries more Infection. | 1 | 49 / 10 | â€” |
| Quick Fever | Contagion spreads more often. | 1 | 54 / 11 | â€” |
| Flea Cloud | Fleas try to spread Infection more often. | 1 | 59 / 12 | â€” |
| Long Fever | Contagion reaches more distant neighbours. | 1 | 64 / 13 | â€” |
| Wet Cough | Contagion takes hold more readily. | 1 | 69 / 14 | â€” |
| Burst Veins | Dying townsfolk spread Infection in a wider burst. | 1 | 74 / 15 | Beat The Churchyard |
| Pestilent Air | Miasma reaches farther into the street. | 1 | 79 / 16 | â€” |
| Black Breath (capstone) | Each pulse of Miasma gives more Infection. | 2 | 83 / 17 | â€” |

### Cunning

| Node | Effect per level | Levels | First price P / B | Task |
|---|---|---:|---:|---|
| Hide | Hide the Colony inside a House. | 1 | 9 / 2 | â€” |
| Raid | Send Adults into a House on a Raid. | 1 | 10 / 2 | â€” |
| Wisp Trail | Wisps arrive more often. | 1 | 15 / 3 | â€” |
| Deep Shadow | The Colony can stay hidden for longer. | 1 | 20 / 4 | â€” |
| Raid Party | Send more Adults on each Raid. | 1 | 25 / 5 | â€” |
| Long Fingers | Scraps drift to the Lead Rat from farther away. | 1 | 30 / 6 | â€” |
| Gathering Mist | Each Wisp gives a larger Bite and loot bonus. | 1 | 35 / 7 | â€” |
| Wisp Tether | Wisps drift to the Lead Rat from farther away. | 1 | 40 / 8 | Gather 15 Scraps |
| Stolen Bread | Each Scrap is worth more at the end of the Round. | 1 | 44 / 9 | â€” |
| Quiet Eaves | The Colony can Hide again sooner. | 1 | 49 / 10 | â€” |
| Long Visit | Raiders stay inside and Bite for longer. | 1 | 54 / 11 | â€” |
| Lingering Ink | A Wisp lingers in the street for four more seconds. | 1 | 59 / 12 | â€” |
| Short Return | The Colony can Raid again sooner. | 1 | 64 / 13 | â€” |
| Heavy Pockets | Each Scrap is worth more at the end of the Round. | 1 | 69 / 14 | â€” |
| Thick Mist | Each Wisp gives a larger Bite and loot bonus. | 1 | 74 / 15 | Collect 50 Wisps |
| Four Wisps | Every fourth Wisp starts a Frenzy. | 1 | 79 / 16 | â€” |
| Call the Mist (capstone) | Wisps drift to the Lead Rat from farther away. | 1 | 83 / 17 | â€” |

### Candle

| Node | Effect per level | Levels | First price P / B | Task |
|---|---|---:|---:|---|
| Tallow | The Candle burns for 3 more seconds. | 1 | 4 / 1 | â€” |
| Rushlight | The Candle burns for 3 more seconds. | 1 | 10 / 2 | â€” |
| Dipped Wick | The Candle burns for 3 more seconds. | 1 | 15 / 3 | â€” |
| Snuffed Draught | The Candle burns for 3 more seconds. | 1 | 20 / 4 | â€” |
| Pooled Wax | The Candle burns for 3 more seconds. | 1 | 25 / 5 | â€” |
| Wax Cup | The Candle burns for 3 more seconds. | 1 | 30 / 6 | â€” |
| Dry Wick | The Candle burns for 3 more seconds. | 1 | 35 / 7 | â€” |
| Long Taper | The Candle burns for 3 more seconds. | 1 | 40 / 8 | Finish 4 Rounds |
| Steady Flame | The Candle burns for 3 more seconds. | 1 | 44 / 9 | â€” |
| Thick Wax | The Candle burns for 3 more seconds. | 1 | 49 / 10 | â€” |
| Lamp Niche | The Candle burns for 3 more seconds. | 1 | 54 / 11 | â€” |
| Wick Trimmer | The Candle burns for 3 more seconds. | 1 | 59 / 12 | â€” |
| Beeswax | The Candle burns for 4 more seconds. | 1 | 64 / 13 | â€” |
| Night Watch | The Candle burns for 4 more seconds. | 1 | 69 / 14 | â€” |
| Votive | The Candle burns for 4 more seconds. | 1 | 74 / 15 | Finish 10 Rounds |
| Vigil | The Candle burns for 4 more seconds. | 1 | 79 / 16 | â€” |
| Last Light (capstone) | The Candle burns for 8 more seconds. | 1 | 83 / 17 | â€” |

### Nests

| Node | Effect per level | Levels | First price P / B | Task |
|---|---|---:|---:|---|
| Scout Rats | Scouts bring home more Scrap every six seconds. | 2 | 9 / 2 | â€” |
| Nest Stores | Nests earn more Bones while you are away. | 1 | 10 / 2 | â€” |
| Scent the Prey | The Colony Surges by itself when prey comes close. | 1 | 15 / 3 | â€” |
| Scrap Route | Scouts bring home more Scrap every six seconds. | 2 | 20 / 4 | â€” |
| Warm Nest | Nests earn more Bones while you are away. | 1 | 25 / 5 | â€” |
| Watch Rats | The Colony Surges by itself when prey comes close. | 1 | 30 / 6 | â€” |
| Scout Pair | Scouts bring home more Scrap every six seconds. | 2 | 35 / 7 | â€” |
| Deep Stores | Nests can store more time between Rounds. | 1 | 40 / 8 | Infect 50 townsfolk |
| Quick Patrol | The Colony Surges by itself when prey comes close. | 1 | 44 / 9 | â€” |
| Scrap Cart | Scouts bring home more Scrap every six seconds. | 2 | 49 / 10 | â€” |
| Full Larder | Nests earn more Bones while you are away. | 1 | 54 / 11 | â€” |
| Hunt Call | Rats run faster during a Surge. | 1 | 59 / 12 | â€” |
| Night Scouts | Scouts bring home more Scrap every six seconds. | 2 | 64 / 13 | â€” |
| Bone Cellar | Nests can store more time between Rounds. | 1 | 69 / 14 | â€” |
| Far Patrol | A Surge reaches prey farther down the street. | 1 | 74 / 15 | Beat The Riverside |
| Foragers | Scouts bring home more Scrap every six seconds. | 2 | 79 / 16 | â€” |
| Under the Town (capstone) | Nests earn more Bones while you are away. | 1 | 83 / 17 | â€” |

## Balance

The headless probe played with normal damage and the existing Lead Rat bot, settled each Round, then bought the cheapest available level by summed currency cost. Teeth, Brood and Candle break equal-cost ties in that order. A purchase listed again means another level. The probe advances to the highest unlocked Zone and stops after the last victory or 40 Rounds.

```text
godot --headless --fixed-fps 30 res://scenes/modes/prospect/balance_probe.tscn -- --mode=prospect --seed=23 --bot --prospect-balance
```

The probe uses a process-specific save slot. The first tuning run bought seven nodes in Round 1 and finished in Round 12. Later passes raised costs, separated the opening prices, and adjusted the first and last Exterminator gates. The final campaign follows.

| Round | Zone | Seconds | Pestilence | Bones | Levels bought | Peak Colony | Exterminator beaten |
|---:|---:|---:|---:|---:|---|---:|---|
| 1 | 1 | 45.0 | 11 | 4 | Colony, Milk Teeth, First Litter, Tallow | 4 | No |
| 2 | 1 | 48.0 | 8 | 5 | Milk Teeth | 11 | No |
| 3 | 1 | 47.6 | 7 | 15 | â€” | 11 | Yes |
| 4 | 2 | 48.0 | 12 | 9 | Miasma, Hide | 12 | No |
| 5 | 2 | 48.0 | 15 | 15 | Scout Rats | 12 | No |
| 6 | 2 | 48.0 | 24 | 10 | Biters, Hungry Pups, Rushlight | 13 | No |
| 7 | 2 | 51.0 | 27 | 10 | Fever Ring, Raid | 13 | No |
| 8 | 2 | 46.9 | 23 | 13 | Nest Stores, First Litter | 11 | No |
| 9 | 2 | 51.0 | 30 | 13 | Long Incisors, Quick Weaning | 14 | No |
| 10 | 2 | 47.9 | 31 | 27 | Dipped Wick, Sour Breath | 13 | Yes |
| 11 | 3 | 54.0 | 58 | 24 | Wisp Trail, Scent the Prey, Swift Paws | 15 | No |
| 12 | 3 | 54.0 | 43 | 28 | Nestmates, Snuffed Draught | 15 | No |
| 13 | 3 | 57.0 | 44 | 28 | Short Breath, Deep Shadow, Scrap Route | 21 | No |
| 14 | 3 | 57.0 | 62 | 26 | Sour Breath, Bruisers | 19 | No |
| 15 | 3 | 57.0 | 66 | 22 | Warm Bedding, Pooled Wax, Fleas | 20 | No |
| 16 | 3 | 51.1 | 62 | 45 | Raid Party, Warm Nest | 20 | Yes |
| 17 | 4 | 60.0 | 107 | 44 | Wide Hunt, Full Bellies, Wax Cup, Far Carriers | 21 | No |
| 18 | 4 | 63.0 | 94 | 37 | Long Fingers, Watch Rats, Nestmates | 24 | No |
| 19 | 4 | 63.0 | 77 | 25 | Scrap Route, Runners | 28 | No |
| 20 | 4 | 53.9 | 91 | 56 | Old Blood, Dry Wick, Black Fleas | 30 | Yes |
| 21 | 5 | 53.5 | 134 | 92 | Gathering Mist, Scout Pair, Milk Kin | 42 | Yes |
| 22 | 6 | 57.7 | 251 | 116 | Long Taper, Contagion, Wisp Tether, Deep Stores, Scout Rats, Second Wind | 61 | Yes |

## Verification

- A separate headless Prospect soak ran for 300.00 simulated seconds at a fixed 60 Hz with ordinary bot controls and damage. It completed six Rounds and entered the seventh. The soak and the full purchase campaign each logged zero GDScript errors. Headless logs included the Windows root-certificate diagnostic and dummy-renderer material diagnostics.
- A focused flow check collected five Wisps through proximity, measured the new Bite cooldown and Frenzy, paid a Scrap, exercised results Continue, purchased Colony, checked a task gate and selected The Market Square. The next Round started there with zero stacks. The flow check used a controlled Exterminator victory to exercise the transition.
- Loading a fully purchased Prospect slot produced a 105 s Candle. A mechanics check observed magnet pickup, fourth-Wisp Frenzy, a 104% stacked bonus at four Wisps, Auto-Surge with prey nearby, Scout Scrap and the capped idle payment of 780 Bones.
- The Candle bot ran for 120.02 simulated seconds across two Rounds in an isolated profile. The existing Candle save had the same SHA-256 before and after, `bfe6517a0b230fdeb37076d1449dc2a1170cc42643af0a4771c4b3702ee367e4`.
- At 3440 Ã— 1440, Forward+ on the RTX 3070, the Phase 0 fullscreen probe counted 1,500 rats including the Lead Rat. The first contended run averaged 74.4 FPS. Two successful retries averaged 117.0 and 210.3 FPS. The last retry measured a median frame of 2.95 ms and a worst frame of 62.13 ms. Each run used The Alleys, a stationary Lead Rat, 1,499 starting followers and eight seconds of play with the first second excluded from the frame sample. Other Godot processes were present, so the measurements are workload-dependent. No other jobâ€™s process was closed.
- The resource graph has 103 unique nodes, six capstones, twelve task gates and no cycles or missing prerequisites.

## Captures

[Six gameplay frames](zones.jpg) Â· [Wisp, 12 frames at 12 fps](wisp_strip.png) Â· [Upgrade Tree overview](tree.png) Â· [Zoomed Upgrade Tree](tree_detail.png) Â· [Results](results.png)

The Zone frames use the gameplay camera positioned at a representative chunk in each fixed build. The Wisp strip crops twelve consecutive rendered frames. The tree images use an isolated late-game wallet and levels to show the branches.

## Shared requests

The shared Plague Doctor flask writes obsolete FirePatch fields. Use FirePatch.setup with the radius, burn time and delay in the shared script when convenient. Prospect uses a local subclass for the Plague Doctor and The Inquisitor.

## Glossary requests

None.

## Temporary output

The workspace command policy rejected removal of the verification scratch directory, including a second cleanup limited to known test-output extensions. The remaining logs, temporary profiles, screenshots and shader caches are under `scratch/`. Its .gdignore excludes them from Godot imports.
