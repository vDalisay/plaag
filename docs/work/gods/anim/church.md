# Church lane II notes: the Cherub, the Forsworn and the Archangel

The Opus lane of the boss animation pass (`boss_pass_brief.md`) for the Church's three sealed-ring
bosses. The rule is "A boss's attack" in `docs/guidance/woodcut-animation.md`; the worked
examples are `countryside.md`, `pits.md` and `harbour.md`, and the Executioner's drawings.
Church lane I (the Inquisitor, the Bell, the Reliquary) works beside this one in its own worktree.

## The playground and the films

`playground_church.gd` makes all three filmable (`docs/work/gods/filmable_handover.md`). The same
take before and after: seed 43, `--rats=0`, `--playground-no-intro`, `--playground-frame`,
1280×720 at 30 fps.

- Cherub: `plough,roar,rise,stoop,sweep,name,walk=2,bite,death`, 1920 frames.
- Forsworn: `drag,cut,plant,split,gaze,reach,walk=2,bite,death`, 1620 frames.
- Archangel: `sweep,fan,cross,rain,wheel,eyes,judge,eyeline,field,fan2,star,sweep2,wheel_eyes,tempest,walk=2,bite,death`, 2640 frames.

## Whose drawings these are

`git log --format='%h %(trailers:key=Co-Authored-By,valueonly)'` on each file: every Church
drawing of these three is Opus's but for one commit, `422b6fa2` (12 Dec, no co-author, the beta
pass), which changed the Cherub's wings and the lengths and counts of its feathers
(`cherub_meshes.gd`), the Archangel's feather blades, coverts, eye lids, mask eyes and maw
(`seraph.gd`) and the masses and eyes of its wings (`wings.gd`). Those three files are put back
to their Opus cut (`422b6fa2^`) before anything is drawn. The same commit's distant print pass
on the Cherub's figure (`cherub_cast.gd printed`) is not a drawing and stays.

## Telegraphs, measured from the code (before)

Damage is a share of the Lead Rat's health (`WOUND`, `_wound_share`). Times are at haste 1.

| Boss | Attack | Warning | Mark | Damage | Then |
|---|---|---|---|---|---|
| Cherub | Plough (Ward I, Ox) | max(2.3 s, flight + 0.6 s) | three or four furrows 2.1 m wide across the seal, gapped | 0.48, burning 2.6 s behind the plough | the Ox set down 7.0 s |
| Cherub | Roar (Ward II, Lion), 2, 3 or 4 | 1.55 s, the next 1.95 s after (four: 1.15 s apart, 0.85 s breath) | a cone of half 0.46 rad to the seal, a hole 1.4 m | 0.46 a second at most 1, and the swarm driven back | the Lion set down 6.2 s |
| Cherub | Stoop (Ward II, Eagle), 1 or 2 | 3.4 s (2.5 s hunt, 0.55 s locked, 0.35 s dive); the second rises 0.55 s first | a circle r 4.2 that follows the Lead Rat, then locks | 0.62, and fire r 3.15 for 1.6 s (0.40) | the Eagle set down 6.2 s |
| Cherub | Sweep (Ward III, Man), 1 to 3 | 1.9 s, the next 1.33 s | two rings: the hole 2.2 m to the band it spares (3.2 m) and past it to the seal | 0.60 | the next sweep or the name |
| Cherub | Name (Ward III, Man) | 3.35 s (2.8 s following, 0.55 s locked) | a circle r 3.0 | 0.64 | the Man set down 6.0 s |
| Cherub | Spent stamp (exhausted) | 1.7 s | a circle r 4.4 round it | 0.42 | |
| Forsworn | Drag (Ward I), 1 or 2 | 2.2 s, the next 1.0 s | a lane ring to ring, 2.2 m wide, through the Lead Rat | 0.50, the lane burning 3.0 s behind him | the next pattern |
| Forsworn | Cut (Ward I), 1 to 3 | 1.7 s, each next 1.1 s (at least 0.9 s) | a lane to the seal, 3.4 m wide | 0.70; fire along it 2.0 s (0.45) | |
| Forsworn | Plant (Ward I), cross then saltire | 2.0 s; the saltire 0.9 s after the cross burns out | four lanes from the sword to the hooks | 0.55 | he kneels at it, a seal down 8 s |
| Forsworn | Nooses (Ward II) | 1.7 s | circles under the bough | 0.60 | |
| Forsworn | Crows (Ward II) | 1.5 s, the second volley 0.9 s later | six lanes and more from him | 0.55 | |
| Forsworn | Gaze (Ward III), 1 or a V | 1.9 s, then it turns 0.6 rad over 1.8 s | the lane and the cone it turns through | 0.60 | |
| Forsworn | Reach (Ward III), 3 to 5 lanes | 1.8 s, each next 0.3 s later; the haul 0.6 s after each | lanes to the seal | 0.75; the haul 0.60 | then he bows, the eye down 6 s |
| Archangel | Sweep (sweep2 twice) | 2.4 / 2.1 / 1.8 / 1.7 s by phase; the second 1.0 s after the first | a cone to past the page, its arm hole | 0.20 | |
| Archangel | Fan (fan2 twice) | the sweep's × 1.05, the second 0.6 s later | five lanes from a wing | 0.20 | |
| Archangel | Cross (star) | the sweep's × 1.15 (× 1.3) | a cross (two) on the Lead Rat | 0.20; the feathers called back 1.6 s later, 1.05 s told | |
| Archangel | Rain (tempest) | 1.9 s, each wave 0.95 s later | lanes over the ring, every other strip | 0.20; called back after | |
| Archangel | Wheel (wheel_eyes) | 1.6 s, then it turns 6.0 s (5.2 s) | five (six) spokes | 0.20 | |
| Archangel | Eyes | 1.8 s (1.5 s in phase III) | nine (eleven) shut eyes round the Lead Rat | 0.20 | |
| Archangel | Judgement | 3.4 s (2.9 s) | the page but two or three shelters | 0.30 | |
| Archangel | Eyeline | 1.6 s, each eye outwards 0.11 s later | three (five) lines of eyes | 0.20 | |
| Archangel | Field | 2.6 s | a field of eyes, one lane bare | 0.20 | |

Floors for new attacks (his shortest warning today for that damage or more):
- **Cherub: 1.33 s up to 0.60** (the second sweep); 3.35 s at 0.62 to 0.64 (the name, the stoop).
- **Forsworn: 0.6 s up to 0.60** (the haul, along a lane already marked); 0.9 s up to 0.70 (the third cut); 1.8 s at 0.75 (the reach).
- **Archangel: 1.05 s at 0.20** (the feathers called back); 2.9 s at 0.30 (the judgement).

## Pass sheet

Drawing names are the cast's keys after `cherub_`, `forsworn_` and `angel_`. Before: what
`_pose()` (Cherub, Forsworn) and `body` (Archangel) put on the page. **Lacks** is against the
eleven rules of "A boss's attack".

### The Cherub (16 body drawings, its own file)

**Plough (Ward I).** Flies to the furrow's end on `rise0/1` at 8 a second, then waits there on
`rise0/1` until the furrows burn; ploughs on `plough0/1` by its strides.
**Lacks** a gather and a held wind-up: it flaps until the strike. The plough opens on its first
stride drawing with no jolt. No sword set in the earth.

**Roar (Ward II).** `stand1` through the whole 1.55 s warning, `roar` only from 0.35 s before
the breath. **Lacks** a gather, a hold and a held breath; the strike drawing lands 0.35 s
before the breath does (the Rat-Knotter's fault). Between roars it stands.

**Rise, hunt, stoop (Ward II).** `rise0/1` at 6 then 4 a second, then one `stoop` drawing for
the 0.35 s dive and the 0.3 s after it, then `bow` for 6.2 s. **Lacks** (the owner's note) a
lock drawing while the shadow locks, a hit drawing as it strikes the street, an overshoot and a
return: a single quick drawing against long lowered intervals.

**Sweep (Ward III).** Through the 1.9 s warning the sword turns in its hand like a wheel on
`stand0/1`; then the sword is laid flat and turns round it while the figure stands still,
`stand0/1`. **Lacks** everything: no gather, no hold, no strike drawing, the body never turns
with its blade.

**Name (Ward III).** `name` for the whole 3.35 s; the sword appears 14 m over the mark and
falls into it. **Lacks** a gather and a throw: the sword never leaves its hand.

**Walk, entrance, bitten, spent, fall.** Walks on `stand0/1` by strides (no walk). Comes down
on `rise0/1`. Bitten: a shake. Spent and fall are drawn (`spent0/1`, `fall0` to `fall3`).

### The Forsworn (22 body drawings, his own file)

**Drag (Ward I).** `heave` (both fists over his helm) for the 2.2 s warning, `drag` while he
walks the lane. **Lacks** a wind-up of its own (the heave is the cut's), a stride: one drawing
the whole length of the lane.

**Cut (Ward I).** `heave` through the warning, `cut` from 0.3 s **before** the blow lands (the
strike drawing early), held through the 0.25 s and on. **Lacks** a gather, a hold that grows, a
downswing, an overshoot and a return; drawn fully turned to the lane, so a cut up the page (by
the seal) is seen end-on, mostly single drawings.

**Plant (Ward I).** `plant` (the sword already stood in the street) from the first frame of
the 2.0 s warning. **Lacks** a lift, a hold and a strike: the sword is in before it is driven.

**Split, gaze, reach (Ward III).** One drawing each, `split` 1.4 s, `gaze` 1.9 s warning and
1.8 s beam, `reach` for every lane and the hauls. **Lacks** all of it.

**Walk, entrance, Ward II.** `walk0/1`, `climb`, `hang0/1` are drawn and stay.

### The Archangel (15 body drawings, `seraph.gd`, and its wings, `wings.gd`)

**Sweep.** `right`/`left` from the first frame to the end; the sword held back, then laid
across with **two ghost copies of it trailing** (a smear in three blades, against "no
in-between and no blur"). **Lacks** a gather, a strike drawing and a follow-through.

**Fan, rain, cross, wheel, eyes, judgement, eyeline, field.** One `body` from cast to end:
`right`/`left`, `call`, `raise` then `down`, `curse`, `call`, `call`, `raise`, `curse`.
The judgement holds `call` for 3.4 s and the page then goes white. **Lacks** a gather, a hold
that grows and a strike drawing on every one of them.

**The figure.** Its spread wings and the floor marks compete with its arms; the judgement's
white washes it out. The page's palest must be bone.

## The redraw (no new behaviour)

What changes is drawn only: no damage, reach, warning or mark changes. Each body now answers
to a `drawing()` in its meshes file, as the Exterminators do, so the review checks can ask for
it by name; the sealed fight works out the action and how far into it it is.

### The Cherub

- **Plough**: lands (`land0`, jolt) at the furrow's end, sets the sword point into the furrow
  and lowers the horns (`yoke0`), held and shaking (`yoke1`) until the furrows burn; ploughs
  on `plough0` with a jolt then `plough0/1` by strides.
- **Roar**: rears and draws breath (`inhale0`, the wings swept up, the sword hand back), held
  (`inhale1`, swelling, shaking); the breath on `roar` (thrown forward, wings flung back) with
  a jolt, `roar`/`roar1` every three drawings while it burns; between breaths it draws breath
  again (`inhale0`, `inhale1`). The lion's mouth opens with the breath, not 0.5 s before it.
- **Stoop**: the hunt on `rise0/1`; locked, it folds (`tuck0`, wings snapped up, the sword
  point down), held (`tuck1`/`tuck0`); dives on `stoop`, stretched; strikes on `land0` (the
  sword in the stones, squashed) and overshoots `land1` (deeper, wings flung out), then bows.
- **Sweep**: winds the sword back low round its body (`wind0`, still), held (`wind1`/`wind0`);
  the strike on `swing0` (the arm thrown straight out after the blade) and the whole figure
  turns with the blade round the seal, `swing0`/`swing1` (not `sweep`: `cherub_sweep0` is the burning blade's key in the cast).
- **Name**: points at the Lead Rat with its left hand and takes the sword back over its
  shoulder (`aim0`, then `aim1`/`aim0`); locked, `throw0` with the sword leaving its hand, then
  `throw1`; the sword flies from its hand to the mark, 1.8 times its size, point first, and
  lands as the mark strikes.
- **Walk** on `walk0/1` by strides; the entrance lands on `land0`.

### The Forsworn

- **Drag**: sets himself (`set0`: turned to the lane, the point dug in behind, leaning into
  it), held (`set1`, shaking); the first stride is thrown (`drag`, jolt), then `drag`/`drag1`
  by strides.
- **Cut**: the blade swung up (`lift`), held overhead and further back (`heave`, then
  `heave2` shaking); the downswing on its last drawing (`chop`); `cut` as it lands (jolted, the
  blade drawn 1.25 times long along the lane), `cut2` past it (the blade bitten in, the helm
  down), then he wrenches it out (`wrench`). Never drawn end on: turned at least 0.6 rad off
  the page's line, so a cut up or down the page is seen three-quarters.
- **Plant**: the sword lifted high point down before him (`raise0`, then `raise1`/`raise0`),
  the sword held up in his fists; driven in on `plant` with a jolt.
- **Split**: doubled over (`burst`), then `split` with a jolt.
- **Gaze**: the helm lowered at the lane (`glare0`, `glare1`/`glare0`); `gaze` as it burns.
- **Reach**: hunched, arms locked across his breast (`clench0`, `clench1`/`clench0`); `reach`
  as each limb goes; `haul` as they are hauled back.

### The Archangel

- Wings: the Opus cut back (a few black masses). While an arm blow gathers, holds and strikes (the
  sword casts, and the `raise` and `curse` casts' holds and strikes; the `call` casts keep their
  `high` spread, a judgement with its wings open)
  are hauled up and back (`lift`, new in `wings.gd`: the bones climb, the blades swing out off
  the shoulders) and the low wings go behind it (`open`), so the arm reads under them against
  the street; every other cast's gather draws them in (`fold`), a breath before they open again.
- Every cast: a gather for its first three drawings, then the cast's own drawing held, the
  whole figure shaking harder toward the strike, and the strike drawing as the first blow lands
  (the figure thrown down on it), held 11 drawings: `right_g`/`left_g` (the sword arm drawn up
  across its breast), `right`/`left` (now out and down, under the wings' line), `swing_r`/
  `swing_l`; `raise_g` (hunched over its fists), `raise`, `down_hit`; `call_g` (hands in to
  its breast), `call`, `call_hit` (thrown up and wide); `curse_g`, `curse`, `curse_hit` (the
  hand thrust at the street). A blow back the way it came (the second sweep) strikes on the
  cast's own drawing. `seraph.gd drawing()` chooses; `archangel.gd _drawn()` names the action.
- The sweep's two ghost blades go; the sword is drawn 1.2 times long on its strike drawings only.
- Its light (sweep cone, fans, cross, rain, wheel, eyes, judgement) prints bone where it
  printed white (`light.gd white`, set by the Archangel alone).

## New attacks (masters only, behaviour for the Astra lane)

Each is weighted like his others, its damage within his range and its warning at or above
his floor for that damage.

### The Cherub

1. **Ran and Returned** (Ward II, the Eagle, after a stoop when raised again; Ezekiel 1:14,
   "ran and returned as the appearance of a flash of lightning"). *Tell*: it drops to its
   hooves, crouched, the wings drawn in tight, the sword low behind (`dart0`, held `dart1`), a
   lane 3.0 m wide ring to ring through the Lead Rat. *Strike*: it crosses the lane in 0.35 s
   (`dash`, stretched), skids at the far seal (`skid`), and **returns** down the same lane after
   0.8 s, told again 0.8 s (the lane is already marked). *Damage* 0.60 each way; *warning*
   1.9 s (floor 1.33 s). *Recovery*: 1.2 s spent at the seal on `land1`, the Eagle open.
2. **Four Ways** (Ward III, the Man, before a name when raised again; "they went every one
   straight forward"). *Tell*: it stands the sword upright before it in both hands and all
   four faces lift and draw breath (`ways0`, held `ways1`), four lanes 2.6 m wide marked from
   it to the seal along its four faces. *Strike*: the four faces breathe at once (`ways_hit`),
   fire down the four lanes 1.2 s; then it turns 45° and the diagonals are told and burn.
   *Damage* 0.46 a second (as the roar); *warning* 1.6 s, the diagonals 1.6 s after
   (floor 1.33 s). *Recovery* 1.0 s on `bow`.

### The Forsworn

1. **The Champion's Round** (Ward I, after the cut when raised again). *Tell*: he turns his back
   and winds the greatsword far round behind him, low, the whole of him a spring
   (`round0`, held `round1`); a ring from 2.5 m to 10.5 m round him. *Strike*: one turn at
   full length (`round_hit`, the blade drawn 1.3 times long), then the blade bites the street
   (`cut2`). *Damage* 0.70; *warning* 1.8 s (floor 0.9 s). *Recovery*: `wrench` 1.2 s, open.
2. **The Hooks** (Ward III, between gaze and reach). *Tell*: he tears hooks off the ring round
   his helm, both fists full (`hooks0`, held `hooks1`); five lanes from him. *Strike*: the
   hooks flung out on their chains (`hooks_hit`), then all hauled back at once 0.6 s later
   (`haul`). *Damage* 0.60 out and back; *warning* 1.6 s, the haul 0.6 s (floors 0.6 s).
   *Recovery*: 0.8 s.

### The Archangel

1. **The Wings Close** (phase II and III). *Tell*: the great wings thrown open to the page's
   edges and held, shaking (`call_g`, wings `high` held), the outer thirds of the ring marked
   left and right, the middle third bare under it. *Strike*: they slam shut across the page
   (`down_hit`, wings `low`), cutting what stands in either third. *Damage* 0.20; *warning*
   2.0 s (floor 1.05 s). *Recovery* 0.8 s.
2. **The Cleaving** (phase III). *Tell*: the sword drawn up behind its head until it towers
   (`raise_g`), a lane 3.0 m wide down the whole page through the Lead Rat. *Strike*: down
   (`down_hit`), the lane burning 1.0 s, its feathers driven in along it and called back after.
   *Damage* 0.20; *warning* 1.8 s (floor 1.05 s). *Recovery*: as the cross.

## Behaviour spec for the Astra lane

Every pose below is asked of `drawing()` in the boss's meshes file. Until Opus cuts it, each
falls back to a drawing that exists (`FALLBACK` in each meshes file, pre-wired): ask for the new
name and the page shows the fallback.

1. `church/cherub_sealed.gd`: `_dart()` (act `"dart"`, the blow `"dart"`, kind lane, warn
   1.9 s / haste, burn 0.35 s; on end the return blow, warn 0.8 s, same lane; then
   `_lower("eagle")`), after a stoop when `_again("eagle") > 0`; `_ways()` (act `"ways"`, four
   `"ways"` lane blows, warn 1.6 s, burn 1.2 s, wound as the roar; then four diagonals 1.6 s
   later), before `_name()` when `_again("man") > 0`. Drawing actions: `"dart_warn"`, `"dart"`,
   `"skid"`, `"ways_warn"`, `"ways"`. Poses: `dart0`, `dart1` (fallback `tuck0`, `tuck1`),
   `dash` (`stoop`), `skid` (`land1`), `ways0`, `ways1` (`inhale0`, `inhale1`), `ways_hit`
   (`roar`). Playground moves `dart` and `ways` in `playground_church.gd`. WOUND `dart` 0.60,
   `ways` 0.46; CEILING as the sweep and the roar.
2. `church/forsworn_sealed.gd`: `_round()` (act `"round"`, a ring blow, hole 2.5 m, reach
   10.5 m, warn 1.8 s, burn 0.3 s), after the cut when raised again; `_hooks()` (act
   `"hooks"`, five lane blows, warn 1.6 s, burn 0.25 s, then a `"haul"` on each 0.6 s later),
   between gaze and reach. Drawing actions `"round_warn"`, `"round"`, `"hooks_warn"`,
   `"hooks"`. Poses `round0`, `round1` (`heave`, `heave2`), `round_hit` (`cut`), `hooks0`,
   `hooks1` (`clench0`, `clench1`), `hooks_hit` (`reach`). The flung hooks are the kit's
   `forsworn_hook`, flown oversized 1.8 times from his fists. Playground `round`, `hooks`.
   WOUND `round` 0.70, `hooks` 0.60.
3. `church/archangel.gd`: `_cast_close()` (`"close"`, two cone or slab patches over the outer
   thirds, warn 2.0 s / haste, burn 0.3 s; `body = "call"`, wings `high` held then `low` on
   the strike) in the phase II and III plans; `_cast_cleave()` (`"cleave"`, one LANE 3.0 m wide
   down the page through the Lead Rat, warn 1.8 s, burn 1.0 s, quills laid along it and called
   back as the cross's; `body = "raise"`) in phase III. Each cast sets `_cast_body = "close"` /
   `"cleave"` after its `body` (`_next()` keeps a name a cast gives; otherwise the stroke draws
   its first `body`), and the drawings follow by themselves (`seraph.gd GATHER`, `HELD`, `HIT`:
   `call_g`, `call`, `down_hit`; `raise_g`, `raise`, `down_hit`). Its blows carry
   `group = strokes` as every cast's do. Playground `close`, `cleave`.
4. Checks: `sealed_blows()` in `tests/boss_review.gd` already asks each new action for its
   first drawing (a gather) and its strike (on the fallbacks); when the poses are cut, the
   expected names there change to them. Add each new attack's warning constant to
   `sealed_tells()` there.
5. Needs from shared files: none from `vfx.gd`, `vfx_recipes.gd` or `weapon_component.gd`.

## Art table

| Drawing | What it is | Drawn on |
|---|---|---|
| `cherub_walk0`, `walk1` | hooves stepping, wings half open, the sword low in its fist | its walk (Wards II, III) |
| `cherub_land0` | struck down on its hooves, the sword point in the stones, wings flung up | the stoop's strike; the plough's arrival; the entrance |
| `cherub_land1` | deeper, past it, wings flung out flat | the stoop's overshoot, the first of the Eagle's lowering |
| `cherub_yoke0`, `yoke1` | the horns lowered at the furrow, the point set in it, straining | the plough's warning |
| `cherub_inhale0`, `inhale1` | reared, wings swept up, the sword hand back, drawing breath; held | the roar's warning, between breaths |
| `cherub_roar`, `roar1` | thrown forward, wings flung back, both hands out (redrawn) | the roar's breath |
| `cherub_tuck0`, `tuck1` | wings snapped up, folded, the sword point down | the stoop's lock |
| `cherub_wind0`, `wind1` | the sword wound back low round its body | the sweep's warning |
| `cherub_swing0`, `swing1` | the right arm thrown straight out after the blade, turning with it | the sweep |
| `cherub_aim0`, `aim1` | the left hand pointing at the Lead Rat, the sword back over its shoulder | the name's warning |
| `cherub_throw0`, `throw1` | the throw, the sword leaving its hand; the follow-through | the name's lock |
| `forsworn_set0`, `set1` | turned to the lane, the point dug in behind, leaning into it | the drag's warning |
| `forsworn_drag1` | the other stride of the drag | the drag |
| `forsworn_lift` | the blade swung up onto his shoulder | the cut's first drawings |
| `forsworn_heave2` | overhead, further back, arched (`heave` redrawn with the blade out over his shoulder) | the cut's hold |
| `forsworn_chop` | the downswing, the blade up before him along the lane | the cut's last warning drawing |
| `forsworn_cut2`, `wrench` | past the landing, bitten in, helm down; wrenching it out | after the cut |
| `forsworn_raise0`, `raise1` | the sword lifted high before him point down in both fists | the plant's warning |
| `forsworn_burst` | doubled over as it tears in him | the split's first drawings |
| `forsworn_glare0`, `glare1` | hunched, shoulders up, the helm lowered at the lane | the gaze's warning |
| `forsworn_clench0`, `clench1` | arms locked across his breast, hunched over what is in him | the reach's warning |
| `forsworn_haul` | hauling the limbs back | the haul |
| `angel_right_g`, `left_g` | the sword arm drawn up across its breast, bowed into it | the sweep's and fan's gather |
| `angel_right`, `left` | redrawn: the sword arm out and down under the wings' line | the sweep's and fan's hold |
| `angel_swing_r`, `swing_l` | swung across and down after the blade, the other arm flung back | the sweep's and fan's strike |
| `angel_raise_g` | hunched over its fists | the cross's and eyeline's gather |
| `angel_down_hit` | both arms flung down at the street, bowed | the cross's and eyeline's strike |
| `angel_call_g` | its hands in to its breast | the rain's, eyes' and judgement's gather |
| `angel_call_hit` | its arms thrown up and wide, leaning back | their strike |
| `angel_curse_g` | the raised hand drawn down across it | the wheel's and field's gather |
| `angel_curse_hit` | the hand thrust out at the street, the other flung back | their strike |

## Handover (2026-12-15)

### Commits (branch `gods-church2`, from `gods` d6ea1c79)

- 71953420 the Cherub, the seraph and its wings back as Opus cut them (`cherub_meshes.gd`,
  `seraph.gd` and `wings.gd` restored to `422b6fa2^`; `cherub_cast.gd`'s `printed` loop from
  422b6fa2 kept)
- 4aeddf1e these notes: pass sheet, telegraphs, redraw plan, new attacks, Astra spec
- e2c305b4 Cherub: every blow on its own gather, hold and strike drawings
- 19ec38e5 Forsworn: set, lift, heave, chop, cut, wrench; raise, burst, glare, clench, haul
- 2dc21428 Archangel: gather, hold and strike on every cast; no ghost blades; light in bone
- c7004c8e Boss review: the Church's sealed blows on their drawings, tells, triangles
- 257e8aaa Cherub: its sweep drawings named `swing`, not the burning blade's cast key
- 11ecced2 Archangel: its wings hauled up out of the arm's way on every arm blow
- and the commit carrying this handover

### What changed

**The Cherub** (`bosses/cherub_meshes.gd`, `church/cherub_sealed.gd`). 35 drawings, 19 of them
new. `cherub_meshes.gd drawing()` chooses every drawing by action and time; `cherub_sealed.gd
_drawn_action()` names the action from the state and the live blows. Every blow opens on its
gather and holds a shaking drawing to the strike: the Ox lands (`land0` squashed), yokes and
ploughs on its own stride; the Lion draws breath (`inhale0`, held `inhale1`, swelling) and roars
only while the breath is live (`roar`/`roar1`); the Eagle tucks (`tuck0`/`tuck1`) and stoops
stretched, then lands; the Man winds (`wind0`/`wind1`, the sword held along its blade) and the
whole figure turns with the sweep on `swing0`/`swing1`; for the name it aims (`aim0`/`aim1`),
throws on `throw0` and the sword leaves the hand on that drawing, 1.8 times its size, point
first on an arc, shrinking to its own size as it lands and standing in the mark (`name` after).
Lowered is `bow`, exhausted `spent`, death `fall`. Strikes jolt (1.12/0.88), holds shiver.
Gameplay `_pose()` is unchanged (it still places the Soul).

**The Forsworn** (`bosses/forsworn_meshes.gd`, `church/forsworn_sealed.gd`). 38 drawings, 16
new. The drag sets (`set0`/`set1`, the sword dug in at his sword side) then hauls on its stride
(`drag`/`drag1`); the cut lifts (`lift`), heaves (`heave`, held `heave2`), chops on its last
warning drawing (`chop`, the blade up along the lane), lands (`cut`, the blade drawn 1.25 long
along the lane), bites (`cut2`) and wrenches (`wrench`). Every cutting drawing is turned at
least 0.6 rad off end-on (`SHOWN_TURNED`), so the cut by the seal is seen side-on. The plant
raises the sword point down in both fists (`raise0`/`raise1`) and drives it in; the split
doubles him over (`burst`) before he tears; the gaze glares (`glare0`/`glare1`); the reach
clenches (`clench0`/`clench1`), reaches, and hauls (`haul`) on each haul.

**The Archangel** (`church/seraph.gd`, `church/archangel.gd`, `church/wings.gd`). 25 drawings,
11 new (see the Art table). Every cast gathers for three drawings, holds its own drawing
shaking harder toward the strike, and strikes as the first blow lands, the whole page of it
thrown down on that drawing (`seraph.gd drawing()`, `archangel.gd _drawn()`). The arms are
redrawn out and down under the wings' line. While an arm blow (sword, raise, curse) gathers,
holds and strikes, the great wings are hauled up (`lift`) and the low wings go behind it, so
the arm reads against the street; a gather of the other casts folds the wings in. The sweep's
ghost blades are gone; the sword is drawn 1.2 long on its strike drawings. Its light prints
bone where it printed white.

**Shared files** (small named changes):
- `church/light.gd`: `var white := Color.WHITE`, passed to the light shader's `white` in
  `open()`. Only the Archangel sets it (to `Seraph.BONE` in `begin()`, back to white in
  `_exit_tree()`); every other Church light prints as before.
- `tests/boss_review.gd`: three checks after the Countryside's (`sealed_blows`, `sealed_tells`,
  `sealed_cuts`) and their helper `_sealed_at`; `CHURCH_SEALED` lines print the drawings each
  blow lands on, any shortened tell, and each boss's worst cut (best of three) and most
  triangles.
- No other shared Church file (`schedule.gd`, `sealed_fight.gd`, `playground_church.gd`, shared
  meshes, ink) was touched, nor any Inquisitor, Bell or Reliquary file.

### Telegraphs, before and after

Unchanged, every one: the table "Telegraphs, measured from the code (before)" above is also the
after. No timer, warning, damage or reach constant was touched; the redraw only chooses
drawings. `sealed_tells` pins the warnings (`CHURCH_SEALED short []`), and `sealed_blows` checks
that each blow lands on its strike drawing and is told from its gather: the Cherub's plough on
`plough0`, roar on `roar`, stoop on `stoop`, sweep on `swing0`, name on `throw0`; the Forsworn's
drag on `drag`, cut on `cut` (its last warning drawing `chop`), plant on `plant`, reach on
`reach`, haul on `haul`; the Archangel's on `swing_r`/`swing_l`, `down_hit`, `call_hit`,
`curse_hit`.

### Checks (final code, hidden desktop, headless)

| Check | Result line |
|---|---|
| `run_checks` | `CHECKS_QUICK checks=138 failures=0` (`PASS run_checks 172,97s`) |
| `--endless-check --seed=43` | `ENDLESS_FLOW checks=357 failed=0` (`PASS endless 126,06s`) |
| `--endless-check --boss-review` | `BOSS_REVIEW checks=217 failed=0` (`PASS endless 28,69s`; 213 before, the Church's sealed checks added) |
| `--endless-check --church-check` | `ENDLESS_CHURCH checks=6 failed=0` (`PASS endless 62,00s`) |
| `--endless-check --area=abbey --church-check` | `ENDLESS_CHURCH checks=6 failed=0` (`PASS endless 86,00s`) |
| Archangel probe (`--church=archangel --church-start=250 --church-bot --limit=600`) | `PASS endless 59,29s [warnings: 1]`; the one warning is `ObjectDB instances leaked at exit`, and the same probe on the gods base files warns the same (`PASS endless 58,02s [warnings: 1]`), so it is not this lane's |
| Cherub playground, every move, `--limit=69` | `PLAYGROUND PASS reason=limit age=69.02` (`PASS endless 39,67s`) |
| Forsworn playground, every move, `--limit=55` | `PLAYGROUND PASS reason=limit age=55.02` (`PASS endless 112,74s`) |
| Archangel playground, every move, `--limit=95` | `PLAYGROUND PASS reason=limit age=95.02` (`PASS endless 162,39s`) |

All on the committed code, except that `run_checks` began a minute before the last change (the
Archangel's `raise` and `curse` drawings added to `ARM_KEYS`, which only chooses the wings'
drawing); every Archangel run came after it.

### Films (seed 43, `--rats=0`, `--playground-frame`, `--playground-no-intro`, 1280×720, 30 fps)

Films in `builds/anim/pass/<boss>_after.mp4` (with `.txt` and `.log`), the befores beside them
as `<boss>_before.*`; per-move sheets in `builds/pv/<boss>_after_NN_<move>.jpg`. Frames deleted.

- **Cherub** (1920 frames): plough 73, roar 429, rise 766, stoop 889, sweep 1094, name 1197,
  walk 1489, bite 1549, death 1567.
- **Forsworn** (1620 frames): drag 85, cut 225, plant 284, split 697, gaze 739, reach 850,
  walk 1138, bite 1198, death 1216.
- **Archangel** (2640 frames): sweep 133, fan 235, cross 338, rain 603, wheel 688, eyes 925,
  judge 1018, eyeline 1168, field 1279, fan2 1394, star 1491, sweep2 1587, wheel_eyes 1690,
  tempest 1903, walk 2030, bite 2090, death 2108.

### Budgets (boss review, each drawing cut alone, best of three)

| Boss | Drawings | Most triangles | Worst cut |
|---|---|---|---|
| Cherub | 35 | 4054 | 9.4 ms (`fall1`) |
| Forsworn | 38 | 5670 | 13.6 ms (`reach`) |
| Archangel | 25 | 1747 | 4.0 ms (`exhausted`) |

One single-timed run with other lanes' Godot on the machine read the Forsworn at 24.0 ms, which
is why the review now takes the best of three.

### What is left

- **Astra**: the six new attacks' behaviour, as specified above (the Cherub's Ran and Returned
  and Four Ways, the Forsworn's Champion's Round and Hooks, the Archangel's Wings Close and
  Cleaving). Their drawing names are pre-wired through `FALLBACK`.
- **Opus**, the new attacks' own drawings (each now falls back): Cherub `dart0`, `dart1`
  (crouched on its hooves, wings tight, sword low behind), `dash` (stretched), `skid`, `ways0`,
  `ways1` (the sword upright before it in both hands, the four faces lifting), `ways_hit` (all
  four breathing); Forsworn `round0`, `round1` (his back turned, the sword wound far round
  behind him, low), `round_hit` (the turn at full length), `hooks0`, `hooks1` (tearing hooks
  off his helm's ring, both fists full), `hooks_hit` (flung). The Archangel's two use drawings
  it has (`call_g`, `raise_g`, `down_hit`), with the wings' `high` and `low`.
- The Archangel's wings are the Opus cut restored (a few black masses with their eyes), not
  regrouped again into 7 to 12 shapes; its `call` casts (rain, eyes, judgement) keep the wings
  `high`, and their hands-to-breast hold reads as a hover from far off.

### For the owner's eye

- The Archangel in black: its wings now climb out of the way on the arm blows, the sword arm
  and blade read against the street; the judgement strikes as enemy-ink rays on the bone page,
  the figure never washed out.
- Its light is bone, never white. `effects.md` still says holy light is white and green; for
  the Archangel it is now bone and green.
- Its death still floods the page, now bone, not white (kept as a flood).
- The bitten flash (shared) shows each boss as a pale outline for a drawing; not changed here.
- The Forsworn's red iris is as it was, deliberately.
- The Cherub's name: the thrown sword reads well; its sweep turns the whole figure with the blade.
