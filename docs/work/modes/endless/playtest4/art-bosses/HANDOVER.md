# Exterminators, redrawn

The four are cut blocks now, not coloured paper dolls. `before.jpg` is playtest 3. `after_*.jpg` shows each at 13, 34 and 55 m beside the Reaper, the Shrouds and the great rats; `poses_*.jpg` every drawing; `tokens_dogs.jpg` what they leave in the street; `film.jpg` the real fights.

## What there is

- `bosses/knife.gd` the tools, `foundry.gd` cuts every drawing on a worker thread and inks one a frame, `*_meshes.gd` the poses as data, `figure.gd` the old API (`setup`, `pose`, `struck`, `SCALE`). An action nobody drew is the walk.
- `hound.gd` and `hound_meshes.gd` the terriers, over the Terrier's own movement. `marks.gd` and `token_meshes.gd` the trap, bottle, note, block, axe, pipe, lantern and gnawed lantern.
- `portraits.gd` the heads for the plates and the infection bar. `plates.gd` draws from it; `woodcut.gd` STAMPS are cut from it.
- Enemy ink is on the striking edge and one badge. `cuts.gd` is gone.
- Every kind has `entrance`, `rage`, `taunt` (or its own), `flinch` (a drawing, a red rim and a knock), `death` in four drawings, `ward` and `exhausted`.
- `--boss-gallery=executioner,doctor --gallery-tag=x` (gallery.gd) makes the sheets. `python .claude/skills/woodcut-art/preview.py <kind> all` does it without the engine. `--boss-blink` times the same fight with and without the figure.

## Raids

- Set `action` to `ward` while nobody can touch him and `exhausted` when he is spent. The Executioner's `ward` has empty hands, the Rat-catcher holds the lantern out, the Doctor stands in vapour, the Piper plays on one leg.
- `Marks.token()` gives a Node3D. A variable typed Sprite3D in `ward_cast.gd` must become Node3D.
- Lanterns are `Marks.token(target, "lantern", 1.0)` and `Marks.redraw(art, "gnawed")`. The axe token lies flat; spin it with `rotation.y`.

## Hooks in other files

`catcher.gd`, `executioner.gd`, `piper.gd`, `doctor.gd`: `Sprite3D` became `Node3D`. `catcher.gd`: the leash is black. `bosses/probe.gd` and `probe.gd`: gallery and blink. `ui/woodcut.gd`: the four stamps.

## Numbers

| | black | enemy ink | unbroken | triangles, most |
|---|---|---|---|---|
| Executioner | 0.75 | 0.038 | 0.64 | 2820 |
| Plague Doctor | 0.77 | 0.010 | 0.73 | 3064 |
| Rat-catcher | 0.66 | 0.019 | 0.45 | 5983 |
| Piper | 0.60 | 0.034 | 0.45 | 3223 |

Red is under 0.004 everywhere. Measured in the previewer before the last round's fatter rim.

Cost, in one run at 1080p on the RTX 3070, the figure shown and hidden every other second (`--boss-blink`, 300 rats and 200 people at the start): median frame with / without, Executioner 5.89 / 6.22 ms, Rat-catcher 6.03 / 6.41, Piper 5.63 / 5.44, Doctor 5.97 / 6.11. No cost above the noise; the whole run averaged 152 fps. The drawings cost 27 meshes a kind, cut on a thread. With 1000 rats and 400 people held at that number (`--boss-floor`) two runs gave 9 and 33 fps on a machine other lanes were using; GPU time was 2-4 ms, so it is the Crowd and the probe's refilling, but this branch was not compared with its base there. `--endless-check` passes (38 checks) with seed 57; once, seed 43, under load, the arrow patch checks failed (the drawn shaft and Hollow Fangs), which nothing here touches.

## Rounds

1. Cut, and measured offline. Thin cuts printed grey in the engine.
2. Every cut 1.4 times as fat, torn apron, fatter tails and bars. They sit beside the Reaper.
3. The Rat-catcher lost half of what hung on him. The Executioner's hood no longer grins when he dies.
4. The film among the rats: they were black backs on black. They are never turned more than 1.0-1.5 rad from the page now, and the rim is a third fatter. `after_*` and `poses_*` are from round 3, before that rim; `film.jpg` is the last.
5. Filmed again, still backs: the top-level figure had taken its hunter's turn on entering the tree. Fixed for figures and tokens, and filmed a third time.

## Weak

- The Executioner's `block` and `spent` poses fold him into one black lump, and among many rats only his axe tells where he is.
- The Rat-catcher is the busiest of the four and hides his face under the hat when he stoops. At 55 m he is cage and hat.
- Turned from the page the Piper's and the Doctor's blows point to the side of their mark by up to a radian.
- Among rats in the film the Executioner's blow and the Doctor's vapour are half under their own marks.
- Reduced motion (no flinch, no squash, no hop) is in the code and was not filmed. `ward` and `exhausted` are filmed in the gallery only: no raid calls them on this branch.
- The telegraph's hatching is drawn over the figure that makes it (not this lane's).
- The death drawings are four a death, a fifth of a second apart and more; there is room for two more each.

## For the record

I overwrote a sibling lane's `run.ps1` in the shared scratchpad, restored it word for word from its transcript, and keep my files in `art_bosses\` there.
