# Cow: the Siege Cow recut after the Urus

The cow lane (Opus), on branch `cow` cut from horde at da65802. It answers the user's note on the BEASTS cow:

> "I think the cow should be more based on this reference image. The rest does look better."

The reference is the Urus woodcut from Herberstein's *Rerum Moscoviticarum* (1556), banner "VRVS SVM, POLONIS TVR, GERMANIS AVROX". It is in the public domain and is kept at `reference/urus_herberstein_1556.png`.

Only the cow's drawing changed: `scripts/modes/endless/cow_meshes.gd`, which cuts the two street drawings `cow_fall` and `cow_lying`. cows.gd is untouched, so the scale (1.9), the footprint, the crater, the meals and the timing are the same. Nothing in play changes.

The films are in `films/`. A `before_` frame (the BEASTS cow) and an `after_` frame of the same name show the same scene. `after_1080_cow_reference.jpg` sets the reference beside her.

## How the reference was translated

The woodcut is a pale beast carried by line: paper for the hide, a contour, and knife strokes that follow the form. There are no black and white patches. The new cow is cut the same way, in Plaag's inks: the hide is bone inside an ink line and a bone hull (the pale-body rule), flat-toned, so that only the knife gives her tone. The BEASTS patches, the hip bones standing out of the hide and the udder are gone.

### The parts

| In the woodcut | In the cut |
|---|---|
| A massive ox, deep in the chest, a heavy shoulder | A hide (`Knife.Hide`) along a spine of seven points, rump to brisket, deepest and widest at the girth. A hump of muscle over the withers, the barrel sagging behind the girth, square at the hips (`_wave`) |
| A long back running to square hips | The spine runs nearly level; the hips are squared by the wave, not by bones poking out |
| A dewlap hanging in folds | A short thick neck out of the chest with a keel under it (`_dewlap`), its six folds cut across it on both sides |
| Long horns, out, forward and up, ringed | See "The horns" below |
| A curly forelock between the horns | Eight short hooked strokes, curled every way, over the poll |
| The ear out sideways under the horn | A strap out sideways under each horn, with a stroke down the inside |
| A long face, a heavy-lidded eye | A long skull, deep at the cheek and the jaw. A heavy brow stroke over an eye shut black, a line down the face, the jaw contour and three short strokes of shade under it |
| A broad round muzzle, an open nostril | The muzzle swells again before its end. The nostril is a fat curled stroke, the mouth a stroke round the end of the muzzle |
| A long tail with a fringed tuft | A tapering tail, a black core at its end and seven black strands of unequal length, two of them crossing |
| Sturdy legs, cloven hooves, dewclaws | Thick forearm and gaskin, knee, cannon, fetlock. A sinew stroke down the back of each leg and one behind the forearm or gaskin. Two black dewclaws. The hoof is in two claws, see below |

**The udder is dropped.** The reference has none, and the BEASTS udder read as a grey lump. She stays "the Siege Cow" by name; the figure follows the Urus.

### The hatching

The woodcut's strokes come in families that follow one form each. The cut keeps four families on each flank. The far flank's strokes are moved 0.07 along her and stretched 0.92, so the two flanks are not mirror copies.

- **Ribs.** Ten long strokes down the flank from under the spine, sloping back a little as they fall, of uneven length (the longest reach the lower barrel) and width (0.048–0.076 m). Their tops start at different heights, so the back is not ruled.
- **The lower barrel.** Fourteen short strokes set close between and below the rib ends, down to the belly line. This is the woodcut's dark under the barrel. On her back it is the part that faces the camera, so it gives her her tone from above.
- **Shoulder and haunch.** Each is a long curved contour (0.078 m) with short strokes close inside its back edge, as in the woodcut. In front of the shoulder, the point of the shoulder and the brisket are cut down to the chest. Under the hip, strokes run down the thigh.
- **The back.** Five short strokes only, so the top line stays pale.

The belly line itself is left bone. On her back it is the top of her, where the knife would lift the light.

**Stroke size.** At the 13 m street view she is drawn 1.9 times life, about 158 px a metre of drawing at 1080p and 211 at 3440x1440. Every stroke is 0.040–0.082 m at its fattest: 6–13 px at 1080p, 8–17 px at 1440. That is above the 6 px where a cut prints grey, so the strokes print as separate black cuts, not as a grey tone. Each stroke is blunt where it springs, fattest a third of the way along and gone at its end. The spacing in each family varies by about 1:2 and the length by 1:3.

### The horns

The woodcut's horns are the beast's signature, so they are the largest thing on her after the body: about 0.95 m of drawing each, 0.078 m thick at the root, tapering to a point.

- **The sweep.** Out from the poll, a little back; then out and up; then forward, with the points turning in and up. From above (the street camera) they read as a wide crescent framing the face. From the side they rise and curve forward as in the print.
- **The rings.** Six ink bands cut round each horn, wider apart at the root and closer towards the point, as in the woodcut. The last fifth, the point, is black.

## The drawings

Both drawings are cut from the same parts in `cut(name)`; a pose in `POSES` sets her down.

- **`fall`.** Thrown, legs every way: a foreleg flung forward, a hind leg kicked up, the others hanging. The head is thrown back and the tongue flaps from the side of the mouth. cows.gd turns her end over end about the middle of her body, as before.
- **`lying`.** On her back in the crater, rolled a quarter radian off true, all four legs stiff in the air. The head lies forehead up, twisted round on the neck, so that from the street both horns frame the face. The red tongue lolls out of the side of her mouth onto the street.

### The near foreleg (the BEASTS weak spot)

cows.gd lays her with a lean of 0.35 rad away from the camera. In her own drawing the camera then sits about 42° above the ground for every yaw. A leg standing at an elevation e is at least |e − 42°| off the camera's line, whatever her yaw.

- In BEASTS, the legs splayed out at 55–60° of elevation, so at some yaws a leg pointed within about 15° of the camera. Its sole showed end on, as a dark hexagon on her belly.
- Now the legs stand at 81–84°, so every leg is at least 39° off the camera at every yaw: about 25–30° further off than before, for all four legs, not one.
- The hoof itself was recut, too. It is a black wall from a round crown down to a sole in two claws, with the cleft open at the toe. The sole is bone with the cleft cut through it in black. Seen end on, it is a cloven bone print in a black rim, not a dark shape.

## Cost, before against after

From `BEASTS_COST` in the film, a rendered run:

| | Before (BEASTS) | After |
|---|---|---|
| `cow_fall` | 9561 verts, 3 inks, 6 passes | 7752 verts, 3 inks, 6 passes |
| `cow_lying` | 9561 verts, 3 inks, 6 passes | 7752 verts, 3 inks, 6 passes |
| 14 cows lying at once | about 134k verts | about 109k verts |

That is 19% fewer vertices. Where it came from:

- The hide is cut at two steps between spine points instead of three, which does not show at the street view. Fourteen sides are kept.
- The hooves are one wall and one sole each, instead of a capped tube, a sole, a sliver and a slash.
- There are no patches, slivers or udder.
- The horns and the extra hatching were paid for from those savings.

## Decisions

- **The udder is dropped**, as in the reference.
- **Flat tones on the hide.** The shaded-side hatch of the ink shader is off (`flat_tones`), so the hide is flat bone and only the knife gives her tone, as in the print. The page pass still draws her contour.
- **Rim 0.05** (the animal range is 0.05–0.075), so the line stays thin round a big pale body.
- **She stays pale.** She is a bone beast carried by black line, not a 60–80 % black mass. That is what the reference is, and the user asked for the reference. The pale-body rule (ink rim and bone hull) is followed.
- **The lying head lies forehead up**, twisted on the neck, not on its cheek. In profile from above, one horn stood at the camera and the other went into the street, and the long face read as a duck's bill. Forehead up, both horns frame the face from most yaws.
- **cows.gd, street_figures.gd and the pools are untouched.** The drawings keep their names, scale and placement.

## Weak spots

- **The lower horn of the lying head.** Where the camera sees her face from the side, as in the film's lying frames, the horn nearest the street curls round under the jaw and reads like a ram's curl. The upper horn, the brow, the face and the tongue read as an ox. A longer, straighter lower horn would run into the street, which is why it curls.
- **Rib strokes from above in the tumble.** When the fall shows her whole flank square on (`cow_fall_close_0/1`, `cow_fall_04`), the long rib strokes are close to stripes. The back strokes were cut to five and the rib starts raised to keep the top line pale, but at 3440x1440 the flank still verges on a zebra's for a few drawings. Lying, the short lower-barrel cuts carry her tone, and she reads as engraved.
- **The falling head in profile.** In the tumble, with the camera square on to her face, the near horn points along the face like a tusk and the tongue sits at the end of the muzzle. It lasts a few drawings of the 1.15 s fall.
- **Page creases where the parts meet.** The page pass draws faint grey lines where the neck and the legs enter the hide. They are faint, but at 3440x1440 the neck root shows as a pale box edge on her shoulder.
- **She is the palest thing in the street.** A large bone figure beside black rats and grey houses. That is the reference's look and the pale-body rule, but she is brighter than BEASTS's patched cow.
- **The cleft of the hoof** is a close-view detail. At the 13 m view the hooves read as black caps.

## Files touched

- `scripts/modes/endless/cow_meshes.gd`: the cow, recut.
- `scripts/modes/endless/beasts_film.gd`: the cow scene now adds a close frame of the lying cow (`cow_lying_close`), two close frames of her held in the fall (`cow_fall_close_0`, `cow_fall_close_1`), and the comparison sheet `beasts_cow_reference.jpg`. The sheet has the reference on the left and, on the right, the lying cow above the two falling frames.
- `docs/work/modes/endless/cow/reference/urus_herberstein_1556.png`: the reference.
- `docs/work/modes/endless/cow/films/`: before and after frames.
- `docs/work/modes/endless/cow/COW.md`: this note.

## Films

```
run_tests.ps1 -Check endless -Rendered [-Resolution 3440x1440] -TimeoutSeconds 500 -LockWaitSeconds 600 -Arguments @('--endless-probe','--beasts-film=costs+lineup+cow','--seed=43')
```

The before frames are the BEASTS cow at horde da65802, filmed with this lane's film so that the close frames and the sheet exist for both.

Each scene below is in `films/` as `before_<size>_<scene>.jpg` and `after_<size>_<scene>.jpg`. `1080` is 1920x1080 and `1440` is 3440x1440.

| Scene | Sizes | What it shows |
|---|---|---|
| `cow_reference` | 1080, 1440 | The Urus on the left. On the right, the cow lying above two turns of the fall |
| `lineup_14`, `lineup_34` | 1080 (14 also at 1440) | Every beast lying in a row at the 13 m and 34 m views; the cow at the end |
| `lineup_close_large` | 1080, 1440 | The great beasts close: the cow's hatching at full size |
| `cow_fall_close_0`, `cow_fall_close_1` | 1080 | The fall held at two turns, at 12 m |
| `cow_fall_06` | 1080 | A drawing of the fall at the street view |
| `cow_land_1` | 1080 | The landing burst |
| `cow_lying_13`, `cow_lying_close` | 1080, 1440 | Lying in the crater at 13 m and 11 m |
| `cow_gorged_13`, `cow_gorged_34` | 1080 (13 also at 1440) | The swarm feeding on her at 13 m and 34 m |

The three that tell the most are `after_1080_cow_reference.jpg`, `after_1440_cow_lying_close.jpg` and `after_1440_lineup_close_large.jpg`.

## Checks

All were run through `tests/run_tests.ps1` on 2026-12-05 in this worktree, and none logged a script error.

| Check | Result |
|---|---|
| Film, rendered, 1920x1080 | PASS: `BEASTS_FILM ok=true shots=23`; `BEASTS_COST cow_fall` and `cow_lying` each `inks=3 passes=6 verts=7752` |
| Film, rendered, 3440x1440 | PASS: `BEASTS_FILM ok=true shots=23`; the same costs |
| `--endless-check --seed=43`, headless | PASS: `ENDLESS_FLOW checks=45 failed=0` |
| `--endless-check --seed=57`, headless | PASS: `ENDLESS_FLOW checks=45 failed=0` |
| Quick suite | PASS: `CHECKS_QUICK checks=51 failures=0` |

Every frame of both films, the two sheets and the reference comparison were looked at full size.
