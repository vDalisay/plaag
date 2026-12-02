# Endless Abominations

Fourteen new Perks take the pool from 52 to **66**, including two new Cursed Perks. Four Evolutions can produce five Abominations. An Abomination belongs to the first qualifying pair for the rest of that Round. Other Evolutions can still awaken.

All ten focused drafts hit their intended Abomination on seeds 43 and 89. Median awakening was **3:18**. Caffa on seed 43 went from **15 kills in minute one to 174 in minute six**. The second Exterminator killed an awakened Rat Wheel on seed 89. Both scattered runs survived the 6:30 cutoff with fewer than half as many kills per minute as the focused builds pooled.

## What changes in the street

| New Perk | Family | What the player sees or does |
|---|---|---|
| Tail Flail | Frenzy | Three rats swing tail-to-nose on a 4 m arm. The tip Bites for 22 Infection per stack. Walk beside a crowd to rake it. |
| Drawn Sinew | Frenzy | Bites gain 0.6 m of reach. Holding Surge extends the flail by another 2 m. |
| Grave Sling | Contagion | Every 2.4 s a Skeleton tumbles head over heels towards a target. The landing leaves a crack and hits within 3.8 m for 32 Infection per stack. |
| Splinter Tooth | Contagion | Every fourth Bite can jump 6 m at half strength. Short ink stitches mark the path. A jump can jump again. |
| Grave Dancer | Carrion | A kicking Skeleton retraces the Lead Rat's route. Lead people across its path for 24 Infection per stack. |
| Heel Bones | Carrion | Two Adults join immediately and the Lead Rat gains 0.6 m/s to pull the procession through the next street. |
| Powder Pups | Brood | A large Pup makes a half-second charge to an aimed point every 2 s. Contact at the end strikes within 2.8 m for 36 Infection per stack. |
| Short Fuse | Brood | Three Pups join, maturity takes 3 s less and every fourth birth fires a charging Pup from the birthplace. |
| Overbite | Frenzy | Every fourth eligible Bite repeats against the same victim. The echo deals 1×, 2×, 4× or 8× the landed chunk at successive stacks. |
| Bone Tithe | Carrion, rare | Each Bone earned in the Round adds 1% to street-weapon damage. A long run keeps finding value in deaths and bounties. |
| Pilgrim Teeth | Contagion | Each fallen Landmark adds 40% to street-weapon damage. The detour pays on every subsequent swing, step or landing. |
| Last of the Litter | Brood | Each missing Lead Rat health adds 12% to street-weapon damage. A nearly dead Colony leader can still turn a fight. |
| Porcelain Teeth | Frenzy, Cursed | Street weapons deal triple damage. The Lead Rat's maximum health becomes one, including after future health Perks. |
| Rib Cage | Carrion, Cursed | Street weapons deal double damage. Each reroll takes one maximum health down to a floor of one. |

Street weapons are the flail, sling, dancers and charging Pups. The four damage factors for wealth, travel, injury and curses multiply. For example, 100 Bones with Bone Tithe, two fallen Landmarks with Pilgrim Teeth, and Rib Cage yield **7.2×** damage. The five Perks that require a street weapon enter the appropriate draft pool once the player holds one.

| Evolution | Ingredients | What arrives |
|---|---|---|
| Millwheel | Tail Flail III + Drawn Sinew | A second braid sweeps the opposite side. Both arms extend to 6 m, or 8 m during Surge. |
| Flying Wake | Grave Sling III + Splinter Tooth | A primary landing launches a second Skeleton from the crater at 80% power, aiming away from the original victim. |
| Bone March | Grave Dancer III + Heel Bones | Three dancers follow successive footprints and Bite independently. Bending the line back through a crowd brings the rear dancers into reach. |
| Split Litter | Powder Pups III + Short Fuse | A lethal Pup charge launches two fresh charges from the victim. One kill can split into four, then eight, while targets remain. |

| Abomination | Evolutions | What the player can recognize |
|---|---|---|
| The Rat Wheel | Millwheel + Split Litter | Eight rats interlock on two crossing rings at each flail tip. Adult count grows the wheels' silhouettes and reach. Their impact multiplies by **2 + 0.18 per Adult**. |
| Caffa | Flying Wake + Split Litter | Death loads a Skeleton at the victim's position. Its wooden bier tumbles down with 100 base Infection across 5.5 m. Its kills launch the next volley from farther down the street. |
| Danse Macabre | Bone March + Split Litter | Five dancers arrive. Each death adds one until ten trace the Lead Rat's footsteps. Each dancer kill births two Pups, and every fourth birth shoots another charge. |
| The Bell Foundry | Millwheel + Flying Wake | Two cast bells swing at the ends of the braids. Skeletons fly from the moving lip. Each landing winds the mechanism up to six times, shortening the interval from 0.95 to 0.55 s and accelerating the swing. |
| The Ossuary Clock | Millwheel + Bone March | Five Skeletons mark a long iron pointer and three mark a shorter hand that sweeps twice as fast in reverse. Each landed dancer Bite moves the dial. The twelfth hits for **16×** and leaves a dial in the street. Twelve dancers strike its hours in sequence. Every death in that sweep widens the remaining blows. |

The arms move continuously. The rolling rats, tumbling Skeletons and dancers change pose at twelve drawings per second. The dancers reuse the townsperson's Skeleton mesh, with two kicks baked from its geometry at Round load. The rat bodies reuse the Colony's mesh. The bell has a flared lip, raised shoulder and crown. All eight drawing batches use opaque geometry. Evolution arrival plays a burst, hitstop and camera punch through GameFeel. An Abomination adds six impact marks around the Lead Rat. Simultaneous awakenings share the larger beat.

![Danse Macabre crossing a street in the real Endless Round](danse.png)

*Danse Macabre, seed 43. The Lead Rat turns through the gap between two houses. The Skeletons behind it are still dancing along the previous stretch of street.*

## Why these combinations

- A player can plan towards a named outcome and still discover how it behaves on the street. Vampire Survivors lets players discover unions and chained Evolutions. The Binding of Isaac ties item combinations to the character's identity. Here two familiar weapons change their silhouette when they meet. [Vampire Survivors 1.0 notes](https://store.steampowered.com/news/posts/?enddate=1666281806&feed=steam_community_announcements) · [The Binding of Isaac](https://store.steampowered.com/app/250900/)
- A satisfying chain shows where the next event came from. Risk of Rain 2 tunes individual proc coefficients. Nova Drift moves a weapon's point of origin or changes what a mine does on impact. Caffa makes a townsperson's death the launch site of the next shot. Noita's physical spell combinations informed the decision to let the player see the entire trip. [Risk of Rain 2 developer notes](https://store.steampowered.com/news/app/632360/view/680768104678034190) · [Nova Drift Super Mods](https://store.steampowered.com/news/posts/?appgroupname=Nova+Drift&appids=858210&enddate=1606403375&feed=steam_community_announcements) · [Noita](https://store.steampowered.com/app/881100/)
- Balatro rewards recognizing that two multipliers act on each other. Be My Horde turns a defeated enemy into another attacker. That suggested two different currencies for Plaag. One Bone can strengthen every future shot, and one kill can put another dancer in the line. [Balatro](https://store.steampowered.com/app/2379780/) · [Be My Horde](https://store.steampowered.com/app/2499520/)
- Brotato's visible weapon positions, Halls of Torment's ability growth, and 20 Minutes Till Dawn's upgrade choices suggested keeping the new weapons easy to identify before they evolve. The orbit, high arc, trailing line and ground charge each show the player where to steer next. [Brotato](https://store.steampowered.com/app/1942280/) · [Halls of Torment](https://store.steampowered.com/app/2218750/) · [20 Minutes Till Dawn](https://store.steampowered.com/app/1966900/)

## Drafting and threat

The opening Blight hand offers two different new weapon families and a third distinct Archetype. The player still draws from the full common pool afterwards. Once 135 active seconds have elapsed, an ordinary hand can offer one eligible ingredient from each family compatible with a held Evolution. Selecting one reserves one slot in subsequent ordinary hands for that recipe. The remaining slots, Landmark hands and Exterminator rewards use their normal pool. Completing both Evolutions always works immediately, including before 135 s.

On awakening, incoming street chunks gain an additional reinforcement up to five per chunk. These reinforcements are 25% larger, walk 22% faster and take 60% of ordinary Infection. When an Abomination faces a scheduled hunt, the next Exterminator follows twelve seconds later if fewer than two are present. The escort cannot summon another escort. The first minutes keep the original Vigilance and hunt clocks.

The picker and HUD can call `round.perk_progress(perk_id)` without changing the draft. It returns a fresh snapshot with the base stack count and requirement, partner ID and ownership, Evolution title and state, plus candidate Abomination IDs, titles, required Evolutions, completion count out of two and whether a previous awakening locked the path. A Perk without a recipe returns an empty dictionary. `awakened(kind, title, text)` emits once per completed tier. `round.abomination` holds the winner's ID. The picker call signature is preserved.

## Work limits

| Work | Bound |
|---|---|
| Secondary Bites and launches | Generations 1–4. A native Bite is generation 0. Delayed death bursts carry their originating generation. A repeated Bite cannot immediately repeat itself. |
| Pending descendants | 32 admitted between consumer resets, at most 32 queued, at most 6 removed per frame. When full, excess requests are discarded. |
| Projectiles and charges | 16 in flight combined, 6 launches per frame, at most 16 flight updates. Ordinary shells fly for 0.8 s and Pups for 0.52 s. |
| Contact and acquisition | Cache refreshed every 0.22 s. Inspect up to 192 streamed candidates within the group listing, retain up to 64 within 38 m. At most 1,024 distance tests and 16 successful weapon Bites per frame, shared across every weapon and descendant. |
| Dancers, wheels and marks | 10 procession dancers, one twelve-hour sweep with up to three visible figures, 24 footprints, two wheels of eight rats, one overflow giant. Up to eight 0.16 s Bite paths of three ink stitches. Eight mesh pools of 48 instances. |
| Colony expansion | 384 native followers, plus the Lead Rat. Overflow births become mass on one giant. Each adds one Bite power, up to 100,000 mass. The native extension limit is 6,000. Initial debug grants also convert in bulk. |
| Existing lingering effects | 48 active areas. Each pulses at most once per one-second tick. Delayed burst births also obey the generation boundary. |
| Threat and awakening | 16 pending reinforcements, one consumed per rendered/process frame. One additional hunter per scheduled hunt subject to the two-live-hunter check. One GameFeel awakening beat per real second. |

Midnight resolves at most one hour per frame, at 0.10 s intervals. It sweeps an 8 m dial at twice ordinary dancer power. Each kill adds 0.5 m to the next impact radius, up to 7.5 m. The hour strikes can feed Bite and death Perks, and only the two moving hands can wind another Midnight.

## Development evidence

The first five seed-43 drafts used two-stack bases. All five reached their intended Abomination between **2:04 and 2:15**. Caffa's minute totals rose from 8 to 121 and its secondary Bites reached generation four. Three-stack bases slowed the payoff. With weighting alone, one later Caffa policy spent 6:02 assembling the wrong Abomination and one Rat Wheel policy died at 4:19 with only Millwheel. Those observations led to the cross-Archetype choice and the reserved ingredient in ordinary hands.

## Paired draft runs

Fresh progression, normal damage, native Lead Rat bot and an actual three- or four-Perk picker. The focused policy pursues the two named recipes, spends available rerolls on eligible ordinary hands and can decline an unrelated recipe. Scattered favours its least-invested Archetype. The same seed fixes the town and draft streams. Actor timing and the path still vary. A plus sign marks survival to the 6:30 observation limit. Each minute column counts kills in that complete minute. The total includes the final partial minute.

| Policy | Seed | Survival | First Abomination at | M1 | M2 | M3 | M4 | M5 | M6 | Kills | Hunters beaten / met |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Rat Wheel | 43 | 6:30+ | Rat Wheel 3:39 | 8 | 14 | 22 | 58 | 29 | 69 | 255 | 2 / 2 |
| Rat Wheel | 89 | 6:02 | Rat Wheel 3:55 | 10 | 13 | 17 | 39 | 26 | 10 | 115 | 1 / 2 |
| Caffa | 43 | 6:30+ | Caffa 3:30 | 15 | 16 | 27 | 90 | 91 | 174 | 507 | 2 / 2 |
| Caffa | 89 | 6:30+ | Caffa 2:58 | 14 | 17 | 33 | 120 | 108 | 111 | 473 | 2 / 2 |
| Danse | 43 | 6:30+ | Danse 2:49 | 12 | 19 | 35 | 78 | 81 | 103 | 390 | 2 / 2 |
| Danse | 89 | 6:30+ | Danse 3:55 | 12 | 14 | 15 | 29 | 66 | 82 | 276 | 2 / 2 |
| Bell Foundry | 43 | 6:30+ | Bell Foundry 2:32 | 13 | 25 | 51 | 73 | 53 | 80 | 350 | 2 / 2 |
| Bell Foundry | 89 | 6:30+ | Bell Foundry 2:31 | 21 | 28 | 52 | 77 | 48 | 80 | 373 | 2 / 2 |
| Ossuary Clock | 43 | 6:30+ | Ossuary Clock 3:30 | 7 | 12 | 26 | 31 | 46 | 54 | 192 | 2 / 2 |
| Ossuary Clock | 89 | 6:30+ | Ossuary Clock 3:06 | 13 | 15 | 18 | 39 | 60 | 90 | 269 | 2 / 2 |
| Scattered | 43 | 6:30+ | — | 6 | 15 | 12 | 18 | 21 | 23 | 107 | 1 / 1 |
| Scattered | 89 | 6:30+ | — | 4 | 14 | 14 | 22 | 13 | 37 | 116 | 1 / 1 |

All ten focused drafts reached the requested Abomination. Their median awakening was **3:18**. The focused runs cleared **49.6 townsfolk per active minute**. Scattered cleared **17.2**.

### Headless cost in the full Round

Godot ran the actual scene at 30 fixed simulated frames per second. Frame times below are wall time per processed frame, excluding picker pauses and startup. Street time measures the longest single update of the new weapons, including synchronous consequences of a hit. It excludes shared town streaming, native Colony updates and deferred rendering work. Each maximum is independent. Colony includes the living Lead Rat.

| Policy | Seed | Peak Colony | Flights / queued | Bites / distance tests per frame | Deepest hit | Worst street ms | Median / worst frame ms | Frames >33 ms |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Rat Wheel | 43 | 120 | 8 / 8 | 6 / 156 | 4 | 2.30 | 5.45 / 42.2 | 1 / 11658 |
| Rat Wheel | 89 | 36 | 5 / 4 | 4 / 140 | 4 | 17.56 | 4.97 / 4596.7 | 9 / 10818 |
| Caffa | 43 | 258 | 14 / 12 | 8 / 198 | 4 | 5.02 | 5.00 / 91.1 | 1 / 11649 |
| Caffa | 89 | 87 | 14 / 11 | 5 / 168 | 4 | 2.87 | 4.60 / 101.2 | 7 / 11649 |
| Danse | 43 | 385 | 10 / 6 | 8 / 434 | 4 | 3.31 | 5.56 / 260.8 | 6 / 11655 |
| Danse | 89 | 379 | 8 / 7 | 7 / 559 | 4 | 3.67 | 4.89 / 32.2 | 0 / 11658 |
| Bell Foundry | 43 | 39 | 3 / 3 | 3 / 140 | 4 | 2.81 | 5.60 / 42.4 | 5 / 11657 |
| Bell Foundry | 89 | 103 | 3 / 3 | 4 / 152 | 4 | 5.16 | 6.40 / 3990.7 | 41 / 11657 |
| Ossuary Clock | 43 | 91 | 0 / 0 | 7 / 506 | 1 | 3.28 | 5.93 / 53.2 | 3 / 11661 |
| Ossuary Clock | 89 | 189 | 0 / 0 | 10 / 583 | 1 | 4.65 | 6.30 / 1776.1 | 14 / 11655 |
| Scattered | 43 | 181 | 1 / 5 | 5 / 180 | 4 | 1.97 | 5.93 / 32.8 | 0 / 11657 |
| Scattered | 89 | 64 | 1 / 3 | 5 / 136 | 4 | 1.99 | 5.15 / 27.6 | 0 / 11658 |

### Starting with the completed build

Each preview grants the eight picks for both recipes at time zero. These paired two-minute runs isolate the form's early power and use the same bot and normal damage. The bot continues to take ordinary offers. Numbers in each minute are kills.

| Abomination | Seed | Survival | M1 | M2 | Total | Peak Colony | Flights / queued | Deepest hit | Worst street ms |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Rat Wheel | 43 | 2:00+ | 77 | 57 | 134 | 44 | 7 / 6 | 4 | 17.99 |
| Rat Wheel | 89 | 2:00+ | 77 | 102 | 179 | 174 | 6 / 5 | 4 | 5.02 |
| Caffa | 43 | 2:00+ | 79 | 83 | 162 | 103 | 12 / 10 | 4 | 17.45 |
| Caffa | 89 | 2:00+ | 88 | 102 | 190 | 88 | 10 / 8 | 4 | 4.47 |
| Danse | 43 | 2:00+ | 78 | 101 | 179 | 232 | 7 / 5 | 4 | 3.67 |
| Danse | 89 | 2:00+ | 97 | 103 | 200 | 310 | 7 / 6 | 4 | 2.91 |
| Bell Foundry | 43 | 2:00+ | 75 | 92 | 167 | 48 | 3 / 3 | 4 | 4.92 |
| Bell Foundry | 89 | 2:00+ | 74 | 79 | 153 | 111 | 3 / 2 | 4 | 2.96 |
| Ossuary Clock | 43 | 2:00+ | 36 | 31 | 67 | 37 | 0 / 0 | 1 | 9.76 |
| Ossuary Clock | 89 | 2:00+ | 36 | 45 | 81 | 142 | 0 / 0 | 1 | 2.29 |

## Full Colony and hunt stress

The stress setup requested **6,001 starting Adults** and granted the Rat Wheel. The production spawn path admitted at most 384 followers and sent the surplus to one giant. The peak displayed Colony was **385** in both runs. Final giant mass was 5,630 headless and 5,626 rendered, including later surplus births. Both runs fought and beat two Exterminators in 35 active seconds. The rendered run used Forward+ on an RTX 3070 at 1920 × 1080 with screenshot readback disabled.

| Same setup, seed 89 | Frames | Average fps | Median ms | P95 ms | P99 ms | Worst ms | Frames over 33 ms | Worst weapon update |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Headless fixed-step | 1,013 | 205.4 | 4.62 | 7.55 | 11.33 | 39.48 | 1 | 4.68 ms |
| Windowed | 3,859 | 113.4 | 7.86 | 14.73 | 22.38 | 157.05 | 18 | 4.80 ms |

The full-Colony run cleared 60 fps on average and at the 95th percentile. It **missed the 33 ms worst-frame target**. In the slowest headless frame, the inherited town update took 34.42 ms and the new weapons took 1.45 ms. In the slowest rendered frame, the town update took 4.54 ms, reinforcement creation took 4.04 ms and the weapons took 0.20 ms. The remainder is outside those timers. A separate rendered Clock frame spent 151.21 of 158.60 ms in the inherited town update. The instrumentation measures wall time and does not establish a single cause for the longer stalls.

The first seed-89 Rat Wheel draft recorded a 4.60 s whole-frame outlier. A fresh replay of that same policy and seed recorded a 163.70 ms maximum and a 6.22 ms median. At that replay's maximum, the weapons made zero hits and took 0.021 ms. The two runs took different streets. Both values belong in the handoff.

## Where the builds are weak

- **The Rat Wheel needs Adults.** On seed 89 its Colony peaked at 36. It fell from 39 kills in minute four to ten in minute six and the Plague Doctor killed the Lead Rat at 6:02. The damage curve makes losing the Colony matter even after awakening.
- **The Ossuary Clock trades clearing speed for a moving formation.** Its original twelfth strike put 16× damage into a single target. The two-minute previews yielded only 59 and 57 kills. Midnight now sweeps all twelve hours. The same two seeds yielded 67 and 81 kills, with seven and nine complete dial activations. It still trails the other four forms on sparse streets. An hour can strike empty pavement after the player moves on.
- **The Bell Foundry can wind up on empty ground.** The player can enter the next street at full speed. It awakened at 2:32 and 2:31 in the paired drafts, the earliest of the five. Caffa has the strongest feeds-forward payoff in a crowded street. Its projectiles and the Foundry's bells can still pass behind roofs at the gameplay camera angle.
- **Scattered progression clears more slowly but can survive.** Both observed runs lived to 6:30 and beat their one scheduled hunter. The extra Exterminator is specific to an awakened run. These bot trials establish the measured difference in clearing pressure. Human survival, long-run balance beyond the cutoff and physical controller feel remain open.
- **Frame-time tails remain visible.** The work limits bound the number of bodies, queries and secondary hits. Whole-frame outliers still exceeded 33 ms in the full-Colony stress scene and several walking probes.

## Verification and reproduction

Godot 4.6.3 ran through the repository runner with Dummy audio, isolated APPDATA and LOCALAPPDATA, and the worktree TEMP/TMP slot fallback. Every Endless invocation held both slots. The copied import cache loaded all Perks, scripts and reused GLBs. The new meshes are built in memory at Round load.

- The quick suite reported **2 checks, 0 failures**. The Endless flow reported **30 checks, 0 failures** in both headless and windowed runs. It exercised keyboard, gamepad and mouse choices, rare drops, the two-tier awakening transaction, a subsequent compatible Evolution, a capped and drained queue, and two living residents relaying a real Bite all the way to depth four. It also continued through results, a Bones purchase, save reload and the next Round.
- Each of the five Abominations ran in the rendered Endless scene. In the first render the Rat Wheel became a thin line when seen edge-on and a thrown Skeleton blended into the roof. The revised wheel interlocks two planes of rats. Caffa's tumbling passenger rides a dark bier with an exposed skull. The Foundry's swinging bells have open mouths and projecting clappers. In the Clock, two iron pointers connect the dancers' feet. The Danse image above is an unedited game frame.
- The resource audit found **66 unique Perks, 11 Evolutions, five Cursed Perks and five cross-Archetype Abominations**. Every partner and preloaded path resolved. No import or commit was needed.
- The runner labels runs FAIL on this host's Windows certificate-store diagnostic. Some headless logs also contain the inherited dummy renderer's material-storage diagnostic. The checks and samples above use the engine's completion records. Development runs with script errors or timeouts were discarded.

From the worktree, use the same TEMP setup shown below. This recreates a natural draft and the full-Colony stress scene.

```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 310 -Arguments @('--endless-probe','--bot','--build=caffa','--seed=43','--limit=390')
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 130 -Arguments @('--endless-probe','--bot','--preview-build=rat_wheel','--start-colony=6001','--force-exterminator','--seed=89','--limit=35')
```

The measured samples are in the worktree under the runner's output folders. Read the last `ENDLESS_SAMPLE` in the corresponding `endless/godot.log`. Seed 43 focused drafts use the acceptance folder. Seed 89 and both scattered drafts use the paired-run folder. The revised Clock uses the timing replay for seed 43 and the Midnight folder for seed 89 and both grants. [Paired runs](../../../../../builds/test-runs/extremes-final/) · [Acceptance and grants](../../../../../builds/test-runs/extremes-accept/) · [Rendered and timing replays](../../../../../builds/test-runs/extremes-ink/) · [Midnight replays](../../../../../builds/test-runs/extremes-midnight/)

## Coordinator captures

From PowerShell 7 at the worktree root, run one line at a time. Each opens the real Endless Round in a window, immediately grants both Evolutions through the normal choice transaction, moves the Lead Rat, and ends after 45 active seconds. Each command saves an unedited gameplay frame under the runner's isolated output folder. The runner sets Dummy audio. The local TEMP fallback below was needed in this worktree.

```powershell
$env:TEMP = "$PWD/builds/test-runs/_tmp"
$env:TMP = $env:TEMP
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1600x900 -TimeoutSeconds 160 -Arguments @('--endless-probe','--portrait','--bot','--preview-build=rat_wheel','--seed=43','--limit=45')
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1600x900 -TimeoutSeconds 160 -Arguments @('--endless-probe','--portrait','--bot','--preview-build=caffa','--seed=43','--limit=45')
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1600x900 -TimeoutSeconds 160 -Arguments @('--endless-probe','--portrait','--bot','--preview-build=danse','--seed=43','--limit=45')
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1600x900 -TimeoutSeconds 160 -Arguments @('--endless-probe','--portrait','--bot','--preview-build=foundry','--seed=43','--limit=45')
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1600x900 -TimeoutSeconds 160 -Arguments @('--endless-probe','--portrait','--bot','--preview-build=clock','--seed=43','--limit=45')
```

The saved frame is `endless/street.png` within the run folder. The probe waits for a visible projectile or separated clock hands from four active seconds, with a fallback at twelve seconds. A regular `--build=<id>` run starts with fresh progression and chooses from real offers.
