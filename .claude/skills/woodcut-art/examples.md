# Two figures taken apart

## The Hellmouth (loved)

`maw_meshes.gd`, `hellmouth.gd`; sheet `playtest1/hellmouth_stages.jpg`.

- **Idea with a verb**: the beast's face of a painted doom, lying on its back, **swallowing the street**. It needs no heading because it faces the sky, and the camera looks down: the whole picture is face. Camera problem solved by the pose, not by a billboard.
- **Hierarchy**: 67 % black, a face with a mane like flames; a gullet of red wedges (the only large red, 10 %); one row of bone teeth, the biggest shape of all; 5 % eyes, two red gems.
- **Uneven by hand**: 12 upper teeth `[angle, length, width]` written out, two of them fangs 1.35 and 1.42 against 0.50-0.97 for the rest, tips hooked, the jaw longer below than above, the lip `1.0 + 0.05 sin(a*5) + 0.03 sin(a*9)`. No two wrinkles share a length (`rng.randf_range(0.30, 0.52)`), alternate ones skipped at the snout.
- **Light**: 34 slivers radiating out of the lips, which is why the face reads as round though it is flat black; a bone gum line with every seventh stretch missing; crow's feet only outside the eyes. `_cut` tapers at both ends.
- **Rim**: bone 0.085 on the flesh, ink 0.055 on the teeth, none on the trim. Mane hair breaks the outline so no even line survives.
- **Pose**: four jaw drawings, shut to open 2.35, snapped, with a heave of the chin. Nothing tweens.

Copy: write out the irregular list; hang the light on the form's own turning edge; choose a pose that suits a 62 degree camera.

## The Executioner (Astra, rejected)

The old `bosses/cuts.gd` (gone since playtest 4); sheet `playtest3/bosses_sheet.jpg`. What replaced it: `bosses/executioner_meshes.gd`, sheets in `playtest4/art-bosses/`.

What is wrong, concretely:

1. **Built flat.** Seven `Sprite3D`s on the camera's plane at `OVER_ROOFS`, turned like a paper doll. It has no back, meets no ground, casts no shadow, is not inked by the page, and floats over houses. Its edges are smooth vector beside townsfolk cut in pixels and hatch.
2. **Colour as clothes.** Teal blade, hood lining, sleeve, glove, belt, apron: 26 % of the figure in eight separate patches. The eye jumps between them; none means danger. Loved: one or two red spots.
3. **No mass.** Black is 33 %, a quarter is grey; the body is a pile of patches with bone between, so no silhouette survives the swarm.
4. **Sticker outline.** `stroke-width 1.75` in bone of one width round every part, then inner gouges; parts overlap and show double outlines at each joint.
5. **Glass cuts.** Each panel has a straight highlight wedge and a `gouges()` bank of 4-7 even, parallel strokes from a loop. They follow no form.
6. **Cartoon head.** A hood seen from the side with a jaw, a nose and drawn-in eye pieces; smiling by accident.
7. **Stands, then pivots.** The pose differs only by joint rotation; the axe's head hides the man; wind-up and stuck look alike at 55 m.

Redraw (elite or boss scale about 3 men):

1. Sentence: "a headsman bowed under his own axe; when he strikes he throws the whole of his back after it".
2. Silhouette: a mountain of back higher than the hood; the hood a small black triangle sunk in front; arms as thick as the neck down to one big pair of hands; behind him the axe, a plain crescent two men wide with three notches. From the top: shoulders, a bald patch of hood, the axe's shaft as the line of action.
3. Meshes: `executioner_meshes.gd` from `Block`: body a `tube` of 7 rings in INK, hump, apron in LINEN with black soaked bars (`_sheet` with `soak`), hood as `_hood`/`_face` with a torn hole and no face but two bone slits, hands as `box` and `tube` fingers, axe blade as two `quad` fans with a chipped edge.
4. Cuts: five long wedges down the back along the spine, three on the arm, stitches on the hood seam, nothing on the rest. `EnemyInk.KEY` on the cutting edge of the axe (a strip 0.14 m) and one badge on the belt. Old blood RED on the apron's hem, once.
5. Poses: `walk` x4 dragging the axe (the score in the dirt stays); `gather` (hood to the chest, axe behind his heels); `raise` held, back arched 35 degrees; `hit` (axe past the ground, heels off it, back rounded 60 degrees); `stuck` x2 hauling on the haft; `thrown`, `empty hands` for the great cast; `fall` x3, the axe last.
6. Rim bone 0.10, axe ink 0.06. Lean 0.42. Pool 4 slots, shadow on.

The same method redraws the others: Rat-catcher (a man lost under a sack of tails, cage for a head), Piper (one long bent line from toe to pipe, feather longer than he is), Doctor (a cone of cloak and one beak, opening like a mouth), Archangel (seven great wedges of feather each side, not two hundred; bone, never white; its face a hole), Living Tide (a black wave whose foam is rats: few large lips, big shapes first), Maw King (black share at 60 % or more, cuts following the hide, not highlight streaks), Rat Altar (a skull at three-quarters in a heap of offerings, no front-on heraldry, flames red with a bone heart).
