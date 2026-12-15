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
  jolt), swung out and back at the end of his arm, turned from the line as a mower from the corn,
  further and on his toes with the fire as big as he is (each step a jolt), held shaking (out to
  his side, not overhead: the first after film showed a torch raised straight up lost under the
  HUD and behind his own brim from the camera); on the drawing the line catches, the whole of him thrown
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

### The Field-Burner (`field_burner_meshes.gd`, 42 drawings, most 3434 triangles, worst cut 10.6 ms; 27 after step 1, 17 on `work_clothes.gd` before)

| Drawing | What it is | Drawn on |
|---|---|---|
| `walk0`-`walk3` | a long stride into the wind, the torch at his shoulder streaming fire, the fork a staff; the heel lands on `walk0`, `walk2` | walk, walk_in |
| `stand`, `hold0`, `hold1` | standing; the torch held up and the wind taking the fire (1.45, 1.7) | entrance, taunt |
| `gather` | the torch drawn back low behind his right hip, turned away | `mark_line`, `ward_line` (first drawing) |
| `raise0`, `raise1` | swung out and back at the end of his arm, turned from the line (fire 1.5); further on his toes (2.1), held shaking | `mark_line`, `ward_line`, rage |
| `sweep`, `past`, `back` | thrown over after the torch, the fire laid flat (2.3) along the stubble at his reach, the brim flying; past; back | `ignite`, `ward_lit`; `recover`'s first |
| `cough0`, `cough1` | bent over the planted fork, coughing his smoke out pale, the hat knocked down his back on its cord so the doubled man shows (step 4) | `recover`, `brands_rest`, `sheaf_rest` |
| `sheaf0`, `sheaf1`, `sheaf2`, `sheaf2b` | a pale sheaf speared on the tines and lit; swung back low to his left; up and out over his shoulder blazing, held shaking (two) | `sheaf` |
| `pitch`, `pitch_past`, `pitch_back` | pitched, the fork flung after it on the tick it leaves the tines (carries `left` and `fork`, the release); the tines in the stubble; back on the fork watching it burn | `sheaf`, `sheaf_rest` |
| `round0`, `round1`, `round1b` | crouched, the torch drawn back low across him to his left hip; further and lower, the fire grown, held shaking (two) | `round` |
| `round_hit`, `round_past`, `round_back` | swung round at arm's length on the drawing the ring bites, the fire laid flat along it; round behind him; unwinding | `round_rest` |
| `beat0`, `beat1` | the fork stood in the stubble, the caught sleeve held off and slapped out, the hat down his back | `round_rest` |
| `fling`, `watch0`, `watch1` | the torch thrust up, brands flung off it; held high watching them fall | `brands` |
| `ward0`, `ward1` | by his stacks, the fork driven in, the torch held out | Ward |
| `spent0`, `spent1`, `flinch`, `fall0`, `kneel`, `collapse`, `fallen` | on one knee, the torch guttering; struck back; down, the brim rolled off | exhausted, bitten, death |

### The Mother of Cats (`mother_of_cats_meshes.gd`, 36 drawings, most 2981 triangles, worst cut 10.7 ms; 28 after step 1, 17 before)

| Drawing | What it is | Drawn on |
|---|---|---|
| `walk0`-`walk3` | a shuffle, the skirts rocking and the cats under them moving, two pairs of eyes, tails flicking | walk, walk_in |
| `stand`, `call0`, `call1` | standing; the long hands spread, calling them, every eye open | entrance, taunt |
| `gather`, `hold0`, `hold1` | sunk with the hem in her fists; drawn up, four pairs; on her toes, six, the tom arched, held shaking | `mark_pour`, `ward_pour`, rage; `claw` (`gather`, `hold0`) |
| `spring`, `settle`, `drop` | the hem flung up, the cats leaping out of it; down past her heels; bent | `recover`'s first, `ward_poured`; `rest`'s first |
| `bow0`, `bow1` | bent double, heaving, the skirts empty | `recover`, `rest`, `rakes_rest`, `claw_rest`, `tom_rest` once he is home |
| `cock0`, `rake0`, `cock1`, `rake1` | a claw half as big again (step 4) drawn back high over her shoulder; raked down across as far as she reaches, its path four raked strokes as wide as the prints; the other | `rakes`, `rakes_rest`'s first; `claw`, `claw_rest` |
| `tom0`, `tom1`, `tom1b` | the tom plucked off her shoulders by the scruff, spitting and spread; drawn back over her hood, held shaking (two) | `tom` |
| `fling_tom`, `tom_past`, `tom_back` | flung, both arms after him, on the tick he leaves her hands (carries `right` and `left`, the release); bent after him; up to watch | `tom`, `tom_rest`'s first |
| `bare0`, `bare1` | bent winded, heaving, her shoulders bare | `tom_rest` until he is home |
| `ward0`, `ward1` | the hands raised over her skirts, the skirts heaving | Ward |
| `spent0`, `spent1`, `flinch`, `fall0`, `kneel`, `collapse`, `fallen` | sunk in her skirts; struck back, the tom gone; down | exhausted, bitten, death |

### The Rat-Knotter (`rat_knotter_meshes.gd`, 42 drawings, most 2415 triangles, worst cut 9.5 ms; 32 after step 1, 19 before)

| Drawing | What it is | Drawn on |
|---|---|---|
| `walk0`-`walk3` | a long stooped lope, the knot fist at his chest, the grab hanging | walk, walk_in |
| `stand`, `show0`, `show1` | standing; a dead rat held up by its tail and shaken | entrance, taunt |
| `crouch`, `reach0`, `reach1` | crouched; reaching for the spot; further, the fingers spread, held shaking | `mark_snatch` |
| `grab`, `pull` | thrown flat out along the ground, the hand slammed down; yanked up | `tie`'s and `miss`'s first |
| `tie0`, `tie1`, `miss` | tying them into the knot; staring at the empty hand | `tie`, `miss` |
| `brace`, `wind0`, `wind1` | braced; the fist back over his left shoulder; further, on his toes, held shaking | `mark_swing`, `ward_swing`, rage, the Barrage; `flail`'s first and last |
| `sweep`, `drag`, `haul0`, `haul1`, `back` | flung across to his right; dragged past; hauling the knot in; up | `recover`, `great_rest`, `ward_swung`, the Barrage's first swing; `haul`, `back` in `flail_rest` and `whirl_rest` |
| `whirl0`, `whirl1` | the knot whirled over his cap | the Barrage, Ward, `flail` |
| `flail_hit`, `flail_past` | brought down overhead before him on the drawing the circle bites, the fist driven down the cord at the knot; leant back hauling it out of the dirt | `flail_rest` |
| `spin0`-`spin3` | crouched and turning, the fist after the knot out to his left, ahead, right, behind: the quarter the knot is in | `whirl`, `whirl_rest` |
| `spin_hit0`, `spin_hit1` | flung out at full stretch as the ring bites; round behind him | `whirl_rest` |
| `dizzy0`, `dizzy1` | dizzy, staggering on one foot, an arm flung out for balance one side then the other, the head lolling (each turned 0.22 rad the other way) | `whirl_rest` |
| `spent0`, `spent1`, `flinch`, `fall0`, `kneel`, `collapse`, `fallen` | on his hunkers, the fist in the dirt; struck back; down | exhausted, bitten, death |

Cut in step 4 (its handover, at the end): `sheaf0`-`sheaf2b`, `pitch`, `pitch_past`, `pitch_back`,
`round0`-`round1b`, `round_hit`, `round_past`, `round_back`, `beat0`, `beat1` and the `sheaf`
token (Field-Burner); `tom0`-`tom1b`, `fling_tom`, `tom_past`, `tom_back`, `bare0`, `bare1`, the
`tom`, `tom_run0`, `tom_run1` tokens, and `cock0`-`rake1` grown (Mother); `flail_hit`,
`flail_past`, `spin0`-`spin3`, `spin_hit0`, `spin_hit1`, `dizzy0`, `dizzy1` and the `knot` token
(Knotter). Nothing is pre-wired on an old drawing any more.

## Handover (steps 1, 2, 3 and 5; step 4, cutting the new attacks' poses, is next)

### Commits on `gods-country` (from gods `2cddd621`)
- `db2c2821` Playground: the Countryside's ground and its three bosses' moves (`--area=countryside`; moves `line`, `pincer`; `pour`; `snatch`, `swing`; `barrage` refused by whoever has none).
- `d1153c68` Countryside notes: the pass sheet, the new attacks and Astra's spec.
- `20ee902b` Field-Burner redrawn as his own (`field_burner_meshes.gd`; `field_burner.gd` `pose_action`/`pose_phase` key read; `barrage.gd` his Barrage's pose names).
- `f8fbb00e` Mother of Cats redrawn as her own (`mother_of_cats_meshes.gd`; `mother_of_cats.gd` key read; `barrage.gd`).
- `b53a207c` Rat-Knotter redrawn as his own (`rat_knotter_meshes.gd`; `rat_knotter.gd` key read and the knot's wind and sweep; `barrage.gd`), and the "Countryside blows on their drawings" check (`tests/boss_review.gd`).
- the last: this handover.

### What changed, per boss
- **Field-Burner** (27 drawings, was 17 on the shared `work_clothes.gd`). His own body: a long scarecrow farmhand under a great torn straw brim (the read from over him), rag mask, rope belt, smock blown down the wind, a straw torch with his own fire (black, the enemy's ink up the tongues, a bone heart), a hayfork. Every blow from its own start, opening on its wind-up. Line and pincer: `gather` (torch back low), `raise0`/`raise1` (swung out and back at the end of his arm, then further on his toes, fire 1.5 → 2.1, held shaking), `sweep` on the drawing the line catches (fire laid flat at his reach, the brim flying), `past`, `back`, the cost coughing over the fork. Barrage (`brands`): brands flung off the torch, a jolt as each row lands; `brands_rest` coughing. Ward: `ward_line`/`ward_lit` read from `field_burner.gd`. Entrance/taunt `hold0`/`hold1`; rage `raise0`/`raise1`; walk three drawings a step with heel squash; death with landings and the brim rolled off.
  Fixed after the first after film: the wind-up held the torch straight up, which from the camera put the fire under the HUD and behind his brim; now it swings out to his side (refilmed).
- **Mother of Cats** (28 drawings, was 17). Her own body: a stooped crone whose skirts are a haystack of cats (lumps moving between drawings), eyes in the enemy's ink (two pairs walking, six at the pour), tails under the hem, a hood with a long bone nose, a great tom on her shoulder, long arms with long nails (she had no arms). Pour: `gather`, `hold0`, `hold1` held shaking; `spring` (the hem flung up, cats leaping out of it at the hem) on the drawing the cats come; `settle`, `drop`, `bow0`/`bow1` heaving; up. `rest` (six alive) heaves instead of one still bow. Barrage (`rakes`): the right claw cocked and raked down as the first prints land, the left as the second. Ward: `ward_pour`/`ward_poured`.
- **Rat-Knotter** (32 drawings, was 19). His own body: a stooped rat-catcher, flat cap with a band in the enemy's ink, sharp face, dead rats at his belt, a hank of cord, the knot's cord wound round his left forearm to the fist (`knot_hand`), a great grab hand. Snatch: `crouch`, `reach0`, `reach1` held shaking, `grab` (thrown flat out, the hand slammed down) on the landing (it used to land 0.25 s early), `pull`, then `tie0`/`tie1` or `miss` (staring at the empty hand). Swing: `brace`, `wind0`, `wind1`, `sweep` as the arc bites, `drag`, `haul0`/`haul1`, `back`. The knot's own drawing now winds on his fist's side and sweeps to his right (it wound one side and swept from the other every other swing). Barrage (`great_swing`): whirled over the cap, wound, flung at each bite. Ward: `ward_swing`/`ward_swung`, the Ward and rage whirl the knot. Entrance/taunt: a dead rat shown by its tail.
- All three: `barrage.gd TURNS` pose names (`brands`/`brands_rest`, `rakes`/`rakes_rest`, `great_swing`/`great_rest`); the six new attacks' keys pre-wired on existing drawings (`claw` on `gather`/`hold0`/`cock0`, `claw_rest` on `rake0`; `flail` on `brace`/`whirl`/`wind1`, `flail_rest` on `grab`; `sheaf`, `round`, `tom`, `whirl` on the masters' tells). Journeymen wear their master's drawings at 0.8 as before.

### Telegraphs, before and after
Unchanged. No timing, damage, reach or mark was touched; the new code is key reads for the drawings (`pose_action`/`pose_phase`) and the Knotter's knot drawing. Field-Burner line/pincer 1.10 s, Barrage 1.5 s (+0.95 s), Ward 0.90 s; Mother pour 1.05 s, Barrage 1.25 s (+0.95 s), Ward 1.00 s; Knotter snatch 0.95 s, swing 1.15 s + 0.02 s a rat, Barrage 1.35 s (+1.2 s), Ward 1.30 s (1.12 s in Ward II). The six new attacks (not built) are specified at or above each master's floor: Sheaf 1.6 s, Round 1.5 s, Claw 1.35 s, Tom 1.5 s, Flail 1.35 s + 0.02 s a rat, Whirl 1.5 s.

### Checks (headless, seed 43, in this worktree after the last drawing change)
- `run_tests.ps1` (quick): `PASS run_checks`, `CHECKS_QUICK checks=138 failures=0`.
- `--endless-check`: `PASS endless 68,51s`, `ENDLESS_FLOW checks=357 failed=0`.
- `--endless-check --boss-review`: `PASS endless 48,76s`, `BOSS_REVIEW checks=153 failed=0`, with "Countryside blows on their drawings" (27 blows: the 23 attacks and the four pre-wired `claw`, `claw_rest`, `flail`, `flail_rest`) all on their drawings.
- `--endless-check --areas-check --area=countryside`: `PASS endless 57,88s`, `ENDLESS_AREAS checks=54 failed=0`.
- `--endless-check --area=countryside --field-hunt-check`: **`FAIL`, `ENDLESS_FIELD_HUNT checks=32 failed=1`**: "Mother of Cats: the swarm can kill her feral cats (killed=0->0)" (`check_field_hunt.gd:381`). **Not this lane's**: it fails the same with every file this lane changed put back to gods `2cddd621` (`fieldhunt_base_all`: FAIL, 32 checks, 1 failed, the same line), and the swarm's bites are the Colony's (`colony*.gd`, `native/`), the performance lanes' files. It passed in earlier handovers (32 checks, 0 failed), so something merged into gods since stopped the swarm biting a paused cat. For whoever owns the Colony.
- Playground, headless, 20 rats, every forced move: masters `walk=2,line,pincer,barrage,ward=6,bite,exhausted,death` (`PASS endless 23,87s`), `walk=2,pour,pour,barrage,ward=4,…` (`PASS 24,06s`), `walk=2,snatch,swing,snatch,barrage,ward=6,…` (`PASS 23,66s`); Journeymen (`kind:journeyman`, no Barrage) `walk=2,line,pincer,ward=2,bite,death`, `walk=2,pour,pour,…`, `walk=2,snatch,swing,…` (`PASS 22,55s`, `64,64s`, `93,05s`, the last two slow from load on the machine); each `PLAYGROUND PASS reason=limit … rats=20`. `--playground=fumigator --playground-moves=barrage` refuses: "Unknown playground move 'barrage' for fumigator".
- `--endless-probe --journeymen-film` (cuts): `PASS endless 66,12s`, `JOURNEYMEN_FILM ok=true`, `cut_field_burner:drawings=27,ms=180.4,worst_ms=7.3,most_tris=2928`, `cut_mother_of_cats:drawings=28,ms=163.3,worst_ms=7.3,most_tris=2981`, `cut_rat_knotter:drawings=32,ms=184.3,worst_ms=6.0,most_tris=2415` (under 20 ms and 6000 triangles each).

### Films (1280×720, 30 fps, framed, Countryside stubble, 8 rats, seed 43; `builds/anim/pass/`, contact sheets `builds/pv/<kind>_<before|after>_NN_<move>.jpg`)
Before and after share their move frames (only the drawings changed):
- `field_burner_before.mp4` / `field_burner_after.mp4`: walk=4 87, line 207, pincer 339, barrage 470, ward=3 618, walk=3 876, bite 967, death 982. The after was filmed again after the wind-up fix.
- `mother_of_cats_before.mp4` / `mother_of_cats_after.mp4`: walk=4 87, pour 207, pour 328, barrage 449, ward=3 590, walk=3 848, bite 938, death 954.
- `rat_knotter_before.mp4` / `rat_knotter_after.mp4`: walk=4 87, snatch 207, swing 302, snatch 422, swing 517, barrage 638, ward=3 789, walk=3 1047, bite 1138, death 1153.
Watch for: the line's wind-up and the fire laid at 230-245 (Field-Burner), the hem flung and a cat leaping out of it at 240-242 (Mother), the snatch thrown flat at 236-238 and the swing's sweep at 339-341 (Knotter).

### What is left
- **Astra lane** (spec above, "Behaviour spec for the Astra lane"): the Field-Burner's fire in the world in his inks (the lanes' FirePatch tongues, the red embers of the shared `flame` effect, the Barrage's red-tipped brands) as the Pits lane does for an enemy's fire on the ground; his fire laid from his torch; his brands flung up off the torch instead of falling from the sky; the Mother's cats spawned at the hem's edge (r 2.4) so the drawing's cats and the world's are one; the Knotter's knot following his Barrage and drawn bigger (rats 1.25×, cord 1.6×); the six new attacks and their playground moves; optionally a flinch in `recover`. `vfx.gd` and `effects.gd` untouched here.
- **Opus, step 4**: cut the new attacks' drawings named in the art table's "Still to cut" (until then they are pre-wired on the old ones and the boss review holds them).
- The failing field-hunt check above (not this lane's).

### The owner's eye (on the after films)
- **Mother of Cats** is the strongest of the three: the black bell lumped with cats, eyes in the enemy's ink and tails under the hem reads as a haystack of cats from above, and the pour has its moment (on her toes, every eye open, then the hem flung and a cat out of it). What still lets her down is the world: her cats appear 1.65 m off as she springs, not out of the hem (Astra). Her Barrage rakes read as an arm across her, small against prints 2.9 m apart.
- **Rat-Knotter**: the snatch, thrown flat along the ground with the hand slammed down on the landing, is the best single drawing in the lane, and it lands on time now (it was 0.25 s early). The swing winds and sweeps the same way as his knot. The knot is still small for arcs of 8-10 m and does not follow his Barrage (Astra).
- **Field-Burner**: the great torn brim is the read, a scarecrow and no longer the shared workman, and the fire laid flat at the end of his reach carries the line. From over him the brim hides most of his body, so the cough is mostly a rocking hat. In the Barrage he stands at the frame's edge while red-tipped brands fall from the sky, not his torch: the biggest gap left, and it is behaviour (Astra). The first after film raised the torch straight up, lost under the HUD and behind the brim; fixed to swing out to his side and refilmed.

## Handover (step 4: the six new attacks drawn)

### Commits on `gods-country4` (from gods `3f69e344`)
- `e9b09e2e` The Field-Burner pitches his sheaf, and coughs out from under his hat (`field_burner_meshes.gd`; the `sheaf` token in `token_meshes.gd`).
- `be6a85a0` The Field-Burner's Burning Round drawn (`field_burner_meshes.gd`).
- `4da1b469` The Mother of Cats' claw grown to its rake: the Claw's drawings and her Barrage's (`mother_of_cats_meshes.gd`).
- `faf709c5` The Mother of Cats flings her tom (`mother_of_cats_meshes.gd`; `mother_of_cats.gd` `fly()` shows the tom's tokens; `tom`, `tom_run0`, `tom_run1` tokens).
- `2769a6b3` The Rat-Knotter's Flail lands, and his knot is cut (`rat_knotter_meshes.gd`; `rat_knotter.gd` shows the `knot` token; the token).
- `f490bc0d` The Rat-Knotter's Whirl drawn (`rat_knotter_meshes.gd`).
- `f0ecbcf2` The boss review expects the six new attacks' own drawings (`tests/boss_review.gd` `country_blows()`).
- the last: this handover and the art table.

### The drawings, as drawn (12 a second, counted from each blow's start)
- **Pitch the Sheaf** (1.6 s, unchanged): `sheaf0` 0-2 (a pale sheaf speared on the tines and lit, jolt), `sheaf1` 3-5 (swung back low to his left), `sheaf2`/`sheaf2b` 6-8 (up and out over his shoulder blazing, shaking), `pitch` 9-10 (the sheaf leaves the tines at 0.8 s, inside tick 9; hit squash), `pitch_past` 11-13 (the tines in the stubble), `pitch_back` to the end. `sheaf_rest`: `pitch_back` four ticks, then `cough0`/`cough1`, up for the last 0.17 s. The flying sheaf is the `sheaf` token at twice life (673 triangles), tumbling.
  At contact: the throw. The whole fork goes after the sheaf, the body pitched along the line it flies.
- **The Burning Round** (1.5 s): `round0` to 0.75 s (crouched, the torch drawn back low across him to his left hip), `round1` (jolt) then `round1`/`round1b` shaking the last 0.42 s (further and lower, the fire grown). `round_rest`: `round_hit` 2 ticks (swung round at arm's length, the fire laid flat along the ring; hit squash), `round_past` 2, `round_back` 2, then `beat0`/`beat1` two ticks each (the fork stood in the stubble, the caught sleeve held off and slapped out), up the last 0.17 s.
  At contact: a man at full stretch with the fire laid round him on the black ring.
- **Claw** (1.35 s, the order from step 1 kept): `gather`, `hold0` 1-3, `cock0` from tick 4 (jolt), shaking the last 0.45 s. `claw_rest`: `rake0` 2 ticks (hit), `settle` 2, `bow0`/`bow1`, `stand`. The cut is new: `cock0`-`rake1` with the claw half as big again (1.7), the hand drawn back higher and raked further across, and the nails' path four parallel raked strokes, lit on the outside, about 4.6 m long.
  At contact: a great hand raked down across her as far as she reaches.
- **Fling the Tom** (1.5 s): `tom0` 0-3 (plucked off her shoulders by the scruff, spitting and spread), `tom1`/`tom1b` 4-8 (held up over her hood, shaking), `fling_tom` 9-10 (he leaves her hands at 0.825 s, inside tick 9; both arms flung after him; hit squash), `tom_past` 11-13, `tom_back` to the end. `tom_rest`: `tom_back` one tick, `bare0`/`bare1` (bent winded, her shoulders bare) until tick 12 (1.0 s, when he is home), then `bow0`/`bow1` (jolt), `stand` the last 0.17 s. His tokens: `tom` (spread, flying and springing home, 685 triangles) and `tom_run0`/`tom_run1` (running home for the first 0.75 s, turned along his way, 393).
  At contact: both arms thrown after a spread black cat. `tom0`-`tom1b` are not aimed (she turns as she walks, never her back to the page): turned fully to a mark up the page, the cat held over her hood was hidden behind her and read as a lump. `fling_tom` and `tom_past` are aimed.
- **Flail** (1.35 s + 0.02 s a rat, the tell from step 1 kept: `brace`, `whirl0`/`whirl1` overhead, `wind1` shaking the last 0.42 s). `flail_rest`: `flail_hit` 2 ticks (brought down overhead before him, the fist driven down the cord at the knot; hit squash), `flail_past` 2 (leant back hauling it out of the dirt; jolt), `haul0`/`haul1`, `back` the last 0.17 s.
  At contact: bent double over the cord, the fist at the knot.
- **Whirl** (1.5 s): each tick the drawing of the quarter the knot is in as `rat_knotter.gd` swings it (`spin0` out to his left, `spin1` ahead, `spin2` right, `spin3` behind), crouched and turning with his fist after it; jolt on the first, shaking the last 0.42 s. `whirl_rest` (1.4 s): `spin_hit0` 2 ticks (flung out at full stretch as the ring bites; hit), `spin_hit1` 2 (round behind him), `spin0` 1, then `dizzy0`/`dizzy1` three ticks each (staggering on one foot, an arm flung out for balance one side then the other, turned 0.22 rad each way), `back` the last 0.17 s.
  At contact: flung out flat at the end of his arm, the knot at the end of the cord.
- `knot_hand` (the cord round his left forearm to the fist) is on every Knotter drawing, the new ones included.

### The owner's eye, fixed
- **Field-Burner: the brim hid him, so the cough was a rocking hat.** His cough now knocks the hat off his head down his back on its cord (`slide`, `tip`), so from over him the doubled man shows, crown and straw hair and the hand on the fork, and his smoke is coughed out in pale curls over his black (black smoke was lost on him). The sleeve-beating after the Round has the hat down his back the same way.
- **Mother of Cats: her Barrage rakes read as an arm across her, small against prints 2.9 m apart.** The claw is 1.7 (was 1.15), drawn back high over her shoulder (hand 4.75 m up) and raked down across to 3.3 m before her, the trail four raked strokes reaching about 4.6 m. It now reaches the near print and points at the far ones; it still does not cover the whole 2.9 m spread, which would need the prints closer or a far longer arm.
- **Rat-Knotter: the knot was small for 8-10 m arcs.** The knot is a cut knot of cord (the `knot` token: a black core, five loops edged in bone, the eye at its crown in the enemy's ink, ends hanging; 1242 triangles), 0.8 m bare and 0.12 m more for every rat tied in, rocking, scaled with him. The tied rats ring it wider (0.45 + 0.09 a rat, was 0.24 + 0.04) and larger (1.5, was 1.25).

### Telegraphs
None shorter, none changed. No mark, damage, reach or timing was touched. The release data is kept: `pitch` carries `left` and `fork` (the sheaf leaves 2.0 m along the fork from the left hand), `fling_tom` carries `right` and `left` (the tom leaves halfway between the hands). The code changes outside the meshes are drawing glue only (below).

### Films (1280x720, 30 fps, framed `--playground-frame=20`, Countryside stubble, 8 rats, seed 43; `builds/anim/pass/`, contact sheets `builds/pv/<kind>_new_NN_<move>.jpg`; frames deleted)
- `field_burner_new.mp4`: walk=2 87, sheaf 147, round 286, sheaf 414, death 546. Watch: the sheaf lit and swung 147-169, pitched at 172 with the token flying, the cough with the hat down his back 197-229; the round's crouch 286-329, `round_hit` 331-334, the beating 345-366.
- `mother_of_cats_new.mp4`: walk=2 87, tom 147, claw 291, barrage 413, death 554. Watch: the tom held over her hood 157-169, flung at 172, running home on his token 197-215 while her shoulders are bare, on them again by 227; the claw cocked 291-330 and raked at 332; the Barrage's rakes 413-460.
- `rat_knotter_new.mp4`: walk=2 87, snatch 147, snatch 242, flail 336, whirl 458, swing 586, death 707. Watch: `flail_hit` 381-384 and `flail_past` 386-389; the whirl's turning drawings with the knot on the ring 458-503, flung out at 503, dizzy 515-545.
The pale frames where a figure turns bone (the Knotter's flail 344-349 and 381-389) are the bitten flash, not a drawing.

### Checks (headless, seed 43, in this worktree after the last drawing change)
- `run_tests.ps1` (quick): `PASS run_checks 15,78s`, `CHECKS_QUICK checks=138 failures=0`.
- `--endless-check`: `PASS endless 37,54s`, `ENDLESS_FLOW checks=357 failed=0`.
- `--endless-check --boss-review`: `PASS endless 53,70s`, `BOSS_REVIEW checks=322 failed=0`; "Countryside blows on their drawings" with the six new attacks on their own drawings (`pitch`, `pitch_back`, `round0`, `round_hit`, `fling_tom`, `tom_back`, `spin0`, `spin_hit0`, `rake0`, `flail_hit`).
- `--endless-check --area=countryside --field-hunt-check`: `PASS endless 30,62s`, `ENDLESS_FIELD_HUNT checks=32 failed=0` (the feral-cat failure of steps 1-3 is gone at this base).
- `--endless-check --areas-check --area=countryside`: `PASS endless 34,66s`, `ENDLESS_AREAS checks=54 failed=0`.
- `--endless-probe --journeymen-film` (cuts): `PASS endless 46,81s`, `JOURNEYMEN_FILM ok=true`.
- Playground, headless, 20 rats, every forced move old and new: `field_burner` `walk=2,line,pincer,sheaf,round,sheaf,barrage,ward=6,bite,exhausted,death` (`PASS 28,35s`), `mother_of_cats` `walk=2,pour,pour,claw,tom,claw,barrage,ward=4,bite,exhausted,death` (`PASS 27,33s`), `rat_knotter` `walk=2,snatch,swing,snatch,flail,whirl,barrage,ward=6,bite,exhausted,death` (`PASS 27,07s`); Journeymen (they have none of the new attacks: `playground_move` refuses them) `walk=2,line,pincer,ward=2,bite,death`, `walk=2,pour,pour,ward=2,bite,death`, `walk=2,snatch,swing,ward=2,bite,death` (`PASS 25,93s`, `25,66s`, `25,90s`); each `PLAYGROUND PASS reason=limit … rats=20`.
- Each intermediate commit's meshes were loaded and cut through the previewer (`fb1` 34 drawings, `mc1` 28, `rk1` 34, no errors); the checks above ran on the final tree.

### Budgets (the game's `cut_<kind>` lines)

| Master | Drawings | Most triangles | Worst cut |
|---|---|---|---|
| Field-Burner | 42 (was 27) | 3434 (`sheaf1`, `sheaf2`, `sheaf2b`) | 10.6 ms (was 7.3) |
| Mother of Cats | 36 (was 28) | 2981 (unchanged; the new ones at most 2697, `tom1b`) | 10.7 ms (was 7.3) |
| Rat-Knotter | 42 (was 32) | 2415 (unchanged; the new ones 2333) | 9.5 ms (was 6.0) |

Under 6000 triangles and 20 ms each. The worst cuts went up with more and denser drawings; all are cut once at load. Tokens: `sheaf` 673, `tom` 685, `tom_run0`/`tom_run1` 393, `knot` 1242.

Shares of the new drawings (averaged over four headings, 38 px a metre): Field-Burner black 58-64 %, bone 32-40 %, enemy's ink 1.2-5.7 % (`round1b` the most, the fire grown); Mother black 66-77 %, bone 22-34 %, ink under 1 %; Knotter black 62-67 %, bone 33-37 %, ink about 1 %. No red.

### For Astra
- No timing to carry: every warning is as specified (Sheaf 1.6 s, Round 1.5 s, Claw 1.35 s, Tom 1.5 s, Flail 1.35 s + 0.02 s a rat, Whirl 1.5 s).
- Drawings that read behaviour, to change together with it: `field_burner_meshes.gd` `_sheaf` pitches at half the blow (`fly()` releases at `remaining <= duration * 0.5`); `mother_of_cats_meshes.gd` `_tom` flings at 0.55 (`TOM_RELEASE`) and `tom_rest` shows her shoulders bare for the first second (the tom runs home for 0.75 s and is on them by 1.0 s); `rat_knotter_meshes.gd` `_whirl` repeats the knot's path from `rat_knotter.gd` (`1.4 - TAU * (p + p * p)` from his heading) to pick the quarter drawn.
- Glue changed in behaviour files (drawing only): `mother_of_cats.gd` `fly()` shows `tom_run0`/`tom_run1` turned along his way for the first 0.75 s of the run home and the `tom` token otherwise (`Marks.redraw`, `drawn` meta); `rat_knotter.gd` makes the `knot` token in `_build`, places, sizes and rocks it in `_update_knot_visuals`, hides it when beaten, and rings the tied rats wider and larger.
- Still open from steps 1-3: the Field-Burner's fire in the world in his inks and his brands flung up from the torch; the Mother's cats coming out of the hem; the knot following the Knotter's Barrage; optionally a flinch in `recover`.

### For the owner's eye
- **Field-Burner**: the sheaf is the clearest new thing: a pale bundle on the black fork, lit, then pitched with the whole body and tumbling on fire at twice life. The cough now shows a man doubled over a fork with his hat hanging down his back, not a rocking hat. The Round's crouch sits under its own teal ring for the whole tell, so it is the ring that is read, and then the drawing at the bite.
- **Mother of Cats**: the tom held up over her hood and flung with both arms after it reads, and her shoulders stay bare until he is home. The rakes are bigger and longer, but the prints are still spread wider than any arm (above).
- **Rat-Knotter**: the knot reads as a knot on 8-10 m arcs now, rats tied round it. The Whirl's quarter drawings follow it round him, and the dizzy stagger after is the cost.
