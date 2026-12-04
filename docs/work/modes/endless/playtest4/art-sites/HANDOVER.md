# Quest sites and movement: the drawings

Branch `playtest4-art-sites`, with playtest4-rites merged up to 904516f. Drawings only: timings, areas, entry and landing places are the Rites lane's, untouched.

## What was cut

- **Landmarks**, five, each a thing you know from its outline: Brood a heaped cradle with a red-eyed litter in it, Carrion a cart of the dead under a skull, Contagion a doctor's mask, Frenzy a wolf-toothed pit with red gashes, Glutton a bread oven that is a mouth. All have stakes with teal flags that go down during the quest, heaped, failed and fallen states, and a ruin.
- **Rat Altar**: crooked stone, red bowl, candles that light or go out; the procession's offerings wear bone veils and carry candles, with an `offering` stamp over each.
- **Plague Bonfire**: a wicker man, flames in three heights, then ash.
- **Gallows**: a tall frame; bodies with bone sacks on the front beam, empty, falling, fallen.
- **Trophies**: worn hides on the people that carry them.
- **Yards**: Landmark palings, Altar teeth, Bonfire flames, Gallows rope. The done share is red, clockwise; a left yard is trampled.
- **Reward**: the board's block, inked and raised between two hands.
- **Six moves**: emblems, ready marks by the crown, eight poses of the Lead Rat, three of the pack, and what each throws up.

## Where

New: `scripts/modes/endless/site_meshes.gd`, `site_art.gd`, `site_plates.gd`, `site_cuts.gd` (generated), `move_meshes.gd`, `movement_art.gd`, `tests/rites_art_film.gd`, `docs/work/modes/endless/picker/src/moves.py` and `boards.py`. Copied byte for byte from playtest4-art-bosses: `bosses/knife.gd`, `shaders/ink/ink_titan_flat.gdshader` (keep one at the merge).

Hooks in other files:

- `rites.gd`: pools and drawing go through `art`; the old site drawings are gone. Pools `leaper0-2`. `hide_empty_pools` kept from the Rites lane.
- `rite_sign.gd`, `rite_meshes.gd`, `rite_marks.gd`: boards from `SiteCuts`, pole and broken board kept, `offering` stamp.
- `movement.gd`: emblem names, `art`, ready stamp. Burrow's end prints `endless_crater` at the same reach instead of `endless_rupture`, which hid the burst. The one conflict with 904516f was the ready stamp against its placeholder arrow; the stamp stays.
- `lead_figure.gd`: eight poses and the pose hook. `cut_figures.gd`: `holds`, `restart`.
- `vfx_areas.gd` / `vfx_area.gdshader`: `Kind.YARD`.
- `picker_emblems.gd`, `picker_cuts.gd`, `woodcut.gd`: emblems and stamps. `check_flow.gd`: `--site-film`.

## Films

Runner, Endless check, `-Rendered -Resolution 1920x1080` (or 3440x1440) with `--endless-check --site-film --seed=43`, and `--film-of=brood,altar,gallows,trophy,scurry,leap`, `--film-view=34,70,15`, `--calm`. Every state is set by hand, so a film proves a drawing and no behaviour.

@@SHEETS@@

## Rounds

1. First film: flames and hanging bodies were lost behind roofs and in black; the dash streak was a smear; the Swing's tail lagged the rat. Flames lifted and enlarged, bodies moved to the front beam with bone heads, streak recut, tail redrawn every frame.
2. Second: Frenzy, Carrion and Brood were one black lump from 70 m; Burrow's burst was under the impact star. Eyes, teeth and a skull cut big; crater print.
3. Third: all eight sites read at 70, 34 and 15 m. The veils had gone missing at the hand-off and came back. Rooftop Run and Pack Leap were the weakest.
4. @@ROUND4@@

## Cost

- Triangles: 76 to 2,500 a drawing. Site drawings are cut on a worker and inked one a frame; empty pools are hidden.
- Frames: @@COST@@
- Not measured: ink and colour share per screen by count, and a 90 fps late street (the Rites lane's own measurements are below that before this art).

## Weak spots

@@WEAK@@
