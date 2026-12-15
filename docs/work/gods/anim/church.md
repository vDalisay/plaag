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
