# Handover: Breeds lane (`breeds`)

Opus lane on branch `breeds` (worktree `C:\Users\Home\Documents\plaag-breeds`, cut from `horde` at ccb0edf). It builds step 6 of `docs/plan/contrast-and-pressure.md`, part one (Decision 11): the four **Breeds** and their Perks. The Evolutions are left for the next lane, and this note lists the hooks they need. Not pushed and not merged.

## What is done

- **Native storage** (docs/adr/0009). Every rat in the Colony sim has a Breed: `Rats::breed` (`uint8_t`: PLAIN, BLOATER, BEARER, BRUTE, RUNNER), plus a Runner's dart timer `Rats::dart_t`. The numbers are per Breed (`Params::breed[]`, a `BreedStats` each): run speed, blows taken, drawn size, room in the crowd, dart reach. `full_health(i)` and `scale_of(i)` read them. The DLLs in `bin/` are rebuilt with `native/build.ps1` and committed.
- **Births.** `ColonySim.add_rat(pup, at, breed = -1)` rolls the Breed against cumulative shares. A Run with no Breed held makes no RNG draw, so a plain Run plays out as before. A Pup carries its Breed and takes its Breed's health when it Matures. Overflow births (the giants') are not rolled.
- **Shares** (`breeds.gd shares()`). Each stack takes 15% of births, up to 7. Past a whole, the Breeds share in proportion and no plain rat is born. A Breed at 7 stacks takes every birth.
- **What each does** (`scripts/modes/endless/breeds.gd`; constants, PLAIN first):

  | Breed (Perk, Archetype) | Body | In the street |
  |---|---|---|
  | Bloater (`bloaters`, Carrion) | run 0.92, size 1.12, room 1.2, Bite 0.9 | Bursts when it dies: 24 Infection to everyone within 3 m. Bubo Rupture's `endless_rupture` and the Infection pulse, queued 0.05-0.25 s as every death burst is (ADR 0004), 3 a frame, 48 waiting, 10 drawn a second. |
  | Plague-bearer (`plague_bearers`, Contagion) | Bite 0.85 | Each Bite leaves a cloud of 4 Infection a second for 3 s within 1.8 m. One cloud to a 2.2 m square at once, 28 at most, drawn with Plague Trail's `endless_seep`. |
  | Sewer Brute (`sewer_brutes`, Glutton) | run 0.78, 3x blows (6 hits in Endless against 2), Bite 1.6, size 1.6, room 1.45 | A Bite knocks the person and those at their back down: the Crowd's `fling` from a step toward the Brute, 1.1 m round, thrown 2.2 m, 8 a second. |
  | Runner (`runners`, Frenzy) | run 1.4, Bite 0.5, room 0.9 | Darts (native) at the nearest person within 7 m of it, among up to 48 within 9 m of the Lead Rat (`DART_LEASH`), for 1.6 s, then rests 1.4 s; its Bite drags the person down and 1.3 m toward it (`crowd.knock_down`, REEL), 10 a second. |

- **Perks** (`data/endless/perks/bloaters|plague_bearers|sewer_brutes|runners.tres`): max_stacks 7, not rare, no prerequisite, named for their Breed. Effects `breed_bloater`, `breed_bearer`, `breed_brute`, `breed_runner`. Their emblems (`picker_emblems.gd`) are built from the existing pieces (bubo, rat_head, burst, cloud, rat_run, rat_rear, person, speed); see `films/breeds_leaves.jpg`.
- **Drawing** (`colony_cut.gd`, Opus):
  - Each Breed has its own kind (`BLOATER`, `BEARER`, `BRUTE`, `RUNNER`, then `BREEDS`). That is a silhouette (shape, girth, length, legs, bend of the line of action), plus one cut mark in bone (PATCH role), so it stays bone in the Rage period while the gouges go red:
    - Bloater: round and swollen, with lit bubo crescents on its back. They are placed by gouge family, so no two Bloaters carry the same ones.
    - Plague-bearer: thin and stooped, dragging a black smear of itself, broken in two.
    - Sewer Brute: shoulders over a slung head, with a bone notch in the hump.
    - Runner: long and low, a thin head, with a slash down its back.
  - The sim packs six MultiMesh batches (plain Adults, Pups, one for each Breed). A Breed's cut is baked the first time it is born (`colony.gd dress_breed`), so a Run without Breeds bakes nothing. Headless runs pack Breeds into the plain batch.
- **Flags, probe and checks:**
  - `--breeds=bloater:7,runner:3` holds those stacks from the start, whatever is picked later (the bot's own picks of Breed Perks then change nothing).
  - `ENDLESS_SAMPLE` gains `breed_*` counts and shares, `breed_stacks`, `breed_bursts`/`_burst_hits`, `breed_clouds`/`_cloud_hits`, `breed_knocks`, `breed_drags`, `breed_darts`, `breed_dropped`, `breed_dress_ms`, and `breed_by_minute` (living rats of each Breed, PLAIN first, each minute).
  - `--breeds-film` (`breeds_film.gd`, with `--breeds-look=lineup,alone,mixed,packed,rage,leaves` to limit the parts) films the line-up, each Breed alone against a mob, a mixed swarm, a packed swarm of 1,000 at every camera distance, and the Rage strike and burn.
  - `check_breeds()` in `check_flow.gd` runs before `check_pressure()`. It covers the share maths, the native roll (2,000 pups at 10/30/60%), no Breed before its Perk, the Perks raising the stacks and the births, a Brute's three times the blows, a Bloater's burst reaching someone, a Bearer's cloud, a Brute's knock-down, a Runner's drag, and the Runners' darts. If the street has emptied, it calls six people to market beside the Lead Rat.

## Numbers measured

**Bot runs.** `--endless-probe --bot --build=carrion --limit=630 --breeds=<b>:7` on seeds 43 and 57, against `--breeds=none` (a plain swarm). The kills come from runs with `--spared` (the Lead Rat cannot die, so every run lasts 630 s). Survival comes from runs without it. These are single runs, and the numbers below are after tuning:

| Swarm | Kills 43 / 57 (a minute) | Lead Rat lived 43 / 57 | What it did (43 / 57) |
|---|---|---|---|
| plain | 4,696 / 9,518 (447 / 906) | 109 s / 70 s | |
| Bloaters | 9,794 / 8,918 (933 / 849) | 387 s / 282 s | 2,818 / 2,531 bursts, 44% / 27% reached someone |
| Plague-bearers | 8,394 / 7,311 (799 / 696) | 465 s / 118 s | 425 / 432 clouds, 695 / 774 ticks reached someone |
| Sewer Brutes | 7,613 / 8,722 (725 / 831) | 493 s / 315 s | 1,814 / 1,493 knocked down |
| Runners | 8,948 / 8,841 (852 / 842) | 463 s / 283 s | 4,090 / 6,033 darts, 339 / 853 dragged |

- **Share.** At 7 stacks a Breed takes every birth. At minutes 5 and 10 it was 100% of the living swarm on both seeds, for every Breed. With one stack of each (births 40% plain, then 15% each), the living swarm on seed 43 was:
  - at minute 5: plain 32%, Bloaters 13%, Plague-bearers 16%, Sewer Brutes 18%, Runners 21%;
  - at minute 10: 36%, 14%, 15%, 19%, 17%.
  
  On seed 57 at minute 10 it was 36%, 15%, 14%, 21%, 14%. Brutes outlive their share of births. At minute 5 on seed 57 only 19 rats were alive.
- **Tuning.**
  - The first round put Plague-bearers first in kills on both seeds (10,213 / 12,474), and they lived longest on seed 57 (590 s). Bloaters were last among the Breeds (10,297 / 6,273, one below plain), and the Lead Rat died soonest with them (238 / 315 s).
  - So the clouds went from 5 to 4 Infection a tick, and the burst from 20 within 2.8 m to 24 within 3 m.
  - After tuning, every Breed kills 7,300-9,800 in 10.5 minutes, against plain's 4,700-9,500. Bloaters now come first on both seeds, but only by 1-9%, which is inside one run's noise. On seed 43 their Lead Rat died soonest among the Breeds. If more seeds keep them first, take the burst back to 22.
  - What each Breed buys:
    - Bloaters have the most kills, most of them where rats die among people.
    - Brutes have the fewest kills but hold the swarm. On seed 43 at minute 8 a Brute swarm still had 1,246 rats, while every other swarm had fallen to 8-71.
    - Runners reach people first (thousands of darts) and drag them down, but Bite at half strength, so they kill in the middle of the pack.
- **Survival is noise.** The plain swarm's Lead Rat died at 70-109 s to early blows (an armed jab, an impact), and so did the tuned Plague-bearers' on seed 57 (118 s, where the untuned run had lived 590 s). Read the survival column as "every Breed lives past the first fights more often than plain", nothing finer.
- **Checks:**
  - `--endless-check` seeds 43 and 57: PASS, `ENDLESS_FLOW checks=93 failed=0`. Seed 57 passed twice after the fixes described here.
  - Quick suite: PASS, `CHECKS_QUICK checks=88 failures=0`.
  - `-Check import`: PASS. It made `breeds_film.gd.uid`, which is committed.
  - Seed 57 first failed twice in `check_breeds()`. Once the street had emptied, so the check now calls six to market when nobody stands near. Once a dragged victim was pushed back by the crowd, so the drag is now checked by the throw it sets, not by where the victim ends up.
  - One seed 57 run also failed on the old headless `Parameter "material" is null` error, with every check passing. That error is horde's (see the Archangel and nest2 notes).

**Frame cost** at about 1,100 Adults (`--perf --perf-adults=1100`):

| | Plain median / p95 | Breeds (bloater:2, bearer:2, brute:1, runner:2) median / p95 |
|---|---|---|
| Headless | 5.2 / 9.2 ms | 4.2 / 6.9 ms |
| Rendered 3440x1440, two runs each | 8.4, 5.5 / 12.96, 10.83 ms | 5.8, 8.3 / 12.05, 11.80 ms |

The Breeds cost nothing measurable. Each effect has a budget a second: bursts 3 a frame and 48 waiting, 10 drawn a second; clouds one to a square and 28 at once; 8 knocks and 10 drags a second. In the 10-minute bot runs, frame p95 stayed at 9-14 ms headless, as plain's did (9-10 ms). Baking one Breed's cut takes about 68 ms (272 ms for all four, rendered). It happens once a Run, in the frame its Perk is taken, while the picker holds the page. A rendered run at 3440x1440 with 1,115 Breed Adults (bloater:2, bearer:2, brute:1, runner:2) measured median 3.8 ms, p95 8.3 ms and p99 19.6 ms.

**Films** (`films/`, 3440x1440, JPG 85, lantern look; `--breeds-film`):

- `breeds_01`/`02`/`04`: the line-up, plain then Bloater, Plague-bearer, Sewer Brute and Runner, at 6 m standing, 6 m galloping, and 34 m.
- `05`, `06`, `08`: Bloaters against a mob at 13 m, a burst at 0.1 time scale (the red rupture spikes), and at 6 m.
- `09`, `10`: Plague-bearers, and their clouds over the mob at 7 m.
- `11`-`13`: Sewer Brutes, knocking the mob flat, and at 6 m.
- `14`-`16`: Runners streaming at the mob, dragging, and at 6 m.
- `17`: one stack of each, mixed, at 13 m.
- `19`, `20`, `21`, `23`: a packed swarm of 1,000 (bloater:2, bearer:1, brute:1, runner:2) at 8, 13, 34 and 70 m.
- `24`, `25`: the Rage strike, and the burn at 13 m. The gouges go red and the Breed marks stay bone.
- `breeds_leaves.jpg`: the four Perks' leaves. `breeds_sheet.jpg`: every frame of the run, 27 of them.

Run it with:

    ./tests/run_tests.ps1 -Check endless -Rendered -Resolution 3440x1440 -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-probe','--breeds-film','--seed=43')

## Hooks for the Evolutions lane

Each Breed's Perk, at 7 stacks, awakens an Evolution with a partner from its Archetype (Decision 11):

| Evolution | Breed Perk (base, capped) | Partner Perk | Where it hangs |
|---|---|---|---|
| The Swollen Dead | `bloaters` | `flung` (Rain of Bodies) | `breeds.gd _tick_bursts()`: one burst fires at `pos`. Throw its dead with what `flung` already does, and queue a burst where each lands through `_died(BLOATER, at)` or a new queue entry. The queue and its caps (`BURST_STEP`, `BURST_CAP`) keep a chain on a budget. |
| Black Fog | `plague_bearers` | `miasma` (Miasma) | `breeds.gd _cloud()` and `_clouds`: each cloud is `{pos, left, due}` on a 2.2 m grid. Join them into one fog that follows the swarm by reading `_clouds`/`_cloud_cells`. The hatched fog is to be drawn (Opus). |
| Sewer Kings | `sewer_brutes` | `table` (Royal Table) | Brutes Feeding: the sim's Feeding already walks every rat. Growth per rat needs a per-rat field in native (e.g. `Rats::grown`, used in `scale_of(i)` and `full_health(i)`), because Breed numbers are per Breed today. Knock radius and throw are `KNOCK_RADIUS`/`KNOCK_THROW`. |
| Black Lightning | `runners` | `red_heels` (Red Heels) | `colony.breed_bit` with `breed == RUNNER` counts the Runners' Bites; `colony.sim.darts()` the darts. The native dart (`colony_step.cpp find_dart_marks`/`nearest_mark`) collects marks within `DART_LEASH` of the Lead Rat and sends each ready Runner at the nearest within `DART[RUNNER]`. A bolt from person to person is new behaviour. |

What to know first:

- **Recipes.** `round.gd` maps each Perk id to one recipe (`recipes[perk.id]` and `recipes[perk.partner]`). `miasma` is already the base of Second Breath (`partner = "wisp"`), so naming it as Plague-bearers' partner overwrites `recipes["miasma"]`. That map must hold a list before Black Fog can be a recipe. `flung`, `table` and `red_heels` are nobody's partner yet.
- **Signals.** `Colony.breed_bit(breed, person_id, at, dir)` fires for every street Bite by a Breed's rat, and `Colony.breed_died(breed, at)` for every death of one. The plain rat is never sent. `breeds.gd` connects both in `setup()`.
- **Stacks.** `effects.amount("breed_bloater" | "breed_bearer" | "breed_brute" | "breed_runner")`. `breeds.take_stacks()` re-reads them and sends the shares, unless `--breeds=` forced them. An Evolution can check `breeds.stacks[b] >= breeds.MOST`.
- **Numbers.** These are constants in `breeds.gd`: SPEED, HEALTH, BITE, SIZE, SPACE and DART, sent once with `colony.sim.configure(Breeds.stats())`. An Evolution may send new ones with `configure` at any time, and no rebuild is needed. A per-rat change (one Brute growing) needs native.
- **Native API.** `rat_breed(id)`, `set_rat_breed(id, breed)`, `breed_counts(adults_only)`, `darts()`, and `breed`/`dart` in `rat_info(id)`. Events carry `bite_breed` and `death_breed`.
- **Looks.** `ColonyCut.BREEDS[b]` is each kind's dictionary. A grown or evolved Breed can be a new kind baked by `ColonyCut.bake(kind)`, swapped onto `colony._breed_mmis[b - 1]` as `dress_breed()` does.

## Weak and not done

- **Packed swarm at a distance.** At 13 m each Breed reads by its shape and mark: round Bloaters with bone crescents, long Runners streaked with slashes, big notched Brutes. At 34 m and beyond, a swarm of 1,000 is a black disc flecked with bone. The Runners' streaks and the Brutes' bulk still show, but the Bloater's bubo is below the 2 px rule there, and the Bearer's black smear reads as a shadow.
- **Brutes in a pack overlap.** The sim's spacing is capped by `HASH_CELL` (0.85 m), so `SPACE` 1.45 cannot hold a 1.6x rat apart. Brutes partly cover each other.
- **The Bearer's smear** is a hard-edged black drag. It reads as part of the rat at 6 m and as a shadow at 34 m. A sore or a drip may read better.
- **Runners carry the most bone** of the four, because their slash is long, and in a Runner swarm the bone reads as a grain. Their share of bone is not counted.
- **Dead Breeds** fall in the plain look: `fallen_rats` keeps one mesh, so a dead Brute is drawn as a plain corpse at plain size.
- **Pups** are drawn plain until they Mature (ADR 0009), so a Breed shows a few seconds after its birth.
- **Bot runs are single runs.** The Lead Rat's survival swings from one minute to eight on the same seed, so survival is a weak signal. The kills and shares under `--spared` are firmer.
