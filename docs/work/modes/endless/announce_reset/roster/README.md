---
type: handoff
title: Boss art review
description: Poses, scale, street comparisons and rendered evidence for the Exterminators and Church fights.
---

# Boss art review, 12 December 2026

[Ten introductions](playtest1/bosses/arrivals.jpg) · [Piper sequence](playtest1/bosses/piper.jpg) · [Street comparisons](playtest1/bosses/street.jpg) · [Church figures](playtest1/bosses/church.jpg)

The ten Exterminators use the supplied v2 portraits. Their animation layers are paths on a 300-unit grid in `announce/*_print.gd`. The announcement scripts place and animate the parts independently at twelve drawings per second. The figures in the street have their own 3D drawings. The Captain, both Burners, the Mother and the Knotter now have dedicated meshes and share only clothing, hands and fire in `bosses/work_clothes.gd`.

## From the page to the street

The table gives the bounding box in metres of the first drawing named, including its props. The measurements use the preview geometry and the multiplier in `Figure.SIZE`, before the tilt towards the camera or any gameplay movement. Drawing counts include recovery, Ward, hit and fall poses. A pose shown in the gallery does not establish that the player has time to react.

| Figure | Drawings | Width × height × depth (m) | Poses and cue |
|---|---:|---|---|
| Piper | 27 | 4.82 × 6.84 × 5.15 | `walk0` lifts one knee under the sickle plume. Both feet plant and the hollow bell aims along the lane for `note1–3`. The deep `curtsy` lowers the head and lifts the bell away. |
| Rat-catcher | 26 | 5.70 × 5.38 × 4.75 | `taunt0` sets the forked catch-pole against the folded hood. The cage swings down in `slam`. |
| Executioner | 30 | 6.70 × 5.33 × 4.65 | `hold` puts a crescent edge clear of the hump. `plant`, `chop` and `hit` take it down to the stones. |
| Net-Caster | 28 | 5.06 × 5.50 × 2.91 | The sou’wester, beard and corks separate `walk0` from the gathered mesh in `shake0`. `measure0` precedes `throw1`, then `haul0`. |
| Quarantine Master | 26 | 3.84 × 7.03 × 2.61 | `walk0` has the flag up and lock on the chest. `proclaim1`, `raise0` and `thump` bring the staff down. |
| Gravedigger Captain | 16 | 3.85 × 4.94 × 2.97 | `walk0`, `draw`, `shoulder`, `dig`, `haul`. Watch the broad spade turn from shoulder height to the ground. |
| Bone-Burner | 18 | 4.69 × 5.51 × 3.66 | `walk0` frames a barred face with bones. `cock` exposes the burning bone and `hurl` empties the hand. |
| Field-Burner | 17 | 5.31 × 5.56 × 2.81 | `walk0`, `reach`, `light`, `stoop`. The torch sweeps below a broad straw brim, with a planted fork on the other side. |
| Mother of Cats | 17 | 3.97 × 5.75 × 2.81 | `walk0` is a closed shawl. A shoulder cat arches in `arch`, springs away in `spring`, then she dips into `bow`. |
| Rat-Knotter | 19 | 4.69 × 6.17 × 3.34 | `walk0`, `snatch`, `tie`, `wind`, `sweep`. A pale loop stays above his fist. The cord starts at `knot_hand` on each mesh. The Colony supplies the caught rats, so the gallery shows the empty knot. |

The [40 × 36 stamps](playtest1/bosses/stamps.jpg) and [enlarged heads](playtest1/bosses/heads.jpg) are offline path proofs. In sheet order they show the Piper, Bone-Burner, Executioner, Field-Burner, Captain, Mother, Net-Caster, Quarantine Master, Rat-catcher and Knotter. At stamp size the keyhole and individual fingers are secondary. The lock, cage, hat, plume and arc of each tool carry the identity.

The rendered introduction sheets use seed 43 at 1920 × 1080. The final Piper film ran 3.18 s with a 16.6 ms worst playback frame. The staff used to part from the bell and disappear behind the dancers when he lifted it. Following the moving mouth of the bell and moving the platform edge right kept the six ribbons connected. The long titles were moved down below the corner control. Across the ten films playback took 3.18–3.23 s. The Executioner reached 21.4 ms on his worst frame, above the 20 ms art target. First-drawing preparation on the announcement worker is separate from frame time. The flow probe also passed queueing, real arrival, skipping, settings persistence, pad and mouse input, and the return to play.

## Street comparison

The [street sheet](playtest1/bosses/street.jpg) follows the table order. Each row is an unscaled crop at 34 m on the left and at 70 m on the right, with a second pose, the Lead Rat and nearby figures for scale. At 70 m the full turn of the Piper’s pipe, the Captain’s blade and the Mother’s hunched cat still show. The Knotter’s small thread was hidden by his fist until the loop was raised above his hand. The Bone-Burner raises his throwing arm above his head as the Field-Burner dips his torch below the brim. The rat on the Piper’s shoulder, the locks of the Net-Caster’s beard and the Captain’s moustache are details for closer views.

The [windup comparison](playtest1/bosses/windups.png) shows the originals above the revised poses for the Bone-Burner, Field-Burner and Net-Caster in that order. Each row shows `walk0` and the warning pose at 34 m, repeated at 70 m. These are native pixels from seed 43 at 1920 × 1080. The original renders were `art3` for the Bone-Burner and Net-Caster and `art2` for the Field-Burner. The new gallery ran as `art4` in `20261212-013908-16508-5a008d54`.

* In `cock` the pale bone clears the fist and the flame reaches above the hood. The grille has four wider bars with open black between them. The dark spaces are clearest from the front.
* In `reach` the torch now sweeps sideways by the knees while the fork stays upright. The high throw and low sweep still separate at 70 m.
* In `shake0` fewer crossing ropes give the diamonds more space. At 34 m the grid reads clearly. At 70 m look for the hanging shape and weighted hem. The individual diamonds still depend on angle and scale.

![The ten figures and the Fumigator at 40 pixels](playtest1/bosses/silhouettes.png)

These are the first poses in the same order, followed by the Fumigator, each fitted to 40 px on its longest side. In black alone the Captain and Bone-Burner both have wide shoulders. The blade shape and cage bars separate them in the printed version. I compared these silhouettes by eye. A blind identification test is still open.

Figures below use the 34 m, 1920 × 1080 captures. For each pose I filled the largest exterior contour of the figure’s printed palette and checked it beside the original. This excludes the adjacent crown, cursor and red ground strokes. Tiny gaps inside a contour can count as grey. Shares are percentages of that silhouette, including the outer rim. I classified enemy pigment, red and the yellow quarantine flag first, then luminance below 62 as black and above 175 as bone. The last column repeats black and colour four pixels inside the contour to show the rim’s effect. The joined column is the largest connected black area.

| Figure | Pixels | Black | Bone | Colour | Grey | Joined | Inset black / colour |
|---|---:|---:|---:|---:|---:|---:|---:|
| Piper | 161 × 203 | 38.1 | 43.6 | 18.3 | 0.0 | 19.2 | 46.4 / 6.5 |
| Rat-catcher | 189 × 199 | 49.9 | 38.5 | 11.6 | 0.0 | 36.2 | 58.8 / 6.0 |
| Executioner | 224 × 221 | 57.4 | 31.0 | 11.6 | 0.0 | 52.5 | 69.7 / 4.0 |
| Net-Caster | 165 × 157 | 53.7 | 36.9 | 9.4 | 0.0 | 31.2 | 62.6 / 1.6 |
| Quarantine Master | 126 × 214 | 48.3 | 36.6 | 14.1 | 1.0 | 28.3 | 56.6 / 6.6 |
| Gravedigger Captain | 129 × 151 | 56.7 | 33.1 | 10.2 | 0.0 | 56.7 | 69.6 / 1.6 |
| Bone-Burner | 154 × 152 | 49.3 | 38.6 | 12.1 | 0.0 | 18.9 | 58.2 / 3.4 |
| Field-Burner | 177 × 153 | 45.3 | 35.4 | 19.2 | 0.1 | 13.3 | 57.7 / 9.0 |
| Mother of Cats | 134 × 188 | 64.9 | 25.6 | 9.4 | 0.1 | 27.7 | 80.9 / 1.2 |
| Rat-Knotter | 155 × 165 | 46.9 | 38.0 | 14.5 | 0.6 | 36.8 | 59.8 / 4.3 |
| Fumigator | 108 × 173 | 47.6 | 39.9 | 11.7 | 0.8 | 38.3 | 61.5 / 3.1 |

The grey share stays below the 20% target. The outer enemy line puts colour above the 1–5% guideline on every full silhouette, including the reference. The Mother’s solid cloak puts her within the 60–80% black range on the full figure. Several others come closer once the edge is excluded. The Executioner and Captain clear the 40% joined-black target. The Piper’s pale feather, the Field-Burner’s torch and the net interrupt larger black areas. I kept those shapes for identification at distance. The detailed net and the bars on the Bone-Burner are the first cuts to merge at long range.

## What the Piper takes

In the [wide street comparison](playtest1/bosses/piper_wide.jpg) each row reads from aim to theft to release. Row one shows the 70 m view before the counter. Row two shows the same distance after the change. Row three shows a denser bite at 63–65 m. The number above the crown is the whole Colony, which can grow during a note. The separate note beside the shield counts Adults held. For 0.85 s after release the running rat and a plus count show how many came back. The overlay updates on drawing beats and can trail the simulation by a drawing. In row two the count goes from four at the pictured instant to six by the Bite. The last row shows twelve on the way to fourteen.

The unscaled crops come from muted 1920 × 1080 Endless play on seed 43 with 220 starting rats and 50 people. The bot circled for eight seconds before closing. A temporary probe set the camera to a 70 m target and recorded the actual mesh, zone timer, held and freed Adults. Ordinary camera impulses still moved the view. The runner's Dummy audio driver muted the game. The camera and logging overrides are absent from game code.

* `20261212-014028-21044-15fae07a` exposed the difference between the normal note and the Ward. The first four normal notes planted before capture. The Ward took four as it opened, before its warning.
* `20261212-014322-29060-e5161c50` supplied row one. The normal note's 1.65 s duration previously overwrote the shorter countdown after one tick. I checked 177 samples. Each countdown started at 0.99 s, never increased and read 0.01 s through capture. The lane retired on release. This keeps the warning inside the Crowd's 1.25 s escape check.
* `20261212-014701-15676-f3e0037e` supplied rows two and three and the Ward sheet. Five regular notes in 56 seconds all showed a planted aim before the first theft. The table uses seconds since the Piper arrived, sampled on drawn frames. The 301 note samples passed the same countdown checks.

| First planted mesh | First Adult taken | Lead time | Bite release | Returned |
|---:|---:|---:|---:|---:|
| 2.350 | 3.033 | 0.683 | 3.783 | 14 |
| 7.900 | 8.567 | 0.667 | 9.150 | 6 |
| 13.250 | 13.983 | 0.733 | 14.050 | 2 |
| 18.167 | 18.833 | 0.666 | 19.217 | 8 |
| 52.844 | 53.528 | 0.684 | 53.761 | 4 |

The [Ward sheet](playtest1/bosses/piper_ward.jpg) reads across each row. Twelve held during the warning, sixteen when the four printed lanes fill, sixteen through the rest of the burn, then sixteen released when the next warning appears. On each beat a 2.5 s warning precedes a single pull of up to four Adults. The rounded ends of the pull sit inside each rectangular lane. The strike spares held Adults, including those already carried over from a missed beat. Other followers in the lanes retain the existing burn damage. The first Ward's three clear beats returned sixteen, twelve and four Adults at 33.650, 43.600 and 46.911 s.

One sampled frame put an Adult outside the mark 33 ms into a burn. A separate replay, `20261212-014925-13936-208366ba`, checked the positions before movement, inside the strike itself. Across 7 strikes, all 27 new selections lay within the actual printed lanes. No strike took more than four, fired twice or killed a held Adult. An individual Adult can move between selection and the next drawn frame. The second replay cannot recover the earlier rat's exact path.

## Church End bosses

The Church stage uses the street camera at 13, 34, 55 and 70 m. The [stage sheet](playtest1/bosses/church.jpg) shows 34 m crops. From the top, compare the Reliquary and Bell, Inquisitor and Forsworn, four Cherub poses, then the Archangel above the street and on its knees. The Cherub now uses the Forsworn’s distant print pass to preserve its four faces and the turning sword. The ground flames, furrows and shadow keep their original materials. Each assembly is also sensitive to direction. An overhead view of the Bell can hide the clapper behind the cart. The moving ground marks remain important at every distance.

| Fight | Size in play | Warning and opening |
|---|---|---|
| Town, Reliquary | 1.72× on poles 1.98 m high, then 1.86× on the stones | Two fingers part above the roof. After the bearers fall the wrist folds and the doors go dark. In Ward II five bones rise above the roof in steps and ignite when their lanes go live. They follow the same bearings through the reversal. |
| Harbour, Bell of Saint Roch | 1.48× cart, bell mouth about 5.45 m across | The cross travels with the swinging skirt. The enemy band vanishes on exhaustion. The clapper drops, then the struck lip breaks and a fracture runs through it for Ward II. |
| Plague Pits, Inquisitor | 2.35× figure, 6.46 m staff | A hooked hood bends clear of the raised cross. Its coloured strip fades to bone on the kneel. The lowered cross and bowed hood leave the face in view. |
| Countryside, Cherub | 1.35× figure, 9.41 × 12.97 m in the `stand0` preview | The lion spreads the lower wings away from the hands in `roar`. All four feather fans open for `rise1`. The ox lowers its horns to plough. A face on the stones in `bow` grows to 1.3×. |
| Abbey, Archangel | Projected to the camera. The long wing arm is 0.4× view, about 13.6 m at 34 m and 28 m at 70 m, before left-side shortening. | The watching eyes on spread wings close to fine pale lids as the wings fold. The broken mask exposes three uneven eyes. The teeth part around a single eye in the maw beneath it. |

[The Reliquary fight](playtest1/bosses/reliquary.jpg) used seed 43 and a 250-rat start at 1280 × 720. The bot took four bearers and snuffed five candles, with 124 rats left after 102.5 s of fighting. In this film the five bones overlapped the roof in a few directions, so their bases have since moved farther apart. The probe averaged 64.85 fps.

[The Bell fight](playtest1/bosses/bell.jpg) used the same start and ran to the 75 s limit, reaching the overlapping tolls in Ward II. It averaged 64.88 fps. The front fracture disappeared when the cart turned away. Two shorter forks now continue around the rear.

[The Archangel fight](playtest1/bosses/archangel.jpg) used the same start. The 58 s film reached the first lull at 50.8 s, averaging 65.08 fps. The sweep lines turn into the broad struck sector, while the splayed and then folded wings distinguish the warning from the opening. The Lead Rat and count can cover the face at biting distance. Wing position remains visible around the Colony. The split mask and maw in the stage sheet are later poses and were reviewed separately from this first phase.

All three fight samples are below 90 fps. They do not measure the controlled late-street performance case.

## Other figures reviewed

[Plague Doctor, Fumigator, Gatewarden and four Journeymen](playtest1/bosses/others.jpg) are in that order. The Journeymen are the Piper, Rat-catcher, Executioner and Plague Doctor. The Doctor’s long beak and spread sleeves beat the small markings at distance. The Gatewarden’s kettle brim and tall halberd remain different from the Captain’s spade and low helmet. The smaller Journeymen are about 3.6–4.1 m tall in their opening gallery drawings. Their hats, cage and blades come through more reliably than faces. The Forsworn keeps his bucket helm, red eye, three seals and dragging sword. His split pose opens the breastplate and widens the eye. The gallery now assembles the Cherub’s separate faces and sword beside him.

The reference for these comparisons is the [Fumigator handoff](../fumigator/README.md). These are art and playback observations. Staged poses and the bot films do not establish player recognition, gamepad difficulty, reduced-motion comfort or full performance acceptance.
