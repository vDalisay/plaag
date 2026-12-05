# The Houndmaster recut as the Church's hound

Playtest words: the dog elite "looks really weird like a guy within a dog costume ... rather it be
either some sort of holy cerberus ... more affiliated to the holy church".

## Which figure it was

The **Houndmaster elite** (`scripts/modes/endless/elites/houndmaster_meshes.gd`): a standing man
under a wolf's scalp with pricked ears and a wolf-hide mantle, two dogs on leads. Front-on he
read as a man in a dog suit (`films/before_1080_sheet_Houndmaster_near0.jpg`). The kennel dogs
it looses are town prey dogs (`prey._put("dog")`), not part of this drawing.

## What it is now

One great black hound with three heads on one deep chest, on four legs. No man.

| Part | What it says |
|---|---|
| Body | deep brisket, tucked loin, hump at the withers; one black mass, bone cut along shoulder blade, two ribs, haunch and spine; hackles over the rump rise with `hackles` |
| Ruff | black rags where the three necks leave the chest, so they are one beast |
| Eldest head (middle) | the largest (1.18); a tonsure shaved on the crown; a broken halo of seven uneven bone strokes behind it (gone once it falls) |
| Left head | a linen halter bound twice round the muzzle and up the cheek, a grey buckle |
| Right head | blindfolded in linen, knot ends flying; its left ear torn; no eyes cut |
| Collars | a band of the Church's ink (enemy TRIM) round every neck with bone spikes; prayer strips of linen tied to the left and eldest collars, each held by a black wax seal (the right one has none) |
| Caparison | one linen cloth over the back, ends torn, hem torn into strips of different lengths, the long ones soaked black; on it a cross pattée in TRIM, a little off true |
| Red | only in the open mouths and the dead tongue |

Enemy ink keeps to the collars on the three necks that strike, and one badge, the cross.

## Poses (names unchanged, timing unchanged)

| Pose | Drawing |
|---|---|
| idle0/1 | stands four-square, the heads at three heights, looking out three ways |
| walk0-3 | heavy walk, feet in diagonal pairs, the heads nodding out of step |
| gather | back on its haunches, all three heads down, ears laid, hackles up |
| hold0/1 (warning) | rears; the eldest bays at the sky, the right head bays out, the left snarls low; the pack is called |
| loose (the blow) | lunges at the mark, the eldest's jaws wide |
| point | the left head bites, the eldest's jaws shut |
| coil0 / coil1 | the right head snaps / all three pant |
| bare0-3 (pack loosed) | lopes, gathered and stretched (bare1/3 off the ground) |
| blow0 | the eldest howls before it calls again |
| flinch | shies, the heads thrown back crying out |
| fall0-3 | rears in pain, the forelegs give, it goes over on its side; fall3 (dead) lies on its side, tongue out, and is bled pale by the stage as before |

The heads snap one after another across loose, point and coil0.

## Kept

- Gameplay, collision, attack timing, telegraphs: untouched. Only `houndmaster_meshes.gd`
  changed; `elites.gd`, `play.gd`, `stage.gd`, `foundry.gd` are not edited.
- `Play.SIZE` 1.12 and `Play.FAR` 1.4 kept. FAR 1.4 shows a hound walking away nearly side-on,
  which reads well for a quadruped; no change needed.
- Drawn over its footprint: the hound is cut 1.15 times its own numbers (`GROW`), the size of a
  horse, so that it is not smaller on the page than the man it replaces. Its collision circle is
  the same as before; only the drawing is larger, as the man's two dogs on leads were.
- Its rim is 0.07 (`RIM`, was 0.085): three heads, three necks and four legs each carry a bone
  rim, and the thinner line keeps the mass black from far off.
- The name "The Houndmaster" and all strings.
- The Anointed glory still finds the eldest head through the `body` meta.
- The kennel dogs stay the town's prey dog. They are shared with every stray in the town
  (`prey_figures`), so making them holy hounds would need a second dog in the prey pool and an
  edit to `elites.gd`; not cheap, not done.

## Costs

| | most triangles in one drawing | mean |
|---|---|---|
| before (the man and two dogs) | 3416 | 2650 |
| after | 3256 | 3139 |
| after, Anointed (with the glory) | 3606 | 3305 |

24 drawings cut in about 270 ms, 6.0 MB of vertices (gallery count). The mean rose by a fifth:
the beast has more parts than the man. Where it goes in the heaviest drawing (hold0, 3256):
the three heads with necks, collars, prayers, halter, blindfold and halo 1880; legs 510 and
paws 160; the caparison 190; the cuts in the coat 190; the tail 150.

## Weak spots

- **From far off (55 and 70 m) it is paler than the man was.** The halo, the caparison seen
  from above and the rims of many parts add up to a light figure with black in it, where the man
  was one black shape. It still reads as a beast with three heads by its spread, but it is not
  the bold mass the loved figures are at that size. A cure, if wanted: drop the halo and the
  cloth from the far print, or fewer, larger rags in the ruff.
- **Front-on (walking at the camera) the body hides behind the heads.** The page sees three
  heads, the halo and two forelegs; the cloth on its back is a pale cap above the eldest. It is
  plainly a three-headed hound, but the side view is the strong one.
- **Flinch and fall0 seen front-on** spread the side heads out to either hand; for that sixth
  of a second it is nearer a cross than a beast.
- **The loosed hounds are the town's stray dog.** Not holy, not drawn here (see Kept).
- The cerberus is longer than its collision circle: rats biting it bite near the chest, while
  the rump and tail reach a metre and a half behind. Visual only.
- The loose (lunge) pose throws the eldest's head about 3.7 m ahead of its centre in the drawing;
  the strike's reach in play is unchanged.

## Art still wanted

None needed for this change. If the kennel dogs are to become holy hounds, they want a small
dog of the same make (linen collar, a seal, no halo), about 1.1 m long, in the prey dog's poses
(walk, run, bite, fall), and a second dog kind in the prey pool so the town's strays stay as
they are.

## Films

`films/before_*` and `films/after_*` at 1920x1080 and 3440x1440: the gallery sheets (every pose
front-on, near/middle/far), the beside shots (hold, strike, walk at 13/34/55/70 m beside the
Lead Rat in the street), the whole page at the warning and the blow, and a contact sheet of the
film (warning, lunge, death) in a live street with the swarm. Made with
`--endless-probe --elite-gallery=sheets,beside,films --gallery-kinds=Houndmaster --seed=43`.
