# Handover: Finds (`finds`)

Opus code lane, branch `finds`, from horde 517e419. It takes over a Neon start (an
untracked `finds.gd` and two small edits) that a quota cut off. What was kept and
what was redone is listed under "Decisions".

## What a Find is

A rare object lying in an Endless street or dropped by the dead. Only the Lead Rat
takes one, by walking over it (within 1.15 m of its middle), as it takes a Scrap.
Magnet never pulls a Find: Finds are not motes and not Scraps, and nothing but the
Lead Rat's walk-over check looks at them. GLOSSARY.md has the entry, under Currencies
after Bones.

| Find | Word shown | Weight | Effect | Hook |
|---|---|---|---|---|
| Knell | Knell | 3 (common) | every Blight mote lying in the street flies to the Lead Rat | `blight_motes.gd` `pull_all()` (the only change in that file) |
| Censer | Censer | 1 (rare) | everyone in the picture +45 % Infection; Elites and bosses +10 % | `infection_component.gd` `apply_direct()`, from `finds.gd` `_censer()` |
| Hourglass | Hourglass | 1 (rare) | the town holds still 5 s; the Church 2.5 s | `hourglass.gd` static clock, read where each part of the town steps (below) |
| Rind | Rind | 3 (common) | heals one wound (1 health), two when at one or less | `finds.gd` `apply()` sets `lead.health` |
| Tithe Purse | Tithe | 2 (uncommon) | Bones: 25 + 4 a minute of the Run, rounded | `director.bones`, `stats_changed`, `payout("bones")` for the flying wallet mark |
| Plague Cart | Cart | 2 (uncommon) | 8 Pups at the Lead Rat | `effects.birth()` -> `colony.spawn_pup()` (Follower limit, giants overflow and litter rate all apply) |
| Black Candle | Candle | 2 (uncommon) | Blight taken counts double for 20 s | `round.gd` `add_blight()` multiplies by `finds.blight_mult()` |
| Rat Bell | Bell | 2 (uncommon) | the whole Colony Surges 8 s without the input, 1.5 m further and 1.2x faster | `colony.gd` `ring_bell()` / `bell_left` / `surge_range()` |

Taking one plays the existing `pickup` effect (at 1.6x) over it and the existing
HUD toast with the one word (the toast's skull mark, as for any kind it does not
know). The Knell, Censer and Hourglass also send out the existing `endless_wave`,
the Rind `heal`, the Cart `endless_litter`, the Candle `cleanse_pulse`; the Bell
shows the Lead Rat's own Surge ring for its eight seconds. No new UI.

## Where Finds come from, chances and caps (`finds.gd`)

- **Deaths:** every death paid out (`effects.gd` `_payout`, beside `motes.drop`)
  rolls `death_odds()` = 1/500 x (1 + 0.08 a minute of the Run) x (1 + Luck), never
  above 1.5 %. So 0.2 % at the start, 0.36 % at 10 minutes, 0.52 % at 20, and 30 %
  more than that with Luck at its top rank.
  A death within 6 m of any Find lying drops nothing.
- **Elites:** each one that falls drops one (`rites.gd` `_wear`, where its Blight is
  dropped; not a boss's Trophy).
- **Exterminators:** each one beaten drops two, 2.6 m apart either side of where he
  fell (`round.gd` `_victory`). Church bosses drop none (the brief names only
  Elites and Exterminators).
- **Streets:** each street built for the first time has one chance in 6 of a Find on
  open ground (`chunk_loaded`). The spot comes from the street's own nav field
  (`chunk.region`, baked in `stock()`; the Colony's joined field does not have the
  street yet at that moment), must be clear of walls 1.2 m round on six sides and 6 m
  from another Find. A Square (whose field is replaced and unbaked) gets none.
- **None in the first 45 s:** no death, Elite, Exterminator or street Find before
  then; streets built before 45 s are spent and never roll again.
- **At most 12 lie at once.** A death or street Find past the cap is not laid. An
  Elite's or Exterminator's is: it pushes off the oldest street Find, or the oldest
  of all if no street Find lies.
- **A Find lies until taken or until its street unloads** (`chunk_unloading`, by the
  street it lies in, whatever dropped it).
- **Luck:** `finds.gd` `luck()` is the fraction the Nest shows ("+10% luck" a rank).
  Where `nest_upgrades.gd` has `boost()` (NEST STATS, branch `nest-stats` 1b2a0f7)
  it is `boost("luck")`, found and called by name so this file parses on either
  Nest. On this base, which has no `boost()`, it is 0.10 x the old Nest's `luck`
  (Charms) rank. The film checks the call by name and prints what Luck reads:
  `luck=0.00` by default and `luck=0.30` with `--nest=luck:3,weapons,forms`.

## The Hourglass (`scripts/modes/endless/hourglass.gd`)

One static clock (`left`, `since`), started by the Find, run down by `finds.gd` only
while the tree is unpaused and the Run is live, and cleared when the Run ends, when
`finds.gd` leaves the tree and in its `setup()`, so a reload never starts frozen.
The Colony, the Lead Rat and Prey never read it. Each part of the town reads it
where it steps:

| Who | Where | Held | Not held |
|---|---|---|---|
| Townsfolk (residents, wanderers, reinforcements) | `townsperson.gd` `_physics_process`, after the corpse branch | no walking, door, indoors clock or fear mode; weapon off and its wind-up cancelled, Contact jab cancelled; the rig's AnimationPlayer at speed 0 (put back to 1 on release) | the Infection; corpses |
| Terriers, the Catcher's hounds | `terrier.gd` after the DEAD branch; `hound.gd` heel branch | no move, no mode clock (a lunge waits mid-air) | the dead |
| The Crowd, its Bands, Archers and engines | `crowd.gd` `_physics_process` | `_look`, `_direct`, `_fill`, `_march`, strikes, `volleys.step` (arrows hang), `siege.step`, `minds.tick`, `_stand_in_the_way`; the native step gets delta 0 and a period nobody's turn comes round in, so it only draws; the Crowd's clock (poses) stops | `_step_flung` and the meals' age on real time; a separate draw clock keeps redrawing, so the dying still show |
| Elites | `rites.gd` (`fight.tick`), `elites/stage.gd` (`_clock`) | the fight's timers and marks; the drawings | the fallen and the shed iron (real delta) |
| Exterminators | `bosses/hunt.gd` `held()` | everything, his zone included | a Ward (`raid.active`), its exhaustion, `walk_in`, `entrance`, `death` |
| The Church | `church/schedule.gd` `_held()` | the Reliquary, the Inquisitor, the Bell, for the first 2.5 s | the Archangel always; a Ward or its exhaustion; a Bell tell (WINDING, HANGING) or Inquisitor tell (CASTING, HAUL, OPEN) already begun; the beaten still falling |

DangerZones are passive: their owners set the time left and land the blow, so a held
owner's zone stays on the ground, rats keep steering out of it, and nothing lands.
The Spawner, Wards and their casts, the Infection meters (Ward countdowns included),
the Colony's Bites and the Lead Rat all run on.

## The Rat Bell (`scripts/game/colony.gd`)

`bell_left` counts down in `_update_surge`; while it runs the Colony's `want` is true
whatever the button, the reach is `surge_range()` = `surge_radius` + 1.5 m (an
Exterminator still from `SWARM_ENTER` if that is further) and the sim's
`surge_speed_mult` is x1.2. `lead.surging` is never set, so the Glutton's devouring
call, the Abominations' Surge edges and the Lead Rat's quiet time do not fire. The
Lead Rat's ring (`lead_rat.gd` `_update_surge_ring`) shows during the Bell at the
wider reach.

## Drawing

Each Find is its own woodcut lying in the street (`find_meshes.gd`), drawn by
`finds.gd` `_draw()` from `CutFigures` pools; see **Finds art** below. Until
2026-12-05 they were picker motifs on boards (`rite_sign.gdshader` quads facing the
page). Headless draws nothing.

## Probes and checks

- `--endless-probe --finds-film [--seed=N]` (`finds_film.gd`, registered in
  `probe.gd` like `--blight-film`): spares the Lead Rat from the first frame, calls a
  column of pilgrims in (the Crowd does not come by itself until past the first
  minute), lays each Find beside the Lead Rat, films it before and after it is taken
  and checks what it did; the Hourglass gets an Elite (the Miller) and a third frame
  a second into the freeze, with the checks that no one of the town in sight and no
  one of the Crowd moved, and the Elite's fight clock and phase did not change.
  Prints `FINDS_FILM ok=... summary=...` and exits non-zero on a failed check.
  Rendered, it writes 17 frames and `finds_sheet.jpg` (a 4-wide contact sheet) to
  the run folder; headless, it checks only.
- `ENDLESS_SAMPLE` has `finds`: `dropped`, `taken`, `lying`, `dropped_by_kind`,
  `taken_by_kind`, `by_source`.
- `--spared` (new, `probe.gd`): the Lead Rat cannot die, so a bot Run lasts to
  `--limit`. The plain `--dodge` bot on this base often dies in the first minute or
  two, before Finds begin or soon after, so it says little about how many there are.

Commands (pwsh, from the worktree):

```
./tests/run_tests.ps1
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-check','--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-check','--seed=57')
./tests/run_tests.ps1 -Check endless -Rendered -TimeoutSeconds 300 -LockWaitSeconds 600 -Arguments @('--endless-probe','--finds-film','--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-probe','--dodge','--seed=43','--limit=900')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 1500 -LockWaitSeconds 600 -Arguments @('--endless-probe','--dodge','--spared','--seed=43','--limit=900')
```

### Results (2026-12-05, this branch)

- **`--finds-film --seed=43`**, headless and rendered: `ok=true`, all eight taken.
  The Knell pulled 8 motes. The Censer struck 1 (only one of the town was in the
  picture that early). The Hourglass held 21 of 21 of the Crowd and the 2 townsfolk
  in sight, all moved 0.000 m over the second filmed. The Miller was held in
  `warning` with 0.18 to 0.23 s left, and 3.3 s of the Hourglass was left. The Rind
  went 1 to 3. The Tithe paid 26 Bones. The Cart gave 8 Pups. The Candle doubled
  Blight. The Bell set the Colony Surging, reach 7.5 m (6 + 1.5), with the Lead Rat
  not Surging. I looked at the 17 frames and `finds_sheet.jpg`: each stand-in reads
  at the 13 m view, the toast shows its word, and mid-freeze the Miller's slam
  telegraph waits on the ground.
- **`--endless-check`**: seed 43 `ENDLESS_FLOW checks=41 failed=0`; seed 57 the same.
- **Quick suite** (`./tests/run_tests.ps1`): `CHECKS_QUICK checks=18 failures=0`.
- **Bots, `--dodge --seed=N --limit=900`** (Runs without `--repeatable` are not the
  same twice):

  | Seed | This branch | Base 517e419, same command |
  |---|---|---|
  | 43 | died 21.3 s, 5 kills | died 14.6 s, 2 kills |
  | 44 | died 12.5 s, 5 kills | 309.4 s, 617 kills |
  | 45 | died 90.9 s, 28 kills (a rerun died at 42.1 s) | 513.3 s, 7,596 kills |

  No script errors and no stalls. Before 45 s nothing of this branch acts: no Find
  can lie, the Hourglass and the Bell cannot start, and every new branch in the
  code is off. So deaths before then are the bot's own spread. With
  `--repeatable` added (still not the same twice), this branch lasted 101.5, 230.6
  and 73.2 s on seeds 43 to 45, against 26.1, 147.8 and 215.6 s on the base. In five
  of this branch's six bot Runs the bot took no Find before it died, so for those
  Runs the code did exactly what the base does. In the sixth (44 `--repeatable`) it
  took two Rinds. The base's own seed 45 `--repeatable` Run failed on the
  `material is null` error below, which shows that error comes from the base.
- **Spared bots, `--dodge --spared --seed=N --limit=900`** (Finds over a whole Run;
  each Run ended by itself at about 11 minutes, not by a death):

  | Seed | Seconds | Kills | Finds laid (death / Elite / Exterminator / street) | Taken by the bot |
  |---|---|---|---|---|
  | 43 | 679.5 | 5,550 | 30 (14 / 3 / 4 / 9) | 5: Bell 1, Rind 2, Tithe 2 |
  | 44 | 678.4 | 4,981 | 31 (10 / 6 / 4 / 11) | 9: Candle 1, Censer 2, Hourglass 2, Knell 1, Cart 1, Rind 2 |
  | 45 | 655.9 | 19,068 | 79 (42 / 16 / 6 / 15) | 22: Candle 3, Hourglass 1, Knell 5, Cart 3, Bell 3, Rind 5, Tithe 2 |

  Death Finds came at 1 in 400 to 1 in 500 kills, as the brief asks, with the
  spacing and cap holding back the rest. A Run thick with Elites lays many more
  (16 from Elites on seed 45, about 7 Finds a minute over the Run). The bot takes
  only about a quarter of what is laid, because it never goes after one. Seed
  43's spared Run ended in a FAIL on 15 lines of `ERROR: Parameter "material" is
  null` (`material_get_instance_shader_parameters`, the dummy renderer), around the
  first Exterminator at minutes 3 to 5. The crow lane's handover already lists this
  as a known headless error, and the base fails on it too (above). The sample was
  written, and seeds 44 and 45 were clean.

## Decisions

- **Kept from the Neon start:** `InfectionComponent.apply_direct()` (honours shared
  meters, an active Ward and the Ward thresholds, so the Censer cannot skip a boss's
  phase); `blight_motes.gd` `pull_all()`; the shape of `finds.gd` (kinds and weights,
  the death roll, the cap and eviction, pooled boards, the summary).
- **Redone:** the Neon `finds.gd` set a `forced_surge` on the Lead Rat that does not
  exist and a `town_frozen` root meta nothing read, and nothing called it from
  `round.gd`. The freeze is now the static `hourglass.gd` read by each part of the
  town, the Bell lives in the Colony, everything is wired (`round.gd`, `effects.gd`,
  `rites.gd`), and street spots come from the street's own field instead of the
  Colony's (which does not hold the street yet when it is built).
- The 6 m spacing keeps a death Find from any Find, not only from other death Finds.
- Luck raises the death odds by exactly the "+10% luck" a rank that the Nest shows
  (1 + `boost("luck")`), not by a separate Finds scale; streets, Elites and
  Exterminators are not touched by Luck.
- `--spared` was added to `probe.gd` so a bot Run can be measured to its end.
- Censer: "on screen" is the Crowd's view rectangle (`crowd.in_sight`); Prey are left
  out; a shared meter (the Reliquary's bearers) is struck once and counts as a boss;
  a meter in a Ward is left alone. Elite: a Crowd person whose Band is `elite`. Boss:
  in `exterminator` or `archangel`, has a `raid` (hunts and Church encounters), or
  bears a shared meter.
- A wound is one point of the Lead Rat's health.
- The Hourglass lets the Lead Rat walk through a held rank (`_stand_in_the_way` is
  skipped): a held person neither pushes it nor reels.
- Taking a second Hourglass restarts the five seconds; a second Bell or Candle tops
  its time up to full.
- The words are one each: Knell, Censer, Hourglass, Rind, Tithe, Cart, Candle, Bell.

## Risks and weak spots

- **Possibly too many.** Every Elite drops one, as the brief says, and a Run thick
  with Elites laid 79 Finds in 11 minutes (seed 45, spared). A player who goes after
  them will take far more than the bot's quarter. If they feel cheap, make Elite
  drops a chance or lower the street odds first; the death roll is not the source.
- **The bot never goes for a Find.** It only takes one it happens to walk over, so the
  bot numbers below say how often Finds appear, not how a player uses them.
- **Death Finds late in the Run.** The odds grow 8 % a minute with no ceiling short
  of 1.5 %; at the Crowd's late kill rates (hundreds a minute) the 6 m spacing and
  the cap of 12 are what really hold the count down. Worth watching in a long play.
- **The Hourglass and the Crowd's clock.** The Crowd's `_clock` stops while it holds,
  so anything timed on it (a bitten tint, the time since someone was bitten) lingers
  five seconds longer. Harmless in the films; not tuned.
- **The Rat Bell keeps the Colony out on the hunt.** While it rings the Colony is
  Surging, so the door button Raids instead of Hiding (`colony.door()`,
  `can_hide()`), for up to eight seconds. A player fleeing into a house just after
  taking a Bell cannot.
- **Drawn over roofs only when a house is in the way.** A ray from each Find towards
  the page (one Find a physics step) picks the drawing lifted over the houses; a Find
  at a roof's edge can change lift a frame late as the camera moves. See Finds art.
- **`--endless-check` teleports** the Lead Rat in its flow; past 45 s a street Find
  could be taken by chance. The checks do not look at Blight, Bones or health
  totals that a Find would change, and both seeds passed.
- **Censer reach is the Crowd's view rectangle**, not the exact camera frustum; a
  person at the very edge may or may not be struck.
- **No side-by-side with horde.** The bots were run on this branch only; the brief
  asks only that they do not break.

## Finds art (2026-12-05, branch `finds-art`, Opus)

The boards are gone. Each Find is cut with the Exterminators' knife (`knife.gd`) in
`find_meshes.gd`: black mass inside a bone line (`dark`), bone and linen inside an
ink line (`pale`), flat cuts and red (`marks`). Lying in the street, about a metre,
seen from the 62 degree page. Twenty drawings: `<kind>/lie`, `<kind>/lift` and
`flash/0` to `flash/3`.

### The drawings, and why

| Find | Drawing | Why |
|---|---|---|
| Knell | A passing bell fallen on its lip and shoulder, mouth gaping at the page, its inside inked, a broken bone lip, a forked crack up from the lip, the canons and the rope trailing off along the stones with a frayed end, the clapper rolled out like a tongue. A red spot inside. | The bell's black mouth and lip are the read; the rope and clapper make it fallen, not standing. |
| Censer | Bowl on its foot leaned back, the lid knocked askew, one red piercing; one chain in a heap behind, the other run out to its ring; a black plume up out of the gap and off away from the page, hooked over at its end with a wisp torn off; an ember (black, red, bone heart) at the gap and one fallen. | A plume straight up read as a chess pawn from this camera: drifting along the street gives the smoke length on the page. |
| Hourglass | Turned plates and three posts in black, the glass pale and inked round, the sand black (a heap below, what is left above the neck), the stopped thread and two grains, a crack in the upper glass, the shade hatched down the right, a red cord on the near post. Upright, leaning back. | An all-black glass read as a drum. Pale glass lets the waist show between the posts; the brief's "black block" is relaxed there. |
| Rind | A domed heel of black loaf with three bites (two taking the back edge, one on the side to the page), the crumb pale with pores, incisor scores in pairs round each bite, the cut face pale and holed, light along the turn; beside it a curl of cheese rind lying flat, its wax edge black, one end gnawed. Red specks of mould by the cut. | Three bone slashes across the crust read as stripes on a can; one red blob read as an eye. Bites in the outline and scattered specks do not. |
| Tithe Purse | A hide purse flopped on its side, the neck gathered with a lobed frill lit along its hem, the drawstring undone with two ends out, three finger bones spilt, and the coin propped on them, struck with a red cross. | A red cross stitched on the flank read as an eye on a bird's head. Red moved to the coin. |
| Plague Cart | The handcart tipped on its side: a black bed, one wheel up (lit), one under, a long handle on the stones and one snapped; the load slumped out under a linen sheet with four uneven folds; in the black under the hem five red eyes and four tails. | Six even folds read as teeth; four unlike ones read as cloth. |
| Black Candle | A fat lumpy black stub on an iron pricket (three clawed feet, a dish), wax tears down it and one hanging off the dish, leaning back; the flame three red teeth on a black ground with a bone heart, as tall again as the stub shows. | The flame is what is seen first at 13 m; a small one read as a crest. |
| Rat Bell | A hand bell knocked over on its side, mouth to the left; its handle a rat reared on its hind legs, lying so it shows the page its whole side: long head turned up, round ears (the near one lined), a red eye, forepaws to its chest, hind feet on the yoke, the tail one and a half turns round the yoke and out along the stones. | Upright, the rat was seen from above as a blob. Laid down it is in profile; on the page it is about 0.9 x 0.7 m, not the brief's 0.6 x 0.8. |
| Flash | `flash/0`: bone chips, each with a fatter black back dropped behind it so bone reads on the pale street, round a black splash with red in it; `flash/1`: the chips further out, smaller and turned; `flash/2`: a ring of fifteen uneven ink spikes with a gap; `flash/3`: a few specks. About 1.3, 1.8, 1.5 and 1.7 m across. | Bone alone on a pale street vanished. |

The lift drawing is the lying one raised 0.12 m and tipped 0.14 rad
(`find_meshes.gd` `_lift`). Triangles: 45 (`flash/2`) to 2,388 (Censer); a Find is
1,100 to 2,400. All twenty cut in 42 to 53 ms.

Offline ink count (`pv_finds.py` in the session scratch, 83 px/m, its rim inflated to
4 px so bone counts high): black 40 to 53 %, bone 28 to 50 %, linen up to 23 %
(Hourglass glass, Cart sheet, Rind crumb), red 0.4 to 2.1 %, the Candle about 10 %
(its flame, as fire and mouths may take). In the engine the rim is 2 to 3 px and the
page pass darkens the black, so the Finds look darker than these numbers say.

### How they are drawn (`finds.gd`)

- `setup()`: unless headless, a `CutFigures` node and a `WorkerThreadPool` task cut
  and prepare all twenty (static, mutex-guarded, kept for the next Run). `_fill()`
  commits one drawing a frame into two pools: over the rats (`OVER_RATS` 1.5 m of
  `lift`, shadows on) and over the houses (`OVER_HOUSE` 11 m, no shadow). The flash
  pools use `Layers.OVER_CROWD` (4.2 m) and 11 m, four slots, no shadow. Nothing is
  drawn until all are pooled, since `CutFigures.place()` on a missing pool fails;
  Finds cannot lie before 45 s, so this is never seen. `_exit_tree()` waits for the
  task.
- `_look_out()`: one Find a physics step (a new one first) casts two rays from 0.4 m
  up, 0.45 m either side, 13 m towards the page on mask 1; a hit draws it from the
  over-the-houses pool.
- The nod: the `lift` drawing on the beats where `sin(beat * 0.9) > 0`, on the
  board's own clock (`floor(clock * 6 + phase)`); the pop-in in three steps over a
  quarter second is kept; Reduce motion keeps it lying. Each Find is turned
  `0.35 * sin(phase * 3)` so twelve of a kind do not lie alike.
- Taken: a `Flash` at the Find's place, its drawing `int(age * 12)`, gone after four;
  over the houses if the Find was. Its turn comes from the Find's phase, not the
  drop dice, so drops replay as before. `Vfx.play(&"pickup")` is no longer called for
  Finds (scraps and motes still use it).
- `SPECS` lost its motif column; `picker_emblems.gd` and `rite_sign.gdshader` are no
  longer used here.

Look only: drop odds, effects, `TAKE` reach and timings are untouched, and the
film's effect checks read as before (Knell 8 motes, Censer 1 struck, Hourglass 21/21
held, Rind 1 to 3, Tithe +26, Cart 8 Pups, Candle x2, Bell 7.5 m).

### HUD

The toast showed a skull for every Find. `ui_icons.gd` now has `find_<kind>`, a
small ink silhouette for each (the Hourglass draws the existing `hourglass`), red
only where the Find has it (Censer none, Purse's cross, Cart's eyes, Candle's
flame, Bell's eye). `hud.gd` uses the toast's kind as its icon when `UiIcons` has
it; `finds.gd` calls `toast("find_" + kind, word)`. The results screen shows no
Finds and was not touched. The film's `art_icons` shows the eight at 22 px (the
toast) and 66 px.

### Films (`films2/`)

`before_*` (boards) and `after_*` (drawings), each at 1920x1080 and 3440x1440, from
`--endless-probe --finds-film --seed=43` rendered: `art_<n>_<kind>` (lying on the
left, lifted on the right of the Lead Rat, 13 m), `art_gallery_lying` and
`art_gallery_lifted` (all eight on bare paper), `art_flash_0_lying` and
`art_flash_1` to `4` (the street slowed to a tenth), `art_twelve`, `art_street13`,
and after only `art_icons`. The most telling: `after_1920x1080_art_gallery_lying`,
`after_1920x1080_art_2_hourglass` (lying and lifted), `after_1920x1080_art_flash_2`,
`after_1920x1080_art_street13`.

### Frame cost (median over 3 s, vsync off, RTX 3070)

| | Bare: wall / GPU / primitives | Twelve lying: wall / GPU / primitives |
|---|---|---|
| Before, 1920x1080 | 1.69 ms / 1.020 ms / 176,442 | 1.60 ms / 1.022 ms / 179,851 |
| After, 1920x1080 | 1.75 ms / 1.031 ms / 188,612 | 1.77 ms / 1.081 ms / 357,793 |
| Before, 3440x1440 | 2.74 ms / 2.089 ms / 248,570 | 2.93 ms / 2.385 ms / 262,207 |
| After, 3440x1440 | 2.62 ms / 2.080 ms / 229,235 | 2.71 ms / 2.151 ms / 409,211 |

Twelve Finds add about 0.05 ms of GPU at 1080 (four after runs: 0.044 to 0.063) and
about 170,000 primitives (each Find about 1,500 triangles, drawn in the depth pass,
the colour and rim passes and the shadow cascades). The boards cost more GPU at
1440 (0.30 ms against 0.07). Wall time moved by -0.04 to +0.33 ms between runs of the
same build, which is noise.

### Checks (final build)

- `--finds-film --seed=43`: headless `ok=true drawings_20_tris_45-2388_cut_44ms`;
  rendered at 1920x1080 and 3440x1440 `ok=true`, `gallery_lying_8`,
  `gallery_lifted_8`, `flash_find_taken`, `twelve_lie_12`.
- `--endless-check` headless seeds 43 and 57, and rendered seed 43:
  `ENDLESS_FLOW checks=45 failed=0` each.
- Quick suite: `CHECKS_QUICK checks=18 failures=0`.

### Decisions

- Lift levels 1.5 m (over the rats) and 11 m (over a house), as the Elites use, with
  the ray that picks between them; the flash at the VFX crowd layer.
- Rim 0.035 m of bone round the black, half that of ink round the pale: thinner than
  a figure's, these are things a metre long.
- The Rat Bell lies on its side and the Hourglass glass is pale (above).
- The film's gallery stands at the Lead Rat + (-220, 0, 160) with the streets hidden;
  film Finds are tied to no street (`NOWHERE`) so an unloading street cannot take
  them; `Find.held` holds a film Find lying or lifted.
- No `.uid` for `find_meshes.gd` is committed: these runs made none (it is preloaded
  by path); the editor will make one on import.

### Weak spots

- **The Rat Bell's rat** reads at the 13 m view only when looked for: a bell with a
  creature on it, the ears and red eye small.
- **The Rind** is the smallest; it reads as a dark loaf with a pale face, and its
  cheese curl is a thin crescent.
- **Only the 13 m view is filmed.** At 34 to 70 m (32 to 15 px a metre) a Find is 15
  to 30 px; the silhouettes were drawn for that, but no frame shows it.
- **Black under the loved share** in the offline count (40 to 53 % against 60 to 80):
  the pale parts the brief asks for (glass, sheet, crumb, bones) and the bone rim
  take the rest. A second pass could darken the Purse's bones and the Cart's sheet.
- **The flash's first drawing** goes up under the Lead Rat's head, which draws over
  it; the chips show from the second drawing on.
- **Rats over a Find**: in the 13 m street frame rats at the edge of the swarm draw
  over the Cart's handles; the rest of it shows.
- **Primitives**: +170,000 with twelve lying. Cheap on the RTX 3070; slower GPUs are
  not measured. Dropping the shadow, or fewer sides on the tubes, would cut it.
- **HUD marks** are plain silhouettes in `UiIcons` like their neighbours, not Woodcut
  stamps. At 22 px the Censer is a pot with smoke and the Cart comes close to a
  cannon.

## Art needed

None left from the Finds list: all eight, their lifted drawings, the flash and a HUD
mark each were cut on 2026-12-05 (Finds art). Second-pass candidates, if a playtest
asks: the Rat Bell's rat larger or turned more to the page; the Rind larger or with
a paler crumb face; the Censer's and the Cart's HUD marks as Woodcut stamps.