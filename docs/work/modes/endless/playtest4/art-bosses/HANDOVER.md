# Exterminators, redrawn

The four are cut blocks now, not coloured paper dolls. `before.jpg` is playtest 3. `after_*.jpg` shows each at 34, 55 and 70 m beside the Reaper, the Shrouds and the great rats; `poses_*.jpg` every drawing; `tokens_dogs.jpg` what they leave in the street; `film.jpg` the real fights, `raid_film.jpg` the Wards and the exhaustion in real raids, `reduced_motion.jpg` the same raids with reduced motion and the lowest effects.

## What there is

- `bosses/knife.gd` the tools, `foundry.gd` cuts every drawing on a worker thread and inks one a frame, `*_meshes.gd` the poses as data, `figure.gd` the old API (`setup`, `pose`, `struck`, `SCALE`). An action nobody drew is the walk.
- `hound.gd` and `hound_meshes.gd` the terriers, over the Terrier's own movement. `marks.gd` and `token_meshes.gd` the trap, bottle, note, block, axe, pipe, lantern and gnawed lantern.
- `portraits.gd` the heads for the plates and the infection bar. `plates.gd` draws from it; `woodcut.gd` STAMPS are cut from it.
- Enemy ink is on the striking edge and one badge. `cuts.gd` is gone.
- Every kind has `entrance`, `rage`, `taunt` (or its own), `flinch` (a drawing, a red rim and a knock), `death` in four drawings, `ward` and `exhausted`.
- `--boss-gallery=executioner,doctor --gallery-tag=x` (gallery.gd) makes the sheets. `python .claude/skills/woodcut-art/preview.py <kind> all` does it without the engine. `--boss-blink` times the same fight with and without the figure.

## Two zooms

- Past 22 m of view each figure is printed once more over the finished page (`ink_exterminator_print`, `_print_rim`), so its cuts are never closed by the page's lines and its rim is 3.4 px at any zoom. Past 44 m the tones turn over: areas marked `*_FAR` in `knife.gd` become enemy ink (axe face, beak and flasks, pipe bell and a leg of the hose, cage bars), thin cuts close. Near, the black and the cream are as they were, with a little more green.
- Figures write stencil 2; `vfx_area` and the Church's light leave those pixels alone, so marks lie under him.
- Poses named in a kind's `AIMED` are cut for each quarter and turned true, so the blow points at its mark. Wind-ups are still held within 1.0-1.5 rad of the page.

## Raids

`ward.gd`, `ward_cast.gd` and `hunt.gd` now use the drawn lantern, axe, `ward` and `exhausted`.

## Hooks in other files

`catcher.gd`, `executioner.gd`, `piper.gd`, `doctor.gd`: `Sprite3D` became `Node3D`. `catcher.gd`: the leash is black. `bosses/probe.gd` and `probe.gd`: gallery and blink. `ui/woodcut.gd`: the four stamps. `ward_cast.gd`: the axe is a Node3D turned by `rotation.y`. `ward.gd`: lanterns from `Marks.token`. `hunt.gd`: `raid_pose`. `vfx_area.gdshader`, `church/light.gdshader`: one stencil line. `ink_titan.gdshaderinc`: the rim and print, behind defines.

## Numbers

| | black | enemy ink | unbroken | triangles, most |
|---|---|---|---|---|
| Executioner | 0.75 | 0.038 | 0.64 | 2820 |
| Plague Doctor | 0.77 | 0.010 | 0.73 | 3064 |
| Rat-catcher | 0.66 | 0.019 | 0.45 | 5983 |
| Piper | 0.60 | 0.034 | 0.45 | 3223 |

Red is under 0.004 everywhere. Measured in the previewer in round 3, before the green and the fatter rim.

Cost, in one run at 1080p on the RTX 3070, the figure shown and hidden every other second (`--boss-blink`, 300 rats and 200 people at the start): median frame with / without, Executioner 5.89 / 6.22 ms, Rat-catcher 6.03 / 6.41, Piper 5.63 / 5.44, Doctor 5.97 / 6.11. No cost above the noise; the whole run averaged 152 fps. The drawings cost 27 meshes a kind, cut on a thread. With 1000 rats and 400 people held at that number (`--boss-floor`) two runs gave 9 and 33 fps on a machine other lanes were using; GPU time was 2-4 ms, so it is the Crowd and the probe's refilling, but this branch was not compared with its base there. The far print adds two draws a figure and was not timed again. `--endless-check --seed=43` fails the same 2 of 38 (the drawn shaft, Hollow Fangs) here and on `horde` 953dde2, with the same numbers; seed 57 passes 38.

## Rounds

1. Cut, and measured offline. Thin cuts printed grey in the engine.
2. Every cut 1.4 times as fat, torn apron, fatter tails and bars. They sit beside the Reaper.
3. The Rat-catcher lost half of what hung on him. The Executioner's hood no longer grins when he dies.
4. The film among the rats: they were black backs on black. They are never turned more than 1.0-1.5 rad from the page now, and the rim is a third fatter. 
5. Filmed again, still backs: the top-level figure had taken its hunter's turn on entering the tree. Fixed for figures and tokens, and filmed a third time.
6. Far print, rim in pixels, far green areas, aimed blows, stencil. First too green near; the fills moved to the far zoom.
7. The Executioner's leap, stuck, plant, cast and spent drawn again; half the Rat-catcher's cuts; a bigger cage and five fat tails.
8. Raid films: from 22 to 30 m he was still a lump among rats, so the print begins at 22 m. `raid_film.jpg` is before that, `reduced_motion.jpg` after.

## Weak

- `film.jpg`, and `raid_film.jpg`, are from before the print began at 22 m.
- The Rat-catcher is still the busiest, and his exhausted pose is cage and limbs.
- The raid's own strike turns the page white under reduced motion too (not this lane's), and the HUD badges stand over heads.
- Printed over the page he is over the rats too: a rat that climbs him is under his ink past 22 m.
- The death drawings are four a death, a fifth of a second apart and more.

## For the record

I overwrote a sibling lane's `run.ps1` in the shared scratchpad, restored it word for word from its transcript, and keep my files in `art_bosses\` there.
