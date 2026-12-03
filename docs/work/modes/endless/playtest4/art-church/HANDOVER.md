# The Church, cut again: handover

Branch `playtest4-art-church`. Sheets here: `reliquary.jpg`, `inquisitor.jpg`, `bell-of-saint-roch.jpg`, `archangel.jpg` (left before, right after, stage rows with a Shroud or the Hellmouth below).

## What was made

- All figures are now printed by the page: real inks on `ink_titan` (`CutFigures.ink`), the enemy ink as `EnemyInk.KEY`. The Church's own shaders for figures are gone. That is what makes them stand beside the Hellmouth and the Shroud: same black, same rim, same shadow.
- **Knife** (`knife.gd`): tapered slivers, torn hems, splintered wood, bone. **People** (`people.gd`, `cast.gd`): black cowls with a pointed hood pulled aside, sunk faces, three cuts. **Inquisitor**: a hooked hood that bends to the side, a cross of splintered black wood, colour on the cross's edge and one tongue of cloth. **Reliquary and Bell** (`works.gd`): a coffin-house of bones carried on poles by stooped bearers; a hanging black bell on a leaning cart of mismatched wheels, colour on the lip only.
- **Archangel** (`seraph.gd`, `wings.gd`): one mask, halo of black stones, two scythe-shaped wing masses of nine big feathers with two eyes, the sword as the one huge thing, torn hem when it kneels.
- **Light** (`light.gd`, `shaders/church/light.gdshader`): bare paper inside a torn edge, black strokes driven away from it, gouges running in; black always stays black in it; roofs are only cut. Warning: the same torn edge, colour in its strokes. Judgement: wavy wedges from one point with the town between them.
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

Polygon shares at 34 m (black / bone / grey / enemy ink; largest unbroken black):

| Figure | Black | Bone | Grey | Ink | Unbroken |
|---|---|---|---|---|---|
| Inquisitor | 76 | 11 | 12 | 1.4 | 76 |
| Reliquary | 82 | 7 | 12 | 0.3 | 81 |
| Bell | 86 | 5 | 8 | 1.6 | 85 |
| Archangel | 80 | 10 | 8 | 2.0 | 79 |
| Hellmouth (loved) | 76 | 14 | 11 | 0 | 75 |
| Shroud (loved) | 89 | 8 | 3 | 0 | not measured |

Target 60-80 / 8-20 / under 20 / 1-5 / 40 or more. Reliquary and Bell are blacker and have less bone than the table asks, between the Hellmouth and the Shroud; the Reliquary's ink is below 1 %.

Speed, 1080p uncapped, 1000 rats, crowd about 425, other lanes running:

| Run | Average fps | Median ms | GPU median / p95 ms | Church peak ms |
|---|---|---|---|---|
| Archangel | 75 | 12.9 | 3.2 / 4.4 | 1.39 |
| No Archangel, busier minute | 31 | 24.7 | 3.4 / 12.1 | 2.17 |
| Playtest 3 church, vsync | 60 | - | - / 3.4 | 1.34 |

The frame is CPU-bound by the town and the Colony; the Church's peak is what it was. 90 fps was not shown on this busy machine and must be measured once it is free. The probe's early-street run (`--perf-crowd=400 --perf-adults=220 --profile-1080`) gave 148 to 266 fps per 2 s bar one dip to 88, but with few people in view.

`--endless-check --church-check` passes. Full films of all four fights with their deaths pass; so does `--reduce-motion --effects=reduced`.

## Reproduce

Through `tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -Arguments ...`:
- Stage: `--endless-probe --god --seed=43 --perf-crowd=70 --limit=180 --church-stage=people+inq+reliquary+bell+angel+angel2+light+maw+plates` (13, 34 and 55 m, every pose, loved figures beside).
- Fights: `--endless-probe --seed=43 --church=reliquary,inquisitor,bell,archangel --church-bot --church-rats=250 --god --church-film --limit=560`.

## Weak

- In the black swarm the figures merge with it; the Inquisitor suffers most, the Reliquary's shut doors next.
- The Inquisitor's prayer lays several warnings over each other and the outlines tangle.
- At descent and hover the Archangel's head is often above the page; that is its logic's height and place, not touched.
- Plates are cleaner than the figures; hoods and the Bell still carry an outline (the Archangel's wings are now cut by light).
- The wing feathers of one side nearly mirror the other at rest; only sword and sway break it.
- The stripes over a figure while its death page burns were fixed (`slab` widened) and seen only in stills after.
- `ward` and `exhausted` were filmed on the stage only, not in a real Ward.
- Not filmed at 70 m; 40 px silhouettes were only judged by eye.
