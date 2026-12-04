# The Elites, the Watch's iron and five emblems

Branch `playtest4-art-elites`, from `playtest4-street` (merged up to 14936e9). Behaviour, timings
and hit shapes are STREET's and are untouched.

## The eight

Each is cut as one block per drawing with the Exterminators' knife (`bosses/knife.gd`,
`ink_titan_flat.gdshader`, byte for byte those of the bosses' branch), black inside a bone rim, with the
enemy's ink on the edge that strikes and one badge. They stand leaned back 0.46, so the page sees a face,
and are lifted over the rats and over a house that stands between. Every change is one of 12 a second.

| Elite | What it is from far away | Warning | Blow | After |
|---|---|---|---|---|
| Butcher | a barrel with a pig's head and a door for a cleaver | gather, coil behind him, spring | charge0-2, through (0.34 s) | past, hauls the blade out |
| Leper | a black bundle on a crutch, one bound white face | winds into a knot, tense | release: every rag flung out like a star; cloud0-2 | sags back onto the crutch |
| Sexton | a coffin on two legs, a skull bowed under it, a spade | up on his toes, plant, digs twice | raise: spade, coffin and a thighbone go up | beckons |
| Midwife | a bell of skirts under winged black coif | curls over the handbell, beckons, all neck and arm | ring: bell down to her knee | calls, lowers |
| Miller | an ox under a black sack stamped with a millstone's cross | down between his knees with it, lift, over his head | slam: the sack and he after it; flour in black curls | gets off it |
| Knight | horns, a shield as a door, a sword as tall as he | braces, sword over the horns | strike, past, plant; the shield opens into three for the wall | lifts it |
| Houndmaster | wolf's ears on a long man hung backwards on two black hounds | hauls them up on the leads, horn at his lips | loose: arms and leads thrown after them | points; coils and walks with empty leads until the recovery is over, blows them back |
| Torchbearer | a bent penitent bristling with sticks, fire held over them | fire down behind him, bent double | sweep along the stones, run0-1 while he moves (0.8 s), stokes | sags, the fire low |

Every one also has idle (2), walk (4), flinch, fall (4) and `dead`, which is the last fall turned over as a
print: pale, cut in black, so that black rats read on it while they feed. The Houndmaster has a second walk
without hounds.

`elites/play.gd` is the timetable (phase, seconds, drawings). The blow's drawing is shown the frame the
phase changes, between two drawings if need be; it may not be walked out of for 0.42 s.

What tells the player a wound: a drawing of flinch between blows, the rim red for two drawings, and from 45
(75) of 100 Infection the rim is red for one (two) drawings in six. Reduced motion holds it red from 75 and
drops the flinch and the shake.

## From far off

The Exterminators' far print (f94bc43), same files taken unchanged: `knife.gd`, `ink_titan.gdshaderinc`, five
`ink_exterminator*.gdshader` and the stencil line in `vfx_area` and `church/light`. Past 22 m a figure is
printed over the finished page with a cream rim of 3.4 px; marks lie under it. Past 44 m one big area turns
green: cleaver, the Leper's rags and bell, coffin lid, coif and bell, sack, shield, the Houndmaster's coat
front, mantle and horn, the fire. Near, each has a little more green than before.

## The Watch

`elites/street_meshes.gd`. Worn over the Crowd's own guard (its baked shield is left out; it belongs to the
plate): `plate0` intact (hat, pots, breast, shield with one chevron), `plate1` split from 25 Infection on
(hat knocked, one pot gone, the shield's corner bitten, bone cracks), five shards thrown at the half and left
seven seconds, and then the role `unplated`: the same man in his shirt with only his halberd. Residents in
uniform wear the same plate and shed the same shards; their own model keeps its shield.

Also there: the Torchbearer's fires (lit one mark after the other as he passes) and the Leper's breath,
black rolls inside his mark.

`stick`, the ratters' cudgel, is a prop in `crowd_figures.gd`. Nobody in this branch carries it.

## Emblems

`picker/src/street.py`, exported through `export.py` (five lines added to `picker_cuts.gd`, nothing else
changed): long_leap (Long Stride), empty_street (Clear Street), wet_heel (Red Heels), milk_teeth (Milk
Teeth), second_bowl (Second Helping). `emblems.png`.

## Merge hooks

- **FEEL**: in `crowd.gd`, give "ratters" `p.prop = "stick"` instead of `"hunter"`.
- **FEEL / RAIDS / INK** `crowd.gd`: `elite_art` is made where `bodies` is; four one-line turns on
  `p.band.kind == "elite"` (held, `_cheer`, `_fall`, `_draw_person`); the Knight's pavises are gone; a plated
  person places `plate0/1` at `xf`; `_wounded` changes the role to `unplated`.
- `elites.gd`: the Miller's grain sack prop is gone (he carries his own). `elite_roster.gd`: `t.tall`, and
  the figure is cut while its wearer is still out of the picture. `rites.gd` `_draw_trophy`: the sign hangs
  from a staff behind the shoulder, clear of the outline. `street_armour.gd`: `shatter` instead of a falling
  pavise. `probe.gd`: three lines for `--elite-gallery`.
- `KINDS[...][1..2]` (borrowed role and prop) are still set on the person, for the check and for a headless
  run, but no longer drawn.
- **Bosses' art**: `knife.gd` and `ink_titan_flat.gdshader` are the same files; take either.
- No "shout" strokes over an Elite: the pose and the mark say it.

## Looking at it

`./tests/run_tests.ps1 -Check endless -Rendered -TimeoutSeconds 600 -LockWaitSeconds 600 -Arguments
@('--mode=endless','--endless-probe','--god','--seed=43','--start-at=70','--elite-gallery=sheets,beside,armour,films')`
(`--gallery-kinds=`, `--gallery-view=` metres). Then `python sheets.py <run folder> <out> [tag]`. `preview.py
<kind> <poses|all> <px per m> <yaw> <out.png>` cuts without the engine.

`strikes.py <folder of film pictures> <out.jpg>` makes the six-drawing strip of all eight.

## The sheets

- `before-after.jpg`: STREET's picture of the borrowed figures above, the same warnings and blows below.
- `strikes.jpg`: warning, warning, the blow, after it and the death of each, from the films at 1920x1080.
- `film_*.jpg`: the whole bout, 12 pictures a second, 26 m, in the crowded street, 1920x1080. `wide.jpg`:
  full pictures at 3440x1440.
- `poses_*.jpg`: every pose, near and middle and far. `beside.jpg`: all eight beside the Plague Doctor at
  34 and 70 m (3440x1440). `beside_near.jpg` at 13 m. The
  Houndmaster's green coat front came after the 1080p films and is in `beside.jpg` and `wide.jpg` only.
- `armour.jpg`: bare, intact, cracked, shed, and the ratter with his stick, at 13, 34 and 70 m. `emblems.png`.

## Numbers

173 drawings, mean 2462 triangles, 34 MB of vertex data in all. Most triangles in one: Butcher 2302, Leper
2351, Sexton 2388, Midwife 2461, Knight 2548, Torchbearer 2900, Houndmaster 3416, Miller 3699. All 173 cut and
committed in 1130 ms (6.5 ms each); in play a kind is cut on a worker while its wearer is still out of the
picture, and only kinds that come are cut. One Elite is three surfaces with their rims, printed again past 22 m; the far print was not timed. The plates, shards, fires and breath are thirteen small meshes in
the archers' multimesh pools. Black 57 to 67 %, colour 0.9 to 6 % (Torchbearer 6 %, while the fire is out).

`--endless-check --seed=43`: 38 checks, 0 failed. Late-street frame rate was not measured here: STREET's target of 90 at 1080p is open here.

## The rounds

1. Cut offline (`preview.py`): silhouettes, blacks and the Miller's face, flour and apron.
2. In the engine beside the Plague Doctor: rims too thin at 70 m, RIM_SHARE.
3. Larger hounds on black leads; the torch held over the head; the plate refitted to the rig.
4. In the crowd at 26 m: Elites drowned under their own rats (lift 1.5); trophies of earlier ones piled up;
   hat brims grinned and were bowlers, now one broken arc and smaller.
5. Black lumps at 70 m, black on black in the swarm, marks washed over the figures.
6. The user's word on the other enemies, applied: the Exterminators' print (below). Filmed again, both sizes.

## Weak spots

- Printed over the page they are over the rats too, and they cover the part of their own mark they stand in
  (the middle of the Miller's circle, the start of the Butcher's path).
- Torchbearer keeps the least from far off when his fire is behind him: rim, sticks and a small flame.
- Near and at 34 m the Watch's hats are still the blackest thing in the street (rim 0.085 now).
- The trophy on its staff is large against the Knight and Houndmaster and stays over them while they fall.
- The dead print is covered in rats nearly at once; it is seen for a moment, and at the end.
- The Houndmaster's blow is two arms and leads; the hounds that run from it are the Crowd's own.
- The cracked plate differs from the whole one by its bone cuts, which is plain at 13 m, readable at 34 and
  not at 70. The plateless man is plain everywhere.
- Emblems were judged at 100 x 100 on their own sheet, not yet in the picker of a real run.