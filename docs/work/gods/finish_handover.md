# Boss pass handover · 16 December 2026

Started clean on gods at fc285e4f. Read 5ffd5415 through fc285e4f, including the temporary sealed rollback 8204477f and the draw12 ledger entries. All changes remain uncommitted. No new drawings, substitutes, performance work, native edits or new GDScript files.

## What changed

Files below are relative to `scripts/modes/endless/`.

- `elites.gd` removes the Bear's temporary half-turn and every undo path. The mouth socket and `elites/stage.gd` use the same facing and basis functions in `elites/play.gd`. The stage reads the existing pose's `turned` flag, including on Anointed poses. It tracks body direction at the usual 12 drawings per second, then accounts for how the mesh was cut. A touch during rest can already have turned the wearer. The back view therefore keeps the original lane through the last bite drawing. The normal 0.62 radian step limit then brings it round. Reduced motion retains the existing immediate turn.
- `church/inquisitor.gd` gives the Colony two rectangular steering zones from the two fixed printed lanes, retired with the mark. Previously even the last ordinary sample only reached 7.6 + 2.07 = 9.67 m down a 17.81 m foot. The great cross also outgrew its 23 m sample. The print, hit shape, damage and times are unchanged.
- `church/inquisitor_sealed.gd` also covers a missed case outside the volley and lattice. When exhausted he used to turn the cross 45° away from the Lead Rat, giving an X on a straight approach. He now turns about the near safe corner, keeping the crossing over his feet and limiting tilt to 11.25°. This can shift the centre by up to about 1.48 m before the normal street and seal placement constraints. Tested in the Pits on open ground.

### Elite yaw audit

The fight writes the true warning, meal and thrust bearings. Its other socket users are the Hound's jaws and fire, Manticore spines and Torchbearer release. They retain the ordinary clamp. The native street walk blends yaw from velocity before handing an Elite to the stage. Its ordinary body transform and thrown corpse path bypass Elites. Street minds' formation and alarm turns and the non-Trophy branch of `rites.post` are separate from Elite pursuit. In `crowd.gd` the death cheer turns toward the Lead Rat before `gloat`, a close jab can retarget the person and the Elite fall returns before ordinary corpse placement. The stage takes the last displayed body facing for the fall. Grabs use the wearer's yaw for the held transform, the Drowned God uses it for a captive, and Street Armour reads it for shedding. None needs an inverse correction. Other Crowd roles' headings belong to their own tasks.

## Rendered takes

Evidence is local in `builds/finish/`. Each name has a runner transcript `.txt` with run ID, duration and exit, and a copied `.log`. The sheets carry frame numbers. Stills use the original view, with crops for inspection. No recording zoom. All launches used the isolated Godot 4.6.3 runner through `pwsh -NoProfile -Command "./tests/run_tests.ps1 ..."` with `-LockWaitSeconds 600 -TimeoutSeconds 600` and separate output roots. Films used `-Check endless -Rendered -FixedFps -Resolution 1280x720` at 30 fps unless specified. The playground base was `--endless-probe --god --rats=0 --playground-no-intro --seed=43`. Use the hunter, moves, view height and starting angle below with `--playground`, `--playground-moves`, `--playground-frame` and `--playground-from`. Frame counts are in the FRAMES_DONE lines. Temporary observers used existing scripts and have been removed.

| Take | Frames and observations |
|---|---|
| before, trace, up, meal | Bear from −90°, rush then walk or eat. Original f112–114 flips in one drawing (`snap.jpg`). First fix at 16 m turned early (`pivot.jpg`). The trace shows true yaw −π during the rush and a new target at f93 with 0.67 s left. |
| return | Bear from −90°, 16 m, rush,eat,walk=2. `bear.jpg` shows crouch f48, charge f60, bite f69, held f111, then f113/116/118/121/123/126 at 2.52/1.90/1.28/0.66/0.04/0 radians. Meal f132–176, approach f177, no reversal. |
| down, left, right, oblique | Bear from 90°, 0°, 180° at 16 m and −60° at 18 m. f48/61/69 show the jaws following the warning into the bite in each direction. `down.jpg`, `left.jpg`, `right.jpg`, `angle.jpg`. The diagonal also holds f111 and turns through f116–125. |
| latin | Inquisitor, 55 m, raise,strike,brand,sentence,great. Raised short head and long staff f38, down f49. Brand f93–145, book and three overlapping crosses f190–242/253/262. Great f281–426 extends beyond the view. See `crosses.jpg`, `great.jpg` and full stills. |
| focus | Pits, seed 43. Temporary driver spawned the real sealed encounter, let it seal, then called its volley, lattice and exhausted turn. `sealed.jpg` shows the pair f232/259 at ±4.73°, gaps f287, lattice f339/357 at 3.04°. Exhausted warnings f441/517/593/669 and burns f459/535/611/687. From 0°, 45°, −22.5° and 90° all four hit his feet and spared the approach 2.7 m out. |
| seal, market | Extra rendered seed flow caught seven stale falls, 12 unique market members and 12 deaths (f5790/5799, `flow.jpg`). See limitations below. Focused Town repeat sent six market folk away and delivered the stale falls before recruiting two Bands. Each ID occurred once in the pool. `market.jpg` shows all 12 positions f34, falls f46 and blood at f56/86. |
| cart | Bell, 55 m, toll,run,knell. `bell.jpg` shows the wind f48, pop f62, return and arcs f70/94, brace and roll f204/241, tracks and rest f274, Knell f386/420. Lit timber and wheels stay distinct. The hoods still merge with the team. |
| piper, shawm | Piper, note,leap,death. At 24 m the mouth rings show f100, flared side f274/315, loose horn f342 and fallen Piper f386 (`shawm.jpg`). Unframed f42/340 show the profile and mouth closer. |
| siege | Town probe, god mode, seed 43, `--town-siege --town-send=trebuchet:1@3 --town-watch=engine --town-burst=10,70,0.5 --limit=46`. Six throws and six landings by 44 s. `siege.jpg` and `stones.jpg` use requested Round seconds. At 15.5/16.5/17 s warning, impact and bedded stone are distinct. See `stone.jpg` and `stone2.jpg` for exposed pit, ledges and thrown setts. |

### Cross contact and fairness

The 81.25% comparison sums lane areas before subtracting the shared centre. After overlap, the ordinary union is about 80.0% of the old one. The long foot increases reach locally. Metres from the crossing in `latin.log` follow.

| Cast | Head | Either side | Foot | Half width | Warning in seconds |
|---|---:|---:|---:|---:|---:|
| Raise | 8.55 | 9.975 | 17.8125 | 1.725 | 1.55 |
| Brand | 6.30 | 7.35 | 13.125 | 1.725 | 1.70 |
| Sentence | 2.70 | 3.375 | 3.78 | 1.50 | 1.70 / 2.00 / 2.30 |
| Great in this view | 59.53 | 71.44 | 119.06 | 2.175 | 2.20 |

Seven crosses including a second Raise × four arms × warning and ignition × six samples = 336 points. Each ARM line reads print transform / active steering rectangle / actual hit predicate. Tested 5 cm inside and outside the tip, then both sides 10 cm back, again ±5 cm across the edge. All read `111 000 111 000 111 000`. This checks the geometry behind the ink, including offscreen tips. The playground Lead Rat was protected. Boss review independently checked actual wounds, a caught follower, a spared follower, no early hit, the successive Sentence contacts and recovery. The raised cross and book distinguish Brand from Sentence. The close beams overlap but each centre waits its turn. No timing change needed.

## Final checks

All thirteen passed, exit 0, after the last gameplay edit and removal of the temporary observers. The first row used `-Check run_checks`. All others used `-Check endless` with `--endless-check --seed=43` and the indicated route. See the corresponding log and transcript under `builds/finish/`.

| Log stem | Route | Result line | Time |
|---|---|---|---:|
| quick | `run_checks` | `CHECKS_QUICK checks=138 failures=0 elapsed_ms=439` | 1.35s |
| seed | `--seed=43` | `ENDLESS_FLOW checks=358 failed=0` | 54.68s |
| boss | `--boss-review` | `BOSS_REVIEW checks=623 failed=0` | 29.55s |
| church | `--church-check` | `ENDLESS_CHURCH checks=6 failed=0` | 14.53s |
| abbey | `--area=abbey --church-check` | `ENDLESS_CHURCH checks=6 failed=0` | 13.42s |
| wrath | `--rites-check --wrath-check` | `RITES_FLOW checks=82 failed=0` | 19.89s |
| beasts | `--rites-check --beasts-check` | `RITES_FLOW checks=19 failed=0` | 14.27s |
| town | `--town-check` | `TOWN_FLOW checks=29 failed=0` | 14.43s |
| night | `--first-night=0 --first-night-check` | `FIRST_NIGHT_CHECK checks=61 failed=0` | 18.93s |
| pits | `--area=pits --pits-hunt-check` | `ENDLESS_PITS_HUNT checks=42 failed=0` | 13.68s |
| field | `--area=countryside --field-hunt-check` | `ENDLESS_FIELD_HUNT checks=47 failed=0` | 13.32s |
| harbour | `--area=harbour --harbour-hunt-check` | `ENDLESS_HARBOUR_HUNT checks=38 failed=0` | 13.68s |
| glutton | `--glutton-check` | `ENDLESS_GLUTTON checks=11 failed=0` | 13.48s |

The review printed `CHURCH brand inq_drive0 -> inq_driven` and `CHURCH sentence inq_read0 -> inq_sentence`.

## Art needed

For Opus. Sizes are world-space estimates at existing scale, except the optional smaller cat target. All new pose names below are requests.

| Subject and poses | Size and neighbours | Player read |
|---|---|---|
| Bell team hoods on `pull0–3`, `pull_brace`, `pull_heave0–1`, `pull_run0–1`, `pull_spent` | About 1.1 m across the base and 1.35 m above the head, by the shaft and rope team | Separate each teal hood and its pull from the next man, especially at the dark edge of the view. Keep the ringer distinct. |
| Black rim and light planes on `bell`, `bell_spent`, `bell_split` and adjoining `cart`, `wheel` | Lip about 5.45 m across, hanging shell about 3.6 m high, beside the ringer on pale paving | Keep the outside edge black and the lit face broad through swing, pop and return. Recheck the smaller view before adding ink. |
| Siege `crater` with `boulder` at impact, rest and settling | Pit diameter 6.2 m, stone about 3 m, against broken paving and flying setts | Make the ledges read as steps down into a black hole. They read grey under the hatch. |
| Bear `fall_up0–3` and `eat_up0–1` | About 6–7 m nose to rump, hump about 4 m high on all fours, beside the Lead Rat and a Crowd corpse | Keep the spine toward the player. A collapse must read differently from a muzzle dropping for a 1.5 s meal. |
| Cerberus `hellfire0–2`, including borrowed Hurl | About 1.7 m across the fireball, longest tongue about 1.7 m behind its centre. Three jaws and 1 m wide lanes | Keep the tail trailing the direction of travel. It must read as fire leaving a mouth without a handle. |
| Optional smaller Mother of Cats pack cat, `sit0–1`, `run0–3`, `sink`, `wiggle0–1`, `coil`, `leap`, `reach`, `pin`, `arch`, `dead` | Current ordinary cat about 1.34 m nose to rump. Try 1.1 m beside the skirts, Followers and larger thrown tom | Keep the pack count, crouch and pounce clear. No scale change made. |

### Bell measurement

`lit` repeated toll,run,knell with the playground's 21 m frame at 1920×1080 (exit 0, 42.97 s). In f274 the lit shell, boards, ringer and wheels stand out. A hand outline around the bell, frame, ringer and wheels, excluding the draft team, gave **38.1%** pale pixels here and **24.5%** in `cart_274.jpg` at 55 m and 1280×720. The same approximate method on draw12's outlined image gave 37.4% against the original 37.1%. See `measure.py` and `measure.txt` for polygons and mean RGB thresholds (128 for these figures). These are estimates including some street through gaps, not material IDs. The close result meets 35–45%. The wider play view falls short. Both resolution and framing changed, so the comparison does not isolate a cause.

## Other runs and limits

- The first unframed Bell and Piper recordings (`bell.txt`, `pipe.txt`) completed their frames but exited 1 on Windows root certificate access. A temporary worktree `override.cfg` pointed Godot at Git's installed CA bundle during subsequent jobs. It was removed. Runner error checks stayed on. The unframed repeats `toll` and `shawm` passed but clipped parts of the figures, hence the framed takes above.
- The additional **rendered** full seed flow (`seal.log`, 151.82 s, exit 1) reported `ENDLESS_FLOW checks=358 failed=13`. Eleven assertions concerned keyboard and pad choices, the Executioner and Trophy, and subsequent picker state. The first failure was the keyboard choice after reroll. A Plague-bearer cloud also recorded zero ticks. These were outside the changed fights and remain unresolved in that rendered route. The thirteenth assertion sampled spills at 0.3 s. Rendered deaths spill on landing, whereas headless deaths spill immediately. The focused repeat measured zero at 0.3 s and twelve at 0.6 s. The full rendered run had twelve distinct people before those falls. Its first volley was interrupted by the chain setup, which is why the separate Pits take let the volley play through.
- No changes to the picker, Breeds, fall timing or acceptance thresholds. No physical input or audio assessment. Temporary captures and isolated run folders were removed after copying evidence. Opus owns the remaining drawings and commit.
