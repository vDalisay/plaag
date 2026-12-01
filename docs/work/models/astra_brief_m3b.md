# Astra brief M3b: the townsfolk

You are modelling for Plaag, a Godot 4.6 game at C:\Users\Home\Documents\plaag, with Blender 4.4
headless (`C:/Program Files/Blender Foundation/Blender 4.4/blender.exe --background
--python-exit-code 1 --python <script>`). Every asset comes from a generator script in
`tools/blender/` so it can be rebuilt.

## Read first (required)

1. `docs/dev/ink_model_contract.md`: palette, material naming, line-art textures, budgets and
   export. Follow it exactly.
2. `Assets/characters/README.md` and `tools/blender/character.py`, `peasant_man.py`,
   `peasant_woman.py` and `guard.py`. **Build every townsperson on the existing human rig, with the
   same bone names (including `Arm-1`, `Arm1`, `Grip1`, `Grip-1`, `Head`), the same height
   (about 2.7 m) and the same origin and facing.** Gameplay code (flee pose, sockets, hit timing)
   depends on them. You may import from `character.py`, but **do not edit it**; another agent is
   working in parallel. Put new shared helpers in `tools/blender/ink_folk.py`.
3. The concept sheets in `docs/concept/` are the target look: `F01_townsfolk.webp`,
   `F02_catchers_and_watchmen.webp`, `A01_baker.webp`, `A02_water_carrier.webp`,
   `A03_washerwoman.webp`, `A11_town_guard.webp`, `A12_lantern_watchman.webp`, and the sweeper in
   `E02_market_square.webp`.

## Scope: only these paths

Write only to `tools/blender/ink_folk.py`, `tools/blender/folk_<name>.py`,
`Assets/characters/<name>/` for the eight names below, and `docs/work/models/`. Do not edit any
`.gd`, `.gdshader`, `.tscn` or `project.godot` file, or any other model.

## Models: `Assets/characters/<name>/<name>.glb`

| name | Gameplay role | Concept | Look (palette swatches) | Tool (separate object) | `attack` clip | `work` clip |
|---|---|---|---|---|---|---|
| baker | plain townsperson | A01, F01 | CREAM cap, BLUE tunic, CREAM apron | bread peel with two loaves (Wood_BROWN_LIGHT, OCHRE loaves) | jab with the peel | serve (A01 SERVE row) |
| water_carrier | plain | A02, F01 | big OCHRE hood and cloak, BLUE under-dress | shoulder yoke with two water buckets (Water_BLUE inside) | swing a bucket | balance (A02) |
| washerwoman | plain | A03, F01 | SAGE shawl, CREAM headscarf, BLUE skirt | wicker laundry basket with folded linen | shove with the basket | shake linen (A03) |
| market_seller | plain | F01 | RED shawl, OCHRE straw hat, BLUE dress | crate of carrots, turnips and greens | shove with the crate | offer the crate |
| sweeper | broom townsperson | E02 sweeper | BLUE cap, SAGE cloak, CREAM_SHADE shirt | twig broom | a broom sweep along the ground (as the old broom_sweep) | sweep the street |
| carpenter | club townsperson | F01 | BLUE cap, CREAM apron over BLUE tunic | wooden mallet in the right hand and a plank under the left arm | overhead mallet blow (as the old club_overhead) | knock a nail |
| lantern_watchman | torch Guard | A12, F02 | pointed SAGE hood, RED cape, OCHRE coat | `Glow_OCHRE` lantern in the left hand, short club in the right | thrust the lantern forward (as the old torch_thrust) | inspect with the lantern (A12) |
| town_guard | club Guard | A11, F02 | METAL kettle helmet, BLUE gambeson, CREAM_SHADE shirt | spear in the right hand; a CREAM kite shield with a RED stripe on the left arm | spear thrust (A11 THRUST row) | stand watch |

Every model has the clips **idle**, **walk**, **run**, `attack`, `work`, hurt and death, matching
the A-series rows (IDLE, WALK, RUN, the role action, HURT, COLLAPSE). Bold clips loop. The
`attack` hit lands at **61 %** of the clip; the game times hits that way. The death clip ends in
the collapsed pose of the sheets' COLLAPSE row and holds it.

**Tools**: model each tool as its own mesh object parented to the hand bone (`Grip1`, or `Grip-1`
for left-hand items such as the lantern and shield), named `Tool` (and `Tool2` for a second item).
When the person dies the game moves the tools onto their Skeleton, so they must not be skinned into
the body mesh.

**Proportions**: chunky like the sheets, with a big head, hat or hood (the top view is mostly hat
and shoulders), short legs and big hands. Clothing folds are modelled as real angular shapes so the
engine draws crease lines; the remaining detail (weave, stitching, seams, apron folds, hat bands,
basket weave, buckets' staves) goes into per-model UV line-art textures beside each GLB.

## Self-check and report

- Render each model with an orthographic camera pitched 65° down on a `#EFE3C8` background:
  `docs/work/models/<name>/top65.png`, plus one six-frame strip per clip
  (`<clip>_strip.png`), laid out like the A-series sheets. Compare against the concepts and
  iterate until the silhouettes, colours and detail clearly match.
- Add a section to `Assets/characters/README.md` for these eight (sizes, triangles, materials,
  clips, tool nodes).
- In your final message, list every file made, triangle counts, materials, clips, and anything you
  could not match.
