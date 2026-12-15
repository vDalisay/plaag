# Plague Pits lane notes: the Fumigator, the Gravedigger Captain and the Bone-Burner

The Opus lane of the boss animation pass (`boss_pass_brief.md`) for the Plague Pits. The rule
is "A boss's attack" in `docs/guidance/woodcut-animation.md`. The worked examples are
`town.md`, `elites.md` and `harbour.md`.

## The playground

Commit `af261e00` makes all three filmable on their own ground:

- `--area=pits` stands the playground on the Plague Pits' square (`playground.gd` GROUNDS, `open_ground` furnishes a chunk with `pit_list`): its trenches, the great pyre, the gibbet and the bell, and no buildings.
- `pot`, `pots` and `fumigate` for the Fumigator; `dig` for the Gravedigger Captain; `hurl` for the Bone-Burner (`playground_move` in each script). A scripted hurl is never turned into his Barrage, and his `recover` returns him to a walk while the playground has moves for him.
- The Fumigator has no Barrage (`barrage.gd TURNS`), so `barrage` is refused for him by name: "Unknown playground move 'barrage' for fumigator. Known moves: walk=<seconds>, ward, bite, exhausted, death, pot, pots, fumigate". The other two have one.

## Telegraphs, measured from the code (before)

| Boss | Attack | Warning | Mark | Damage | Then |
|---|---|---|---|---|---|
| Fumigator | Pot (`mark_pot`), two every third turn | 1.15 s | a circle r 1.55 at the spot, a smoke lane 6.5 × 1.65 m downwind | smoke: 1.0 to the Lead Rat after 0.85 s in it, then every 0.95 s; followers a wound a second; the pot smokes 11 s | `recover` 1.5 s, open |
| Fumigator | Fumigate (`prime`, then `fumigate` 4.2 s) | 1.65 s | a circle r 5.8 round him | the cloud kills followers in it every 0.65 s; the Lead Rat takes the smoke's 1.0 as above | `recover` 2.25 s, open |
| Fumigator | Ward pots ("Pots") | 0.95 s | 3 pots (4 in Ward II) round the Lead Rat, lanes 8.5 × 2.15 m (10.5 × 2.6 m) | the smoke's | runs during the Ward; smashing them breaks it |
| Captain | Dig (`mark_dig`) | 1.05 s (0.89 s in a Ward) | a lane 9.2 m across the Lead Rat's way, a circle r 3.2 | none: the trench blocks for 3.2 s (1.8 s in a Ward) | `recover` 1.45 s, open |
| Captain | Cave-in (4.55 s after a trench opens, his action or not) | 1.35 s (1.15 s in Ward II) | the trench's banks, 2.05 m either side | 1.5 to the Lead Rat and a 0.6 s stun; followers in it killed | none of his own |
| Captain | Barrage (spade line) | 1.2 s each, 0.24 s apart | six circles r 1.8 in a line from him | 1.0 | `recover` 1.65 s |
| Bone-Burner | Hurl (`draw_bone` 0.78 s, 0.85 s from his entrance, then `hurl_bone` 0.65 s), two every third | no mark while he draws; 1.25 s from the throw | a ring r 2.45 (half 0.85) where it lands | fire: 2.0 to the Lead Rat after 0.25 s in a patch; followers burn | `recover` 1.25 s, open |
| Bone-Burner | Barrage (bones from above) | 1.35 s, then 1.5 s for the middle (lands 2.5 s in) | five circles r 2.05 on a ring 4.4 m round the Lead Rat, then one r 2.85 in its middle | 1.0 | `recover` 1.65 s |
| Bone-Burner | Ward volleys ("Pyres") | 1.25 s each, the first 1.1 s in, then every 2.6 s (2.21 s in Ward II) | as the hurl, one bone (two in Ward II) | as the hurl | runs during the Ward; breaking his pyres breaks it |

Floors for new attacks (at least his shortest warning for that damage, outside a Ward):
- **Fumigator: 1.15 s at 1.0** (the pot). No pot hurts sooner than 2.0 s after its mark (0.85 s in the smoke), so his new attacks keep his cloud's 1.65 s.
- **Captain: 1.2 s at 1.0** (the Barrage); 1.35 s at 1.5 (the cave-in).
- **Bone-Burner: 1.35 s at 1.0** (the Barrage); 1.25 s at 2.0 (the hurl's fire).

## Pass sheet

### The Fumigator (23 drawings, his own file)

**Pot (`mark_pot` drawn as `flask`, 1.15 s).**
- Gather and hold: `swing` 0.23 s, `heave` 0.23 s. **Lacks** a held wind-up that grows; it is over in under half the mark.
- Strike: `throw` at 0.46 s. **The pot leaves his hand 0.69 s before it is anywhere**: it does not fly (`fumigator.gd` sets the pot at the spot as the mark ends, `place_pot`).
- Overshoot and returns: `after`, then `walk1` stood still for the last 0.23 s. **Lacks** a return.
- Recovery (`recover`, drawn `bow`, 1.5 s open): bowed, a boil. Fine; **lacks** the rise back to his walk.

**Fumigate (`prime` 1.65 s, drawn as `flask`).**
- **`prime` is drawn as the pot's throw**: he throws a pot that never lands while the ring is marked round his own boots. **Lacks everything** the cloud asks: the valve, the pressure growing, the burst.
- `fumigate` (`vapour`, 4.2 s): `stand`, then `lift`/`lift1` for the rest. **No hit drawing**: the cloud is let out with nothing on the page.
- `recover` 2.25 s: the pot's bow. **It reads as the pot's cost, not the cloud's.**

**Walk.** Four drawings a beat; two with a bob. Fine; **lacks** the feet landing.
**Entrance.** Stand, the pot lifted in a boil, a bow. Fine.
**Ward ("Pots").** `ward0/1`, low in his smoke, still while his pots land 0.95 s in. **Lacks** the throw. **10142 triangles** (seven billows of smoke), against 6000.
**Bitten.** `flinch` in his walk and bows (`figure.gd`'s list). Fine.
**Exhaustion.** `spent0/1` on one knee. **Lacks** the drop.
**Death.** `fall0` reeling, then the coat coming down round the tank in three. **Lacks** the landing.
**Barrage.** He has none.

### The Gravedigger Captain (16 drawings on the shared `work_clothes.gd`: hip height, bow and step)

**Dig (`mark_dig`, 1.05 s).**
- Gather: `draw` 0.24 s. Hold: `shoulder` for the rest, **one still drawing**, no boil, no growth.
- Strike: **none in the mark.** The trench opens as it ends; the blow shows only as `recover`'s first drawing (`dig`, 0.28 s), with no overshoot.
- Recovery (1.45 s): `dig`, `haul` held 0.9 s, `draw`. **Lacks** a boil and a return.

**Cave-in.** Disembodied: the trench falls in 4.55 s after it opens, whatever he is doing.
**Barrage (`mark_dig` over 2.4 s).** `draw`, then **`shoulder` held still for 1.85 s** while six circles bite one after another down the line. Then the dig's recovery.
**Walk.** Six drawings a second, no bob, no lean that changes, a shared figure of three numbers a pose.
**Entrance, rage and taunt.** The shared salute (`walk0`, `ward0`, `ward1`, `walk2`): **not his own.**
**Ward.** `ward0/1` four a second while his trenches are dug with no drawing.
**Exhaustion.** `spent0/1` three a second. **Death.** `flinch`, `kneel`, `collapse`, `fallen`, no landing.
**The figure.** The shared coat, boots and face; only the helmet, moustache, baldric and spade are his. **Lacks** his own posed body (the brief's thin five).

### The Bone-Burner (18 drawings on `work_clothes.gd`)

**Hurl (`draw_bone` 0.78 s, `hurl_bone` 0.65 s).**
- Gather: `rake` (stooped to the pyre) 0.21 s; `lift` 0.21 s; `cock` held 0.36 s. **Lacks** growth and a boil in the hold.
- Strike: `hurl` on `hurl_bone`'s first drawing, the drawing the bone leaves (`bone_burner.gd` launches it as `hurl_bone` begins). Good.
- Overshoot and returns: `follow` held 0.45 s. **Lacks** returns.
- Recovery (1.25 s): `stoop`, then `rake`. Fine; **lacks** a boil.

**Barrage (`hurl_bone` over 2.5 s).** **`follow` held still for 2.3 s** while two volleys fall from the sky on the ring and its middle.
**Ward ("Pyres").** `ward0/1` while his volleys are thrown with no drawing.
**Walk, entrance, rage, taunt, exhaustion, death.** As the Captain: the shared figure and the shared salute.
**Fire.** His own fire (`work_clothes.gd fire`) is black and enemy ink with a bone heart. The world's is not: the shared `flame` effect (`vfx_recipes.gd`, along every flight, at every landing and on his pyre) and the FirePatch rings (`weapon_component.gd`) print red. **For Astra** (below).

## The redraw (no new behaviour)

What each boss gets now, all on the actions they already have:

- **Fumigator.** Pot: swung back in two steps that grow (the pot bigger), held shaking, thrown at 0.6 of the mark (`throw`), past, up off it; the bow rises back to his walk. Fumigate: his own drawings for `prime` (the valve turned, the tank swelling in three steps, its hoops straining, held shaking), the burst on `fumigate`'s first drawing (arms flung wide, the cap blown, the gas round him), then the boil in his cloud; the cloud's cost drawn as `vapour_rest`. Ward: the pots thrown on a drawing before they land; the smoke cut under 6000. Exhaustion and death land. Feet land in the walk.
- **Gravedigger Captain.** His own posed body, cut as the Executioner (data poses): a big man in a captain's greatcoat with a baldric and two rows of bone buttons, a ribbed helmet with a curled brim, a hooked bone moustache over a black beard, a spade as tall as he is with a T-grip. Dig: the spade raised in steps, held shaking, driven in on the drawing the trench opens, past it, levering the earth, two returns. Barrage: raised, driven in as the first circle bites, heaved on as the line runs out. His own walk, entrance, taunt, rage, Ward (the first trench of each Ward on its drawing; the rest, see the spec), exhaustion, death.
- **Bone-Burner.** His own posed body: a hunched, hooded stoker, the hood a great hump with a barred kiln-door for a face, a leather apron, thighbones strapped across his shoulders. Hurl: the bone raked from the fire, lifted, cocked back in steps with its fire growing, held shaking, hurled on the drawing it leaves, past, two returns. Barrage: two great heaves of bones skyward, the first at the start, the second as the first volley lands. His own walk, entrance, taunt, rage, Ward (the first volley on its drawing; the rest, see the spec), exhaustion, death.

## New attacks (the masters' only; for the Astra lane, then my poses in step 4)

### The Fumigator: "The Jet"
- **He couples the hose to the tank and lets the whole tank out down the street in one green jet.** Long work: the answer when the Lead Rat stands off at 5-10 m, outside a pot's reach.
- Tell: the hose taken off his shoulder in both fists and levelled like a lance; the tank swelling in three steps, the hoops straining, the last held shaking, braced back.
- Strike: the jet out of the nozzle as one billowing column of green as long as the lane, thrown back on his heels by it, on the drawing the lane bites; overshoot (the hose bucking up), two returns.
- Marks: a lane 9 m × 1.6 m from 1 m in front of him toward the Lead Rat.
- Damage 1.0 to the Lead Rat in the lane; followers in it killed as the cloud kills. **Warning 1.65 s** (floor 1.15). Leaves no smoke.
- Recovery: 1.4 s open, the tank slack, wrestling the hose.
- Drawings to cut in step 4 (until then drawn on `prime` and `vapour_rest`): `jet0`, `jet1`, `jet2`, `jet3`, `jet_hit`, `jet_past`, `jet_back`, `jet_rest0`, `jet_rest1`.

### The Fumigator: "The Censer"
- **He swings his smoking pot round his head on its chain, paying out chain each turn, and brings it down round him in a ring.** Close work: today he only backs away from a Lead Rat inside 4 m.
- Tell: the pot let down on a chain from his glove; swung at his hip; swung over his hood, the chain longer and the pot bigger, smoke trailing round; the last turn held shaking.
- Strike: the pot slammed down on the street at full reach on the drawing the ring bites, the smoke bursting; overshoot, two returns (reeling in).
- Marks: a ring round him, inner 2.2 m, outer 4.6 m (his boots are safe).
- Damage 1.0 to the Lead Rat in the ring; followers in it killed. **Warning 1.65 s.** Not more than once in 6 s.
- Recovery: 1.3 s open, reeling the chain in hand over hand.
- Drawings to cut in step 4 (until then drawn on the pot's throw and its bow): `censer0`, `censer1`, `censer1b`, `censer2`, `censer2b`, `censer_hit`, `censer_past`, `censer_back`, `censer_rest0`, `censer_rest1`; a token `censer_chain` if the chain is laid in the world.

### The Gravedigger Captain: "Tamp It Down"
- **He swings his spade up over his helmet in both fists and slaps the flat of it down on the earth, as he tamps a filled grave.** Close work: today he has nothing for a Lead Rat at his boots.
- Tell: the spade gathered; raised in three steps, the blade growing to a door's breadth (1.4, 1.9, 2.4 times), up on his toes, the last held shaking.
- Strike: the flat of the blade on the earth before him, squatting into it, clods thrown, the helmet jumped, on the drawing the circle bites; overshoot, two returns.
- Marks: a circle r 2.8 centred 2.6 m before him.
- Damage 1.0; followers in it killed. **Warning 1.35 s** (floor 1.2).
- Recovery: 1.3 s open, leaning on the spade, wiping his moustache.
- Drawings to cut in step 4 (until then drawn on the dig's): `tamp0`, `tamp1`, `tamp2`, `tamp_hit`, `tamp_past`, `tamp_back`, `tamp_rest0`, `tamp_rest1`.

### The Gravedigger Captain: "The Spadeful"
- **He drives the spade in, loads it with a heap of grave-earth as big as a cart, and heaves it over the swarm.**
- Tell: the spade driven in; levered up with its load, the heap growing; swung back over his shoulder, held shaking.
- Strike: the heave on the drawing the earth leaves the blade (at 0.45 of the warning), the earth flying oversized (token `clod`, twice life) to land in three clods as the marks end; past, two returns.
- Marks: three circles r 1.8 in a fan 6-8 m before him.
- Damage 1.0 in each; followers in them killed. **Warning 1.4 s.**
- Recovery: 1.3 s open, the spade dragged back, winded.
- Drawings to cut in step 4 (until then drawn on the dig's): `load0`, `load1`, `load2`, `heave_hit`, `heave_past`, `heave_back`; token `clod`.

### The Gravedigger Captain: the cave-in given his order (not an attack)
- When a trench's cave-in mark begins and he is walking, `enter("cave", left)` with `left` the mark's time left (1.35 s, 1.15 s in Ward II): he raises the spade like a sword and brings it down pointing at the trench as it falls in. No damage, no mark or length changes; back to the walk after.
- Drawn now on the dig's timetable (`cave` is in `BLOWS`); its own drawings in step 4: `order0`, `order1`, `order_hit`.

### The Bone-Burner: "The Thighbone"
- **He pulls a giant burning thighbone out of his pyre and brings it down before him like a club.** Close work, when the Lead Rat is within 6 m.
- Tell: stooped, the femur dragged out of the fire; raised over his barred face in two steps, the bone growing (1.5, 2.0, 2.4 times life) and its fire with it, the last held shaking.
- Strike: the bone on the street before him at full reach on the drawing the circle bites, splinters and coals thrown; overshoot, two returns.
- Marks: a circle r 2.6 centred 3.0 m before him.
- Damage 1.0; followers in it killed. **Warning 1.4 s** (floor 1.35).
- Recovery: 1.3 s open, the broken bone on his shoulder, smoking, his hands shaken.
- Drawings to cut in step 4 (until then drawn on the hurl's): `club0`, `club1`, `club2`, `club_hit`, `club_past`, `club_back`, `club_rest0`, `club_rest1`.

### The Bone-Burner: "Bowl the Skull"
- **He bowls a burning skull from his pyre down the street; it bounces three times and burns where it lands.**
- Tell: a skull plucked from the fire and held up burning; swung back low like a bowler's, held shaking.
- Strike: bowled on the drawing it leaves his hand (at 0.55 of the warning); the skull (token `skull`, twice life) rolls and bounces to each circle as it bites; down on one knee after it, two returns.
- Marks: three circles r 1.6 in a line toward the Lead Rat at 3.5, 6.5 and 9.5 m, landing 0.25 s apart, the first as the warning ends.
- Damage 1.0 in each; followers in them killed. **Warning 1.4 s** (floor 1.35).
- Recovery: 1.2 s open, on one knee watching it go.
- Drawings to cut in step 4 (until then drawn on the hurl's): `skull0`, `skull1`, `skull2`, `bowl`, `bowl_past`, `bowl_back`; token `skull`.

## Behaviour spec for the Astra lane

Pose keys are what `drawing()` is asked; the drawings are cut or pre-wired (see the art table).

1. `fumigator.gd`
   - Done in this lane, as a key read only: `pose_action()` shows `prime` as `prime` (its own drawings, no longer the pot's throw), and the 2.25 s `recover` after the cloud as `vapour_rest` (the 1.5 s one after a pot stays `bow`). If either length changes, keep the cloud's over 2.0 s or give it its own action name.
   - Fly the pot: today it appears at the spot when `mark_pot` ends. Throw it from his right glove at 0.6 of the mark (0.69 s; the drawing `throw`) and land it on the spot as the mark ends, at 1.8 times life (`Marks.toss` or `fly_flask` as the Doctor's bottle; token `pot`). Two pots leave together.
   - The same for the Ward's pots: from his glove at 0.6 s, landing at 0.95 s (`WARD_MARK_TIME`), all together.
   - New attack "The Jet": `enter("jet", 1.65)`; a `Light.LANE` 9 × 1.6 m from 1 m before him toward the Lead Rat; at its end hit 1.0 in the lane, kill followers in it, `Vfx` `herb` along it (his green), `Impact.land` 0.3; then `enter("jet_rest", 1.4, true)`. One turn in three when the Lead Rat is 5-10 m off, in place of a single pot. Playground move `jet`.
   - New attack "The Censer": `enter("censer", 1.65)`; a ring mark (inner 2.2, outer 4.6) round him; at its end hit 1.0 in the ring, kill followers in it, `stomp` round it; `enter("censer_rest", 1.3, true)`. When the Lead Rat is within 4.5 m at a walk turn and none in the last 6 s. Playground move `censer`.
   - `jet`, `censer`, `jet_rest`, `censer_rest` are in the meshes' `BLOWS` and drawn by `drawing()`; their blow lands as the action ends.
2. `gravedigger_captain.gd`
   - Done in this lane, as a key read only: during a Ward, `pose_action()` returns `ward_dig` while a Ward trench is being marked (`pending_dig` with `ward`), and `pose_phase()` its share of the mark, so every Ward trench opens on his blow.
   - New attack "Tamp It Down": `enter("tamp", 1.35)`; a circle r 2.8 centred 2.6 m before him; at its end hit 1.0 in it, kill followers in it, `Vfx` `stomp` 2.2 and `topple`, `Impact.land` 0.4; `enter("tamp_rest", 1.3, true)`. When the Lead Rat is within 4 m at a walk turn, not more than once in 6 s. Playground move `tamp`.
   - New attack "The Spadeful": `enter("spadeful", 1.4)`; three circles r 1.8 in a fan 6-8 m before him toward the Lead Rat; the token `clod` (2.0) leaves his blade at 0.45 of the mark and lands on each circle as the mark ends; hit 1.0 in each, kill followers, `topple` at each; `enter("spadeful_rest", 1.3, true)`. One turn in three. Playground move `spadeful`.
   - The cave-in's order: when `_begin_cave_in_warn` starts and his action is `walk`, `enter("cave", warn)` with the warning's length; back to `walk` after. Nothing else changes.
   - Make the Barrage's splinters rise oversized (token `splinter` 1.6 times what it is).
3. `bone_burner.gd`
   - Done in this lane, as a key read only: during a Ward, `pose_action()` returns `ward_hurl` from 0.9 s before each volley to 0.5 s after it, and `pose_phase()` its share of those 1.4 s (the bone leaves at 0.643), so every volley is thrown on his drawing.
   - Make the bone fly oversized: token `splinter` 0.075 to his own `bone` token (to cut in step 4) at 1.8 times life, burning (his own fire, black and enemy ink with a bone heart, as the Torchbearer's `torch_brand`).
   - **His fire is red in the world.** The shared `flame` effect (`vfx_recipes.gd _flame`, `C.FLAME`/`AMBER`) along each flight, at each landing and on his pyre, and the FirePatch ring (`weapon_component.gd`, `_tongues`), print red and amber. Red is the player's and the plague's. His fire wants his own inks (black, enemy ink, a bone heart), or none. `vfx.gd` and `effects.gd` are a performance lane's; the change is theirs to make or to ask for.
   - New attack "The Thighbone": `enter("club", 1.4)`; a circle r 2.6 centred 3.0 m before him; at its end hit 1.0 in it, kill followers, `stomp` 2.0 and his fire's effect, `Impact.land` 0.4; `enter("club_rest", 1.3, true)`. When the Lead Rat is within 6 m at `draw_bone`'s turn, one in three. Playground move `club`.
   - New attack "Bowl the Skull": `enter("skull", 1.4)`; three circles r 1.6 at 3.5, 6.5, 9.5 m toward the Lead Rat; the token `skull` (2.0) leaves his hand at 0.55 of the mark and bounces to each circle as it bites (the first as the mark ends, then 0.25 s apart); hit 1.0 in each, kill followers, a small fire at each; `enter("skull_rest", 1.2, true)`. Playground move `skull`.
4. `barrage.gd`: nothing needed. The Captain's Barrage keeps `mark_dig`/`recover`, the Bone-Burner's `hurl_bone`/`recover`; `drawing()` tells them from the dig and the hurl by their length (over 1.8 s and over 1.5 s). If the Barrages' timing changes (the Captain's first circle at 1.2 s; the Bone-Burner's volleys landing at 1.35 s and 2.5 s), change `drawing()` with them.
5. `figure.gd` (shared): a bite in the Captain's or the Bone-Burner's `recover` shows no flinch today. If wanted, add `"recover"` to the flinch list for these two kinds only.
6. Checks: the headless playground of every forced move, and a check that no telegraph above got shorter.

## Art table

To be filled in with the redraw (below).
