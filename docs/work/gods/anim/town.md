# The boss animation pass: the Town (Rat-catcher, Plague Doctor, Piper, their Journeymen)

Lane notes of the Opus lane (branch `gods-anim`), 2026-12-15. The brief is `boss_pass_brief.md` beside this file; the rule is "A boss's attack" in `docs/guidance/woodcut-animation.md`. Three parts: the pass sheet (what each action lacks), the new attacks, and the behaviour spec the Astra lane builds from. The handover is at the end.

Times are seconds of the hunter's own clock. "t" is the share of an action gone (`1 - remaining / duration`). Damage is the Lead Rat's (`lead.hit`); every Town blow deals 1.0, the Piper's Silent lanes 1.5. Sizes in metres are the meshes' own; the figure draws the Rat-catcher and the Piper 1.12 and 1.18 times larger (`figure.gd` SIZE), a Journeyman 0.8 of his master.

## Telegraphs as they are (measured in the code, 2026-12-15)

| Boss | Attack | Mark | Warning | Damage | After it |
|---|---|---|---|---|---|
| Rat-catcher | Sweep (taunt, then `rage`) | arc 4.55 m, half 1.05 rad (`arc()`) | 1.05 | 1.0 (`Impact.sweep`, lethal core) | walk 2.3 |
| Rat-catcher | Sweep for a lost dog (`rage`) | same | 1.30 | 1.0 | walk 2.3 |
| Rat-catcher | Trap row (barrage) | five circles 1.7 m across the target | 1.48 | 1.0 | `taunt` 1.65, exposed |
| Rat-catcher | Bait | the trap token, 5 s; snaps on a follower after 0.8 s | none | none to the Lead Rat (`Impact.pin`) | walk 2.0 |
| Plague Doctor | Flask | circle 2.4 m at the Lead Rat led 0.38 s | 1.35 | 1.0 (`Impact.boom`) and a fire patch | `bow` 1.75, exposed, or a second flask |
| Plague Doctor | Vapour | circle 5.0 m round him | 2.00 | 1.0 (`Impact.boom`) | `bow` 1.8, exposed |
| Plague Doctor | Four bottles (barrage) | circles 2.15 m, tracked when shown, 0.46 s apart | 1.18 each | 1.0 | `bow` 1.65, exposed |
| Piper | Note | lane 13 m (+0.24 a dancer), 1 m (+0.055 a dancer) half wide | 0.99 to the first capture | none (a lure) | walk 2.6, or `curtsy` 2.5 every third |
| Piper | Chord (barrage) | three arcs 16.5 m, half 0.265 rad, 0.55 s apart | 1.35 each | 1.0 | `curtsy` 1.65, exposed |
| Piper | Silent lanes (Ward) | four lanes 26 x 2.7 m, three casts | 2.50 each | 1.5 | strike 0.8 s, then the next cast |

His shortest warning for 1.0 damage, the floor for a new attack: Rat-catcher 1.05, Plague Doctor 1.18, Piper 1.35. The Journeymen use their masters' scripts and the same times; they have no Ward, and the director never gives them a barrage (`_try_barrage`), though the playground can force one.

## The pass sheet

For each attack, the questions of "A pass on one attack"; for each other action, what it lacks. "Now" is the code as it stood; "Wanted" is what this pass draws (D) or what the spec below asks the Astra lane to build (B).

### Rat-catcher (`catcher_meshes.gd`, `catcher.gd`)

**The sweep (`rage`, 1.05 or 1.3 s).** Now: `gather` for t < 0.30, then `hold`/`hold1` flickered every two drawings, `slam` at t 0.86, `slam1` at 0.95, then the walk in the next drawing.

- Gather: one drawing, the pole low behind him. Wanted (D): two, the second deeper; the body sinks and twists away (-48 to -62 degrees), the jaws go behind his heel.
- Hold and boil: two near-identical drawings flickered, so it trembles and does not grow. Wanted (D): a moving hold in two steps, each a pair of boil drawings; the pole drawn back further and the jaws grown and opened wider at each step (1.35, then 1.7 times).
- How the threat grows: it does not. Wanted (D): as above, the jaws as big as the arc's reach by the last step.
- Strike drawing: `slam` comes 0.15 s before the blow lands (t 0.86 of 1.05) and its jaws are a fist's size at the end of a 3 m pole. Wanted (D): an `unwind` drawing (the pole flung round low, a cut print of its path) from t 0.78, and the strike from t 0.90: the jaws just past the far end of the arc (4.8 m out), 2 times life and bitten shut on the stones, his back foot off the ground. (B) The strike drawing belongs on the frame the sweep lands; that needs the exposure rule and the rest action below.
- Overshoot and two returns: none; the walk follows at once. Wanted (B, drawn now): `rage_rest`, his recovery: the strike held, one overshoot, then the jaws are stuck on the stones and he wrenches the pole free in two pulls and hitches the cage up.
- What the recovery costs: nothing. Wanted (B): `rage_rest` 0.9 s, standing, exposed, then the walk 1.4 s (the same 2.3 s to his next move).
- What the world does at the hit: `Impact.sweep` throws the ring and shakes by weight, and freezes the street whether the Lead Rat is hit or not. Wanted (B): the jaws' bite printed where they shut (`trap_snap` and a bitten print at the arc's far end), grit thrown low, the jolt by distance, the hitstop only when the Lead Rat is hit.
- What trails: nothing. Wanted (B): the scrape where the jaws touch down, from `unwind` to the strike.
- How the marks follow: the arc is marked as the rage starts and fills; fine. The gather is on before the mark is.

**The trap row (barrage, 1.48 s).** Now: drawn as the sweep (`rage` pose), so a pole swing lands at 1.27 s where nothing happens and nothing happens when the five traps land at 1.48 s; the traps drop out of the sky over their marks; the recovery is `taunt`, a man swinging a rat, which is a mock and no cost.

- Wanted (B): its own pose name `fling`, and the traps thrown from his cage. He swings the cage off his back, its lid bursts open and the traps fly up out of it and come down on their marks, each 1.6 times life in flight. Its own recovery `fling_rest`: the cage empty and gaping on the stones, he crams the lid shut and heaves it on. Drawings of `fling` and `fling_rest` are cut in step 4, after the behaviour is in.

**The bait (1.0 s).** Now: `bait1` (half stoop) and `bait` (deep stoop, reaching) for the whole second; the trap appears at the end of the action, beside the Lead Rat, from nowhere.

- Wanted (D): a throw: he fishes the trap out of his coat (0-0.30), cocks it back over his shoulder held and boiling, the trap in his hand 1.8 times life (0.30-0.70), lobs it (0.70, one drawing, hand empty, everything past), follows through (0.82-1.0). (B) The trap leaves his hand at t 0.70 and flies to its place, landing at the end of the action as now.

**The whistle (1.0 s).** Now: two drawings flickered. Wanted (D): a breath in (hunched, two fingers to his mouth), the blow (thrown up and back, hat tipped, ties flying), a second blow that differs in size and side, and the last quarter an arm thrown out to send the dogs.

**The taunt (2.4 s, exposed).** Now: two drawings at six a second. Wanted (D): the rat swung round on its tail in four drawings, his head cocked a different way in each, so the repeat changes.

**The walk.** Now: four drawings, two a beat each, bob 0.12, lean 28 to 36 degrees. Wanted (D): the contact drawings sink and lean further, the passing ones rise 0.15; the cage lags a beat behind his back (tipped back on the contact, forward on the passing), and the hat's ties swing with it.

**The idle hold.** Now: `walk1` and `walk3` alternated every 14 drawings. Wanted (D): three drawings of his own: stood, nose to the ground sniffing, and a hitch of the cage on his back.

**The entrance (2.0 s).** Now: walk, `lift0` crouch, `lift1` hat up, then the taunt flicker. It reads. Wanted (D): the taunt in its four new drawings.

**Rage and taunt.** His rage is the sweep above. His taunt is above.

**Bitten or stunned.** Now: one `flinch` drawing, chosen by `figure.gd`. It reads; kept.

**His Ward (Gnaw bait).** Now: `ward0`/`ward1` every four drawings, the cage set down and a lantern on the pole. Wanted (D): the cage set down on the first drawings (`wset`), then three drawings of the lantern swinging and his hand on the cage, so it is no two-pose dance. Its cast and barrage: he has none in the Ward.

**Exhaustion.** Now: `spent0`/`spent1`, kneeling, bald, the cage gaping. Wanted (D): a third drawing, his head dropped. (B) The shrug that ends it (`shrug.gd`, 0.6 s) has no drawing: a `shrug` pose name, drawn in step 4.

**Death (1.3 s).** Now: four drawings, the hat flung, the cage bursts and the rats get out; the hat lands last. It reads; kept.

### Plague Doctor (`doctor_meshes.gd`, `doctor.gd`)

**The flask (1.35 s).** Now: `pour` (t < 0.16), `aloft` (to 0.38), `throw` (to 0.52), `after` (to 0.78), `walk1`; the bottle flies from t 0.38 and bursts at the end. The most complete of his moves.

- Gather: `pour`, the flask low. Kept.
- Hold and boil: `aloft` is one frozen drawing for 0.3 s. Wanted (D): two, the flask raised further and grown (1.25, then 1.5 times the flask he carries) in the second.
- How the threat grows: Wanted (D): as above.
- Strike: `throw` on the frame the bottle leaves; kept, the arm past, the body twisted 42 degrees.
- Overshoot and returns: `after`, then the walk at once. Wanted (D): `after`, then two settling drawings before the walk.
- Cost: the bow after it (exposed). Kept.
- World: the fire patch and `Impact.boom` where it bursts. (B) The bottle flies 1.6 times life (thrown things fly oversized).
- Marks: the circle shows from the start; the bottle in his hand is seen before it. Fine.

**The vapour (2.0 s).** Now: `bud` (shut) to t 0.30, then the coat thrown wide (`wide`/`wide1`) for 1.4 s while the ring fills; the blow at the end has no drawing of its own, so the release reads at 0.6 s and nothing happens at 2.0 s.

- Wanted (D): `bud` sinking (gather); the coat cracked open in three steps, smoke spilling from the hem further at each (`seep0` to `seep2`, a moving hold); at t 0.92 the burst: the coat flung open as far as the ring's edge, comically wide, the lining's wedges as big as doors (`burst`). (B) The burst belongs on the frame of the blow: `vapour_rest`, its first drawing the burst, then the coat falling closed over two drawings into the bow.
- World: `Impact.boom` and the cleanse pulse. (B) Grit thrown out along the ring, the jolt by distance; the hitstop only on a hit.

**The bleeding (2.55 s).** Not an attack; it heals him. Now: `draw` to t 0.24, then `lancet`/`lancet1` flickered for 2 s; no cut and no end.

- Wanted (D): the lancet drawn up by his beak (a glint), the reach toward the patient, one cut drawing (the lancet flicked down, everything past), the drain: two drawings of him holding the vein in his raised glove while it runs, and at the end a straightening (`swell`) as the blood takes.

**The four bottles (barrage, 2.56 s).** Now: drawn as one flask throw stretched over 2.56 s, while four bottles drop from the sky. Wanted (B): its own pose name `dose` and each bottle thrown from his hand when its mark shows (0, 0.46, 0.92, 1.38 s), flying 1.6 times life to the mark; `dose_rest` as its recovery. Drawn in step 4: four throws, alternating hands, each reaching into the coat for the next.

**The bow (1.75 to 2.2 s, exposed).** Now: `bow0`, then `bow1`/`bow2` every five drawings. It reads as the cost. Wanted (D): a rising drawing at its end so the walk does not jump in.

**The walk.** Now: four drawings at three a second, his hem and staff swinging; he is carried, nothing lands. Wanted (D): the staff is his foot: it strikes the stone ahead on the contact drawings, and he swings up past it (bob 0.12).

**The idle hold.** Now: none; he walks on the spot. Wanted (D): two drawings leaning on the staff, the beak turning.

**The entrance.** `bud`, the coat thrown wide twice, the bow. It reads; kept.

**Bitten or stunned.** `flinch`; kept.

**His Ward (Strike patients).** Now: `ward0`/`ward1`, shut in his smoke. Wanted (D): a third drawing so the smoke turns, not flickers.

**Exhaustion.** `spent0`/`spent1`. Kept; (B) the `shrug`.

**Death.** The coat comes down by itself, the beak falls last. Kept.

### Piper (`piper_meshes.gd`, `piper.gd`)

**The note (1.65 s).** Now: `note0` for t < 0.16 (0.26 s), then `note1`, `note2`, `note3` stepped through by thirds; the rats are taken from t 0.60.

- Gather: 0.26 s, only 16 % of the move. Wanted (D): `note0` to t 0.22, the whole of him swung round behind the bell.
- Hold and boil: none. Wanted (D): a breath taken in two steps, each a pair of drawings (`breath0`, `breath1`), the cheeks of the bell growing, the feather quivering, the bell turned to the lane.
- How the threat grows: Wanted (D): the bell grows through the breath.
- Strike: `note2` comes at t 0.44, 0.26 s before the capture. Wanted (D): `blast` at t 0.58: the bell 1.8 times life and the pipe drawn out, the blast's recoil throwing him back on his heel, the feather flung forward past him, the line of action 45 degrees from the breath.
- Overshoot and returns: Wanted (D): `note3` and `note2` as the sustained note while the dancers are taken (t 0.70 to 0.92), then the pipe lowered (`release`).
- Cost: every third note ends in a curtsy (exposed). Kept.
- World: `Impact.land` at the capture and the notes flying down the lane. (B) A shake by distance at the blast; nothing more, it is a lure.
- Marks: the lane is marked at the start and grows with the notes; fine.

**The chord (barrage, 2.45 s).** Now: the note stretched over 2.45 s; three arcs strike at 1.35, 1.90 and 2.45 s, and he turns to each when it is marked. Wanted (B): its own pose name `chord` and its rest `chord_rest`; drawn in step 4: three blasts, each on the frame its arc strikes, each pointed a different way and a different size (the repeats change).

**The curtsy (exposed).** Now: `curtsy0`, then `curtsy1`/`curtsy2`, `curtsy0` at the end. It reads. Kept.

**The walk.** Four drawings on one toe, rising 0.35. It reads; kept.

**The idle hold.** Now: `walk0`/`walk2` every five drawings: a dance step on the spot. Kept.

**His Ward (Silent lanes).** Now: four dance drawings at six a second for the whole Ward, whatever the cast is doing: through the 2.5 s tell and the 0.8 s strike he dances the same. Wanted (B): `ward_tell` with the phase of the tell and `ward_blow` for the strike, drawn in step 4: the long song played on one toe through the tell, swelling, and one blast down the lanes as they burn.

**Exhaustion.** `spent0`/`spent1`, sat in the road. Kept; (B) the `shrug`.

**Death.** The pipe bursts and the rats he held eat him. Kept.

### The Journeymen (`*_journeyman_meshes.gd`)

They ride their masters' scripts. Their own sets are redrawn on the same lessons; they get no new attacks.

- Rat-catcher's: the sweep is `warn0` to t 0.30, `warn1`/`warn2` flickered, `strike` at 0.86, `strike1` at 0.95. Wanted (D): the same order as his master's: gather, a hold that grows (`warn1`, `warn2` in steps), the strike from t 0.92. Exhausted is one static drawing (`bait1`). Wanted (D): two drawings.
- Plague Doctor's: as his master, the flask reads; his vapour has the same fault (`fume0`/`fume1` from t 0.30). Wanted (D): `hunch` held longer and the fumes opening from t 0.60. Exhausted is one drawing (`fall1`, a heap). Wanted (D): two.
- Piper's: `play0` to t 0.34, then `play1` to `play3` by thirds; the capture at 0.60 lands on `play2` late. Wanted (D): `play2` (the loudest) from 0.58. Exhausted is `fall1`. Wanted (D): two drawings.

## New attacks (the masters only)

Each comes from his trade. Damage 1.0, within his own; every warning at least his shortest for 1.0 damage. Pose keys in `code` are what the behaviour asks `drawing()` for; they are cut in step 4 unless marked "cut now".

### Rat-catcher: the cage dropped (`drop`, rest `drop_rest`)

"He heaves the cage off his back, up over his head, and brings it down mouth first over the rats like a lid."

- When: in his turn cycle, after the bait (`beat_count % 4`, see the spec), when the Lead Rat is within 6 m.
- Mark: a circle of 2.4 m whose centre is 3.2 m ahead of him on his heading, aimed at the Lead Rat when the move starts. Fixed distance, so the drawn cage lands on it.
- Warning: 1.30 s (his floor 1.05).
- Tell: gather 0-0.25 s, he hunches and sinks, hands on the straps (`drop_gather`); heave 0.25-0.50 s, the cage swung up off his back over his head (`drop_heave`); hold 0.50-1.30 s, the cage overhead, grown in two steps (1.35, then 1.8 times), his knees buckling, two boil drawings a step (`drop_hold0`, `drop_hold0b`, `drop_hold1`, `drop_hold1b`).
- Strike at 1.30 s: `drop_slam`, the cage down on its mouth 2.3 times life so that its foot fills the circle, the bars bent outward, the stones heaved round its foot; he is bent double behind it, empty-handed.
- Recovery 1.6 s, exposed (`drop_rest`): `drop_bounce` (the lid jumps, one overshoot), `haul0`/`haul1` (he hauls it back by its straps, three times), `hitch` (it goes on his back), then the walk.
- World: `Impact.boom(colony, centre, 2.4, 4.4, 7.0, 1.0, -1, true, "impact", self)`; `Impact.land` at the centre with 0.5; `great_crater` at 0.6 of its size or `stomp` with grit; the four corner feet each print a `trap_snap`.
- Trails: the cage's straps drag on the haul.

### Rat-catcher: the pole snare (`snare`, rest `snare_rest`)

"He shoots the catching pole out its whole length and twice more, and the iron jaws snap shut on the spot."

- When: in his turn cycle, the Lead Rat between 4 and 9 m away.
- Mark: a lane from him along his heading, 7.5 m long and 0.9 m half wide (a segment zone like `piper.gd` Melody, marked with the barbed lane of `charge_lane.gd` or a `Light.LANE` strap), and the bite: a circle 1.3 m at its end.
- Warning: 1.20 s.
- Tell: gather 0-0.30 s, the pole drawn back along his body, the jaws by his ear, the off hand out along it (`snare_gather`); hold 0.30-1.20 s in two steps, sinking lower, the pole further back and the jaws creaking wider (`snare_cock0`, `snare_cock0b`, `snare_cock1`, `snare_cock1b`).
- Strike at 1.20 s: `snare_thrust`, the pole drawn 2.5 times its length so the jaws reach the lane's end, snapped shut and bitten into the stone, his whole body stretched after it, the back foot off the ground.
- Recovery 1.4 s, exposed: the jaws stuck; he reels the pole in hand over hand, the pole shortening at each haul (`reel0`, `reel1`, `reel2`, drawn at 2.0, 1.5 and 1.1 times), then the walk.
- World: `Impact.sweep` along the lane is wrong for a lane; use `colony.kill_followers_where` with the lane's segment test (as `ward_cast.gd` does), `lead.hit(1.0)` inside it, `trap_snap` and `Impact.land(0.4)` at the bite.

### Plague Doctor: the coat's bite (`gape`, rest `gape_rest`)

"He throws his coat open like a pair of jaws and bites the street shut in front of him."

- Mark: an arc ahead, 4.6 m, half 0.85 rad (`arc()`).
- Warning: 1.40 s (his floor 1.18).
- Tell: gather 0-0.30 s, shut tight in a bud and sinking, the beak down (`bud` exists); hold 0.30-1.40 s, the coat opened like jaws in three steps, the lining's wedges as teeth, the skirts grown until their hem reaches the arc's edge by the last step, the beak raised like an upper jaw (`gape0`, `gape1`, `gape2`, each with a boil drawing `b`).
- Strike at 1.40 s: `gape_shut`, the two skirts slammed together at the far edge of the arc, crossed, he is bent forward into it.
- Recovery 1.5 s, exposed: tangled in his own coat, he wriggles (`tangle0`, `tangle1`), shakes it loose (`shake`), stands (the bow's rise).
- World: `Impact.sweep(colony, pos, 4.6, 5.6, 6.0, 1.0, heading, 0.85, true, "impact", self)`; grit along the arc's edge; jolt.

### Plague Doctor: the lancet's lunge (`lance`, rest `lance_rest`)

"He lunges with the lancet like a fencer, the blade grown to a sabre's length, and lets blood from the street."

- Mark: a lane ahead, 6.5 m long, 0.75 m half wide.
- Warning: 1.25 s.
- Tell: gather 0-0.30 s, `draw` (exists: the lancet up by his beak, the eye's glint); hold 0.30-1.25 s, his weight back on his heel, the blade grown in two steps (1.8, then 2.6 times), the glint again (`lance_cock0`, `lance_cock0b`, `lance_cock1`, `lance_cock1b`).
- Strike at 1.25 s: `lance_lunge`, the blade 4 times life to the lane's end, the coat flung back, everything past.
- Recovery 1.3 s, exposed: over-reached, he hauls himself back out of the lunge (`lance_back0`, `lance_back1`) and wipes the blade down his sleeve (`wipe`).
- World: the lane killed through and `lead.hit(1.0)`; a straight cut printed down the lane (the `axe_scar` print laid straight, or the Executioner's edge stroke in `executioner.gd` `during()`); the blood of those it cut.

### Piper: the reel (`reel`, rest `reel_rest`)

"He spins on one toe with the long pipe held out at arm's length, and its bell clubs everything round him."

- Mark: a ring round him, 4.2 m (`circle(global_position, 4.2)`), no hole.
- Warning: 1.40 s (his floor 1.35).
- Tell: gather 0-0.35 s, wound the other way, the pipe across his chest, a knee up (`reel_coil`); hold 0.35-1.40 s, the pipe out to one side and drawn longer in two steps until its bell is over the ring's edge (3.5, then 4.4 m), tottering on his toe (`reel_hold0`, `reel_hold0b`, `reel_hold1`, `reel_hold1b`).
- Strike at 1.40 s: `reel_spin`, the pipe round at the far side and a cut print of the circle it swept (as `executioner_meshes.gd` `_streak`).
- Recovery 1.3 s, exposed: dizzy, he totters twice (`dizzy0`, `dizzy1`) and sits down hard (`spent0` exists), then springs up.
- World: `Impact.boom(colony, pos, 4.2, 5.2, 6.0, 1.0, -1, true, "impact", self)`; grit thrown outward; jolt.

### Piper: the leap (`leap`, rest `leap_rest`)

"He leaps over the rats with a dancer's jeté and comes down on one toe in a ring of struck stones."

- Mark: a circle 2.2 m where he lands, 5 m from where he stood toward the Lead Rat's place led 0.4 s (cleared as `executioner.gd` `_clear`).
- Warning: 1.50 s.
- Tell: gather 0-0.35 s, a deep plié, the pipe raised (`leap_plie`); then in the air from 0.35 to 1.40 s along an arc (as the Executioner's `block`: travel between t 0.25 and 0.95, a RISE list for the height), legs split (`leap_air0`, `leap_air1`); the mark fills under him.
- Strike at 1.50 s: `leap_land`, on one toe, the other leg flung back high, the pipe out; the stones split under the toe.
- Recovery 1.2 s, exposed: `curtsy` (exists), a mocking bow.
- World: `Impact.boom(colony, focus, 2.2, 4.0, 7.0, 1.0, -1, true, "impact", self)`; `great_crater` at 0.5; jolt.

## The behaviour spec for the Astra lane

Build from existing art; where a drawing is missing ask `drawing()` for the pose key named here and list it as art needed. Do not change any `*_meshes.gd`: the Opus lane owns those and has already wired `drawing()` for the action names below (they fall back to a drawn pose until step 4).

### 1. Playground (`scripts/modes/endless/playground.gd`, `hunt.gd`, `catcher.gd`, `doctor.gd`, `piper.gd`), first, in a commit of its own

- Moves by name for the first hunter, in addition to `barrage` and `ward`:
  - Rat-catcher: `whistle`, `bait`, `sweep` (the taunt then the rage, as `advance()` does) and `rage` (the rage alone), and the new `drop`, `snare`.
  - Plague Doctor: `flask`, `vapour`, `bleed`, and the new `gape`, `lance`.
  - Piper: `note`, `curtsy`, and the new `reel`, `leap`.
  - Every hunter: `walk=<s>` (stand and walk for s seconds; films the idle and the walk, and lets the Foundry finish cutting before the moves), `bite` (one bite on him while he is open: `figure.struck = age`), `exhausted` (his Ward broken at once: what `ward.gd` `_break_ward()` does, so the exhaustion and the shrug follow), `death` (his Infection to 100 % through `InfectionComponent`, the real fall).
- A move the hunter cannot take now (out of reach) is kept until he can, as today. The Fumigator's `barrage` is refused cleanly (other lane; leave a guard if it is in your way).
- Each starts with `PLAYGROUND move=` as today. Document the new moves in `docs/testing.md` "Playground".

### 2. One frame for the blow (`figure.gd`)

The Executioner's contact gets a fresh exposure (`blow` in `pose()`): the drawing changes on the frame the action starts and `t` is not stepped. Make that list each kind's own: a `const BLOWS := [...]` in each `*_meshes.gd` (the Opus lane has added them to `catcher_meshes.gd`, `catcher_journeyman_meshes.gd`, `doctor_meshes.gd` and `piper_meshes.gd`; a script without one has none; the Executioner's list moves to `executioner_meshes.gd` unchanged) read with `get_script_constant_map().get("BLOWS", [])`. Keep the Executioner's behaviour identical. `braced` (no flinch, no hurt shake) likewise from a `BRACED` list.

### 3. Recoveries as actions of their own

| Hunter | After | Now | Build |
|---|---|---|---|
| Rat-catcher | `rage` | `enter("walk", 2.3)` | `enter("rage_rest", 0.9, true)`, then `enter("walk", 1.4)` |
| Rat-catcher | barrage | `barrage_rest` drawn `taunt` | `Barrage.TURNS["catcher"] = [10.0, "fling", "fling_rest"]` |
| Plague Doctor | `vapour` | `enter("bow", 1.8, true)` | the same, but `pose_action()` returns `vapour_rest` during that bow |
| Plague Doctor | `flask` | `enter("bow", 1.75, true)` | `pose_action()` returns `flask_rest` during that bow |
| Plague Doctor | `bleed` | `enter("bow", 2.0, true)` | `bleed_rest` during that bow |
| Plague Doctor | barrage | drawn `flask`, rest `bow` | `TURNS["doctor"] = [14.0, "dose", "dose_rest"]` |
| Piper | barrage | drawn `note`, rest `curtsy` | `TURNS["piper"] = [16.0, "chord", "chord_rest"]` |

Remember which move a bow follows in a variable set where `enter("bow", ...)` is called; clear it on any other `enter`. Durations and exposure stay as they are; no warning changes. `figure.gd`'s flinch list (`["walk", ..., "bow", "curtsy"]`) gets the rest names whose bows are flinchable (`flask_rest`, `bleed_rest`, `vapour_rest`, `dose_rest`, `chord_rest`), not `rage_rest`, `drop_rest`, `snare_rest`, `fling_rest` (he is fighting his gear).

### 4. Phases the drawing needs

- Piper's Ward: `piper.gd` `pose_action()` returns `ward_tell` while `raid.cast` is his and `raid.cast.left > 0`, `ward_blow` after, `ward` otherwise. `hunt.gd` passes 0.55 as the phase during a Ward (`raid.tick` branch): add a virtual `pose_phase() -> float` (0.55 by default); the Piper returns `1 - left / 2.5` for the tell and `-left / 0.8` for the blow.
- The shrug: while `raid.shrug.active`, `pose_action()` returns `shrug` and the phase `1 - shrug.left / Shrug.WARN` (for every hunter whose `drawing()` knows `shrug`; the others fall back to their walk, so gate it on the three Town kinds and their Journeymen for now).

### 5. Thrown things and prints (`catcher.gd`, `doctor.gd`, `barrage.gd`, `vfx_recipes.gd` from existing recipes)

- Bait: in `catcher.gd`, pick `bait_at` at t 0.70 of the bait and fly the trap token from his hand (`global_position + UP * 2.1`) to it in an arc (apex 2.4 m) over the last 0.30 s, 1.5 times its size in the air and its own size when it lands. The lure and `bait_time` start at the end of the action, as now.
- Barrage traps (`barrage.gd` `_fall`, token `trap`): from his cage (`boss.global_position + UP * 3.0`) in an arc (apex 7 m) to each mark over the warning, 1.6 times its size, spinning; the strike unchanged.
- Barrage bottles (`dose`): each from his hand (`UP * 2.7`) in the flask's arc to its mark, 1.6 times its size, launched when the wave is shown.
- The flask's own bottle (`doctor.gd` `during()`): 1.6 times its size in the air.
- The sweep's bite: at the strike, `trap_snap` at `global_position + heading * 4.3` and a bitten print there (`vfx_areas` `bitten` kind, enemy ink, 1.6 m); grit thrown low along the last third of the arc.
- The vapour's burst: grit along the ring's edge (the Executioner's `ward_swing` grit), the jolt by distance.

### 6. Impact and the freeze (`scripts/game/impact.gd`)

The brief: every heavy blow jolts and shakes the view by distance, hit or miss; the hitstop only when a blow hits the Lead Rat. `Impact._blow` freezes the street whenever the Lead Rat is within `ring + 5`. Change it to freeze only when `lead.health` dropped in that call. This touches every boss that uses `Impact`; tell the orchestrator when you do it (it may belong in one lane for all areas).

### 7. The new attacks (`catcher.gd`, `doctor.gd`, `piper.gd`)

As written under "New attacks", one function a move, each through `enter()`, `arc()`/`circle()` or a segment zone, and the strike in `advance()` when the action ends, as the sweep is now:

- Rat-catcher: turns become `beat_count % 5`: whistle, bait, drop (if within 6 m, else taunt), taunt then sweep, snare (if 4-9 m away, else whistle). The barrage stays as it is.
- Plague Doctor: `beat_count % 6`: flask, lance, vapour, bleed, gape (if within 5 m, else flask), flask (second dose as now).
- Piper: after each note his next free turn is, by turns, a reel (if the Lead Rat is within 4.2 m) or a leap (if within 9 m); otherwise the note as now. The curtsy every third note stays.
- Each new strike: the warning listed, the damage 1.0, `weak = true` in its rest, the rest's length as listed, then `enter("walk", ...)` so that his next move comes no sooner than after the sweep today (2.3 s).
- His Journeyman never takes them (`has_meta("journeyman")`).

### 8. Checks

- Extend `scripts/modes/endless/journeymen_film.gd` `ACTIONS` with `rage_rest` (0.9) for the catcher and the doctor's rest names, so the headless film cuts every drawing. It fails today before reaching them: `_drawings()` reads `ACTIONS[kind]` for every kind it cuts, and the area bosses (`fumigator` first) have no entry ("Invalid access to property or key 'fumigator'"). Use `ACTIONS.get(kind, {"walk": 1.0})` or give them entries; that file is not the Town's, so say so to the orchestrator.
- One small check of the warnings (in `tests/boss_review.gd` or a short `tests/town_tells.gd` registered in the runner): every warning in the table above, read from the live hunter or the `Barrage` waves, is at least as long as listed; each new attack's warning is at least its master's floor (1.05, 1.18, 1.35).
- The headless playground run of every forced move for the three masters and `kind:journeyman` (barrage, ward, exhausted, death) prints `PLAYGROUND PASS`.

### Art the behaviour will ask for (cut in step 4 by the Opus lane)

| Pose keys | What |
|---|---|
| `fling_gather`, `fling_heave`, `fling`, `flung`, `cram0`, `cram1` | the trap row thrown from the cage, and the cage shut and shouldered |
| `drop_gather`, `drop_heave`, `drop_hold0`(b), `drop_hold1`(b), `drop_slam`, `drop_bounce`, `haul0`, `haul1`, `hitch` | the cage dropped; the cage 2.3 m wide on the stones |
| `snare_gather`, `snare_cock0`(b), `snare_cock1`(b), `snare_thrust`, `reel0`..`reel2` | the pole snare; the pole 7.5 m |
| `dose_reach`, `dose_aloft`, `dose_throw` (two hands), `dose_rest` | the four bottles |
| `gape0`(b)..`gape2`(b), `gape_shut`, `tangle0`, `tangle1`, `shake` | the coat's bite; skirts 4.6 m |
| `lance_cock0`(b), `lance_cock1`(b), `lance_lunge`, `lance_back0`, `lance_back1`, `wipe` | the lunge; blade to 6.5 m |
| `chord_breath`, `chord_blast0`..`chord_blast2`, `chord_rest` | three blasts on three arcs |
| `ward_tell0`..`ward_tell2`, `ward_blast` | the Piper's long song and its blast |
| `reel_coil`, `reel_hold0`(b), `reel_hold1`(b), `reel_spin`, `dizzy0`, `dizzy1` | the reel; pipe to 4.4 m |
| `leap_plie`, `leap_air0`, `leap_air1`, `leap_land` | the jeté |
| `shrug0`, `shrug1` (each master) | rising out of exhaustion and throwing the gnawers off |

## Handover

Interim, after step 3 (2026-12-15). Step 4, cutting the new attacks' poses (the table above), waits for the Astra lane's behaviour.

### Commits on `gods-anim`

- `4b30da1f` these lane notes: the pass sheet, the new attacks, the behaviour spec.
- `3050ac13` the Rat-catcher and his Journeyman redrawn.
- `10c8d07c` the Plague Doctor and his Journeyman redrawn.
- `4b30959a` the Piper and his Journeyman redrawn.

Only `*_meshes.gd` of the Town changed: drawings and `drawing()`. No behaviour, no timing, no mark, no damage.

### What was drawn

- Rat-catcher (`catcher_meshes.gd`, 26 to 45 drawings, most 3921 triangles):
  - Sweep: `gather`, `gather1`, then `wind0`/`wind0b` and `wind1`/`wind1b` (the jaws 1.35 to 1.75 times and gaping wider). Then `unwind` from t 0.78, with the pole low and its print cut behind it, and `slam` from t 0.90: the jaws 2 times life, shut in the stones 4.8 m out, the stones heaved and cracked, and the whole sweep's print on the street. The strike drawings squash; the wind-up stretches.
  - `rage_rest`, pre-wired for the behaviour: `slam` held, `slam1` the overshoot, `tug0`/`tug1` the two pulls, `stand2` hitching the cage.
  - Bait: `fish`, `cock0`/`cock1` (a gin trap held up 1.8 times life), `lob` at t 0.70, `lobbed`.
  - Whistle: `breath`, `whistle1`, `whistle0`, `point`.
  - Taunt: four drawings swung as a pendulum (`taunt0`-`taunt3`).
  - Walk: the cage lags a beat (`lag`), the contact drawings sink.
  - Idle: `stand0`, `stand1` (sniffing), `stand2` (hitching the cage).
  - Ward: `wset` (the cage set down), then `ward0`/`ward1`/`ward2` swing the lantern.
  - Exhaustion: `spent2`.
  - Gone: `hold`, `hold1`, `bait`, `bait1`.
  - `fling`, `fling_rest` and `shrug` are pre-wired to the bait throw, the taunt and a rise.
- His Journeyman: the wind-up steps (`warn0`, then `warn1` to t 0.58, then `warn2`), and the strike from t 0.90. `rage_rest`, `fling` and `shrug` are pre-wired. Exhaustion alternates `bait1` and `bait`.
- Plague Doctor (`doctor_meshes.gd`, 26 to 40 drawings, most 3090 triangles):
  - Vapour: `bud`, `bud1` sinking, then `seep0`-`seep2`, the coat opening in three steps with his smoke spilling further at each. At t 0.92 comes `burst`: the coat flung 9 m wide and the smoke lying on the ring's edge.
  - Flask: `pour`, `aloft`/`aloft1` (the flask growing), `throw`, `after`, `settle0`, `settle1`.
  - Bleeding: `draw`, `reach`, `lancet` (the cut), the drain held (`lancet1`/`lancet2`), and `swell`.
  - Walk: on the staff, planted ahead, vaulted, left behind.
  - Idle: `stand0`/`stand1`.
  - Ward: smoke in three drawings.
  - Bow: rises at its end.
  - `vapour_rest`, `flask_rest`, `bleed_rest`, `dose_rest`, `dose` and `shrug` are pre-wired.
- His Journeyman: hunches to t 0.55, the fumes from there and all of them at t 0.88. The drain is held. The bow rises. Exhaustion is `fall1` and `spent`.
- Piper (`piper_meshes.gd`, 27 to 32 drawings, most 2865 triangles):
  - Note: `note0` to t 0.22, then the breath in two steps with the pipe raised and the bell filling (`breath0`/`breath0b`, `breath1`/`breath1b`). The `blast` comes at t 0.58, on the capture: the bell 1.8 times and the pipe 1.6 times, so the bell is as wide as the lane, and he is thrown back on his heel. Then `note2`/`note3` held, and `note1`.
  - `chord`, `chord_rest`, `ward_tell`, `ward_blow` and `shrug` are pre-wired.
- His Journeyman: `play2` (the loudest) from t 0.58, on the capture. Exhaustion is `fall1` and `spent`.

### Telegraphs, before and after

No warning changed: this step drew and timed drawings only. Every row of "Telegraphs as they are" above is the same after.

| Attack | Before | After |
|---|---|---|
| Rat-catcher sweep | 1.05 (1.30 after a lost dog) | 1.05 (1.30) |
| Rat-catcher trap row | 1.48 | 1.48 |
| Plague Doctor flask | 1.35 | 1.35 |
| Plague Doctor vapour | 2.00 | 2.00 |
| Plague Doctor bottles | 1.18 each | 1.18 each |
| Piper note (to the capture) | 0.99 | 0.99 |
| Piper chord | 1.35 each | 1.35 each |
| Piper Silent lanes | 2.50 | 2.50 |

### Checks

All ran through the runner, headless, with `-LockWaitSeconds 600`:

- Quick suite: `PASS run_checks`, `CHECKS_QUICK checks=138 failures=0`.
- `--endless-check --seed=43`: `PASS endless`, `ENDLESS_FLOW checks=357 failed=0`.
- `--endless-check --boss-review`: `PASS endless`, `BOSS_REVIEW checks=28 failed=0`.
- Playground, forced `barrage,ward`, for `catcher`, `catcher:journeyman`, `doctor,doctor:journeyman` and `piper,piper:journeyman`: four runs, each `PASS endless` with `PLAYGROUND PASS reason=limit age=45.02`.
- `--endless-probe --journeymen-film`: `FAIL`, as noted under "8. Checks"; this file was not touched here.
  - The Town's lines before the failure: `JOURNEYMEN_FILM ok=true`.
  - `cut_catcher_journeyman`: 20 drawings, worst 13.4 ms, most 1742 triangles.
  - `cut_doctor_journeyman`: 23 drawings, worst 5.9 ms, most 2251 triangles.
  - `cut_piper_journeyman`: 31 drawings, worst 7.1 ms, most 1769 triangles.
- `preview.py`: every drawing of the three masters printed, within the 6000-triangle budget (most 3921).

### Films

`builds/anim/pass/` is ignored by git and stays local. Each film was made with `--playground-moves=barrage`, 1050 frames at 30 a second, 1280x720. The `PLAYGROUND` lines are in the `.txt` beside each film.

- `catcher_after.mp4`: the barrage starts at frame 175, a second one at about 690, and a sweep's gather at 1038.
- `doctor_after.mp4`: the barrage at frame 201, the bleeding at about 444-474, and the vapour at 948-1008 (the burst on 1005).
- `piper_after.mp4`: the barrage at frame 174, and a note at 584-634 (the blast on 616-618).
- `catcher_before.mp4`: only the first 8 s of fight. The disk filled while it was filming, and the frames after that are empty.
- Contact sheets: `*_overview.jpg`, `c_strip_*.jpg`, `c_fling_672.jpg`, `c_sweep_1010.jpg`, `d_strip_*.jpg` and `p_note_576.jpg`. The figures that print pale with an ink line are the hit flash (`figure.gd` `flash`), not the drawings.

### Not done, and why

- The C: drive was full while this ran: 0 to 1000 MB free, filled again by something outside this worktree.
  - Films were kept to one 35 s film a master, and each film's frames were deleted as soon as it was encoded.
  - There are no before films of the Doctor and the Piper. Their before drawings are in `builds/pv/doctor_all.png` and `piper_all.png`, printed by `preview.py`.
  - There are no rendered films of the Journeymen or of the Wards.
- A sweep's strike was not caught on film; the camera follows the Lead Rat and he stood at the frame's edge. The playground moves in the spec (`sweep`, `walk=<s>`) would film it.

## Handover, step 4 (2026-12-15)

The poses the behaviour asks for ("Art the behaviour will ask for") are cut, wired in `drawing()` and filmed in the street on Astra's behaviour (`gods` at `ea47e72c`, merged into `gods-anim`). The two extras the coordinator gave are done too: the Lead Rat's figure shows the Swipe's beat, and the Swipe's mark is recut as one cut of the teeth.

### Commits on `gods-anim`

- `0344a714` Rat-catcher: the cage drop, the pole snare, the trap row's fling and the shrug.
- `2b0b6e7d` Plague Doctor: the coat's bite, the lancet's lunge, the four bottles and the shrug.
- `f75fb514` Piper: the chord, the Ward's song, the reel, the jeté and the shrug.
- `ca24b64b` The drawings that strike the stones far out lean less, as the Executioner's sweeps do.
- `a3f2c4e1` Merge of `gods` (Astra's Town behaviour).
- `89cb6e5e` The leap's drawings add no height: `piper.gd` lifts him (up to 2.6 m, 0.35-1.40 s).
- `ab1ffbbf` The chord's blasts land on the strikes (1.35, 1.90, 2.45 s), and the drawings add no turn: `barrage.gd` turns him onto each arc.
- `e71920d4` The Lead Rat's figure shows the Swipe's beat, and the Swipe's mark is one cut of the teeth (the two extras).
- `80c6c34e` This handover.

### What was drawn

Most triangles of any drawing, from `preview.py`: Rat-catcher 4467 (73 drawings), Plague Doctor 3176 (65), Piper 3453 (56). All under the boss budget of 6000. The gallery cuts all three masters' drawings in 60 ms.

- Rat-catcher (`catcher_meshes.gd`):
  - `drop`: `drop_gather` (the squash), `drop_heave`, the cage held overhead in two sizes, two boil drawings each (`drop_hold0`/`0b` at 1.3 times, `drop_hold1`/`1b` at 1.6). `drop_rest`: `drop_slam`, the cage on its mouth 3.2 m ahead, 2.1 by 2.6 times its size, its bars bowed out, the stones heaved and cracked round its foot, he bent over it with his hands on its back; `drop_bounce`; `haul0`, `haul1` by the straps, which drag; `hitch`.
  - `snare`: `snare_gather`, then a low pike guard in two steps with boils (`snare_cock0`/`0b`, `snare_cock1`/`1b`), the jaws ahead and gaping wider. `snare_rest`: `snare_thrust`, the pole drawn out until the jaws bite 7.5 m away, his back foot kicked up; `reel0`-`reel2`, the pole shorter at each.
  - `fling`: `fling_gather`, `fling_heave` (the cage swung down), `fling` (up, the lid open), `flung`, `cram0`, `cram1` (the lid shut, shouldered). `fling_rest` keeps the taunt.
  - `shrug`: `shrug0` (on a knee, bare-headed, your rats on him), `shrug1` (the pole snatched up, the hat flying, the rats flung off).
- Plague Doctor (`doctor_meshes.gd`):
  - `gape`: `bud`, `bud1`, then the coat spread in three steps to the 4.6 m edge with boils (`gape0`/`0b` to `gape2`/`2b`, his glint on `gape2`). `gape_rest`: `gape_shut` (the skirts snapped together ahead of him, his hands crossed at 4.4 m), `tangle0`, `tangle1`, `shake`, the bow.
  - `lance`: `draw`, then `lance_cock0`/`0b` and `lance_cock1`/`1b` (glint on `lance_cock1`). `lance_rest`: `lance_lunge`, the blade drawn to the end of the 6.5 m cut; `lance_back0`, `lance_back1`, `wipe`.
  - `dose`: `dose_reach`, `dose_aloft` (the bottle at 1.6 times), `dose_throw` and `dose_throw1` alternating, a throw on each release (0, 0.46, 0.92, 1.38 s). `dose_rest`.
  - `shrug`: `shrug0`, `shrug1`.
- Piper (`piper_meshes.gd`):
  - `chord`: `note0`, the breath (`breath0`(b), then `chord_breath`(b), the bell fuller), then `chord_blast0`, `1`, `2` on the three strikes, the bell 1.5, 1.8 and 2.1 times and the legs changed at each, the note held between. `chord_rest`: bent double over the pipe, then the curtsy.
  - `ward_tell`: `ward_tell0`-`2` on one toe, the pipe straight up and the bell fuller at each. `ward_blow`: `ward_blast`, the bell twice its size to the sky.
  - `reel`: `reel_coil`, then the pipe held out to his side on one toe in two lengths with boils (`reel_hold0`/`0b`, `reel_hold1`/`1b`), the bell over the 4.2 m ring at 4.4 m. `reel_rest`: `reel_spin` (round, the ring the bell swept cut at its height), `dizzy0`, `dizzy1`, `spent0`.
  - `leap`: `leap_plie` (the squash), then `leap_air0` and `leap_air1` (split side to side so it reads from above). `leap_rest`: `leap_land` on one toe, the other leg flung back, the stones split under him; then the curtsy.
  - `shrug`: `shrug0`, `shrug1`.
- `SHOWN` has eight entries for all three. In step 3 I left ten and nine, and `gallery.gd` `_beside` places eight. That was a slip, and it is now fixed.
- Every cage takes new uneven rows (`-0.70, -0.36, 0.20, 0.62`), and its front face is missing a bar.

### The extras

- The Lead Rat's beat (`lead_figure.gd`, `rat_meshes.gd` `lead_glare`): in Endless the Swipe cuts the moment its charge is full, so the rig's "ready" and its flare almost never show. The figure reads `eye_charge()` instead. From 0.62 of the charge until the cut, both eyes burn red: each slit is filled red down to a bone lower lid, and the red runs back down the neck to nothing on either side of the crown, the right longer. As they catch, a red star with a bone heart in an ink line is struck off the right eye, out beside the head and clear of the crown badge. It takes five drawings at twelve a second (0.8, 1.55, 1.2, 0.8 and 0.42 of its size, its longest ray 0.48 m at the peak), faces the page and is skipped under reduced motion. At the cut the eyes go out. Each pose's eyes are cut over that pose's own head, so they hold through the run and the bite. From the game's camera the crown badge covers most of the head and the rat is already lined in red, so the burning eyes barely show. The star carries the beat: in the films it shows for the third of a second before every cut.
- The Swipe's mark (`vfx_area.gdshader` `teeth()`, kind `TEETH` in `vfx_areas.gd`, used by the `swipe` recipe only when the Lead Rat passes its half arc): it was four claws raked aslant. Simulated at 1.6 m against the hit, they reached 0.9 of the reach, left one side of the 144-degree arc empty and trailed behind the other flank. It is now four tooth cuts dragged round the whole arc from one side to the other. The outer cut sits on the edge of the reach and the inner ones come in a beat late, each round its own centre and none as long as another (spacing 0.12 to 0.20 of the reach, lengths 1:2.5). Red shows in the first and third where they land. The other moves that print the claws (the Glutton, the Pale Rider, the folk) are unchanged.

### Where the drawings differ from the table

- The bottles are thrown overhand and sidearm in turn, one hand to a throw, not with two hands: four releases 0.46 s apart leave no time to bring both hands up.
- The snare's guard is low, a pike held at the hip, and not the jaws by the ear: from above, a pole by the ear hides under the hat.
- The cage overhead is 1.3 and 1.6 times its size, not 1.35 and 1.8. At 1.8 it covered him to the knees from above.
- He hauls the cage back twice, not three times, to fit `drop_rest`.
- The fling draws no traps in the air. Astra's tokens are the traps, so drawn ones would double them. `fling_rest` keeps the taunt.
- The leap's height and the chord's turns belong to the behaviour (`piper.gd` lifts him, `barrage.gd` turns him onto each arc). The drawings add neither.

### Checks run (all through the runner, one at a time, after the merge unless marked)

- Quick suite: PASS, `CHECKS_QUICK checks=138 failures=0` (before the merge and again with the Lead Rat's work).
- `--endless-check --seed=43`: PASS, `ENDLESS_FLOW checks=357 failed=0`.
- `--endless-check --boss-review --seed=43`: PASS, `BOSS_REVIEW checks=63 failed=0`. Before the merge it was 28 checks, all passed.
- `--endless-probe --seed=43 --journeymen-film`: PASS, `JOURNEYMEN_FILM ok=true`. The Town's Journeymen cut in 100 to 145 ms, worst drawing 13.6 ms, most triangles 2251.
- Gallery, rendered at 1920x1080 (`--boss-gallery=catcher,doctor,piper --gallery-tag=s4`, before the merge): PASS, every drawing cut in 60 ms. Sheets: `builds/shots/s4_*_sheet0-2.png`.
- Headless playground, Piper (`--rats=32 --steady`, every move): PASS, `PLAYGROUND PASS reason=limit`.
- Rendered playground films, 1280x720, fixed fps, `--god`: Rat-catcher, Plague Doctor, Piper twice, and two short runs of the Lead Rat's star. All PASS, with no script errors in the logs.

### Films (contact sheets in `builds/pv/`; the frames are deleted)

- Rat-catcher, `--rats=30`, moves `walk=1,drop,snare,barrage,bite,ward,exhausted,death` (`cf_moves.txt`).
  - `cf_drop.jpg`: the cage grows overhead in steps, slams on the circle with the rats thrown off, and is hauled and hitched.
  - `cf_snare.jpg`: the guard, then the pole run out across the circle to the jaws, then reeled back shorter at each step.
  - `cf_fling.jpg`: the cage swung down and up with the lid open, the tokens flying, then crammed and shouldered.
  - `cf_shrug.jpg` and `cf_shrug2.jpg`: the shrug (on a knee, bare-headed, then the pole snatched up) before the death.
- Plague Doctor, `--rats=30`, moves `walk=1,gape,lance,barrage,bite,ward,exhausted,death` (`df_moves.txt`).
  - `df_gape.jpg`: the coat spread to the edge, then snapped shut ahead of him on the rats.
  - `df_lance.jpg`: the blade drawn out the length of the cut, then recovered and wiped.
  - `df_dose.jpg`: the throws alternate on the releases.
  - `df_shrug.jpg`: the shrug.
  - `df_teeth.jpg`: the recut Swipe at full size.
- Piper, first `--rats=0`, moves `walk=1,reel,leap,barrage,bite,ward,exhausted,death` (`pf1_moves.txt`; `pf_over`, `pf_reel`, `pf_leap`, `pf_lead`, `pf_swipe`). Then `--rats=30`, moves `walk=1,reel,barrage,ward,exhausted,death` (`pf2_moves.txt`).
  - `pf2_reel.jpg`: the bell held out over the ring, then the swept ring cut black at bell height as the rats are yanked in, then dizzy.
  - `pf2_chord.jpg`: the breath, then three blasts, the bell bigger at each and pointing along each arc as it strikes. Then he is bent double.
  - `pf_leap.jpg`: the split in the air, and the landing on one toe with the stones split.
  - `pf2_shrug.jpg`: the Ward's song.
- The Lead Rat's star, `--rats=0` (`lf_spark.jpg`, `lf_spark3.jpg`): five drawings beside the head, then the teeth.

### Not done

- The Journeymen's shrug is not cut. Their `*_journeyman_meshes.gd` (Astra's wiring) shows it with poses they already have: the Rat-catcher's man uses `bait` and `call0`, the Doctor's `spent` and `flinch`, the Piper's `spent` and `skip0`. To cut one: two drawings each, on a knee with your rats on him, then flinging them off, at the Journeyman's own size.
- In the playground the camera follows the Lead Rat, and the bosses stand about 4 m north of it, at the top edge under the boss bar. The reel's hold, the Ward's song and the Piper's shrug were filmed there, partly under the bar. `--rats=30` widens the page but does not move him. A playground camera framed on the boss would need a change in `playground.gd`, which is Astra's.
- The burning eyes barely show under the crown badge (see the extras). If they should read on their own, the badge or the rat's red line would have to give way. Both belong to other lanes.
- The Doctor's bottles are small in flight at the playground's range when he stands over the Lead Rat. The throws read, but I did not film him at range.
- No sound (as briefed). Nothing was sent to the owner.

## Step 4 leftovers (drawn by the Elites lane, Opus, 2026-12-15)

### Commits (branch `gods-elites`)

- `94476ba2` The Journeymen's shrug.
- `e42104ba` The Doctor's bottle flies as large as he holds it.

### The Journeymen's shrug

Two drawings each in the `*_journeyman_meshes.gd`, wired as the masters' are (`shrug0` to t 0.45, `shrug1` to 0.8, then `walk1`), in place of the stand-ins (`bait`/`call0`, `spent`/`flinch`, `spent`/`skip0`):

- Rat-catcher's lad: `shrug0`, on a knee, the pole held across over his head; `shrug1`, up, the pole swung high and his rat flung off its end.
- Doctor's: `shrug0`, on his knees, arms over his mask, the cane down; `shrug1`, up, the coat flung open, arms wide, the cane swept round.
- Piper's boy: `shrug0`, sat in the road, arms over his head, the whistle thrown down; `shrug1`, up on one foot, the whistle snatched up, the cloak flung.
- Your rats (`gnawers`, `_gnawers()`, from a `RATS` list in each file): four on him while he is down, standing a little off his outline so that they read against it, and flung clear as he rises. They are cut a fifth larger than the masters' rats, because the lads are drawn at 0.8.
- Most triangles: 2310, 2787 and 2357 (`JOURNEYMEN_FILM`).

### The Doctor's bottles

`marks.gd fly_flask` already flew the bottle at 1.6 times its token. But the token was cut at size 1.0, smaller than the flask drawn in his hand (`fsize` 1.25). So in the air it was only 1.28 times the flask he holds, and less than the 1.6 he holds it at aloft. The token is now cut at the flask's own size, so it flies at 1.6 times life: 2.0 m tall, as large as he holds it before the throw. In `doctor_bottles`, thrown at about 5 m, it reads as a black flask between him and the circle. In that film's barrage the Doctor stood on the Lead Rat, so the four bottles went up under him and are not seen.

For the behaviour lane (not drawn):

- The flask flies from 2.7 m over his feet (`fly_flask`), not from his raised hand (about 4.3 m up the drawing in `aloft1`). Starting it at the hand would join the drawing to the flight.
- `doctor.gd _build()` gives his Journeyman the same token at the same size, so the lad's flask flies as large as his master's, much larger than the vial he is drawn with. If it should not, ask 0.8 of the size for a Journeyman.

### Checks

- `--endless-probe --seed=43 --journeymen-film`: `JOURNEYMEN_FILM ok=true`; `cut_catcher_journeyman` 22 drawings, worst 13.8 ms; `cut_doctor_journeyman` 25, worst 6.9 ms; `cut_piper_journeyman` 33, worst 5.6 ms.
- `--endless-check --town-check --seed=43`: `TOWN_FLOW checks=28 failed=0`.
- Headless playgrounds `catcher:journeyman`, `doctor:journeyman`, `piper:journeyman`, `walk=1,exhausted,death`: each `PLAYGROUND PASS reason=limit`.
- The quick suite, `--endless-check`, `--boss-review` and `--first-night-check` passed after these changes (see `elites.md`).

### Films (`builds/anim/pass/`, ignored by git; frames deleted)

- `catcher_jm_shrug`, `doctor_jm_shrug`, `piper_jm_shrug`: 1280x720, fixed 30 a second, 8 rats, `--playground-frame`, moves `walk=1,exhausted,death`. The shrug runs from about frame 244 to 262. `builds/pv/jm_shrug_all.jpg` crops all three at frames 238 to 260: down under the rats, then up and throwing them off.
- `doctor_bottles`: `--playground-frame=18`, moves `flask,flask,barrage,death`; sheets `builds/pv/doctor_bottles_NN_<move>.jpg`.