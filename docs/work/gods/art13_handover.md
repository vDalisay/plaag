# Art 13 handover (Opus, 17 December, worktree gods-art, uncommitted)

Evidence is in `builds/art13/`. Each sheet is a before/after pair from rendered takes at a fixed frame rate, with figures cropped at full size or larger. Shares were measured as review.md asks, inside a polygon drawn round the figure (black is L < 62, bone > 175).

## 1. Cerberus hellfire0-2: done
- `bosses/token_meshes.gd` `_hellfire` is redrawn as a comet. It has a round head with three broken enemy-ink strokes on its front edge. One lick peels off above and one below, and three long tongues wave back and close on the line of flight; the middle one is longest, at 1.06 against a head radius of 0.48. One bone heart streams back in three points, and three drops tear off the tongues. The helpers are `_bow` and `_wave`. Size, lean and flight are unchanged.
- An earlier try in this pass read as a paw print (a bone pad and oval toes). I dropped it.
- `elites/stage.gd` `_burn`: hellfire left burning on the ground is turned so its tongues stand up the page. Before, they lay sideways.
- I filmed the fire flying left, up, down and diagonally, and the borrowed Hurl. The tail points back along the flight in every take, and nothing reads as a stem or handle. Sheets: `cerberus_fire_{left,up,down}_before_after.jpg`, `cerberus_fire_after_diagonal_hurl.jpg`.
- Judgement: this reads as thrown fire. The down-page flight is still a flame with its tongues up, which is what a tail behind a ball looks like, but it has no handle.

## 2. Bear fall_up0-3 and eat_up0-1: done
- New drawings in `elites/bear_meshes.gd`, cut turned about like the rush_up ones:
  - `eat_up0`: head down on the meal past its right shoulder, that paw pinning it.
  - `eat_up1`: head wrenched up to its left with a rag in its teeth.
  - `fall_up0`: head thrown back over the hump, jaws open.
  - `fall_up1-3`: it rolls onto its side, spine to the page and legs out.
  - `dead_up` is cut from `fall_up3` (foundry `DEAD`).
- Wiring:
  - `play.gd` has a new row, `eat:eat_up`.
  - `elites.gd` `_eat` sets `move = "eat_up"` when the meal is up the page, using the rush's own `_rush_way` test. `move` is read nowhere else between the meal and the next warning.
  - `stage.gd`: a meal is faced from where the Bear stands. `Figure.back` records the back view, and a Bear felled while it is drawn from behind falls through fall_up and dead_up (`Fallen.up`). `held()` clears the back view.
  - Gallery: `--gallery-poses=`. Playground: dev move `death@<phase>`.
- Sheets: `bear_meal_up_before_after.jpg` (before, side on at the 1.4 clamp), `bear_fall_up_before_after.jpg`, `bear_fall_up_from_rush_after.jpg` (felled in the crouch_up: no flip), `bear_gallery_eat_fall_up_drawings.jpg`.
- Judgement: the meal and the collapse read differently. The meal is low and compact with the head at the side; the collapse rears up, then rolls with the legs out. `fall_up0` alone is close to `eat_up1` in silhouette at gallery size, but in play the hit flash and the roll carry it.

## 3. Bell team hoods: done, one thing left
- `church/people.gd` `pull0-3`: cape is now the Church's black. It was the teal cape, which read as a teal coat.
- `church/bell_meshes.gd`: the team (pull_brace, heave0-1, run0-1, spent) changes from linen and lit to a black cape with no `_lit` planes. Only the ringer is lit now, which keeps him distinct.
- Teal remains only in the small points round the foot of each cone.
- Sheets: `bell_team_before_after.jpg`, `bell_team_run_before_after.jpg`.
- Judgement: before, the four men ran together into one pale heap. Now four bone cones stand apart on black backs. Their black bodies still mass together where they overlap in the two-by-two block; a bone hauling strap across each back would separate them, and is not drawn. Not in scope: the escorts beside the cart are censer priests in teal capes, shared with the other Church fights.

## 4. Bell: done
- `church/works.gd` `_lit_face`: 8 rows instead of 12, with bigger and fewer teeth. The plane is carried in under the arms to the stave and has one cut back into it instead of two. Its far edge is pulled in off the face's edge, so the outside stays black.
- Measured bone share per bell (cart bell 1 / cart bell 2 / split):
  - Before: 42 / 43 / 45 % at 34 m, and 34 / 36 / 34 % at 55 m.
  - After: 46 / 44 / 48 % at 34 m, and 35 / 35 / 36 % at 55 m.
  - Black at 55 m went from 34-40 % to 35-43 %, and grey stayed at 22-25 %.
  - These polygons go round each bell and its cart, so the numbers are not the same measure as the brief's 38 % / 25 %.
- I tried the plane's far edge three times: in as far as 1.36/1.52, which cost bone at 55 m (31-33 %), then between the two. The final value is 1.42/1.59.
- Sheets: `bell_34m_before_after.jpg`, `bell_55m_before_after.jpg` (top is before, bottom is after).
- Judgement: a modest gain, not a large one.
  - Better: the outside edge now stays black on every bell, where before the lit face ran out to the post. The light is one plane with a single cut, not a comb.
  - Unchanged: at 55 m the bone share is about the same as before (about 35 %).
  - Above the band: at 34 m the split bell is 48 % bone, just over 45 %.
  - Not checked: the swing, pop and return were filmed only with an earlier edge value, and not again after the last edit.

## 5. Siege crater and boulder: done
- `trebuchet_meshes.gd`:
  - The crater's thin grey arcs are replaced by `_ledge`: two broad bone ledges round the far wall, the lower one showing past the stone at either side, each with a toothed edge and a black drop under it, plus a broad lit near lip.
  - The boulder is black instead of GREY, with bone facets cut all round it (a third of its faces and half of each cap), so it prints black and cream whichever way it lands.
- Dev: `town_probe.gd` `--town-stone=<s>[:<view>]` lands a stone and holds the view.
- Sheets: `siege_crater_34m_before_after.jpg`, `siege_crater_55m_before_after.jpg`.
- Judgement: the steps read as cream terraces into black at both views, where before they were grey ripples. The stone's thin bone edge lines (the shared figure rim) still print grey at 55 m.

## 6. Mother of Cats pack cat: not done
Not attempted. The time went to items 1 to 5.

## Checks after the last change
All were run headless, and all pass:
- `-Check import`: PASS (12.7 s)
- `-Check run_checks`: PASS (1.4 s)
- `--endless-check --boss-review`: PASS, `BOSS_REVIEW checks=623 failed=0`
- `--endless-check --rites-check --beasts-check`: PASS, `RITES_FLOW checks=19 failed=0`
- `--endless-check --church-check`: PASS, `ENDLESS_CHURCH checks=6 failed=0`
- `--endless-check --seed=43`: PASS, `ENDLESS_FLOW checks=358 failed=0`

## Notes
- Nothing is committed. 14 files are changed under `scripts/modes/endless/`, plus this file.
- Rules, timings and hit areas are unchanged. Only poses are chosen; `move = "eat_up"` changes nothing but the pose row.
- Run folders are deleted. C: has 49 GB free.
- Still to draw:
  - A bone hauling strap across each team man's back.
  - The smaller pack cat.
  - A bolder rim on the boulder for 55 m.

## Opus review (17 December)

- **Sheets:** Opus checked the Cerberus, Bear, Bell team, Bell 55 m and siege crater sheets at full size.
  - The fireball now reads as a comet head with its tongues trailing, in every direction.
  - The up-page fall rolls from the spine and differs from the meal.
  - The team's bone hoods stand apart where the pale cloaks merged.
  - The crater's ledges step down into black.
  - The Bell rim gain at 55 m is small.
- **Owner's call, kept:** the team men are now black figures with a bone hood. The rest of the Church is lit at 35–45 % bone. If the owner wants them lit again, a bone strap across each back would keep them apart.
- **Fix:** when the up-page meal ends, `move` is reset to "" (`elites.gd` `tick`). Until the next warning, a contact or cause name then reads as at 3f7b1759 rather than as `bear_eat_up`.