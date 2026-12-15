# Gatewarden lane notes: the First Night's boss

The Gatewarden (`scripts/modes/endless/first_night/gatewarden.gd`, drawn in
`scripts/modes/endless/bosses/gatewarden_meshes.gd`) is the first boss a player meets and the one
that teaches the fight: Surge in on his openings, let go before his sweeps, dodge his chops
(`docs/plan/first-night.md`). The owner's word for this pass: a stronger character, as the
Executioner got. He was close to the model already (43 drawings, only the dash a single one), so
the effort went where the before film was weakest: the weight of each blow, the iron as long as
its mark, the delayed chop's feint, the dash and the leap, and his fire.

## The playground

The same take before and after (`docs/work/gods/filmable_handover.md`), on the hidden desktop:

```
pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 900 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--god','--seed=43','--rats=0','--playground-no-intro','--playground-frame','--playground=gatewarden','--playground-moves=chop,delayed,sweep,thrust,lantern,dash,roar,leap,spent,walk=2,bite,death','--frames=1020')"
```

No rats (none biting near him), the square, framed on him. The headless rehearsal is the same
without `-Rendered -FixedFps -Resolution`, `--limit=36` for `--frames`. `--playground-cuts`
(new, `playground_duel.gd`) cuts every drawing and every aimed quarter on the main thread, the
best of three, and prints `PLAYGROUND cut gatewarden key=… ms=… tris=…` and a
`PLAYGROUND cuts gatewarden …` total against the budget (20 ms, 6000 triangles).

## Telegraphs, measured from the code (before)

All his blows wound the Lead Rat a third of its health (`_wound()`; three landed blows kill) and
kill at most two Adults (`MOST`), with `Impact._blow` shaking by distance and stopping time only
when the Lead Rat is wounded.

| Attack | Warning | Mark | Damage | Then |
|---|---|---|---|---|
| chop | 1.05 s | line 6.2 m, half 0.20 rad (`CHOP`) | 1/3, ≤2 Adults | `stuck` 0.6 s |
| delayed (phase 2) | 1.85 s | the chop's | 1/3, ≤2 | `stuck` 0.6 s |
| sweep | 0.95 s | arc 4.9 m, half 1.30 rad (`SWEEP`) | 1/3, ≤2 | `swept` 0.45 s |
| thrust (phase 2) | 0.85 s | line 9.0 m, half 0.13 rad (`THRUST`) | 1/3, ≤2 | `lunged` 0.6 s (2.2 m lunge in its first 0.2 s) |
| lantern → dash (phase 2) | 1.15 s + 0.42 s = 1.57 s | circle r 3.2 at a spot up to 7 m toward the Lead Rat | boom r 2.6, 1/3, ≤3 Adults; ten fires round r 2.6 for 8 s | `smashed` 0.75 s |
| roar (at half Infection) | none (a push) | none | none; knockback 3 m within 6 m | 1.6 s |
| crouch → leap → away | 0.55 s + 0.5 s | none | none | the Watch, or the pounce |
| drop | 1.75 s | circle r 3.0, following the Lead Rat 0.875 s, then held 0.875 s | boom r 3.0, 1/3, ≤2; knockback 3.5 m | `landed` 1.6 s, open |
| spent | — | — | — | 2.5 s, open |

Floors for a new attack at his damage (1/3, ≤2 Adults): **0.85 s** (the thrust); for a ring or a
circle, 1.15 s (the lantern's circle) is the shortest an area of his has had.

After this pass every number above is the same: no warning, mark, damage or recovery changed.

## Pass sheet

What the before film showed (`builds/anim/pass/gatewarden_before.mp4`, sheets
`builds/pv/befores/gatewarden_before_NN_<move>.jpg`), against "A boss's attack"
(`docs/guidance/woodcut-animation.md`).

- **chop**: opened on `guard` (no gather); `lift`/`hold` alternated, no growth; the strike drawing
  `smite` was an in-between (haft level, still coming), the head 3 m out on a 6.2 m mark; no
  overshoot; no print of the fall. *Redraw*: a gather (`cock`, down on his knees, the shoulders
  in), up over his back (`lift`), held growing in three steps (`hold` 1.25, `hold1` 1.4, `hold2`
  1.55 times the iron, the haft drawn out 1.18 → 1.4), shaking on the last; the strike on one
  drawing (`smite`: already in the stones at 5.9 m, the head 1.7 times, the haft 1.75 times, the
  stones thrown up round it, the print of its fall from behind his back over his hat into the
  stones, a squash and a lean down); over it (`bury`); back (`chop`); the heave out (`tug2`,
  `tug`, leaning back on it, the iron still where it bit); `free`.
- **delayed**: drew the chop's silhouette all through, so it read as a slow chop and not a
  feint. *Redraw*: the chop's own drawings until the chop would fall; at 1.0 s he throws himself
  forward as if it fell (`feint`) and it does not; back past where any chop goes (`over0`,
  `over1`: the iron laid out behind his hat like a maul, his back bent after it, 1.6-1.8 times),
  held shaking until it falls at 1.85 s on the chop's own strike. The marks are the chop's (the
  feint is in the drawing only).
- **sweep**: `gather` hid the halberd behind his back. *Redraw*: `wind`, then the iron out low to
  his right at its reach and further each beat (`gather` → `gather2` → `gather3`, 1.25 → 1.48
  times), sinking, shaking; the strike on one drawing (`swept`: past the arc's far end, the
  groove it cut round him from behind his right to past his left, squash, lean); overshoot
  (`swept2`); back; `unwind`.
- **thrust**: `draw` hid the halberd behind him; the spike reached 3 m of a 9 m mark; the 2.2 m
  lunge slides. *Redraw*: `draw` → `coil` → `coil2` → `coil3`, drawn back level at the hip
  further each beat and growing, shaking; `lunge` with the spike 8.5 m out (the haft 2.0 times,
  the iron 1.5 times, the enemy's ink along the spike), squash and lean; `lunge2` over it (both
  over the 0.2 s the lunge carries him); back; `recoil`, `recoil2`.
- **lantern → dash**: `hoist`/`hoist2` held the lantern at his chest, its flame red; the dash
  was one drawing slid 7 m in 0.42 s; at the burn he printed white (the infection flash of the
  bites, glancing or not) and the flare hid the blow. *Redraw*: the lantern held up beside his
  hat and its fire climbing out of the cage in four steps (fire 1.8, 2.3, then up over his hat as he
  coils to run, 2.7, 3.0, shaking); the dash a leap on five drawings (`spring` stretched off his front foot,
  `fly` with the lantern over his hat, `fly2` coming down on it; lifted 0.35-1.55 m by the
  drawing); `smashed` on `smash` (the lantern broken on the stones, its oil out round it in black
  splashes, burning; squash, lean), `smash2` over it, `smash`, `rise1`, `guard`. His fire is
  his own now (black tongues, the enemy's ink up their middles, a bone heart: the Field-Burner's
  `flame` recipe), never red. And he is printed white only by bites that go in (`weak`, his
  openings): a glancing bite shows its deflection, so a blow is never lost under a flash
  (`gatewarden.gd`, one line, below).
- **roar**: `crouch` then `roar`/`roar2` with the lantern at his chest. *Redraw*: down under them
  (`crouch`), thrown up out of them (`roar` stretched), both arms up, the lantern high with its
  fire 2.2-2.6, boiling `roar`/`roar2`.
- **crouch → leap → drop → landed**: `crouch` one drawing; `leap` one drawing rising 18 m; unseen
  from the leap's end to 0.68 of the drop, then 10 m of fall in 0.56 s: he disappeared for a long
  while and arrived as a flicker; `landed` had no weight. *Redraw* (the leap's timing kept, as
  the brief asks): `crouch` → `crouch2` deeper, boiling; `leap` stretched off the stones, then
  `leap2`; seen again from 0.52 of the drop, the moment the ring stops following the Lead Rat
  (`DROP_TRACK` 0.5, so he never slides), from 14 m, hung at the top of it (`drop_hang`), then
  spike first (`drop`): 0.84 s of fall instead of 0.56; `plunged` with the hardest squash he has
  (1.15/0.84), `plunged2` over it, knelt breathing (`plunged3`/`plunged`) for the opening,
  `rise0`, `guard`.
- **spent**: a squash as he comes down on the haft, then the breath as before.
- **entrance**: the lantern held up and swung to see by (`hoist`/`hoist1`), then the butt rammed
  down on the stones (`plant`, a jolt: who goes there), his guard.
- **walk**: a small squash on the heel's drawings. The walk and guard boil are as they were.
- **death**: falls on frame counts, a jolt on each landing; the halberd stands a moment and goes
  over; the lantern is dropped beside him, rolls over (`lie`) and goes out last.
- **bitten**: as before (`flinch` in walks); the chop's heave (`stuck`) is braced (no flinch).

## The redraw (no new behaviour)

`gatewarden_meshes.gd`:

- `BLOWS`: every action of his is drawn from its own start, so each blow opens on its gather and
  lands on the tick it lands. `BRACED`: `stuck`.
- Frame-counted timetables (`f`, the drawing of the action) for every action; lean, squash and
  shake from `drawing()`'s fourth to sixth values (`JOLT`, `SHAKE`).
- `halberd(..., blow, long, eye)`: the iron grows by `blow` in the plane of the blade and the haft
  is drawn out by `long` with the grip where it is; the spike carries a line of the enemy's ink
  (the thrust's striking edge); the thrown-up stones of a lodged blow grow with it.
- `_streak`: the print of a chop or a sweep (a black stroke, two bone channels, as the
  Executioner's), on the strike drawing only.
- `lantern(..., fire, up)` and `_fire`: his fire as the enemy's is cut; `fire` 0 is out; a dropped
  lantern lies over. `_spill`: the oil of the broken lantern burning on the stones.
- 66 drawings (was 43): `hold1`, `hold2`, `feint`, `over0`, `over1`, `bury`, `tug2`, `gather2`,
  `gather3`, `swept2`, `coil2`, `coil3`, `recoil2`, `hoist1`, `hoist3`, `spring`, `fly`, `fly2`,
  `smash2`, `plant`, `crouch2`, `leap2`, `drop_hang`, `plunged2`, `plunged3`; changed: every
  blow's, the lantern's, the roar's, the leap's, the drop's and the fall's.
- `DROP_HIGH` 14 (was 10), `DROP_SEEN` 0.52 (was 0.68): read by `gatewarden.gd` for his
  visibility only; the drop's timing, ring and landing are unchanged.

`gatewarden.gd` (named small change): `figure.infection` is his meter only while he is `weak`
(an opening): a bite that goes in prints him white; one that glances shows `cleanse_deflect` as
before and no flash.

`playground_duel.gd`: `--playground-cuts`, the cut measure above. Nothing else.

## New attacks (phase two; for the Astra lane, then my poses)

Both are the master's own (he has no Journeyman), wound as his others do (1/3 of the Lead Rat,
≤2 Adults), and teach his lessons rather than add one.

### "The Hook"
- **He lays the halberd out flat along the stones past you and drags you back to his feet by its
  hook.** Night beat: the second phase, the "Surge in on his openings" lesson with the distance
  taken away: a round that ends on the Hook ends on his opening (spent), the Lead Rat at his feet.
- Tell: the haft laid out low along the line, the hook turned in toward him, drawn out further
  each beat, shaking. **Warning 1.1 s** (floor 0.85).
- Strike: the yank on one drawing (`hooked`: thrown back on his heels, the haft hauled in, the
  hook at his knees), over it, two returns.
- Marks: a line toward the Lead Rat, 9.0 m, half 0.16 rad (`WardenBlow`, as his thrust's).
- Damage: the Lead Rat in it wounded 1/3 and pulled toward him to 2.5 m off; followers on it,
  ≤2 Adults killed, the rest pulled 2 m. No hitstop unless the Lead Rat is wounded (Impact).
- Recovery: 0.8 s hauling it in (`hooked` then `haul`), then the round's end: spent.
- Round: `ROUNDS_TWO` gains `["thrust", "hook"]`.
- Must not break: a hook that pulls the Lead Rat into the gate's wall or out of the yard stops
  at the first thing it meets (`move_and_collide`); never pulled into a mark still to bite.
- Drawings to cut in step 4 (until then drawn on the thrust's: `draw`, `coil`, `coil3`/`coil2`
  shaking; `hooked` on `recoil`, `recoil2`, `guard`): `hook0`, `hook1`, `hook2` (aimed),
  `hooked`, `hooked2` (aimed), `haul`.

### "The Knock" (calling the hour)
- **He calls the hour: three knocks of the halberd's butt on the stones, each throwing the yard
  up in a ring further out than the last.** Night beat: the second phase, "let go before his
  sweeps": read the rings and step in behind the one that has knocked.
- Tell: the butt raised in both hands over the stones, the lantern at his belt, then each knock.
  Rings marked in strike order: ring 1 (0-2.5 m) from 0 s, knocks at 0.95 s; ring 2 (2.5-4.5 m)
  shown at 0.6 s, knocks at 1.55 s; ring 3 (4.5-6.5 m) shown at 1.2 s, knocks at 2.15 s.
  **Each ring warned 0.95 s** (floor 0.85).
- Strike: the butt rammed down on one drawing at each knock (`knock1`, `knock2`, `knock3`, not
  one drawing three times), a jolt each; the third the heaviest, both feet off the stones.
- Damage: each ring wounds 1/3 and kills ≤2 Adults in it; a Lead Rat can be in one ring only
  (they are apart in time and space). Impact's shake by distance on each.
- Recovery: `knock_rest` 0.9 s, open, leaning on the haft.
- Round: `ROUNDS_TWO` gains `["delayed", "knock"]`.
- Must not break: a ring never shows inside a ring still to knock; the yard's wall cuts the
  outer ring (the marks clip as the lantern's circle does).
- Drawings to cut in step 4 (until then drawn on the roar's `roar`/`roar2` with `plant` at each
  knock, a jolt on its first drawing, `KNOCKS`; `knock_rest` on the spent's): `knock_lift0`,
  `knock_lift1`, `knock1`, `knock2`, `knock3`, `knock_rest0`, `knock_rest1`.

## Behaviour spec for the Astra lane

Pose keys are what `drawing()` is asked; `hook`, `hooked`, `knock` and `knock_rest` are already
in the meshes' `BLOWS` and drawn (pre-wired), so nothing breaks before their own drawings are cut.

1. `first_night/gatewarden.gd`
   - New attack "The Hook": `_swing(lead, "hook")`: `enter("hook", 1.1)`, `arc([9.0, 0.16])`.
     `_land`: `"hook"` → `_hit([9.0, 0.16])`, then pull the Lead Rat (if it was in the line) to
     2.5 m before him along the heading, by `move_and_collide` over 0.25 s (it stops at walls),
     followers left on the line pulled 2 m; `enter("hooked", 0.8)`. `"hooked"` → the round goes
     on (`_strike`), which, as the Hook ends its round, is `_spent()`. `ROUNDS_TWO` gains
     `["thrust", "hook"]`. Playground move `hook` (`playground_duel.gd` `_gate_turn`: as the
     other blows, `boss._swing(lead, move)`; `BLOWS` there gains `hook`).
   - New attack "The Knock": `enter("knock", 2.15)`; three marks (`WardenKnock`): a circle r 2.5
     from 0 s, rings 2.5-4.5 m from 0.6 s and 4.5-6.5 m from 1.2 s, each `danger_time_left` its
     own knock (0.95, 1.55, 2.15 s); at each, `Impact.boom` in that ring (1/3, `MOST`), a
     `giant_land` at his feet, shake 0.3, 0.35, 0.45. If the zone has no annulus, the inner edge
     is the gap the previous ring leaves (ask for a ring mark; marks are drawn by Opus).
     `_land`: `"knock"` → `enter("knock_rest", 0.9, true)` (open, `OPEN_CAP`), then the round's
     next. The meshes read `KNOCKS` (0.95, 1.55, 2.15) for the knock drawings: change both
     together. `ROUNDS_TWO` gains `["delayed", "knock"]`. Playground move `knock`.
   - The dash slides 7 m on `smoothstep` (the drawings now leap: lifted 0.35-1.55 m by
     `drawing()`'s rise). Hold him on the spot for the first drawing (`spring`, 1/12 s) and cover
     the distance over the rest, landing as `fly2` ends, so his feet leave the stones where he
     stood. The burn stays at 0.42 s.
   - The lunge slides 2.2 m over 0.2 s (`move_and_collide`). Carry 1.6 m on the strike drawing's
     tick and 0.6 m on the next (`lunge`, `lunge2`), so he is thrown and does not glide.
   - Keep `figure.infection = infection if weak else null` (done in this lane): only bites on his
     openings flash him.
   - Leave the leap's timing as it is (another lane is on the rendered First Night's leap
     checks); the drawings are seen from 0.52 of the drop (`DROP_SEEN`, read here).
2. Not mine, for whoever owns them: the dash's ring of fire (`WeaponComponent.FirePatch`, ten
   round r 2.6 for 8 s, `weapon_component.gd`) and the `foe_blow`/`giant_land` effects print
   amber, red and teal tongues. His fire is black with the enemy's ink up its middles and a bone
   heart (`field_burner_meshes.gd` `flame`, the Torchbearer's `torch_brand` in
   `bosses/token_meshes.gd`), never red; his lantern now is. Whatever the Pits and Countryside
   lanes do for an enemy's fire on the ground, do it for his ring.
3. Checks: the headless playground with every move (`hook` and `knock` added); in
   `tests/boss_review.gd` a `gate_blows()` like `country_blows()`: on figure.gd's clock
   (`struck_at`), `chop`, `delayed` open on `cock`, `sweep` on `wind`, `thrust` on `draw`,
   `lantern` on `hoist`, `hook` on `draw`; no strike drawing (`smite`, `bury`, `swept`, `lunge`,
   `smash`, `plunged`) inside any tell; `stuck`, `swept`, `lunged`, `smashed`, `landed`,
   `hooked` on `smite`, `swept`, `lunge`, `smash`, `plunged`, `recoil` at 0.01 s; the knock on
   `plant` at 0.96, 1.56, 2.16 s. `--first-night-check` must still pass (61), and a check that no
   warning above got shorter (the Hook ≥ 0.85 s, each knock ≥ 0.85 s).

## Art table

Every drawing is cut by `gatewarden_meshes.gd`'s own `cut()`; the true entries of `AIMED` are cut
again for each quarter. Triangles and times are the engine's (`--playground-cuts`, below).

| Drawing | What it is | Drawn on |
|---|---|---|
| `walk0`-`walk3`, `guard`, `guard2` | his walk and guard, as before | |
| `cock` | the chop's gather: down on his knees, the halberd going up | chop, delayed |
| `lift`, `hold`, `hold1`, `hold2` | up over his back, the iron 1.1 → 1.55, the haft 1.08 → 1.4 | chop, delayed |
| `feint` | thrown forward as if the chop fell | delayed (1.0 s) |
| `over0`, `over1` | the iron laid out behind his hat, 1.62 / 1.78 | delayed |
| `smite` | the chop's strike, in the stones at 5.9 m, print of the fall | stuck 0 |
| `bury`, `chop` | over it, back | stuck 1, 2 |
| `tug2`, `tug`, `free` | the heave out, the iron where it bit | stuck 3+ |
| `wind`, `gather`-`gather3` | round to his right, out low, 1.1 → 1.48 | sweep |
| `swept`, `swept2`, `unwind` | the sweep's strike with its groove, over it, back | swept |
| `draw`, `coil`-`coil3` | drawn back over his right shoulder, the spike low before him, 1.1 → 1.4 | thrust |
| `lunge`, `lunge2` | the spike 8.5 m out, over it | lunged |
| `recoil`, `recoil2` | back, the point coming up | lunged |
| `hook0`, `hook1`, `hook2` | the halberd thrown out flat along the stones to 5.6, 7.2, 8.3 m, the hook turned in | hook |
| `hooked`, `hooked2`, `haul` | the yank with its groove from 9 m, the hook at his knees; over it; hauled up | hooked |
| `spent0`-`spent2` | leaning on it, breathing | spent |
| `hoist`, `hoist1` | the lantern up beside his hat, fire 1.8 / 2.3 | lantern, entrance |
| `hoist2`, `hoist3` | up over his hat as he coils to run, fire 2.7 / 3.0 | lantern |
| `spring`, `fly`, `fly2` | the dash's leap, the lantern over his hat | dash |
| `smash`, `smash2`, `rise1` | the lantern broken on the stones, its oil burning; over; up | smashed |
| `roar`, `roar2` | arms up, the lantern high beside his hat, fire 2.2 / 2.6 | roar |
| `plant` | the butt rammed down, the lantern up | entrance |
| `knock_lift0`, `knock_lift1` | the halberd upended at his side, the iron shoe on its butt; raised over his hat | knock |
| `knock1`, `knock2`, `knock3` | the butt rammed down before his feet, the stones thrown up 1.0 / 1.3 / 1.65; the third 0.9 m off the stones | knock |
| `knock_rest0`, `knock_rest1` | leaning on the haft over the broken stones, breathing | knock_rest |
| `flinch` | bitten | walk |
| `crouch`, `crouch2` | down on his heels, deeper | roar, crouch |
| `leap`, `leap2` | up off the stones | leap |
| `drop_hang`, `drop` | hung at the top, spike first | drop |
| `plunged`, `plunged2`, `plunged3`, `rise0` | knelt over the spike, over it, breathing, up | landed |
| `fall0`-`fall3` | his fall, the halberd and the lantern last | death |

## Handover (steps 1, 2, 3 and 5; step 4, cutting the new attacks' poses, comes after the Astra lane)

### Commits on `gods-gate` (from gods `7931a8c3`)
- `162f55d9` these notes: the pass sheet, his telegraphs measured, the redraw, two new attacks, the Astra spec.
- `dc050d4d` the redraw (`gatewarden_meshes.gd`): `BLOWS`/`BRACED`, frame-counted timetables, the halberd grown and drawn out to its marks, the prints, 23 new drawings, his fire, the lantern dropped and out last, `DROP_HIGH`/`DROP_SEEN`.
- `06525eee` `gatewarden.gd`, one line: printed white only by bites on his openings.
- `06b15672` `playground_duel.gd`: `--playground-cuts`.
- `0257a6ec` after the first film: the lantern up over his hat in the second half of its tell and his fire bigger (it hid in his hand and behind him); the sweep's returns without its print.
- this handover.

### What changed
- Every blow opens on its gather (`cock`, `wind`, `draw`, `hoist`), held growing in steps and shaking at the end, and lands on one drawing with the iron at the end of its mark: the chop in the stones at 5.9 m (the haft 1.75 times, the iron 1.7, the print of its fall over his hat), the sweep past the arc's end with its groove round him, the thrust's spike 8.5 m out; each with a squash and a lean down, one overshoot and two returns; the chop's heave out braced (no flinch).
- The delayed chop is a held feint: the chop's drawings until the chop would fall, a lurch forward at 1.0 s as if it fell, then the iron laid out behind his hat like a maul (1.6-1.8 times), shaking, until it falls at 1.85 s. Its marks are the chop's.
- The lantern: held up by his hat, then up over it as he coils to run, his fire climbing out of the cage at every beat; the dash a leap on five drawings (lifted up to 1.55 m) with the lantern over his hat; broken on the stones, its oil burning round it.
- His fire is his own: black tongues, the enemy's ink up their middles, a bone heart (the Field-Burner's recipe). No red in him now; the lantern's flame was red.
- No white flood: a glancing bite shows `cleanse_deflect` and no flash; only a bite on an opening prints him white. In the before film he printed white for five drawings over the dash's burn (frames 433-438); in the after, none.
- The leap and drop: deeper crouch, a spring; seen again from 0.52 of the drop (the ring has stopped following), from 14 m, hung, spike first: 0.84 s of fall on screen (frames 584-611) instead of 0.56 s (595-611); the landing the heaviest squash he has, knelt breathing for the opening.
- Roar, spent, entrance, walk and death as in the pass sheet: a squash on each landing, the halberd and the lantern last in his fall (the lantern out on `fall3`).

### Telegraphs, before and after
Unchanged, every one (the code's numbers; no timing, mark, damage or recovery was touched): chop 1.05 s, delayed 1.85 s, sweep 0.95 s, thrust 0.85 s, lantern → dash 1.15 + 0.42 s, drop 1.75 s (r 3.0, follows 0.875 s), crouch 0.55 s + leap 0.5 s, roar 1.6 s; recoveries stuck 0.6, swept 0.45, lunged 0.6, smashed 0.75, landed 1.6 (open), spent 2.5 (open). New attacks (spec only): the Hook 1.1 s, each of the Knock's rings 0.95 s; floor 0.85 s.

### Checks (in this worktree, after the last drawing change, `0257a6ec`)
| Check | Run | Result |
|---|---|---|
| `-Check run_checks` | `20261215-164820-18216-617db1ef` | `CHECKS_QUICK checks=138 failures=0` |
| `--endless-check --seed=43` | `20261215-164949-14396-0a1c7163` | `ENDLESS_FLOW checks=357 failed=0` |
| `--endless-check --boss-review --seed=43` | `20261215-165213-49808-508ec51b` | `BOSS_REVIEW checks=216 failed=0` |
| `--endless-check --first-night=0 --first-night-check --seed=43` (headless) | `20261215-165302-44952-f8fac886` | `FIRST_NIGHT_CHECK checks=61 failed=0` |
| the same, `-Rendered` | `20261215-170001-9044-546fea29` | `FIRST_NIGHT_CHECK checks=61 failed=4`: `Drunkard: dies to the Lead Rat's Swipes (1)`, `Drunkard: the Pups Mature (7 adults)`, `Gate: kept out of his reach, he leaps at the Lead Rat (0 leaps, landed after 14.3 s)`, `Gate: his leap comes down on the Lead Rat (inf m off)`. The two leap lines are the ones the brief names (another lane's; the leap's timing is untouched here); gods was reported at 5 failures. |
| playground, every move, `--playground-cuts` | `20261215-165806-29496-87593c19` | `PLAYGROUND PASS reason=limit age=36.02 clock=0.00 rats=0 crowd=0 finds=0`; `PLAYGROUND cuts gatewarden drawings=132 worst_ms=10.97 (smash2@3) most_tris=4361 (smash) within` |

Budget: 66 drawings, 132 with the aimed quarters; the most 4361 triangles (`smash`, the lantern's burning oil), the worst cut 10.97 ms (`smash2@3`), the median 8.9 ms; a standing drawing is about 3450 triangles (`walk0` 3445, 9.0 ms). The burning oil was cut lighter after the first measure (4937 triangles, 12.5 ms): three tongues a fire, not five. Before: 43 drawings, 3107 triangles at most by the previewer (no engine measure of the old drawings).

### Films (1280×720, 30 fps, framed, no rats, seed 43; `builds/anim/pass/`, sheets `builds/pv/gatewarden_<before|after>_NN_<move>.jpg`)
- `gatewarden_before.mp4` (run `20261215-141536-48532-db190c3e`) and `gatewarden_after.mp4` (run `20261215-164546-43172-09eb9b1c`, the same take): moves at the same frames in both: chop 129, delayed 190, sweep 275, thrust 328, lantern 383, dash 418, roar 464, leap 542, spent 668, walk=2 753, bite 814, death 832.
- Frames to look at in the after: the chop held 150, struck 161, heaved out 169; the feint 220, the maul 236, its fall 248; the sweep wound 297, struck 303, over it 307; the lunge 356; the lantern 386 → 412; the dash 418 (spring), 421 (over his hat), 426, the burst 431; the roar 466-470; the drop seen from 584, landed 612; the fall 832 on.
- Frames deleted after each film; C: at 12.3 GB.

### What is left
- Step 4 (mine, after the Astra lane builds them): cut the Hook's and the Knock's own drawings (`hook0`-`hook2`, `hooked`, `hooked2`, `haul`; `knock_lift0`, `knock_lift1`, `knock1`-`knock3`, `knock_rest0`, `knock_rest1`), and a ring mark for the Knock if the zone has none.
- The Astra lane: the two new attacks, the dash's and the lunge's carry (no slide), a `gate_blows()` check (all in the spec above).
- Not mine: the dash's ring of fire (`WeaponComponent.FirePatch`) still prints red and amber among its tongues; the `foe_blow` arcs over the lunge and the chop are the shared effect's.
- The thrust's tell grows along the line of sight, so its growth hardly reads from ahead (the shake on `coil3` does); and the roar's lantern can sit behind his hat. Both are for a later pass of mine if the owner wants more.

### The owner's eye
- The delayed chop now throws a feint at 1.0 s, where the chop would land. Its mark is honest (it stays till 1.85 s), but a first boss that baits: is that the lesson you want on the First Night, or should the feint be smaller?
- The chop's print over his hat is as large as the Executioner's; it reads at the playground's distance. Too much on the First Night's street?
- No white on him for a glancing bite now; the deflection mark shows why it did nothing. A bite on an opening still flashes him.
- His fire is black, the enemy's ink and bone, never red; the dash's ring on the ground (not mine) still has red in it.

## Handover (step 4: the Hook and the Knock drawn)

### Commits on `gods-gate4` (from gods `0650ae97`)
| Commit | What |
|---|---|
| `6a25a975` | The thrust's tell drawn out to his side (`draw`, `coil`-`coil3`): the butt climbs behind his right shoulder, the spike low before him, so its growth is a long slant from ahead too. The roar's lantern held out beside his hat (`roar`, `roar2`), not behind it. |
| `c9030a23` | The Hook: `hook0`, `hook1`, `hook2`, `hooked`, `hooked2`, `haul` (all aimed, cut for each quarter), its timetable in `drawing()`, the hook turned in (`_fluke`), the groove (`_streak` "drag"), the haft laid on the stones by where its head lies (`far`, `_ground`). |
| `b73dd524` | The Knock: `knock_lift0`, `knock_lift1`, `knock1`, `knock2`, `knock3`, `knock_rest0`, `knock_rest1`, its timetable, the iron shoe on the butt (`_shoe`), the stones thrown up and broken round it (`_shards`), `AIRBORNE`. |
| `9bcbb8ba` | `tests/boss_review.gd` `gate_blows()` on the new keys. |
| this one | this handover. |

Nothing in behaviour was touched: no warning, mark, damage, reach or recovery. No timing change is needed for these drawings.

### How each reads at contact (frames in `gatewarden_new.mp4`)
- **The Hook** (from frame 383, struck at 416). `hook0`-`hook2`: bent low over his front foot, the halberd thrown out flat along the stones to 5.6, 7.2 and 8.3 m, the hook on its back turned in toward him with its inside in the enemy's ink, the last held shaking (404-415). It lies along the mark to its end and past the Lead Rat; from ahead it is laid back against the figure's lean (`_ground`), so it reaches as far from ahead as from the side (previewed at all four quarters). `hooked` (416-417, one drawing): thrown back on his heels, the hook at his knees, its groove cut in the stones from 9 m to his feet; the Lead Rat comes in after it (418-421). `hooked2`: further back, over it. `haul`: the iron hauled up off the stones, his weight still back, two heavy breaths (squash on drawings 5 and 8). Line of action from `hook2` to `hooked`: 62-64 degrees of bend, 16 of twist.
- **The Knock** (from frame 451; knocks at 480, 498, 516). `knock_lift0`: down with the halberd upended at his side, the iron shoe on its butt. `knock_lift1`: raised in both hands over his hat, shaking before the first knock, higher (stretched) before the second, and before the third he springs off the stones with it (lifted 0.45, 0.8, 1.05, 1.15 m). `knock1`, `knock2`: the butt rammed down before his feet on one drawing each, bent over it (36-42 and 42-54 degrees of bend from the lift), squash 1.10 then 1.14, stones thrown up round the shoe (1.0, then 1.3). `knock3`: still 0.9 m off the stones, boots tucked, the haft planted under him, the stones thrown up largest (1.65). `knock_rest0` lands him on his feet with a jolt, leaning on the haft over broken stones and cracks run out round the shoe; `knock_rest1` breathes. The shoe and the stones sit before his feet, clear of his coat, from every side he can face (they were hidden under his coat in the first take, so the halberd was moved in front for the knocks).

### The dash's ring of fire
No red or amber left in his fire. In the film I counted warm pixels (r > 140, r-g and r-b > 60) in a box round the ring over frames 603-800: the only ones are the Lead Rat's own number badge and its hit stars. The ring prints black tongues with the enemy's ink up their middles (`weapon_component.gd` FirePatch `_tongues`, the `enemy_flame` path), its light in the enemy's ink. Nothing for the Astra lane there.

### Films (1280×720, 30 fps, framed, 8 rats, seed 43)
- `builds/anim/pass/gatewarden_new.mp4` (run `20261215-222803-9848-958f37f4`), every move old and new, with `--playground-cuts`; its PLAYGROUND lines in `gatewarden_new.txt`. Moves at frames: chop 129, delayed 190, sweep 275, thrust 328, hook 383, knock 451, lantern 554, dash 589, roar 635, leap 713, spent 839, walk=2 924, bite 985, death 1003.
- Sheets `builds/pv/gatewarden_new_NN_<move>.jpg`, 40 drawings a move at 12 a second. Frames deleted after the sheets.

### Checks (in this worktree, on `9bcbb8ba`)
| Check | Run | Result |
|---|---|---|
| `-Check run_checks` | `20261215-221947-39196-57040ed5` | `CHECKS_QUICK checks=138 failures=0` |
| `--endless-check --seed=43` | `20261215-221950-39196-b4cf5fdb` | `ENDLESS_FLOW checks=357 failed=0` |
| `--endless-check --boss-review --seed=43` | `20261215-222034-39196-4c0eac0b` | `BOSS_REVIEW checks=512 failed=0` |
| `--endless-check --first-night=0 --first-night-check --seed=43` (headless) | `20261215-222057-39196-ca4bacca` | `FIRST_NIGHT_CHECK checks=61 failed=0` |
| the same, `-Rendered` | `20261215-222216-48364-9a15e797` | `FIRST_NIGHT_CHECK checks=61 failed=0` |
| `--endless-check --first-night=7 --first-night-check --seed=43` (headless) | `20261215-222118-39196-95697dd2` | `FIRST_NIGHT_CHECK checks=26 failed=0` |
| playground, every move old and new, `--playground-cuts` (headless) | `20261215-222135-39196-79cf8c20` | `PLAYGROUND PASS reason=limit age=45.02 clock=0.00 rats=8 crowd=0 finds=0`; `PLAYGROUND cuts gatewarden drawings=163 worst_ms=13.22 (plunged3@1) most_tris=4361 (smash) within` |

`gate_blows()` now asks: the Hook opens on `hook0` and strikes on `hooked`; the Knock opens on `knock_lift0` and lands `knock1`, `knock2`, `knock3` on their own contacts (0.95, 1.55, 2.15 s), none a drawing early; no strike drawing (`hooked`, `hooked2`, `knock1`-`knock3` among them) inside any tell.

### Budgets
163 drawings with the aimed quarters (132 before: the Hook's six are aimed, 24 cuts; the Knock's seven are not). The new drawings are 3501-3587 triangles (`hooked` the most, its groove) and cut in at most 10.5 ms headless (9.9 on average). The most triangles are still `smash`'s 4361, the worst cut an old drawing (`plunged3@1`, 13.2 ms), the median 9.7 ms. Cut times in a rendered take run higher and wander, because the renderer shares the machine: in the final film the new drawings cut in at most 10.2 ms but old ones reached 22.1 ms (`smash@2`, unchanged since step 1; `worst_ms=22.07 ... OVER`); in the first take `haul@3` read 21.8 ms and `walk1` 18.5 ms. The same drawings cut in 9.5-12.8 ms headless.

### Against review.md
- **Before the film.** Every new drawing was previewed at several headings (-90, -45, -30, 0, 30, 90 degrees) beside the old ones, at 22-38 px/m. That found the Hook's head printing at two thirds of its reach from ahead (the lean); it is now laid back to the end of its mark. It found the thrust's iron hidden behind him from ahead; it is now swung out to his side. It found the roar's lantern behind his hat at -90 and -45 degrees; now beside it. The first take found the Knock's butt and stones under his coat; the halberd is now before his feet for the knocks.
- **Ink shares**, on the preview at 38 px/m, over everything not paper (the rim included), at -45 degrees:

  | Drawings | Black | Bone | Enemy ink | Red | Grey |
  |---|---|---|---|---|---|
  | old (`walk0`, `guard`, `coil3`, `lunge`, `smite`) | 57-62 % | 36-42 % | 1-2 % | 0 % | 0 % |
  | the Hook (`hook0`-`hook2`, `hooked`, `hooked2`, `haul`) | 59-65 % | 31-38 % | 3-4 % | 0 % | 0 % |
  | the Knock (`knock_lift0`-`knock_rest1`) | 61-66 % | 33-38 % | 1 % | 0 % | 0 % |

  The enemy's ink is on the striking edge only: the axe, the inside of the hook, the spike and the shoe's lit side.
- **Wind-up to hit**: the Hook 62-64 degrees of bend from `hook2` to `hooked`; the Knock 36-54 from `knock_lift1` to each knock, with the halberd brought down from over his hat at his side to the stones before his feet. Both read without their marks.
- **Beside the loved figures.** Beside the Executioner's loved sheet (`look_executioner_boss.jpg`, each at 100 %; that sheet is shot nearer, so its figure is about twice the pixels) he prints in the same hand: one black mass, bone cuts that taper, the enemy's ink on the edge and as his rim. His cuts are finer than the Executioner's at the playground's distance; that is his body from step 1, which these drawings keep.
- **Reject list.** Nothing on it applies.

### For the Astra lane
- Nothing these drawings need. Each knock's drawing starts on its contact from `knock_clock`; `knock3` shows for one drawing because `gatewarden.gd` keeps the `knock` pose for two ticks into `knock_rest`, which is right.

### Left for a later drawing pass (Opus)
- From ahead, his aimed strikes print at about two thirds of their marks (the lunge's 8.5 m, the chop's 5.9 m), because figure.gd leans him back to the page. Only the Hook is laid back against it (`_ground`); the same could be done for `lunge` and `smite`.
- `AIRBORNE` and `knock3`'s `butt` go together: lift him higher and its butt must reach the stones again ((grip y + AIRBORNE) / axis y).

### For the owner's eye
- The third knock is a vault on the haft, 0.9 m off the stones. From the playground's distance the gap under his boots is small; it could go higher.
- The Hook's groove on its one strike drawing is a long black-and-bone streak from 9 m to his feet. It shows where the hook dragged; does it read as a groove or as speed lines?
- The first knock's stones are small on purpose, so the three grow.
