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
   - Done in this lane, as a key read only: during a Ward, `pose_action()` returns `ward_dig` while a Ward trench is being marked (`pending_dig` with `ward`), and `pose_phase()` its share of the mark, so every Ward trench opens on his blow; then `ward_dug` for 0.5 s after it opens (the newest trench is a Ward one, `open`, `state_t` under 0.5), heaving on the spade.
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

Every drawing is cut by the meshes' own `cut()` (no `work_clothes.gd` any more for the Captain and the Bone-Burner). Triangles from the previewer (`tris.py`); the game's `cut_<kind>` lines are in the checks below.

### The Fumigator (`fumigator_meshes.gd`, 31 drawings, most 5418 triangles; was 23, most 10142)

| Drawing | What it is | Drawn on |
|---|---|---|
| `walk0`-`walk3` | his walk; the heel lands (a squash) on `walk0`, `walk2` | walk, walk_in |
| `stand`, `lift`, `lift1` | standing; the pot held up smoking | entrance, taunt, the cloud's boil |
| `swing`, `swing1` | the pot swung back, then further and bigger (`pot` 1.0, twist -52) | `flask` (the pot), Ward, `censer` until cut |
| `heave` | the pot up over him at 1.12 times, held shaking | `flask`, Ward, `censer` |
| `throw`, `after`, `follow` | the pot leaving his glove; past; up off it | `flask` at 0.6 of the mark; Ward at 0.59-1.0 s |
| `prime0`-`prime3` | the glove on the valve; the tank swelling 1.32, 1.75, 2.2 times, the cap hissing, the last held shaking | `prime`, `rage`, `jet` until cut |
| `burst`, `burst1` | arms flung wide, the cap blown off on a standing jet, the gas round him in three banks | `vapour`'s first four drawings; `jet_rest`'s |
| `bow0`-`bow2` | the cost, bowed | `bow`, `vapour_rest`, `censer_rest`, `jet_rest` |
| `ward0`, `ward1` | in his own smoke (three banks, coarser: 5085 triangles, was 10142) | Ward |
| `spent0`, `spent1`, `flinch`, `fall0`-`fall3` | as before; exhaustion and death land with a squash | exhausted, bitten, death |

### The Gravedigger Captain (`gravedigger_captain_meshes.gd`, 29 drawings, most 3087 triangles; own body, was 16 on `work_clothes.gd`)

| Drawing | What it is | Drawn on |
|---|---|---|
| `walk0`-`walk3` | a march, the spade carried upright like a staff of office (blade down, as his portrait), planted ahead and swung past | walk, walk_in |
| `stand`, `present`, `salute0`, `salute1` | halts, stamps the spade in beside him, salutes the street | entrance |
| `order0`, `order1` | the spade levelled at the swarm like a sword | taunt; `cave` until cut |
| `raise0`, `raise1`, `raise2` | the spade taken low in both fists; up to his right shoulder, his back turned into it; right up over his head, the blade 1.6 times and high above him, on his toes, held shaking | `mark_dig`, `ward_dig`, rage; `tamp`, `spadeful`, `cave` until cut |
| `drive`, `drive_past` | over and down into the street at his reach, the blade buried, earth thrown up; deeper | the drawing the trench opens; `recover`'s first; the Barrage's first circle |
| `lever`, `lever1` | the earth heaved up on the blade, 1.0 and 1.3 heaps | `recover`; the Barrage's line (one heave per circle); `ward_dug` |
| `back`, `lean0`, `lean1` | out of it; winded on the planted spade | `recover`, `tamp_rest`, `spadeful_rest` |
| `ward0`, `ward1` | the spade planted, the fist thrown out at where to dig | Ward |
| `spent0`, `spent1` | on a knee, a hand on the spade where it lies | exhausted |
| `flinch` | struck back, the helmet jumped | bitten |
| `fall0`, `fall1`, `fall2`, `fallen` | struck back, the spade flung; to his knees; on his face, the helmet off | death |

### The Bone-Burner (`bone_burner_meshes.gd`, 27 drawings, most 2667 triangles; own body, was 18 on `work_clothes.gd`)

| Drawing | What it is | Drawn on |
|---|---|---|
| `walk0`-`walk3` | a heavy shuffle bowed under his hump, the bone burning at his side | walk, walk_in, return_pyre |
| `stand`, `raise0`, `raise1` | the bone held up blazing over his grate, the other hand clawed at the swarm | entrance, taunt |
| `rake` | down into the pyre at his right foot, the bone plucked | `draw_bone`'s first drawings; entrance |
| `lift` | up out of it, the fire caught (1.15 times) | `draw_bone`; Ward's first; `skull` until cut |
| `cock`, `cock1` | wound back high over his right shoulder, back turned into it, bone 1.4 then 1.55, fire 1.4 then 1.6, the free hand marking; the last held shaking | `draw_bone`, `ward_hurl`, rage; `club`, `skull` until cut |
| `hurl` | the arm whipped out at the mark, the hand empty, sparks flying on | `hurl_bone`'s first drawing; `ward_hurl` at 0.643; the Barrage's first |
| `follow`, `back` | past it, over to his left; back up | `hurl_bone`, `recover`'s first |
| `stoop0`, `stoop1` | bent over, hands hung, heaving | `recover`, `club_rest`, `skull_rest` |
| `sky0`, `sky1` | both arms flung up as the fire comes down; a jolt as the ring lands (1.35 s) and as its heart does | the Barrage (`hurl_bone` over 1.5 s) |
| `ward0`, `ward1` | tall over his pyres, the bone up burning | Ward |
| `spent0`, `spent1`, `flinch`, `fall0`, `kneel`, `collapse`, `fallen` | on his knees, the bone smouldering before him; struck back; down; on his face, the hump flat | exhausted, bitten, death |

His fire (`flame()`): black tongues with the enemy's ink up their middles and a bone heart; never red.

Cut in step 4 (below): `jet*`, `censer*` (Fumigator); `tamp*`, `load*`, `heave_*`, `order_hit` and the `clod` token (Captain); `club*`, `skull*`, `bowl*` and the `skull` and `bone` tokens (Bone-Burner). The "until cut" entries in the tables above are history.

## Handover (steps 1, 2, 3 and 5; step 4, cutting the new attacks' poses, is next)

### Commits on `gods-pits` (from gods `228bf3a0`)
- `af261e00` Playground: the Plague Pits' ground and its three bosses' moves (`--area=pits`; moves `pot`, `pots`, `fumigate`; `dig`; `hurl`).
- `1e7e426b` Pits notes: the pass sheet, the new attacks and Astra's spec.
- `3c362109` Fumigator redrawn (`fumigator_meshes.gd`; `fumigator.gd` `pose_action` key read).
- `3c67d233` Gravedigger Captain redrawn as his own man (`gravedigger_captain_meshes.gd`; `gravedigger_captain.gd` `pose_action`/`pose_phase` key read).
- `e37d18e7` Bone-Burner redrawn as his own (`bone_burner_meshes.gd`; `bone_burner.gd` `pose_action`/`pose_phase` key read).
- the last: this handover, the art table, and the "Pits blows on their drawings" check (`tests/boss_review.gd`).

### What changed, boss by boss
- **Fumigator.** Every blow timed from its own start (`BLOWS`). The pot: `swing` (first drawing, a jolt), `swing1` bigger (a jolt), `heave` up over him at 1.12 times, held shaking, `throw` on the drawing at 0.6 of the mark, `after`, `follow`. Fumigate: `prime` now his own (glove on the valve, the tank swelling 1.32, 1.75, 2.2 times in steps that land with a jolt, the cap hissing, the last held shaking); `burst` on the cloud's first drawing (arms flung wide, the cap blown off on a standing jet of enemy ink, the gas round him); the cloud's 2.25 s cost drawn as `vapour_rest`, rising back to his walk. His Ward's pots thrown before they land (0.95 s). The walk's heel lands; exhaustion and death land with a squash. His Ward's smoke cut coarser: most triangles 5418 (was 10142).
- **Gravedigger Captain.** His own posed body (no `work_clothes.gd`): greatcoat, baldric, two rows of bone buttons, bone fringe, the tall ribbed helmet with its curled brim, black beard streaked with bone, the great hooked bone moustache; the spade carried upright like a staff of office, blade down, as in his portrait, its T-grip his badge (the enemy's ink there and on the blade's edge). The dig: taken low, up to his shoulder, right up over his head with the blade 1.6 times, each step a jolt, held shaking; driven into the street at his reach on the drawing the trench opens; `drive_past`, the earth levered up twice, out, winded on the planted spade. The Barrage: driven in as its first circle bites (1.2 s), a heave of earth as each of the others does. Ward trenches dug on their own drawings (`ward_dig`, then `ward_dug`). Entrance salute, taunt with the spade levelled, rage, exhaustion, death (the helmet off) with landings.
- **Bone-Burner.** His own posed body (no `work_clothes.gd`): the great humped hood bent over like a kiln's dome, seamed and lit along its crown, the barred grate for a face with a glow of enemy ink behind it, three bones racked on his shoulders, a scorched apron, long arms, bare bone hands; his fire black with enemy ink up its tongues and a bone heart. The throw: `rake` (first drawing, a jolt), `lift`, `cock`, `cock1` (bone 1.55 times, fire 1.6), each a jolt, the last held shaking; `hurl` on `hurl_bone`'s first drawing (the bones leave as it begins), sparks flying on; `follow`, `back`; the cost bent over heaving. The Barrage: hurled up, then both arms flung up as the fire comes down, a jolt as the ring lands (1.35 s) and as its heart does (2.5 s). Ward volleys thrown on their own drawings (`ward_hurl`). Entrance (plucks a burning bone from the grate and holds it up), taunt, rage, exhaustion (the bone smouldering before him), death with landings.

### Telegraphs, before and after
No warning changed; no damage, reach or mark changed. The redraw only reads the actions the bosses already have.

| Boss | Attack | Before | After |
|---|---|---|---|
| Fumigator | Pot | 1.15 s | 1.15 s |
| Fumigator | Fumigate (`prime`) | 1.65 s | 1.65 s |
| Fumigator | Ward pots | 0.95 s | 0.95 s |
| Captain | Dig | 1.05 s (0.89 s in a Ward) | the same |
| Captain | Cave-in | 1.35 s (1.15 s in Ward II) | the same |
| Captain | Barrage | 1.2 s, then 0.24 s apart | the same |
| Bone-Burner | Hurl | 0.78 s draw (0.85 s from his entrance), 1.25 s from the throw | the same |
| Bone-Burner | Barrage | 1.35 s, middle 2.5 s | the same |
| Bone-Burner | Ward volleys | 1.25 s each | the same |

### Checks (all on the hidden desktop, one at a time)

| Check | Result line |
|---|---|
| quick suite | `PASS run_checks 77,32s`, `CHECKS_QUICK checks=138 failures=0` |
| `--endless-check --seed=43` | `PASS endless 40,12s`, `ENDLESS_FLOW checks=357 failed=0` |
| `--endless-check --seed=43 --boss-review` | `PASS endless 12,67s`, `PITS blows ["throw", "prime3", "burst", "drive", "drive", "drive", "hurl", "hurl", "swing", "raise0", "rake"]`, `BOSS_REVIEW checks=152 failed=0` |
| `--endless-check --area=pits --pits-hunt-check --seed=43` | `PASS endless 12,02s`, `ENDLESS_PITS_HUNT checks=30 failed=0` |
| playground `fumigator`, pits, 20 rats, `walk=2,pot,fumigate,pots,ward=2,bite,exhausted,death` | `PASS endless 199,32s`, `PLAYGROUND PASS reason=limit age=70.02 clock=0.00 rats=20 crowd=0 finds=0` |
| playground `gravedigger_captain`, pits, 20 rats, `walk=2,dig,barrage,dig,ward=3,bite,exhausted,death` | `PASS endless 60,40s`, `PLAYGROUND PASS reason=limit age=70.02 clock=0.00 rats=20 crowd=0 finds=0` |
| playground `bone_burner`, pits, 20 rats, `walk=2,hurl,barrage,hurl,ward=3,bite,exhausted,death` | `PASS endless 53,47s`, `PLAYGROUND PASS reason=limit age=70.02 clock=0.00 rats=20 crowd=0 finds=0` |
| playground `fumigator:journeyman`, pits, `walk=2,pot,fumigate,pots,ward=2,bite,death` | `PASS endless 42,68s`, `PLAYGROUND PASS reason=limit age=60.02 clock=0.00 rats=20 crowd=0 finds=0` |
| playground `gravedigger_captain:journeyman`, pits, `walk=2,dig,barrage,dig,ward=2,bite,death` | `PASS endless 52,12s`, `PLAYGROUND PASS reason=limit age=60.02 clock=0.00 rats=20 crowd=0 finds=0` |
| playground `bone_burner:journeyman`, pits, `walk=2,hurl,barrage,hurl,ward=2,bite,death` | `PASS endless 42,57s`, `PLAYGROUND PASS reason=limit age=60.02 clock=0.00 rats=20 crowd=0 finds=0` |
| `--endless-probe --seed=43 --journeymen-film` | `PASS endless 19,75s`, `JOURNEYMEN_FILM ok=true`; `cut_fumigator:drawings=31,ms=382.5,worst_ms=13.7,most_tris=5418`, `cut_gravedigger_captain:drawings=29,ms=220.6,worst_ms=8.0,most_tris=3087`, `cut_bone_burner:drawings=27,ms=170.3,worst_ms=7.2,most_tris=2667` |

The new boss review check, "Pits blows on their drawings", asks `drawing()` for the drawing on the page as each blow lands: the pot thrown at 0.6 of its mark, the tank at its fullest as the cloud is let out and the burst on the cloud's first drawing, the spade in as the trench opens (and on the Barrage's first circle, and in a Ward), the bone hurled on `hurl_bone`'s first drawing and at 0.9 s of a Ward volley; and on the first drawing of the pot, the dig and the draw, a wind-up.

### Films (framed `--playground-frame=20`, 1280x720, 30 fps, seed 43, 20 rats, god mode, `--area=pits`, no intro)
Sheets beside them in `builds/pv/<kind>_<before|after>_NN_<move>.jpg`; the frames are deleted.
- `builds/anim/pass/fumigator_before.mp4`, `fumigator_after.mp4`: walk=4 frame 86, pot 206, fumigate 333, pots 625, ward=3 752, walk=3 1010, bite 1100, death 1116.
- `builds/anim/pass/gravedigger_captain_before.mp4`, `gravedigger_captain_after.mp4`: walk=4 86, dig 206, barrage 322, dig 469, ward=3 585, walk=3 843, bite 933, death 949.
- `builds/anim/pass/bone_burner_before.mp4`, `bone_burner_after.mp4`: walk=4 86, hurl 206, barrage 302, hurl 452, hurl 548, ward=3 644, walk=3 902, bite 992, death 1008.

### What is left
- **Astra** (the spec above): fly the Fumigator's pot from his glove at 0.6 of the mark (and his Ward's at 0.6 s), oversized; his own `bone` token for the Bone-Burner; the Captain's Barrage splinters oversized; the six new attacks and the cave-in's order; the playground moves for them. **His fire prints red in the world** (the shared `flame` effect along each flight, on each landing and on his pyre, and the FirePatch rings): seen again in the after film's Barrage. That is a performance lane's file or Astra's to ask for.
- **Opus, step 4**: the new attacks' own drawings (`jet*`, `censer*`, `tamp*`, `load*`, `heave_*`, `order_hit`, `club*`, `skull*`, `bowl*`) and the tokens `clod`, `skull`, `bone`; until then they are drawn on the timetables named in the art table.
- Optional (`figure.gd`, shared): a flinch in the Captain's and the Bone-Burner's `recover`.

### The owner's eye
- The Captain reads best: the spade up over his helmet and down into the street at the trench is the Executioner's kind of blow, and the Barrage now heaves a spadeful of earth for every circle. From behind, as his aimed strokes often show him, the helmet and the baldric still say who he is.
- The Bone-Burner's wind-up reads at once (the burning bone high over his hump), but from behind he is a black dome; his grate shows only when he faces the page. The world's red fire round him spoils his ink more than anything drawn.
- The Fumigator's pot now goes on a drawing, but it still appears on the street with no flight until Astra flies it; for those 0.46 s it is in neither place. His tank's swelling is behind him and reads mostly as his crouch and the jolts; the burst reads well.
- God mode's crowd bites them all through the films, so much of each sheet flashes white; the drawings show between.

## Step 4: the new attacks' own drawings (15 December 2026)

The six attacks Astra built, and the cave-in's order, now play their own drawings. No move falls back to the pot's, the dig's or the hurl's. The tokens `clod`, `skull` and `bone` are cut, so nothing they fly falls back to the shared splinter or the Torchbearer's brand. Timing was set by eye in the playground. No warning, mark, damage, reach or recovery length changed, and no behaviour file was touched.

The owner's two eye fixes are drawn:
- **The Fumigator's tank** now rises out beside him as it swells (over his shoulder when his glove is on the valve), instead of swelling behind his back.
- **The Bone-Burner's grate.** His aimed strokes are now cut for each quarter (`AIMED`), the hood turned over his shoulder to the page that sees him. From the side his grate now shows under the hood's lip through the whole throw. From straight behind it only peeks out past the hump over his left shoulder: a neck turns no further.

### Commits on `gods-pits4` (from gods `443094fb`)

- `35fda7f9` Fumigator: The Jet and The Censer cut, the tank swelling beside him. Both attacks live in one file, so they share one commit. It also teaches the skill's previewer four `Vector2` methods.
- `23227c56` Gravedigger Captain: Tamp It Down cut.
- `b0906d3e` Gravedigger Captain: The Spadeful cut, with its clod.
- `66406af9` Gravedigger Captain: the cave-in's order drawn on its own.
- `e756e203` Bone-Burner: his grate turned to the page on his aimed strokes.
- `04c739ab` Bone-Burner: The Thighbone cut.
- `b3b10763` Bone-Burner: Bowl the Skull cut, with its skull.
- `c1a0de93` Bone-Burner: his own burning bone in flight.
- `07e9e15b` Boss review: the Pits' new blows on their own drawings, none on its first.
  - `pits_tells` now requires `jet_hit`, `censer_hit`, `tamp_hit`, `heave_hit`, `club_hit` and `bowl` outright; there are no fallbacks left.
  - `pits_blows` adds two things. The order brought down as the trench falls (`order_hit`). And the first drawing of each new attack and of the order is a wind-up: `jet0`, `censer0`, `tamp0`, `load0`, `order0`, `club0`, `skull0`.
- `3a789797` Pits: each wind-up step's jolt on its own first drawing.
  - A blow's drawing is asked at its middle, (n + 0.5) / 12 (`figure.gd`). So a step starting at x seconds first shows on drawing ceil(12x - 0.5), not floor(12x).
  - Five jolts were landing on the drawing before their step: the dig's `raise1`, Tamp It Down's `tamp1`, The Jet's `jet3`, The Censer's big swing and The Thighbone's `club1`. They now land on the step itself.
- (this commit) These notes.

### The timetables as drawn (drawings at 12 a second)

- **"The Jet"** (`jet`, 1.65 s).
  - Wind-up: `jet0` 3 (the hose off his shoulder), `jet1` 5, `jet2` 6, `jet3` 4 held shaking. The hose is levelled like a lance while the tank swells beside him; each step lands with a jolt.
  - Strike: `jet_hit` 2, squashed as the lane bites.
  - `jet_rest` (1.4 s): `jet_hit` squashed, `jet_past` 2 (the hose bucks up), `jet_back` 1 (a last gout), then `jet_rest0/1` every 2 with a jolt (wrestling the whipping hose). `stand` for the last 0.17 s.
- **"The Censer"** (`censer`, 1.65 s).
  - Wind-up: `censer0` 3 (the pot let down on its chain). Then `censer1/1b` at his hip in pairs for 8, and `censer2/2b` over his hood for the last 0.75 s (7, held shaking), the chain longer and the pot bigger.
  - Strike: `censer_hit` 2, squashed as the ring bites.
  - `censer_rest` (1.3 s): `censer_hit` squashed, `censer_past` 2, `censer_back` 1, then `censer_rest0/1` every 2, hand over hand with a jolt each haul. `stand` at the last.
- **"Tamp It Down"** (`tamp`, 1.35 s).
  - Wind-up: `tamp0` 7, `tamp1` 4, `tamp2` 4 held shaking. Swung back low, aloft, then over his helmet, the blade 1.4, 1.9 and 2.4 times.
  - Strike: `tamp_hit` 1-2, squashed as the circle bites.
  - `tamp_rest` (1.3 s): `tamp_hit` squashed, `tamp_past` 2, `tamp_back` 2 (jolt), then `tamp_rest0/1` every 3, leaning on the spade wiping his moustache. `stand` at the last.
- **"The Spadeful"** (`spadeful`, 1.4 s).
  - Wind-up: `load0` 3 (driven in), `load1` 2 (levered up loaded), `load2` 2 (over his shoulder, held shaking). Each lands with a jolt.
  - Strike: `heave_hit` 1, at 0.63 s. The earth leaves the blade there (`HEAVE_AT` 0.45).
  - After: `heave_past` 2, then `heave_back` to the end.
  - `spadeful_rest` (1.3 s): `heave_back` 3, `back` 3 (jolt), then `lean0/1`.
- **The cave-in's order** (`cave`, the trench's warning, 1.35 s or 1.15 s in Ward II).
  - `order0` 3 (jolt), then `order1`/`order0` by threes, `order1` shaking for the last 0.5 s.
  - `order_hit` on the last 1-2 drawings, squashed as the trench falls.
- **"The Thighbone"** (`club`, 1.4 s).
  - Wind-up: `club0` 7, `club1` 4, `club2` 4 held shaking, each with a jolt. The femur grows 1.5, 2.0 and 2.4 times, its fire 0.8, 1.2 and 1.4.
  - Strike: `club_hit` 2, squashed as the circle bites.
  - `club_rest` (1.3 s): `club_hit` squashed, `club_past` 2, `club_back` 3 (jolt), then `club_rest0/1` every 3. `back` at the last.
- **"Bowl the Skull"** (`skull`, 1.4 s).
  - Wind-up: `skull0` 3, `skull1` 3, `skull2` 3 held shaking, each with a jolt.
  - Strike: `bowl` 2, squashed on drawing 9 (0.75-0.83 s). The skull leaves his hand at 0.77 s (`BOWL_AT` 0.55).
  - After: `bowl_past` to the end.
  - `skull_rest` (1.2 s): `bowl_past`, with `bowl_back` (a fist shaken up, with a jolt) at drawings 3-4 and 6-7, as the skull bounces 0.25 s and 0.5 s after its first landing. `back` at the last.
- The Bone-Burner's hurl keeps its timetable. Its `lift`, `cock`, `cock1`, `hurl` and `follow` are now cut for each quarter.

### What each pose reads as at contact (in the films, at full size)

- **`jet_hit`.** Thrown back on his heels, both fists on the nozzle. A billowing green column runs the length of the lane, black flecks in it. The slack tank hangs at his hip.
  - The wind-up reads as a lance levelled, the tank swelling out beside him at each jolt.
  - After it, the hose bucks up with a last gout, then he wrestles it.
- **`censer_hit`.** The pot slammed down at full reach on the ring, the smoke bursting out round it.
  - Before it, the pot reads swung at his hip, then whirled over his hood with smoke trailing, bigger each turn.
  - After it, he reels the chain in hand over hand.
- **`tamp_hit`.** Squatting, the blade slapped flat on the street before him with a black splash star of earth and the helmet jumped.
  - The blade swells overhead before it.
  - After it, he leans on the spade wiping his moustache.
- **`heave_hit`.** The blade forward and empty, the heap gone over the swarm as big black clods.
  - Before it, the heap is levered up and over his shoulder as a black cartload with a pale bone in it.
  - After it, he shades his eyes.
- **`order_hit`.** The spade, levelled at the trench like a sword through `order0/1`, is brought down pointing at it as it falls in.
- **`club_hit`.** Bent double over the bone, its far end broken on the street 3 m ahead in a black star of splinters and enemy-ink coals, his black fire thrown up off it.
  - Before it, the femur goes up beside his hood, the grate turned to the page and the free hand marking the circle, the bone and its fire bigger at each jolt.
  - After it, the far half lies broken and burning; the stump goes onto his shoulder, smoking, out beside his hood.
- **`bowl`.** The arm thrown out low along the line, the hand open, sparks flying on.
  - Before it, the burning skull is held up beside his grate: pale bone, glaring enemy-ink sockets, black fire at the crown. Then it is swung back low behind him.
  - After it, he is down on one knee, a fist shaken up at the bounces.
- **The aimed hurl (the owner's fix).** On `cock`/`cock1` from the side, the grate's bars now show under the hood's lip beside the raised burning bone.
- **The tokens in flight.**
  - `skull` tumbles. Face on, it is the pale skull with lit sockets; edge on, it is mostly his black fire.
  - `bone` is a pale femur, its knuckle alight.
  - `clod` flies as a big black lump lit along its top. Tumbling, it reads somewhat boxy.

### Films and sheets

All 1280×720 at 30 fps with `-FixedFps`, seed 43, `--area=pits`, `--playground-frame=20`, 8 biting rats. The `.txt` beside each film holds its `PLAYGROUND` lines.
- **`builds/anim/pass/fumigator_new.mp4`.** `jet,walk=1,censer,walk=1,jet,censer`. The moves start at frames 87, 226, 256, 392, 467 and 606.
- **`builds/anim/pass/gravedigger_captain_new.mp4`.** `tamp,walk=1,spadeful,walk=1,dig,walk=3,tamp`. The moves start at frames 122, 242, 349, 470, 500, 616 and 709; the ordered cave-in falls at about 667.
  - This film was made before `3a789797`, so `tamp1`'s jolt is missing from it.
- **`builds/anim/pass/bone_burner_new.mp4`.** `club,walk=1,skull,walk=1,hurl,club,skull`. The moves start at frames 101, 197, 227, 321, 351, 447 and 543.
- **Sheets.** In `builds/pv/<kind>_new_NN_<move>.jpg`, 40 drawings one in 2 frames from each move's start.
- **Full-size crops.** Also in `builds/pv/`:
  - `fumigator_new_jet_full.png` (frames 92-186)
  - `fumigator_new_censer_full.png` (258-340)
  - `gravedigger_captain_new_tamp_full.png` (130-190)
  - `gravedigger_captain_new_spadeful_full.png` (352-400)
  - `gravedigger_captain_new_cave_full.png` (640-690)
  - `bone_burner_new_club_full.png` (104-186)
  - `bone_burner_new_skull_full.png` (229-300)
  - `bone_burner_new_hurl_full.png` (352-384)
- The frames are deleted.

### Review (woodcut-art `review.md`)

- **Before the film.** Every new drawing was previewed at four quarters and beside the accepted drawings at 40 px/m.
  - That found the Thighbone's raised femur hidden behind the hood from the front. It is now swung up beside the hood one-handed.
  - It found the rest's stump hidden behind the hood. It is now carried out beside it.
  - It found the plucked skull hidden behind him in one side view. It is now held before him.
- **Ink shares.** Measured on the preview at 38 px/m, over everything that is not paper (the rim included), against the accepted drawings:

  | Drawings | Black | Bone | Red | Grey and colour |
  |---|---|---|---|---|
  | Fumigator, accepted (`walk0`, `prime3`, `throw`, `burst`) | 38-59 % | 29-42 % | 0 % | 1-34 % |
  | Fumigator, new (`jet*`, `censer*`) | 36-60 % | 28-45 % | 0 % | 2-36 % |
  | Captain, accepted (`walk0`, `raise2`, `drive`, `lever1`) | 58-62 % | 36-40 % | 0 % | 1-3 % |
  | Captain, new (`tamp*`, `load*`, `heave_*`, `order_hit`) | 58-66 % | 33-41 % | 0 % | 0-6 % |
  | Bone-Burner, accepted (`walk0`, `cock`, `hurl`, `raise0`) | 65-69 % | 30-33 % | 0 % | 0-3 % |
  | Bone-Burner, new (`club*`, `skull*`, `bowl*`) | 62-70 % | 29-37 % | 0 % | 0-3 % |

  - The Fumigator's high colour shares are his green gas: `jet_hit` 27 %, `censer_past` 36 %, as his accepted `burst` 34 %.
  - His black share sits under the table's 60 %, as his accepted drawings' does (56-59 % without gas). The new drawings match them rather than the table.
  - No new drawing carries red. His fire stays black with enemy-ink cores and a bone heart.
- **Wind-up to hit**, from the held step to the strike's drawing:
  - The Jet turns least: 8-10 degrees more arch and 12 of twist, from the braced lance to thrown back on his heels. Its strike is the recoil and the column, not a swing of the body.
  - The Censer: 26-36 degrees of bend and 14 of twist, from upright under the whirling pot to bent over the slammed one.
  - Tamp It Down: 26-54 of bend, from arched back to squatting over.
  - The Spadeful: 64 of twist, from wound back to swung through.
  - The Thighbone: 50-72 of bend, from arched back to bent double.
  - Bowl the Skull: 60 of twist, from swung back to bowled through.
  - Each wind-up reads without its mark.
- **Beside the loved figures.** The new drawings print in the same hand as the accepted ones and as the black swarm round them in the films: one black page, pale cuts that taper, the enemy ink only in sockets, coals and fire cores.
- **Reject list.** Nothing on it applies.

### Triangles

Counted from the preview cut, against a budget of 6000 per drawing. Each count covers every drawing, the quarters of the aimed strokes included:
- **The Fumigator:** 68 drawings (37 new), at most 5635 (`censer_rest0`). The new ones are 4109-5635.
- **The Gravedigger Captain:** 65 drawings (36 new), at most 3165 (`load1`). The new ones are 2950-3165.
- **The Bone-Burner:** 92 drawings (50 new, and his 5 hurl strokes now cut 4 times each), at most 3508 (`club_past`). The new ones are 2226-3508.
- **Tokens:**
  - `clod` 150
  - `skull` 626
  - `bone` 390

Cut times, from `--endless-probe --seed=43 --journeymen-film` (PASS, 21,71 s):
- `cut_fumigator:drawings=68,ms=828.0,worst_ms=17.4,most_tris=5635`
- `cut_gravedigger_captain:drawings=65,ms=504.4,worst_ms=8.8,most_tris=3165`
- `cut_bone_burner:drawings=92,ms=601.6,worst_ms=8.5,most_tris=3508`

Before step 4 they were 31, 29 and 27 drawings, 382.5, 220.6 and 170.3 ms, and worst 13.7, 8.0 and 7.2 ms.
- Every worst single cut is under the 20 ms the review allows for the frame a drawing starts on. The drawings are warmed on the worker threads when he is set up (figure.gd `Foundry.warm`).
- The Fumigator's 17.4 ms is the nearest. His gas banks are his heaviest cuts, so any further drawing of his should be cut lighter.
- The Bone-Burner has the most drawings because his strokes are cut for each quarter, but each of them is light.

### Checks

All headless through `tests/run_tests.ps1`, on `3a789797`, one at a time:

| Check | Result line |
|---|---|
| quick suite | `PASS run_checks 1,34s`, `CHECKS_QUICK checks=138 failures=0` |
| `--endless-check --seed=43` | `PASS endless 32,06s`, `ENDLESS_FLOW checks=357 failed=0` |
| `--endless-check --seed=43 --boss-review` | `PASS endless 19,16s`, `PITS blows ["throw", "prime3", "burst", "drive", "drive", "drive", "hurl", "hurl", "order_hit", "swing", "raise0", "rake", "jet0", "censer0", "tamp0", "load0", "order0", "club0", "skull0"]`, `BOSS_REVIEW checks=214 failed=0` |
| `--endless-check --area=pits --pits-hunt-check --seed=43` | `PASS endless 12,97s`, `ENDLESS_PITS_HUNT checks=30 failed=0` |
| playground `fumigator`, pits, 20 rats, `walk=2,jet,censer,pot,fumigate,pots,jet,censer,ward=2,bite,exhausted,death` | `PASS endless 13,17s`, `PLAYGROUND PASS reason=limit age=100.02 clock=0.00 rats=20 crowd=0 finds=0` |
| playground `gravedigger_captain`, pits, 20 rats, `walk=2,tamp,spadeful,dig,walk=3,barrage,tamp,spadeful,ward=3,bite,exhausted,death` | `PASS endless 13,42s`, `PLAYGROUND PASS reason=limit age=100.02 clock=0.00 rats=20 crowd=0 finds=0` |
| playground `bone_burner`, pits, 20 rats, `walk=2,club,skull,hurl,barrage,club,skull,ward=3,bite,exhausted,death` | `PASS endless 25,15s`, `PLAYGROUND PASS reason=limit age=100.02 clock=0.00 rats=20 crowd=0 finds=0` |
| playground `fumigator:journeyman`, pits, 20 rats, `walk=2,pot,fumigate,pots,ward=2,bite,death` | `PASS endless 39,42s`, `PLAYGROUND PASS reason=limit age=60.02 clock=0.00 rats=20 crowd=0 finds=0` |
| playground `gravedigger_captain:journeyman`, pits, 20 rats, `walk=2,dig,barrage,dig,ward=2,bite,death` | `PASS endless 90,79s`, `PLAYGROUND PASS reason=limit age=60.02 clock=0.00 rats=20 crowd=0 finds=0` |
| playground `bone_burner:journeyman`, pits, 20 rats, `walk=2,hurl,barrage,hurl,ward=2,bite,death` | `PASS endless 37,53s`, `PLAYGROUND PASS reason=limit age=60.02 clock=0.00 rats=20 crowd=0 finds=0` |
| `--endless-probe --seed=43 --journeymen-film` | `PASS endless 21,71s`, `JOURNEYMEN_FILM ok=true`, the cut lines above |

The Journeymen cannot be given the new moves. The playground refuses them, as it did in step 3. So their runs use the moves they know.

### Left for Astra or the owner

- **For the owner.**
  - From straight behind, the Bone-Burner's grate only peeks out past his hump over his left shoulder.
    - From the side it reads through the whole throw.
    - Turned further, the head would sit backwards on his body. That view comes only when he strikes straight up the screen, away from the page.
  - The skull turns over once in its flight, as `bone_burner.gd` `fly` turns it. Edge on, it shows mostly its black fire.
  - The clods tumble boxy at their largest.
  - Both read in motion. If the owner wants them steadier, the spins are Astra's to change.
- **For Astra (behaviour, not changed here).**
  - The ground effects round the new strikes are Astra's and a performance lane's, as step 3 noted. This covers the Bone-Burner's FirePatch burns on the street after the hurl and the Thighbone, which print white and teal in these films, and the burst rings round the Censer.
  - The skull is released from the hand of the drawing on the page as it leaves (`bone_burner.gd` `fly`, `POSES[pose_key].right`): `bowl`'s `(-0.3, 0.7, 2.1)`, low before him. If that drawing changes, the release point moves with it.
- **Disk.** C: is at 9.0 GB free, under the brief's 10 GB. The fall came from other lanes' build output while this lane ran. This lane's films' frames are all deleted; its films, sheets and crops in `builds/` come to about 150 MB.
