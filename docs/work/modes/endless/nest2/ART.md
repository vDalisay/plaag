# Nest art: icons, ground, focus, purchases, tunnel rats

Opus art lane, branch `nest-art` (from `horde` at 1ee6cb2), 2026-12-05.

The user asked for:
- much better icons in the Nest;
- a clearer hover;
- a short animation when a perk is bought: the rats dig the route to the chamber, and the chamber's hole animates as it opens;
- tunnel rats that look like rats, not ants.

The Nest's behaviour, prices and layout rules (ZOOM.md) are unchanged.

## What changed

**Eighteen icons** (`src/icons.py`, pieces `i_<id>` in `scripts/ui/nest/nest_cuts.gd`)
- Each is one bold black mass, a few long bone slivers along its form, and red in one or two places. Bone things have an ink rim. Each reads by its outline in all four chamber states: bought (black on bone), buyable (bone rim in the dark), too dear (grey) and locked (dark).
- What each one shows:

  | Boost | Icon |
  |---|---|
  | Might | a rat's head from the front, its incisors long and bloodied |
  | Area | a running rat in black rings and a red outer ring |
  | Duration | a tallow stub, wax pooled, a tall red flame |
  | Cooldown | a bone hourglass, the sand nearly through, one red grain |
  | Amount | two rats sitting up, the second rimmed in red |
  | Max Health | a ribcage with one extra rib in red |
  | Move Speed | a rat at full stretch, the air cut behind it |
  | Armour | a shield of scale plates with three claw scores raked across it, red at the rim |
  | Recovery | a hide pegged out on four bone pegs, its red gash stitched shut in bone |
  | Magnet | a rat's fore half sniffing, three Blight drops falling in to its nose |
  | Growth | three Blight drops, small to heavy, the last ringed with swell |
  | Greed | a heap of bones, the top one gleaming |
  | Reroll | a hand of three Perk leaves fanned and thrown back |
  | Banish | a Perk leaf burning from its corner, red fire with a bone heart |
  | Skip | a rat leaping over a leaf lying flat |
  | Luck | two bone dice, one tumbling with its single red pip |
  | Curse | a town door barred with the plague's red cross |
  | Revival | a rat breaking up out of the ground beside a bone grave cross |

- The page's stand-in map (`ICONS` in `nest_page.gd`) and the old icon motifs in `nest2.py` are gone. The bone mark beside the Bones held is kept.

**Ground** (`src/nest2.py`)
- The 18 chambers have new places under their new ids:
  - the Larder has 3 (Magnet high on the far left);
  - the Brood has 5;
  - the Throne has 4;
  - the Bone Heap has 4;
  - the Ossuary has 2.
- The five unused clearings are gone, since clearings now come only from the 18 nodes and their tunnels.
- `tunnel_points` takes a `lift` for the long root tunnels (Magnet 14, Curse 40, Reroll 6). The random bend is narrowed to ±0.12 of the length.
- Layout check:
  - The Larder's tunnel passes 107 units from Might's centre (its clearing is 54.5).
  - No tunnel comes within the chamber radius + 20 of a chamber other than its own two.
  - No two tunnels cross, and no two chambers are closer than 93.
  - Everything sits inside x −459..433 and y ≤ 705, within ZOOM.md's pan bounds.

**Focus / hover** (`nest_page.gd`: `light`, `_draw_rooms`, `_draw_tunnels`)
- A focused chamber, whether hovered, reached by keys or reached by pad, lifts over two drawings (×1.04, then ×1.08 and up 2.4 units) and holds.
- Its knife edge brightens, depending on its state:
  - bought: a broken bone ring is cut round the hollow;
  - buyable: the rim cuts wider (5.0 from 3.4) and the icon prints a tone up (full bone);
  - too dear: the grey rim turns dim bone and the icon goes a tone up;
  - locked: a grey edge appears where the hollow will be, and the icon goes a tone up.
- The way from the hub to it shows:
  - dug tunnels on it are wider and flecked with bone at their lips;
  - scratched tunnels on it are cut in bone instead of grey;
  - locked tunnels on it are dashed in grey instead of the faint line.
- The red claw and the words on the left are as before. There are no glows, boxes or new words.

**Purchases** (`nest_page.gd`: `bought`, `_dug`, `_opening`, `_scratched`, `_draw_life`, `_chips`, `_cracks`, `_chunks`)
- A first rank takes 17 drawings at 12 a second (about 1.4 s):
  - **Dig, 8 drawings.** Three rats cut the tunnel open from the parent chamber in stepped lengths (`DIG_F` 8 % … 100 %). The first rat uses the two dig drawings and the other two gallop. Earth is flung back past them: bone crumbs over the dark, black crumbs over the floor. The scratch marks ahead of the face stay until it reaches them.
  - **Opening, 6 drawings.**
    1. The earth over the chamber cracks into five bone splits, and the chamber is struck at 1.05.
    2. The earth lies split in five wedges over the bone hollow.
    3. to 5. The wedges, now bone-edged, are thrown out and fall, smaller each drawing.
    - Meanwhile the icon settles at 1.18, 0.94, 1.02 and 1.0, and the new red tally is cut long for two drawings.
  - **Scratch, 3 drawings.** The chamber's own tunnels are scratched out.
- A later rank takes 8 drawings: a run of three rats sprints in over 5, then the chamber jolts (1.16, 0.95, 1.0) and the new tally is cut long.
- Reduced motion cuts straight to the end state, with no rats, jolts or lifts in motion. All of this is drawing only, and input is free at once.

**Tunnel rats** (`icons.py` `GALLOP`/`DIG`/`tunnel_rat`, pieces `trun0-3` and `tdig0-1`)
- They are cut on the Colony Adult's build in profile:
  - a full loin, a narrow waist and a pointed snout;
  - a round ear with a bone crescent and a slit, and a red eye;
  - raked bone slivers on the back and flanks;
  - a thin, long tail and short tucked legs.
- Four gallop drawings (reach, land, gather, push) and two dig drawings. They are printed at full tone with a bone rim (the old stand-in was a dark silhouette).
- At `RAT_S` 0.19 a rat is 19 tree units from rump to nose: about 50 px at 1920x1080 and 66 px at 3440x1440. `_rat_at()` draws every rat.

**Film** (`nest_film.gd`, `--nest-film`)
- `_art()` films the following:
  - the whole warren (part, full, empty);
  - each branch at the game's zoom;
  - hovers on greed (buyable), growth (bought), cooldown (buyable, deep) and amount (locked), each at drawings 0, 2 and held;
  - a first rank (Banish) every drawing;
  - a later rank (Growth);
  - an opening close at a 2.2 lens (Greed);
  - the tunnel rats close at a 3.0 lens on the Larder's tunnel (`page.rat_spot()` finds a rat);
  - the shaft at the game's zoom.
- `_drawings()` now saves the drawing showing at the moment of purchase first.

**Also:**
- `nest_art.gd`'s header now names the right generator.
- STATS.md and ZOOM.md's "Art needed" notes say these are done.
- A Nest row was added to the recipes table in `docs/guidance/woodcut-animation.md`.

## Films (`films_art/`)

`before_*` were taken with the old art and `after_*` with the new, both from the same `--nest-film --seed=43` at 1920x1080 and 3440x1440. Frames are named after the film's shots:

| Files | What they show |
|---|---|
| `*_00_whole_part`, `*_01_whole_full`, `*_02_whole_empty` | the warren at a fit lens |
| `*_1N_branch_*` | each branch |
| `*_2N_hover_*_9` | the held hovers |
| `*_buy_sheet` | the first rank, drawings 0-20 |
| `*_open_sheet` | the opening close |
| `*_rank_sheet` | a later rank |
| `*_hover_sheet` | each hover at drawings 0, 2 and held |
| `*_rats_close_sheet` | six drawings of tunnel rats close |
| `*_60_rats_*`, `*_61_rats_game_01` | single rat frames, close and at the game's zoom |

Also in the folder:
- `after_1080_buy_00` … `_20`: the purchase at full size, every drawing.
- `after_1080_reduced_buy_sheet`: the plain cut in reduced motion.
- `icons_sheet.jpg`: every icon large and in its four states at the Nest's size on 1080 and 1440 (from `python -B src/icons.py OUT.png`).

The before and after sheets of the purchase and opening use the same crop. The old layout put the chambers in slightly different places, so the before crops are off-centre.

The most telling:
- `after_1080_01_whole_full.jpg`: all 18 icons at once (compare `before_1080_01_whole_full.jpg`).
- `after_1080_buy_sheet.jpg`: the dig and the opening, drawing by drawing (compare `before_1080_buy_sheet.jpg`).
- `after_1080_open_sheet.jpg`: cracks, the split lid, the thrown chunks and the settle, close.
- `after_1080_hover_sheet.jpg`: the four kinds of focus and the way from the hub (compare `before_1080_hover_sheet.jpg`).
- `after_1080_rats_close_sheet.jpg`: the new tunnel rats (compare `before_1080_rats_close_sheet.jpg`, the ant-like stand-in).

## Checks

- `--nest-film`:
  - 1920x1080: ok, 81 s. Purchase filmed over 679 ms; NEST_FRAME p95 6.30 ms (before 8.18), draw p50 0.15 ms (before 0.13).
  - 3440x1440: ok, 83 s. NEST_FRAME p95 6.17 ms (before 6.18); art printed in 685-722 ms (before 749-976).
- `--nest-film=reduced` (1080): ok.
- `--nest-pan-film`: ok at 1920x1080 and at 3440x1440. All of ZOOM.md's drag, keys, wheel, stick, focus, clipping, purchase glide and reopen checks pass on the new layout.
- `--endless-check`: 45 checks, 0 failed on seed 43; 45 checks, 0 failed on seed 57.
- Quick suite: 18 checks, 0 failures.

## Weak spots

- **Magnet** reads as "a rat sniffing drops", but less at a glance than the others: the fore half is a big black wedge cut off round. The drops' wakes run past the hollow onto the dark.
- **Recovery's** pegged hide could be taken for a net or a hammock. The stitched red gash carries it.
- **Area** is the busiest icon. At the game's zoom its rings and red arcs lead, and the rat is small.
- **Revival's** rat comes out low and long, with a small head. The bone cross and the clods say "grave".
- **Icons that overrun the hollow.** Magnet's drops, Growth's big drop, Revival's ground and Armour's scores reach past the hollow's edge. Their bone rim carries them over the dark.
- **Locked icons** (dim 3) are very faint, as before, for example Luck and Amount in the part-bought Nest. Focus lifts them a tone.
- **Rats on steep tunnels.** On the Throne's short, nearly vertical tunnel and in the shaft, rats turn almost upright and read less as rats. Their bone rim also merges with the bone floor, so they read by their black body.
- **Where a dig starts.**
  - The parent's rank tallies sit over the start of its child tunnels (as before). The first dig drawing (8 %) hides under them.
  - For the long root tunnels (Magnet, Curse), the hub is out of view when the purchase glide centres the chamber, so the dig is first seen part way.
- **Chunk edges.** The thrown chunks' bone edge is the wedge scaled by 1.16, not a true outline. On narrow wedges it is uneven.
- **Rims.** The focus rim and ring are only broken in two gaps, so they come close to an even outline at the 2.2 lens.
- **Openings repeat.** Every chamber opens the same way: five wedges, jittered per chamber.
- **Fit lens.** The ground's clearings show only faintly there, as before. The strata run close to the chambers.
- **Headless runs** do not draw, so only the films check the drawing.

## Re-running

```
python -B docs/work/modes/endless/nest2/src/icons.py OUT.png      # the icon sheet
python -B docs/work/modes/endless/nest2/src/nest2.py              # writes scripts/ui/nest/nest_cuts.gd
pwsh -NoProfile -Command "& ./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 600 -LockWaitSeconds 600 -Arguments @('--endless-probe','--nest-film','--seed=43')"
```

Use `--nest-film=reduced` for reduced motion, and `--nest-pan-film` for the pan checks.
