# The boss animation pass: the Elites and the Anointed

Lane notes of the Opus lane (branch `gods-elites`), 2026-12-15. The brief is `boss_pass_brief.md` beside this file; the rule is "A boss's attack" in `docs/guidance/woodcut-animation.md`; the worked example is `town.md`. Three parts: the pass sheet (what each action lacks), the new attacks, and the behaviour spec the Astra lane builds from. The handover is at the end.

The eight Elites live in `scripts/modes/endless/elites/`: the fight in `elites.gd` (one `Elite` a fight; `KINDS` gives family, borrowed figure, prop, size, reach, warning and recovery), the drawing in `elites/stage.gd`, the drawings' timetable in `elites/play.gd` (`PLAY`: for each kind and phase, rows of `[until, drawings, drawings a second]`), the cutting in `elites/foundry.gd`, and each one's drawings in `elites/<kind>_meshes.gd`. An Anointed (`anoint.gd`) is one Elite with a second kind's attack: after each blow `_recover()` swaps `kind` and `second`, so it alternates, drawn as itself (`Play.borrowed`).

Times are seconds of the fight's own clock. Damage is the Lead Rat's: every Elite blow is `lead.hit(1.0, ...)`. A recovery is `KINDS[6] * 0.86` seconds of `approach` before the next warning can start; `PLAY[kind]["after"]` draws its first part.

## Telegraphs as they are (measured in the code, 2026-12-15)

| Elite | Attack | Mark | Warning | Damage | After it |
|---|---|---|---|---|---|
| Butcher | the charge | four circles 1.42 m along his path, 2 to 7 m | 0.90 | 1.0 at the warning's end; then he runs the path in 0.34 (`Charge.Trail`) | 2.75 |
| Leper | the cloud | circle 3.05 m on the Lead Rat (cast from 7 m) | 1.20 | 1.0 when it opens, then every 0.75 for 2.5 | 3.87 |
| Sexton | the dig | circle 2.25 m on the nearest corpse, else 1.8 m ahead of him | 1.40 | 1.0; eats the corpse, calls one pilgrim | 4.30 |
| Midwife | the bell | circle 2.35 m 2.4 m ahead of him on the Lead Rat's side | 0.72 | 1.0; calls two carpenters | 2.06 |
| Miller | the sack, twice | circle 4.1 m round him, then circle 5.2 m | 1.15, then 1.10 | 1.0 each | 2.58 |
| Knight | the sweep, then the wall | arc 4.8 m, half 1.03 rad, 0.65 m behind his feet | 0.70 | 1.0; then 1.6 s of wall that pushes the Lead Rat out of the arc and kills followers in it every 0.55 | 1.89 |
| Houndmaster | the dogs (every third turn) | circle 2.35 m 2.4 m ahead | 1.10 | 1.0; two kennel dogs | 2.75 |
| Houndmaster | the bite (Lead Rat within 4 m) | three circles 1.93 m, 2.1 m out at -0.84, 0, 0.84 rad | 0.72 | 1.0 | 2.75 |
| Houndmaster | the fire (beyond 4 m) | three circles 1.48 m round the Lead Rat; three brands fly to them over the last 0.78 | 1.10 | 1.0; scorch prints | 2.75 |
| Torchbearer | the sweep | four circles 1.30 m along his path, 2 to 7 m | 1.00 | 1.0 when it opens, then every 0.75 for 2.5 while he runs the path (0.8 s) | 3.96 |

His shortest warning for 1.0 damage, the floor for a new attack: Butcher 0.90, Leper 1.20, Sexton 1.40, Midwife 0.72, Miller 1.10, Knight 0.70, Houndmaster 0.72, Torchbearer 1.00. An Anointed keeps each kind's own warning and floor.

## The drawings' timetable as it is (`play.gd`)

| Elite | warning | strike phase | after |
|---|---|---|---|
| Butcher | `gather` 0.17, `hold0`/`hold1` at 6 to 0.75, `spring` | charge 0.34: `charge0` 0.09, `charge1` 0.17, `charge2` 0.25, `through` | `past` 0.20, `haul0`/`haul1` at 3 to 1.5 |
| Leper | `gather` 0.20, `hold0`/`hold1` at 6 to 1.03, `tense` | hazard 2.5: `release` 0.25, `cloud0,1,2,1` at 6 to 2.1, `sag0` | `sag0`/`sag1` at 3 to 1.5 |
| Sexton | `gather` 0.20, `hold0`/`hold1` at 4 to 0.82, `plant` to 0.94, `dig0`/`dig1` at 6 | (none) | `raise` 0.17, `raise1` 0.5, `beckon` 1.5 |
| Midwife | `gather` 0.20, `beckon` 0.42, `hold0`/`hold1` at 6 | (none) | `ring` 0.20, `call0`/`call1` at 6 to 0.9, `lower` 1.5 |
| Miller | `gather` 0.25, `lift` 0.42, `hold0`/`hold1` at 6 (both rings) | (none) | `slam` 0.12, `slam1` 0.42, `over0` 0.9, `over1` 1.6 |
| Knight | `gather` 0.20, `hold0`/`hold1` at 4 | wall 1.6: `strike` 0.12, `past` 0.25, `plant` 0.38, `wall0`/`wall1` at 4 to 1.5, `lift` | `lift` 0.5 |
| Houndmaster | `gather` 0.25, `hold0`/`hold1` at 6 | (none) | `loose` 0.25, `point` 0.8, `coil0`/`coil1` at 4 to 1.6 |
| Torchbearer | `gather` 0.20, `hold0`/`hold1` at 6 | hazard 2.5: `sweep` 0.17, `run0`/`run1` at 6 to 0.8, `stoke0`/`stoke1` at 6 to 2.25, `sag0` | `sag0`/`sag1` at 3 to 1.5 |

Every kind walks `walk0`-`walk3` at 7 a second and idles `idle0`/`idle1` at 2. `flinch` is drawn when his Infection jumps by more than 0.4 in a tick; the fall is `fall0`-`fall3` at 0.17, 0.33, 0.50 and 1.15 s, then `dead` (`fall3` bled pale). `STRIKE` names each one's blow drawing for an Anointed's borrowed blow (`charge1`, `release`, `raise`, `ring`, `slam`, `strike`, `loose`, `sweep`).

## The pass sheet

For each attack, the questions of "A pass on one attack"; for each other action, what it lacks. "Now" is what the before films show (`builds/pv/<kind>_before_*.jpg`); "Wanted" is what this pass draws (D, done now in `<kind>_meshes.gd`) or what the spec below asks the Astra lane to build (B). Every new drawing (D) is cut by the Foundry already (it cuts every key in `POSES`), but the timetable in `play.gd` names only the old keys: until the Astra lane lays the rows in section 2 of the spec, a new key is drawn only in the gallery. Redrawn old keys show at once.

Three things hold for all eight and are not repeated below:

- **Hold and boil.** Every hold is `hold0`/`hold1` flickered at 4 or 6 a second: two near-identical drawings, so it trembles and never grows. Wanted (D): a second step `hold2`/`hold3`, the weapon larger and the body wound further, each step a boil pair. (B) the timetable rows that show the first pair for the first half of the hold and the second for the rest.
- **The recovery is walked away.** `Play.pose` gives up the `after` drawings once he moves and 0.42 s have gone (`KEEPS`), and `walk()` moves him on as soon as the phase is `approach`. So whatever the recovery costs him is seen for 0.42 s at most and he is never open for it. Wanted (B): he stands through his `after` rows (spec 3). That is the cost; no warning changes.
- **Bitten, the fall and death.** One `flinch` drawing and the four-drawing fall each, the trophy thrown as he goes. They read; kept.

### Butcher (`butcher_meshes.gd`) — the charge (0.90, then 0.34 of run)

- Gather: `gather` 0.17 s, the cleaver dragged behind. Reads; kept.
- Hold and boil: `hold0`/`hold1` at 6 for 0.58 s. Wanted (D): `hold0`/`hold1` a boil pair with the cleaver 1.25 and 1.3 times life; `hold2`/`hold3`, wound further (twist -62 to -66), the cleaver 1.55 and 1.62 times; his left foot paws the stones out to the side (the scrape printed flat, grit thrown back), deeper in each. `spring` keeps the 1.6 blade.
- How the threat grows: it does not. Wanted (D, B): as above.
- Strike drawing: the blow lands as the warning ends (`_hurt` in `_strike`), on `charge0`, which was a man running with a 1.1 cleaver. Wanted (D): `charge0` stretched flat out behind a cleaver twice life, off the ground (air 0.16), his line of action from the back foot through the blade near 60 degrees off upright, the stones flung from his heels; `charge1` and `charge2` the run, the blade 1.8 and 1.7.
- Overshoot and two returns: `through` (skid) then `past` and `haul0`/`haul1` at 3 a second. Wanted (D): `through` the overshoot, the blade biting the stones past him and the setts heaved there; `past` the first return; `haul0` the second, the blade dragged back with its scrape behind it. A print behind him was tried and dropped: on the leaned page it stood up over his head like horns.
- What the recovery costs: nothing seen (0.42 s, then the walk). Wanted (D): `blown0`/`blown1`, a hand on his knee, the cleaver stood on its point, his back heaving. (B) shown after `haul1` while he stands (spec 2, 3).
- What the world does at the hit: `Impact.land` 0.18 and `stomp` at the first circle. Wanted (B): `stomp` again where the blade bites (the far end of his path) when the run ends, and the jolt by distance there.
- What trails: `Charge.Trail` on the street. Kept.
- Marks: four circles along the path from the warning's start. The drawing now leans along them. Fine.

**Walk.** Four drawings at 7 a second; the cleaver swings. Reads; kept. **Idle.** Two drawings; kept.

### Leper (`leper_meshes.gd`) — the cloud (1.20, then 2.5 s of it)

- Gather: `gather`, the rags winding in; reads.
- Hold and boil: `hold0`/`hold1` for 0.83 s, the knot, all but the same drawing. Wanted (D): `hold2`/`hold3`, tighter and lower, his face's hole opening as he draws the breath in.
- How the threat grows: it does not. Wanted (D, B): as above.
- Strike drawing: `release`, thrown open like a flower. It reads, but nothing of him reaches the cloud 3 to 7 m away; the cloud is a mark and a burst. Wanted (D): the breath itself, out of the hole in his face in five rolls (black, a bone line each, as smoke is cut), up and over and down onto the street 5.6 m ahead, where it lies as a wet print. It boils through `cloud0`-`cloud2`, each thrown a different way.
- Overshoot and two returns: `cloud0,1,2,1` for 1.85 s then `sag0`. Fine as the hazard's hold.
- What the recovery costs: `sag0`/`sag1` flickered at 3, and the crutch jumped between the street and his hand on every drawing (one had it let go, the other held). Wanted (D): both bent double over the crutch he has snatched back, coughing up the last of it; no more jumping.
- World at the hit: `Impact.land` 0.18 and `stomp` once when it opens. Kept.
- Trails: none; the breath is now its own trail.
- Marks: the circle is on the Lead Rat from the warning's start; the breath lands toward it. Fine.

**Walk.** A hop and drag with the bell; reads; kept.

### Sexton (`sexton_meshes.gd`) — the dig (1.40)

- Gather: `gather`, up on his toes; reads.
- Hold and boil: `hold0`/`hold1` at 4 for 0.62 s, then `plant` and `dig0`/`dig1` at 6 (the coffin swings over him; good). Wanted (D): `hold2`/`hold3`, higher on his toes each time and the box swung further over.
- How the threat grows: only in the dig. Wanted (D, B): as above.
- Strike drawing: `raise`, the spade over his shoulder and the street flung up, at the start of `after`. The clods were six-sided nuts, clean geometry. Wanted (D): torn lumps, no two alike, each shedding dirt, bigger and higher; and the pit he took them from: a torn black hole in the stones ahead of him with the setts heaved round it, there from `raise` to `beckon`.
- Overshoot and two returns: `raise1` (falling clods), `beckon` held for a second. Wanted (D): kept, with the pit; (B) `lean0`/`lean1` after `beckon` (leaning on the spade, the box pulling him over), drawn now.
- What the recovery costs: nothing seen. Wanted (D, B): as above.
- World at the hit: `Impact.land` 0.18 and `stomp` at the mark. Wanted (B): grit thrown at the pit (the Executioner's `ward_swing` grit) as `raise` is shown.
- Trails: none. Fine for a dig.
- Marks: the circle at the corpse or 1.8 m ahead. When it is at a corpse 8 m off he digs at his feet: (B) the pit and the clods are drawn ahead of him; that is right only when the mark is. Left as is; owner's eye.

### Midwife (`midwife_meshes.gd`) — the bell (0.72)

- Gather and hold: `gather` 0.2, `beckon` 0.22, `hold0`/`hold1` 0.30 s. Short; there is no room for a second step in 0.72 s. Wanted (D): the bell grows across the pair (1.25, then 1.45 times).
- Strike drawing: `ring`, from over her head to her knee, with three small cuts a side. Nothing reaches the mark 2.4 m ahead. Wanted (D): the bell 1.8 times life; its voice cut larger and longer; and the peal laid on the street out to where the help comes: three broken rings, no two alike, the farthest the widest (flat black, the bone slivers in them).
- Overshoot and two returns: `call0`/`call1` at 6 to 0.9, `lower` to 1.5. Wanted (D): the peal fading in step on the calls (0.7, 0.45 of it), the bell coming back to life size.
- What the recovery costs: `lower`, held. Kept; (B) she stands through it.
- The bell's lip was a closed tube: seen down its mouth it was a disc of enemy ink half a metre across. Wanted (D): a band, the mouth inside it black (enemy ink back to the striking edge).
- World at the hit: `Impact.land` 0.18 and `stomp`. Kept; the carpenters arriving are the rest.

### Miller (`miller_meshes.gd`) — the sack, twice (1.15, then 1.10)

- Gather, lift and hold: `gather`, `lift`, `hold0`/`hold1` for both rings, 2.25 s of the same pair.
- **The first blow has no drawing.** The first ring lands at 1.15 s while he still holds the sack over his head; the phase stays `warning` (`_strike` re-arms it), so the drawing never changes. Wanted (D): `thump` (the sack down in front of him, the ring of setts heaved round it, flour up), `thump1` (it bounces; he hauls), `hoist` (up again); then `hold2`/`hold3`, the second hold, higher, on his toes, the sack 1.15 and 1.2 times. (B) a second timetable for the second turn (spec 4).
- Strike drawing (the second): `slam`. Wanted (D): the sack 1.3 times and flattened, flour higher, the setts heaved; `slam1` the overshoot (him over it), `over0`, `over1` the two returns. Kept in order.
- What the recovery costs: `over1`, bent; (B) he stands through it.
- World at the hit: `Impact.shake` 0.34 and 0.46 and `foe_blow` cracks. Kept; the heaved setts are in the drawing.
- Triangles: 3699 before, 3707 now (the flour's rolls cut with six sides, not seven, to pay for the heave).

### Knight (`knight_meshes.gd`) — the sweep and the wall (0.70, then 1.6)

- Gather: `gather` 0.2; reads.
- Hold and boil: `hold0`/`hold1` at 4 for 0.5 s, the sword up over his helm. Wanted (D): `hold2`/`hold3`, further back, the blade 1.25 and 1.32 times.
- Strike drawing: `strike` 0.12 s from the start of `wall`, a 2.7 m blade on a 4.8 m arc, with the `broom` effect. Wanted (D): the blade 1.55 times (it grows from the guard) so its point is out at the arc's reach, and the arc it went round cut into the street at 3.9 m, nothing where it began and broad at its end.
- Overshoot and two returns: `past`, `plant`, then `wall0`/`wall1`. Wanted (D): `past` with the whole arc printed and the blade 1.3; `plant` and the wall kept.
- What the recovery costs: `lift` for 0.5 s. Kept; (B) he stands through it.
- World at the hit: `Impact.land` 0.32 and `broom`; `plant` throws stones. Kept.

### Houndmaster, Cerberus (`houndmaster_meshes.gd`) — the dogs, the bite, the fire (1.10, 0.72, 1.10)

- All three moves are drawn alike: `gather`, `hold0`/`hold1` (rearing, all three throats up, baying), then `loose`, `point`, `coil0`/`coil1` (the lunge and the heads snapping one after another). That reads for the bite. For the dogs a lunge at nothing follows the call; for the fire the three brands fly from the muzzles while the hound bays to the sky with its jaws away from them.
- Hold: two drawings. Wanted (D): `hold2`/`hold3`, higher, the forepaw clawing, every jaw at its widest.
- Wanted (B): the timetable by move (spec 5). Art for it, cut in step 4: `snarl0`/`snarl1` (the bite's hold: low, forward, the heads drawn back), `breathe0`/`breathe1` (the fire's: heads up and back, smoke at the jaws), `spit` (the fire's blow: three heads thrown forward, jaws wide), `bayed` (after the dogs: stood, the heads turned back to the pack).
- Recovery: `point`, `coil0`/`coil1` (panting). Reads; (B) it stands through them.

### Torchbearer (`torchbearer_meshes.gd`) — the sweep (1.00, then 2.5 s of fire)

- Gather: `gather`; reads.
- Hold and boil: `hold0`/`hold1`, the fire behind him. Wanted (D): `hold2`/`hold3`, lower and further round, the fire 1.45 and 1.6 times.
- Strike drawing: `sweep`. In the film he faces away and the fire is hidden behind him at the very drawing it lands. Wanted (D): the basket swung further out (1.3 m to his left, 2.45 ahead) and the fire twice life, so it shows round him whichever way he faces; the basket's road burnt along the stones ahead of him.
- Overshoot and two returns: `run0`/`run1` (0.63 s), `stoke0`/`stoke1`, `sag0`. Kept, with the road on the runs.
- What the recovery costs: `sag0`/`sag1`, the fire low. Kept; (B) he stands through them.
- World at the hit: `Impact.land` 0.23 and `torch_impact`. Kept.

### The Anointed (`anoint.gd`)

- It is drawn as its first kind with a glory (`+a`); its warnings and its blow again with the glory flared (`+r`, the long rays half as long again, their ends in enemy ink), and for the second kind's blow its own blow drawing for 0.25 s, then its own `after`. Film `anointed_before` (Miller with the Knight's arc): it reads, and the flare is the tell. Kept: no change to `anoint.gd`.
- Wanted (B, later): the flare grown in two steps over the warning, as the holds are (`+r` and a longer `+R`); art cut in step 4 with the holds.

## The new attacks

One new attack for seven of the eight, each chosen by where the Lead Rat stands or by turn, as Cerberus already chooses among three. Cerberus gets none: it has three. Every one hurts as every Elite blow does, `lead.hit(1.0, ...)` once, with no bleed, stun or knockback of its own. No warning is under that Elite's shortest (the floor in the table above). Reach and damage of the old attacks are unchanged. Poses marked "cut in step 4" are drawn when the orchestrator resumes this lane; the rest exist now.

| Elite | The attack (an idea with a verb) | When | Mark | Warning (floor) | Damage | Tell, strike, recovery |
|---|---|---|---|---|---|---|
| Butcher | **The chop.** He brings the cleaver down over his head into the stones in front of him. | Lead Rat within 3.2 m (too close to run at). | One circle, r 1.4, 2.2 m ahead. | 0.90 (0.90) | 1.0 | `chop_raise` 0.2, `chop_hold0`/`chop_hold1` boil to 0.90 (the cleaver over his head, growing); `chop` the blow (cleaver buried, setts heaved); `chop_stuck` 0.4, `chop_wrench0`/`chop_wrench1` to 1.6: it sticks and he wrenches it out, standing. |
| Leper | **The embrace.** He throws himself on the Lead Rat with his arms wide, to hold it to his sores. | Lead Rat within 3.5 m. | One circle, r 1.6, where the Lead Rat stood when warned (at most 3 m out). | 1.20 (1.20) | 1.0 | `lurch_gather` 0.3, `lurch_hold0`/`lurch_hold1` to 1.20 (arms out, swaying); `lurch_air` 0.12 (thrown across; he travels origin to mark in 0.25 s as the Butcher's charge does); `lurch_land` (flat on the stones, arms shut) to 0.6; `lurch_up0`/`lurch_up1` to 1.8, up on the crutch. |
| Sexton | **The coffin.** He swings the coffin off his back and brings it down lid-first. | Lead Rat within 4.0 m (crowding him). Else the dig. | One circle, r 1.9, 2.6 m ahead. | 1.40 (1.40) | 1.0 | `box_shrug` 0.25, `box_hold0`/`box_hold1` to 1.40 (the coffin swung up over him, end on); `box_slam` (flat on the stones, the lid jumped); `box_lid` 0.4 (the lid falls back); `box_hoist0`/`box_hoist1` to 1.9. |
| Midwife | **The cup.** She claps the bell down mouth-first over the Lead Rat, as a cup over a wasp. | Lead Rat within 3.0 m. Else the ring. | One circle, r 1.8, 2.0 m ahead. | 0.80 (0.72) | 1.0 | `cup_lift` 0.2, `cup_hold0`/`cup_hold1` to 0.80 (the bell up in both hands, mouth down, 1.6 then 1.9 times); `cup` the blow (the bell over the mark, its lip on the stones, 2.4 times); `cup_after` to 1.2 (she lifts it off). |
| Miller | **The bowl.** He bowls the sack down the street like a millstone and it flattens what it rolls over. | Every other turn (the double ring on the others). | Four circles r 1.3 along 1.5 to 7.5 m toward the Lead Rat. | 1.20 (1.10) | 1.0, the first circle that holds it | `bowl_back` 0.3 (the sack swung back between his legs), `bowl_hold0`/`bowl_hold1` to 1.20; `bowl` (let go, flat out after it); the sack rolls the lane in 0.5 s (a token, below); `bowl_haul0`/`bowl_haul1` to 1.8, hauling it back on its rope. |
| Knight | **The thrust.** He lunges and drives the point straight down the street. | Every other turn (the arc and wall on the others). | Three circles r 1.0 at 1.8, 3.6 and 5.4 m ahead. | 0.80 (0.70) | 1.0 | `thrust_couch` 0.2, `thrust_hold0`/`thrust_hold1` to 0.80 (the sword drawn back level, the shield forward); `thrust` (lunged, blade 1.6, line of action along the street); `thrust_over` 0.3 (overreached, weight on the front foot); `thrust_back` to 1.2 (back behind the shield). No wall after it: that is the opening. |
| Torchbearer | **The hurl.** He pulls a burning stick out of his bundle and hurls it over the street. | Lead Rat beyond 4.5 m, every other such turn. Else the sweep. | One circle r 1.5 where the Lead Rat stood when warned. | 1.00 (1.00) | 1.0 at the landing, then the fire's ticks as his sweep's (every 0.75 s for 2.5 s, same damage) | `throw_pull` 0.2, `throw_light` 0.2 (lit from the basket), `throw_hold0`/`throw_hold1` to 1.00 (arm back, the stick burning); `throw` (thrown, `brand` token flies the last 0.6 s of the warning, as Cerberus's fires fly); `throw_after` to 1.0. |

Why these: each is the thing that character would do with what he carries when the Lead Rat comes too near or stays too far. The four close ones (chop, embrace, coffin, cup) punish standing next to an Elite whose first attack is a reach attack; the three far ones (bowl, thrust, hurl) reach past his old mark. Each has one big tell (the weapon up and growing) and a standing recovery long enough to be punished.

## The behaviour spec for the Astra lane

Build it in this order; each step can be merged alone. Files are under `scripts/modes/endless/`. Do not touch any `elites/*_meshes.gd`, `parts.gd` or `anoint.gd`: the drawings are this lane's. Never shorten a warning or change a mark's size or damage. Pose keys named here are in `POSES` already unless marked "step 4".

### 1. Playground (`elites/playground_elites.gd`; `playground.gd` only at the `_elites` hooks)

The driver exists (commit 0ca370d8). Add one forced move per new attack, named after it: `chop`, `embrace`, `coffin`, `cup`, `bowl`, `thrust`, `hurl`. Each sets the fight's move before `_warn` (as `jaws` and `fire` do for Cerberus), puts the Lead Rat where the choice wants it (inside 3.2 m for `chop`, beyond 4.5 m for `hurl`, and so on), and prints `PLAYGROUND move=<m> blow=<move> boss=<kind>` as now. Document them in `docs/testing.md` "Playground" beside the rows already there.

### 2. The timetable (`elites/play.gd`)

Replace these rows (the others stay):

```gdscript
"Butcher": {
	"warning": [[0.17, ["gather"], 1.0], [0.45, ["hold0", "hold1"], 6.0], [0.75, ["hold2", "hold3"], 6.0], [END, ["spring"], 1.0]],
	"after": [[0.20, ["past"], 1.0], [0.75, ["haul0", "haul1"], 3.0], [1.5, ["blown0", "blown1"], 3.0]]},
"Leper": {
	"warning": [[0.20, ["gather"], 1.0], [0.62, ["hold0", "hold1"], 6.0], [1.03, ["hold2", "hold3"], 6.0], [END, ["tense"], 1.0]]},
"Sexton": {
	"warning": [[0.20, ["gather"], 1.0], [0.51, ["hold0", "hold1"], 4.0], [0.82, ["hold2", "hold3"], 4.0], [0.94, ["plant"], 1.0], [END, ["dig0", "dig1"], 6.0]],
	"after": [[0.17, ["raise"], 1.0], [0.5, ["raise1"], 1.0], [1.1, ["beckon"], 1.0], [1.9, ["lean0", "lean1"], 3.0]]},
"Midwife": {
	"warning": [[0.20, ["gather"], 1.0], [0.42, ["beckon"], 1.0], [0.57, ["hold0"], 1.0], [END, ["hold1"], 1.0]]},
"Miller": {
	"warning": [[0.25, ["gather"], 1.0], [0.42, ["lift"], 1.0], [1.15, ["hold0", "hold1"], 6.0], [1.27, ["thump"], 1.0], [1.45, ["thump1"], 1.0], [1.62, ["hoist"], 1.0], [END, ["hold2", "hold3"], 6.0]]},
"Knight": {
	"warning": [[0.20, ["gather"], 1.0], [0.45, ["hold0", "hold1"], 4.0], [END, ["hold2", "hold3"], 4.0]]},
"Houndmaster": {
	"warning": [[0.25, ["gather"], 1.0], [0.55, ["hold0", "hold1"], 6.0], [END, ["hold2", "hold3"], 6.0]]},
"Torchbearer": {
	"warning": [[0.20, ["gather"], 1.0], [0.60, ["hold0", "hold1"], 6.0], [END, ["hold2", "hold3"], 6.0]]},
```

and `STRIKE["Butcher"] = "charge0"` (redrawn as the blow; `charge1` is the run now).

- The Miller's first ring falls at 1.15 s of a warning that does not end: `_strike` re-arms it and the phase stays `warning`, and `stage.gd` resets `since` only on a change of phase. So `thump` at 1.15 is the first blow. Take the 1.15 from `Elites.KINDS["Miller"][5]` rather than writing it twice, and check in the playground that `thump` is on screen within one drawing (1/12 s) of the `stomp` of the first ring.
- `Play.anointed()` flares every warning drawing; the new ones add two to four `+r` drawings a kind. The gallery's cut line (`GALLERY cut ... in ms`) and the first frame must stay under 20 ms.

### 3. Recoveries he stands through (`elites.gd`, `elites/play.gd`)

Now `walk()` moves him as soon as the phase is `approach`, and `Play.pose` drops `after` 0.42 s (`KEEPS`) after he moves. So no recovery is seen and none costs him anything.

- `_recover()` sets a new `rest` to the last `until` of `Play.PLAY[k]["after"]` (and of `after:<move>` once moves have their own), `k` the kind drawn (`stage.gd`'s `f.kind`; for an Anointed that is the first kind). `tick()` counts it down; `walk()` keeps `person.velocity` zero while `rest > 0`.
- That is 1.5 s (Butcher, Leper, Midwife, Torchbearer), 1.9 (Sexton), 1.6 (Miller, Cerberus), 0.5 (Knight): all inside the recoveries `KINDS[6] * 0.86` (2.75, 3.87, 4.30, 2.06, 2.58, 1.89, 2.75, 3.96). The next warning still waits for `left`; nothing comes sooner.
- `KEEPS` stays for when he is moved anyway (pushed or carried).

### 4. Moves the drawing needs (`elites.gd`, `elites/play.gd`, `elites/stage.gd`)

- Generalise `hound_move` to `move` (keep `hound_move` as a read-only alias for `check_flow.gd`, or change its one use there). `_warn` chooses per kind by the rules in the table above; `""` is the old attack.
- `Play.pose(kind, phase, since, moving, move := "")` looks up `phase + ":" + move` first, then `phase`. `stage.gd` passes `fight.move`; `Play.borrowed` passes it on too.
- Cerberus, once the step-4 art is cut (rows; the brands leave the muzzles at 0.32 s of a 1.10 warning, `u = 1 - left / 0.78`, so the spit is there and not at the end):
  - `warning:dogs` as the warning above; `after:dogs` `[[0.4, ["bayed"], 1.0], [1.6, ["coil0", "coil1"], 4.0]]` (no lunge at nothing).
  - `warning:bite` `[[0.17, ["gather"], 1.0], [END, ["snarl0", "snarl1"], 6.0]]`; `after:bite` as the `after` now.
  - `warning:fire` `[[0.20, ["gather"], 1.0], [0.32, ["breathe0"], 1.0], [0.50, ["spit"], 1.0], [END, ["breathe0", "breathe1"], 6.0]]`; `after:fire` `[[0.8, ["point"], 1.0], [1.6, ["coil0", "coil1"], 4.0]]`.

### 5. Thrown things and prints

- The prints (heaved setts, scrapes, the pit, the burnt road, the peal, the breath's landing) are in the drawings and go when the drawing changes. Nothing to build.
- The hurl: `Marks.token(person, "brand", 1.0)` flown from his hand to the mark over the last 0.6 s of the warning on `Marks.toss`, laid as Cerberus's fires are; on landing `fire0`-`fire2` tokens boil on the mark (12 a second) while it burns, and `Vfx.mark(..., &"scorch", ...)` as Cerberus's fire leaves.
- The bowl: a `sack` token rolled along the lane in 0.5 s from `bowl`, turning, redrawn `sack0`/`sack1` at 12 a second; `Vfx.play(..., &"stomp", ...)` at each circle it crosses. The two tokens are drawn in step 4 (`bosses/token_meshes.gd`, owner permitting).

### 6. Impact

- The Butcher's run ends with the blade biting the stones: `Impact.land(lead, goal, 0.12, dir)` and `stomp` at `goal` when `charge` ends (it is drawn in `through`). The first blow's `land` 0.18 stays.
- Every new attack: `Impact.land(lead, centre, 0.28, dir)` at the blow, as the old circles have, and `stomp` for the chop, coffin, cup, embrace; `foe_blow` for the bowl's first circle; `torch_impact` for the hurl. No new freeze: the Lead Rat's own hitstop on gods is enough.

### 7. The new attacks (`elites.gd`)

For each: in `_warn` the choice, the mark (`_circle`), `left` = its warning; in `_strike` its path; in `_hurt` its cause name; `Slayer.SOURCES` names the kind for each cause (`butcher_chop`: Butcher, `leper_embrace`: Leper, `sexton_coffin`: Sexton, `midwife_cup`: Midwife, `miller_bowl`: Miller, `knight_thrust`: Knight, `torchbearer_hurl`: Torchbearer). None of the causes is in `lead_rat.gd`'s bleed, stun or knockback list.

- Chop, coffin, cup: one circle, `_hurt()` at the warning's end, then `_recover()`; the after rows are `after:<move>` from the table.
- Embrace: as the Butcher's charge but one circle: `phase = "charge"`, `left = 0.25`, he travels `origin` to `goal`; hurt at the warning's end, then `_recover()`. No `Charge.Trail`.
- Bowl: four circles along the lane; hurt once, at the first circle that holds the Lead Rat, as the Butcher's do; the sack token rolls in `phase = "hazard"` for 0.5 s, then `_recover()`.
- Thrust: three circles in a line; hurt once; `_recover()` with no `wall`.
- Hurl: one circle; at the warning's end `phase = "hazard"`, `left = 2.5`, ticks every 0.75 as the Torchbearer's sweep, but he does not travel (`tick()` moves the Torchbearer in `hazard`: skip that for the hurl).
- The Anointed: a move belongs to the kind acting (`kind` at `_warn`), so it works when borrowed; `Play.borrowed` shows the drawn kind's own blow for 0.25 s, as now.

### 8. Checks

- A tells check (in `check_flow.gd` beside the Cerberus check, or in the boss review): for every kind and every move, the warning `left` at `_warn` is no less than the floor in "Telegraphs as they are" (0.90, 1.20, 1.40, 0.72, 1.10, 0.70, 0.72, 1.00), every mark's radius and every `lead.hit` damage is as in the tables, and every key in `PLAY` (with moves) is in its kind's `POSES` (or its `+a`/`+r`).
- A rest check: after `_recover()`, `person.velocity` is zero for `rest` seconds and the next `_warn` is no sooner than `KINDS[6] * 0.86`.
- The playground, headless, with every forced move of every kind and an Anointed (`miller:knight`), `PLAYGROUND PASS`; and rendered films of each move (`builds/film.ps1`) for this lane's timing pass by eye.

## Art the behaviour will ask for

Drawn in step 4, after the behaviour above is in, in the files named.

| Elite | File | Keys | Pose |
|---|---|---|---|
| Butcher | `butcher_meshes.gd` | `chop_raise`, `chop_hold0`, `chop_hold1`, `chop`, `chop_stuck`, `chop_wrench0`, `chop_wrench1` | the cleaver over his head in both hands, 1.3 to 1.6 times; buried to the eye in the stones 2.2 m ahead, setts heaved; one foot on the stones wrenching it out |
| Leper | `leper_meshes.gd` | `lurch_gather`, `lurch_hold0`, `lurch_hold1`, `lurch_air`, `lurch_land`, `lurch_up0`, `lurch_up1` | arms and rags out wide, swaying; thrown flat across 2.5 m; face down with arms shut; up on the crutch |
| Sexton | `sexton_meshes.gd` | `box_shrug`, `box_hold0`, `box_hold1`, `box_slam`, `box_lid`, `box_hoist0`, `box_hoist1` | the coffin swung up end-on over him; flat on the stones ahead with the lid jumped and dirt out of it; heaving it back up |
| Midwife | `midwife_meshes.gd` | `cup_lift`, `cup_hold0`, `cup_hold1`, `cup`, `cup_after` | the bell up in both hands mouth down, 1.6 then 1.9 times; the bell down over the mark 2.4 times, its lip on the stones and the peal under it |
| Miller | `miller_meshes.gd` | `bowl_back`, `bowl_hold0`, `bowl_hold1`, `bowl`, `bowl_haul0`, `bowl_haul1` | the sack swung back between his legs on its rope; flat out after it; hauling on the rope |
| Knight | `knight_meshes.gd` | `thrust_couch`, `thrust_hold0`, `thrust_hold1`, `thrust`, `thrust_over`, `thrust_back` | sword drawn back level at the hip, shield forward; lunged on the line, blade 1.6; overreached; back behind the shield |
| Torchbearer | `torchbearer_meshes.gd` | `throw_pull`, `throw_light`, `throw_hold0`, `throw_hold1`, `throw`, `throw_after` | a stick pulled from the bundle; lit at the basket; arm back with it burning; thrown, arm across |
| Cerberus | `houndmaster_meshes.gd` | `snarl0`, `snarl1`, `breathe0`, `breathe1`, `spit`, `bayed` | low and forward with the heads drawn back; heads up and back with smoke at the jaws; all three heads thrown forward, jaws wide; stood with the heads turned back to the pack |
| Tokens | `bosses/token_meshes.gd` (owner permitting) | `sack0`, `sack1` | the Miller's sack rolling, two turns of it, 1.2 m |
| Anointed | `anoint.gd` | `+R` | the glory flared further for the second half of a warning |

## Handover (steps 1 to 3 done; step 4 waits for the behaviour)

### Commits (branch `gods-elites`, from `gods` at 4c17e08d)

- `0ca370d8` Playground: the eight Elites and the Anointed, with moves by name (`elites/playground_elites.gd`, the `_elites` hooks in `playground.gd`, `docs/testing.md`).
- `12b611c2` Playground: films say where the first Elite stands (`PLAYGROUND seen` lines while recording).
- `7a4be95f` Butcher, with `Parts.heave` and `Parts.smear` in `parts.gd`.
- `c79adbd4` Leper. `b0767216` Sexton. `b4e63dce` Midwife. `a90c6b0c` Miller. `8f42519f` Knight. `6374c9f3` Torchbearer. `4cd4e322` Cerberus.
- `fe300dce` and the commit after it: these notes.

### What changed, by Elite and action

Seen at once in the game (old keys redrawn):

- **Butcher.** Hold: `hold0`/`hold1` a boil pair, the cleaver 1.25 and 1.3 times, the left foot pawing a scrape beside it. Blow: `charge0` flat out off the ground behind a cleaver twice life; `charge1`, `charge2` the run with stones flung from his heels. Overshoot: `through` bites the stones past him and heaves the setts. Returns: `past`, then `haul0`/`haul1` dragging the blade back over its own scrape.
- **Leper.** Blow: `release` and `cloud0`-`cloud2` breathe five smoke rolls out of his face, up and down onto the street 5.6 m ahead, a wet print where they land, each drawing thrown a different way. Recovery: `sag0`/`sag1` bent double over the crutch; the crutch no longer jumps from the street to his hand.
- **Sexton.** Blow: `raise`, `raise1` throw torn clods (they were six-sided nuts); the pit he dug, a torn hole with heaved setts, stays through `beckon`.
- **Midwife.** Hold: the bell grows 1.25 and 1.45. Blow: `ring` with the bell 1.8 times and a longer voice; the peal laid on the street in three broken rings out to where the help comes, fading on `call0`, `call1`. The bell's lip is an open band: the enemy-ink disc down its mouth is gone.
- **Miller.** Blow: `slam` with the sack flattened 1.3 times and the setts heaved round it; `slam1` with the flour higher.
- **Knight.** Blow: `strike` with the blade 1.55 times (from the guard) out to its arc, and the arc cut in the street at its reach; `past` the same, blade 1.3.
- **Torchbearer.** Blow: `sweep` swung wider, the fire twice life; the basket's road burnt along the stones on `sweep`, `run0`, `run1`.

Drawn and cut, waiting for the timetable rows of spec 2 and 3: `hold2`/`hold3` for all but the Midwife; Butcher `blown0`/`blown1`; Sexton `lean0`/`lean1`; Miller `thump`, `thump1`, `hoist`.

### Telegraphs before and after

No warning, mark, reach or damage was changed by this lane: every row of "Telegraphs as they are" stands as measured. Only `*_meshes.gd` and `parts.gd` changed in the game; `elites.gd`, `play.gd` and `stage.gd` are untouched. The spec keeps every warning at or above that table.

### Triangles (gallery, `GALLERY_TRIS ... most=`)

Butcher 2430 (2302 before), Leper 2930, Sexton 2585, Midwife 2867, Miller 3707 (3699), Knight 2071, Cerberus 3256 (3256), Torchbearer 2828. All under 3000 but the Miller and Cerberus, which were over before. `GALLERY cut 194 drawings in ms 1594 mean_tris=2508`: the Foundry's worker cut every drawing, the new ones included, in 1.6 s; nothing on the first frame.

### Checks (all through the runner, one at a time, `-LockWaitSeconds 600`)

- Quick suite: `PASS run_checks`, `CHECKS_QUICK checks=138 failures=0`.
- `--endless-check --seed=43`: `PASS endless`, `ENDLESS_FLOW checks=357 failed=0`.
- `--endless-check --boss-review --seed=43`: `PASS endless`, `BOSS_REVIEW checks=63 failed=0`.
- Playground, headless, `walk=2,strike,strike,bite,death`, for each of the seven; `walk=2,dogs,jaws,fire,bite,death` for Cerberus; `miller:knight` for an Anointed: nine runs, each `PASS endless` and `PLAYGROUND PASS reason=limit age=40.02`, every move printed.
- Gallery, rendered, `--elite-gallery=sheets`: `PASS endless`, the `GALLERY_TRIS` lines above, `GALLERY_DONE`. Its sheets are in `builds/test-runs/20261215-080428-11204-4168b49b/endless/`.
- No check of mine was added: the tells check and the rest check (spec 8) belong with the behaviour.

### Films (`builds/anim/pass/`, ignored by git)

Rendered at 1280x720, fixed 30 a second, 8 rats, the same moves before and after; the move frames are in the `.txt` beside each film; contact sheets of 36 frames from each move are `builds/pv/<tag>_NN_<move>.jpg`. Frames were deleted once the sheets were made.

| Film | Moves (frame) |
|---|---|
| `butcher_before/after` | walk 15, strike 105, strike 225, bite 342, death 357 |
| `leper_before/after` | 15, 105, 330, 555, 570 |
| `sexton_before/after` | 15, 105, 276, 444, 459 |
| `midwife_before/after` | 15, 105, 186, 267, 282 |
| `miller_before/after` | 15, 105, 249, 391, 406 |
| `knight_before/after` | 15, 105, 231, 354, 369 |
| `houndmaster_before/after` | walk 15, dogs 105, jaws 255, fire 372, bite 485, death 500 |
| `torchbearer_before/after` | 15, 105, 327, 548, 563 |
| `anointed_before/after` (`miller:knight`) | walk 15, Miller's blow 75, Knight's blow 198, death 342 |

### Not done, and why

- The timing: the new holds, the Miller's first blow, the recoveries and Cerberus's moves need `play.gd` and `elites.gd`, which are behaviour. They are spec 2 to 4, with the rows written out.
- The seven new attacks and their drawings (step 4): poses are named above; they are drawn once the moves exist, so their timing can be set by eye in the playground.
- The Torchbearer's sweep, filmed from behind: the wider swing and the larger fire help in the gallery, but in `torchbearer_after_01_strike.jpg` the camera, on the Lead Rat, still has the basket at the crop's edge. Judge it in the film; if it still hides, the fix is in the drawing (the basket further round to his right), step 4.
- The Knight's wall (`wall0`/`wall1`) still stands a second all but still: a boil pair of the same drawing. Left for step 4 with the thrust.
- The Sexton digs at his feet when his mark is at a corpse 8 m away: the pit is drawn ahead of him. Owner's eye: is it the corpse he digs or the street?

### For the owner's eye

- The street prints (scrapes, heave, peal, the arc, the burnt road) are flat black with bone slivers, under the figure; on the leaned page a print behind a figure stands up over its head, so every print is ahead of or beside the figure. The Butcher's run print behind him was dropped for that reason.
- The Leper's breath is the biggest change: smoke rolls in black with a bone line, out of his face to the cloud. It is the one drawing that reaches his mark.

## Handover, step 4 (the new attacks drawn and timed by eye)

Astra's behaviour (f39ea28c, merged at 1575a874) was in when this began; the branch was `gods` at 14c91efd.

### Commits (branch `gods-elites`)

- `d10c3159` Butcher: the chop.
- `f614a63b` Leper: the embrace, and its `charge:embrace` row.
- `f2863fd1` Sexton: the coffin.
- `ca9f3945` Midwife: the cup, and its `warning:cup` row.
- `8407dad4` Miller: the bowl; `sack0`/`sack1` in `bosses/token_meshes.gd`; `elites.gd` rolls the sack instead of the block stand-in. `40587cb1` puts his `fall0` back (the bowl's drawings had been set in after a comment and swallowed it; his fall stopped on it).
- `fe018859` Knight: the thrust, and a wall that pushes.
- `e31c8e70` Torchbearer: the hurl, its rows, and the brand leaving his hand (`elites.gd`).
- `f0a41240`, `d1e50a76` Cerberus: snarl, breathe, spit, bayed; the smoke cut down.
- `4b21772d` Playground: `--playground-frame` holds the first Elite too (it framed only a hunter, so the Elites' films were framed on the Lead Rat and their overhead holds ran off the top).
- `94476ba2`, `e42104ba` the Town's leftovers (see `town.md`).
- These notes.

### What was drawn

Every key in "Art the behaviour will ask for" is cut; none is left to `FALLBACK`.

- **Butcher** (`butcher_meshes.gd`): `chop_raise`; `chop_hold0`/`chop_hold1`, the cleaver up over his head in both fists, 1.42 then 1.55 times, the foot pawing; `chop`, the cleaver buried to the eye across the mark and the setts heaved; `chop_stuck`; `chop_wrench0`/`chop_wrench1`, a foot on the stones and the tip kept where it bit while he heaves.
- **Leper** (`leper_meshes.gd`): `lurch_gather`; `lurch_hold0`/`lurch_hold1`, arms and rags out wide, mouth open, the crutch let fall; `lurch_air`, thrown flat across; `lurch_land`, face down on the mark, arms shut; `lurch_up0`/`lurch_up1`, up on the crutch.
- **Sexton** (`sexton_meshes.gd`): `box_shrug`; `box_hold0`/`box_hold1`, the coffin end-on over him, the spade planted beside him; `box_slam`, flat on the mark, its lid jumped, the stones heaved and dirt thrown; `box_lid`; `box_hoist0`/`box_hoist1`. `_coffin` takes `boxat`, `boxup`, `boxface` and a `lid`.
- **Midwife** (`midwife_meshes.gd`): `cup_lift`; `cup_hold0`/`cup_hold1`, the bell mouth down over her head, 1.6 then 1.9 times; `cup`, the bell down over the mark, 2.4 times, tolling; `cup_after`.
- **Miller** (`miller_meshes.gd`): `bowl_back`; `bowl_hold0`/`bowl_hold1`, the sack swung back on its rope, growing; `bowl`, let go, the rope running out after it; `bowl_haul0`/`bowl_haul1`, hauled back in on the rope. The token's `sack0`/`sack1` are his own sack cut lying and turned over (`_sack`, at 1.0).
- **Knight** (`knight_meshes.gd`): `thrust_couch`; `thrust_hold0`/`thrust_hold1`, the blade couched level beside him and growing; `thrust`, lunged, the shield flung back, blade 1.6; `thrust_over`; `thrust_back`. `wall0`/`wall1` now shove the shield out and crack the stones under it (`thud`).
- **Torchbearer** (`torchbearer_meshes.gd`): a stick in his left hand (`stick`): `throw_pull` over his shoulder, unlit; `throw_light`, its tip in the basket; `throw_hold0`/`throw_hold1`, burning high over his head; `throw`, the arm come through, empty; `throw_after`.
- **Cerberus** (`houndmaster_meshes.gd`): `snarl0`/`snarl1`, low, every head drawn back over the bite, jaws wide; `breathe0`/`breathe1`, reared, the heads thrown up, a curl of black smoke with a bone line out of each throat (`smoke`); `spit`, all three thrown forward at once; `bayed`, stood, the heads turned back over its shoulders to the pack.
- The Anointed's `+R` is not cut: a third glory needs `play.gd anointed()` to list it and the stage to ask for it in the second half of a warning, which is behaviour, not `anoint.gd`.

### The new attacks and their warnings

No warning, mark, reach or damage was changed. Every row is as Astra built it (`elites.gd _warn()`), at or above its Elite's floor:

| Elite | Attack | Warning | Mark | Contact, as filmed |
|---|---|---|---|---|
| Butcher | chop | 0.90 | circle r 1.4, 2.2 m ahead | the cleaver lands buried across the circle on the warning's last frame |
| Leper | embrace | 1.20, then 0.25 travel | circle r 1.6 where the Lead Rat stood, at most 3 m | in the air over the gap, down on the mark at the travel's end |
| Sexton | coffin | 1.40 | circle r 1.9, 2.6 m ahead | the coffin flat over the circle, lid up |
| Midwife | cup | 0.80 | circle r 1.8, 2.0 m ahead | the bell down over the circle |
| Miller | bowl | 1.20, then 0.5 roll | four circles r 1.3, 1.5 to 7.5 m | the rope runs out, the sack rolls the lane |
| Knight | thrust | 0.80 | three circles r 1.0 at 1.8, 3.6, 5.4 m | lunged down the line of circles |
| Torchbearer | hurl | 1.00 (the brand flies its last 0.6) | circle r 1.5 where the Lead Rat stood | the throw drawn as the brand leaves his hand |

### Timing set by eye (`elites/play.gd`), and what Astra flagged

- **The hurl.** The brand left 3 m over his feet. It now leaves his left hand: `elites.gd` places it where that hand is on the page in `throw_hold1`, turned as the stage turns him (no further than `FAR`) and leaned back `LEAN`, at his size. In `torchbearer_new` it appears at his raised hand, and the `throw` drawing comes on within two frames. The rows: `warning:hurl` pull to 0.12, light to 0.24, hold boiling at 12 a second to 0.40, `throw` 0.40 to 0.58 (the brand leaves at 0.40), `throw_after`; `hazard:hurl` `throw_after` to 0.8, then he stokes.
- **The 0.12 s contacts** on the chop, coffin and thrust: kept. Each contact holds three or four frames at 30 a second before the overshoot drawing and reads as the hit.
- **The embrace** landed 0.12 s into its 0.25 s travel, so he lay on the stones while still sliding. `lurch_air` now holds to 0.2: he is in the air across the gap and lands on the mark.
- **The cup** boiled its two holds at 6 a second. It now grows: `cup_hold0` 0.2 to 0.5, `cup_hold1` to the end.
- **The Miller's first ring against `thump`:** the first ring fills and `thump` comes on within a frame of each other. Kept.
- **Cerberus's spit at 0.32 s:** the three fires leave at 0.32 and `spit` is on from 0.32 to 0.50. Kept.
- **The sack roll** turned 0.6 m up and now turns 1.0 m up, about its middle (the sack is 1.9 m end to end).

### My own open items from step 3

- The Torchbearer's fire at the frame edge: in `torchbearer_new` the basket and its fire stay inside the picture through the sweep. That film was made before `4b21772d`, so the camera holds the Lead Rat, not him; a framed re-film is still to be made (see Films).
- The Knight's wall: `wall1` shoves the shield out with a crack in the stones, `wall0` a lesser one, so the second it stands reads as a push, not a still.

### Triangles (gallery, `GALLERY_TRIS ... most=`)

Butcher 2430, Leper 2930, Sexton 2585, Midwife 2867, Miller 3707, Knight 2071, Cerberus 3382 (3256 before; the smoke is the difference), Torchbearer 2942. Only the Miller and Cerberus are over 3000, as before. `GALLERY cut 244 drawings in ms 2070 mean_tris=2507`: 8.5 ms a drawing on the Foundry's worker, under 20. The gallery prints only the total, so that is a mean: no worst single Elite drawing is printed. The heaviest are the Miller's `slam` and `thump` (3707) and Cerberus's `breathe0`, `breathe1` and `spit` (3382); a first frame that had to cut one of them on the main thread would be the worst case.

### Checks (through the runner, one at a time, after the last change to a drawing)

- Quick suite: `PASS run_checks`, `CHECKS_QUICK checks=138 failures=0`.
- `--endless-check --seed=43`: `ENDLESS_FLOW checks=357 failed=0`.
- `--endless-check --boss-review --seed=43`: `BOSS_REVIEW checks=127 failed=0`.
- `--endless-check --town-check --seed=43`: `TOWN_FLOW checks=28 failed=0`.
- `--endless-check --first-night=0 --first-night-check --seed=43`: `FIRST_NIGHT_CHECK checks=61 failed=0`.
- `--endless-probe --seed=43 --journeymen-film`: `JOURNEYMEN_FILM ok=true`.
- Gallery, rendered at 1920x1080 (`--elite-gallery=sheets`, all eight): `PASS`, the lines above, `GALLERY_DONE`.
- Headless playgrounds (`--god --seed=43 --rats=8`), Astra's rows with `walk=2,<moves>,bite,death`: `miller strike,bowl`, `sexton strike,coffin`, `butcher strike,chop`, `leper strike,embrace`, `midwife strike,cup`, `knight strike,thrust`, `torchbearer strike,hurl`, `houndmaster dogs,jaws,fire,strike`, `miller:knight strike,strike,bowl,thrust`, `knight:butcher strike,chop,thrust,strike`: each `PLAYGROUND PASS reason=limit`, every move printed with its blow.

### Films (`builds/anim/pass/`, ignored by git)

Rendered at 1280x720, fixed 30 a second, 8 rats, `--seed=43`. The move frames are in the `.txt` beside each film; contact sheets are `builds/pv/<tag>_NN_<move>.jpg`. Frames were deleted once the sheets were made. "Framed" means `--playground-frame=18` with `4b21772d` in: the camera holds the Elite, the view 18 m high. The others were filmed before that commit, with the camera on the Lead Rat, so an overhead hold can run off the top of the picture. They were all made after the last change to their drawings. `houndmaster_new` was given `--playground-frame=18` but was made before that commit, so it is not framed on him either. The framed re-film was stopped at the Miller when the coordinator called for this handover. To finish it, run `builds/films_framed.ps1` for the Miller, Knight, Torchbearer and Anointed films, and add the Houndmaster's.

| Film | Moves | Framed |
|---|---|---|
| `butcher_new` | walk, chop, chop, death | yes |
| `leper_new` | walk, embrace, embrace, death | yes |
| `sexton_new` | walk, coffin, coffin, death | yes |
| `midwife_new` | walk, cup, cup, death | yes |
| `houndmaster_new` | walk, dogs, jaws, fire, death | no |
| `miller_new` | walk, strike (the double ring), bowl, death | no |
| `knight_new` | walk, thrust, strike (arc and wall), thrust, death | no |
| `torchbearer_new` | walk, hurl, strike (the sweep), death | no |
| `anointed_new` (`knight:butcher`) | walk, the Butcher's chop, the Knight's thrust, death | no |

### For Astra (behaviour; nothing here needs a drawing)

- **The sack starts under him.** `_roll()` starts the sack at his feet, so for about 0.15 s it is hidden under his figure, while `bowl` already shows it gone and the rope running out. Start the drawn sack at his hands (about 2.2 m ahead, 1.3 m up) and roll it on from there. Keep each circle's hit when the sack's logical path reaches it, so that no circle is hit sooner than now.
- **The hurl flies the Quarantine Master's brand** (`Master._brand`, red fire). The Torchbearer's own fire, in his basket and on the stick in his hand, is black tongues with the enemy's ink. For the brand to stay his own in the air, a token of his lit stick could be cut in `token_meshes.gd` (from `torchbearer_meshes.gd` `flame`) and `_brand()` given it for the hurl. Cerberus's fires would keep the red brand. Owner's eye: red is the player's and the plague's, and these red flames are the Harbour lane's choice.
- **The Anointed's `+R`**, if wanted: `anoint.gd glory()` would take a third size, `play.gd anointed()` would list `+R` for the warning drawings, and the stage would ask for it after half the warning. That adds a cut for every warning drawing of an Anointed.

### Not done

- `+R`, as above.
- In the barrage film the Doctor stood on the Lead Rat, so his four bottles are hidden under him; see `town.md`.