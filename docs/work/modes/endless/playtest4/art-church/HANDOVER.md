# The Church, cut again: handover

Branch `playtest4-art-church`. Sheets here: `reliquary.jpg`, `inquisitor.jpg`, `bell-of-saint-roch.jpg`, `archangel.jpg` (before / first redraw / now in a 1000-rat swarm, then 34, 55 and 70 m, then Ward and exhausted).

## Second pass, after the user saw the sheets

- **Light**: every ability is pure white with the bright enemy green in edge and cuts, in the torn form; warnings are a green outline with a white hairline and sparse strokes, lanes have whole edges and one centre line that thickens with time (`shaders/church/light.gdshader`). Spears and falling feathers are white and green. Light falls behind the whole lifted Archangel (`slab` now tests the lifted drawing).
- **Archangel**: bone wings in four rows with black only in the cuts and in a second, black pair behind; three more small pairs of pieces as before; 17 eyes in the wide wings and more on the small ones and on the wheel (`Wings.eyes`, `_eye`, `iris`): they open in turn, blink, look at the Lead Rat and shut when a bite goes in. Fair mask, wheel of eyes with a green inside, two thin hoops, white gown, claws, long limbs, a mouth under the mask in the last phase (`maw0`, `maw1`). Wing poses `WIDE`, bones, span, hit shapes and timings untouched; the small veil poses changed so the face shows. Head and halo stay on the page (`_sink_to_page`).
- **Plates**: the Bell from below with its dead and its ringers; Archangel in three drawings; win page; stamp `archangel`.
- **People and engines**: priests' capes, the Inquisitor's cross and hood, the Reliquary's fringe and skulls, the Bell's lip are one big shape of ink or bone each; rims grow with the zoom (`Cast.zoom`).
- Scratch merge with `playtest4-raids` (c59fbb2) was clean; Ward and exhausted filmed there for all four, then the scratch branch was deleted. The second-pass `bearing()` uses (eyes open in a Ward, wings down when spent) came after that film.

## What was made

- All figures are now printed by the page: real inks on `ink_titan` (`CutFigures.ink`), the enemy ink as `EnemyInk.KEY`. The Church's own shaders for figures are gone. That is what makes them stand beside the Hellmouth and the Shroud: same black, same rim, same shadow.
- **Knife** (`knife.gd`): tapered slivers, torn hems, splintered wood, bone. **People** (`people.gd`, `cast.gd`): black cowls with a pointed hood pulled aside, sunk faces, three cuts. **Inquisitor**: a hooked hood that bends to the side, a cross of splintered black wood, colour on the cross's edge and one tongue of cloth. **Reliquary and Bell** (`works.gd`): a coffin-house of bones carried on poles by stooped bearers; a hanging black bell on a leaning cart of mismatched wheels, colour on the lip only.
- Archangel and light: see the second pass.
- Plates, win page and stamps (`plate_art.gd`, `scripts/ui/woodcut.gd`).
- Skill: lessons added to `figures.md` and `effects.md` of woodcut-art.

## Poses for the RAIDS lane

`ward` and `exhausted` exist for the Inquisitor, the Reliquary, the Bell and the Archangel. `encounter.gd` `bearing()` reads `get("raid")` with `active` and `exhausted` if they exist, and answers "ward", "exhausted" or "". Unknown states and cast keys fall back to the standing pose. If RAIDS names those fields otherwise, only `bearing()` changes.

Merge notes:
- `bosses/ward.gd`: the HUD stamp `"bell_1"` should become `"bell_roch"`.
- Cast keys `kneel`, `bear0`, `candle0` that Ward uses are kept.
- `archangel.gd`: keep the `light.behind(plane, ...)` line (light falls behind it) and `_draw_mask`.
- `schedule.gd`: keep RAIDS' throttle in `_draw_left`; mine are the shadow flag of the pools (`_blocks[key].throws`), the mask in the flat list, the unseen stamp `bell_roch`.

Hooks in files of others: `scripts/modes/endless/probe.gd` (four lines, `--church-stage=`), `scripts/ui/woodcut.gd` (stamps reliquary, inquisitor, archangel redrawn; `bell_roch` new; `bell_1` kept).

## Numbers

First redraw, before the second pass: polygon shares at 34 m (black / bone / grey / enemy ink; largest unbroken black):

| Figure | Black | Bone | Grey | Ink | Unbroken |
|---|---|---|---|---|---|
| Inquisitor | 76 | 11 | 12 | 1.4 | 76 |
| Reliquary | 82 | 7 | 12 | 0.3 | 81 |
| Bell | 86 | 5 | 8 | 1.6 | 85 |
| Archangel | 80 | 10 | 8 | 2.0 | 79 |
| Hellmouth (loved) | 76 | 14 | 11 | 0 | 75 |
| Shroud (loved) | 89 | 8 | 3 | 0 | not measured |

Target 60-80 / 8-20 / under 20 / 1-5 / 40 or more. Reliquary and Bell are blacker and have less bone than the table asks, between the Hellmouth and the Shroud; the Reliquary's ink is below 1 %.

Speed, second pass, 1080p uncapped, Archangel with 1000 rats and a crowd of 425: 100.5 fps average, median 10.4 ms, p95 15.9 ms, GPU median 2.9 / p95 3.5 ms, Church peak 2.9 ms (its twelve drawings a second; was 1.4).

`--endless-check --church-check` passes. Films of all four fights with 1000 rats pass. `--reduce-motion --effects=reduced` was run on the first redraw only.

## Reproduce

Through `tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -Arguments ...`:
- Stage: `--endless-probe --god --seed=43 --perf-crowd=70 --limit=180 --church-stage=people+inq+reliquary+bell+angel+angel2+light+maw+plates` (13, 34 and 55 m, every pose, loved figures beside).
- Fights: `--endless-probe --seed=43 --church=reliquary,inquisitor,bell,archangel --church-bot --church-rats=250 --god --church-film --limit=560`.

## Weak

- The people at 70 m are green and bone flecks, not people; the Bell's frame is lost there and only its lip reads.
- Where three or more warnings overlap, the outlines cross each other; the centre lines stay countable.
- The Lead Rat's hatched window (`ink_titan`) opens a hole in the Archangel's gown whenever he is under her.
- On her knees in the last opening the split mask and the mouth are dark and small; the mouth shows best in the plate.
- Judgement's warning is straight, regular hatching.
- A lighted roof may miss its cuts if it is higher than 9 m (`slab`).
- Kneeling among the rats her lower half is buried by them.
