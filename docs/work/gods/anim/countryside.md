# Countryside lane notes: the Field-Burner, the Mother of Cats and the Rat-Knotter

The Opus lane of the boss animation pass (`boss_pass_brief.md`) for the Countryside. The rule
is "A boss's attack" in `docs/guidance/woodcut-animation.md`. The worked examples are
`pits.md` (the closest: three of the thin five given bodies of their own), `harbour.md`,
`town.md` and `elites.md`.

## The playground

Commit `db2c2821` makes all three filmable on their own ground:

- `--area=countryside` stands the playground on the Countryside's stubble (`playground.gd`
  GROUNDS): the stubble's rows and the road's ruts, and no hedges, stooks or buildings. A field
  is shut in by its hedges (`field_chunk.gd`), and a row of hedged fields would wall the fight
  into one of them, so the ground is laid and nothing is furnished.
- `line` and `pincer` for the Field-Burner, `pour` for the Mother of Cats, `snatch` and `swing`
  for the Rat-Knotter (`playground_move` in each script). A fire layout that would seal the Lead
  Rat in, or a pour while six of her cats live, waits for the next turn as the game's turn does.
- Whoever has no Barrage in `barrage.gd TURNS` refuses `barrage` by name (it was the Fumigator
  by name); all three of these have one. Checked: `--playground=fumigator
  --playground-moves=barrage` fails with "Unknown playground move 'barrage' for fumigator".

Their Journeymen spawn in the playground (`kind:journeyman`) and wear their master's drawings at
0.8 (no `*_journeyman_meshes.gd`).

## Telegraphs, measured from the code (before)

| Boss | Attack | Warning | Mark | Damage | Then |
|---|---|---|---|---|---|
| Field-Burner | Line (`mark_line`), every odd turn | 1.10 s | a lane 11 × 1.7 m across the wind 5.2 m upwind of the Lead Rat, a 3.4 m gap in it, a 5.5 m cue down the wind, a circle r 3.6 | fire: 2.0 to the Lead Rat after 0.25 s in it; followers a wound every 0.35 s; it creeps down the wind 2.8 m/s for 13.5 m | `ignite` 0.45 s, `recover` 1.35 s, open |
| Field-Burner | Pincer (`mark_line`), every even turn | 1.10 s | two lanes 9.8 m, 4.6 m either side of the Lead Rat and 3.8 m upwind, tilted to close on him, each with a gap | as the line | as the line |
| Field-Burner | Barrage (brands) | 1.5 s, the second row 0.95 s later | two rows of four circles r 1.85 | 1.0 | `recover` 1.65 s |
| Field-Burner | Ward ("Stubble stacks": 2, 3 in Ward II) | 0.90 s a pincer, every 4.0 s (3.4 s in Ward II) | as the pincer, creeping 3.3 m/s in Ward II | as the line | runs during the Ward; breaking the stacks breaks it |
| Mother of Cats | Pour (`mark_pour`) | 1.05 s | a ring r 2.65 round her skirts | none: two cats (three every third turn, six at most) hunt the swarm's edge; a cat's pounce knocks the Lead Rat aside (wounds only a Lead Rat alone) | `recover` 1.45 s, open (1.4 s, `rest`, when six live) |
| Mother of Cats | Barrage (two raking paw prints) | 1.25 s, the second 0.95 s later | three circles r 1.55 a rake, 2.9 m apart, the second across the first | 1.0 | `recover` 1.65 s |
| Mother of Cats | Ward ("Cats": 4, 6 in Ward II) | 1.00 s | a ring r 3.18 | as the pour | the Ward ends when they are dead |
| Rat-Knotter | Snatch (`mark_snatch`) | 0.95 s | a circle r 2.15 up to 5 m off, in the swarm's nearest edge | 1.0 to the Lead Rat in it; two followers knotted | `tie` 0.85 s if he caught, else `recover` 1.0 s (drawn `miss`), open |
| Rat-Knotter | Swing (`mark_swing`) | 1.15 s + 0.02 s a knotted rat | an arc from him, reach 3.6 m + 0.32 a rat, half 0.58 rad + 0.055 a rat (1.32 at most), safe inside 0.5 m | 1.25 to the Lead Rat inside reach + 1.2; followers killed | `recover` 1.45 s, open |
| Rat-Knotter | Barrage (two great swings) | 1.35 s, the second 1.2 s later the other way | arcs reach 9.8 m, half 1.32 | 1.0 | `recover` 1.65 s |
| Rat-Knotter | Ward ("Sweeps": 2, 3 in Ward II) | 1.30 s (1.12 s in Ward II), 0.95 s apart (0.75) | as the swing | as the swing | runs during the Ward |

Floors for new attacks (at least his shortest warning for that damage, outside a Ward):
- **Field-Burner: 1.5 s at 1.0** (the Barrage); 1.10 s for his fire's 2.0 (and 0.25 s in it).
- **Mother of Cats: 1.25 s at 1.0** (the Barrage). Her pour wounds nobody.
- **Rat-Knotter: 0.95 s at 1.0** (the snatch); **1.15 s at 1.25** (the swing, plus 0.02 s a rat).

## Pass sheet

Films of the before: `builds/anim/pass/<kind>_before.mp4` (move frames below, in the handover).

### The Field-Burner (17 drawings on the shared `work_clothes.gd`: hip height, bow and step)

**Line and pincer (`mark_line` 1.10 s, `ignite` 0.45 s, `recover` 1.35 s).**
- Gather: `gather` for 0.24 s, the torch low. Fine as a gather; it is the only drawing that goes the other way.
- Hold and its boil: `reach` held still for 0.86 s, **one drawing**: no boil, no growth. The torch is under the brim, the fire small (0.98) for the whole tell.
- How the threat grows: **it does not.** The line is marked 5-16 m off; nothing in him grows toward it.
- Strike: `ignite`'s first 0.16 s is `light` (the torch dipped at his boots), on the drawing the line catches, which is right; but the fire is lit metres away and nothing in the drawing reaches it: **the torch is not as big as its reach** and the fire does not go where the line is.
- Overshoot and two returns: `scorch` held 0.3 s; **no overshoot, no return.**
- Recovery (1.35 s, open): `stoop` 1.0 s, then `gather`. **The cost is not shown** (he is not winded, burnt or smoked) and there is no boil.
- What the world does at the hit: the lane prints its fire, a `flame` effect and a land jolt on each burning stretch. **The fire is red** in the world (below).
- What trails the motion: wind wisps; nothing from the torch.
- How the marks follow the drawing: the lane and its cue are marked as the tell begins and light as `ignite` begins. Good.
- **The pincer is drawn as the line**: two lines from either side close on the Lead Rat and he does the same as for one.

**Barrage (two rows of brands; drawn as `mark_line` over 2.45 s, then `recover`).** `gather` 0.54 s, then **`reach` held still for 1.9 s** while two rows of brands fall from the sky on their circles. Nothing throws them; nothing lands with a jolt in him.

**Ward ("Stubble stacks").** `ward0`/`ward1` (the shared salute's raised torch) four a second while **every pincer is marked and lit with no drawing.**

**Walk.** Four drawings at six a second on the shared figure (`work_clothes.gd walk`, the brief's "two drawings a beat"): no bob, a lean that never changes, the feet slide.
**Entrance, taunt, rage.** The shared salute (`walk0`, `ward0`, `ward1`, `walk2`): **not his own.**
**Bitten.** `flinch` in his walk. Fine.
**Exhaustion.** `spent0`/`spent1` three a second. **Death.** `flinch`, `kneel`, `collapse`, `fallen`: no landing, and the straw brim stays on.
**The figure.** The shared coat, boots and face; only the torn straw brim, the rope belt, the torch and the planted fork are his. **Lacks** his own posed body (the brief's thin five).
**Fire.** His torch's fire is his own (black and the enemy's ink). **The world's is red**: the `WeaponComponent.FirePatch` tongues along each line and the shared `flame` effect at each lighting and along the creep, and the Barrage's `flame` at each brand. For Astra (below).

### The Mother of Cats (17 drawings: her own skirt hide, on the shared timetables)

**Pour (`mark_pour` 1.05 s, `recover` 1.45 s).**
- Gather: `gather` 0.29 s, sunk. Fine.
- Hold and its boil: `arch` (the cat on her shoulder arched) held still for 0.76 s, **one drawing**: no boil, no growth.
- How the threat grows: **it does not.** Three pairs of eyes in the shawl, the same all through.
- Strike: `spring` on `recover`'s first 0.22 s, the hem flung up (flare 1.0), on the drawing the cats come out. Good idea, **but no cat comes out of her in the drawing**: the cats appear 1.65 m off as she springs.
- Overshoot and returns: `settle` 0.33 s, then **`bow` held still for 0.9 s**; no return to her walk.
- The cost: the bow, still. **Lacks** a boil and the cost (the bow is the same drawing as the rest).
- What the world does: a land jolt and the `ext_arrive` effect at her feet. Fine.
- How the marks follow: the ring round her skirts fills while she gathers; the cats come as it ends. Good.

**The rest (`recover` 1.4 s when six of hers live, drawn `rest`).** **One static `bow`** for 1.4 s (the brief: "a short recovery collapses to one static bow").
**Barrage (two raking paw prints; drawn `mark_pour` over 2.2 s, then `recover`).** `gather` 0.62 s, then **`arch` held still for 1.58 s** while two rakes of three paw prints land across each other. **No rake is drawn**; the spring comes after them both, on nothing.
**Ward ("Cats").** `ward0`/`ward1` (the salute on her skirt) while the Ward's cats are poured with **no drawing at all**.
**Walk.** Four drawings at six a second, her two feet under a near still shawl: she glides (no bob, no sway of the hem).
**Entrance, taunt, rage.** The shared salute's timing on her skirt drawings: nothing of her own.
**Bitten, exhaustion, death.** Shared timetables; death has no landing.
**The figure.** A smooth black bell with bone bands, three pairs of eye slits, a hood and the cat on her shoulder. **No arms or hands at all**; the hem's eyes are six. Lacks the crone in her.

### The Rat-Knotter (19 drawings on the shared `work_clothes.gd`)

**Snatch (`mark_snatch` 0.95 s, then `tie` 0.85 s or `recover` 1.0 s drawn `miss`).**
- Gather: **none.** `cast` from the first drawing.
- Hold and its boil: `cast` held still for 0.70 s (74 % of the tell), **one drawing**: no boil, no growth.
- Strike: **`snatch` comes at 0.74 of the tell, 0.25 s before the snatch lands**; on the landing the drawing is still `snatch`, then `tie`. **The blow lands early.** And the hand never reaches the circle, which lies up to 5 m off.
- Overshoot and returns: `tie` (or `snatch` 0.39 s then `tie` for a miss). **No overshoot, no return**; a miss looks like a catch.
- What the world does: `trap_snap` at the spot and a land jolt. Fine.

**Swing (`mark_swing` 1.15 s and more, `recover` 1.45 s).**
- Gather: `brace` 0.35 s. Fine.
- Hold: **`wind` held still for 0.8 s**; the knot (the script's) swings back as the arc fills, but he does not wind further. **Lacks growth and a boil.**
- Strike: `sweep` on `recover`'s first 0.2 s, on the drawing the arc bites. Good.
- Overshoot and returns: `drag` 0.45 s, then `tie` 0.8 s. **No return to stand**; the cost (the knot dragged) is fine but still.
- The knot: the cord and the rats are the script's (`Marks.band`, prey `rat0` at 0.78); the arc reaches 3.6-8 m and **the knot is small for it** (Astra, below).

**Barrage (two great swings 9.8 m; drawn `mark_swing` over 2.55 s).** `brace` 0.77 s, then **`wind` held still for 1.8 s while both swings land**; no sweep is drawn at either, and **the knot does not move with them** (it sways at his heading: the Barrage keeps no `pending_swing`).
**Ward ("Sweeps").** `ward0`/`ward1` (the salute) while every swing is marked and lands with **no drawing**.
**Walk, entrance, taunt, rage, bitten, exhaustion, death.** The shared figure and salute; no landing.
**The figure.** The shared coat, boots and face; the flat cap, the cord coils over his shoulder, the sash and the raised fist with the knot's eye are his.

### The lesson from the Harbour: a blow's first drawing
None of the three had `BLOWS` (their blows were drawn on the street's beat by the quantised phase), so the old timetables never opened on a strike drawing. The new ones are timed from each blow's start (`BLOWS`), and every one opens on its first wind-up drawing (`n == 0`), never on `_left()` read below nothing; the check "Countryside blows on their drawings" (`tests/boss_review.gd`) holds it.

## The redraw (no new behaviour)

All three are given bodies of their own (no `work_clothes.gd`), posed from data as the
Executioner and the Pits' two, every blow timed from its own start (`BLOWS`), and every blow
opening on its first wind-up drawing.

- **Field-Burner.** A long scarecrow of a farmhand under a great torn straw brim (the brim is the
  picture from over his head: wider than his shoulders, bitten at the edge, a few lit straws
  standing out of it, its band in the enemy's ink), a rag over his mouth, a rope belt, a smock
  in long torn strips blown down the wind, a torch of bound straw in his right fist and a hayfork
  in his left. His fire is his own: black tongues with the enemy's ink up their middles and a
  bone heart, streaming down the wind. The line: the torch drawn back low behind his hip (a
  jolt), up into the wind over his shoulder, further and on his toes with the fire as big as he
  is (each step a jolt), held shaking; on the drawing the line catches, the whole of him thrown
  over after the torch and the fire laid flat along the stubble at the end of his reach, the
  brim flying up; past; back; the cost bent coughing over the planted fork with the brim knocked
  askew; up at the last. The Barrage: the torch thrust straight up and the brands flung off it
  as they appear, again as the second row is shown, held high watching them fall, a jolt as each
  row lands. The Ward's lines on their own drawings (`ward_line`, then `ward_lit`). His entrance
  and taunt: the torch held up and the wind taking the fire, as on his page.
- **Mother of Cats.** A stooped crone whose skirts are a haystack of cats: the black bell of her
  skirts lumped by the cats under it (the lumps move round her between drawings), eyes in the
  enemy's ink looking out of it (two pairs walking, six at the height of a pour), tails out
  from under the torn hem; a sunk hood with a long bone nose; a great tom across her right
  shoulder (crouched, sat, arched); long thin arms out of wide sleeves with long-nailed hands.
  The pour: sunk on her heels with the hem in her fists, the hem drawn up and the eyes opening,
  then on her toes with every eye open and the tom arched, held shaking; on the drawing the cats
  come out, the hem flung up over her knees and the cats leaping out of it; down past her heels;
  the cost bent double, heaving, the skirts empty; up at the last. When six of hers live, the
  rest heaves (no longer one still bow). The Barrage is drawn as two rakes of her claws: the
  right drawn back over her shoulder, held shaking, raked down across before her as the first
  prints land; the left at once, raked as the second land. The Ward's pour on its own drawings
  (`ward_pour`, then `ward_poured`).
- **Rat-Knotter.** A long, stooped rat-catcher in a flat cap (its band in the enemy's ink), a
  sharp face pushed out under the peak, his catch hung from his belt by their tails, a hank of
  spare cord over his right shoulder, a long coat split behind; the knot's cord wound round his
  left forearm to the fist (the knot's eye at the fist in the enemy's ink, where the script's
  cord begins), his right hand a great grab. The snatch: crouched, reaching for the spot, then
  further with the fingers spread, held shaking; on the landing thrown flat out along the ground
  and the hand slammed down; yanked up; then tying them in (caught) or staring at the empty hand
  (missed). The swing: braced, the fist back over his left shoulder, further on his toes, held
  shaking; flung across him to his right on the drawing the arc bites; dragged past; hauling the
  knot in hand over hand. The knot now winds back on his left and sweeps across to his right as
  he is drawn (`rat_knotter.gd _update_knot_visuals`; before, it wound one way and swept from
  the other side every other swing). The Barrage: the knot whirled over his cap, wound, flung
  across as the first swing bites, whirled again as he turns, flung as the second bites. The
  Ward's swings on their own drawings (`ward_swing`, then `ward_swung`); his Ward and his rage
  whirl the knot. His entrance and taunt: a dead rat held up by its tail.

The Barrages are told from the attacks by name now: `barrage.gd TURNS` gives them `brands`/
`brands_rest`, `rakes`/`rakes_rest` and `great_swing`/`great_rest` (pose keys only; the hunt uses
nothing else of them).

## New attacks (the masters' only; for the Astra lane, then my poses in step 4)

### The Field-Burner: "Pitch the Sheaf"
- **He spears a sheaf on his fork, sets it alight off his torch, and pitches it downwind; it bursts on the stubble.** Long work: he has nothing today but lines.
- Tell: the sheaf speared and lit (the fire growing on the tines); the fork swung back low; up over his brim, the sheaf 1.6 then 2.0 times, blazing, held shaking.
- Strike: pitched on the drawing it leaves the tines (at 0.5 of the warning), the sheaf flying oversized (token `sheaf`, 2.0 times life, his fire) to land on the first circle as the warning ends; past, two returns.
- Marks: four circles r 1.5 in a row down the wind from a spot 7-9 m off toward the Lead Rat, 2.4 m apart, biting 0.2 s apart from the first.
- Damage 1.0 in each (his fire, his ink: never red); followers in them killed. **Warning 1.6 s** (floor 1.5).
- Recovery: 1.3 s open, coughing on the fork.
- Drawings to cut in step 4 (until then drawn on the line's wind-up and its cost): `sheaf0`, `sheaf1`, `sheaf2`, `pitch`, `pitch_past`, `pitch_back`; token `sheaf`.

### The Field-Burner: "The Burning Round"
- **He swings the torch round himself at arm's length, low, and lays a ring of fire round his boots.** Close work: today he only walks away from a Lead Rat inside 4.2 m.
- Tell: crouched, the torch drawn back low across his body; the fire growing in two steps (1.6, 2.1); held shaking.
- Strike: swung round at arm's length on the drawing the ring bites, the fire flat along it; a whole turn (two drawings), overshoot, two returns.
- Marks: a ring round him, inner 1.8 m, outer 4.4 m (his boots are safe).
- Damage 1.0 in the ring; followers in it killed. **Warning 1.5 s.** Not more than once in 6 s.
- Recovery: 1.3 s open, beating out his smouldering sleeve.
- Drawings to cut in step 4 (until then drawn on the line's): `round0`, `round1`, `round_hit`, `round_past`, `round_back`, `beat0`, `beat1`.

### The Mother of Cats: "The Claw"
- **She rakes her long nails across before her.** Close work: today a Lead Rat at her skirts is only met by cats.
- Tell: the hem gathered; the right claw drawn back over her shoulder, nails spread, the tom arched; held shaking.
- Strike: raked down across before her on the drawing the arc bites; the trail of the claw behind it; past, two returns.
- Marks: an arc from her toward the Lead Rat, reach 4.5 m, half 0.9 rad, safe inside 0.6 m.
- Damage 1.0; followers in it killed. **Warning 1.35 s** (floor 1.25). When the Lead Rat is within 4.5 m at a turn, not more than once in 5 s.
- Recovery: 1.2 s open, bent double.
- Drawings: none to cut. Pre-wired on the Barrage's (`cock0` held shaking, `rake0` on `claw_rest`'s first drawing, `settle`, `bow0`/`bow1`).

### The Mother of Cats: "Fling the Tom"
- **She plucks the great tom off her shoulder and flings him at the Lead Rat.**
- Tell: the tom plucked off her shoulder in both hands, spitting; drawn back over her hood, held shaking.
- Strike: flung on the drawing he leaves her hands (at 0.55 of the warning), flying oversized (token `tom`, 1.6 times life, legs out) to land on the circle as the warning ends; past, two returns. He runs back to her shoulder in 1.0 s.
- Marks: a circle r 1.9 on the Lead Rat's spot.
- Damage 1.0; followers in it killed. **Warning 1.5 s.**
- Recovery: 1.3 s open, without her tom (drawn without him until he is back).
- Drawings to cut in step 4 (until then drawn on the pour's tell and her rest): `tom0`, `tom1`, `fling_tom`, `tom_past`, `tom_back`, and her drawings without the tom (`bow0`/`bow1` with `cat` -1); token `tom` (flying and running).

### The Rat-Knotter: "The Flail"
- **He whirls the knot over his cap and brings it down before him like a threshing flail.**
- Tell: braced; the knot whirled over his cap (the knot drawn growing, faster), held shaking.
- Strike: brought down overhead on the drawing the circle bites, the knot on the ground in the circle; past, hauling it out of the dirt.
- Marks: a circle r 2.4 centred at 0.85 of his reach before him, toward the Lead Rat.
- Damage 1.25 (as his swing); followers in it killed. **Warning 1.35 s and 0.02 s a rat** (floor 1.15 at 1.25).
- Recovery: 1.3 s open, hauling the knot out.
- Drawings to cut in step 4 (until then drawn on the whirl, the wind and the grab): `flail_hit`, `flail_past`.

### The Rat-Knotter: "The Whirl"
- **Crouched, he whirls the knot round himself at his knees, a full turn at the end of the cord.** Close work, when the Lead Rat is within 0.6 of his reach.
- Tell: crouched; the knot swung round him low, faster; held shaking.
- Strike: the full turn on the drawing the ring bites (two drawings a turn), overshoot, two returns.
- Marks: a ring round him, inner 1.4 m, outer his reach.
- Damage 1.25; followers in it killed. **Warning 1.5 s.** Not more than once in 6 s.
- Recovery: 1.4 s open, dizzy, staggering.
- Drawings to cut in step 4 (until then drawn on the swing's): `spin0`, `spin1`, `spin_hit0`, `spin_hit1`, `dizzy0`, `dizzy1`.

## Behaviour spec for the Astra lane

Pose keys are what `drawing()` is asked; every key below is already in the meshes' `BLOWS` and
drawn (pre-wired) so nothing breaks before its own drawings are cut.

1. `field_burner.gd`
   - Done in this lane, as a key read only: during a Ward, `pose_action()` returns `ward_line` while lines are marked (`pending_lines`; `pose_phase()` the first one's share of its mark), and `ward_lit` for 0.45 s after they catch (`_ward_lit_at`, set in `ward_tick` as it lights them).
   - **His fire is red in the world.** The FirePatch tongues along every line (`weapon_component.gd`, `_tongues`) and the shared `flame` effect (`Vfx.play(&"flame")`) at each lighting, every 0.24 s along the creep and at each Barrage brand print red and amber. Red is the player's and the plague's. His fire wants his own inks: black tongues, the enemy's ink up their middles, a bone heart (`field_burner_meshes.gd flame()`, as the Torchbearer's `torch_brand`). Whatever the Pits lane does for an enemy's fire on the ground (black in the enemy's ink), do it for his lines, his lighting and his brands. `vfx.gd` and `effects.gd` are not mine to touch.
   - The fire is laid from his torch: at the line's lighting a stroke of his fire from the torch head (`field_burner_meshes.gd` `sweep`, the torch at the end of his reach) to the nearest burning stretch, so the line is lit by him and not by itself.
   - The Barrage's brands fall from the sky today (`barrage.gd _fall`, from 8 m over each circle). Fling them up off his torch on the drawing `fling` (the second drawing of `brands`, and as the second row is shown at 0.95 s), oversized (1.6 times), and down onto their circles as the warning ends.
   - New attack "Pitch the Sheaf": `enter("sheaf", 1.6)`; four circles r 1.5 down the wind, 2.4 m apart, from a spot 7-9 m toward the Lead Rat; the token `sheaf` (2.0, burning in his inks) leaves his fork at 0.5 of the mark and lands on the first circle as it ends; the circles bite 0.2 s apart; hit 1.0, kill followers, his fire at each; `enter("sheaf_rest", 1.3, true)`. One turn in three in place of a line. Playground move `sheaf`.
   - New attack "The Burning Round": `enter("round", 1.5)`; a ring round him, inner 1.8, outer 4.4; at its end hit 1.0 in it, kill followers, his fire along it; `enter("round_rest", 1.3, true)`. When the Lead Rat is within 4.2 m at a walk turn, not more than once in 6 s. Playground move `round`.
2. `mother_of_cats.gd`
   - Done in this lane, as a key read only: during a Ward, `pose_action()` returns `ward_pour` while the Ward's pour is marked (`pending_pour`; `pose_phase()` its share), and `ward_poured` for 1.0 s after the cats come out (`_ward_poured_at`, set in `ward_tick` as it releases them).
   - The cats come out of her: on the pour's release (`recover`'s first drawing, `spring`, the hem flung up) spawn them at the hem's edge (r 2.4, not 1.65, which is under the flung hem) leaping outward, so the drawing's cats and the world's are one.
   - New attack "The Claw": `enter("claw", 1.35)`; an arc toward the Lead Rat, reach 4.5, half 0.9, safe inside 0.6; at its end hit 1.0, kill followers, `cat_pounce` along it; `enter("claw_rest", 1.2, true)`. When the Lead Rat is within 4.5 m at a turn, not more than once in 5 s. Playground move `claw`.
   - New attack "Fling the Tom": `enter("tom", 1.5)`; a circle r 1.9 on the Lead Rat's spot; the token `tom` (1.6) leaves her hands at 0.55 of the mark and lands on the circle as it ends; hit 1.0, kill followers, `cat_pounce`; the tom runs back to her in 1.0 s (token), and `drawing()` is asked `tom_rest` (1.3 s, open). One turn in three. Playground move `tom`.
3. `rat_knotter.gd`
   - Done in this lane: `pose_action()` returns `ward_swing` while a Ward swing is marked (`pending_swing`; `pose_phase()` its share) and `ward_swung` while its trail runs (0.38 s). The knot's own drawing (`_update_knot_visuals`) now winds back on his left, the fist's side, and sweeps across to his right, as he is drawn; the arc and its damage are untouched (`_trail_flip` still toggles, now unused by the knot).
   - The knot follows the Barrage: its two great swings keep no `pending_swing`, so the knot only sways at his heading. Wind it back as the first is marked, sweep it across (9.8 m reach, at 0.92 of it) as it bites at 1.35 s, again for the second (which turns him at 1.2 s and bites at 2.55 s).
   - Make the knot bigger: the knotted rats at 1.25 times (today 0.78 of a Prey rat), the cord 1.6 times as thick, so a knot that reaches 8 m looks it.
   - The cord starts at his fist: keep reading `knot_hand` from the drawing (every drawing sets it).
   - New attack "The Flail": `enter("flail", 1.35 + 0.02 * knot_size())`; a circle r 2.4 at 0.85 of his reach toward the Lead Rat; the knot whirled over him during the mark and down on the circle as it ends; hit 1.25 to the Lead Rat in it, kill followers; `enter("flail_rest", 1.3, true)`. One swing turn in three. Playground move `flail`.
   - New attack "The Whirl": `enter("whirl", 1.5)`; a ring round him, inner 1.4, outer his reach; the knot round him at its end; hit 1.25 in it, kill followers; `enter("whirl_rest", 1.4, true)`. When the Lead Rat is within 0.6 of his reach at a turn, not more than once in 6 s. Playground move `whirl`. (`whirl` and `whirl_rest` are already in `BLOWS`, drawn on the swing's.)
4. `barrage.gd`: done in this lane, the three `TURNS` pose names only (`brands`/`brands_rest`, `rakes`/`rakes_rest`, `great_swing`/`great_rest`). If the Barrages' timing changes (the Mother's first rake landing at 1.25 s, the Knotter's first swing at 1.35 s, the brands' second row shown at 0.95 s), change `drawing()` with them.
5. `figure.gd` (shared): a bite in `recover` shows no flinch. If wanted, add `"recover"` to the flinch list for these three only.
6. Checks: the headless playground of every forced move, `country_blows()` (`tests/boss_review.gd`) with the new keys added, and a check that no telegraph above got shorter.

## Art table

Every drawing is cut by the meshes' own `cut()` (none on `work_clothes.gd` now). Triangles and
cut times are the game's `cut_<kind>` lines (checks below).

### The Field-Burner (`field_burner_meshes.gd`, 27 drawings, most 2928 triangles, worst cut 7.2 ms; was 17 on `work_clothes.gd`)

| Drawing | What it is | Drawn on |
|---|---|---|
| `walk0`-`walk3` | a long stride into the wind, the torch at his shoulder streaming fire, the fork a staff; the heel lands on `walk0`, `walk2` | walk, walk_in |
| `stand`, `hold0`, `hold1` | standing; the torch held up and the wind taking the fire (1.45, 1.7) | entrance, taunt |
| `gather` | the torch drawn back low behind his right hip, turned away | `mark_line`, `ward_line`, `sheaf`, `round` (first drawing) |
| `raise0`, `raise1` | up into the wind over his shoulder (fire 1.5), further on his toes (2.0), held shaking | `mark_line`, `ward_line`, rage; `sheaf`, `round` until cut |
| `sweep`, `past`, `back` | thrown over after the torch, the fire laid flat (2.3) along the stubble at his reach, the brim flying; past; back | `ignite`, `ward_lit`; `recover`'s first |
| `cough0`, `cough1` | bent over the planted fork, coughing, the brim knocked askew | `recover`, `brands_rest`, `sheaf_rest`, `round_rest` |
| `fling`, `watch0`, `watch1` | the torch thrust up, brands flung off it; held high watching them fall | `brands` |
| `ward0`, `ward1` | by his stacks, the fork driven in, the torch held out | Ward |
| `spent0`, `spent1`, `flinch`, `fall0`, `kneel`, `collapse`, `fallen` | on one knee, the torch guttering; struck back; down, the brim rolled off | exhausted, bitten, death |

### The Mother of Cats (`mother_of_cats_meshes.gd`, 28 drawings, most 2981 triangles, worst cut 7.1 ms; was 17)

| Drawing | What it is | Drawn on |
|---|---|---|
| `walk0`-`walk3` | a shuffle, the skirts rocking and the cats under them moving, two pairs of eyes, tails flicking | walk, walk_in |
| `stand`, `call0`, `call1` | standing; the long hands spread, calling them, every eye open | entrance, taunt |
| `gather`, `hold0`, `hold1` | sunk with the hem in her fists; drawn up, four pairs; on her toes, six, the tom arched, held shaking | `mark_pour`, `ward_pour`, rage; `tom` until cut |
| `spring`, `settle`, `drop` | the hem flung up, the cats leaping out of it; down past her heels; bent | `recover`'s first, `ward_poured`; `rest`'s first |
| `bow0`, `bow1` | bent double, heaving, the skirts empty | `recover`, `rest`, `rakes_rest`, `claw_rest`, `tom_rest` |
| `cock0`, `rake0`, `cock1`, `rake1` | a claw drawn back over her shoulder; raked down across with its trail; the other | `rakes`, `rakes_rest`'s first; `claw`, `claw_rest` |
| `ward0`, `ward1` | the hands raised over her skirts, the skirts heaving | Ward |
| `spent0`, `spent1`, `flinch`, `fall0`, `kneel`, `collapse`, `fallen` | sunk in her skirts; struck back, the tom gone; down | exhausted, bitten, death |

### The Rat-Knotter (`rat_knotter_meshes.gd`, 32 drawings, most 2415 triangles, worst cut 5.9 ms; was 19)

| Drawing | What it is | Drawn on |
|---|---|---|
| `walk0`-`walk3` | a long stooped lope, the knot fist at his chest, the grab hanging | walk, walk_in |
| `stand`, `show0`, `show1` | standing; a dead rat held up by its tail and shaken | entrance, taunt |
| `crouch`, `reach0`, `reach1` | crouched; reaching for the spot; further, the fingers spread, held shaking | `mark_snatch` |
| `grab`, `pull` | thrown flat out along the ground, the hand slammed down; yanked up | `tie`'s and `miss`'s first; `flail_rest` until cut |
| `tie0`, `tie1`, `miss` | tying them into the knot; staring at the empty hand | `tie`, `miss` |
| `brace`, `wind0`, `wind1` | braced; the fist back over his left shoulder; further, on his toes, held shaking | `mark_swing`, `ward_swing`, rage, the Barrage; `flail`, `whirl` until cut |
| `sweep`, `drag`, `haul0`, `haul1`, `back` | flung across to his right; dragged past; hauling the knot in; up | `recover`, `great_rest`, `ward_swung`, the Barrage's first swing; `whirl_rest` |
| `whirl0`, `whirl1` | the knot whirled over his cap | the Barrage, Ward |
| `spent0`, `spent1`, `flinch`, `fall0`, `kneel`, `collapse`, `fallen` | on his hunkers, the fist in the dirt; struck back; down | exhausted, bitten, death |

Still to cut (step 4, poses named in the new attacks above): `sheaf*`, `pitch*`, `round*`, `beat*`
and the `sheaf` token (Field-Burner); `tom*`, `fling_tom` and her drawings without the tom, the
`tom` token (Mother); `flail_hit`, `flail_past`, `spin*`, `dizzy*` (Knotter).