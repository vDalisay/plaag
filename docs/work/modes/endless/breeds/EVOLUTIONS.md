# Handover: the Breeds' Evolutions (`evolutions`)

Opus lane on branch `evolutions` (worktree `C:\Users\Home\Documents\plaag-evo`, cut from `horde` at b8d872c after the Breeds merged). It builds step 6 part two of `docs/plan/contrast-and-pressure.md` (Decision 11): the four Breed Evolutions. Not pushed and not merged.

## What is done

Each Breed's Perk at 7 stacks, with a partner from its Archetype, wakes an Evolution. Each is Perk data (`partner`, `evolution`, `evolved_text`, `evolved_hook` in the Breed's `.tres`) hung on `breeds.gd` through `awaken(hook)`, which `effects.apply()` calls.

| Evolution | Recipe | What it does (`breeds.gd`) |
|---|---|---|
| **The Swollen Dead** | `bloaters` + `flung` | A Bloater's burst strikes for 30 Infection (24 as a Breed) and throws the dead it kills (street_arms' `blast_force` 6, crowd.gd's own fall). For 1.2 s after it, those who die where it struck (the swarm finishing whom it weakened) are thrown too (`thrown_near`), up to 3 bodies a burst in all. Each thrown body bursts where it lands, through the same queue as every burst (3 a frame), where landings have 24 places of their own past its 48. A chain ends after 4 links (`SWELL_LINKS`). A landing is drawn as `swollen_land`, a red rupture flower thrown along the body's flight. |
| **Black Fog** | `plague_bearers` + `miasma` | The Bearers' Bites no longer leave clouds. They feed patches of one fog (24 at most). A Bite within 3.5 m feeds the nearest patch, which widens by 0.3 m up to 5 m. Patches thin by 0.12 a second, drift with the swarm's run, are drawn back when 18 m behind, and join where they overlap. Once a second everyone inside takes 5 Infection (times the weapons' scale), once however many patches they stand in. |
| **Sewer Kings** | `sewer_brutes` + `table` | Brutes Feed on bodies (native, `king_feeds`). Each meal grows one Brute by 0.16 of its size and 0.5 of its blows (`Rats::grown`, up to 6 meals), with its wounds kept. A King's Bite is 0.15 stronger a meal, and its knock reaches 0.45 and throws 0.25 farther a meal. At 6 meals it knocks a band of 4.7 m flat. Corpses go to the sim while Kings are held (`colony.gd kings_feed`). |
| **Black Lightning** | `runners` + `red_heels` | After 7 kills standing (3 at a full run), and at least 2.4 s (0.9 s running), the Runners leap as one bolt: a zigzag of 10 to 24 people, 4.5 to 9 m apart, within 20 to 40 m of the Lead Rat; it turns its zigzag where it can and goes on to anyone in reach where it cannot. Three Runners leap each hop, 0.045 s after the last, 0.2 s in the air (native `leap`), and each Bites on landing for a Runner's Bite (half a plain rat's). Running fires it more often, farther and longer. |

- **Recipes.** `round.gd` keeps a list of recipes for each Perk (`recipes[id]`): its own first, then those it finishes for others. `PerkDef.recipes_in`, `recipe_in` (the one to show or chase: one the next stack would wake, then one whose other half is held) and `recipe_among` read it. Miasma is half of Second Breath and of Black Fog. One stack can wake both, and `grant_perk` wakes every recipe it finishes. Only the map and its readers changed in `round.gd` (`configure_town`, `offer_weight`, `_recipe_slots`, `grant_perk`). Every older Evolution's check still passes.
- **Leaves.** Each Evolution's leaf is its Breed Perk's emblem with the red Evolution banner, as every other Evolution's leaf is (`films/evolutions/evolutions_leaves.jpg`).
- **Native** (`native/src`, DLLs rebuilt and committed):
  - `Rats::grown` with `grown_size(i)`, used in `scale_of`, `full_health` and the crowd's spacing.
  - `king_grows` on a meal.
  - `king_push`: a grown King pushes the rats round it apart, reaching past `HASH_CELL` (0.85 m) into the cells round it, 160 rats a frame. A 2.6x King would otherwise sit inside the pack, as the Brutes did.
  - `leap(id, from, to, time, height)` uses the air arc the thrown rats already have, nose first.
  - `nearest_of_breed`.
  - `grown_counts`, `king_meals`, `leaps`.
  - `rat_info` gains `grown` and `leaping`.
  - Events gain `bite_grown`.
- **Drawing** (Opus, woodcut-art skill read):
  - **Sewer King: a crown of bone horns** (`colony_cut.gd _crown`, role PATCH so it stays bone in Rage, family `T_KING`). There are six horns round the shoulders, rising and curling back; the one on the ridge is snapped short. The shader shows them only when a Brute is drawn past 1.83 of its size (`king_from`), so after two meals. Big Kings in a pack read by their horns.
  - **Plague-bearer: sores in place of the black smear.** Each is a pit with a bone lip and one or two drips running down the flank. They are placed by gouge family, so no two Bearers carry the same ones.
  - **Black Fog** (`breed_fog.gd`, `shaders/vfx_fog.gdshader`): sparse ink hatching, "/" across the page's and lantern's "\". Its edge is torn, and it clears where rats are packed (from 3 to 9 a cell), so the swarm and the pool stay open. It is not a tint and it does not darken the street.
  - **Black Lightning** (`breed_bolt.gd`, `shaders/vfx_bolt.gdshader`): black tapered strokes from person to person. Each is cut back over five drawings, with the Runners at its heads.
  - **Swollen Dead**: thrown bodies fly as the crowd throws them. A landing is a red rupture flower along the line of flight (`vfx_recipes.gd swollen_land`).
- **Flags, probe and checks:**
  - `--evolve=swollen,fog,kings,lightning` holds those Evolutions from the start: each Breed's Perk to 7 and its partner, picked as a hand would. It then forces the Breeds as `--breeds=` does, so the bot's later picks change nothing.
  - `ENDLESS_SAMPLE` gains `evo_awake`, and per Evolution:
    - Swollen Dead: `evo_chains`, `_links`, `_thrown`, `_longest`, `_chain_mean`;
    - Black Fog: `evo_fog_feeds`, `_ticks`, `_people`, `_most`, `_now`;
    - Sewer Kings: `evo_king_meals`, `evo_kings_by_meals`, `evo_king_largest`;
    - Black Lightning: `evo_bolts`, `_bolt_hops`, `_bolt_leaps`, `_bolt_bites`, `_bolt_reach`, `_bolt_hops_mean`, `_bolts_running`, `_run_s`, `_bolts_slow`, `_slow_s`, `evo_leaps_native`.
  - `--evolutions-film` (`evolutions_film.gd`) films them all (below).
  - `check_evolutions()` in `check_flow.gd`, last of the endless flow, checks:
    - each recipe's data;
    - Miasma's two recipes;
    - all four waking when their pairs are held;
    - a Swollen burst throwing and bursting where it lands, within the link cap;
    - the Bites joining into one fog that sickens, with no clouds;
    - a lab-sim Brute Feeding into a King;
    - a grown King's Bite knocking a band flat;
    - a bolt leaping Runners and Biting.

    The people it tries are stood close and warded while an Evolution reaches them. It fails if any of the four found nobody to try.
- **Fixed on the way:** `well.gd _take` typed a person before checking them, so one freed since the weapons' cells were filled raised "previously freed instance" in a check run.

## Numbers measured

**Bot runs.**
- The command is `--endless-probe --bot --build=carrion --limit=630` on seeds 43 and 57, each Evolution (`--evolve=<name>`) against its Breed at 7 with its partner held (`--breeds=<breed>:7 --grant=<partner>`).
- Kills come from runs with `--spared`, so every run lasts 630 s. "First 5 min" is the kills by minute 5, before the bot's own Evolutions (the Murder Dives, the Thousand Young, the Open Well) wake at about 300 s and swamp the rest.
- Lived comes from runs without `--spared`.
- These are single runs. The Swollen Dead and Black Lightning rows are after tuning; the others were not tuned.

| | Kills 43 / 57 | First 5 min 43 / 57 | Lead Rat lived 43 / 57 | What it did (spared, 43 / 57) |
|---|---|---|---|---|
| Bloaters at 7 + Rain of Bodies | 8,879 / 7,063 | 846 / 829 | 145 / 312 s | 3,130 / 2,247 bursts |
| **The Swollen Dead** | 9,905 / 8,273 | 1,821 / 640 | 464 / 303 s | 2,458 / 2,895 bursts; 14 / 35 chains, 47 / 80 thrown bodies burst, longest 4 / 3 links |
| Plague-bearers at 7 + Miasma | 10,615 / 6,326 | 655 / 1,309 | 541 / 316 s | 1,012 / 338 clouds, 1,768 / 761 cloud hits |
| **Black Fog** | 7,238 / 17,015 | 466 / 2,553 | 531 / 423 s | 474 / 425 seconds in which it sickened someone, 5,658 / 1,228 sickenings, up to 12 / 8 patches |
| Sewer Brutes at 7 + Royal Table | 7,160 / 6,999 | 866 / 887 | 532 / 313 s | 1,355 / 961 knocked down |
| **Sewer Kings** | 7,795 / 12,905 | 1,436 / 1,504 | 599 / 373 s | 873 / 109 meals; Kings by meals 0-6: 54/4/1/1/1/0/0 and 158/2/0..., largest 6 / 3 |
| Runners at 7 + Red Heels | 13,733 / 7,666 | 827 / 1,117 | 490 / 313 s | 4,256 / 5,467 darts |
| **Black Lightning** | 9,665 / 9,370 | 1,374 / 1,086 | 502 / 364 s | 261 / 417 bolts (245 / 387 while running), 2,301 / 2,710 bolt Bites, 5.7 / 4.1 hops, reach 12 / 9 m |

- **Read the first five minutes, not the totals.**
  - Seed against seed, the same build varies up to two and a half times in total kills, because the bot wakes different Evolutions of its own after 300 s.
  - By minute 5, each Evolution is ahead of its Breed on the sum of both seeds:
    - the Swollen Dead +47%;
    - Black Fog +54%;
    - Sewer Kings +68%;
    - Black Lightning +27%.
  - Only Sewer Kings is ahead on both seeds in both measures.
  - Black Fog is far behind on seed 43 and far ahead on seed 57, both times.
  - Black Lightning ends behind its Breed's lucky seed 43 run. Its bolt Bites are many and light by design (Runners Bite at half).
  - Survival is noise, as the Breeds note found.
- **Tuning.**
  - The first round's Swollen Dead threw only 47 / 66 bodies in ten minutes. Bursts at 24 Infection rarely kill, so few chains started, and none made a difference (8,537 / 5,893 kills). In big fights the burst queue was also full for long stretches: 1,239 Bloater bursts were dropped on seed 43.
  - So now:
    - every Swollen burst strikes for 30;
    - those who die where it struck in the next 1.2 s are thrown too;
    - landings have 24 places of their own in the queue.
  - Chains still start only 14-39 times in ten minutes. The chain is the weakest Evolution to see in a bot run. Its films (below) are staged.
  - Black Lightning's mean bolt was 3.5-6.7 hops against the 10-24 meant, because it stopped where no one lay the way it turned. It now goes on to anyone in reach, and three Runners leap each hop, not two. Bolt Bites went from 1,370 / 1,476 to 2,301 / 2,710. The first round's kills were 9,903 / 12,302.
  - Not tuned: Black Fog and Sewer Kings. If more seeds keep Kings 50% or more ahead by minute 5, take `KING_BITE` from 0.15 to 0.10 a meal first.

**Frame cost.** Rendered on the hidden desktop at 3440x1440, seed 43, all four Breeds at 7 with 1,100 grown rats (`--perf-adults=1100`), each run twice. Median, 95th and 99th percentile frame times are in ms, from `ENDLESS_SAMPLE`.

| Run | All four Breeds | All four Evolutions (`--evolve=swollen,fog,kings,lightning`) |
|---|---|---|
| Calm: `--perf --limit=30`, 1,130-1,141 rats, no fight | 4.2 / 8.6 / 12.2 and 5.4 / 11.6 / 16.3 | 5.1 / 9.4 / 13.6 and 5.8 / 13.1 / 19.4 |
| Held swarm in the town: `--perf --spared --uncapped --start-at=240 --limit=270`, peak 1,115-1,156 rats | 12.5 / 21.4 / 26.8 and 11.4 / 17.6 / 24.3 | 12.1 / 21.2 / 33.9 and 10.7 / 18.6 / 24.5 |
| Bot fighting: `--bot --build=carrion --spared --uncapped --start-at=240 --limit=330`, peak 1,114, 300-540 left | 7.3 / 14.9 / 19.2 and 7.8 / 15.8 / 20.6 | 6.0 / 11.3 / 14.7 and 7.9 / 14.2 / 22.3 |

- Calm, the Evolutions add 0.5-0.9 ms to the median. That is inside the noise: the two Breeds-only runs differ by 1.1 ms.
- In the town and in a fight they add nothing that can be measured. The crowd's own time (`crowd_mean_us`, about 1.0 ms) is the same with and without them. One 99th-percentile spike (33.9 ms) did not repeat.
- What ran in these: up to 34 fog ticks, 22 King meals and 23 bolts a run. No Swollen chain started in them, so a chain's cost is bounded by the queue rather than measured: at most 3 bursts a frame and 72 waiting, as before.

**Checks** on the last commit: `--endless-check` 108 checks, 0 failed on seeds 43 and 57; the quick suite 88, 0 failed; `-Check import` PASS. Each endless run warns of ObjectDB instances leaked at exit, as the Bell branch's checks do too.

## Films

`films/evolutions/`, 3440x1440, JPG 85, 20 frames, the leaves and a sheet (`evolutions_sheet.jpg`). Every frame was looked at. They come from `--evolutions-film` (`evolutions_film.gd`), which stages each Evolution in the street on seed 43:

```powershell
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 3440x1440 -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-probe','--evolutions-film','--seed=43')
```

It logs `EVOLUTIONS_FILM ok=true` with what each one did (this round: 4 chains, 15 links, 15 thrown, longest 3; 13 fog ticks sickening 186; 28 King meals; 3 bolts, 76 leaps, 63 bolt Bites). The number at the end of a name is the camera's height in metres.

| Frames | What to look at |
|---|---|
| 01-02 `bearer_mark` | The Bearers' sores at 6 m and 34 m. They read at 6 m; at 34 m they are specks. |
| 03-06 `swollen` | 03: a burst throwing its dead (mostly the rupture shows). 04: the landing flowers, red, thrown along each body's line. 05: a chain down the street, its flowers apart. 06: close, at 7 m. |
| 07-09 `fog` | The fog's "/" hatching at 13, 7 and 34 m, its edge torn, the swarm and the pool kept open. |
| 10-13 `kings` | 10: Kings in a pack, horns up, at 13 m. 11: a King's knock. 12: a King at 6 m by the Lead Rat. 13: Kings at 34 m. |
| 14-17 `bolt` | 14-15: a bolt's strokes at 34 m, person to person. 16-17: at 13 m. |
| 18-20 `rage` | The Evolutions in Rage: 18 the strike (all red, horns and sores stay bone), 19-20 the burn at 13 and 34 m. |
| `leaves` | The four leaves: each Breed's emblem under the red Evolution banner. |

## Weak and not done

- **The Swollen Dead is rare in play.** Chains start 14-39 times in ten minutes of bot play, and the Breed's burst queue still fills in the biggest fights (bursts are dropped, not delayed). Its gain is mostly the 30 Infection burst. A next step would be a chain that starts from any burst kill, or a bigger queue, measured for cost.
- **Black Fog is uneven.** It is far behind its Breed on seed 43 and far ahead on 57, both times. Not tuned: more seeds first.
- **Sewer Kings may be ahead.** It is the only Evolution ahead on both seeds in both measures (+68% by minute 5). If more seeds agree, take `KING_BITE` from 0.15 to 0.10 a meal.
- **Black Lightning is not a step up in totals.** It leads by minute 5 (+27%) but ends behind its Breed's lucky seed 43 run. Its Bites are many and light by design.
- **Single runs.** Every number above is one run per seed; seed against seed varies up to two and a half times.
- **Drawing.**
  - The Bearer sores are specks at 34 m (frame 02).
  - The King horns read at 13 m. At 6 m they show grey facets and the Lead Rat's ring outweighs them (12); at 34 m Kings are lumps (13).
  - The King knock frame (11) does not show the knock; it reads as any fight. It needs a mark of its own, such as a cut ring on the ground.
  - The bolt is weak at 13 m, one stroke at the frame's edge (16-17). It reads at 34 m.
  - The Swollen chain does not read as a line down the street (05), and the thrown frame shows the rupture more than the flight (03).
- **Bodies in the street.** While Kings are held, corpses go to the sim (`kings_feed`), so the corpse pools and stripes the game already draws now show where they did not before.
- **The opening hand.** `round.gd deal()` keeps Perks without a partner out of the first hand. The Breeds now have partners, so they can be dealt in it. Untouched: it is that line's own rule, but a playtest should say if Breeds belong there.
- **A flaky check.** "Rage: the Colony's numbers come back" failed twice in about 20 seed 43 check runs on this branch (never in 6 on the base) and passed every run since its message gained the chunk, cooldown and speed pairs. It looks like a race between `street_pace` and the frame's sync; the message now says which.

## Art needed

None from other models: everything here is drawn. For a later Opus round, see "Weak" above.
