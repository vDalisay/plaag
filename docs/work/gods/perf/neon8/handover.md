# Last performance round (`neon8`) — handover

**Date:** 18 December 2026
**Engineer:** Opus, alone (in place of Neon, whose quota was out)
**Worktree:** `C:\Users\Home\Documents\plaag\.claude\worktrees\gods-neon8`, branch gods-neon8, from gods at da26f900
**Status:** done, uncommitted. One step kept (section 2); the 9.8 / 11.6 goal not shown on this host.

## 1. Goal and method

- Late lap 2 p95 / p99 at **9.8 / 11.6 ms or better**, as a 3 + 3 median against gods in the same hour. Street lap 2 no worse. `thread_model = 1`.
- Every run must match: late lap 1 `1756053479` / 1998, lap 2 `4131856030` / 2320; street lap 1 `1584323344` / 1432, lap 2 `2947112335` / 1669.
- Measuring: `laps_ab8.ps1`, which packs gods (A, the reference, untouched) and this tree (B), then alternates A and B on `laps_late_fixed` and `laps_street_fixed`. Host load drifts, so A and B are compared round by round, not against an old baseline.
- After every native change: both DLLs rebuilt, `quick` and `endless` pass with no SCRIPT ERROR or engine ERROR before any lap.

## 2. Steps and results

**The host during this round.** Two Opus drawing lanes (gods-art-bell, gods-art-plate) ran
rendered and headless Godot jobs between my runs, under the shared lock. The machine was also
streaming its screen over a remote desktop the whole time: with nothing of mine running,
`dwm` held 16 % and `remoting_desktop` 11.6 % of the GPU's 3D engine. Every lap was about
30 % slower than the 10.1 ms of the reference hour in neon7, A and B alike, and runs swung by
1–2 ms from one to the next. The goal's absolute 9.8 / 11.6 cannot be read off this hour; the
comparison is A against B in the same rounds, and the per-component counters, which are much
steadier than the frame totals.

### Step 1 — the crush in native, and a cheaper retire flush (sections 3, 7)

Built: `native/build.ps1 -Target both`. Before measuring: `quick` 138/0, `endless` 359/0, no
SCRIPT ERROR or engine ERROR; `town` 29/0 and `beasts` 19/0 (the Trebuchet and the Egg).

**Run 1** (`laps_ab8.ps1 -Rounds 3`, A first in every round), lap 2, p95 / p99 ms:

| Round | late A | late B | street A | street B |
|---|---|---|---|---|
| R1 | 13.89 / 17.82 | 14.56 / 19.46 | 10.54 / 13.49 | 10.38 / 11.81 |
| R2 | 13.30 / 15.08 | 14.12 / 16.51 | 9.71 / 11.47 | 12.59 / 14.62 |
| R3 | 15.38 / 19.06 | 14.46 / 16.34 | 13.63 / 16.33 | 11.99 / 14.34 |
| **median** | **13.89 / 17.82** | **14.46 / 16.51** | **10.54 / 13.49** | **11.99 / 14.34** |

Every B signature and draw count matched (section 4). The frame totals say nothing here:
R2 street B jumped 2.9 ms on a lap with no Trebuchet change in its hot path, and B ran second
in every round. The counters of the same runs (late lap 2, R1 and R2) show what the step did:

| per frame | p95 A1 | p95 B1 | p95 A2 | p95 B2 | p99 A2 | p99 B2 |
|---|---|---|---|---|---|---|
| `crowd` (physics) | 1.692 | 1.542 | 1.619 | 1.571 | 2.008 | 1.480 |
| script deaths (`death_calls`) | 0.438 | 0.110 | 0.397 | 0.123 | 1.625 | 0.125 |
| `death_us` | 0.104 | 0.072 | 0.084 | 0.082 | 0.268 | 0.130 |
| `fall_us` + `rest_us` + `payout_us` | 0.039 | 0.006 | 0.040 | 0.008 | 0.168 | 0.007 |
| `callbacks` (all physics script) | 5.191 | 4.907 | 4.825 | 4.963 | 5.683 | 6.140 |
| `process` | 3.459 | 3.970 | 3.477 | 3.784 | 4.371 | 4.585 |
| `draw` | 6.865 | 7.789 | 5.534 | 6.139 | 5.599 | 6.231 |

The crowd's tick is 0.05–0.15 ms cheaper in a p95 frame and 0.5 ms cheaper in a p99 frame
with stones landing; script deaths in those frames fall to the few the native path cannot take
(Elites, Bands with a cordon and no pressure, and so on). The frame totals went the other way
because `process` and `draw`, which the step does not touch, ran higher for B in both rounds.

**Run 2** (`laps_ab8x.ps1 -Rounds 4 -SkipPack`, the same packs, the order turned each round:
A B, B A, A B, B A), lap 2, p95 / p99 ms:

| Round | late A | late B | street A | street B |
|---|---|---|---|---|
| R1 (A first) | 14.51 / 16.80 | 16.18 / 18.90 | 11.74 / 14.01 | 10.79 / 12.84 |
| R2 (B first) | 14.07 / 16.04 | 14.24 / 17.43 | 12.12 / 14.15 | 11.23 / 13.05 |
| R3 (A first) | 17.13 / 20.44 | 13.60 / 15.91 | 10.48 / 12.41 | 10.12 / 11.68 |
| R4 (B first) | 13.27 / 15.10 | 13.17 / 15.21 | 11.28 / 13.28 | 10.20 / 11.87 |
| **median** | **14.29 / 16.42** | **13.92 / 16.67** | **11.51 / 13.65** | **10.50 / 12.36** |

R3's A late lap jumped 3 ms on its own (lap 1 too: 18.36), a host spike.

**All seven rounds, lap 2 medians:**

| | late p95 / p99 | street p95 / p99 |
|---|---|---|
| A (gods) | 14.07 / 16.80 | 11.28 / 13.49 |
| B (step 1) | 14.24 / 16.51 | 10.79 / 12.84 |

**Reading.** All 28 B laps matched every signature and draw count. Late lap 2 is a tie within
this hour's noise (±1–3 ms a run); street lap 2 is not worse (B lower in every round of run 2).
Over the whole late lap 2 the means are the same: `crowd` 0.545 / 0.550 ms a frame, because
the Trebuchet kills only about 24 people a lap. What the step removes is the cost of those
deaths in the frames they fall in: in the late laps' p95 and p99 frames, script deaths go from
0.39 / 0.84 a frame to 0.11 / 0.11, and `fall`, `rest` and the payouts with them. Those frames
then stop being the slowest, and pulse-heavy frames (`pulse_hits` 230 → 273 in the p99 set)
take their place, so the percentiles move less than the stone frames do. As every frame of B
does the same work as A's or less (same signatures, cheaper deaths and retire flushes), B's
percentiles cannot be truly higher; where they read higher, it is `draw`, which the step does
not touch.

**Against the goal.** 9.8 / 11.6 is not shown. This host ran about 30 % slow and too noisy to
see a 0.1–0.3 ms change in a percentile. Step 1 is kept because it is exact and takes the
measured cost out of the stone frames; it is not enough on its own to give late lap 2 the
asked margin. What would be is in section 6: the rest of the frame is the renderer on the main
thread, native hit work (pulse, carry, strikes) and per-resident script, and none of it has a
cheap exact move left.

## 3. Moved or changed functions, with their branch lists

### Step 1a — the Trebuchet's crush in native (`SiegeEngine._crush` → `StreetStrikes.crush`)

Why: the X-ray (section 6) showed every crowd death the Colony did not cause going
through script, and in late lap 2 those were all the Trebuchet's stones
(`dx_walker_*_town`, pikemen, men-at-arms, guards, firewatch, about 24 in lap 2). A
stone frame paid 0.4–0.5 ms a body: `x_siege_step` was 0.79 ms in a p99 frame and
0.20 ms in a p95 frame.

What the script did, and where each branch now goes:

- `_crush` set `arms.blast_at` / `arms.blast_force`, walked `crowd.people.duplicate()` in
  order, took everyone not `AWAY` with `position.distance_squared_to(at) < radius * radius`,
  counted them in `own`, bit each with `infection.bite(4000.0, 0.0, &"town")`, then
  zeroed `blast_force`. The script still sets and zeroes the blast; the walk is
  `StreetStrikes.crush(people, at, radius)` over a snapshot of instance ids taken before
  the first bite, same order, same test (float distance against a double r²); it returns the
  count, which `own` adds. `own` is only read by `town_probe.gd` after the fact.
- `InfectionComponent.bite` branches, in `StreetStrikes.bite_host(..., source = &"town")`:
  - shared meter, `_dead`, infinite ward, Cleanse, `bites_raise_rate`, gain cap, Elite,
    any non-`StreetWalker`: unchanged fallback, now `inf.bite(chunk, bonus, source)` with
    the source passed, so the script takes the whole hit as before.
  - `gained = chunk * gain_multiplier * chunk_multiplier`: same order; the swipe factor is
    taken only while `swiping` (= `BiteComponent.lead_biting`), never during a crush.
  - `_mark_hit(gained, null, source == &"colony")`: `mark(..., colony_hit = false)`, so the
    Damage number is added with `colony_hit = false` (no Surge hit notice), struck time and
    flash as before, `on_struck` for crowd walkers.
  - `_set_value(value + gained, &"town")`: `apply_core(..., source)`: `on_wounded`
    (plate shed), first infection (`try_handle_infected` or `infected`), and at 100 the
    death with `killed_by = &"town"`.
  - `bitten.emit(gained)`: `try_handle_bitten` or the signal, unchanged (its listeners never
    knew the source; `arms.cause` is empty in the crowd's step, so the Lead's combat clock
    resets exactly as the director's `_on_bitten` → `effects._bite` did).
- `_death_events(&"town")` branches, in `StreetDeathQueue.try_handle_death` (which now takes
  `&"colony"` or `&"town"`, nothing else):
  - `colony_kill` (Wyrm's Egg, Rider claim) is skipped for the town, as in script;
    `tests/rites_flow.gd` checks "Trebuchet does not hatch the Egg".
  - Every other gate is unchanged and still falls back to `_death_events`: not crowd- or
    director-watched, held, AWAY, custom death, Elite, no Band, cordon without pressure,
    an area that is not simple (Abbey, Harbour, Pits, Fields), director ended, HUD news,
    stats listeners.
  - `Crowd._fall_now` with a blast: the toss for a town death is multiplied in the
    script's own order (`out * force * h + UP * force * v`, each a Vector3 by a float, left
    to right) with the same two draws on the crowd's dice. The Colony's native toss keeps
    its existing order (see section 7: that older order is not the script's, and is left
    alone so A and B stay the same).
  - Band dead and living, cordon (`on_cordon_person_died`), door, send-off, repay, meal,
    flung or rest, director counts, the 100/1000 toll, motes, Finds roll, Lead fed, Chain,
    StreetArms death branches (complex or Titans), births, Bubo burst, Rites, probe:
    the same code as a Colony death, as the script listeners were the same.
- After each crushed person `flush_all` (retires, motes, counters), so the street, the
  director and the Vigil's bank are settled before the next bite, as each script bite was
  finished before the next.

### Step 1b — `StreetDeathQueue.flush_retires` without reading every person

The X-ray's native timers put one retire flush at about 95 µs: it read all ~436 people
back through Variants to find the few marked `pending_retire`. Only the walkers in
`retire_queue` carry that mark (set in `try_handle_death` with the push, cleared only
here), so each is now found by the engine (`Array.find`, every occurrence) and taken out
with `remove_at`, tickets at the same index when the two arrays are parallel, tickets
written back only if something went. Survivors keep their order, so people, tickets and
the idle pool (appended in queue order, as before) come out the same.

## 4. Raw runs and signatures

Run 1, step 1 (`laps_ab8.ps1 -Rounds 3`). Packs: A `PASS release_pack 6,81s`, B `PASS release_pack 6,15s`.
The `PASS endless` time includes the wait for the lock; B often waited behind a drawing lane's run.

```
R1 A laps_late_fixed lap1 p95=13.90 p99=19.23 draws=1998 sig=1756053479
R1 A laps_late_fixed lap2 p95=13.89 p99=17.82 draws=2320 sig=4131856030
R1 B laps_late_fixed lap1 p95=13.09 p99=17.11 draws=1998 sig=1756053479
R1 B laps_late_fixed lap2 p95=14.56 p99=19.46 draws=2320 sig=4131856030
R1 A laps_street_fixed lap1 p95=9.38 p99=11.63 draws=1432 sig=1584323344
R1 A laps_street_fixed lap2 p95=10.54 p99=13.49 draws=1669 sig=2947112335
R1 B laps_street_fixed lap1 p95=9.37 p99=11.82 draws=1432 sig=1584323344
R1 B laps_street_fixed lap2 p95=10.38 p99=11.81 draws=1669 sig=2947112335
R2 A laps_late_fixed lap1 p95=12.43 p99=14.54 draws=1998 sig=1756053479
R2 A laps_late_fixed lap2 p95=13.30 p99=15.08 draws=2320 sig=4131856030
R2 B laps_late_fixed lap1 p95=12.91 p99=14.85 draws=1998 sig=1756053479
R2 B laps_late_fixed lap2 p95=14.12 p99=16.51 draws=2320 sig=4131856030
R2 A laps_street_fixed lap1 p95=9.88 p99=12.46 draws=1432 sig=1584323344
R2 A laps_street_fixed lap2 p95=9.71 p99=11.47 draws=1669 sig=2947112335
R2 B laps_street_fixed lap1 p95=11.64 p99=15.33 draws=1432 sig=1584323344
R2 B laps_street_fixed lap2 p95=12.59 p99=14.62 draws=1669 sig=2947112335
R3 A laps_late_fixed lap1 p95=13.09 p99=16.06 draws=1998 sig=1756053479
R3 A laps_late_fixed lap2 p95=15.38 p99=19.06 draws=2320 sig=4131856030
R3 B laps_late_fixed lap1 p95=13.47 p99=17.13 draws=1998 sig=1756053479
R3 B laps_late_fixed lap2 p95=14.46 p99=16.34 draws=2320 sig=4131856030
R3 A laps_street_fixed lap1 p95=11.46 p99=14.25 draws=1432 sig=1584323344
R3 A laps_street_fixed lap2 p95=13.63 p99=16.33 draws=1669 sig=2947112335
R3 B laps_street_fixed lap1 p95=11.88 p99=13.88 draws=1432 sig=1584323344
R3 B laps_street_fixed lap2 p95=11.99 p99=14.34 draws=1669 sig=2947112335
```

All 12 B laps: signature and draws equal to the brief's (late 1756053479 / 1998, 4131856030 / 2320;
street 1584323344 / 1432, 2947112335 / 1669).

Run 2, step 1 (`laps_ab8x.ps1 -Rounds 4 -SkipPack`, same packs as run 1):

```
R1 A laps_late_fixed lap1 p95=14.43 p99=17.77 draws=1998 sig=1756053479
R1 A laps_late_fixed lap2 p95=14.51 p99=16.80 draws=2320 sig=4131856030
R1 B laps_late_fixed lap1 p95=13.55 p99=16.05 draws=1998 sig=1756053479
R1 B laps_late_fixed lap2 p95=16.18 p99=18.90 draws=2320 sig=4131856030
R1 A laps_street_fixed lap1 p95=10.21 p99=12.40 draws=1432 sig=1584323344
R1 A laps_street_fixed lap2 p95=11.74 p99=14.01 draws=1669 sig=2947112335
R1 B laps_street_fixed lap1 p95=10.78 p99=13.24 draws=1432 sig=1584323344
R1 B laps_street_fixed lap2 p95=10.79 p99=12.84 draws=1669 sig=2947112335
R2 B laps_late_fixed lap1 p95=12.22 p99=14.25 draws=1998 sig=1756053479
R2 B laps_late_fixed lap2 p95=14.24 p99=17.43 draws=2320 sig=4131856030
R2 A laps_late_fixed lap1 p95=13.77 p99=16.94 draws=1998 sig=1756053479
R2 A laps_late_fixed lap2 p95=14.07 p99=16.04 draws=2320 sig=4131856030
R2 B laps_street_fixed lap1 p95=11.41 p99=13.81 draws=1432 sig=1584323344
R2 B laps_street_fixed lap2 p95=11.23 p99=13.05 draws=1669 sig=2947112335
R2 A laps_street_fixed lap1 p95=11.47 p99=13.74 draws=1432 sig=1584323344
R2 A laps_street_fixed lap2 p95=12.12 p99=14.15 draws=1669 sig=2947112335
R3 A laps_late_fixed lap1 p95=18.36 p99=21.94 draws=1998 sig=1756053479
R3 A laps_late_fixed lap2 p95=17.13 p99=20.44 draws=2320 sig=4131856030
R3 B laps_late_fixed lap1 p95=12.69 p99=15.08 draws=1998 sig=1756053479
R3 B laps_late_fixed lap2 p95=13.60 p99=15.91 draws=2320 sig=4131856030
R3 A laps_street_fixed lap1 p95=9.38 p99=11.39 draws=1432 sig=1584323344
R3 A laps_street_fixed lap2 p95=10.48 p99=12.41 draws=1669 sig=2947112335
R3 B laps_street_fixed lap1 p95=9.47 p99=11.57 draws=1432 sig=1584323344
R3 B laps_street_fixed lap2 p95=10.12 p99=11.68 draws=1669 sig=2947112335
R4 B laps_late_fixed lap1 p95=11.99 p99=13.98 draws=1998 sig=1756053479
R4 B laps_late_fixed lap2 p95=13.17 p99=15.21 draws=2320 sig=4131856030
R4 A laps_late_fixed lap1 p95=12.49 p99=14.96 draws=1998 sig=1756053479
R4 A laps_late_fixed lap2 p95=13.27 p99=15.10 draws=2320 sig=4131856030
R4 B laps_street_fixed lap1 p95=9.65 p99=11.41 draws=1432 sig=1584323344
R4 B laps_street_fixed lap2 p95=10.20 p99=11.87 draws=1669 sig=2947112335
R4 A laps_street_fixed lap1 p95=10.11 p99=12.20 draws=1432 sig=1584323344
R4 A laps_street_fixed lap2 p95=11.28 p99=13.28 draws=1669 sig=2947112335
```

All 16 B laps of run 2 match too: 28 of 28 over the round.

Mean counters over the five late laps of each side in this hour (`n8_cmp.ps1`, lap 2):

| | p95 A | p95 B | p99 A | p99 B | all A | all B |
|---|---|---|---|---|---|---|
| frame | 16.000 | 16.562 | 18.596 | 19.308 | | |
| callbacks | 5.122 | 5.145 | 6.109 | 6.662 | | |
| process | 3.694 | 3.738 | 4.614 | 4.026 | | |
| draw | 6.512 | 7.005 | 7.147 | 7.850 | | |
| crowd | 1.667 | 1.624 | | | 0.545 | 0.550 |
| death_calls | 0.392 | 0.107 | 0.838 | 0.113 | 0.025 | 0.008 |
| pulse_hits (k) | 230.4 | 243.7 | 229.9 | 273.4 | | |
| pulse_us | 0.644 | 0.700 | 0.656 | 0.891 | | |

## 5. Checks on the final tree

The tree of step 1, DLLs built from it, headless, `import` first (`neon8_check.ps1`), then
the two rendered runs (`run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080`, hidden
desktop). No SCRIPT ERROR and no engine ERROR in any `godot.log`.

| Route | Result |
|---|---|
| import | `PASS import 157,35s` |
| quick | `CHECKS_QUICK checks=138 failures=0` |
| endless | `ENDLESS_FLOW checks=359 failed=0` |
| boss_review | `BOSS_REVIEW checks=623 failed=0` |
| church | `ENDLESS_CHURCH checks=6 failed=0` |
| abbey | `ENDLESS_CHURCH checks=6 failed=0` |
| wrath | `RITES_FLOW checks=82 failed=0` |
| beasts | `RITES_FLOW checks=19 failed=0` (includes "Trebuchet does not hatch the Egg") |
| town | `TOWN_FLOW checks=29 failed=0` |
| night | `FIRST_NIGHT_CHECK checks=61 failed=0` |
| pits | `ENDLESS_PITS_HUNT checks=42 failed=0` |
| field | `ENDLESS_FIELD_HUNT checks=47 failed=0` |
| harbour | `ENDLESS_HARBOUR_HUNT checks=38 failed=0` |
| glutton | `ENDLESS_GLUTTON checks=11 failed=0` |
| rendered `--endless-check --seed=43` | `PASS endless 261,39s`, `ENDLESS_FLOW checks=359 failed=0` |
| rendered `--endless-check --boss-review` | `PASS endless 91,64s`, `BOSS_REVIEW checks=631 failed=0` |

Every headless count equals neon7's final run. The rendered boss review counts 631, eight more
than headless.

## 6. Where the frame goes now

Late lap 2, B with step 1, the mean of the p95 frames of run 1's R1 and R2 (ms; this host is
about 30 % slow, so read the shares, not the sums):

- **draw 6.1–7.8.** The renderer, on the main thread (`thread_model = 1`). The largest part,
  and the one the remote desktop inflates most.
- **physics callbacks 4.9–5.0.** `crowd` 1.54–1.57 (the native walk about 0.2; then the Siege's
  step and drawing, `_stand_in_the_way`, volleys, the wide street's residents, flung bodies,
  minds, shields, standards); `sim` 0.93–0.95 (native Colony); `arms` 0.80–0.95, with
  `carry_us` 0.58–0.68 and `strike_us` 0.61–0.79 (native `begin_hits` and strikes);
  `effects` 0.68–0.74 with `pulse_us` 0.65 (native `visit_pulse`); `residents` 0.35–0.36
  (Townsperson and Fear script); `prey` 0.18; `stream` 0.31–0.39.
- **process 3.8–4.0.** Script `_process` 2.7–2.8: in the X-ray StreetArms 0.9 (its 12 Hz
  drawing), Round 0.35, the PoseSteppers 0.27, Vfx 0.21, the wide street 0.085, the rage
  mark 0.083, the HUD 0.075, Scraps 0.069. The message-queue flush 0.72–0.99: mostly
  CanvasItem redraws (HUD, overlay, numbers) and InkStyle's conversions. Deletes and server
  sync 0.26.
- **native Colony step 0.3**, flush 0.16, servers 0.07.

The script deaths that made p99 frames heavy are gone from the stone frames. What is left in
script is per-resident AI (Townsperson), the per-frame UI drawing, and StreetArms' 12 Hz
drawing.

## 7. Kept, dropped and why

**Kept (step 1):**

- `StreetStrikes.crush` and the `town` source through `bite_host` / `mark` / `number` /
  `apply_core` / `try_handle_death` (section 3, step 1a). This is the "town source" and
  `StreetStrikes::crush` of the old step 4, rewritten: the old one deferred retires over the
  whole crush (the script took each body out of the street before the next bite), marked town
  hits as the Colony's, and gated the probe on the source, which the script never did.
- `flush_retires` by lookup (step 1b). Not in the old step 4; found by timing the flush.

**Dropped from the old step 4:**

- The native `StreetArms.on_death` dispatch (Pox sowing, death carts, Danse, Tide, the evolved
  Runner, Hellmouth) and the six script methods it called but nobody wrote. In both laps
  `arms_complex_on_death` is false, so it pays nothing here, and each branch is a place to
  break a perk. Not worth its risk this round.
- Lancet bites counted natively (`_lancet_bite_native`): Lancet is not in either lap.
- Litter and fuse gating in `sync_counters`: tiny, and fuse is a picture flag (rule 7).
- The swipe fast paths in `swipe_targets`: the Swipe runs on the Lead's bite, a few times a
  second; the gain is a few µs, against a path that decides who is hit.
- `TownTargets` cached `is_walker`, `InkMotes` block-max, `ImpactRing::draw` inline projection:
  described in neon7's section 4 but never written (`step4.diff` holds only the death queue
  and strikes). The counters put `overlay_draw` at 0.045 ms and the motes at 0.05 ms a p95
  frame; `pulse_us` is native already.

**Found and left alone:**

- The Colony's own native toss under a blast (`try_handle_death`, `from_colony`) multiplies
  `out * float(blast_force * h)`, where `crowd.gd` `_fall_now` multiplies `out * force * h` in
  float, left to right. The vertical part agrees to the bit (force is a whole number, so the
  double product is exact before its one rounding); the two flat parts can differ in their
  last bit when a Colony death happens under a blast (Bloaters' swell, Bell, Living Tide,
  Press, the Vitus fling). This is older than this round and the lap signatures are measured
  with it, so it is unchanged; the new town branch uses the script's order. Worth fixing in a
  round that can re-baseline the signatures.
- Native hits read the clock once per physics frame (`refresh_tick_cache`); script hits read
  it at the hit. Pinned runs (every check and lap) read `Run._frames_s`, which only moves in
  `Run._process`, so they agree exactly. In play a native hit's struck and flash times can be
  a few ms earlier than a script hit's. For the crush this is moot: 4000 kills every ordinary
  walker at once and `renew()` clears both times on reuse.

**Not tried, and why:** one `_process` for every `PoseStepper` (0.27 ms a p95 frame) would
move each animation's method-track calls to another place in the process order; the Siege
drawn only when it changes would be a cadence change; `wide_street.draw_residents` and
`_stand_in_the_way` in native would take about 0.1 ms each but touch who is drawn and the
Lead's push.

## 8. Files

Changed, all uncommitted:

- `native/src/street_strikes.h`, `native/src/street_strikes.cpp`: `crush` (bound), the source
  through `bite_host` / `mark` / `number` / `apply_core`.
- `native/src/street_death_queue.cpp`: `try_handle_death` takes `&"town"`; `flush_retires` by lookup.
- `scripts/modes/endless/siege_engine.gd`: `_crush` calls `arms.crush`.
- `bin/plaag_native.windows.template_debug.x86_64.dll`, `bin/plaag_native.windows.template_release.x86_64.dll`:
  rebuilt from the tree above by `native/build.ps1 -Target both`.
- `docs/work/gods/perf/neon8/handover.md`: this file.

Untracked and not for the repository: `native/godot-cpp/` (copied from the gods worktree so the
build could link; gitignored).

For Opus to delete:

- `docs/work/gods/perf/neon8/step4/` once this round is reviewed (the old step 4: its crush and
  town source are rebuilt here, the rest dropped, section 7).
- The A side's run folders the lap scripts left in the gods worktree,
  `C:\Users\Home\Documents\plaag\.claude\worktrees\gods\builds\test-runs\20261218-0947*` to
  `20261218-1026*` (15 folders, 0.5 GB). This round may not touch that worktree. This
  worktree's own run folders are already gone.

## Opus review (18 December 2026)

The kept step was reviewed against the code it replaces, and it is kept.

**`StreetStrikes.crush`:**
- **Who is hit.** It snapshots `crowd.people` by instance id, as `duplicate()` did. Every Person is a `StreetWalker` (`crowd_person.gd` extends it). `AWAY` is 0 in its enum.
- **The distance test.** It is the same float32 distance in double against `radius * radius`.
- **What a crushed person gets.** It counts everyone who meets the test, and bites with source `town`.
- **The ordinary path:**
  - mark: `colony_hit` is false, as in `InfectionComponent.bite` (`_mark_hit(..., source == &"colony")`);
  - `_set_value` with the town source;
  - the `bitten` side effects through `try_handle_bitten`. In script `bitten.emit` fires for every source, so this matches.
- **Every other path** calls `bite(chunk, bonus, source)` itself.

**`try_handle_death`:**
- It accepts `town`.
- It skips the Egg count unless the death is the Colony's, as `_death_events` does.
- The town toss multiplies in `_fall_now`'s order.
- The lap signatures, which include about 24 stone deaths a lap, are exact in all 28 B runs.

**`flush_retires`:** `pending_retire` is set in one place only (`street_death_queue.cpp:555`), together with the push to `retire_queue`. So removing the queued walkers where they stand gives the same people, order and tickets as the full compaction.

**Laps:**
- The host was loaded throughout: a remote desktop stream, plus two drawing lanes.
- Late lap 2 ties with gods within the noise. The p99 script deaths drop, as the counters show.
- The 9.8 margin could not be shown on this host. It needs a quiet machine.
