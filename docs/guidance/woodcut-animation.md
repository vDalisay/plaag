---
type: howto
title: Woodcut animation guidance
description: How the HUD, picker, plates, Chain, crowds and effects get their hand-cut look and motion, and how to make a new one.
---

# Woodcut animation guidance

How a shape is cut (proportions, inks, rims, recipes, review) is the woodcut-art skill: read it before drawing or altering anything. Only Opus draws. This guide is how things move and what already exists.

Read this before adding or changing anything animated in the HUD, the Endless picker, a full-screen plate or Endless street effects. The owner approved this direction on 2026-12-02. Recreate it; don't invent a second style.

## The look

- **Three blocks:** ink `Woodcut.INK`, bone `Woodcut.BONE`, rubric red `Woodcut.RED`. Endless adds one grey (`FOURTH_INK` in the Round). Red is the second printed block: danger, loss, blood, the top of a Chain. Nothing else.
- **Every shape is cut:** a bold black silhouette, a pale bone rim so it reads on any ground, a few bone nicks inside for fur, eyes and edges. Straight knife cuts and slight bows; never a perfect circle, ruled box or even stroke.
- **Poses, not tweens.** Everything steps at 12 fps: quantise time with `floorf(t * 12.0) / 12.0` and move between poses. Ease by uneven pose spacing. Two or three "boil" drawings keep a still thing alive.
- **No** glows, blur, gradients, drop shadows, rounded cards, boxes, particles that fade by alpha, or more than a word or two.
- `UiKit.reduce_motion()` swaps movement for a short fade; shake goes through `UiKit.shake_scale()`.

## Making a stamp

1. Draw it as SVG path data in a small box (20-60 units). Layers are `[path, colour, rim]`: the silhouette first with a rim of 1.5-2.6, then bone cuts, then red.
2. Put it in `Woodcut.STAMPS` (`scripts/ui/woodcut.gd`) or, for picker and plate art, as a motif in the generator beside the picker's work notes (`src/rats.py`, `src/things.py`, then `python -B export.py`; the generated file is never edited by hand).
3. Draw with `Woodcut.draw(ci, name, at, scale, tint)`, numbers with `Woodcut.number()`. One texture is rasterised per scale by `Image.load_svg_from_string` and cached, so **never animate the scale continuously**: step it through three or four sizes, or print once at the largest size and let the draw rect scale (the Chain does this; the first version rasterised a new texture per size and cost 1.2 s in one frame).
4. Rasterise anything large on `WorkerThreadPool`, and hold the animation at its "empty" beat until the image arrives.
5. Keep `PAD` units round the box, or rims clip.

## Recipes in the game

| Thing | Where | How it moves |
|---|---|---|
| Contextual marks | `scripts/ui/hud_marks.gd` | A value shows when it changes, pops (`1 + amount * v * v`), holds 2-3 s, goes in 0.45 s. Ribs under the Lead Rat only when hurt (not in Endless). |
| Picker, in | `scripts/modes/endless/picker*.gd` | Street slows 0.14 s, the heap of rats surges with overshoot by 0.26 s, leaves land staggered by 0.51 s, a Rare leaf gets a second red strike. |
| Picker, pick | same | Struck (one frame inverted), bite holes grow over it (`shaders/ui/picker_print.gdshader`), rats climb it, scraps run to the Lead Rat; 0.26 s to the effect, 0.78 s in all. Others sink or drop. Reroll rips the leaf along a noisy line. |
| Emblem | `picker_emblems.gd` | A list of motifs `[name, x, y, scale, rotation, flipped]` in a 100-unit window. One distinctive motif per Perk. |
| Awakening plate | `scripts/modes/endless/awakening.gd` | Black block drops (0.17 s), emblem struck (0.30) with a jolt and one oversized frame, title, red rays struck (0.62) at 0.78 of their length; the beat opens them in five steps to the block's edge and no further with a second jolt, a beat (1.75), held, then the block tears across the middle (3.42) and is gone at 3.78 s. Any key skips. |
| Boss announced | `scripts/modes/endless/announce/` | Full page, about 3.2 s, over the stopped street, enemy ink and white on black. Each boss has its own entrance, its own held drawings (cut live by a thread, 12 a second, as triangles) and its own tear: pieces of the last drawing pulled apart along `pieces()` by `away()`. Black masses against big cut light, no rims. Any button after 0.35 s tears it where it stands. Off in Settings, or ticked away on the page, only the card below is shown. Reduced motion: one print for 2.4 s, then a cut. |
| Exterminator arrives | `scripts/modes/endless/plates.gd` | Block slides in from the edge through offsets 1, .45, -.07, .03, 0; head .25 s, rays .42, name .5; out in .42; 3.6 s in all. |
| Landmark falls | same | Slides in at 1, .4, -.06, 0; the stamped building cracks at .55 s; out in .34; 2.6 s in all. |
| Chain tier | same | One skull per pose in a row above the number (`chain_marks.gd`, `height`), rays from tier four, 1.5 s. |
| Lead Rat dies | `death_plate.gd`, `death_crown.gd`, `death_cuts.gd` (docs/work/menus/death/src/death.py) | Decision 13. The Maw King's collapse first (1.25 s) if worn. At 12 a second from the blow: at 0 the one hard frame, black with the Lead Rat torn open large in the middle and five great flat red spatters thrown out under him, a 0.36 s hitstop and a shake; 1-3 the street again under the blood, the torn body flung up and turning, the crown (a 3D strip cut afresh each drawing, on a worker) knocked off and thrown at us, the street draining to a print; at 4 he comes down on his back with a jolt and kicks (5, 7, 9, 12); at 8 the crown lands left of him with the jolt, chips and floor of bone and the stone is knocked out, arcs and hops; from 10 the scurry, a loose pack of three kin of runners (legs joined, paws on the ground, cut not outlined) ahead of the black band at 11 % of the width a drawing, two huge rats past the glass (12, 15) and one great maw with teeth and a red mouth across the screen from 17; the pack runs over him and he is shown picked open with two feeding on him (about 16); three rear up over the stone and fight for it for four drawings, and one takes it away in its teeth; the street is covered at 25 and the Results open under the black, which fills with opening red eyes; the tail runs off them by 39 (3.3 s) and they count. A key in the first second does nothing; any key after 1 s skips to the Results. Reduced motion: holds only, no hitstop, shake or scurry; the blow held 6 drawings, then the picked body with the crown by it, and the Results cut in at about 1.2 s. The Results lie beside the aftermath: the skeleton in the dirt, the crown, two rats feeding at 12 a second; each number lands with a jolt and a red spatter, a best is clawed in red with the one word. |
| Telling | `scripts/ui/menus/story.gd`, `story_cuts.gd` (docs/work/menus/telling/src/telling.py) | Decision 16. One camera on the stone: it holds `STONE_AT` at one size and every drawing is laid out from it, so the world moves and the stone does not. Each beat is a list of drawings at 12 a second, poses and stepped moves cut in the generator, never tweens; it stands on its last drawing 0.45 s (longer with a line) and cuts hard to the next, no fades. Where a beat has words, the picture keeps the foot of the page dark under them; nothing is cleared. Star (3.8 s): the land comes up under the burning stone, the fire boils in three drawings. Forge (3.8 s): the anvil and crown come up to the stone in the tongs, the crown, tongs and stone growing to 1.8 with them (the cut out steps back to 1.0), sparks, a hammer blow in six drawings, the tongs open and go. Kneel (3.7 s): the far kings bow at 1.2 s, the light boils. Daughter (3.7 s): fire boils, ash falls. Rope and crows (3.8, 4.3 s): he sways about the bough (the bough swings round the still stone), a crow lands, reaches into the eye four times and tears out a red thread. Mud (3.8 s): the ground comes up at a fall's pace while the stone and crown grow to 1.6, a splash in three drawings, the empty crown arcs off and rocks still, tipped beside the stone. Bite (4.6 s): the rat scents, lowers its head, opens and bites, the eye goes red, the tail lashes. Reduced motion: each beat held on its telling drawing for its length, hard cuts. |
| Title's Rat King | `scripts/ui/menus/title_page.gd`, `lean_cuts.gd` (telling.py) | Decision 17. The lean rat cut as a woodcut figure, crowned, its eye red. Head turned to the menu word in focus (four drawings), breath in and out 11 drawings each, a glance up every 132 drawings for 20, hiss on Play; the tail is its own drawing under him, flicking 1-2-3-2-1 every 70 drawings and lashing at 12 a second while he hisses or the rats scatter. Reduced motion: still but for the hiss. |
| Gorging mouth | `scripts/modes/endless/gorge_mouth.gd` (extends `scripts/vfx/gorge_vignette.gd`) | Ten cut gums with their teeth from corners, middle and edges, four rats that chew behind them, ropes of blood that gather, stretch, tear and fall over 16 poses; a bite snaps all inwards through 1, .62, .2, -.12, 0; out in .45 s. CanvasLayer 0, under the HUD. |
| Health mark | `scripts/ui/hud_health.gd`, `health_jaw.gd`, `health_parts.gd` | Endless, upper left. An icon: a puppet on 12 fps poses. Idle: breath every 40 drawings, a blink. Bite: 5 drawings. Struck: ink and red exchanged for one drawing, jolt of five along the blow, the jaw flies open, gashes, a tooth and two drops fly 0.75 s. Heals by thirds of a point. Last point: ink and red stay exchanged, the jaw hangs. Reduced motion: held. |
| Blight tail | `scripts/modes/endless/meter.gd`, `meter_cuts.gd` | Endless, along the top. Grows ring by ring toward the level's number; a slow wave runs to its tip at 12 fps. A level: red for two drawings, shed back in four, grows again; the number pops. Reduced motion: still, red held a quarter second. |
| Wound | `scripts/ui/wound_rim.gd` | `HudMarks.struck(from_dir)`: cuts in from the page's edge nearest the blow, five drawings, gone in 0.42 s; from nowhere, a nick in every edge. |
| Biting and being hit | `scripts/game/lead_rat.gd` | Tear pose twice a second, sides alternating, a lunge per bite. A hit freezes the street 0.10 s, flashes 0.20 s, cuts red at the screen edge, flinches 1, .8, .45, .15. |
| Gnaw swipe | `scripts/vfx/vfx_areas.gd` (`swipe`, `bitten`) | Four hooked claw cuts, thin and tapering, staggered and gone in 0.26-0.34 s, alternating sides; red only in the middle of two of them, late. Then toothed bite marks (0.30 s). |
| Chain | `chain_marks.gd` | Digits printed once per fill; size, red and gates of five grow by tier; a tier punches in four steps; a break tips and drops off the page in eight poses. |
| Lead Rat's crown | `chain_marks.gd` | Steps in once 60 followers could hide it. |
| Crowds | `crowd_figures.gd`, `shaders/ink/ink_crowd.gdshader` | Each role's walk, run, attack and death poses are baked from its rig into two textures; one MultiMesh per role; `INSTANCE_CUSTOM` carries the pose. Bodies are a ring that forgets the oldest. |
| Abominations | `street_figures.gd`, `titan.gd`, `shaders/ink/ink_titan*` | Batched figures with a separate bone-rim shell; five growth stages; houses buckle into rubble timbers. |
| Street effects | `scripts/vfx/vfx_recipes.gd` | A recipe per event, pooled, following the VFX contract. |
| Area marks, telegraphs | `scripts/vfx/vfx_areas.gd`, `shaders/vfx_area.gdshader` | Flat quads with cut shapes from polar distance fields: bone rim, black, red. Crater .5-.8 s, toll .75, wave .42-.75, rupture .5-.6, a cloud renews every 1.3 s. Open gouged rays and torn rims, widths in metres, under an ink budget (`areas.add()` joins, thins or drops). A telegraph is red hatching that grows with time inside a hand-cut rim. |
| Bodies and blood | `scripts/modes/endless/bodies.gd`, `stains.gd`, `scripts/vfx/body_field.gd` | Bodies print flat and pale and write a height field the swarm shader climbs. They lie 22-38 s, sink over 2.6 s (0.5 s once gnawed), and the blood stays. Blood splash: 0.34 s in five drawings, six teardrop tongues, longest along the pull, each letting a drop go. |
| Water | `shaders/ink/ink_water.gdshader` | Torn black middle, bone ripple cuts, a sky band at the bank, ripples round whatever wades. |
| Shrouds | `shroud_meshes.gd`, `street_figures.gd` | Sewn sheets stuffed with rats. Dance: 4 poses over a 12-drawing measure; ringers: 2 poses; burst into rats 0.62 s. |
| Great rats | `rat_meshes.gd` | A spine of 13 joints bent by five angles and four feet per pose: gallop 4, lunge 3, sit, climb. Two cuts of each. |
| Colony rats | `colony_cut.gd`, `shaders/ink/colony_cut*` | The Adult and the Pup cut on the same spine as the title page's rats, every drawing baked into a pose texture: stand, trot 4, gallop 4, meal 2, tug 2 (the lesser gnaws' alone; the sim never sends them), 12 a second by the sim's stride. Bone rim round hide and legs only; a fresh hit turns the cuts red. No two cut alike: a seed in the coat's blue share picks the family of gouges (six for Adults, three for Pups), the gouges left out or cut short, a paler hide, a bone splash, a scar, torn ears, a bitten tail, shaggy or sleek; what a rat lacks closes to nothing in the vertex shader. Headless keeps the old GLB. |
| Lesser gnaws | `scripts/modes/endless/gnaws.gd` | Decision 11. The stunned boss keeps the big one: the Surge's own Adults rung round him while the ward holds him 4 s, then the shrug. The lesser meals get Colony rats drawn on the body in the swarm's cut, run in from 1.3 m and back out 1.4 m. An Elite or a Journeyman: 16 in two rings, in 0.16 s, held 0.9 s at the tug (braced back, then the wrench with a 0.35 rad twist, two drawings each on the rat's own beat; the outer ring heads down at the meal), out 0.22 s, a 0.16 shake and two spills of gore. A cat, dog, pig or townsperson: 6, in 0.10, held 0.5, out 0.16, a 0.05 jolt (one in 0.35 s for the whole street) and a bite's blood. A lying body is rung along its flanks, the rats facing its spine. An Elite's leaning cut would hide them, so his are drawn 2 m nearer the eye. At most 72 drawn, 3 lesser and 4 least piles at once; fewer rats near, fewer drawn. Reduced motion: the piles, no shakes. |
| Blight motes | `blight_motes.gd`, `cut_marks.gd`, `shaders/ink/cut_mark*` | A ring gnawed off the meter's tail, tipped raw face up. Thrown out of the body in two drawings, rocks for two drawings every 13, flies face first to the Lead Rat; one a rat takes flies to its mouth in three drawings. One MultiMesh, the drawing in the instance colour. |
| Rat deaths | `rat_burst.gd`, `cut_marks.gd` | Five drawings, 0.42 s: a black blot of six tongues struck oversize with red in it, torn into splinters of three sizes with bone end-grain, two red drops and a tooth; nothing left. One instance a death, 40 at once. |
| Giants | `giants.gd` | Gallop by distance (a cycle is 1.5 times the size), off the ground for half of it, a thud and dust on each landing. Lunge 0.5 s: crouch, jaws, snap. A body in the jaws 1.25 s, shaken, then thrown. Up the wall and over the roofs. |
| Small rats | `little()` in `rat_meshes.gd` | What reads at forty pixels: one black body, a rim on the body alone, one ear, one eye, three cuts, a black tail. Laid like shingles: 1.1-1.3 m apart per metre of scale, pitched 0.42-0.46 so each nose lies over the next rump. Place `"rat"` and the pool hands out the gallop, each rat a drawing apart. |
| Rat King | same | Eight coats, each on its own beat; the ones in front strain, the ones behind are dragged with their claws in. They bite in a shuffled order, six drawings each. The knot is one banded trefoil under a black pad, and moves to whoever pulls hardest. Its drawings are cut on worker threads and inked one a frame. Brought 14 m towards the page (`lift`), so nothing hides it, and the houses in front duck. |
| Trees | `scripts/town/tree_meshes.gd` | A black ragged mass, clumps of leaves cut over it from dark to pale by the side the sun is on; the wind moves the leaf surface only (wind kind 5). |
| Prey | `prey.gd`, `prey_figures.gd` | Birds 4 wing poses, pig 3, dog 4. Leaning 0.38 rad back to the page and enlarged 1.2-1.45 so they read from above. |
| Plague Ship | `ship_meshes.gd`, `plague_ship.gd` | Hull from `_section(z)` rings; oars are tails, 62% drive and 38% recovery, the phase running down the hull like a centipede; the wave cycles 3 drawings; anchor 0.36 s out, 1.0 held, 0.4 hauled. |
| Siege Cow | `cows.gd` | Falls 1.15 s from height 34, turning; the telegraph fills with t squared; 0.42 s bounce; ends on its back. |
| Hellmouth | `hellmouth.gd`, `maw_meshes.gd` | A face on its back, jaws to the sky, so it needs no heading: four jaw poses snapped on phase. Lurches in 5 steps with a heave of the chin; eyes roll 3 times a second; fangs lie in over the street so their length shows. The street jaw rises in 4 steps, trembles, shuts in 2. |
| Open Grave | `open_graves.gd` | Split, wrench, gape; shuts in two. Faces tilt 0.34 rad to the camera. |
| Sores and the Great Bubo | `pox.gd`, `pox_meshes.gd`, `great_bubo.gd`, `ink_vein.gdshader` | A growth is black with one torn red heart and one pale head turned to the page, at most 0.7 rad. Overshoots into each new skin, shivers when ripe. The mother has three drawings: drawn in, at rest, swollen (lub-dub). Veins step 2.4 poses a second, taper away from the parent, never cross, and the beat runs down them as a thicker red core. A dead one is a hole for 0.5 s, then a torn bone outline crumbling in 3 drawings. |
| The Drowned God | `drowned_god.gd`, `great_limb.gd`, `ink_tentacle*`, `ink_deep_*` | Limbs posed by a joint texture. Weight is lag up the limb: the foot leads, the tip is last; slow to rear, three drawings to fall, long on the ground, hauled home by its own foot. One king (1.12 girth) over clearly lesser limbs (0.64). Eyes read through wrinkles crowding to the lid. The drowned: arms up, nine drawings down, twice up a little, one after another. |
| Calamities | `calamities.gd`, `blazing_star.gd`, `locusts.gd`, `vitus.gd`, `wild_hunt.gd` | Star: warning 2.6 s of torn rim cuts and hatching that fills in. Hunt: torn lane edges and hoof prints running its way, 1.7 s. Locusts are flat bodies with bone wings and part round the Lead Rat. |
| Archers | `archers.gd`, `archer_meshes.gd` | Captain's flag up 0.34 s before the marks, string held 0.4 s, loosed on one drawing, each man 0-0.08 s off his neighbour so a rank ripples. Arrows fly larger than life over ground shadows and stand steep in the ground, red flights up. Roof men come over the ridge in 8 steps and fall out over the eaves. |
| Trebuchet | `siege_engine.gd`, `trebuchet_meshes.gd` | 12 drawings a throw: mallet, slow start, whip past upright, overshoot, two small returns. Wound in nine notches, each slipping back a little; rolled in with a heave of 1.25 s and a rest of 0.25 s. Falls in three heard blows: box 0.5 s, arm 1.05, trestle 1.5 with a short hitstop, and the wheels roll off last. At most 0.5 rad off side-on or the arm stops reading. |
| Bosses | `boss_dress.gd` | Two signs each: silhouette (tall cloak, broad sack) and where the red sits (thin lining, one big mass). Each attack is built as "A boss's attack" below. |
| Doors | `crowd*.gd` | A person is inside, on the sill or out, never sliding through a wall. The sill pose is held long enough to read. |
| The Nest's purchases | `nest_page.gd`, `nest2/src/icons.py` | First rank, 17 drawings (1.4 s): three rats cut the tunnel open from the parent in 8 stepped lengths, the first rat digging, earth flung back (bone over the dark, black over the floor); the earth over the chamber cracks (1), lies split over the bone (1), is thrown and falls in three, and the icon settles at 1.18, 0.94, 1.02, 1.0; then the new tunnels are scratched in 3. A later rank: a run of rats in over 5, a jolt over 3, the new tally cut long. Focus lifts a chamber over two drawings (1.04, 1.08) and shows the way to it from the hub. Reduced motion: the end state at once. |

## Making a figure for the street

- Build it with `Block` in `shroud_meshes.gd` (`tri`, `quad`, `tube`, `box`, `gem`): profiles of a few points joined into tubes, flat facets, vertex colours in the four inks, no textures, no bones.
- Each pose is its own baked mesh; a figure changes pose by moving to another MultiMesh pool.
- Rim it with hulls pushed along normals averaged by *position* (faceted hulls split otherwise): ink first, then bone at twice the width. A bone rim vanishes on cream, so a pale figure needs the ink rim, and black on black needs a bone body.
- The camera looks down at about 62 degrees. Lean upright figures back to the page (0.38-0.52 rad), and enlarge small ones.
- Batch everything. No full skeletons: the owner rejected them. The dead are shrouds.

## A boss's attack

The Executioner was redrawn over five rounds of the owner's notes (2026-12-14 to 12-15); he called the last one perfect. What made it so, checked against how fighting-game and cartoon animators work, is the rule for every Exterminator, Journeyman, Elite, Church boss and great thing. Item 10 of the woodcut-art skill's figure notes is the short form.

An attack has three parts: anticipation, action and recovery. Game animators name an enemy attack's phases this way, and Williams calls them anticipation, action, reaction. In an enemy the anticipation is the telegraph and lasts long enough to answer. The action is one drawing. The recovery shows what the attack cost him; it is the player's window and lasts too.

1. **Gather, hold, grow.** Before anything goes forward the body goes the other way (the gather). Then he holds the wind-up while the marks fill. The hold is a moving hold, two or three boil drawings, never a frozen mesh. In a long tell the threat grows in steps: through a 2-second set the Executioner's axe was drawn further back and grew at every beat. The anticipation must be as big as the blow it sells. A small gather before a huge strike reads as a cheat.
2. **The weapon is as big as its reach.** Marks that reach 17 m need a weapon that could reach them. The Ward's axe grew until its head met the edge of its marks, comically overblown, and that was what the owner wanted. Exaggerate the thing that strikes, not the whole figure. Item 10's 1.5 times life is the floor.
3. **One strike drawing, then everything past it.** The hit is one drawing. The weapon is already past its end, and the line of action has swung 40 degrees or more from the wind-up. There is no in-between and no blur. The smear is the print the strike leaves: the cut in the stone, the streak, the groove. Then one overshoot (one cushions; several look aimless) and two drawings of return.
4. **The world answers where the edge bit.** The contact is the picture:
   - The edge goes in edge first from every quarter and stops there. Nothing follows through solid stone.
   - Stones heave where it bit, and grit (not smoke) is thrown low and hard and settles.
   - A print stays.
   - On the landing drawing comes a jolt, a short hitstop, and a shake that weakens with distance. Fighting games tune their hitstop to each weapon by feel; tune ours to each blow.
5. **The recovery shows the cost.** After the hit the axe is stuck. He heaves at it, shakes and tears it out: long, readable, and the player's chance. A bite on him does not swap these drawings for a flinch.
6. **Moves that belong together are one action.** The dash runs into its slash without a stop: the heel digs in, the dragged axe is flung wide and comes round. Overlap the end of one move with the start of the next (follow-through and overlapping action) instead of returning to stand between them. Two attacks with a pause between were rejected.
7. **The marks follow the drawing.** Strikes are marked in the order they land, and each mark burns as its strike lands. The attacker is seen before his mark: the Executioner hops back into view and only then is the lane marked. A telegraph is animation, effect and sound together. No warning may get shorter than it was.
8. **Trace the motion.** Secondary action carries the speed:
   - the dragged axe sparks and cuts a groove that lies;
   - footfalls thud and shake by distance;
   - dust runs behind.

   Each trace stops when its cause stops: the groove ends when the axe leaves the stone.
9. **Be still enough to read.** A boss that jitters cannot be read; a wind-up hidden by noise is no telegraph. He plants before his target and holds a drawing at least half a second. He turns at a capped pace and keeps his side through a turn.
10. **Nothing slides.** Every move from place to place is a hop, a run or a drag with feet that land. A figure gliding to its mark reads as cheap.
11. **Repeats change.** A Ward is not a two-pose dance. The Executioner swings three distinct times, each through its own third. A beat that comes again changes size, side or height.

**A pass on one attack** answers each of these in writing before drawing:

- the gather;
- the hold and its boil;
- how the threat grows through the tell;
- the strike drawing;
- the overshoot and the two returns;
- what the recovery costs him;
- what the world does at the hit;
- what trails the motion;
- how the marks follow the drawing.

Film the attack before and after at 12 drawings a second, side by side, on contact sheets.

The woodcut does not change for any of this: drawings step at 12 a second, and there are no blurred smears, no alpha, no glow. Where a cartoon would smear, we cut a print.

Sources outside the game:

- [Anatomy of an Enemy Attack in Dark Souls 3](https://www.gamedeveloper.com/game-platforms/anatomy-of-an-enemy-attack-in-dark-souls-3): anticipation, attack and recovery, and the recovery as the window.
- [Enemy attacks and telegraphing](https://gamedeveloper.com/design/enemy-attacks-and-telegraphing): telegraphs as animation, sound and effect together.
- [Designing for difficulty: readability in ARPGs](https://gamedeveloper.com/blogs/designing-for-difficulty-readability-in-arpgs): readability as fairness.
- Mariel Cartwright, [Fluid and Powerful Animation within Frame Restrictions](https://gdcvault.com/play/1020575/Animation-Bootcamp-Fluid-and-Powerful) (GDC 2014). It is summarised in [80.lv](https://80.lv/articles/tips-on-making-fluid-and-powerful-animations) and makes two points:
  - strong key poses, where even one frame of anticipation is felt;
  - an enemy's anticipation longer than the player's, traded against damage.
- Richard Williams, *The Animator's Survival Kit*: anticipation, action, reaction; the take; moving holds.
- [Anticipation, the 12 basic principles](https://animationmentor.com/blog/anticipation-the-12-basic-principles-of-animation/), and the [twelve principles](https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation): exaggeration, follow-through and overlapping action, secondary action, arcs, staging.
- [The 12 principles of animation in video games](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games).
- [Avowed's hitstop](https://www.pcgamer.com/games/rpg/if-youve-been-worried-about-avowed-not-looking-punchy-enough-obsidians-combat-designer-has-a-hitstop-animation-superpower-that-might-reassure-you): tuned per weapon by eye.
- [Unreadable attack animations and jitter](https://forum.norestforthewicked.com/t/unreadable-attack-animations-and-jitter/13436): a wind-up hidden by a jitter effect.

## Late and crowded

The end of a run is the hardest picture to read. What it took:

- **Scale by hierarchy.** Let the number and reach of what happens grow, not the number of things drawn. One great thing, about three middling, about eight small; equal ones read as grass. The old ones leave.
- **Keep paper round the Lead Rat:** 4 m, always. On a black ground change the ground and not the figure: a torn island of paper beats any rim.
- Solid red and black from effects stays under about 15 % of the screen. `--vfx-film=20 --vfx-scenes=cover` measures it.
- Warnings are cut strokes that fill in, with prints to show direction. Never a filled or see-through shape, and never under anything.
- Crowded black figures become one lump. Give each a pale collar or hood, 1.6 m to his neighbour and 2.15 m between ranks.
- Buboes tell how far gone someone is; only bosses keep bars. Damage numbers rise over everyone the plague hits, summed per person, at most 24 alive; the Swipe's print larger, in bone.
- A thrown thing needs its ground shadow from the first frame.

## Order on the screen

Bottom to top: page grain and scenery, the swarm and figures, ground marks that must read, enemy telegraphs, the Lead Rat's crown, HUD marks, picker stage, plates. Two plates or a plate and a hand never share the screen: the second one waits (`round.gd`, `_awaken_plate`).

A transparent surface at render priority 0 or below vanishes under the page pass, so area marks sit above it. The layers are listed under "Draw layers" in the VFX contract.

## Traps

- The first pose starts half a frame in, so it is never skipped. Use real time: hitstop scales `delta`.
- The picker pauses the tree; death and film code must run through it.
- A canvas drawing stays until redrawn: redraw once after a plate ends.
- Shaders must be told about four inks explicitly (`four`); the page only quantises.
- `ink_titan.gdshader` cuts a hatched window near the Lead Rat. A raised Lead Rat must pass its lifted position to `figures.begin()`.
- Red eyes merge into one blot if the gems are large or close.
- Plate motifs clip outside their box: keep centres between 1 and 98.
- Filming: release input rather than zeroing `lead.max_speed`, which freezes the followers.
- Cuts lying flat on a black body keep clear of the page's crease lines only if their normals are the body's own; `flat_tones` keeps the hatch off small bone areas.
- Two black figures that overlap become one. Keep them apart in the game, not only in the drawing.
- The page pass eats thin hull rims and draws black at depth edges. An outline that must live is geometry, or is drawn after the page (`render_priority` above 0, depth test off, `ALPHA` set).
- Per-instance flat patches drown in depth edges. Small limbs are lifted toward the camera so a crowd cannot cover them.
- A circle cut in few strokes reads as a stop sign. Use fourteen or more, of uneven length.
- Regular patterns (checkers, even rays, equal teeth) read as machine-made. Vary spacing and length.

## Checking one

- Film it: save every 12th-second frame to a contact sheet and look at each pose. A still that isn't beautiful won't be saved by motion.
- Check at 1280x720, 1920x1080 and ultrawide, over a pale street *and* a black crowd, and with reduced motion.
- Measure the frame it starts on; under 20 ms. Repeat a frame-rate run before quoting it: the same code varies by about 20 fps.
