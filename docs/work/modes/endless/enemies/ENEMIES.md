# Enemies: the Knight, the crows and the Anointed's mark

Opus art lane, branch `enemies` (from `horde` at edd1543), 2026-12-05.

The user said the Knight did not read as medieval and should be simpler. They also said the crows' attack from the sky looked bad: a crow should dive from height to the ground, large to small, with a red outline. The brief added a third task: the Anointed's stand-in doubled outline needed a proper mark. Every pose, attack and timing is unchanged. Only the drawing changed, plus the size a crow is drawn at as it flies.

## What changed

**The Knight** (`scripts/modes/endless/elites/knight_meshes.gd`)
- Plainly a crusader, in few bold shapes:
  - A great helm, a black pot with its top only just rounded, shut at both ends.
    - One bone strap round the brow and one down the face make a cross. The sight is the black under its arms.
    - Three breaths on one cheek, and one light down one side.
    - The strap stops short of the helm's edges, or from above it cuts the crown off like a lid.
    - The pot is built from rings round the head's own axes (`_pot()`), not with `Block.tube`. A near-upright tube takes each ring's turn from up or from right, whichever lies further from its run. On a pot that leans a little, neighbouring rings turned against each other, their faces folded, and the bone rim showed through as a ring round the crown. Any other near-upright tube with many sides may do the same.
  - A black surcoat with one bone cross pattée on the chest and another on the back. The hem is ragged, in strips, with two folds and a sword belt.
  - A kite shield: black with a bone cross and a boss in the enemy's ink. It prints in the enemy's ink from far off, as the old shield did, as its one badge. Planting it throws dirt.
  - A long sword: a wheel pommel, a straight guard, both edges of the blade in the enemy's ink and a bone fuller.
- The horned helmet, the spiked shield and the belt rope are gone.
- The same twenty drawings, under the same names, with the same timing (`play.gd` untouched for the Knight).
- At most 1997 triangles a drawing (was 2548).

**The Anointed's mark** (`elites/anoint.gd`, `play.gd`, `foundry.gd`, `stage.gd`, `parts.gd`)
- The mark is a glory about the head, as a woodcut prints a saint's:
  - Ten black rays, five long and straight between five short and wavering, never even.
  - They carry the figure's own bone rim.
  - It lies on any drawing of any of the eight Elites, wherever `Parts.head_at` put the head. `parts.gd` now keeps the body and head on the drawing (`set_meta(&"body")`) so the glory can find them.
  - Its size is set per kind, so it clears the broad hats (Miller and Midwife 1.5, Sexton 1.0, the rest 1.1-1.15).
- The tell for the borrowed attack:
  - While an Anointed gives its warning, the glory flares: the long rays grow 1.5 times longer and their outer halves turn the enemy's ink.
  - When the other kind's blow falls, the Anointed shows its own blow, flared, for 0.25 s, then its own follow-through with the glory on (`Play.borrowed()`). Which kind is acting is recorded at the warning.
  - Its own blows show the plain glory.
- The fallen lose the glory, and the green line as before.
- `Foundry.bless(kind)` cuts an Anointed's set ("pose+a" and "pose+r", `Play.anointed()`) on the worker thread after the kind's plain set. `stage.gd` falls back to the plain drawing until it is ready.
- The doubled outline is gone: `stage.gd` no longer sets `edged` 2, and `shaders/ink/enemy_edge.gdshaderinc` no longer doubles the line for it.

**The crows' red line** (`shaders/ink/colony_mask.gdshader`, `shaders/ink/colony_line.gdshader`, `scripts/style/colony_line.gd`)
- The Lead Rat's line language is used on the Colony's crows:
  - Red hugs the black, with a bone hair outside it.
  - Six offset copies of each ring.
  - The line opens round the Lead as the Lead's line does.
- The crows write stencil 8 and the line draws only outside it. A flock that overlaps gets one line round the merged shape, not a line through every bird.
- Widths:
  - Murder: red 2.8 px, bone 1.2 px.
  - Great Crow: red 3.2 px, bone 1.4 px.
  - For comparison, the Lead's line is 3.6 px and the green enemy edge 2.0 px.
- The crows' own bone rims are off (rim 0), so there is no double rim.
- `murder.gd` and `great_crow.gd` hang the line on their pools.

**The stoop** (`scripts/modes/endless/murder.gd`)
- The wheeling flock is drawn smaller the more crows there are: 1.85 at six or fewer, down to 1.4 at the full 28 (`circle_scale()`).
- A stooping crow first climbs for the first 18 % of its stoop to the top of the sky (`HIGH_SCALE` 2.2), larger than the flock it leaves. It then shrinks through the whole drop to true size as it meets its shadow (`stoop_scale()`), so the large-to-small dive reads against a smaller flock.
- Only six wheeling crows cast a shadow. Divers always do.
- The Great Crow's court uses the same pools and line. The Great Crow's own sizes are unchanged.
- `crow_dive_film.gd` tracks a stooping bird and takes its high frame once it has climbed. It now also checks that the stooper is drawn larger than the flock, and reports the flock's size (`circle`).

## Films (`films/`)

`before_*` were taken with the old art and `after_*` from the same film with the new art, at 1920x1080 and 3440x1440 (`*_sheet.jpg` is a contact sheet of four moments).

| Subject | Films |
|---|---|
| Knight close up (warning poses and strike) | `*_knight_close`, `*_knight_all_poses` (every drawing), `*_knight_far` (as printed from 34 m and wider) |
| Knight at 13 m beside an Anointed Miller and the Reaper | `*_knight_warning_13m`, `*_knight_strike_13m` |
| Knight in play | `*_knight_in_play_warning`, `*_knight_in_play_strike` (the wall) |
| Anointed with the second attack | `*_anointed_miller_{warning,strike}_as_knight`, `*_anointed_sexton_{warning,strike}_as_butcher`, `*_anointed_midwife_{warning,strike}_as_torchbearer` (before: the doubled outline) |
| The glory on every drawing | `after_1080_anointed_miller_close`, `after_1080_anointed_sexton_all_poses`, `after_1080_anointed_midwife_close` (the last poses on each sheet are the flared ones) |
| Crows, a small flock | `*_crows_6_{high,mid_dive,landed,sheet}` |
| Crows, the full flock | `*_crows_28_{high,mid_dive,landed,sheet}` |
| The awakened flock of 28 round the crowd | `*_awake_flock_{high,mid_dive,landed}` (`--crow-awake=2`) |

The most telling:
- `after_1080_knight_close.jpg` against `before_1080_knight_close.jpg`: the great helm, the cross and the kite shield in place of the horns and the spiked shield.
- `after_1080_knight_strike_13m.jpg`: the Knight's thrust at the game's own 13 m view, beside the flared Anointed Miller.
- `after_1080_anointed_miller_warning_as_knight.jpg` against `before_1080_anointed_miller_warning_as_knight.jpg`: the flared glory in place of the doubled line.
- `after_1080_awake_flock_mid_dive.jpg` against `before_1080_awake_flock_mid_dive.jpg`: 28 crows, smaller and red-lined, no longer a black blanket over the crowd.
- `after_1080_crows_28_high.jpg`: the stooper at the top of its climb, twice the size of the wheeling flock.

The first two frames of the after `*_crows_28_sheet` (and `after_*_crows_28_high`) fall during the gorging mouth. That is a game state the seed reached at that moment, not part of this work. The Midwife's fight ran shorter in the after film at 1080, so her borrowed attack is at a different frame number than in the before film. It is the same moment of the fight.

## Checks

- `--crow-dive-film --crow-big-flock`:
  - 1080 and 3440: ok and big_ok.
  - High 2.2, mid 1.68-1.75, landed 1.02-1.03.
  - The flock is drawn at 1.85 (6 birds) and 1.4 (28 birds).
- `--crow-awake=2 --crow-dive-film`: ok.
- `--elite-gallery=sheets,beside,films` with the Knight and three Anointed (Miller as Knight, Sexton as Butcher, Midwife as Torchbearer):
  - It cut 145 drawings in 1.1 s; no script errors.
  - Each Anointed cast both its own and the borrowed attack (casts=2).
- `--endless-check`: 45 checks, 0 failed on seed 43; 45 checks, 0 failed on seed 57.
- Quick suite: 18 checks, 0 failures.

## Weak spots

- **Knight from above:** the top of the helm shows as a rounded black crown, so the helm reads as a pot more than as a profile helm. The cross on the surcoat sits under the head in most drawings and shows as a T.
- **Other near-upright tubes:** the twist that put a lid on the helm (see the Knight above) can show on any `Block.tube` that runs close to upright with many sides. Only the Knight's helm was rebuilt.
- **Knight's arms:** they carry the shared `Parts.arms` gouges, which are busier than the rest of the figure.
- **Crows' red in feather notches:** the six offset copies fill notches narrower than about twice the line, so the red shows between flight feathers as well as round them. It reads as red-trimmed feathers more than as a strictly thin outline.
- **Bone hair on crows:** it hardly shows on the pale page. It is there for the dark ground, roofs and the river.
- **Red share:** with 28 crows the red line is a large share of red on the screen. Red is the Colony's, and the crows are the Colony's, but the full flock is loud.
- **The big flock still bunches:** where the flock meets the crowd, the birds bunch into one red-lined mass. That mass is smaller than before.
- **The Midwife's glory:** it competes with her winged bonnet, so the glory reads less cleanly on her than on the others.
- **The flared glory at 13 m:** it is large and its enemy-ink ends are a few per cent of the figure, more than the 1-5 % trim rule likes. It is on screen for a warning and a quarter second only.
- **Memory:** an Anointed doubles its kind's drawings, about 21 more drawings or 4.4 MB of vertices per blessed kind. They are cut on the worker thread. Until they are ready, the plain drawing stands in, so the glory can be missing for the first moments of a fight.
- **Size in the street:** the full-frame Elite films show the Elites as large and see-through near the camera. This is unchanged from before and was left alone.

## Re-running

```
pwsh -NoProfile -Command "& ./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 600 -LockWaitSeconds 600 -Arguments @('--endless-probe','--god','--seed=43','--start-at=70','--elite-gallery=sheets,beside,films','--gallery-kinds=Knight','--gallery-anointed=Miller:Knight,Sexton:Butcher,Midwife:Torchbearer','--gallery-view=13')"
pwsh -NoProfile -Command "& ./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 400 -LockWaitSeconds 600 -Arguments @('--endless-probe','--god','--seed=43','--crow-dive-film','--crow-big-flock')"
pwsh -NoProfile -Command "& ./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 400 -LockWaitSeconds 600 -Arguments @('--endless-probe','--god','--seed=43','--crow-awake=2','--crow-dive-film')"
```
