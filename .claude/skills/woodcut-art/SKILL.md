---
name: woodcut-art
description: How Plaag's art is cut, in numbers and recipes. Read BEFORE making or changing ANY visual in Plaag - a figure, enemy, boss, elite, Prey, rat, mesh, pose, prop, weapon, emblem, icon, stamp, HUD mark, bar, plate, portrait, area mark, telegraph, blood, gore, particle, texture, shader tint, rim, outline or colour - and before reviewing a film or contact sheet of one. Also read it when behaviour work needs a look that does not exist yet. Only Opus draws; any other agent reads "Who draws" and lists what it needs.
---

# Woodcut art

Every picture in Plaag is a block print: black masses, the light cut out of them with a knife, red as the second block. All of it is built in code. The user loves what Opus cut up to Endless playtest 2 and rejected what Astra drew in playtest 3. Match the first; the second is named below so nobody repeats it.

## Who draws

Only Opus. An agent of any other model builds behaviour with meshes, area marks and emblems that already exist and writes under "Art needed" in its handover: what it is, its poses by name, its size in metres, what it stands beside, what the player must read from it. It never places a substitute of its own (no Sprite3D, no SVG figure, no box or capsule, no new colour).

## Read next

| You are making | Read |
|---|---|
| A figure, animal, boss, elite, engine, prop, or a pose of one | `figures.md`, then `examples.md` |
| An area mark, telegraph, blood, gore, debris, a death | `effects.md` |
| An emblem, plate, portrait, HUD mark, bar, number, the gorging mouth | `ui.md` |
| A scene or story plate: the Telling, the title, loading, the death | "A scene" in `ui.md` |
| Anything, before you show it or call it done | `review.md` |
| Motion: timing, poses, boil, what each thing in the game does | the woodcut animation guidance in the documentation's guidance area |
| Where a layer is drawn and why it vanishes | "Draw layers" in the VFX contract |

Open the loved files while you work, not only these notes: `shroud_meshes`, `maw_meshes`, `rat_meshes`, `archer_meshes`, `pox_meshes`, `trebuchet_meshes`, `prey_figures` in `scripts/modes/endless/`, and `scripts/ui/woodcut.gd`. Look at their sheets in the playtest 1 and 2 work notes. Where another model has since touched a file, use the version before it: `git log --format='%h %(trailers:key=Co-Authored-By,valueonly)' -- <file>`; `git show 2454247:<path>` is before all of playtest 3.

## Two grounds (ADR 0010, 2026-12-09)

Before anything else, decide whose side a picture is on.

- **The rat's side** (Perks, Breeds, the Lead Rat, its marks): a black figure on a bone window, as on the Perk picker cards and the Breed leaves.
- **The enemy's side** (Exterminators, the Church, their pages, heads and stamps): a black page, the light cut out of the black figure in bone.
- **Both are cut as densely as the cards and the HUD rat.** A few big lit planes, then families of fine tapering slivers that follow the form (a hood's weave, a coat's folds, a beak's seams, a glove's knuckles, fur along an edge). The pages of 2026-12-04 to 12-09, cut with a few thick strokes, were judged worse than before: simplistic. All-over texture is still wrong.
- **Teal** is on the enemy's danger only, about 2 % of a page.
- **An Exterminator's HUD head** is cut like his page, and his stamp is that head resized, not made bolder.
- References: `docs/reference/woodcut/` (README there). Compare a new page at full size with a Perk card and the HUD rat before showing it.

## The style in numbers

The four shares were counted inside hand-drawn outlines on the sheets (Hellmouth, Reaper, two great rats; Executioner, Rat-catcher, Doctor), good to about 5 points. The rest is judged by eye. The comparison sheet `hand_against_hand` is in the playtest 4 skill work notes: top row rejected, bottom row loved.

| | Loved | Rejected |
|---|---|---|
| Black share | 60-80 % (Reaper 79, great rat 61-70, Hellmouth 67) | 33-43 % |
| Bone share | 8-20 %, in slivers, rim and one or two focal shapes | 13-18 %, but in an even rim and highlight streaks (the Church: far more, and white) |
| Grey (fourth ink) | 11-19 %, as hatching and horn, never a panel | 24-25 %, smoothed edges and flat boards |
| Red or enemy ink | 1-2 % in one or two spots; a gaping mouth may take 10 | 19-26 % as local colour on cloth, belt, axe, cage and glove alike |
| Largest unbroken black shape | 40 % of the figure or more | body broken into 6-12 even pieces |
| Cuts | few, in families that follow one form; slivers 3-8 times as long as wide, tapering to nothing | parallel gouge banks of even spacing on every part; facets like cut glass |
| Rim | one thin bone line 2-4 px, broken by fur, teeth, folds | one 4-6 px sticker outline of even width round the whole, and again round each part |
| Head | people 1/4 of the height, hooded, sunk between the shoulders, looking out of black | small clean cartoon profile with a drawn-in eye and mouth |
| Pose | one line of action bent 20-50 degrees off upright; hands or jaws reach 1.5 times as far as life | stands; parts turn like a paper doll |
| Made of | 3D blocks in the street: they turn, shade, throw shadows, meet the page pass | flat SVG pieces on `Sprite3D`s facing the camera, above the roofs |
| White | never; the palest thing is bone | pure white staffs, beams, swords, floods |

Sizes on the screen:

- Camera views 13 m of height alone, 34 at 100 rats, 55 at 400, 70 at 1000. Pixels per metre at 1080p: 83, 32, 20, 15.
- **Nothing thinner than 2 px at the widest view it appears in may carry meaning.** For a thing seen late that is 0.13 m. A cut that should live to the end is 0.12-0.20 m wide at its fattest; finer ones are for close views and may vanish.
- The page draws its own contour (2.5 px) and creases (1.3 px) on every edge. A cut narrower than about 4 px sits between two page lines and goes to mud.
- Great things fill 12-25 % of the view's height, bosses 8-14 %, elites 5-7 %, people 3-5 %, a late rat 1 %.

## Inks

| Name | Value | For |
|---|---|---|
| `INK` | `191512` | the mass |
| `FUR`, `DARK`, `WOOD` | `3a302a`, `2b241e`, `4a3f35` | a second black so parts of one mass part by a hatch, not by a line |
| `GREY` | `6b6157` | horn, stone, old metal, under 20 % |
| `LINEN` | `d9c69c` | pale cloth: a tone under the page's paper, needs an ink rim |
| `BONE` | `f4e6c3` | cuts, teeth, rims, eyes' whites |
| `RED` | `Color(0.80, 0.11, 0.07)` | blood, mouths, our eyes, plague. Ours only |
| `TORCH` | flame `f2871f`, burnt rim `99380d`, heart `ffdb94`; light `ff9a42` | torchlight alone: the flame (`ink_flame.gdshader`) and the pool a standing torch or brazier casts (`page.gdshader` `torches_at`) |
| `EnemyInk.KEY` | never written by hand | enemy weapons' edges, trim, feathers, flags; `mark()` for flat marks, `bright()` on black |

- **Red is the player's and the plague's. The enemy's ink marks the enemy's danger: the thing that strikes and one badge.** It is a trim, never the colour of a coat. A foe in a full teal suit reads as a toy.
- Yellow belongs to the Lead Rat's crown alone. **Orange belongs to torchlight alone** (the owner, 2026-12-16): a flame is orange with a pale heart, a burnt rim and a black pen line, printed after the page so it keeps its colour. A standing torch or brazier casts a pool about 4 m across in which the street's own colours show faintly, warmed orange, its edge hatched in the page's seams; a torch by a door flickers and casts none. Never paint a thing orange to make it warm: a level prints cool, and warmth comes only from a fire's light. Fire that harms (plague fire, a Cordon's ring, an enemy's fire) keeps red or enemy ink, never orange. Under the old print (not lantern) fire was red with a bone heart and a black rim.
- Anything in the world passes the page's tone gate (display brightness under 0.24 black, 0.24-0.70 grey, above cream, hatched seams of 0.2). A grey line on a grey fill is gone: **a line must be near black (below 0.14) or near cream, never in between.** That is what flattened the large roofs.
- Tone comes from hatching and cuts. No gradients, glow, blur, alpha, drop shadow, soft fade.

## Do

- Start from a black shape that is funny, frightening or sad as a silhouette at 40 px. Only then cut.
- Put the light where a knife would lift it: along the top and the camera side of a form, longest at the turn, dying into black.
- Make one thing huge (the jaw, the hood, the axe) and the rest serve it. 70 / 25 / 5: one mass, one counter-mass, one spark.
- Leave the face in the dark: a hole, two eyes, teeth. Threads, sores, tails and stitches tell who it is.
- Break every regular thing: teeth `[0.55, 0.72, 1.35, 0.62...]`, hems in strips, ropes off level, one seal missing.
- Let the figure meet the ground: hem in the dirt, weight, a shadow, things dragging.
- Give one signature that nobody else has and that reads as a silhouette.
- Draw it as dense as the townsfolk beside it. Their art is fine hatching on grey; ours is black against them. A clean vector surface beside them is from another game.

## Don't

- No `Sprite3D` or `QuadMesh` figures, no SVG paper dolls with jointed parts, no `TEXTURE_FILTER_LINEAR` art in the world.
- No even outline, no outline inside the silhouette, no double rim on a black figure.
- No facets shaded light-mid-dark (cut-gem look), no coloured panel with a white highlight streak.
- No gouge banks made by a loop of equal strokes. Vary length by 1:3, spacing by 1:2, and stop them.
- No lace: hundreds of equal feathers, scales or eyes that make one grey shimmer (the Archangel). Group into 7-12 large shapes, cut three.
- No symmetry about the middle, no front-on emblem standing in the street (the Rat Altar).
- No clean geometry: rectangles of light, straight lanes with closed outlines, filled see-through sectors, perfect circles.
- No prop larger than its bearer's read: if the axe hides the man, the pose is wrong.
- No smile, no cartoon eye, no nose-and-mouth line drawing.

When a rule here and the picture disagree, trust the loved sheet beside it and say so in the handover.
