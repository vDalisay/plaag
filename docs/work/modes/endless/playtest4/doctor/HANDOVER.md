# The Plague Doctor, cut grim

The user: "The plague doctor looks a bit goofy/too cartoonish ... should be sticking more to the grim/dark medieval lino style theme." The hat, the round goggles and the white beak are gone. He is now a stooped black figure in a pointed hood with a long hooked beak, a crooked staff and a censer. Branch `playtest4-doctor`, worktree plaag-p3-all.

## Pictures

- `before-after.jpg`: the same seven drawings before and after; the street at 34 m beside the Reaper and the rats; the announcement; the HUD stamp.
- `fight.jpg`: a real Endless hunt at 1920x1080 (seed 43, 150 rats, 60 people). It shows his entrance close; the walk, flask and vapour at fighting distance; the first Ward with a patient; exhausted; struck (red rim); the bow; his death.
- `struck-close.jpg`: struck, close.
- `reduced-motion.jpg`: the same hunt with `--reduce-motion` (bow, vapour, Ward, death).
- `street-poses-and-zooms.jpg`: every drawing (gallery sheets), and the figure at 13, 34 and 55 m.
- `announce-1920x1080.jpg`, `announce-3440x1440.jpg`: the plate at 0.3, 0.95, 1.55, 2.2, 2.6 and 2.95 s. `announce-still-*.jpg` is the 1.55 s frame at full size.
- `hud-stamp-3x.png`: the boss-bar stamp at three times its size, with the bubo at his throat.

## Done, against the decision

The brief asks for him "drawn again grim: a dark medieval linocut, nothing cartoonish, in the street, the announcement and the portrait".

- **Street** (`bosses/doctor_meshes.gd`, rewritten):
  - Body:
    - He is stooped: walk bends 8/18/36/58 degrees against 0-30 before.
    - The coat is waxed black, its wings torn unevenly, with bone lining in a few wedges only.
    - A short-hooked hood point droops to his left; a tall one read as a wizard's hat.
    - There is light only on the upper hem of the hood's mouth. Out of its black come two narrow glass slits, with no round eyes.
  - Beak:
    - Longer than his head and black near; past 44 m it turns to the hunter's ink (`INK_FAR`).
    - A bone knife runs down the ridge, a seam is stitched in the hunter's thread, and the tip is stained red.
    - It tapers from a deep root. A beak of even width read as two tusks from the front.
  - What he carries:
    - A knotty crook staff with a censer on a chain. Its swing is posed in each drawing (`staff`, `swing`).
    - Black gloves.
    - Two bottles on a cord.
  - Kept as they were:
    - Every pose name is kept, so the behaviour, the telegraphs, `AIMED` and `SHOWN` are as they were.
    - The poses play at 12 fps as before.
- **Announcement** (`announce/doctor.gd`):
  - The cape of feathers shuts as before. Behind it is a hooded profile, set small enough under the rays that the light outlines the hood.
  - The beak is long and straight-cut, hooked at the tip, in the hunter's ink. Stitches and stains are cut across it.
  - The glints on his glass dwindle to an ember of the hunter's ink, then go out, and one drop falls from the beak.
- **Portrait** (`bosses/portraits.gd`) and **stamp** (`ui/woodcut.gd` STAMPS): he is one black hood in profile with a beak of the hunter's ink. On paper he has a bone ridge, a bone crown, a lit hem and a glint, and no face. The stamp is the portrait scaled (0.42x + 20.16, 0.42y + 18.02).
- No glows, blur, gradients, drop shadows, see-through fills or skeletons.
- Reduced motion was filmed: the drawings are the same.
- Speed is unchanged.
- `--endless-check --seed=43`: ENDLESS_FLOW checks=41 failed=0.

## Numbers, against the art-bosses table

Measured on the previewer sheet of all 26 drawings at 90 px/m. Each share is of the figure's pixels: the rim counts, the page does not. The old drawings were measured the same way from 8e5c44b. The art-bosses table (0.77 black, 0.010 enemy ink, 0.73 unbroken, 3064 triangles) used another counting, so the two columns below are the fair comparison.

| | black | bone in the figure | bone rim | enemy ink | red | largest unbroken black | triangles, most |
|---|---|---|---|---|---|---|---|
| Before | 0.628 | 0.252 | 0.094 | 0.026 | 0.000 | 0.411 | 3107 |
| After | 0.653 | 0.233 | 0.106 | 0.007 | 0.001 | 0.462 | 3020 |

- Enemy ink near is the beak seam, the clasp and the censer's piercings. Far off, the beak, bottles and censer turn to it (INK_FAR).
- The announcement cuts at most 8312 triangles a drawing. Played with the clock running, its worst frame was 16.2 ms (`ANNOUNCE_COST`, `ANNOUNCE_PLAY`).
- Frame cost of the figure was not timed again. The triangle count is lower than before.

## Not done, or weak

- **Head-on beak.** Seen head-on in the walk he still shows two bone lines down the beak, though it tapers now. From the side and three-quarter it reads as a beak.
- **Portrait on the arrival card.** The card that `plates.gd` draws when he arrives was not filmed. It was checked in my previewer (`head.py`, in my scratchpad) and in the engine only through the HUD stamp, which is cut from it.
- **`fight.jpg` shows the old bubo.** It was filmed before I moved the bubo, so the HUD there shows it as a red spot on the hood. `hud-stamp-3x.png` is after the move.
- **The raid probe hangs.** `--raid=doctor` (with or without `--raid-film`, `--ward=60`, `--god`) prints `RAID_OPEN` and then nothing until it times out. The same happens with the old art from 8e5c44b, so this lane did not cause it. The Ward was filmed in the street hunt instead.
- **The bot cannot finish him.** In a plain hunt (`--boss=doctor --boss-poses`) the bot stalls at about 72 infection. His death was filmed with the new `--boss-end`.

## Hooks in other files

- `scripts/modes/endless/bosses/probe.gd` has two new options:
  - `--boss-every=<s>` exposes a picture every s seconds of the hunter's age while he is on screen. Pictures are named `<kind>_<age*10>_<action>.jpg`.
  - `--boss-end=<age>` sets his infection to 100 at that age, so a death can be filmed.
- `scripts/ui/hud_marks.gd`: the bubo's place on the boss stamp is now a small table, with the Doctor at (20, 30), his throat under the beak. At the old (22, 24) it sat on the new hood like a red eye. This is the HUD2 lane's file.
- `.claude/skills/woodcut-art/preview.py`: the previewer's Knife has `BOLD = 1.4`.

## Art needed

None for this lane. The raids handover's request still stands: make the Doctor's raised cape and beak tell apart from a kneeling patient's bowed head under vapour. The new bow drawings are a black hood and beak over the patient. Read in `fight.jpg` (Ward), they hold apart.

## Films, to repeat

```
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 240 -LockWaitSeconds 600 -Arguments @('--endless-probe','--god','--seed=43','--boss=doctor','--boss-rats=150','--boss-crowd=60','--boss-watch=8','--boss-every=1.5','--boss-end=62')
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 3440x1440 -TimeoutSeconds 240 -LockWaitSeconds 600 -Arguments @('--endless-probe','--god','--seed=43','--announce-film=doctor','--announce-times=0.3,0.95,1.55,2.2,2.6,2.95')
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 240 -LockWaitSeconds 600 -Arguments @('--endless-probe','--god','--seed=43','--boss-gallery=doctor','--gallery-tag=x')
python -B .claude/skills/woodcut-art/preview.py doctor all 90 0 out.png
python -B docs/work/modes/endless/playtest4/announce/src/preview.py doctor strip 1280 out.png 0.5
```
