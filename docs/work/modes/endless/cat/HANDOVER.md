# Cat lane: handover

Branch `cat` (worktree `plaag-town`). Opus drew it. The user's words: "The cat model looks very bad, improve it."

## What changed

The cat used to be four shared prey drawings. It is now a woodcut alley cat of its own: 23 drawings cut with the knife, like the Lead Rat, the dog and the crows.

- `scripts/modes/endless/cat_meshes.gd` (new) holds the cat. It has a lean ink body with a deep chest and a tucked loin. Bone cuts follow the form: a spine ridge, a shoulder-blade crescent, three ribs (one missing on the far side) and the haunch. A blunt round head carries big pyramid ears, the left one torn, and two slit eyes. Whiskers are slivers. A long even tail ends in a curl. Red appears only in the open mouth, with bone fangs.
  - Rest: `sit0`, `sit1` (a tail twitch now and then)
  - Moving: `walk0-3`, `stalk0-3` (low, head up, ears forward), `run0-3`
  - The tell before the spring, 0.48 s at 12 drawings a second: `sink` (drops flat, ears go back); `wiggle0` and `wiggle1` (the haunch shiver with the tail lashing); `coil` (hind legs gathered under it)
  - The spring: `leap` (stretched out, claws out) and `reach` (forepaws thrown 1.5 times as far as life, jaw open)
  - Hit and death: `pin` (sits over what it caught); `arch` (struck: back up, hackles and a bottle-brush tail); `dead`
- `prey_figures.gd` cuts the cat from `cat_meshes` with flat tones. The coat is inked at a grey tint so it prints the same black as the Lead Rat; without that it came out brown.
- `prey.gd` adds `_cat_pose()`. It picks the drawing from the cat's existing state and timers: STARTLE wait for the tell, SPRING wait for leap or reach, `hurt` for the arch. After a spring the cat holds `pin` for 0.34 s (`peck`, which only drives the drawing). The carcass is the dead pose. **No gameplay timing, speed, damage or hitbox was changed.**
- Dev filming:
  - `art_film.gd` gains the `catposes` scene: every drawing in a row at four headings, or four drawings close up when the view is under 8 m. It also gains the `cats` scene: two cats hunt the Lead Rat on a clear patch, slowed to a quarter speed through the tell and spring.
  - `town_probe.gd` gains `--town-cats=<n>`, which takes pictures in normal play while a cat stalks, tells or springs on the page.

## How it was checked

- Films at 1920x1080 and 3440x1440, before and after: the pose gallery, close sheets of each pose, the cats hunting, and normal play (`--town-probe --bot --seed=43`).
- `--endless-check` passes on seeds 43 and 57 (`ENDLESS_FLOW checks=41 failed=0`).
- Every rendered film run passed (`PASS endless`).

## Best frames (`films/`)

The five best:

| File | What |
|---|---|
| `films/before_poses_1080.jpg` / `films/after_poses_1080.jpg` | **Before and after**: every drawing at the 11 m view. Before, four brown, dog-like blobs. After, 23 black cats. |
| `films/before_play_1080.jpg` / `films/after_play_1080.jpg` | **Before and after in normal play**: the same seed and the same moment (seed 43, 7.35 s). A stalking cat beside the Lead Rat. |
| `films/after_close_spring_hit_1080.jpg` | Close at 6 m: leap, reach, pin, arch |
| `films/after_close_tell_1080.jpg` | Close at 6 m: sink, wiggle, wiggle, coil (the tell before the spring) |
| `films/after_play_3440.jpg` | Normal play at 3440x1440: a cat stalking and one sitting, beside the townsfolk and hens |

The rest:
- `after_poses_3440` / `before_poses_3440`, and `before_play_3440` (the same moment as `after_play_3440`)
- `after_close_stalk_1080`, `after_close_tell_turned_1080` (a three-quarter heading), `after_close_spring_hit_3440`
- `*_hunt_*_film` contact sheets of two cats hunting the Lead Rat: stalk, tell, spring and landing, at a quarter speed through the strike

## Known issues

- At landing the cat sits on the Lead Rat's spot: gameplay lands it where the rat was predicted to be. Two black figures then overlap for a moment. Moving the landing would change gameplay, so it is left alone.
- When the Lead Rat bites the cat as it lands, `arch` (hurt) takes the drawing over from `pin`, so the pin is seldom seen in play. The arch reads better anyway.
- The rim is the shared ink-shader rim (0.055). Close up at 6 m it shows as an even bone line round the whole cat, a little like a sticker. At play distance it reads as the thin rim the other animals have.
- The red mouth is small and reads only close up or in `reach`.
- At the widest views (34 m and beyond) a cat is a small black stroke with a tail and ears, as the other prey are. The stalk reads as a cat by its ears and tail, not by its legs.
- The woodcut previewer (`preview.py`) has no page pass, so its sheets look cleaner than the game. Judge from the films.
