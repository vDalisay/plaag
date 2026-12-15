# Harbour lane notes: the Quarantine Master and the Net-Caster

The Opus lane of the boss animation pass (`boss_pass_brief.md`) for the Harbour. The rule
is "A boss's attack" in `docs/guidance/woodcut-animation.md`. The worked examples are
`town.md` and `elites.md`.

## The playground

Commit `64d74fbf` (and `526ee966` for framing) makes both bosses filmable on their own ground:

- `--area=harbour` stands the playground on a row of the Harbour's quays (`playground.gd` GROUNDS, two lines in `round.gd configure_town`): water, its walls, the moored lighter, fisher and rowing boat, and no buildings.
- `pen` and `boat` for the Quarantine Master, `net` for the Net-Caster (`playground_move` in each script).
- `ward=<seconds>` holds a forced Ward that long before breaking it, so the Ward's cast can be filmed.
- `--playground-frame[=<metres>]` holds the view halfway between the Lead Rat and the hunter's middle.

Both kinds already had a Barrage (`barrage.gd TURNS`), so `barrage` works for both. Their Journeymen spawn in the playground (`kind:journeyman`) but never in the game: `vigilance_director.gd JOURNEYMAN_KINDS` holds the Town's four only. They have no `*_journeyman_meshes.gd` and wear their master's drawings at 0.8.

## Telegraphs, measured from the code (before)

| Boss | Attack | Warning | Mark | Damage | Then |
|---|---|---|---|---|---|
| Master | Pen (`mark_pen`) | 1.35 s | a lane per chain side, a circle r 3.8, flags limp then raised at 45 % | none: a 0.6 s stun inside the chain | `recover` 1.55 s, open |
| Master | Boat (`mark_boat`) | 1.35 s (brand thrown at 0.35) | a lane down the deck, a circle r ≥ 2.2 | fire: 1.0 per 0.85 s on the deck after 0.65 s; rats a wound per 0.65 s; 7.5 s | `recover` 1.45 s, open |
| Master | Barrage (posts) | 1.6 s | six circles r 1.75 in a line, 3.2 m apart, one gap | 1.0 | `recover` 1.65 s |
| Master | Ward pens / Ward boats | 1.05 s / 1.35 s | as above | none / fire | runs during the Ward |
| Net-Caster | Net (`cast_mark`) | 1.15 s (net thrown at 0.35) | a ring r 2.6 and a haul lane to the water | 1.0 under it | `cast_throw` 0.35 s, `haul` 2.1 s if it caught, `recover` 1.35 s (or `recover` 1.25 s if empty) |
| Net-Caster | Barrage (weights) | 1.3 s, twice, 0.55 s apart | two circles r 2.45 a wave, in pairs | 1.0 | `recover` 1.65 s |
| Net-Caster | Ward nets | 1.00 s | as the net | 1.0 | a new one every 1.4 s |

Floors for new attacks (the brief: at least his shortest warning for that damage, outside a Ward): the Master's damaging warnings are 1.35 s (boat) and 1.6 s (barrage), so **1.35 s at 1.0 damage**; the Net-Caster's are 1.15 s and 1.3 s, so **1.15 s at 1.0 damage**. Neither deals more than 1.0 a blow.

## Pass sheet

### The Quarantine Master

**Pen (`mark_pen`, 1.35 s, and the Barrage's 1.6 s, which uses the same drawing).**
- Gather: `gather` for 0.27 s. Fine.
- Hold and its boil: `raise0`/`raise1` alternate every two drawings for 0.7 s; the same height all through. **Lacks growth.**
- How the threat grows: it does not. **Lacks** the staff lifted higher, the flag bigger, step by step.
- Strike drawing: `thump` from t 0.72, 0.38 s before the chain closes. **The blow lands early**: the staff is down while the mark still runs, and nothing happens when the pen snaps.
- Overshoot and two returns: **none**; `thump` cuts to `stoop`.
- Recovery and its cost: `stoop0/1`, winded on the staff, open. Good.
- The world at the hit: `close_pen` lands (Impact 0.30, `trap_snap`). Good, but off the drawing by 0.38 s.
- What trails: the flag. Its wave steps, fine.
- How the marks follow: the chain lanes are where the posts go up. Fine.

**Boat (`mark_boat`, 1.35 s).**
- Gather: `brand` 0.19 s. Hold: `aloft` 0.28 s, one drawing. **Lacks** a boil and growth; the flame on the brand is the same size throughout.
- Strike drawing: `hurl` at 0.35, when the brand leaves. Good.
- Overshoot and two returns: **none**. `after` is held, still, for the last 0.79 s while the brand is in the air.
- Cost: `recover` (`stoop`) as after a pen. **It reads as the pen's cost, not the throw's**: the action does not say which came first.
- The world at the hit: the boat bursts alight (Impact 0.37, `torch_impact`). Good.

**Walk.** Four drawings a beat of four; strut, staff planted, knee thrown. Fine.
**Entrance.** Halt, the order read in a boil. Fine.
**Recovery.** See the pen.
**Ward.** `ward0/1`, akimbo, still for the whole Ward, while his ward pens are marked and close 1.05 s in. **Lacks** the blow that closes them.
**Barrage.** The pen's drawing over 1.6 s, the posts falling at its end. Same faults as the pen.
**Bitten.** `flinch` only while he walks (`figure.gd`'s list); his recovery is the open window and shows no flinch. A note for the spec.
**Exhaustion.** `spent0/1`, sat on the stone. Fine; **lacks** the drop onto it.
**Death.** `fall0` standing reeling, then at once flat (`fall1`). **Lacks** the fall between and its landing.

### The Net-Caster

**Net (`cast_mark`, 1.15 s).**
- Gather and hold: `measure0/1` alternate for 0.40 s. **Lacks growth** (the brief calls it good; it only lacks the last swing back).
- Strike drawing: `throw0` at t 0.35, when the net leaves. Good.
- Overshoot and returns: `throw1`, `payout`. Good.
- The world at the hit: the net lands as `cast_mark` ends (Impact 0.26, `trap_snap`); he then shows `snap` for 0.35 s.
- **`snap` is one static drawing** (the brief): the jerk on the rope when the net bites shows nothing moving.

**Haul.** `haul0/1/2` hand over hand. Good.
**Recovery.** `blown0/1`, hands on his knees. Good.
**Barrage (`cast_throw` over 1.85 s).** **One static drawing** (`snap`) while two pairs of weights fall. Lacks everything.
**Ward.** `ward0/1`, the net held up like a wall. Fine.
**Exhaustion.** `spent0/1`. Fine.
**Death.** Stagger, knees, face down, the net over him. **Lacks** the landing.

## After: the timetables as drawn

No telegraph changed length: every warning, mark, hit and recovery in the table above is the same, and the drawings are fitted to them. Counts are drawings at 12 a second.

The Master (commit `407a24ee`):
- `mark_pen` 1.35 s: `gather` 3, `raise0/1` 4, `raise2/3` 4, `raise4/5` 3, `slam` 1, `thump` 2 (the chain closes in the second). `recover` then opens on `thump` squashed, `drive` 2, `jar` 1, and the `stoop0/1` boil.
- The Barrage's `mark_pen` 1.6 s: the same, with 7 of `raise0/1`; the posts land in the second `thump`.
- `mark_boat` 1.35 s: `brand`, `brand1`, `aloft`, `aloft1`, one each with the fire growing; `hurl` 2 (the brand leaves in the second); `after` 2; `follow` 1; then `watch0/1` every 3 until the boat goes up. `boat_rest` opens on `watch1` stretched, boils `watch0/1` every 4, and turns to `halt` for its last 0.2 s.
- `ward`: the pen's blow timed to 1.05 s, when his ward pens close (`thump` in the drawing they do), `drive`, `jar`, then `ward0/1`. A pursued Ward re-marks its pens without a new action and gets no second blow.
- `exhausted`: `spent1` squashed down onto the stone, then the boil. `death`: `fall0` 0.23 s, `topple` 0.16 s, `fall1` with a thud, `fall2`, `fall3`.

The Net-Caster:
- `cast_mark` 1.15 s: `measure0`, `measure1`, `measure2` 2, `throw0` 2 (the net leaves in the first), `throw1` 2, `payout/payout1` every 3, `snap0` on the drawing the net lands in. `net_snap` 0.35 s: `snap0` squashed, `snap1` 2, `snap` 2; then `haul` or `recover`.
- The Barrage's `cast_throw` 1.85 s: `measure0` 2, the low whirl `swing0/1`, the high whirl `swing2/3` for the last 0.6 s, `slam` 2 on the first landing (1.3 s, squashed), `snap1` 2, `swing2/3` 3, `slam` 2 on the second.
- `recover`: `blown1` squashed, then the boil. `exhausted`: `spent1` squashed. `death`: `fall0`, `fall1` with a jolt, `fall2` with a thud, `fall3`.

## New attacks (the masters' only; for the Astra lane, then my poses in step 4)

### The Master: "Order!" (the gavel)
- **He brings his staff of office down on the stone like a gavel, and the quay jumps round him.** Close work: the answer when the swarm and the Lead Rat crowd him (he backs off at 3.8 m today and has nothing to strike with).
- Tell: the staff taken up in both fists, lifted overhead in three steps, the flag spread wide and growing; the knob grown with it.
- Strike: the staff's foot on the stone before his toes at the drawing the ring bites; overshoot (bent over it, hat forward), two returns.
- Marks: a ring round him, r 3.4, filled in from the outside in.
- Damage 1.0 to the Lead Rat in the ring, followers in it killed as a Barrage circle kills. **Warning 1.45 s** (floor 1.35).
- Recovery: 1.3 s open, leaning on the staff, shaking his hand.
- Drawings to cut in step 4 (until then the action is drawn on the pen's or the Barrage's): `gavel0`, `gavel1`, `gavel2` (hold, growing), `gavel_hit`, `gavel_past`, `gavel_back`.

### The Master: "The Cordon" (the chain laid)
- **He swings his chain of office off his shoulders and lashes it down across the quay in a line.**
- Tell: the chain lifted off over his head and swung in two growing loops beside him.
- Strike: the chain laid flat, end to end across the line, at the drawing the lane bites; overshoot and two returns.
- Marks: a lane 9 m long, 0.9 m wide, across the line from him to the swarm's middle, as a pen side is marked.
- Damage 1.0 to the Lead Rat in the lane; it leaves no wall. **Warning 1.5 s.**
- Recovery: 1.4 s open, putting the chain back over his head.
- Drawings to cut in step 4 (until then the action is drawn on the pen's or the Barrage's): `cordon0`, `cordon1`, `cordon2`, `cordon_hit`, `cordon_past`, `cordon_back`.

### The Net-Caster: "The Bolas" (the weighted rope end)
- **He whirls the leaded end of his haul rope round his head and lets it fly round him in a ring.**
- Tell: the rope's lead swung overhead in widening circles, three steps.
- Strike: the rope out at full length, flat round him, at the drawing the ring bites; overshoot, two returns.
- Marks: a ring round him r 5.0, 1.6 wide (inner 3.4), so standing close is safe.
- Damage 1.0. **Warning 1.3 s** (floor 1.15).
- Recovery: 1.2 s open, coiling the rope.
- Drawings to cut in step 4 (until then the action is drawn on the pen's or the Barrage's): `whirl0`, `whirl1`, `whirl2`, `lash`, `lash_past`, `coil0`, `coil1`.

### The Net-Caster: "The Trawl" (the net dragged home)
- **He throws the net long down the quay and drags it back to his boots through everything in its way.**
- Tell: the net set low and wide before him, then leaned back on the rope, growing.
- Strike: the heave, his weight thrown back, as the drag lane bites; overshoot (on his heels), two returns.
- Marks: a lane 8 m from him toward the swarm, 2.2 wide; rats in it are dragged to his feet (a net's lure, never drowned).
- Damage 1.0 to the Lead Rat in the lane. **Warning 1.3 s.**
- Recovery: 1.4 s open, the net in a heap at his feet.
- Drawings to cut in step 4 (until then the action is drawn on the pen's or the Barrage's): `trawl0`, `trawl1`, `trawl_heave`, `trawl_past`, `trawl_back`, plus `blown0/1`.

## Behaviour spec for the Astra lane

Pose keys are what `drawing()` is asked; the drawings are cut or pre-wired (see the art table).

1. `quarantine_master.gd`
   - Done in this lane, as a key read only: `pose_action()` shows the 1.45 s `recover` after a boat as `boat_rest` (he watches his fire); the 1.55 s one after a pen stays `recover` (past the blow, then winded). If either length changes, keep the boat's under 1.5 s or give it its own action name.
   - Make the brand token fly oversized: `Marks.token(self, "brand", 1.25)` to 2.0.
   - New attack "Order!": when the Lead Rat is within 3.6 m at a walk turn and none has been in the last 6 s, `enter("gavel", 1.45)`; a Barrage-style circle mark r 3.4 round his feet; at its end `Impact.land(lead, at, 0.34, heading)` and `Vfx` `stomp` 1.4, hit 1.0 inside, kill followers inside; then `enter("gavel_rest", 1.3, true)`. Playground move `gavel`.
   - New attack "The Cordon": `enter("cordon", 1.5)`; a `Light.LANE` 9 × 0.9 m from 1.2 m in front of him toward the swarm's focus; at its end hit 1.0 and kill followers in the lane, `Vfx` `topple` along it; then `enter("cordon_rest", 1.4, true)`. One in four turns when no boat has rats aboard. Playground move `cordon`.
   - Use the action names as written: `gavel`, `cordon`, `gavel_rest`, `cordon_rest` are already in the meshes' `BLOWS` and drawn by `drawing()` (on the pen's drawings until step 4 cuts their own). Their blow lands as the action ends, so the hit must come at the end of `gavel`/`cordon`, not inside it.
2. `net_caster.gd`
   - Make the net token fly oversized: `net_fly` scale `lerpf(0.45, 1.0, u * u)` to `lerpf(0.7, 1.4, u * u)` for a normal cast.
   - New attack "The Bolas": `enter("bolas", 1.3)`; a ring mark (inner 3.4, outer 5.0) round him; at its end hit 1.0 in the ring, kill followers in it, `stomp` round it; `enter("bolas_rest", 1.2, true)`. Use it when the Lead Rat is within 6 m. Playground move `bolas`.
   - New attack "The Trawl": `enter("trawl", 1.3)`; a lane 8 × 2.2 m toward the swarm; at its end hit 1.0 in the lane and lure every follower in it to his feet (as a net holds, then release at once); `enter("trawl_rest", 1.4, true)`. Playground move `trawl`.
   - The same for `bolas`, `trawl`, `bolas_rest`, `trawl_rest`: in `BLOWS`, drawn, the blow at the end of `bolas`/`trawl`.
   - Done in this lane, as a key read only: `pose_action()` shows the 0.35 s `cast_throw` after the net lands as `net_snap`, so `cast_throw` is the Barrage's alone.
3. `barrage.gd` (nothing needed). The Master's barrage keeps `mark_pen`/`recover`; the Net-Caster's keeps `cast_throw`/`recover`, and `drawing()` takes its two landings from the Barrage's length (the first 0.55 s before the end). If the Net-Caster's waves change, change `drawing()`'s 0.55 with them.
4. `figure.gd` (shared): a bite in the Master's `recover` or the Net-Caster's `haul` shows no flinch today. If wanted, add `"recover"` to the flinch list for these two kinds only.
5. Checks: the headless playground of every forced move (above), and a check that no telegraph above got shorter.

## Art table

| Key | Boss | State | What it is |
|---|---|---|---|
| `raise2`, `raise3`; `raise4`, `raise5` | Master | cut | the pen's hold, second and third steps (each a boiling pair): the staff higher and drawn out (`long` 1.08, 1.16), the knob and the flag bigger (`big` 1.2, 1.4) |
| `slam` | Master | cut | coming down: hips first, the staff's foot halfway to the stone, the flag left behind |
| `thump` | Master | recut | the blow: the foot on the stone 2.2 m before him, the staff `long` 1.25 |
| `drive`, `jar` | Master | cut | past the blow (deeper, the hat pitched forward) and the first return; the foot stays where it struck, as it does in `stoop0/1` now |
| `brand1`, `aloft1` | Master | cut | the brand catching (`blaze` 1.35), and wound furthest back (`blaze` 1.9); `aloft` is 1.5 now |
| `follow` | Master | cut | up off the throw, the arm still out after the brand (the return after `after`) |
| `watch0`, `watch1` | Master | cut | pointing his fire home, chin up: the end of `mark_boat` and all of `boat_rest` |
| `topple` | Master | cut | halfway over backwards, a foot off the stone, the staff going |
| `gavel*`, `cordon*` | Master | step 4 | "Order!" and "The Cordon": pre-wired to the pen's blow (`gather` … `raise5`, `slam`, `thump`) and their rests to `recover`'s (`thump`, `drive`, `jar`, `stoop`) |
| `measure2` | Net-Caster | cut | the net swung furthest back and highest, the last drawing before the throw |
| `payout1` | Net-Caster | cut | the boil of `payout` while the net flies |
| `snap0`, `snap1` | Net-Caster | cut | the yank as the net bites (on the mark's last drawing and, squashed, the first after), and back on his heels past it; `snap` is the return |
| `swing0`, `swing1`; `swing2`, `swing3`; `slam` | Net-Caster | cut | the Barrage: the net whirled round his head, low then high and wide (each pair the net on either side), and brought down on the stone as each pair of nets lands; `snap1` between the two |
| `bolas*`, `trawl*` | Net-Caster | step 4 | "The Bolas" pre-wired to the Barrage's whirl and `slam` at its end, its rest to `snap1` then `blown`; "The Trawl" to `measure0/1/2` and `haul2` (the heave) at its end, its rest the same |

Death and spent need no new drawings: their landings are squashes on drawings that exist (`fall1`, `fall2`, `spent1`, the Master's `fall1` and `spent1`).

Old timetable rows that change: the Master's `mark_pen` (thump moved to its last drawing), `mark_boat` (hold, overshoot, returns), `recover` (overshoot and return first), `ward` (the gavel that closes his ward pens), `exhausted` (the drop), `death` (the topple); the Net-Caster's `cast_mark` (the third swing back), `cast_throw` (snap in three drawings; the Barrage's whirl), `death` (the landing).

## Handover

### Commits on `gods-harbour`

- `64d74fbf` Playground: the Harbour's ground and its two bosses' moves.
- `526ee966` Playground frame: a view height, and the hunter's middle rather than his feet.
- `407a24ee` The Quarantine Master redrawn (and these notes).
- `2b97a6c1` The Net-Caster redrawn.
- `8565d7c1` The blow's length read exactly (from the drawing's start, which falls on a physics frame), and the Harbour blows check in `boss_review.gd`.

### What changed, per boss and action

The timetables are above ("After"). In short:
- The Master. Pen and Barrage: the hold grows in three boiling steps, comes down through `slam`, and `thump` is on the page as the chain closes (before, 0.38 s early); `recover` opens past the blow and back. Boat: the fire grows as he winds back, `hurl` as the brand leaves, past, back, and he points it home; after a boat he watches his fire (`boat_rest`) instead of stooping as after a pen. Ward: the blow as his ward pens close. Exhausted: dropped onto the stone. Death: a topple between the reel and the fall, and a thud.
- The Net-Caster. Cast: a third swing back, the throw as the net leaves, the payout boils, the yank on the drawing the net lands in; the 0.35 s after it is three drawings (yank, back on his heels, stand) where one still drawing stood. Barrage: a whirl low then high, `slam` on each pair of landings, back on his heels between; before, one still drawing for 1.85 s. Recovery, exhaustion and death land with a squash.
- No telegraph, mark, damage or recovery length changed (the table above holds before and after alike). The only script changes are the two `pose_action()` key reads.

### New attacks (for the Astra lane; my poses in step 4)

| Boss | Attack | Warning | Floor | Damage | Recovery |
|---|---|---|---|---|---|
| Master | "Order!" (staff on the stone, ring r 3.4 round him) | 1.45 s | 1.35 s | 1.0 | 1.3 s open |
| Master | "The Cordon" (chain laid across, lane 9 × 0.9 m) | 1.5 s | 1.35 s | 1.0 | 1.4 s open |
| Net-Caster | "The Bolas" (lead whirled out, ring 3.4-5.0 m) | 1.3 s | 1.15 s | 1.0 | 1.2 s open |
| Net-Caster | "The Trawl" (net dragged home, lane 8 × 2.2 m) | 1.3 s | 1.15 s | 1.0 | 1.4 s open |

Their actions are drawn already on the pen's and the Barrage's drawings (see the spec and the art table), so Astra's behaviour can be filmed before step 4.

### Spec in short

- Master: bigger brand token (1.25 to 2.0); "Order!" and "The Cordon" as above, playground moves `gavel` and `cordon`.
- Net-Caster: bigger net token in flight (0.45-1.0 to 0.7-1.4); "The Bolas" and "The Trawl", playground moves `bolas` and `trawl`.
- Both: hit at the end of the new actions, which are in `BLOWS`; keep the boat's recovery under 1.5 s; the Net-Caster's Barrage waves 0.55 s apart (or change `drawing()` with them).
- `figure.gd` (shared): no flinch in `recover`/`haul` today; a choice for its owner.

### Checks

All headless through `tests/run_tests.ps1`, on `8565d7c1`:

| Check | Result line |
|---|---|
| quick suite | `PASS run_checks 34,34s`, `CHECKS_QUICK checks=138 failures=0` |
| `--endless-check --seed=43` | `PASS endless 59,82s`, `ENDLESS_FLOW checks=357 failed=0` |
| `--endless-check --seed=43 --boss-review` | `PASS endless 20,68s`, `HARBOUR blows ["thump", "thump", "hurl", "throw0", "snap0", "slam", "slam"]`, `BOSS_REVIEW checks=64 failed=0` |
| `--endless-check --area=harbour --harbour-hunt-check --seed=43` | `PASS endless 13,94s`, `ENDLESS_HARBOUR_HUNT checks=35 failed=0` |
| `--endless-probe --seed=43 --journeymen-film` | `PASS endless 66,26s`, `cut_quarantine_master:drawings=39,ms=486.0,worst_ms=13.1,most_tris=5470`, `cut_net_caster:drawings=37,ms=421.4,worst_ms=13.5,most_tris=5319` |
| playground `quarantine_master`, harbour, 20 rats, `walk=2,pen,boat,barrage,ward=3,bite,death` | `PLAYGROUND PASS reason=limit age=70.02 clock=0.00 rats=20 crowd=0 finds=0` |
| playground `net_caster`, harbour, 30 rats, `walk=2,net,net,barrage,ward=3,bite,death` | `PLAYGROUND PASS reason=limit age=70.02 clock=0.00 rats=30 crowd=0 finds=0` |
| playground `quarantine_master:journeyman`, `walk=2,pen,boat,barrage,ward=2,bite,death` | `PLAYGROUND PASS reason=limit age=70.02 clock=0.00 rats=20 crowd=0 finds=0` |
| playground `net_caster:journeyman`, `walk=2,net,barrage,ward=2,bite,death` | `PLAYGROUND PASS reason=limit age=70.02 clock=0.00 rats=30 crowd=0 finds=0` |

The new check, "Harbour blows on their drawings" (`tests/boss_review.gd`), steps figure.gd's clock for a blow through the meshes and reads the drawing on the page as each mark ends or its brand or net leaves his hand. It failed on the first cut of the timing (`drive` at the pen's end: the drawing's middle was read for its start), which `8565d7c1` fixed. The only other checks naming these bosses are the pen and net blows in the same file; both pass.

Triangles (preview): the Master's 39 drawings at most 5470, the Net-Caster's 37 at most 5319, against 6000. Each drawing cuts in at most 13.5 ms, under the 20 ms first frame; the two kinds now cut 39 and 37 drawings (26 and 28 before) in the background, 486 and 421 ms in all; the before cutting time was not measured.

### Films and sheets

All 1280×720, 30 fps, `-FixedFps`, same arguments before and after (the `.txt` beside each film holds its `PLAYGROUND` lines and arguments); the after films are on `8565d7c1`.

- `builds/anim/pass/quarantine_master_before.mp4`, `quarantine_master_after.mp4`: walk=4 at frame 86, pen 206, boat 341, barrage 472, ward=3 595, walk=3 853, bite 943, death 959 (both films).
- `builds/anim/pass/net_caster_before.mp4`, `net_caster_after.mp4`: walk=4 at 85, net 205, barrage 399, ward=3 529, walk=3 787, bite 877, death 893 (both films).
- Sheets, 12 drawings a second, two rows before over two rows after: `builds/anim/pass/sheets/quarantine_master_{pen,boat,barrage,ward,bite_death}.jpg`, `net_caster_{net,barrage,ward,bite_death}.jpg`. Full-size crops: `net_caster_net_full.jpg` (frames 213-254), `net_caster_barrage_full.jpg` (418-457).
- What the sheets show: the Master's `thump` lands on the drawing the chain closes in (frame 246-248; before, 0.38 s early), the posts on the second `thump` (frame 520), the ward pens on `thump` (frame 626); the brand leaves on `hurl` (frame 355); the net leaves on `throw0` (frame 217) and lands on `snap0` (frame 239-242), the Barrage's nets on `slam` (frames 438, 455).

### Not done, and for the owner's eye

- Step 4 (the new attacks' own drawings) waits for the Astra lane's behaviour, as briefed.
- The Harbour's Journeymen never appear in the game (`JOURNEYMAN_KINDS` is the Town's four). They wear their master's drawings at 0.8 and passed the headless playground; no Journeyman film was made.
- In both films the boss is often printed pale: that is the hit flash from the swarm's bites (god mode, a crowd round him), in the before films too. It hides some drawings in the sheets; the full-size crops were taken between flashes.
- A pursued Master Ward re-marks its pens without a new action, so only the first set gets his blow.
- The boss bar crowds the top of the Master's highest hold (`raise4/5`) in the playground's framing; in the street's framing he stands lower.
- Ink shares were measured on the preview sheets (rim inside the mask), not in the films: the new drawings measure as the accepted ones (Master black 50-56 % against 51-54 %, Net-Caster 56-60 % against 54-57 %; red 4 % on `aloft1`, grey under 10 %). The wind-up to hit turns: pen 40 degrees of bend, boat 30 of bend and 68 of twist, cast 76 of twist, Barrage about 40 of bend with the arm from overhead to the stone.
