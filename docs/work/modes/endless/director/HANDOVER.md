# Handover: the Vigilance director (`director`)

Opus code lane, branch `director`, cut from horde d865e79 (the Nest stats and Finds
lanes already merged). The brief is the Neon director brief, with these later
changes: the Nest's Curse folded in once, Finds, the Hourglass, and no pause
between Runs. Whatever the brief left open is decided under "Decisions".

## What changed, in one paragraph

Vigilance is now a continuous measure that climbs about one a minute. Each whole
step tolls the bell and counts the year up beside it: AD 476 at the start, 1347 at
the tenth toll. The "The town grows wary" toasts are gone. A new node,
`scripts/modes/endless/vigilance_director.gd`, earns credits as Vigilance climbs
and buys from them everything the town sends: Bands (each head is lent), the Feast,
Elites, archer companies, the new **Anointed** Elite and the new **Journeyman**.
The old clocks (the Crowd's minute table, the archers' minute table, the Elite gap
timer) stay behind `--old-clocks`. The director is the default.

## Vigilance and the Year

| What | Where | Value |
|---|---|---|
| Vigilance | `round_director.gd` `vigilance_at()` | `_v_from + (elapsed - _t_from) / 60 * RATE * pace` |
| `RATE` | `round_director.gd` | 1.0 a minute |
| `pace` | set by `vigilance_director.gd` `_pace()` every physics tick | `(1 + Nest.boost("curse")) * 1.15^pilgrimages`; `set_pace()` re-anchors so a change of pace never jumps Vigilance |
| Step | `round_director.gd` `step`, signal `vigilance_step(step, year)` | each whole unit, fired once each in order even if several are passed in one frame |
| Year | `RoundDirector.year_of(k)` | `476 + round(k * 87.1)`: 476, 563, 650, 737, 824, 912, 999, 1086, 1173, 1260, 1347 (k = 10), 1434, 1521 ... |
| Tiers | `VIGILANCE_TIERS`, `vigilance_tier_changed` | kept as they were (Calm, Wary, Alarmed, Hunting); nothing on screen reads them now |
| `--old-clocks` | `round_director.gd` `old_clocks` | Vigilance is `floor(elapsed / 60)` as before; no pace |
| `--vigilance=N` | `round_director.gd` `_v_from` | the Run starts at Vigilance N (steps below N are not tolled); the director starts with a minute's income at N in the purse (and in the chest from 6) |

`town_minutes()` is what every clock that used to read the Run's minutes now reads:
Vigilance under the director, `elapsed / 60` under `--old-clocks`. Those clocks are
the Crowd's `_minute()` (WANT, kinds, Band gain, Feast size), `hostile_cap()`, the
Crowd's `late()`, the Feast timer (in town seconds), Volleys' `minute()`, the
Trebuchets' `late()`/`most()`, the street armour, the Elite helpers' gain, the Elite
Infection renewal and the Rites' Band gain. So Curse and pilgrimages speed all of
them up through one number.

Two readers keep whole steps so that the director's float does not change
what they did per minute: the Spawner's `vigilance()` (its `pick_def` weights, also
used by `round.gd`'s reinforcement) is `floor`ed, and so is the Lead Rat's wound
pressure (`lead_rat.gd`).

### The bell and the year on screen

`hud.gd` `_on_vigilance_step()` rings the existing bell (`_marks.ring()`) and calls
`hud_marks.gd` `show_year(from, to)`. `_draw_year()` counts the year up from the
last toll's year over `YEAR_COUNT` 1.2 s (ease-out), holds `YEAR_HOLD` 2.0 s and
fades over `YEAR_FADE` 1.2 s (and fades in over the first 0.3 s). It is "AD 563" in
the HUD's display font at `YEAR_TYPE` 44 x UNIT (about 29 px at 1080p), ink with a
bone outline, set beside the bell (right of it, a little lower). No box, no plate.

## The director (`scripts/modes/endless/vigilance_director.gd`)

Credits a second = `BASE * (1 + K * V)^P` with **BASE 0.7, K 0.25, P 2.8**:

| V | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 8 | 10 | 12 | 15 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| credits/s | 0.70 | 1.31 | 2.18 | 3.35 | 4.88 | 6.78 | 9.11 | 15.2 | 23.4 | 34.0 | 54.9 |

The curve was tuned in two halves. Up to V4 it stays within 4% of a gentler curve
(BASE 0.7, K 0.4, P 2.0) that already matched horde's first minutes. After that it
climbs steeply, because the late cards (Elites rebought as they fall, archer
companies rebought as they break) otherwise starved the Crowd.

Nothing is earned, spent or sent while the Hourglass holds, while a page is up
(tree paused) or after the Run ends. The purse holds at most `BANK_MOST` 1500.

### Cards

| Card | Price | From V | Limits | How it comes |
|---|---|---|---|---|
| Band | per head: market 1, pilgrims 1, flagellants 1, mob 1.2, ratters 1.2, guards 1.3 (`HEAD`) | as before (the Crowd's kinds read V) | the Crowd's WANT room, CAP 440, hostile cap 130 | lent when sent, paid back when that person dies or walks out; a head that never came costs nothing; a Band the purse cannot pay for yet is asked for again, same kind, half a second later |
| Feast | the same per head, three Bands in one lump | as before, about once a town-minute | waits up to `FEAST_WAIT` 15 s for the money, then sends what it can | `crowd.gd` `_feast()` asks `feast()` |
| Elite | `ELITE` 72 (6 Band cards of 12) | `ELITE_FROM` 1 | living Elites 1, 2 from V7, 3 from V11 (`elite_cap()`); 12 s between Elites (`ELITE_FLOOR`) | rides in with the next Band from its street end (`rides()`); a deck of eight kinds as before (`elite_roster.gd`) |
| Archer company | `COMPANY` 20 x k for the k-th standing | k-th from `COMPANY_FROM` [2.9, 5, 6.5, 7.5, 9] (the old minute table as card gates) | at most 5 standing (`archers.gd` `MOST`); the archers' own respite after a company is gone | `archers.gd` `call_company()` |
| Anointed | `ANOINTED` 432 (36 Band cards), from the chest | `ANOINTED_FROM` 9 | one living; takes an Elite's place (counted as an Elite) | rides in with a Band, like an Elite |
| Journeyman | `JOURNEYMAN` 600, from the chest | `JOURNEYMAN_FROM` 8 | one living, 50 s apart (`JOURNEYMAN_GAP`); not when two hunters are out; not when the real Exterminator is due within 30 s (`JOURNEYMAN_CLEAR`); not with the Archangel | walks in with a Band from its street end |

**The chest.** From V `CHEST_FROM` 6, `CHEST_SHARE` 0.3 of what comes in goes to the
chest (at most `CHEST_MOST` 1200; what it cannot hold goes to the purse). The chest
saves for one target: a Journeyman from V8; from V9 the other of the two from the
one it bought last (a first pick at V9 or later is an Anointed with chance 0.25,
rising to 0.75 at V12, `ANOINTED_SAVE`). It buys its target when it is paid for and
may come. A target that is paid for but kept out for `CHEST_WAIT` 30 s gives way to
the other. The purse pays for everything else.

**Too cheap, skip.** With more than `SKIP` (6 Elites, 432) in the purse, half the
plain Bands asked for are skipped and the money buys up: a card that is due rides
in with the Band, or a mob or guards Band goes instead. When neither can be bought
(no card due, the hostile cap full), the plain Band goes as asked; an earlier
version sent nothing, and the purse then sat at 600 to 800 while the late Crowd
thinned.

**Alone.** A card that is due and paid for, with no Band sent for `ALONE` 6 s,
brings the smallest Band of its own (pilgrims from V2.2, else market) and rides in
with it.

**What it does not buy.** The real Exterminator's timer (`spawner.gd`), the Church's
HOURS, Prey, Rites and the opening hands are untouched.

### The Anointed

`elite_roster.gd` `bring(at, anointed=true)`: an Elite whose fight gets a second kind
from the deck (`elites.gd` `second`), and whose second attack follows the first
(`_recover()` swaps the two kinds after each blow). Its Infection is renewed with a
third of the gain multiplier and a third of the gain cap, so it takes about three
times as long to fill.
`elites/stage.gd` `anoint()` gives it its mark: a glory of black rays about its head
(`elites/anoint.gd`), flared with the enemy's ink at the ends through the warning and
the blow it has from the second kind (the enemies lane replaced the doubled edge;
docs/work/modes/endless/enemies/ENEMIES.md). Its toast reads "The Anointed" and the kind. When it falls it drops
its Elite's Find and Perk as usual, and `finds.gd` `on_anointed_death()` drops a
second Find beside it (source "anointed"): two Trophies' worth of Finds, through the
Finds path.

### The Journeyman

`vigilance_director.gd` `bring_journeyman()`: an Exterminator scene of any kind
(`bosses/roster.gd`), with meta `journeyman`, titled "Journeyman of the <title>".
Its raid resistance is halved (half the Infection to fill), its Ward thresholds are
cleared (no Ward, so no Ordeal phase), and its figure and crown are drawn at
`JOURNEYMAN_SCALE` 0.8. `rites.gd` `dress_journeyman()` gives it an Elite-like Perk
Trophy (`of_boss`, `journeyman`). Beaten: Blight (4 motes), its Trophy lies to be
taken as an Elite's does, one Find (`finds.gd` `on_journeyman_beaten()`, source
"journeyman"), no bounty and no Victory; it is freed a second later. It shares the
two-alive Exterminator cap, but `round.gd` `hunters_out()` does not count it for
the escort or `call_hunter`. A real Exterminator always has priority: when the
Spawner needs the place, `round.gd` `make_room_for_exterminator()` sends the
Journeyman away in a puff of dust (`dismiss_journeyman()`). It obeys the Hourglass
through `bosses/hunt.gd` `held()`, as an Exterminator does.

## What it replaced, and what `--old-clocks` keeps

| Old clock | Under the director | Under `--old-clocks` |
|---|---|---|
| Vigilance: one whole step a minute | a float, one a minute times the pace | as before |
| The tier toasts ("The town grows wary" ...) | gone; the bell tolls and the year shows at every step | gone too (the HUD is the same in both) |
| Crowd: sends whenever WANT has room | the same, if the purse pays | as before |
| Feast: about once a minute, free | the same, paid in one lump | as before |
| Elites: `rites.gd` gap timer (first at 62 s, 45 s to 25 s apart, cap 1 then 2 from 8 min) | bought: 12 s floor, cap 1/2/3 by V | the gap timer |
| Archers: `Archers.wanted(minute)` table | bought, with the table as card gates | the table |
| Clocks reading the Run's minutes (WANT, kinds, hostile cap, Volleys, Trebuchets, street armour, Band gain, Elite Infection) | read Vigilance (`town_minutes()`) | read the Run's minutes |
| Nest Curse | quickens Vigilance | thickens the Crowd and hardens each person (`crowd.curse`) |
| Anointed, Journeyman | bought from the chest | never come |

The real Exterminator's timer, the Church's HOURS, Prey, Rites and the opening
hands are the same in both.

## The probe flags

- `--old-clocks`: the old clocks (and the Nest's Curse on the Crowd, as before).
- `--vigilance=N`: start at Vigilance N.
- `--year-film` (`year_film.gd`): brings Vigilance to just under the next step three
  times and films each toll at 0.35, 1.25, 2.6, 3.8 and 4.7 s (count, count, hold,
  fade, gone), full frame and a crop round the bell. Checks: years 476 to 563 and
  then the next two, the toll, the year drawn and then gone, no Vigilance toast.
  Prints `YEAR_FILM ok=...`; rendered it writes `year_sheet_<W>x<H>.jpg`.
- `--director-film` (`director_film.gd`): holds hands, Rites, the Church and the
  hunts, forces a free Anointed and then a free Journeyman in beside the Lead Rat,
  and checks the Anointed (a different second kind, under 0.4 of
  a plain Elite's Infection gain, two blows of two kinds, two Finds "anointed" and
  "elite" when it falls), the Journeyman (title, no Ward, not counted as a hunter,
  figure at 0.8, a Trophy; beaten: bounty unchanged, one "journeyman" Find, the
  Trophy lies), the make-room rule (a real Exterminator spawned with two out sends
  the Journeyman away) and the Hourglass (the purse does not move while it holds).
  Prints `DIRECTOR_FILM ok=...`; rendered it writes `director_sheet.jpg`.
- `ENDLESS_SAMPLE` gains `vigilance`, `year`, `old_clocks`, `credits_earned`, `spent`
  (credits by card: Bands by kind as lent, "feast", "elite", "anointed",
  "journeyman", "archers"), `anointed` and `journeymen` (spawned, killed, gave way),
  `director` (the whole summary: purse, chest, target, repaid, bought, skipped) and
  `elites`. `town_by_minute` rows are [Crowd mean, hostile mean, heads sent, Elites,
  archer companies, people who left, Vigilance, credits earned, purse, chest, Finds
  laid so far].

Commands (pwsh, from the worktree):

```
./tests/run_tests.ps1
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-check','--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-check','--seed=57')
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-probe','--year-film','--seed=43')
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 3440x1440 -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-probe','--year-film','--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-probe','--director-film','--seed=43')
./tests/run_tests.ps1 -Check endless -Rendered -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-probe','--director-film','--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-probe','--dodge','--seed=43','--limit=900')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-probe','--dodge','--seed=43','--limit=900','--old-clocks')
```

Add `--spared` (the Lead Rat cannot die) and `--church-walk-on` (go on pilgrimage
after the Archangel instead of ending) to measure a whole Run.

## Results (2026-12-05, this branch)

Bot Runs without `--repeatable` are not the same twice, and a Run snowballs through
its Elites and Perks, so one seed says little. Everything below is means over seeds.
Every probe starts from an empty save (Nest at rank 0, Pilgrimage 0).

### Calibration against horde (old clocks), the first minutes

`town_by_minute` means, minute k being the k-th minute of the Run. The director's
15 Runs: seeds 43 to 48 spared to the Archangel, 43 to 45 walking on, 49 to 54 at
330 s. The old clocks' 21 Runs: seeds 43 to 48 twice (480 s and to the Archangel),
43 to 45 walking on, 49 to 54 at 330 s.

| Minute | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|
| Crowd, director | 0.2 | 8.9 | 21.5 | 57.3 | 119.9 | 178.3 |
| Crowd, old clocks | 0.1 | 7.8 | 18.7 | 53.0 | 112.4 | 167.7 |
| ratio | - | 1.14 | 1.15 | 1.08 | 1.07 | 1.06 |
| Hostile, director | 0.2 | 1.4 | 5.3 | 25.1 | 61.5 | 90.7 |
| Hostile, old clocks | 0.1 | 1.5 | 5.3 | 21.2 | 62.4 | 85.2 |
| ratio | - | 0.93 | 1.00 | 1.18 | 0.99 | 1.06 |

All within ±20% from minute 2 (in minute 1 the street is empty either way). Two
6-seed samples of the old clocks alone differed by 10 to 17% in single minutes, so
the pooled means are what to trust. Minutes 7 to 10 of the spared Runs (6 seeds
each): Crowd 0.86, 0.95, 1.13, 1.03 of the old clocks; hostile 0.83, 0.88, 1.00, 1.14.

**Credits keep climbing.** Earned a minute in a Run walking on (seed 43): 59, 103,
165, 245, 347, 475, 627, 810, 1021, 1268, 1549, 1894, 2314, 2542, 3315 (minutes 1 to
15, V 15.6 at the end). From about minute 11 (V11) the purse stands full (1,000 to
1,500) and the caps bind; the too-cheap skip then buys up 68 to 83 times a Run.

### Bots: `--dodge --seed=N --limit=900` (the brief's command)

| Seed | Director | Old clocks |
|---|---|---|
| 43 | died 14.4 s, 4 kills | died 69.0 s, 8 kills |
| 44 | died 487.3 s, 6,451 kills, 18 Elites | died 183.7 s, 69 kills |
| 45 | died 39.1 s, 5 kills | died 585.4 s, 9,976 kills, 14 Elites |
| 46 | died 53.6 s, 15 kills | died 28.7 s, 7 kills |
| 47 | died 546.4 s, 11,693 kills, 20 Elites | died 40.3 s, 8 kills |
| 48 | died 147.5 s, 44 kills | died 22.8 s, 4 kills |
| mean | 215 s, 3,035 kills | 155 s, 1,679 kills |

The plain dodge bot dies in its first minute in most Runs of either kind, before
anything the director changes has acted (nothing is bought before about a minute).
The two director Runs that lasted bought: seed 44, 2,943 credits (270 a minute on
cards: Elites and archers; chest 465 at V8 when it died); seed 47, 3,872 credits
(294 a minute on cards; chest 743 at V9, a Journeyman paid for but not yet let in,
when it died).

### Bots, spared, to the Archangel (`--spared --limit=900`, 6 seeds each)

| | Director | Old clocks |
|---|---|---|
| Run ended (Archangel beaten) | 651 s (V10) | 668 s |
| Kills | 12,534 | 13,745 |
| Elites (the Anointed included) | 26.2 (23 to 29) | 16.3 |
| Archer companies mustered | 55 | 90 |
| Anointed / Journeymen | 5 / 6 over the six Runs (one of each in five, a Journeyman alone in one) | none |
| Finds laid | 70.8 a Run, 6.5 a minute | 68.5 a Run, 6.1 a minute |
| Finds a minute from minute 9 | 12.8 | 13.2 |

Director spending per minute over these Runs: 568 to 590 credits earned, 399 to
433 a minute on cards (Elites 1,584 to 2,088 a Run, archers 1,600 to 2,060, the
Anointed 432 and Journeyman 600 when they came), the rest lent to Bands and paid back.

### Bots, spared and walking on (`--spared --church-walk-on --limit=900`, seeds 43 to 45)

| | Director | Old clocks |
|---|---|---|
| Seconds | 900 (V 15.6) | 900 |
| Kills | 25,384 | 23,613 |
| Elites (the Anointed included) | 46.3 (44 to 48) | 23.3 |
| Archer companies mustered | 130 | 204 |
| Anointed spawned / killed | 4 / 4, 4 / 4, 4 / 2 | none |
| Journeymen spawned / beaten / gave way | 4 / 3 / 1 in each Run | none |
| Finds a minute from minute 9 | 15.0 (15.0, 18.3, 11.7) | 12.1 (11.8, 12.7, 11.7) |
| Finds laid by source (seed 43) | death 76, street 38, Elite 31, Exterminator 8, Anointed 4, Journeyman 3 | death 50, street 25, Exterminator 8, Elite 9 |

Spending: about 1,100 credits earned a minute and 706 to 863 on cards (Elites about
3,000 a Run, archers 3,360 to 5,940, Anointed 1,728, Journeymen 2,400).

**Finds, late.** With Elites twice as common late, the director lays about 15 Finds
a minute from minute 9 when the Run goes on, against 12 for the old clocks; in the
first stretch to the Archangel the two are the same (12.8 and 13.2). Deaths, not
Elites, lay most of them. The drop rule is the user's and was not changed.

### Checks and films

- `--endless-check`: seed 43 `ENDLESS_FLOW checks=45 failed=0`; seed 57 the same.
- Quick suite: `CHECKS_QUICK checks=18 failures=0`.
- `--year-film`, rendered at 1920x1080 and 3440x1440: `YEAR_FILM ok=true` at both
  (tolls 1 to 3 read AD 563, 650, 737; each gone after 4.8 s; no Vigilance toast). I
  looked at the frames: the year counts up beside the bell (AD 524 on its way to
  563 at 0.35 s), holds, fades by 3.8 s and is gone at 4.7 s, plain type with no box,
  the same at both sizes.
- `--director-film`, headless and rendered: `DIRECTOR_FILM ok=true`, all 17 checks.
  I looked at the frames: "The Anointed Sexton" toast, its edge drawn twice as wide,
  its two blows (Sexton, Midwife), its body with two Finds beside it; the Journeyman
  of the Rat-catcher at 0.8 with his hound and his Trophy board, the boss gauge
  showing his head, beaten with his Trophy lying.

## Decisions

- **Bands are lent, not sold.** A head is charged as its Band is sent and paid back
  when that person dies or walks out (or never came). So the Crowd standing is what
  the purse is owed, killing fast does not drain the town, and a failed spawn costs
  nothing. Selling heads outright would have made a good player starve the town of
  people (and of Bones and Blight).
- **The Crowd still decides when, the purse decides whether.** The WANT table, the
  Band sizes, kinds, shapes and spacing are untouched; they read Vigilance instead of
  the Run's minutes. The purse only refuses (the Band waits half a second) or
  shrinks a Band to what it can pay for. A refused Band is asked for again with the
  same kind (`crowd.gd` `_unpaid`): in calibration, re-rolling the kind after a
  refusal passed over the dearer hostile kinds and left the first minutes 20 to 40%
  short of hostiles.
- **A chest for the big cards.** With one purse the Bands always spent it first and
  the Anointed (432) and the Journeyman (600) were never paid for in calibration
  (purse at most a few hundred). From V6 a share goes to a chest that saves for one
  of the two. It alternates between them, because a strong Run brings the
  Archangel and ends near V10 to 12, which leaves room for only two to four big
  cards. The brief's "Anointed: from V9", "Journeyman: from V8" hold.
- **Archer companies as cards with the old table as gates.** The k-th standing
  company may come from the Vigilance at which the old table wanted k companies, and
  costs 20 x k. A flat or doubling price let the director field five companies from
  V2.9 when it was rich, or nearly none when it was poor; the gates keep the old
  pacing and the purse can only slow it.
- **A Journeyman drops one Find.** He is a lesser Exterminator who leaves an
  Elite's Perk Trophy, so he leaves an Elite's Find too. That keeps the ladder:
  Elite 1, Journeyman 1, Anointed 2, Exterminator 2, and he pays no bounty. The drop
  rule itself is unchanged.
- **"No Ordeal phase"** is read as no Ward (no Ward thresholds, so no Square or plate);
  the walk-in and entrance poses stay, as he walks in with a Band.
- **The Journeyman is not a hunter.** He takes one of the two Exterminator places,
  but `hunters_out()` (the escort and `call_hunter`) does not count him, the real
  Exterminator's timer does not move, and the real one always gets his place.
- **The Curse is folded in once.** Under the director the Crowd's own Curse factor
  is 1 and the Curse only speeds Vigilance (which every clock reads). Under
  `--old-clocks` it stays on the Crowd as before. `nest_acts.gd` reads the pace.
- **Whole steps where a float would change old behaviour.** The Spawner's
  `vigilance()` and the Lead Rat's wound pressure are floored, so their weights
  change once a minute as before; without the floor the first minutes already drifted
  away from horde.
- **The Anointed takes an Elite's place** and counts towards the Elite cap, and only
  one lives at a time.
- **The year reads "AD 476"**, not "476 AD" or Roman numerals: it is the plainest way
  to say a year at a glance, and it needs no new glyphs.
- **Two small fixes outside the director**, found by the film:
  - `round_director.gd` now registers a node added to the tree by its instance id,
    a frame later (`_register_id()`), as it already watched the Lead Rat. A
    Journeyman sent away in the frame he came used to log "Cannot convert argument
    1 from Object to Object".
  - `finds.gd` reads its 45 s grace from a `grace` var (default `GRACE`), so the
    director film can check the Anointed's and the Journeyman's Finds from the
    start.
- **The tier names stay in the code** (`vigilance_tier_changed`) because other code
  listens to the signal; nothing shows them.

## Risks and weak spots

- **The title card's date line** (`hud.gd` `DATE_LINE`, "Year of Our Lord 1347") is
  untouched, while a Run now starts at AD 476 and reaches 1347 at the tenth toll.
  The two can read as a contradiction; one of them wants rewording.
- **The Anointed is drawn as its first kind.** Its second kind's attack plays with
  the first kind's body and poses; only the ground telegraph is the second kind's.
- **The doubled edge breaks the woodcut rule against a double rim.** It is a
  stand-in until the Anointed mark is drawn.
- **A dismissed Journeyman pops out** in a puff of dust, with no walk-off.
- **Variance.** Runs of one seed differ a lot (the bots snowball through Elites and
  Perks), so the calibration is over means of several seeds and still noisy at the
  ±20% scale. Hostile counts in the first two minutes are a handful of heads, where
  a ratio says little.
- **Elites twice as common, archers fewer.** The director buys an Elite whenever a
  place opens (12 s floor) and it is cheap late, so a Run sees about twice the old
  clocks' Elites (and their Perks: the bot snowballs on them); it musters about
  40% fewer archer companies, as each one costs. Both follow from the brief's card
  table; if Elites feel too common, raise `ELITE` or `ELITE_FLOOR` before touching
  the caps.
- **From V11 the purse stands full** (1,000 to 1,500) and the caps bind (CAP 440,
  hostile cap 130, three Elites, five companies, one Anointed, one Journeyman).
  Credits go on climbing, but past that point more income buys nothing more except
  through the too-cheap skip. Raising `BANK_MOST` would only store it.
- **Late cards come late.** A strong Run brings the Archangel early (the Church's
  last hour shortens with the dead) and ends near V10, which leaves room for one
  Journeyman and at most one Anointed. Two to four of each come only when the player
  goes on pilgrimage.
- **Finds.** About 15 a minute late in a Run that goes on (12 with the old clocks),
  mostly from deaths. The drop rule is the user's and was not changed.
- **The Journeyman shows the boss gauge** (his head and Infection at the top), as
  any Exterminator does. That reads as right for a lesser Exterminator, but he does
  share the slot with a real one.
- **The bot numbers predate two small fixes** made for the director film: the
  `round_director.gd` registration by id, and the `finds.gd` `grace` var whose
  default is the old `GRACE`. Neither changes play. The checks and films were rerun
  after them.
- **The plain dodge bot** dies within its first minute in most Runs in both modes,
  so the brief's bot command says little. The spared bots carry the comparison.

## Art needed

All for the Endless woodcut cut (black block, bone cuts, a little red), read at the
13 m view. Read the woodcut-art skill first.

1. **The Anointed mark**, to replace the doubled edge. A sign that the Church has
   blessed this Elite, drawn on the Elite's own figure so it works on all eight
   (Butcher, Leper, Sexton, Midwife, Miller, Knight, Houndmaster, Torchbearer;
   1.55 to 1.80 m): a priest's stole over the shoulders, cut bone white with three
   red crosses, and the chrism cross smeared on the brow. Poses: whatever the
   figure's own poses are (approach, warning, cast, recover, fall), so it is best as
   an overlay layer cut to each pose. As an alternative, one free-standing mark that
   follows the figure: a small bone-white chrism cross with ragged rays, about
   0.5 m, 0.4 m over the head, nodding with the figure at 12 a second.
2. **The Anointed's second attack.** For each Elite kind, one warning pose and one
   cast pose for an attack that is not its own: the oil vessel raised in both hands
   (warning), thrown down (cast). Eight kinds x 2 poses, at the figure's size.
3. **A Journeyman look for each Exterminator kind**, drawn at 0.8 of the master's
   size, as the master's apprentice and not his copy:
   - **Rat-catcher's Journeyman:** a younger catcher with a single small dog on a
     cord, a short pole with one rat hung from it, no hat brim; walk, warning, strike,
     beaten.
   - **Plague Doctor's Journeyman:** a beakless leather half-mask and a short cane, a
     satchel of vials across the chest; walk, warning, cast, beaten.
   - **Executioner's Journeyman:** a hooded assistant carrying the block on one
     shoulder and a short axe; walk, warning, chop, beaten.
   - **Piper's Journeyman:** a boy with a tin whistle and a patched cloak in the
     master's colours; walk, warning, play, beaten.

   Drawn 2026-12-05 on branch `journeymen`. The journeymen work notes
   (JOURNEYMEN.md) have the looks, the frame cost, and the lesser gauge heads still
   to draw.
4. **The year.** Nothing beyond the HUD's own type. If the year should feel cut
   rather than set, the ten digits and "AD" cut in the HUD's display face, about
   29 px high at 1080p (`YEAR_TYPE` 44 x UNIT 2/3), ink with a bone edge.
5. **Sound (not drawing):** a single deep church toll for each step. The bell mark
   rings without a sound now; nothing in the game's audio listens to Vigilance.
