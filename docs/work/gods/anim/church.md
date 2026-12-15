# Church lane I notes: the Inquisitor, the Bell of Saint Roch and the Reliquary

The first Opus lane of the boss animation pass (`boss_pass_brief.md`) for the Church: the
three street foes and the people who work them (the Bell's ringer and team, the Reliquary's
bearers). The rule is "A boss's attack" in `docs/guidance/woodcut-animation.md`; the worked
examples are `town.md`, `elites.md`, `harbour.md`, `countryside.md` and `pits.md`. The Church's
sealed three (the Cherub, the Forsworn, the Archangel) are a later lane's.

The Church does not draw with the Foundry (`bosses/*_meshes.gd`, `figure.gd`): each foe is a
`church/encounter.gd` that places its drawings itself every frame (`draw()`), cut by
`church/knife.gd` into `church/cast.gd`'s pools, all on a worker thread when the Church is
made (`schedule.gd _cut`) and printed one a frame after. So "each drawing's cut" below is the
time to cut one drawing's blocks on that thread, and the print is its upload on the main one.

## The playground

Filmable since `cb4d6e25` (`playground_church.gd`): moves `raise, strike, cast, haul, pull,
stagger, great` for the Inquisitor, `ring, toll, great` for the Bell, `bearers, blaze, great`
for the Reliquary, and `walk=<s>, bite, death` for all. Before films:
`builds/anim/pass/<kind>_before.mp4` (seed 43, no rats, god mode, framed, 1280x720, 30 fps).

## Telegraphs, measured from the code (before)

All warnings are divided by `haste()` (1 + 0.14 a pilgrimage); the numbers are a first visit.

| Foe | Attack | Warning | Mark | Damage | Then |
|---|---|---|---|---|---|
| Inquisitor | Cross (`RAISE`), two turns in three | 1.25 s (`CROSS_WARN`); a second cross 0.35 s after the first from 50 Infection or on a pilgrimage | a printed cross, arms 9.5 m, half 1.15 m, at the Lead Rat's next step | 1.0 as it lights; burns 4.2 s, 0.75 a pass (0.9 s rest); a tenth of the Colony | `REEL` 1.5 s |
| Inquisitor | Chain (`CASTING`), every third turn | 1.17 s (`CAST_AIM` 0.75 + `CAST_LOCK` 0.42; the aim locks for the last 0.42 s) | a printed lane 15 × 0.85 m | 0.5 and held: dragged 3.7 m/s to a pyre r 3.1 m 3.4 m before him; up to 6 s | missed: `REEL` 2.2 s; outrun (11.5 m) or its 3 links bitten: `OPEN` 4.6 s, the only bite window |
| Inquisitor | Pyre (the end of a haul) | the haul itself (pyre marked from the catch) | a printed ring r 3.1 m | `Impact.boom` 1.75 | `REEL` 1.6 s |
| Inquisitor | Great cross (`GREAT`) | 2.2 s (`GreatBlow.CHARGE_TIME`) | a printed cross across the whole view, half 1.45 m | 1.5 (1.0 × 1.5), burns 2.6 s | `REEL` 1.2 s |
| Bell | Toll (`WINDING`) | 1.7 s (`WIND`), then the ring runs out at 10.5 m/s from r 1.5 m (at d metres: 1.7 + (d − 1.5)/10.5 s) | the ring's preview (r 1-25 m, three gaps of half 0.42 rad) | 1.25 and a knockback 1.2; a ring 1.9 m thick; 13 % of the Colony | `HANGING` 2.8 s (+0.5 with a counter toll), the ringer open |
| Bell | Counter toll (every third toll) | 1.15 s from the first toll (`COUNTER_WAIT`), then its travel | a second preview, gaps turned by a sixth | as the toll | in `HANGING` |
| Bell | Great toll (`GREAT`) | 2.2 s | a ring across the view with one gap of half 0.44 rad; a charge ring round the cart | 1.875 (1.25 × 1.5), 1.35 m half, 16 m/s | `HANGING` 2.8 s |
| Reliquary | Blaze (`OPENING`) | 1.3 s (`WARN`) | three arms of half 0.36 rad, 16 m long, the Lead Rat in a dark | 0.75 a pass (0.9 s rest) for 5.0 s while they turn 0.46 rad/s; 15 % of the Colony | `SHUT` 0.5 s, then a 3.6 s walk |
| Reliquary | Great blaze (`GREAT`) | 2.2 s | three arms across the view, half 0.34 rad, a dark r 1.8 m under it | 1.125 (0.75 × 1.5), sweeping a third of a turn in 4.4 s | `SHUT` 0.5 s |

Floors for new attacks (no warning shorter than his shortest today for that damage):
- **Inquisitor: 1.25 s at 1.0** (the cross). The chain's 1.17 s is for 0.5.
- **Bell: 1.7 s at 1.25** (the toll).
- **Reliquary: 1.3 s at 0.75** (the blaze).

## Pass sheet

### The Inquisitor (People's figure, 22 drawings; the cross drawn into every pose)

**Cross (`RAISE` 1.25 s, then `REEL` 1.5 s).**
- Gather: **none.** The tell opens on `inq_raise0`, already lifted, and holds it 0.5 s.
- Hold: `inq_raise1` held still 0.65 s: **no boil, no growth.** The cross stays its walking size.
- The cross's face points where he faces, so from the page it is **a stick** whenever he faces across the street (the before film's raise).
- Strike: **`inq_strike` shows 0.1 s before the cross lights** (`left > 0.1`): it lands early. The second cross (0.35 s later) has no blow of its own.
- Overshoot and returns: **none.** `REEL` holds `inq_strike` 0.3 s, then **`inq_stagger1`, the kneeling drawing of his open window**, for 0.85 s: his recovery reads as the chain's bite window.

**Chain (`CASTING` 1.17 s).**
- Gather and hold: `inq_cast0` for 1.05 s, one still drawing; the chain **hangs at his belt** the whole tell.
- Strike: **`inq_cast1` (the throw) 0.12 s before it is thrown.** A missed throw is drawn as the cross's `inq_strike` (wrong drawing), then the open window's kneel.
- Haul: `inq_pull0/1` hand over hand, but out of step with the pull (0.4 of 0.75 s against the 0.5 s the Lead Rat is dragged).
- Pyre: drawn as the cross's strike and kneel.

**Open (`OPEN` 4.6 s).** `inq_stagger0` 0.35 s, then the kneel and its pair at 2.5 a second. Fine; **lacks** the landing.
**Great cross (charge 2.2 s).** `inq_raise0` 0.44 s then **`inq_raise1` held 1.76 s** with nothing growing; strike `inq_strike` 0.55 s, then the Ward's book poses through the burn. **Lacks** gather, growth, boil, overshoot, returns.
**Walk.** Four drawings at 0.75 m. Fine. **Lacks** the heel landing.
**Bitten.** A side jolt. Fine.
**Death.** The kneel and its pair alternated 1.25 s, then `fall_cone`, a penitent's flattened robe. **Not his body** and no landing.
**The figure.** The cross's whole face, both cuffs, the stole and the hood's brim are the enemy's ink: **four places**, where the brief allows the striking edge and one badge. At 40 px he reads as a black lump with a stick.

### The Bell of Saint Roch (the bell and cart in `works.gd`, the ringer `ring0-3` in `people.gd`)

**Toll (`WINDING` 1.7 s).**
- Gather: **none.** The bell eases back from its rest (`-0.82 * smoothstep(0, 0.83, t)`), so it opens on the walk's swing.
- Hold: reaches its back at 1.4 s and **is still**; the ringer's three poses follow the swing.
- Strike: **none.** At the toll the bell is at its back, and `HANGING` restarts its swing from there (`-cos`), so **it only swings forward 0.63 s after the ring has gone out.** Nothing on the cart strikes on the toll.
- Recovery (`HANGING` 2.8 s, his bite window): the ringer `ring2` then `ring3/ring2`; reads, but small.
- The ring of light is **a pure white band** with a green rim (light.gdshader LIT): a white flood across the street.

**Great toll.** The same ease back over 2.2 s with no hold or growth; the strike is set for **one tick** (`swing = 0.95`) and the next tick swings it back to the wind (`-cos`). The ring is the same white band, wider.
**The ringer.** Drawn at people's size on the back of the cart (`RINGER_AT`), under the beam: **hard to find** at the Church's distance, and the bite on him is lost against the white ring.
**Team, censers, pikes.** The team's pull cycle, the censers' whirl, the pikes' cut. Fine.
**Walk (`ROLL`).** The cart bobs and the wheels turn. Fine.
**Death.** The beam gives, the bell falls, splits and rolls. Fine; the clang's ring is white again.

### The Reliquary (the shrine in `works.gd`, the bearers `bear/heave` in `people.gd`)

**Blaze (`OPENING` 1.3 s, `BLAZING` 5 s).**
- Gather: **none.** `shrine0` (shut) held 0.95 s, then `shrine1` (half open) 0.35 s.
- Strike: `shrine2` (open, its doors burning) on the first tick of the blaze. On time; **lacks** a jolt.
- Hold through the blaze: a 0.02 rock. The arms of light are **three white wedges** over everything they cross, so **the bearers vanish under them**, and the bite on them with them.
- Recovery (`SHUT` 0.5 s): `shrine1`, no slam, no cost; the bearers go straight back to their walk.
- The bearers heave (`heave1/heave3`) the whole tell and blaze alike.
**Great blaze.** `shrine1` then `shrine2`, the same white wedges view-wide.
**Walk.** The shrine bobs and rocks, the bearers' walk. Fine.
**Death.** The shrine tips over and falls. Fine; **lacks** a landing.

## The redraw (no new behaviour)

- **Inquisitor**, his own file `church/inquisitor_meshes.gd` (new keys, so the sealed fight, the Archangel's shades and the stage film keep `people.gd`'s): his figure with the enemy's ink only in the stole (the badge) and down his cross's striking edge; cuffs and the hood's brim bone; the cross cut apart and placed in his hand turned to the page, growing through the tell. Cross: gathered low, lifted, raised high over the steeple, held shaking (1.0, 1.25, 1.5, 1.7 times), each step a jolt; slammed forward into the street on the tick the cross lights, past, a pound for the second cross, up, planted, and a cost of leaning on it. Chain: coiled, whirled over his hood in a loop that grows, wound back and held as the aim locks, flung on the tick it is thrown; hauled hand over hand in step with the drag; a miss overbalances and turns him round. Pyre: arms flung up. Open: thrown back, down on his knees with a landing. Great: the cross's tell over 2.2 s (1.15 to 2.1 times), slam, past, up, then kneeling at it while it burns. Walk with a heel landing, Ward, exhaustion, death on his own body. When he lets the cross go (the haul, his open window, the pyre) it lies along the street at his right, clear of him; in death it is flung there turning over.
- **Bell**, `church/bell_meshes.gd` (the ringer's own keys `ringer_*`; the sealed fight and the stage film keep `ring0-3`): drawing only. The toll gathers (the bell rocked forward), is hauled back past its old reach and held shaking, and **swings through on the toll** (the new `HANGING` swing starts forward), the bell shuddering as it rings. The great toll the same and its strike kept. The ringer his own drawings, larger, reaching up, hauling, hanging his weight, thrown down as it tolls, swung up off his feet on the rope in his bite window.
- **Reliquary**, `church/reliquary_meshes.gd` (`shrine_strain`, `shrine_burst`, `bearer_*`; the sealed fight keeps `shrine0-2`, `bear`, `heave`): the tell is the bearers dipping under it first (0.28 m down, a jolt), then heaving the shrine 1.6 m up over their heads and its doors straining with light at the seams, the shrine swelling to 1.12 and held shaking; the doors flung open past their hinges with a jolt on the blaze; slammed shut, and the bearers bowed under it for the cost.
- **The light** (both): `light.gd` gains `Patch.cut()`, and the shader a `cut_body` switch: the lit body is no longer poured white but cut, the street left showing between strokes of bone, with the enemy's ink round its edge and in its gouges, as the woodcut cuts light. The Bell's and the Reliquary's patches use it; the default (the Archangel's, the wards') is unchanged.

## New attacks (the masters' only; for the Astra lane, then my poses in step 4)

### The Inquisitor: "The Brand"
- **He swings the cross up in both hands and drives its foot into the street at his own feet; a cross of fire runs out of it along the four ways.** Close work: today a Lead Rat at his boots meets only a cross thrown at where it is going.
- Tell: the cross gathered low; raised over the steeple in two steps, growing (1.3, 1.6 times), up on his toes, the last held shaking.
- Strike: the foot of the cross driven down before his boots on the drawing the cross lights, his hood whipped forward, splinters of light off it; past (down on one knee), two returns.
- Marks: a printed cross centred on him, arms 7 m, half 1.15 m (his boots in its heart; the four quarters round him are safe).
- Damage 1.0; burns 2.0 s at 0.75 a pass. **Warning 1.4 s** (floor 1.25). When the Lead Rat is within 6 m at a turn, not more than once in 8 s.
- Recovery: `REEL` 1.5 s, leaning on the planted cross.
- Drawings to cut in step 4 (until then drawn on the cross's): `inq_drive0`, `inq_drive1`, `inq_drive_hold`, `inq_driven`, `inq_driven_past`.

### The Inquisitor: "The Sentence"
- **He opens his book and reads the sentence aloud; crosses come down one after another in a line to the Lead Rat.** Long work: the answer to a Lead Rat that keeps 12-20 m off.
- Tell: the book opened in his left hand, the cross held up in his right, the page turned with each cross marked; the last held, his finger on it.
- Strike: the book slammed shut on the drawing the first cross lights; a jolt as each of the others does.
- Marks: three printed crosses, arms 4.5 m, half 1.0 m, at 6, 10 and 14 m toward the Lead Rat, lighting 0.3 s apart, the first at the warning's end.
- Damage 1.0 each (the 0.9 s rest between them); burns 2.0 s. **Warning 1.4 s** for the first (1.7 s, 2.0 s for the others).
- Recovery: `REEL` 1.3 s, the book held to his chest.
- Drawings to cut (until then drawn on `inq_book0/1` and the cross's `inq_hold`, `inq_brand`): `inq_read0`, `inq_read1`, `inq_read_hold`, `inq_sentence`.

### The Bell: "The Cart Runs"
- **The team throw their weight on the shafts and the cart runs down the street at the Lead Rat, the bell swinging.**
- Tell: the team crouched to the shafts, then heaving, their backs bent flat; the cart rocked back on its wheels and held; the ringer braced on the rope.
- Strike: the cart rolls 12 m along the lane in 0.8 s from the warning's end, the team running with it, the bell flung back; it stops with a jolt and the bell swings through.
- Marks: a printed lane 13 m × 2.4 m half before the cart, toward the Lead Rat.
- Damage 1.25 and a knockback 1.5 to what the cart runs over; followers in it killed. **Warning 1.8 s** (floor 1.7). When the Lead Rat is 7-14 m off and the team is whole, one turn in three in place of a toll.
- Recovery: the team blown on their knees 1.6 s (the cart does not move); the ringer hangs as after a toll (`HANGING`, open).
- Drawings to cut (until then the team's `pull%d` and the ringer's): `pull_brace`, `pull_heave0`, `pull_heave1`, `pull_run0`, `pull_run1`, `pull_spent`.

### The Bell: "The Knell"
- **The ringer hauls the bell right over the top of its beam; it comes round and tolls once, so close that the street round the cart shakes.** Close work: today a Lead Rat beside the cart is only in the toll's first metres.
- Tell: the ringer's toll tell, longer and further: the bell hauled up past level (the mouth to the sky), held shaking at the top.
- Strike: the bell comes over and tolls on the drawing the round bites; the ringer flung down; the cart lifted off its wheels.
- Marks: a ring round the cart, inner 2.2 m, outer 6.5 m (the cart's bed is safe).
- Damage 1.25 and a knockback 1.2; followers in it killed. **Warning 1.8 s.** When the Lead Rat is within 6 m at a turn, not more than once in 8 s.
- Recovery: `HANGING` 2.8 s, the ringer open.
- Drawings to cut (until then the toll's): `ringer_over`, `ringer_over_hold`; the bell is the same drawing turned (`swing` to -2.4).

### The Reliquary: "The Saint's Hand"
- **The saint's arm on the roof takes up one of his own bones and flings it at the Lead Rat; it burns where it lands.**
- Tell: the shrine heaved up, the arm drawn back over the roof with the bone in its fingers, held shaking.
- Strike: flung on the drawing it leaves the hand (at 0.55 of the warning); the bone (token `relic`, 1.8 times) flies to land as the warning ends; the arm past.
- Marks: a ring r 2.4 m at the Lead Rat's spot.
- Damage 0.75, then a round of light r 2.4 burning 2.0 s (0.75 a pass). **Warning 1.4 s** (floor 1.3). One turn in three when the Lead Rat is 8-16 m off.
- Recovery: `SHUT` 0.8 s.
- Drawings to cut (until then the shrine's `shrine_strain` and `shrine_burst`): `shrine_cock`, `shrine_fling`.

### The Reliquary: "Set Down"
- **The bearers drop the shrine on the street with all its weight; the stones jump round it.** Close work for a Lead Rat that has come in under the arms.
- Tell: the shrine heaved up over their heads (higher than the blaze's), held shaking.
- Strike: dropped on the drawing the ring bites, the bearers thrown to their knees, the shrine bounced and settled; two returns as they take the poles again.
- Marks: a ring round the shrine, inner 2.0 m, outer 5.0 m.
- Damage 0.75 and a knockback 1.0; followers in it killed. **Warning 1.4 s.** When the Lead Rat is within 5 m at a walk turn, not more than once in 8 s.
- Recovery: 1.5 s, the bearers on their knees taking up the poles (they may be bitten as always).
- Drawings to cut (until then the blaze's `bearer_lift0/1` and `bearer_sag`): `bearer_drop`, `bearer_up`; the shrine drawn as now with a squash.

## Behaviour spec for the Astra lane

Pose keys are what `inquisitor_meshes.gd drawing()`, `bell_meshes.gd` and `reliquary_meshes.gd`
are asked; their `STAND_IN` maps every key not yet cut to one that is, so a new action is
drawn from the day it is played.

1. `church/inquisitor.gd`
   - "The Brand": a state `BRAND`; `left = 1.4 / haste()`; a `PrintedMark` `Light.CROSS` centred on `position`, arms 7 m, half 1.15 m, warned through the tell, its `danger()` zones as `_cross_zones`; at its end light it as `_step_crosses` does (1.0 to the Lead Rat, `knockback_rats_in_circle`, four spears, `shake(0.4)`), burn 2.0 s at 0.75 a pass; then `_reel(1.5, "brand")`. When the Lead Rat is within 6 m at a turn and none in the last 8 s. Drawn by `Meshes.drawing("drive", since, length, ...)`, then `"brand"`'s reel as the cross's.
   - "The Sentence": a state `SENTENCE`; `left = 1.4 / haste()`; three `cross_at` (arms 4.5, half 1.0) at 6, 10, 14 m toward the Lead Rat, `when` = left, left + 0.3, left + 0.6; `_reel(1.3, "sentence")` when the first lights. One turn in three when the Lead Rat is over 12 m off, in place of a cross. Drawn by `drawing("read", ...)`, then `"sentence"`.
   - Both: the Ward (`PRAY`) and the raid hold them as they hold `RAISE` (`hush`, `raid_pose`).
2. `church/bell.gd`
   - "The Cart Runs": a state `RUNNING`; `left = 1.8 / haste()`; a `PrintedMark` `Light.LANE` 13 × 2.4 m from the cart's front toward the Lead Rat; at its end move the cart 12 m along it over 0.8 s (`position`, `rolled`), hit 1.25 and `knockback(1.5)` what it crosses, kill followers in it, `shake(0.6)` at the stop; then `HANGING` with `left = HANGS`. When the Lead Rat is 7-14 m off and four of the team live, one turn in three in place of `_wind`. The team drawn `pull_brace` / `pull_heave%d` through the tell, `pull_run%d` while it runs, `pull_spent` after.
   - "The Knell": a state `KNELL`; `left = 1.8 / haste()`; a ring mark (inner 2.2, outer 6.5) round the cart (`light.open(Light.RING, ..., Vector2(4.35, 2.15))`, `cut()`); at its end hit 1.25 and `knockback(1.2)` in it, kill followers, `GameFeel.hitstop` only if the Lead Rat is hit; then `HANGING`. `swing` from 0 to -2.4 through the tell and +0.94 on the strike. When the Lead Rat is within 6 m at a turn, not more than once in 8 s.
   - The playground moves `run`, `knell`.
3. `church/reliquary.gd`
   - "The Saint's Hand": a state `HAND`; `left = 1.4 / haste()`; a ring r 2.4 at the Lead Rat (`light.open(Light.ROUND, ...)`, `cut()`); at 0.55 of it `church.bits.toss("relic", ...)` from the roof's hand (`position + (0, 2.05 + 2.6, 0) * BIG` turned) at 1.8 times, landing on the ring as it ends; hit 0.75, a round of light burning 2.0 s; `SHUT` 0.8 s. One turn in three when the Lead Rat is 8-16 m off and two poles are held.
   - "Set Down": a state `SETDOWN`; `left = 1.4 / haste()`; a ring (inner 2.0, outer 5.0) round the shrine; at its end hit 0.75, `knockback(1.0)`, kill followers, `InkEffects.play(&"stomp")`; the bearers' 1.5 s on their knees (`SHUT` 1.5). When the Lead Rat is within 5 m at a walk turn, not more than once in 8 s.
   - The playground moves `hand`, `setdown`.
4. `church/great_blow.gd` (shared): its `impact_cue()` stops the game (`GameFeel.hitstop`) on every great blow's strike; the brief keeps hitstop for a blow that hits the Lead Rat. Move the hitstop to `burn()` where `hit_lead` is set.
5. `church/encounter.gd` (shared): `burst()`'s flash is a white `Light.ROUND`; give it `cut()` when the sealed lane agrees (it is every Church foe's death).
6. Checks: the headless playground of every new move, and a check that no telegraph above got shorter (`tests/boss_review.gd` "Church blows on their drawings" asks the new actions' first drawings and the drawing as each lands).

## Handover (Church lane I, 2026-12-15)

Steps 1 to 4 of the lane are done: notes, the redraw of everything that needs no new behaviour,
the after films reviewed, the checks. The new attacks' behaviour is the Astra lane's (spec
above); cutting their own drawings is a later Opus step.

### Commits (`gods-church1`, from gods `13616338`)

| Commit | What |
|---|---|
| `8bf91904` | These notes: pass sheet, telegraphs, six new attacks, Astra's spec |
| `951b808e` | The street foes' light cut, not poured (`light.gd` `Patch.cut()`, `light.gdshader` `cut_body`) |
| `215f25fc` | The Inquisitor redrawn (`inquisitor_meshes.gd`, `inquisitor.gd`, registered in `schedule.gd`) |
| `fb3ab13a` | The Bell redrawn (`bell_meshes.gd`, `bell.gd`, registered in `schedule.gd`) |
| `3a6cb7e2` | The Reliquary redrawn (`reliquary_meshes.gd`, `reliquary.gd`, registered in `schedule.gd`) |
| `fdb15149` | Checks: "Church blows on their drawings" and "Church drawings within their budget" (`tests/boss_review.gd`, `tests/church_cuts.gd`) |
| `063e6eac` | After the first film: the chain's whirl turned to the page, the dropped and flung cross laid beside him; the shrine heaved higher, swelling, burst harder |

Shared files, small and named:
- `church/schedule.gd`: preloads `InquisitorMeshes`, `BellMeshes`, `ReliquaryMeshes`; merges their `list()` in `_cut`; `_street_slots(key)` asks their `slots()` before `Works.SLOTS` in `_print`.
- `church/light.gd`: `Patch.cut()` sets `white` to bone and `cut_body` to 1; `open()` resets both (its materials are pooled, and shared with the wards, the Archangel and the eyes).
- `shaders/church/light.gdshader`: `uniform float cut_body` (default 0); in `LIT`, outside `JUDGE`, the body is kept only in strokes of bone laid along the light's way (rays out of a cone, across a ring's band, down a lane) and in the enemy ink of its rim and gouges. Unset, every other light is as it was.
- `tests/boss_review.gd`: `church_blows()` and the two checks.
- No other shared file. `people.gd` and `works.gd` are untouched: the sealed fights, the Archangel's shades and the stage film keep their drawings.

### What changed, by boss
- **The Inquisitor.** His own body (`inquisitor_meshes.gd`, 37 drawings and the cross): a steeple hood with a bone brim, the cape's folds in bone, the enemy's ink only in the stole and down the cross's striking edges. The cross is cut apart and held turned to the page, so it is never a stick. Cross: gathered low (jolt), lifted 1.25, raised over the steeple 1.5, held shaking 1.7 times his walking cross; driven into the street on the tick it lights (squash), past, a pound per cross still to light, up, planted, leaning on it. Chain: coiled (jolt), whirled round his hood in a growing ring turned to the page, wound back as the aim locks and held shaking, flung on the tick it is thrown; hauled hand over hand in step with the drag (0.5 s of 0.75); a miss flings, overbalances and turns him round. Pyre: arms flung up. Open window: thrown back, down on his knees with a squash, rocking; the cross lies along the street beside him. Great: the cross's tell over 2.2 s (up to 1.96 times), slammed (2.1 times), then kneeling at it while it burns. Walk with a heel squash. Death: reeled, knees, collapse shaking, fallen; the cross flung turning over to lie beside him.
- **The Bell.** The toll's tell: the bell rocked forward (the gather), hauled back in two jolting steps past its old reach (-1.05 against -0.82), held shaking; **on the tick it tolls it is at its fore reach and swings through** (it used to start from the back and come forward 0.63 s late), squashed as it is struck and shuddering 0.7 s as it rings. The great toll the same (to -1.15, struck at +1.15), its strike a full swing instead of one tick. The ringer his own (`bell_meshes.gd`, `ringer_*`), 1.35 times the Church's people, a taller crooked cone: up on his toes, hauling, down on his knees held shaking, thrown flat as it tolls, then hanging off the boards on the rope, kicking (his bite window). Hitstop only when a ring hits the Lead Rat (it was every toll). The rings, the toll's preview and the clang are cut light.
- **The Reliquary.** The blaze's tell: the bearers dip under it (0.28 m, a jolt), heave it 1.6 m up over their heads, and hold it there shaking while it swells to 1.12 and its doorways show bone at the seams (`shrine_strain`); **on the tick it blazes** the doors are torn open with long rays (`shrine_burst`, a hard squash, thrown 0.3 m higher), then burning held up while the bearers strain; as it shuts it is slammed down on their shoulders and they sag. The arms of light are cut, so the bearers stay black figures on the street under them.

### Telegraphs before and after
No warning changed length; what changed is what is drawn in it and on its blow.

| Foe | Attack | Warning before / after | Blow drawn before | Blow drawn after |
|---|---|---|---|---|
| Inquisitor | Cross | 1.25 / 1.25 s | 0.1 s early (`inq_strike` at `left` 0.1) | on the tick it lights (`inq_brand`) |
| Inquisitor | Chain | 1.17 / 1.17 s | 0.12 s early (`inq_cast1`) | on the tick it is thrown (`inq_fling`) |
| Inquisitor | Great cross | 2.2 / 2.2 s | on time, no gather or growth | on time, gathered, grown, slammed |
| Bell | Toll | 1.7 / 1.7 s (+ the ring's travel) | none: the swing came 0.63 s late | on the tick it tolls (fore reach, struck squash, ringer thrown down) |
| Bell | Counter toll | 1.15 / 1.15 s | none | as the toll |
| Bell | Great toll | 2.2 / 2.2 s | one tick | a full swing from the strike |
| Reliquary | Blaze | 1.3 / 1.3 s | on time (`shrine2`), no jolt | on the tick (`shrine_burst`, squash) |
| Reliquary | Great blaze | 2.2 / 2.2 s | on time, no jolt | on the tick, as the blaze |

### Checks (final code, `063e6eac`)
- `-Check run_checks`: `CHECKS_QUICK checks=138 failures=0`.
- `--endless-check --seed=43`: `ENDLESS_FLOW checks=357 failed=0`.
- `--endless-check --boss-review --seed=43`: `BOSS_REVIEW checks=216 failed=0`, with `CHURCH blows ["raise:inq_gather:false:inq_brand", "great:inq_gather:false:inq_brand", "cast:inq_coil:false:inq_fling", "toll:ringer_reach:true:false:true:ringer_drop:true", "toll:ringer_reach:true:false:true:ringer_drop:true", "blaze:shrine0:true:false:shrine_burst"]` (first drawing, strike shown early, drawing on the blow) and `CHURCH CUTS PASS over=0`.
- `--endless-check --church-check --seed=43`: `ENDLESS_CHURCH checks=6 failed=0`.
- Playground, headless, every move: Inquisitor `raise,strike,cast,haul,pull,stagger,great,walk=2,bite,death` `PLAYGROUND PASS reason=limit age=40.02`; Bell `ring,toll,great,walk=2,bite,death` `PLAYGROUND PASS reason=limit age=42.02`; Reliquary `bearers,blaze,great,walk=2,bite,death` `PLAYGROUND PASS reason=limit age=34.02`. Each was also run drawn on the hidden desktop with no script error.

### Films (the before films' takes: seed 43, no rats, god mode, framed, 1280x720, 30 fps)
`builds/anim/pass/<kind>_after.mp4` with its `PLAYGROUND` lines in `<kind>_after.txt`, and contact sheets `builds/pv/<kind>_after_NN_<move>.jpg`; the before films beside them. Frames deleted.
- Inquisitor (1050 frames): raise 1 (gather on frame 1, driven down as the cross lights at 38), strike 35, cast 121, haul 157 (flung on 157), pull 163, stagger 172, great 509 (held 540-575, slammed at 576), walk=2 690, bite 751, death 769.
- Bell (1110 frames): ring 1 (rocked forward 1-5, hauled back in two steps 6-31, held shaking 31-51, swung through at 52), toll 155, great 489 (struck near 555), walk=2 722, bite 783 (the ringer flashes on the cart), death 801.
- Reliquary (870 frames): bearers 1, blaze 62 (dip 62-67, heave to 78, held swelling to 100, burst at 101), great 267 (burst near 333), walk=2 481, bite 542, death 560.

### Budgets (each drawing built, prepared and made into its mesh, best of three, headless)
| Foe | Drawings | Most triangles | Worst cut |
|---|---|---|---|
| Inquisitor | 37 and the cross | 1982 (`inq_book0`) | 6.28 ms (`inq_coil`) |
| Bell's ringer | 8 | 1853 (`ringer_haul`) | 5.86 ms (`ringer_down`) |
| Reliquary | 7 | 2400 (`shrine_strain`) | 9.39 ms (`shrine_strain`) |
| Old drawings, for the record (made only) | 39 | 3452 (`shrine_ward`) | 4.01 ms |

All are cut on the Church's worker thread when the Church is made and uploaded one a frame before it arrives; none is cut on first sight.

### What is left
- **The six new attacks**: behaviour for the Astra lane (spec above, with their playground moves); their drawings are pre-wired through each file's `STAND_IN`. Then an Opus step cuts: `inq_drive0`, `inq_drive1`, `inq_drive_hold`, `inq_driven`, `inq_driven_past`, `inq_read0`, `inq_read1`, `inq_read_hold`, `inq_sentence`; `pull_brace`, `pull_heave0`, `pull_heave1`, `pull_run0`, `pull_run1`, `pull_spent`, `ringer_over`, `ringer_over_hold`; `shrine_cock`, `shrine_fling`, `bearer_drop`, `bearer_up`.
- **Shared, not mine to change** (Astra spec 4 and 5): `great_blow.gd` still stops the game on every great blow's strike; `encounter.gd`'s death `burst()` is still a white flood with a teal rim on every Church death (seen in all three films).
- **The sealed fights** (`inquisitor_sealed.gd`, `bell_sealed.gd`, `reliquary_sealed.gd`) still draw `people.gd`'s and `works.gd`'s old keys, as do the Archangel's shades and the stage film. Moving them to the new files is a small change for the sealed lane.
- The bell and the cart are `works.gd`'s drawings, unchanged; so are the team, the censers and the pikes.

### For the owner's eye
- **The cut light.** The Bell's rings and the Reliquary's arms are now bone strokes with the street between, ink round the edge, instead of white floods. They read as danger in every film, but they are a new look for the Church's light; the Archangel's and the wards' are unchanged beside them.
- **The size of the Inquisitor's cross** in the hold (1.7 times, near 2 in the great): exaggerated to the reach; in the great's hold it reaches the top of the framed view, and its slam (frame 576) lays it across the whole mark.
- **The ringer** reads on the cart in his window and when bitten, but crouched in the toll's tell he is behind the bell and its frame: the tell is the bell's.
- **The bell's swing** goes back toward the team and tolls over the cart's tail, the way the old swing ran.

## Handover (Church lane I, step 4: the six new attacks' own drawings, 2026-12-15)

Every key the six attacks asked for is cut, and no move falls back: the `STAND_IN` tables of
`inquisitor_meshes.gd`, `bell_meshes.gd` and `reliquary_meshes.gd` are empty, and `bell.gd`'s
`TEAM_STAND_IN` is gone. The sealed fights draw the new files. Both owner's-eye fixes are in.
Timing was set by eye in the playground (`--playground-frame`) and filmed with few rats. No
warning, mark, damage, reach or behaviour timing changed: only what is drawn, and where.

### Commits (`gods-church4`, from gods `82c376d2`)

| Commit | What |
|---|---|
| `c2531717` | The Inquisitor's Brand: `inq_drive0/1/_hold`, `inq_driven`, `inq_driven_past` (and `_rise`, `_lean`); a cross with a `foot` stands where it was driven |
| `961c6670` | The Inquisitor's Sentence: `inq_read0/1/_hold`, `inq_sentence`, `inq_clasp`, and his book (`inq_tome_open/turn/shut`) |
| `57d79bca` | The held cross kept on the page (`ROOF`): the great cross's hold stays in the framed view |
| `a2c67aad` | The Bell's Cart Runs: the team's own drawings (`pull_brace`, `pull_heave0/1`, `pull_run0/1`, `pull_spent`) |
| `32075e5d` | The Bell's Knell (`ringer_over`, `ringer_over_heave`, `ringer_over_hold`), and the ringer out from behind the bell |
| `9b061812` | The Reliquary's Set Down: `bearer_hoist`, `bearer_drop`, `bearer_up` |
| `fedce721` | The Reliquary's Saint's Hand: the shrine without its arm (`shrine_cock`, `shrine_fling`) and the saint's throwing arm apart (`shrine_arm_cock`, `shrine_arm_fling`), turned to where it throws |
| `54214cc2` | The sealed Inquisitor, Bell and Reliquary drawn on the street foes' drawings |
| `dffcc3bc` | "Church drawings within their budget" measures the book, the team and the arm |
| `e17a7cbb` | After the film: the cocked relic held by its end (it read as a head) |

Files: the three `*_meshes.gd`, `inquisitor.gd`, `bell.gd`, `reliquary.gd`, the three
`*_sealed.gd`, `tests/church_cuts.gd`. No shared file was touched.

### What each reads as at contact
- **Brand.** Tell (1.4 s): the cross stood up before him and gathered low (a jolt), hoisted to
  his chin, then heaved over the steeple foot first and held shaking. On the tick it lights,
  `inq_driven`: its foot rammed into the street before his boots, him lunging over it with his
  knees given and a hit squash. The cross stands where it was driven and is drawn 1.6 times
  there (a planted cross is not trimmed by the roof), so it jumps from the hoist's size as it
  goes in. Then down on one knee past it, up, and leaning his weight on it until he walks.
- **Sentence.** Tell (1.4 s): the book opened on his left hand (a jolt), a leaf turned with each
  of the three crosses, then thrust out at the Lead Rat with the cross high, shaking. On the
  tick the first cross lights, `inq_sentence`: a lunge with the book slammed shut and flung
  down at the mark and the cross tipped forward, with a hit squash and a jolt for each other
  cross. Then the book clasped to his chest.
- **Cart Runs.** Tell: the team crouched to the ropes with a shoulder in (`pull_brace`), then
  heaving with their backs flat along the ground, one leg and then the other driving. While it
  runs they take long strides, the rope over the shoulder and the other arm thrown back. At
  the stop they are down on their knees, blown, the rope let go.
- **Knell.** Tell: the ringer stretched up the rope on his toes as the bell is rocked (a jolt),
  heaving it down with his weight thrown back, then hanging off it all but sitting on the air
  while the bell is held over its beam, shaking. On the strike the bell swings through and he
  is thrown down (`ringer_drop`, lane I's).
- **Saint's Hand.** Tell: the shrine is heaved as for the blaze with the saint's arm bent back
  over the roof, a thigh bone in its fist bound in the Church's ink. On the tick it throws,
  `shrine_fling`: the arm thrown out at the street, the hand flung open with the fingers
  splayed and the wound in the palm. It goes back to the blessing as the shrine is slammed
  down.
- **Set Down.** Tell: the bearers up on their toes with their arms locked straight, the shrine
  heaved higher than for the blaze (`bearer_hoist`). On the tick: the shrine slammed to the
  street with a hit squash and a bounce, the bearers thrown to their knees with their hands
  flung off the poles (`bearer_drop`). Then crouched to the poles (`bearer_up`) and braced under
  it as it comes back to their shoulders.

### The owner's eye
- **The great cross** stays under the HUD through its hold. In the film its top is at about 150
  to 190 px of 720. The fix is a roof on every held cross (`ROOF`, 4.6 of his heights above his
  feet), so the other held crosses are trimmed too; see below.
- **The ringer** hauls the toll's and the Knell's tells out at the rail, on the side of the cart
  the page is seen from, turned to the rope (`bell_meshes.gd` `OUT_AT`, `OUT`, `out_at()`).
  The toll's held haul now leans back off the rope instead of crouching. His cone hood and
  mantle stand clear of the bell in both tells (`bell_new` frames 62-112 and 398-450). He goes
  back to his post when the bell is struck, and he hangs there in his bite window.

### Films (seed 43, 8 rats, god mode, framed on each master, 1280x720, 30 fps)
`builds/anim/pass/<tag>.mp4`, with their `PLAYGROUND` lines in `<tag>.txt`. The contact sheets
are `builds/pv/<tag>_NN_<move>.jpg`. Frames are deleted.
- `inquisitor_new` (720 frames). Brand at 61: hoisted at 71, held 79-101, driven at 103.
  Sentence at 149: the book thrust out at 180, slammed at 191. Great at 230: held 270-295 under
  the HUD, slammed at 296. Then brand at 411, sentence at 498 and death at 579.
- `bell_new` (1150 frames). Toll at 61, struck at about 113. Run at 215, off at about 269.
  Knell at 396, struck at about 451. Then run at 558, knell at 739 and death at 896.
- `reliquary_new` (720 frames, refilmed after the fist). Hand at 61: cocked 61-85, flung at
  86. Set down at 127: hoisted 140-168, dropped at about 169. Then hand at 215, set down
  at 281 and death at 368.
- The sealed fights, shot rendered every 0.5 s (`--church=<kind>_end --film-every=0.5`, 45 s):
  `builds/pv/sealed_inquisitor_end.jpg`, `sealed_bell_end.jpg`, `sealed_reliquary_end.jpg`.
  Each is drawn on the new figures, with no script error.

### Checks (final code, `e17a7cbb`)
- `-Check run_checks`: `CHECKS_QUICK checks=138 failures=0`.
- `--endless-check --seed=43`: `ENDLESS_FLOW checks=357 failed=0` (it fights all three sealed foes).
- `--endless-check --boss-review --seed=43`: `BOSS_REVIEW checks=262 failed=0`. Each new move
  opens and lands on its own drawing: `brand inq_drive0 -> inq_driven`,
  `sentence inq_read0 -> inq_sentence`, `knell ringer_over -> ringer_drop`,
  `run pull_brace -> pull_run0`, `setdown bearer_brace0 -> bearer_drop`,
  `hand shrine_cock -> shrine_fling`. Lane I's `CHURCH blows` are unchanged, and
  `CHURCH CUTS PASS over=0`.
- `--endless-check --church-check --seed=43`: `ENDLESS_CHURCH checks=6 failed=0`.
- `--endless-check --area=abbey --church-check --seed=43`: `ENDLESS_CHURCH checks=6 failed=0`.
- Playground, headless, every move, old and new: `PLAYGROUND PASS reason=limit age=120.02` for
  each of:
  - Inquisitor: `raise,strike,cast,haul,pull,stagger,brand,sentence,great,walk=2,bite,death`
  - Bell: `ring,toll,run,knell,great,walk=2,bite,death`
  - Reliquary: `bearers,blaze,hand,setdown,great,walk=2,bite,death`

### Budgets
Each drawing is built, prepared and made into its mesh, best of three, headless
(`church_cuts.gd`):

| Master | Drawings | Most triangles | Worst cut |
|---|---|---|---|
| Inquisitor (with the cross and the book) | 53 | 1982 (`inq_book0`) | 6.65 ms (`inq_rise`) |
| Bell's ringer and team | 17 | 1853 (`ringer_haul`) | 6.32 ms (`ringer_wait0`) |
| Reliquary (shrines, arms, bearers) | 13 | 2400 (`shrine_strain`) | 9.77 ms (`shrine_strain`) |

All are cut on the Church's worker thread and uploaded before the foe arrives.

Shares in the previewer's flat print, inside the figure, averaged over four yaws:
- **Inquisitor's new drawings:** black 60-65 %, bone 31-35 %, no grey, enemy ink 2-9 % (the
  cross's edges; lane I's `inq_lean` is 8.9 %).
- **The ringer's:** black 46-51 %, enemy ink 15-18 %.
- **The team's:** black 36-43 %, ink 20-29 %.
- **Why the ringer and team run high:** that ink is the Church's cone hood and mantle, the same
  as people.gd's team and lane I's ringer (`ringer_drop` 21.8 %).
- **The bearers:** black 42-58 %, no ink (lane I's `bearer_brace0` is 46 %).
- **The shrine with its arm:** black 55 %, ink 8 %.

### For Astra (behaviour; nothing here was changed)
- **The relic is tossed from above the roof's middle** (`position + turn * (0, 4.65, 0) * BIG`).
  The flung hand is drawn out toward the throw, about 4 m from there at the shrine's size. To
  leave from the drawn hand, the toss would start at `Meshes.ROOT` plus the fling's hand,
  turned by the same aim `draw()` uses toward `_patch.at`. In `reliquary_new` frames 86-87 the
  relic shows over the roof while the hand is out to the left.
- **The ringer can be bitten slightly off his drawing.** He is drawn out at the rail only while
  he cannot be bitten. For the first drawings after a toll (`ringer_drop`, thrown back in) he
  is still drawn 0.45 of the way out, about 1 m from his post. The bite point
  (`_out((0, 0, RINGER_AT.z))`) is at the post. If that matters, the bite point can follow
  `BellMeshes.out_at(key, side)`.
- **No pose needed a timing change.**

### For the owner's eye
- **The roof on held crosses.** It trims every held cross whose top would pass 4.6 of his
  heights, not only the great's. Facing the page, the raise's hold is drawn about 1.0 times
  instead of 1.7, and the Brand's hoist 1.0-1.14 instead of 1.6. The Brand's cross then jumps
  to 1.6 as it is driven, which reads as the impact. A roof of 5.0 would let the raise's hold
  grow only to about 1.2 facing the page. The full 1.7 needs about 6.1, and that reaches the top
  of the framed view again. The other way is a hold that carries the cross lower.
- **The ringer's body.** At the rail his cone and mantle read clear of the bell, but his body
  below the mantle prints into the cart's black. In the toll's film the cone prints grey.
- **The Sentence's slammed book** is a black slab with a bone cross, on a black sleeve. The slam
  reads from the lunge, and from the pages going from bone to black, more than from the book.
- **The cocked fist and bone** read as a club held back at film size, but small. The shrine's
  side lay in the page's shadow in this film, so they print grey there.
- **Still open from lane I, not mine:** `great_blow.gd`'s stop on every great blow, and
  `encounter.gd`'s white death burst.

---

# Church lane II: the Cherub, the Forsworn and the Archangel

Written beside lane I in its own worktree; its sections follow in full.

## Church lane II notes: the Cherub, the Forsworn and the Archangel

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

## Handover (Church lane II, step 4: the sealed three's new attacks drawn, and the Archangel's wings, 2026-12-15)

The Opus drawing lane, on branch `gods-church24` from `gods` 97a9e8e8. Astra built the six
new attacks' behaviour on stand-in drawings (`docs/work/gods/church2_handover.md`). This lane
drew those attacks, regrouped the Archangel's wings, gave its `call` a summoning pose and cut
its death light. Astra's warnings, marks, damage and reach are untouched; no timer was changed.
No `FALLBACK` is left: `cherub_meshes.gd` and `forsworn_meshes.gd` both have `FALLBACK := {}`.

### Commits

| Commit | What |
|---|---|
| `840e4d88` | The Cherub's Ran and Returned: `dart0`, `dart1`, `dash`, `skid`; the legs take their feet and hooves from the drawing |
| `b911c6ae` | The Cherub's Four Ways: `ways0`, `ways1`, `ways_hit`; every face cut with an open "roar" mouth for the breath; the body drawn square to the page |
| `d00628ca` | The Forsworn's Champion's Round: `round0`, `round1`, `round_hit` |
| `9a8cab98` | The Forsworn's Hooks: `hooks0`, `hooks1`, `hooks_hit`; fistfuls of hooks, his ring torn to stubs |
| `313f7c9d` | The Archangel's wings regrouped: twelve large black shapes, three cuts |
| `3b9938bc` | The Archangel's death light cut as the street foes' is, no flood |
| `5c6b9e3c` | The Archangel's call: arms thrown up, the wings going up with them |
| `07885157` | The Forsworn's Hooks held toward the page, not aimed (after the film) |
| this one | this handover |

`tests/boss_review.gd` moves with the attacks: `sealed_blows()` expects `dart0`, `dash`, `ways0`,
`ways_hit`, `round0`, `round_hit`, `hooks0`, `hooks_hit`. `sealed_turns()` expects the strike
drawings `dash`, `ways_hit`, `round_hit` and `hooks_hit`, and expects the round still on
`round_hit` when its seal opens. Before, the round was on `wrench` at that point; at 0.31 s into
the turn the drawing is now the full-length turn, and `cut2` and then `wrench` follow it.

### How each reads at contact (final films)

**The Cherub** (`bosses/cherub_meshes.gd`, `church/cherub_sealed.gd`, `church/cherub_cast.gd`).
- *Ran and Returned.* `dart0`: set low on its hooves along its lane like a runner, wings shut
  flat down its back, left hand on the stones, sword trailed low behind with its point at the
  street. It holds on `dart1`, lower and wound further, and shakes. `dash`: the whole figure is
  stretched the length of the lane, hooves flung out behind, sword thrust out ahead like a lance
  and every wing streaming back. It is drawn out along the lane on its first two drawings
  (squash 0.86/0.92/1.24, then 0.94/0.97/1.1). `skid`: at the far end it brakes back on its heels
  with hooves dug in, sword point driven into the stones and wings flung forward, squashed on
  its first drawing. The return runs on `dash` again and lowers to `land0`/`land1`, then `bow`.
  Film frames 1130-1176 show the set, 1182 the dash, 1190-1210 the skid and 1220 the return.
- *Four Ways.* `ways0`: it rears with the sword raised over the four faces in both hands, point
  to the sky, and its upper wings standing. It holds on `ways1`, higher on the tips of its hooves,
  swelling up to 5 % as the breath comes, and shakes. `ways_hit`: the sword is driven down into
  the stones before it and the four wings are flung flat to the quarters in an X. Each face
  breathes down its own way, mouth open on the enemy's ink: the man, ox and eagle now have a
  "roar" face like the lion's. The body is drawn turned to the lane nearest the page
  (`cherub_sealed.gd _ways_drawn_yaw`), so the X is never seen edge on (the first take showed it
  side on). The faces still look down their own ways. Frames 1806-1851 are the hold, 1854-1888
  the first breath and 1930 the second.

**The Forsworn** (`bosses/forsworn_meshes.gd`, `church/forsworn_sealed.gd`).
- *Champion's Round.* `round0`: with its back to the Lead Rat, it coils down on its right side
  with both fists on the grip low behind the hip and the blade laid back along the street. It
  holds on `round1`, lower and wound further, and shakes. `round_hit`: it turns with the sword at
  full length and both arms out after the blade, leaning back against it. That drawing is held
  for the turn's four drawings. The blade then bites (`cut2`) and is wrenched out (`wrench`). The
  sword socket is kept, and `round_hit` is drawn aimed. Frames 290-330 are the coil, 340-346 the
  turn, 348 the bite, then the kneel.
- *Hooks.* `hooks0`: both fists up behind the helm on its ring, gripping the hooks. `hooks1`:
  the hooks are torn out, three fanned in each fist, with the enemy's ink on points and barbs
  and the chain ends hanging. They are held up wide over the shoulders while the ring is left in
  bright stubs, shaking. `hooks_hit`: a lunge with both fists flung wide; the chains run from the
  fists to the hooks the kit throws, held straining until the haul. The fist sockets are where
  the chains are drawn from. `hooks0` and `hooks1` now face the page within its shoulder, so both
  fans read; `hooks_hit` is aimed. Frames 960-996 are the hold and 998-1020 the lunge with the
  chains out.

**The Archangel** (`church/wings.gd`, `church/seraph.gd`, `church/archangel.gd`).
- *Wings, regrouped (no lace).* All six wings are twelve large black shapes. Each great wing is
  one shape for its black arm with the mass over the blade roots, plus three broad dagged blades,
  none as long as the next. Each small upper and lower wing is a single broad blade. There are
  three bone cuts in all: the right arm's forearm, the left arm's hand, and one long sliver down
  the right wing's longest blade (`feather9`). The other bones are black (`pinion_dark`). Each
  great wing has one eye, the right's larger, where there were two. The wing keys, including
  `high`, `low` and `lift`, are as they were, and the arm blows still lift the wings out of the
  way. The stage film's wings come from the same `Wings.mass()`.
- *Call.* `call` throws both arms up over the head, claws open either side of the sword hanging
  there, leaning back. While the call is held (rain, eyes, judgement), the great wings go up with
  the arms (`lift`) and the small upper wings open out of their way (`archangel.gd CALL_KEYS`).
  From far off it is now a great V reaching up, not the level hover it was. On the strike,
  `call_hit` flings the arms out wide and down, bowed, and the wings come down again. The gather
  `call_g` is unchanged. The Wings Close keeps its wings high, then low. Frames 650 (rain), 940
  (eyes) and 1050-1100 (judgement) show the V.
- *Death.* The page no longer floods. At 3.3 s into the fall, a round light cut as the street
  three's (`Patch.cut()`: bone strokes with the street between them, ink round the edge) breaks
  out from under it. It widens by drawings from 3 m to 12 m until the burst at 4.1 s, as before.
  The hitstop and timings are unchanged; the blank page (`blank`, `plane.set_blank`) is gone.
  Frames 2398-2416 show the light and 2422 the burst.

### Films (seed 43, `--rats=8`, `--playground-frame`, `--playground-no-intro`, 1280x720, 30 fps)

The films are `builds/anim/pass/cherub_new.mp4`, `forsworn_new.mp4` and `archangel_new.mp4`,
each with its `.txt` and `.log`. Per-move contact sheets are `builds/pv/<boss>_new_NN_<move>.jpg`.
Frames have been deleted. The moves are Astra's full lists, old and new.

- **Cherub** (2820 frames): plough 73, roar 429, rise 766, stoop 889, dart 1094, sweep 1411,
  name 1514, ways 1806, walk 2261, bite 2322, death 2340.
- **Forsworn** (1950 frames): drag 85, cut 225, round 284, plant 384, split 796, gaze 838,
  hooks 950, reach 1057, walk 1345, bite 1405, death 1423.
- **Archangel** (3240 frames): sweep 133, fan 235, cross 338, rain 603, wheel 688, eyes 925,
  judge 1019, eyeline 1170, close 1281, field 1374, fan2 1489, star 1586, sweep2 1682,
  wheel_eyes 1785, tempest 1998, cleave 2125, walk 2215, bite 2276, death 2294.

No film printed a script error.

### Checks (final code, hidden desktop, headless)

All ran on the final code, one at a time through `tests/run_tests.ps1 -LockWaitSeconds 600`.
Logs are in `builds/test-runs/<run>/<check>/godot.log`. No run printed a script error.

| Check | Run | Result line |
|---|---|---|
| `-Check run_checks` | `20261215-201238-34568-9adf78fa` | `CHECKS_QUICK checks=138 failures=0` (`PASS run_checks 42,77s`) |
| `--endless-check --seed=43` | `20261215-201322-49496-d18b493a` | `ENDLESS_FLOW checks=357 failed=0` (`PASS endless 61,73s`) |
| `--endless-check --boss-review` | `20261215-201425-33760-818f1d86` | `BOSS_REVIEW checks=512 failed=0`; `CHURCH_SEALED short []`; `CHURCH CUTS PASS over=0`; blows on `dart0`/`dash`, `ways0`/`ways_hit`, `round0`/`round_hit`, `hooks0`/`hooks_hit`; wounds 3.0, 2.3, 3.5, 3.0, 1.0, 1.0 as Astra's |
| `--endless-check --church-check` | `20261215-201502-22976-ae63ff51` | `ENDLESS_CHURCH checks=6 failed=0` |
| `--endless-check --area=abbey --church-check` | `20261215-201532-34192-43e5e3bd` | `ENDLESS_CHURCH checks=6 failed=0` |
| Cherub playground, every move, `--limit=94` | `20261215-201559-32300-9678d51b` | `PLAYGROUND PASS reason=limit age=94.02` |
| Forsworn playground, every move, `--limit=65` | `20261215-201628-15404-07a43595` | `PLAYGROUND PASS reason=limit age=65.02` |
| Archangel playground, every move, `--limit=108` | `20261215-201657-28424-0931de98` | `PLAYGROUND PASS reason=limit age=108.02` |

The playgrounds used `--endless-probe --god --seed=43 --rats=0 --playground-no-intro` with
Astra's move lists. The headless runs do not cut meshes. The three rendered films above cut and
show every drawing, old and new, without a script error.

### Budgets (boss review, each drawing cut alone, best of three)

| Boss | Drawings | Most triangles | Worst cut |
|---|---|---|---|
| Cherub | 42 (7 new) | 4054 (`bow`, as before; the new ones 4022) | 15.9 ms (`dart1`) |
| Forsworn | 44 (6 new) | 5716 (`hooks1`) | 16.3 ms (`fall1`, an old drawing) |
| Archangel | 25 bodies, plus 3 new wing pieces | 1747 (as before) | 4.2 ms (`exhausted`) |

Lane II's worst cuts were 9.4, 13.6 and 4.0 ms. The same review on this branch, taken while
films ran, read 29.9 and 29.8 ms for old drawings (`walk0`, `fall2`), so these times follow the
machine's load more than the drawings. Every one is under 20 ms in the final run.

### Against review.md

- The new drawings were held at full size beside the loved Executioner sheet
  (`look/films/step1/bosses/look_executioner_boss.jpg`) and lane II's films. They are in the
  same hand: black masses, bone slivers, and the enemy's ink only on the striking edges (the
  hooks' points, the faces' open mouths).
- Shares were measured in the same previewer as lane II's accepted drawings. The new ones are
  black 38-49 % and enemy ink 0-2 %; the accepted ones are black 36-48 % and ink 0-2 %. The
  previewer's thick rim inflates bone in both. In the films, a mask round the Cherub's `ways1`
  and `ways_hit` read black 43-52 % and ink 4-14 %; the larger ink figure is the lanes under it.
  The mask joins the cobbles, so these are not clean numbers. The Archangel could not be
  measured cleanly in the film because its wings join the dark ground round the lit page.
- Line of action, wind-up to hit: dart set to dash about 60 degrees; ways rear to the driven
  sword 180 degrees (sword up, then down); round coil to turn 180 degrees and more; hooks up to
  flung about 90 degrees; call arms up to flung down about 110 degrees, and the wings follow.
- Not done here: the four-distance gallery with townsfolk (13/34/55/70 m). The sealed bosses are
  not in `--boss-gallery`, so they were judged in the playground films only. No reduced-motion
  take was filmed; `drawing()` drops every jolt, squash and swell when `UiKit.reduce_motion()`.

### For Astra

- No timing change is needed for any pose.
- The lull (`archangel.gd`, about line 1671) alternates `call` with `hover1` every half second
  while it hangs high over the ring. Now that `call` throws the arms up, this may read as
  flapping in a real fight. A steadier lull drawing would be a behaviour-side choice and was not
  changed here. The Last Light's `call`/`raise` alternation suits the new call, since it calls
  the dead back.

### For the owner's eye

- The Archangel's wings are heavier black now: fewer, broader blades, one eye a wing, three cuts.
- A call lifts its wings the way a sword blow does. The two are told apart by the sword, which
  hangs over its head for a call and is in its hand for a blow.
- Its death is a cut light and the burst, never a page of bone. Lane II's note that it still
  floods no longer holds.
- The Cherub's man, ox and eagle open their mouths on the enemy's ink in the Four Ways, as the
  lion does in its roar. Colour stays in the mouths and the lanes.
- The Forsworn's ring is drawn in stubs while he holds the hooks torn from it, and whole again
  after.
