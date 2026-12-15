# Wrath lane notes: a sworn god turned on the Colony, in its ten forms

The Opus lane of the boss animation pass (`boss_pass_brief.md`) for Wrath
(`scripts/modes/endless/bosses/wrath.gd`). The rule is "A boss's attack" in
`docs/guidance/woodcut-animation.md`. Wrath has no drawings of its own: `show_form()` draws each
form with the Abominations' own figures (`great_crow.gd`, `tide_figures.gd`, `great_bubo.gd`,
`titan.gd`, `glutton.gd`/`king.gd`, `deep_figures.gd`/`great_limb.gd`, `street_figures.gd`,
`giants.gd`, `beast_figures.gd` with `wyrm_meshes.gd` and `rider_meshes.gd`). What is redrawn here
is drawn for the player's own Abominations as well, which the owner wants; a hostile form prints
the enemy's danger in the enemy's ink, an owned one keeps the player's red and its size.

## The playground

The take is the filmable handover's (`docs/work/gods/filmable_handover.md`): `--endless-probe
--god --seed=43 --rats=0 --playground-no-intro --playground-frame --playground=wrath:<form>
--playground-moves=<moves> --frames=450`, rendered at 1280×720, 30 fps.

`playground_duel.gd` now sets `falls` on the Wrath it spawns and lets go of it at `beaten`, not at
`infection.died`: the film draws the form through its 1.3 s fall (the hunt's `death`). The Round
still lets go at `died` (`round.gd _wrath_beaten`, not this lane's file), so **in the game the
fall is seen only for the Maw King and the Living Tide**, which are their own nodes and fall by
themselves; the other eight vanish as they did. The Round's half is in the Astra spec below.

## Telegraphs, measured from the code (before)

All of Wrath's blows do `DAMAGE` = 1.35 × 1.25 = **1.69** to the Lead Rat (Area and Vigilance
apply); followers in the mark are hurt as the Exterminator's are. After every blow it rests
**1.75 s**, exposed.

| Form | Attack | Warning | Mark | The blow |
|---|---|---|---|---|
| Great Crow | the stoop (`warn`, `rush`) | 1.35 s, then 0.21 s of the drop before its front moves (`DIVE_DROP_SHARE` 0.26 of 0.82 s): **1.56 s** to the lane's near end | a lane to 4.5 m past the Lead Rat, half 3.0 m | the front runs the lane in the last 0.61 s of the dive |
| Living Tide | the break | **1.35 s** | lane, half 3.5 m | front 0.72 s |
| Great Bubo | the burst (`burst`) | **1.35 s** | circle r 5.0 × its size round it | the whole circle at the end |
| Danse Macabre | the herd (the Young run the lane; the mother stays) | **1.35 s** | lane, half 2.65 m | front 0.72 s |
| Maw King | the pounce (`pounce`) | **1.2 s** (drawing 8, `Glutton.Poses.MOVES.pounce.strike`) | circle r 2.65 on the Lead Rat | the circle as he lands |
| Drowned God | the slam (`warn` = `SLAM`) | **0.917 s** (REAR_UP 5 + REAR_HOLD 3 + FALL 3 drawings) | lane 9 m, half 1.65 m | the whole lane at the warning's end, on the limb's FLAT drawing |
| Rat Wheel | the roll | **1.35 s** | lane, half 2.45 m | front at 13 m/s |
| Rat King | the knot's roll | **1.35 s** | lane, half 5.8 m | front over `giants.SPIN` 2.0 s |
| Bone Wyrm | the gout | **1.35 s** | lane, half 1.2 m | the gout's front over `GOUT` 9 drawings (0.75 s) |
| Pale Rider | the ride | **1.35 s** | lane, half `Rider.HALF` 1.2 m | front at `Rider.SPEED` 18 m/s |

Floors for new attacks: **1.69 at 1.35 s** for every form but the Maw King (**1.2 s**) and the
Drowned God (**0.917 s**). No warning in this lane changes; the after column in the handover
is the same as this one.

## Pass sheet

Films of the before: `builds/anim/pass/wrath_<form>_before.mp4` (move frames in the handover).
The before critique (`filmable_handover.md`, "What to look for"): none of the ten flinches when
bitten; death removes the form with no fall; the Crow and the Rider are small against their
lanes; the Rider is very dark when it rears near the edge; the Rat Wheel spins before its rush;
the Drowned God's limb lies across the lane only briefly.

### Great Crow (`great_crow.gd`, six drawings: UP, LEVEL, DOWN, FOLD, GLIDE, FLARE)
- Gather, hold and boil: **FLARE held still through the whole 1.35 s**, tilted back 0.30.
  FLARE is its strike drawing (talons out, beak open), so the tell opens on the strike.
- Growth: none; its warning prints grow, it does not.
- Strike: FOLD (the stoop) then FLARE as it meets the street (0.21-0.40 of the dive): right.
- Overshoot and returns: none; the pull-up beats at once.
- Recovery: the Murder's quick beat; no cost.
- Size: drawn as the player's (wheel size / 2.2 at the street): **about 3.2 m across at the
  strike against a lane 6 m wide.**
- Inks: the Colony's red line round it, a red Starstone and a red gape, and **the Murder's own
  crows with it** (court and wedge): a hostile drawn as the player's own.
- Bite: nothing. Death: gone.

### Living Tide (`tide_figures.gd`, its page)
- Tell: `gather` rising smoothly from up 0.4 to 1.0: grows, but glides (no steps), no boil.
- Strike: `break` on the rush's first drawing: right. Overshoot: none. Recovery: `roll` at once,
  no cost. Bite: nothing. Death: the page hidden.

### Great Bubo (`great_bubo.gd`: drawn in, at rest, swollen)
- Tell: at rest for 1.0 s, then drawn in for the last 0.35 s: one beat, no growth, no boil.
- Strike: the burst's swell after the hit (`since_beat` in the rest): right. Recovery: one swell
  and still. Bite: nothing. Death: gone.

### Danse Macabre (`titan.gd` mother and herd)
- Tell: the herd stands at the lane's head, gathered: holds, but the mother does not move.
- Strike: the herd runs the lane: right. Bite: nothing. Death: gone.

### Maw King (`king.gd`, `king_poses.gd`)
- Tell: pounce drawing 0 **held still for 0.53 s**, then the crouch (1-4), the launch (5), the
  leap (5-8) and the landing on 8: the timetable is right, the long hold is dead.
- Overshoot, returns, recovery: the pounce's 9-12 in the rest: right.
- Bite: nothing (his `wobble` exists and is not asked). Death: gone (his `die` exists).

### Drowned God (`deep_figures.gd` eye and ring, `great_limb.gd` limb)
- Tell: the limb rears (5), holds (3) and falls (3): the limb's own slam, good. The eye: still.
- Strike: the limb's FLAT drawing on the warning's last drawing: right.
- Recovery: the limb lies **7 drawings (0.58 s)**, then is hauled home: the cost is too short
  to read. Its girth is 0.9, a little thinner than the player's king (1.12).
- Bite: nothing. Death: eye, ring and limb gone at once.

### Rat Wheel (`street_figures.gd draw_wheel`)
- Tell: **spins at 3 rad/s through the warning** (`age * 3.0`): no wind-up; the tell looks like
  the run. Strike: one extra turn over the rush, at a rate that does not match its ground.
- Recovery: spins on. Bite: nothing. Death: gone.

### Rat King (`giants.gd _draw_king`)
- Tell: the knot turns at its walking rate: no wind-up. Strike: one turn over the run.
- Recovery: turns on. Bite: nothing. Death: gone.

### Bone Wyrm (`wyrm_meshes.gd`, skull poses gather, gape, roar)
- Tell: `gather` held still 1.35 s: no boil, no growth.
- Strike: `gape` with the gout on the rush's first drawing: right. **The gout is red** (the
  player's fire), the skull's coals and throat red.
- Recovery: `roar` 3 drawings, then crawls: no cost. Bite: nothing. Death: gone.

### Pale Rider (`rider_meshes.gd`, walk, ride, rear)
- Tell: `rear` held still 1.35 s: no gather, no boil; the sickle high and small.
- Strike: the gallop: the blade laid low, **as small as the player's, 1.3, against a lane 2.4 m
  wide and a horse that runs 18 m/s**; nothing swings.
- Recovery: `rear` 0.33 s then walks. Bite: nothing. Death: gone.
- Red eyes and red blood on a hostile. Very dark rearing near the frame's edge (the shroud is
  most of what shows).

### The lesson: a blow's first drawing
Every timetable was checked for a strike drawing on a tell's first frame: only the Great Crow had
one (FLARE through its tell). None landed early: all ten hit on or after the warning's end.

## The redraw (no new behaviour)

Every warning, damage, mark and reach is unchanged; only drawings and what they are asked.
Poses step at 12 a second; each turn counts its drawings from its own start (`n`).

- **All ten: the bite flinch.** `_on_bitten` (throttled 0.47 s, as the Lead Rat's) starts a
  four-drawing flinch `[1.0, 0.8, 0.45, 0.15]`: the form is thrown back along its heading by its
  weight (`FLINCH_BACK`, 0.4-0.7 m) and drawn hurt: the crow throws its wings up and rolls off
  the bite, the Maw King plays his `wobble`, the Bubo squashes, the Drowned eye shuts, the Wyrm
  and the Rider shy (`gather`, `rear0`), the Wheel and the knot are knocked back a little turn, the
  Tide sinks.
- **All ten: a death that falls** (1.3 s, the hunt's `death`): the crow rears, throws up its
  wings, turns over and comes down spread on the street, one wing over; the Tide runs out into the
  street (`back`, its swell going in steps); the Bubo sinks into the street in five steps; the
  mother of the Danse folds down into her black birth in steps; the Maw King rolls onto his back
  with his feet up (`king.gd`'s own `die`, as the player's); the Drowned eye shuts and shrinks
  away, the ring with it, the limb sinks; the Wheel rocks and goes down into the street, the
  street cutting it off; the knot heaves once and draws in on itself (`giants.gd _draw_king`'s
  new `drawn_in`, 1.0 for the player's); the Wyrm roars once and shrinks into the street; the
  horse shies up and goes over on its side (`fall`, rolled 1.5 rad) and lies. Seen from above,
  a figure moved down only slides on the page unless the street cuts it (the Wheel's does), so
  the others go into the street by shrinking in steps.
- **The Danse's mother cringes** when bitten (0.86 of her height at the flinch's height).
- **Great Crow.** Hostile, it is cut again in the enemy's inks (`GCROW_FOE_KEYS`, built only when
  a Wrath takes the form): a bone rim and the enemy's edge where the Colony's red line was, the
  Starstone and the gape in the enemy's ink; the Murder no longer flies with it. Its tell: two
  hard beats, then the wings thrown up and held there shaking, tilted further back as the tell
  runs out and swelling 18 %. FLARE is kept for the strike. It is drawn no smaller than
  **7.4 m across** (the lane is 6 m). The pull-up: past its mark low over the street (GLIDE,
  DOWN, DOWN), then slow, heavy beats (half the Murder's rate): it is spent.
- **Living Tide.** It rises out of the street in steps (0.2, 0.5, 0.75, 0.9, 1.0) and boils at
  its height; the break as before; then it **lies spent along the street 0.58 s** and gathers
  again in steps.
- **Great Bubo.** Its beat quickens through the tell: swollen two drawings a beat, the beats
  ever closer (at 0, 0.42, 0.72 and 0.92 s of 1.35 s), then drawn in for the last 0.27 s (the
  gather) before it bursts.
- **Danse Macabre.** The mother rears up over her young in three steps (to 1.12 of her
  height) as they gather at the lane's head, holds through their run, rears past it (1.16)
  and settles twice as they go.
- **Maw King.** The long hold before his crouch boils: the haunch-wiggle drawings (1-3) of his
  own pounce, more and more, then the timetable as it was. Hostile, the outer of the two lines
  round him (`king.gd _outline`) is the enemy's ink, where the player's is the Colony's red.
- **Drowned God.** The eye swells in three steps as the limb rears; the limb is the king's
  girth (1.12) and **lies 12 drawings (1.0 s)** where it fell before it is hauled home
  (`great_limb.gd lying`, 7 for everyone else).
- **Rat Wheel.** It rolls by the ground it covers (a turn every 6.1 m), so it is still when it
  stands. Its tell rocks it back a quarter turn on its rim, growing, and shivers there; the
  rush unwinds it in its first quarter; it rolls past its mark and back twice as it rests.
- **Rat King.** The same wind-up for the knot: back against its pull, shivering, a whole turn
  down the lane, past and back twice.
- **Bone Wyrm.** A deeper breath, `gather1` (reeled further back, the skull lower, the jaw
  cracking on the fire), alternating with `gather` through the tell. After the roar it hangs its
  head and heaves twice (0.5 s) before it crawls. Hostile, its fire is the enemy's: the gout's
  tongues black with the enemy's ink up the middles of the broad ones and the bone heart
  (`wyrm_meshes.gd gout(..., foe)`), the skull's coals and throat in the enemy's ink.
- **Pale Rider.** Drawn at **1.62** (the player's is 1.3 and stays so). Five new drawings:
  `gather` (sat back on the hocks, bent low over the neck, the sickle trailing low behind him),
  `rear0` (half up), `rear1` (higher than `rear`, the forelegs pawing, the sickle cocked back over
  his skull, 1.3 times), `strike` (the gallop's first stride, hung out of the saddle, the blade
  swung out flat to the lane's edge, 1.5 times) and `skid` (braking at the far end, the hinds
  under it, the blade carried past). The tell: `gather`, `rear0`, then `rear`/`rear1` every three
  drawings; the ride opens on `strike`; the rest skids, then rears. Hostile, his eyes and the
  blade's edge are in the enemy's ink (`rider_foe_*`). His badge stands higher (5.4 m).

## New attacks (for the Astra lane, then my poses in step 4)

Each does `DAMAGE` (1.69), the only damage Wrath has, and warns at least as long as its form's
shortest warning today. Followers in the marks are hurt as in the form's blow. Not more than one
new attack in every three turns, so the form's own blow stays its character.

### Great Crow: "The Stoop from the Sun"
- **It climbs out of the frame; its shadow grows on the Lead Rat; it drops on it from straight
  above.** A crow takes what it wants from the sky.
- Tell: two beats up and out of the top of the frame (the size growing to 1.3); its shadow on
  a circle under the Lead Rat, small and pale, growing and darkening in three steps.
- Strike: FOLD down through the frame in two drawings, FLARE on the drawing the circle bites.
- Marks: a circle r 3.0 on the Lead Rat's spot at the tell's start. **Warning 1.6 s.**
- Recovery: 1.4 s on the street, wings spread and mantled over the spot, then up on slow beats.
- Drawings to cut in step 4 (until then drawn on UP, FOLD, FLARE and GLIDE): `mantle0`,
  `mantle1` (the wings spread over the ground, the head down, shaking).

### Living Tide: "The Undertow"
- **Spent along the street, it runs back the way it broke and drags what stands there.**
- Tell: as it lies (`lie`), the lane is marked again back to its start; the water humps up along
  it in two steps.
- Strike: `back` running down the lane to its head; the front as the break's.
- Marks: the same lane, reversed. **Warning 1.35 s** from the mark. Only after a break that
  missed.
- Recovery: 1.75 s, rolling, as the break's.
- Drawings: none to cut (pre-wired on `lie`, `gather` and `back`).

### Great Bubo: "The Spatter"
- **It swells past bursting and flings its sores at the Lead Rat.**
- Tell: swollen and held shaking, drawn in, swollen again, faster (its beat as the burst's).
- Strike: drawn in on the drawing the sores leave it; three sores fly oversized (1.8 times life)
  to three circles.
- Marks: three circles r 1.8, one on the Lead Rat's spot and two 3 m either side across its
  heading. **Warning 1.5 s.**
- Recovery: 1.75 s, small and drawn in, beating slowly back up to size.
- Drawings to cut in step 4: the token `sore` (flying, 1.8 times life; in the enemy's ink).

### Danse Macabre: "The Ring"
- **The Young join hands round the Lead Rat and dance the ring closed.**
- Tell: the herd runs out and stands in a ring of six round the Lead Rat, gathered (their warn
  drawing), turning slowly; the mother rises.
- Strike: the ring closes on the drawing it bites, the Young thrown in.
- Marks: a ring round the Lead Rat's spot, inner 1.2 m, outer 4.0 m. **Warning 1.6 s.**
- Recovery: 1.75 s; the Young run back to her.
- Drawings: none to cut (pre-wired on `_draw_herd` and the mother).

### Maw King: "The Bellow"
- **He rears on his haunches and bellows down the street; the blast throws the swarm back.**
- Tell: his own `bellow` drawings 0-2 (the gut filling), held shaking.
- Strike: the bellow's open drawing on the drawing the cone bites.
- Marks: a cone from him toward the Lead Rat, reach 6 m, half 0.55 rad. **Warning 1.35 s.**
- Recovery: 1.75 s, wheezing (`retch`'s last drawings).
- Drawings: none to cut (pre-wired on `bellow` and `retch` in `king_poses.gd`).

### Drowned God: "The Sweep"
- **The limb rises and sweeps round across the street at its full length.**
- Tell: the limb rears to one side of the Lead Rat (its rear, held, `great_limb.gd` sweep's own
  rise), the eye swelling.
- Strike: the sweep across on the drawing the arc bites.
- Marks: an arc from the eye, reach 9 m, half 0.7 rad, toward the Lead Rat. **Warning 1.2 s.**
- Recovery: the limb lies 12 drawings where the sweep ended, then is hauled home.
- Drawings: none to cut (pre-wired on `Limb.sweep`).

### Rat Wheel: "The Bound"
- **It bounds down the lane in three leaps, each landing a crush.**
- Tell: as the roll's, rocked back on its rim, but sinking lower (squashed), shivering.
- Strike: three leaps 0.3 s apart, each landing on the drawing its circle bites.
- Marks: three circles r 2.45 along the lane, 4 m apart. **Warning 1.35 s** to the first.
- Recovery: 1.75 s, rocking to a stop.
- Drawings to cut in step 4: the wheel squashed (`wheel_squash`) and in the air (`wheel_up`).

### Rat King: "The Crush"
- **The knot rolls up onto itself and comes down on the Lead Rat.**
- Tell: the knot winds back against its pull, swelling (size 1.0 to 1.2 in steps), heaving.
- Strike: down on the spot on the drawing the circle bites.
- Marks: a circle r 4.0 on the Lead Rat's spot. **Warning 1.5 s.**
- Recovery: 1.75 s, spread flat and gathering back.
- Drawings: none to cut (pre-wired on `king_turn`, `king_size()`).

### Bone Wyrm: "The Wide Breath"
- **It sweeps its fire across the street from side to side.**
- Tell: `gather`, `gather1`, the skull turned to one side of the Lead Rat.
- Strike: `gape`, the gout swept across the arc (`bone_wyrm.gd` `_wide`, `ARC`), the foe gout.
- Marks: an arc from the jaw, reach 7 m, half 0.6 rad. **Warning 1.5 s.**
- Recovery: `roar`, then the two heaves.
- Drawings: none to cut (pre-wired on the wide gout).

### Pale Rider: "The Reaping Ring"
- **He gallops a circle round the Lead Rat with the blade laid out inward.**
- Tell: `gather`, `rear0`, `rear1`; the ring marked.
- Strike: `strike` then the gallop round the ring (the blade inward), the front running the
  ring in 1.0 s.
- Marks: a ring round the Lead Rat's spot, inner 2.0 m, outer 4.4 m. **Warning 1.5 s.**
- Recovery: `skid`, `rear0`, `rear`, then walks.
- Drawings to cut in step 4: `strike_in` and `ride_in0`-`3` (the blade laid inward, the horse
  leaning into the turn).

## Behaviour spec for the Astra lane

`show_form()` asks every drawing by name; every key below exists and is drawn, so nothing waits
for step 4 except where named.

1. **The fall in the Round** (`round.gd`, `street_arms.gd`; not this lane's files).
   - At spawn, `boss.falls = true` (as `playground_duel.gd` does).
   - Keep `scene.wrath_boss` set until the boss's `beaten` (1.3 s after `infection.died`), not
     until `died`; pay the Trophy at `died` as now.
   - `street_arms.resume(kind)` at `beaten`, not at `died`: the Great Crow and the Living Tide
     share their body with the player's own (`_prepared`), and would otherwise be drawn twice
     through the fall. `wrath.gd _release()` gives the crow back (`foe`, `span_floor`, `shock`,
     `falling` reset) and leaves the Tide's page shown when the player's Tide is back.
2. **Jolts.** Every Wrath blow already lands with `Impact.land` / `Impact.boom` (jolt and shake
   by distance); keep hitstop to blows that hit the Lead Rat.
3. **The new attacks above**, each a turn in `advance()` with its mark (`charge_lane.gd`,
   `circle()`, an arc and a ring as the Countryside's), its own `action` name, and the pose keys:
   - crow: `action` `stoop_sun` (tell) then `drop`; `show_form` draws UP/FOLD/FLARE by share,
     `mantle0`/`mantle1` in the rest (fallback GLIDE with `tilt.x` 0.2).
   - tide: `undertow` (tell, crest `lie`, `up` stepped) then `drag` (crest `back`).
   - bubo: `spatter` (tell as `burst`) then the token `sore` (fallback: none, the circles bite).
   - danse: `ring` (tell, herd in a ring, `_draw_herd(..., true)`) then `close`.
   - maw: `bellow` (glutton `move` `bellow`, drawings 0-2 then 3+), rest `retch` 5+.
   - drowned: `sweep` (`slam.limb.sweep(yaw, way)`), rest as the slam's.
   - wheel: `bound` (tell as `warn`, the wheel sunk 0.25 m) then `leap` (fallback: the wheel
     lifted 1.2 m between landings, `wheel_squash`/`wheel_up` when cut).
   - rat_king: `crush` (tell `_spin` with `king_size()` × 1.0-1.2 and the ring with it,
     `giants._draw_king(size, drawn_in)`) then `fall`.
   - wyrm: `wide` (tell `gather`/`gather1`) then the gout with `wide` = true (`Beasts.gout(...,
     true, frame, GOUT, true)`).
   - rider: `reap` (tell as `warn`) then `ring` (`strike` then `ride*`; `strike_in`, `ride_in*`
     when cut).
4. **The player's red on hostile forms still to go** (Opus, step 4; listed so nothing is
   wired around it): the Maw King's mouth, eyes and fur stripes (`king_meshes.gd`, one shared
   static cut; the line round him is done), the Bubo's sores
   (`pox_meshes.gd`), the Danse's mother and herd (`mother_meshes.gd`, `young_meshes.gd`), the
   Drowned eye (`deep_meshes.gd`), the Tide (`tide_meshes.gd`), the knot and the Wheel's rats
   (`rat_meshes.gd`). Each wants a foe cut as the crow's, the Rider's and the Wyrm's have.
5. **From `vfx.gd`** (not mine): the Bubo's `endless_rupture` at the burst prints the plague's
   red; a hostile's wants the enemy's ink. Nothing else.

## Handover (2026-12-15, Opus, steps 3 and 5)

### Commits on `gods-wrath2`
- `2d9628f6`: Great limb: how long a fallen limb lies is its own (`lying`).
- `252f162d`: Maw King turned: the outer line round him in the enemy's ink.
- `4d41b4e9`: Pale Rider and Bone Wyrm cut for a foe; the Rider's five new drawings; the Wyrm's
  deeper breath.
- `9e3c92e8`: Great Crow turned: foe cut, tell, pull-up, bite and fall.
- `dbc25d2b`: Wrath's ten forms redrawn to the lessons (`wrath.gd`).
- `6e0ef3cf`, `a4da851e`: Playground duel: a Wrath falls before it is let go; `--playground-cuts`.
- `7019481e`: Rat King: `_draw_king(size, drawn_in)`.
- `e7bbc550`: deaths that read from above (Danse, Wyrm, knot), the mother's cringe.
- The commit that adds this note.

### Files outside `wrath.gd`, and what changed in each
All are drawing files the player's Abominations share. Each change is gated on a foe flag
or a default, so the player's own draw exactly as before:
- `great_limb.gd`: `var lying := LIE` (7). Wrath's limb sets 12.
- `giants.gd`: `_draw_king(size, drawn_in := 1.0)` scales the knot's ring. The player's call
  passes nothing.
- `king.gd`: the outer ring of `_outline` is the enemy's ink when `lead is Exterminator`.
- `beast_figures.gd`: `wyrm`, `wyrm_line`, `gout` and `rider` take `foe` (default false), and
  `rider` takes `fall`. Foe drawings are pooled under their own keys (`_foe`).
- `rider_meshes.gd`: POSES `gather`, `rear0`, `rear1`, `strike`, `skid`; `rider(..., foe)`
  prints the eyes and the blade's blood in the enemy's ink.
- `wyrm_meshes.gd`: `gather1`, and `piece(..., foe)` and `gout(..., foe)`.
- `great_crow.gd`, `great_crow_meshes.gd`: `foe`, `span_floor`, `shock` and `falling`, and the
  foe pools (`GCROW_FOE_KEYS`). Every new branch is under `if foe` or `span_floor > 0`.
- `playground_duel.gd`: `falls` and the let-go at `beaten`, and `--playground-cuts`. The
  framing is unchanged, so the after takes are the befores'.

### Telegraphs, before and after
No warning, damage, mark or reach changed. The after column is the before column:

| Form | Before | After |
|---|---|---|
| Great Crow | 1.35 s (+0.21 s drop) | 1.35 s (+0.21 s drop) |
| Living Tide | 1.35 s | 1.35 s |
| Great Bubo | 1.35 s | 1.35 s |
| Danse Macabre | 1.35 s | 1.35 s |
| Maw King | 1.2 s | 1.2 s |
| Drowned God | 0.917 s | 0.917 s |
| Rat Wheel | 1.35 s | 1.35 s |
| Rat King | 1.35 s | 1.35 s |
| Bone Wyrm | 1.35 s | 1.35 s |
| Pale Rider | 1.35 s | 1.35 s |

Damage stays 1.69 for every blow, and the rest stays 1.75 s. The new attacks warn 1.2-1.6 s,
each at or above its form's floor.

### Checks (final code, seed 43)
- `run_checks`: `CHECKS_QUICK checks=138 failures=0` (`20261215-185108-38872-d52fd19c`).
- `--endless-check --seed=43`: `ENDLESS_FLOW checks=357 failed=0`
  (`20261215-185110-43024-88507030`).
- `--endless-check --boss-review`: `BOSS_REVIEW checks=262 failed=0`
  (`20261215-185147-33832-f1a11631`).
- `--rites-check --wrath-check`: `RITES_FLOW checks=72 failed=0`
  (`20261215-185210-8100-176127fa`).
- `--rites-check --beasts-check`: `RITES_FLOW checks=19 failed=0`
  (`20261215-185232-25872-bf60431f`).
- `--rites-check --beasts-town`: `RITES_FLOW checks=2 failed=0`
  (`20261215-185246-11328-d47328d5`).
- Playground, every form with every move of its take, headless, `--limit=18`:
  `PLAYGROUND PASS reason=limit age=18.00` for all ten, with no script errors in any:

  | Form | Run |
  |---|---|
  | great_crow | `20261215-185310-28076-dece354c` |
  | tide | `20261215-185323-41788-a3d2d9cd` |
  | great_bubo | `20261215-185337-48940-e71f3c50` |
  | danse | `20261215-185351-6596-22d00a36` |
  | maw | `20261215-185404-41372-536e21dd` |
  | drowned | `20261215-185418-26780-f7aca8a5` |
  | rat_wheel | `20261215-185431-34708-2c5f70da` |
  | rat_king | `20261215-185445-8820-575a5948` |
  | wyrm | `20261215-185458-27964-5ec50723` |
  | rider | `20261215-185512-1920-068b5c3a` |

### Films
The before's take for each form (seed 43, no rats, framed, 450 frames at 30 fps):
`builds/anim/pass/wrath_<form>_before.mp4` and `wrath_<form>_after.mp4`. Grids at the same
moments are in `builds/pv/wrath/<form>_{before,after}.jpg`. The after films' move frames equal
the befores' for every form:

| Form | Moves | Frames |
|---|---|---|
| great_crow | warn, rush, walk=2, bite, death | 72, 113, 201, 262, 277 |
| tide | warn, rush, walk=2, bite, death | 72, 113, 198, 259, 274 |
| great_bubo | burst, walk=2, bite, death | 116, 220, 281, 296 |
| danse | warn, rush, walk=2, bite, death | 72, 113, 198, 259, 274 |
| maw | pounce, walk=2, bite, death | 72, 172, 232, 248 |
| drowned | warn, slam, walk=2, bite, death | 72, 72, 163, 224, 239 |
| rat_wheel | warn, rush, spin, walk=2, bite, death | 72, 113, 113, 206, 266, 282 |
| rat_king | warn, rush, walk=2, bite, death | 72, 113, 237, 297, 313 |
| wyrm | warn, gather, rush, gape, roar, walk=2, bite, death | 72, 72, 113, 113, 135, 199, 259, 275 |
| rider | warn, rear, rush, ride, walk=2, bite, death | 72, 72, 113, 113, 198, 258, 274 |

The player's own, to check that their red and their sizes are unchanged:
- `wrath_owned_crow.mp4`: `--bot --spared --fixed-kit --preview-build=great_crow --rats=40
  --frames=600`.
- `wrath_owned_rider.mp4`: the same with `--preview-build=rider`.
- `wrath_owned_stage_stage_{rider,wyrm2}_*.jpg`: `--church-stage=wyrm2+rider`.

All three show the Colony's red on the player's Great Crow and Murder, Rider and Death, and
Wyrm. The drawing sizes are as they were.

### Budget
`--playground-cuts` builds and times every cut on the main thread and takes the best of three.
All the cuts are within budget. The worst cut seen in two runs is **8.38 ms**, the Rider's
`rear`; the most triangles in one drawing is **2009**, also the Rider's `rear`. The budget is
20 ms and 6000 triangles.
- Rider, 28 drawings (14 poses, his own and turned): worst 6.19-8.38 ms (`rear0`/`rear`),
  most 2009 triangles.
- Bone Wyrm, 37 drawings (the skull at four stages in `gather`, `gather1`, `gape` and `roar`,
  his own and turned, and the turned gout's five): worst 2.96-4.51 ms (`skull3_gape_foe`,
  `skull3_roar_foe`), most 1119 triangles.
- Great Crow turned, 6 drawings: worst 3.19-3.35 ms, most 1522 triangles.

The turned crow is cut on worker threads (`_ensure_foe`), and only when a Wrath takes the form.

### Review, as the owner would see it
- **Great Crow.** About 7.4 m across against its 6 m lane; before it was about 3.2 m. It is in
  the enemy's ink, with no red line and no Murder. Its tell opens on beats, not on FLARE, and
  holds its wings thrown up, shaking. It stoops and is visibly spent on the pull-up. Bitten, it
  rolls off the bite. It falls out of the air and lies spread.
- **Living Tide.** It rises out of a flat street in four steps, lies spent after the break, and
  runs out into the street when it dies. Before, it vanished.
- **Great Bubo.** Its beat quickens through the tell. It squashes when bitten and sinks in
  steps when it dies.
- **Danse Macabre.** The mother rears over her gathering young, cringes when bitten, and folds
  into her birth.
- **Maw King.** He boils through the long hold, his line is in the enemy's ink, and he rolls
  onto his back.
- **Drowned God.** The limb lies a full second, and the god curls and shrinks away.
- **Rat Wheel.** It rocks back on its rim, still, then rushes. It rolls by the ground it covers
  and goes down into the street.
- **Rat King.** The knot winds back, runs a whole turn, overshoots and returns. It draws in on
  itself when it dies.
- **Bone Wyrm.** The deeper breath alternates in the tell. Its throat and gout are black with
  the enemy's ink and a bone heart, where before they were red. It shrinks into the street.
- **Pale Rider.** Drawn at 1.62. He gathers, rears higher at every beat and opens the ride on
  the flat swing. He skids, rears, and goes over on his side.

### What is left
- **Astra** (spec above):
  - the Round's fall (`round.gd`, `street_arms.gd`);
  - the ten new attacks and their marks;
  - the hostile Bubo's `endless_rupture` in the enemy's ink (`vfx.gd`).
  Hostile forms should also jolt and shake by distance on their heavy blows, which they
  already do through `Impact`.
- **Opus, step 4.** The new attacks' poses:
  - `mantle0` and `mantle1`;
  - the token `sore`;
  - `wheel_squash` and `wheel_up`;
  - `strike_in` and `ride_in0`-`3`.
  Then the foe cuts that are still red: `king_meshes.gd`, `pox_meshes.gd`, `mother_meshes.gd`
  and `young_meshes.gd`, `deep_meshes.gd`, `tide_meshes.gd`, and `rat_meshes.gd` (the knot's
  and the Wheel's rats).

### For the owner's eye
- **The fall is not yet seen in the game for eight of the ten forms.** The Round lets go of
  Wrath at `died`, so in the game only the Maw King and the Tide fall until Astra wires it.
  The playground shows all ten falling.
- **The Rider is still dark when he rears at the frame's edge.** He rears in the take's dark
  margin, outside the light round the Lead Rat. He reads now by his silhouette, larger, with
  the sickle cocked against the page. The playground's framing was left as it was so the takes
  match. Lifting him there would mean framing or lighting, not his drawing.
- **The foe gout's heart is bone.** It is the brief's design, but at a glance it reads very
  pale.
- **The white four-point star in every take is not Wrath's.** It sits on the boss's middle
  and is in the befores too.
- **The Bone Wyrm keeps the player's size against its narrow lane** (half 1.2 m). It reads
  smallest of the ten.
- **Some red remains on hostile forms.** The Bubo's heart, the mother's sores, the Tide's rats'
  eyes and the Maw King's mouth and stripes are listed for step 4 above.

## Handover (2026-12-15, Opus, foe cuts: no hostile form in the player's red)

### Commits on `gods-wrathfoe` (cut from gods `c252e58b`)
- `93aca9ac`: Maw King.
- `17cab96a`: Rat Wheel.
- `013c313e`: Great Bubo.
- `917cc158`: Danse Macabre (Black Mother and her herd).
- `89fc12cc`: Drowned God's eye.
- `bdbf89a6`: Living Tide.
- `7a137a32`: Rat King (the knot).
- `b3b6bbe7`: Bone Wyrm drawn larger.
- `735439dc`: merge of gods `97a9e8e8` (the Astra lane's ten new attacks and the fall).
- The commit that adds this note.

### What each foe cut changes
Every foe cut is built only when a Wrath takes the form, and is asked for by a foe flag. The
player's own forms draw exactly as before: every new argument defaults to `false`. No coat is
recoloured. The enemy's ink (`EnemyInk.KEY`, printed in the player's chosen pigment) goes on
the danger only: eyes, mouths, the heart, and the Tide's breaking curl. The rest of the red is
black, with bone in the cuts.

- **Maw King** (`king_meshes.gd`, `king.gd`). `Flesh` carries a second colouring, `foe_colors`,
  in the one shared cut, and `arrays(foe)` hands it out. The deep gullet is the enemy's ink
  with bone flecks, and the eye gems are the enemy's ink. The roof stripes and tongue are black,
  and the belly seam is bone. `king.gd _ready` asks `arrays(lead is Exterminator)`.
- **Rat Wheel** (`rat_meshes.gd`, `street_figures.gd`). Its rim is a Wrath's own rats,
  `rat_foe0`-`3`, with eyes in the enemy's ink at radius 0.10 (the player's are 0.082). It has
  32 slots. `draw_foe_wheel` respects `holding`, as `SteppedFigures.draw_wheel` does.
- **Great Bubo** (`pox_meshes.gd`, `great_bubo.gd`).
  - `_heart(..., foe)` leaves out the red patch. The heart is its bone head in a thin torn ring
    of the enemy's ink, the ring at 0.31 of the heart's width and the head at 0.21. A lobe's
    heart is only a small bone head.
  - The split rats' eye gems are the enemy's ink, at 0.08.
  - `mother_foe0`-`2` are cut on worker threads (`_prepare_foe`, `mother_cut`) and inked on the
    main thread (`mother_ink`). The ring and vein rats are `rat_foe`.
- **Danse Macabre** (`mother_meshes.gd`, `young_meshes.gd`, `titan.gd`, `street_figures.gd`).
  - The mother's mouths are in the enemy's ink inside a wider black gum (inner band 0.75; the
    player's is 0.66), and a shut seam is bone. Keys `blackmother_foe0`-`7`.
  - The young's maws are the enemy's ink at inner 0.70. Keys `young_foe0`-`7`.
  - `_draw_mother(..., foe)` and `_draw_herd(..., foe)`. A dropped young is a `rat_foe`.
- **Drowned God** (`shaders/ink/ink_deep_eye.gdshader`, `deep_figures.gd`). The `foe` and
  `enemy` uniforms are on their own material, `eye_foe`. The veins are black. The iris is black
  with bone spokes, ringed in the enemy's ink at the slit's edge (`edge_of(slit - 0.055)`).
- **Living Tide** (`tide_meshes.gd`, `tide_figures.gd`).
  - The crest's edge is bone along the wave and the enemy's ink only on the curl where it
    breaks (path slices 32 and on).
  - The rats' throats are the enemy's ink when gaping and black otherwise, and their eyes are
    the enemy's ink.
  - 23 foe prints are cut on worker threads, and each is inked the first time it is drawn
    (`ready_to_print(true)`, `draw(..., true)`).
- **Rat King** (`rat_meshes.gd`, `giants.gd`).
  - The knot's rats have eyes and throats in the enemy's ink, the pale ear black, the sore's
    heart black, and the scar bone.
  - `king_keys(true)` gives the `king_foe` keys and `fangs_foe`. The fangs have no red gems.
  - `_foe_knot()` cuts on worker threads and inks at most 6 ms a frame.
    `_draw_king(size, drawn_in, foe)`.
- **Bone Wyrm** (`wrath.gd` only). `WYRM_SIZE := 1.25`, chosen: hostile, it is drawn larger, as
  the Rider is (1.62 against his 1.3).
  - At the player's size it read smallest of the ten. At 1.25 it reads as a boss, and its
    breath now visibly leaves the jaws rather than the skull's middle.
  - The rush's gout starts at `Wyrm.JAW * WYRM_SIZE` and is shortened by the same, so its tip
    is where it was.
  - The Wide Breath's gout (from the merge) is drawn from the larger jaws to the same point on
    the mark's arc. Only the drawing moved. The arc, its warning and its damage are Astra's and
    unchanged (`zone.set_arc` still at `start + heading * Wyrm.JAW`).

`wrath.gd`'s only other changes are the foe asks in `show_form()` and `_show_tide()`:
- `draw_foe_wheel`;
- `sore._draw(true)`;
- `deep.eye(..., 0.0, 0.0, true)`;
- `_draw_mother(..., true)` and `_draw_herd(..., true)`, in warn and rush and in ring and close;
- `_draw_king(..., true)`;
- `ready_to_print(true)` and `page.draw(..., true)`.

No timing, warning, mark, damage or reach changed. Every film's move frames equal the befores'.

### The merge with gods (`97a9e8e8`)
Only `wrath.gd` conflicted, in `show_form()` and `_crest()`:
- **Wyrm.** I took gods' rush, whose pose comes from `_wyrm_pose`, and its `facing`, and kept
  `WYRM_SIZE`.
- **Danse.** I took gods' ring and close branch and added the foe flag to its `_draw_herd`.
- **Tide.** `_crest()` returns the crest, as gods has it. `_show_tide()` draws it with the foe
  prints.

### The white four-point star
The star is Wrath's own badge, not anything in my drawing files. This corrects the line above
that says it "is not Wrath's".
- It is built in `wrath.gd _build()`, lines 102-115 (`_badge.mesh = BossFigure._star()` at
  104), and shown by `_show_badge()` at 899-919.
- The mesh is `bosses/figure.gd _star()`, lines 210-236. Line 215 gives its three layers: an
  ink rim, a body of `Foundry.Figures.BONE`, and an `EnemyInkStyle.bright()` heart.
- It is printed after the page pass (alpha, `render_priority` TELEGRAPH + 1). Its bone is
  therefore never printed through the page, and it reads as white.

`figure.gd` is every boss's twinkle and `wrath.gd _build()` is the Astra lane's, so I did not
change it. For the owner: to make it read as bone, print the badge through the page, or give
Wrath its own star with the page's bone tone in place of raw BONE.

### Red that is not Wrath's drawing (for the owners)
- **Death blobs.** `scripts/vfx/vfx_recipes.gd _ext_beaten()` (line 452, dispatched at 298) is
  played by `bosses/hunt.gd` line 441 when a boss falls, and also by `scripts/game/exterminator.gd`
  line 384. It prints red blobs at a Wrath's death.
- **The Bubo's burst.** `wrath.gd` line 235 plays `endless_rupture` (`vfx_recipes.gd` 131), whose
  spatter shards are red. Astra's handover gives it to the Gatewarden lane (item 5).
- **The Maw King's teal outer outline** is the pre-existing `king.gd _outline` and
  `enemy_edge.gd` (`252f162d`), not this lane's.
- **The Lead Rat.** Any other red in the takes is the player's own Lead Rat: its rim, its
  eyes, its bite spark and its counter. I checked this at full size where the Lead Rat stands
  inside the boss's box (the knot's crush, the Bubo's spatter, the Maw's bellow).

### Films and sheets
- **First round** (the after takes, 450 frames). `builds/anim/pass/wrath_<form>_foe.mp4`, with
  42 sheets `builds/pv/wrath/wrath_<form>_foe_NN_<move>.jpg`. Every move frame equals its
  `_after` film's:

  | Form | Run |
  |---|---|
  | tide | `20261215-195145-16320-0c9bb0b7` |
  | great_bubo | `20261215-195227-23980-d94eae6a` |
  | danse | `20261215-195306-50428-6e36af1f` |
  | drowned | `20261215-195343-48812-adda65c4` |
  | rat_wheel | `20261215-195426-50948-fc125de3` |
  | maw | `20261215-194223-26896-cbcfff6e` |
  | rat_king | `20261215-194552-44944-1000c97c` |
  | wyrm | `20261215-194719-49196-09da21fd` |

- **The player's own forms, unchanged.** `builds/anim/pass/wrath_owned_<form>.mp4` and
  `builds/pv/wrath/wrath_owned_<form>.jpg`, for maw, great_bubo, danse, drowned, tide,
  rat_wheel and rat_king. The runs are `20261215-195526` to `20261215-200128-48852-78a6a996`.
  The player's red is present and the sizes are as they were.
- **After the merge, with Astra's new takes** (600 frames).
  `builds/anim/pass/wrath_<form>_foe_new.mp4`, with 55 sheets
  `builds/pv/wrath/wrath_<form>_foe_new_NN_<move>.jpg`. These are the move frames:

  | Form | Take | Frames | Run |
  |---|---|---|---|
  | tide | warn, rush, undertow, drag, walk=2, bite, death | 72, 113, 188, 228, 314, 374, 390 | `20261215-202007-11164-24eefa1a` |
  | great_bubo | burst, spatter, walk=2, bite, death | 116, 221, 330, 390, 406 | `20261215-202100-26652-a14c5231` |
  | danse | warn, rush, ring, close, walk=2, bite, death | 72, 113, 199, 247, 311, 371, 387 | `20261215-202144-52604-e0d1e9bf` |
  | maw | pounce, bellow, walk=2, bite, death | 72, 172, 276, 337, 352 | `20261215-202229-13348-e75a8d4d` |
  | drowned | warn, slam, sweep, walk=2, bite, death | 72, 72, 164, 281, 341, 357 | `20261215-202315-29604-48328b70` |
  | rat_wheel | warn, rush, spin, bound, leap, walk=2, bite, death | 72, 113, 113, 206, 238, 329, 390, 405 | `20261215-202400-36756-7709f01e` |
  | rat_king | warn, rush, crush, fall, walk=2, bite, death | 72, 113, 237, 275, 346, 407, 422 | `20261215-202447-51628-d04af2eb` |
  | wyrm | warn, gather, rush, gape, roar, wide, gout, walk=2, bite, death | 72, 72, 113, 113, 135, 199, 245, 331, 391, 407 | `20261215-202533-24436-dde0090a` |

Every run's frames were deleted once its film and sheets existed. `builds/sheet.py` makes no
sheets for a Wrath take, because its move regex (line 18, `boss=(\w+)`) does not match
`boss=wrath:<form>`. I made the sheets with a scratch tool instead and left `builds/sheet.py`
alone, as it is not mine.

### Shares, measured on the films
The share is enemy / (black + enemy + red) in a 280 px box round the boss, over walk=2 to
bite, first round. The befores' red is given beside it.

| Form | Enemy | Red | Before's red |
|---|---|---|---|
| tide | 0.61% | 0 | 0.13% |
| great_bubo | 2.76% | 0 | 7.39% |
| danse | 0.70% | 0 | 0.56% |
| drowned | 0.72% | 0 | 0.45% |
| rat_wheel | 0.68% | 0 | 0.23% |
| rat_king | 0.85% | 0 | 0.48% |
| wyrm | 1.21% | 0 | 1.27% |
| maw | 11.18% | 0 | 5.53% |

The badge accounts for about 0.05%. The Maw King's 11% is mostly the pre-existing teal outline;
his cut's own share, measured on the mesh, is 0.56%.

Over each new attack (undertow, spatter, ring and close, bellow, sweep, bound and leap, crush
and fall, wide and gout), the measured enemy share is 0.9-13%. Almost all of that is the
attacks' own danger marks inside the box. The only red is the Lead Rat's, as above. No move
falls back to the player's red.

### Cut budget
`--playground-cuts` times each cut on the main thread and takes the best of three:

| Form | Drawings | Worst cut | Most triangles | Where it is cut |
|---|---|---|---|---|
| maw | none extra | the player's own cut | 7261 | the shared cut carries both colourings |
| great_bubo | 3 | 38.47 ms | 9561 | worker threads |
| danse | 16 | 10.19 ms | 2552 | worker threads, as the player's (the first drawing cut at once) |
| tide | 23 | 45.97 ms | 9015 | worker threads, inked lazily |
| rat_wheel | 4 | 1.01 ms | 380 | main thread |
| rat_king | 37 | 6.10 ms | 1326 | worker threads, inked ≤ 6 ms a frame |
| drowned | none | | | a shader uniform |
| wyrm | none | | | the existing foe drawings, scaled |

- The Bubo's and the Tide's foe cuts are the player's own cuts with the colours changed. They
  add no triangles over the player's, and they are over the 20 ms / 6000 budget only as the
  player's own are.
- The Maw King's foe cut is in the player's own (134.70 ms on the main thread, measured before
  the merge into one cut). It costs nothing extra.

### Checks (merged code, `735439dc`)
- `run_checks`: `CHECKS_QUICK checks=138 failures=0` (`20261215-200429-40112-bfe8d0fd`).
- `--endless-check --seed=43`: `ENDLESS_FLOW checks=357 failed=0`
  (`20261215-200432-49028-d5af4064`).
- `--endless-check --boss-review`: `BOSS_REVIEW checks=512 failed=0`
  (`20261215-200514-7940-b28e54d7`).
- `--rites-check --wrath-check`: `RITES_FLOW checks=72 failed=0`
  (`20261215-200723-4840-3737bba9`).
- `--rites-check --beasts-check`: `RITES_FLOW checks=19 failed=0`
  (`20261215-200909-48368-74025773`).
- `--rites-check --beasts-town`: `RITES_FLOW checks=2 failed=0`
  (`20261215-201125-51212-2622a171`).
- `--town-check`: `TOWN_FLOW checks=28 failed=0` (`20261215-201154-19756-a3cec77b`).
- Playground, headless, `--limit=21`: `PLAYGROUND PASS reason=limit` for every changed form,
  with no script errors.
  - Astra's new takes: tide `201344-31220`, great_bubo `201439-48692`, danse `201516-26832`,
    maw `201546-42956`, drowned `201613-29448`, rat_wheel `201642-50876`, rat_king
    `201710-51800`, wyrm `201740-50136`.
  - The befores' takes: `201755` to `201939`.
  - The eight rendered films above also PASS.

### Review against review.md, beside the loved sheet
I compared the cuts at full size with `hand_against_hand.jpg`, whose foes carry colour only in
their eyes and mouths.
- The foe cuts keep that rule: colour in one or two places (eyes and mouth, or the heart, or
  the curl), about 0.6-2.8% of the figure.
- The figures are mostly black, there is no amber, and there is no white in any cut.
- Nothing floods teal, as the rejected row does.
- The low shares (Tide 0.61%, Danse 0.70%) are below 1% because the danger is small at take
  scale. The eyes and mouths still read.

### Temporary changes, reverted
`playground_duel.gd` was patched in the working tree only: foe keys in `--playground-cuts`, and
a `share` line for the measurements. It was reverted and none of it is committed.

### Left for others
- **Astra or the owner.** The badge star's bone, as above. `_ext_beaten`'s red blobs and the
  Bubo's red `endless_rupture` (`vfx_recipes.gd`, `vfx.gd`).
- **Opus, the poses lane.** `mantle0` and `mantle1`; the token `sore`; `wheel_squash` and
  `wheel_up`; `strike_in` and `ride_in0`-`3`.
  - The token `sore` is not drawn yet. Its flights in `wrath.gd` (line 504) are skipped until
    `Marks.Tokens` has it, so they print nothing, red or otherwise.
  - When it is cut, it needs a foe cut of its own (no red).
- **Whoever owns `builds/sheet.py`.** Its regex could accept `boss=wrath:<form>`.

## Handover (2026-12-15, Opus, step 4: the drawings Astra's new attacks borrowed)

Every key in Astra's "Art needed" is cut, foe-only, and no new turn falls back. The player's
own forms are untouched: the crow's six drawings (`Cut.COUNT`), the plain wheel, the Rider's
own poses and the Bubo's own sores are as they were. Marks, damage, reach and every warning
are Astra's, unchanged; no behaviour timing was changed. This settles the foe-cut handover's
"white four-point star" and its "Opus, the poses lane" items above: the token `sore` is now
drawn, with a foe cut of its own and no red.

### Commits on `gods-wrath4` (cut from gods `1c25672b`)
| Commit | What |
|---|---|
| `f3622ed2` | Pale Rider: `strike_in` and `ride_in0`-`3`, his hook round the inside of his ring (`rider_meshes.gd`) |
| `9cd1b414` | Great Crow: `mantle0` and `mantle1`, mantled over its spot after the Stoop (`great_crow_meshes.gd`, `great_crow.gd`, `wrath.gd _sun_pose`, `_sun`) |
| `12985513` | Rat Wheel: `wheel_squash` and `wheel_up` in the Bound (`street_figures.gd draw_foe_wheel`, `wrath.gd _wheel_pose`) |
| `7b299288` | Great Bubo: the token `sore`, flung in its Spatter (`pox_meshes.gd thrown_sore`, `token_meshes.gd`, `wrath.gd _spit`, `playground_duel.gd` cuts) |
| `52e30efb` | Boss glint: the four-point star prints bone, not white (`bosses/figure.gd _star`) |
| `d3b0b313` | Boss review: `wrath_blows()` on the new drawings (`tests/boss_review.gd`) |
| this one | This handover |

### What each pose reads as at contact
- **Pale Rider, the Reaping Ring.** `strike_in`: horse and rider banked 0.1 rad into the ring,
  the rider leant 0.45 over the inside; the sickle is thrown forward over the horse's head,
  1.2 m of blade turned over so its edge curls to his right, into the ring. `ride_in0`-`3`: the
  same hook carried forward and inward at the gallop (1.05 m), the hand bobbing with the
  stride, round the whole ring. A first try that trailed the blade behind him was hidden by
  the horse and shroud on screen; the forward hook reads in every place on the ring.
- **Great Crow, the Stoop from the Sun.** FLARE on the bite, talons in the street; then it
  throws its wings down over the spot and holds it. `mantle1`: hunched, wings tented at their
  widest, head down, beak open, a mane of hackles up its nape with one bone cut down it.
  `mantle0`: settled, the wings drooped. It shakes between them (the `MANTLE` row, slower as it
  tires), tail fanned down at -0.80, until its slow beats take it up. The old rest (GLIDE
  tipped back 0.2) is gone.
- **Rat Wheel, the Bound.** The turned wheel no longer sinks 0.25 m into the street. A quarter
  second as it was, then `wheel_squash` on its tell (1.32 along the street, 0.6 up its face,
  the rats bulging out), shivering; `wheel_up` stretched tall (0.82 by 1.26) through every
  leap; squashed flat on each landing, the last held two drawings, thrown up tall once and
  rolling on. Same rats and bones as `StreetPoseBuffer.wheel`, put through one matrix about
  the foot it stands on; the bones keep their thickness. `native/` is untouched.
- **Great Bubo, the Spatter.** Three sores, each a black lump about 0.8 m at life, flown at
  1.8 times. A lobe swells on its back, a torn lip and four black root tongues trail from the
  tear, and the raw skin is cut pale at the tear. Its heart is the foe's: a pale head in a
  thin torn ring of the enemy's ink, with a black point. The page's light is on its shoulder,
  and black drops fly off behind. Each sore tumbles half over about its own face, so the heart
  stays turned to the page. A turn about the street's Z axis showed it edge-on, as a black
  slab. Each sore comes down whole on its mark, 0.55 m up, where before it sank into the
  street and was cut by it. The middle sore turns one way and the outer two the other.
- **The four-point star** (every boss's glint, Wrath's badge). It is drawn after the page, so
  the page never prints it. It is now cut in the page's own black and bone (`pal_black`,
  `pal_cream`), with its heart in `EnemyInkStyle.printed()`, and its vertex colours are read
  as sRGB. It is a bone star in an ink line, the same bone as the figure's slivers, never
  white. I checked it at full size on:
  - the Doctor (his gape, the glint on his beak, frames 271-273)
  - the Fumigator (his pot, the glint at his mask, frames 107-110)
  - the Wrath Pale Rider's glint and badge in his film

### Films and sheets (600 frames, rats 0; frames deleted)
| Form | Film | Take, move frames | Run |
|---|---|---|---|
| rider | `builds/anim/pass/wrath_rider_new.mp4` | warn, rear 72; rush, ride 113; reap 198; ring 244; walk=2 337; bite 398; death 413 | `20261215-222049-42660-0a450b46` |
| great_crow | `builds/anim/pass/wrath_great_crow_new.mp4` | warn 72; rush 113; stoop_sun 202; drop 245; walk=2 314; bite 374; death 390 | `20261215-222049-39780-3166bde7` |
| rat_wheel | `builds/anim/pass/wrath_rat_wheel_new.mp4` | warn 72; rush, spin 113; bound 206; leap 238; walk=2 329; bite 390; death 405 | `20261215-222444-42180-dfdc982c` |
| great_bubo | `builds/anim/pass/wrath_great_bubo_new.mp4` (480 frames) | burst 116; spatter 221; walk=2 330; bite 390; death 406 | `20261215-223713-50096-33ad8fd9` |

- Sheets are in `builds/pv/wrath/wrath_<form>_new_NN_<move>.jpg`: rider 9, crow 7, wheel 8 and
  Bubo 5.
- The befores, for the crow and the Rider, are `builds/anim/pass/wrath_great_crow_was.mp4` and
  `wrath_rider_was.mp4`.
- The star takes, for the Doctor and the Fumigator, were for review only. Their films and
  sheets are in the session scratchpad, not in `builds/`.

### Cut budget (`--playground-cuts`, best of three, on the main thread)
| Form | New drawings | Triangles | Worst cut | Form's worst / most | Run |
|---|---|---|---|---|---|
| rider | `strike_in`, `ride_in0`-`3`, each plain and foe (10) | 2004 each | 5.69 ms (`ride_in2_foe`) | 5.85 ms (`ride3`), 2009 tris (`rear`), within | `20261215-221715-46116-3d905177` |
| great_crow | `gcrow_foe6`, `gcrow_foe7` | 1396 each | 3.08 ms | 4.34 ms (`gcrow_foe3`, an old drawing), 1522 tris (`gcrow_foe3`), within | `20261215-225009-47116-150153d9` |
| great_bubo | `token_sore` | 322 | 0.81 ms | the same, within | `20261215-223836-51844-c39b99d1` |
| rat_wheel | none: a transform of the native wheel's own rats and bars | as the wheel | none | none | `20261215-223816-52440-19337832` |

The Rider's rerun on the committed code (`224639`) cut with a beasts check running beside it,
so its times are noisier: worst 11.46 ms (`rear1`, an old drawing), the new poses 5.3-10.2 ms.
The triangles are the same. Both runs are within budget.

### Checks (final code)
- `run_checks`: `CHECKS_QUICK checks=138 failures=0` (`20261215-224321-41952-bb5091ce`).
- `--endless-check --seed=43`: `ENDLESS_FLOW checks=357 failed=0`
  (`20261215-224235-41952-64d11102`).
- `--endless-check --boss-review --seed=43`: `BOSS_REVIEW checks=512 failed=0`
  (`20261215-223932-39780-6d0304f3`). WRATH blow lines: stoop_sun 1.6, spatter 1.5 and so on,
  warnings as Astra's.
- `--endless-check --rites-check --wrath-check --seed=43`: `RITES_FLOW checks=72 failed=0`
  (`20261215-224038-41952-059f4184`).
- `--endless-check --seed=43 --rites-check --beasts-check`: `RITES_FLOW checks=19 failed=0`
  (`20261215-224334-51056-49c85f32`).
- `--endless-check --seed=43 --rites-check --beasts-town`: `RITES_FLOW checks=2 failed=0`
  (`20261215-224703-51056-be6e213c`).
- Playground, headless, with `--playground-cuts`: `PLAYGROUND PASS reason=limit` and no script
  errors for every changed form, with every move, old and new.
  - rider: warn, rear, rush, ride, reap, ring, walk=2, bite, death
    (`20261215-224639-51784-e1f6c2b5`, on the committed code).
  - great_crow: warn, rush, stoop_sun, drop, walk=2, bite, death
    (`20261215-225009-47116-150153d9`).
  - rat_wheel: warn, rush, spin, bound, leap, walk=2, bite, death, `--limit=30`
    (`20261215-223816-52440-19337832`).
  - great_bubo: burst, spatter, walk=2, bite, death (`20261215-223836-51844-c39b99d1`).
  - The four rendered films above also PASS.

### Review against review.md, beside the loved sheet
I reviewed each new pose at full size beside `hand_against_hand.jpg`. Its foes are black
masses cut with bone, and carry colour only on the danger.
- No new drawing has white, amber or the player's red.
- The enemy's ink is on the danger only: the Rider's blade edge, the sore's heart ring, and
  the crow's and wheel's existing eyes and rims.
- The mantled crow and the squashed wheel stay black masses, with bone cut into them in the
  existing manner.
- The sore reads at take scale as a black lump with a pale-headed teal heart.

### Left for Astra or the owner
- **The Reaping Ring's mark** (Astra's) prints its ring in near-white bone at take scale.
- **The Rider's hook reaches a little past the mark.** Drawn, it reaches about 1.3-1.4 m
  inside his path; the mark's inner edge is 1.2 m inside it (ORBIT 3.2 against the 2.0 m
  inner edge). This is exaggerated to the reach as asked, so it reads as covering the band.
  Shorten `blade` in `_death` (1.2 strike, 1.05 ride) if the owner wants it exact.
- **No timing changes are proposed.** Every new pose fits Astra's timing as built.
- **Not this lane's files.** The Bubo's red `endless_rupture` and `_ext_beaten`'s red blobs are
  still as the foe-cut handover above lists them (`vfx_recipes.gd`).
- **Scratch tools.** `builds/sheet.py` still makes no sheets for `boss=wrath:<form>`. The sheets
  were made with a scratch tool, as before.
