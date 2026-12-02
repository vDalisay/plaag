# Endless playtest 1, second round of notes

The owner's words, verbatim (2026-12-03):

> Btw I find the trebuchet with skeleton upgrade ability to be looking really weird. I think trebuchet is fine/cool as an enemy type.
> And archers that do volleys as enemies as well.
> But replace our trebuchet ability to be more something thematic.
> Also add another insane ability centered around more of a poison/infection build.
> And can add more abilities around other medieval calamities like old god cthulu tentacles and such.
> The big rat models also look a bit strange with some artifacting, improve those too.

> Oh and in addition, some of the HUD elements doesnt seem to properly scale well on higher resolution. looks to be a bit pixelated. make that scale properly too.

The owner plays at 3440x1440. The HUD scaling is already fixed on `horde` (`Woodcut.pixel_scale`): use that function for anything you rasterise, and check your 2D work at 2560x1440 as well as 1280x720.

## Rules for every agent

- Read `docs/guidance/woodcut-animation.md`, `AGENTS.md`, the Godot tooling guidance and the Gameplay verification policy first. `BRIEF.md` beside this file holds the first round's rules; they all still apply (only the named 4.6.3 executable, `--audio-driver Dummy`, isolated APPDATA/LOCALAPPDATA under `builds/test-runs`, windowed or headless and never fullscreen, rendered runs one at a time machine-wide, never touch Godot processes you did not start, never push).
- Four inks. Black silhouettes, bone rim, red for danger. Poses at 12 fps. No skeleton models, no glows, no gradients, no boxes on screen, almost no words, no emoji, no new colours.
- Judge your own frames hard, at full resolution, before reporting: does a stranger see what it is in half a second? Redo it if not.
- Performance: 1920x1080 average over 100 fps at a granted full stage; no single frame over 33 ms when something wakes. Batch with MultiMesh, pool everything.
- Put new systems in new files. Keep edits to shared files (`abominations.gd`, `titan.gd`, `street_arms.gd`, `street_figures.gd`, `awakening.gd`, `picker_emblems.gd`, `round.gd`, `GLOSSARY.md`, ADR 0004) small and additive, because three agents work at once. `abominations.gd` `PAIRS`: add or replace only your own rows.
- New Perks need: `.tres`, emblem, short text of about four words, GLOSSARY where a new term appears. Text is plain: what it does, in game terms.
- Every new Abomination: a plate in `awakening.gd`, five growth stages like the others, house-breaking like the others, and dev-menu and probe access (they read `PAIRS`).
- Finish with `run_checks` and the `endless` check, contact sheets in `docs/work/modes/endless/playtest1/`, commits on your own branch, and a hand-back with: what changed, numbers, hooks in shared files, what is weak, and animation notes for the guide.

## RATS: the great rats, the swipe, the trees (branch playtest2-rats)

1. **New great-rat meshes.** `Assets/characters/swarm_rat` is a tiny swarm model blown up 5-10x, so Giants, the Rat King, the Rat Wheel, the Ossuary Clock's ring, the Bell chain and the sling crew show facets, broken black/grey patches and hatch cut-outs. Build proper woodcut rats in code with the `Block` method (as in `shroud_meshes.gd`): a hunched back with fur cut in bone nicks, big ragged ears, yellowed bone incisors, red eyes, clawed feet, a ringed bone tail. Poses: run (4), lunge/bite (3), sit up, climb. Two levels of detail (a great one for Giants and the King, a lighter one for hundreds). Replace every place the `rat` pool is drawn large.
2. **The Rat King** must become the showpiece: eight distinct great rats bound by a visible knot of ringed tails (never two triangles: the present knot draws a six-pointed star), each straining outward and biting in turn, dragging the whole; bodies hopping on their own beats, a bone crown of teeth, red eyes. No bone boxes for eyes or tails. It must never vanish under trees or behind roofs: use the same cutaway the bosses and Titans use.
3. **Giants**: heavy gallop with bound, landing thud, dust, a lunge with snapping jaws and a carried body now and then.
4. **The gnaw swipe** (`vfx_areas.gd`, `swipe`): up close at 1440p the crescents look like melon slices. Make them thin, fast, hooked claw slashes: three or four tapering cuts with a torn bone edge, red only where they land.
5. **Trees** are grey faceted blobs that read as boulders. Re-cut the tree crown as woodcut foliage (leaf clumps, ragged black edge, bone nicks, a visible trunk side), with the calm wind. Also keep the cost of a street full of them low.
6. **Chain skulls** (`plates.gd`) print on top of the Chain's digits: move them so the number stays readable.
7. The Awakening plate's rays run off the top of the block and the lower ones stop at the title: make the glory fit between the block's edge and the words so no ray is cut.

## POISON: the Hellmouth and the Great Bubo (branch playtest2-poison)

1. **Caffa goes.** The trebuchet Abomination (`caffa`, mortar + runner) is replaced by **The Hellmouth**: the medieval beast-jaw mouth of hell tears open in the street. Iconic: a huge upturned maw of teeth, red throat, tusks, hair, rolling eyes, seen from above-front; it heaves its way after the Lead Rat, swallows the Crowd (people are dragged in by tongues of rats), chews houses down, and vomits torrents of Pups that charge. Growth: one maw, then smaller maws opening round it, a maw as wide as the street, finally the whole street is a jaw that bites shut on a beat. Remove the trebuchet from the player's side everywhere (meshes, plate, emblem, text), but keep its mesh code available for ENEMIES in its own file `scripts/modes/endless/siege_meshes.gd`.
2. **Grave Sling** becomes **Open Grave** (same id `mortar`, same numbers unless it needs a fix): a grave splits open under the thickest knot of people near you, Shrouds burst up out of it clawing, pull some down, and the earth shuts. No sling, no ballistic arc. Evolution *Flying Wake* gets a fitting rename and effect (the next grave opens beside the last, a row of graves). Adjust the Foundry's and Ship's own uses sensibly.
3. **A poison and infection weapon**, id `pox`, Archetype Contagion: **Weeping Sores**. Wherever the infected walk and die they leave sores on the ground that swell, link by veins into one another, and burst. Three stacks and a partner, an Evolution.
4. **Its Abomination, The Great Bubo**, the most insane infection build: buboes as large as houses swell out of roofs, cobbles and crowds; black veins crawl between them across the streets in cut poses; anyone crossing a vein sickens; infected people swell like bladders, stagger, and burst, which infects the next; houses pulse and split like ripe fruit; bursts chain across the whole screen in a visible wave; each burst seeds two. It grows from one sore to a living street with a beating heart of rats under the cobbles. The spread rate should feel like a pandemic curve: slow, then everything.
5. Pairing: `pox` + any of lash, mortar, march, runner wakes the Great Bubo (DEEP has its own weapon `deep` and the same rule; `pox` + `deep` wakes whichever Evolution finished first). Make `PAIRS` support several pairs for one form without breaking the picker's recipe display, the probe or the dev menu. You own that change in `abominations.gd`; DEEP adds its rows to the same structure (agree on `[a, b, title, text]` rows keyed `form` or `form:2`... by suffix after a colon, and tell DEEP nothing more is needed).
6. Two or three supporting Perks for an infection build that change play, not just numbers (for example: *Saint Anthony's Fire*, the infected dance and burn; *Dead Carts*, the living pile their dead into a cart that you own; *Quarantine*, a marked house that breeds until its door bursts). Make them funny or horrible.

## DEEP: the old god under the well, and other calamities (branch playtest2-deep)

1. **Weapon `deep`, "What Is in the Well"**, Archetype Carrion or Frenzy (pick the thinner one): tentacles burst out of the ground near you, from wells, drains and canals first, coil one or several people, shake them, drag them under. Three stacks, a partner, an Evolution.
2. **Abomination, The Drowned God** (`deep` + any of lash, mortar, march, runner; rows in `PAIRS` as `drowned`, `drowned:2`, ... with `[a, b, title, text]`): the street sinks into black water in which one enormous eye opens and follows things; tentacles as thick as houses rise round the Lead Rat, slam in lines, sweep crowds, wrap houses and pull them down whole; smaller ones drag people; part of the Crowd turns into kneeling robed cultists who chant and walk into the water, feeding it; at the last stage the thing's brow and a ring of eyes surface under the whole screen. Woodcut: suckers as bone rings, skin as black with bone cuts, tentacles as tapering chains of cut segments posed at 12 fps with real weight (coil, hang, slam, drag), not sine noodles.
3. **Other medieval calamities** as rare Perks, each a spectacle with its own drawing, at least four: *The Blazing Star* (a comet crosses the sky, its shadow first, and lands), *Locusts* (a black cloud that strips the living and the thatch), *Saint Vitus' Dance* (one infected dancer, then a conga line that cannot stop, through fire and water), *The Wild Hunt* (spectral hounds and riders tear down one street), *Blood Rain*, *The Famine*, *The Flagellants' Lash*. Choose the four that look best and play most differently; telegraph the ones that can hurt the Lead Rat.

## ENEMIES: siege and archers (TOWN's agent, after its first hand-back)

Trebuchets and archer companies become enemies the player can see, dodge and kill; the present anonymous Volleys come from them.
