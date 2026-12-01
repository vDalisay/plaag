# Astra brief M3a: the rats, the animals, the Cage Bearer and the Skeleton

You are modelling for Plaag, a Godot 4.6 game at C:\Users\Home\Documents\plaag, with Blender 4.4
headless (`C:/Program Files/Blender Foundation/Blender 4.4/blender.exe --background
--python-exit-code 1 --python <script>`). Every asset comes from a generator script in
`tools/blender/` so it can be rebuilt.

## Read first (required)

1. `docs/dev/ink_model_contract.md`: palette, material naming, line-art textures, budgets and
   export. Follow it exactly.
2. `Assets/characters/README.md`: the existing models, their sizes, bone and attachment names, clip
   names, and the swarm VAT format. Gameplay code depends on those names, so keep them.
3. `tools/blender/character.py` and the existing generators (`lead_rat.py`, `swarm_rat.py`,
   `terrier.py`, `cat.py`, `rat_catcher.py`, `guard.py`). Reuse their rig, export and VAT code. **Do
   not edit `character.py`**; another agent uses it in parallel. Put new shared helpers in
   `tools/blender/ink_beast.py`.
4. The concept sheets in `docs/concept/`, which are the target look:
   - `A22_bristle.webp` and `F04_lead_rat_explorations.webp` ("Bristle"): the Lead Rat.
   - `F05_moving_swarm.webp` and `A19_needle.webp`: the Colony rats.
   - `F06_cats_and_terriers.webp` ("Alley Cat", "Stocky Terrier") and `A30_stocky_terrier.webp`.
   - `F02_catchers_and_watchmen.webp` ("Cage Bearer").
   - The skeletons on `F01_townsfolk.webp`, `F02_catchers_and_watchmen.webp` and
     `F03_bells_and_remedies.webp`.

## Scope: only these paths

Write only to `tools/blender/ink_beast.py`, the generator scripts listed below,
`Assets/characters/{lead_rat,swarm_rat,cat,terrier,rat_catcher,skeleton}/` and
`docs/work/models/`. Do not edit any `.gd`, `.gdshader`, `.tscn` or `project.godot` file. Another
agent is building townsfolk at the same time in other folders.

## Models (replace the existing GLBs in place, keeping file names, bones and clips)

| Output | Generator | Concept | Notes |
|---|---|---|---|
| `lead_rat/lead_rat.glb` | `lead_rat.py` (rewrite) | Bristle (A22, F04) | Spiky, bristling fur silhouette with jagged tufts along the back and flanks. Fur_BROWN body, a RED blaze patch on the middle of the back (its own material, Fur_RED), BROWN_LIGHT ears, paws and a segmented ringed tail. The eyes use a separate material named `Glow_RED` (the game makes it glow and smoulder). Keep bones Head, Jaw, Tail0 and Haunch, the clips **idle**, **run**, **feed**, hurt and death, and the current size (about 0.73 × 0.90 × 3.18 m). |
| `swarm_rat/swarm_rat.glb` + `swarm_rat_vat.png` | `swarm_rat.py` (rewrite) | F05, A19 | Brown fur-stroked rat seen from above: rounded body, BROWN_LIGHT ears, a long thin tail, readable at about 20 px. ≤ 260 triangles, one material `Fur_BROWN` (the game tints it per instance; keep the base colour white-ish, e.g. CREAM, so the tint decides the colour). Line art (fur strokes, ear inner line, tail rings) goes in a UV texture `swarm_rat_fur.png` in the same folder. Keep the exact VAT format and UV2 convention from the README (16 frames, 136 × 16 or the new vertex count wide). |
| `cat/cat.glb` | `cat.py` (rewrite) | Alley Cat (F06) | Lean, dark alley cat: Fur_BROWN_DARK with fur-stroke line art, BROWN_LIGHT inner ears, a long whip tail. Clips **idle**, **walk**, **run**, bite and death. Keep the Head, Jaw and Tail0 bones and the current size. |
| `terrier/terrier.glb` | `terrier.py` (rewrite) | Stocky Terrier (F06, A30) | Stocky, shaggy terrier: Fur_CREAM with BROWN patches (on the back, as a second material or in the texture), BROWN ears and muzzle, a curled tail. Clips **idle**, **walk**, **run**, bite (a lunge, as on the A30 "bite lunge" row) and death. Keep Head, Jaw and Tail0 and the current size. |
| `rat_catcher/rat_catcher.glb` | `rat_catcher.py` (rewrite) | Cage Bearer (F02) | A hooded figure with a big wooden cage strapped to the back (Wood_BROWN_LIGHT, bars with planks line art), a RED cloak over CREAM_SHADE hood and shirt, a long crook staff (BROWN_LIGHT). Keep every clip (**idle**, **walk**, **run**, pole_sweep, drop_trap, cage_slam, whistle, hurt and death), the bone and attachment names, and the current size. |
| `skeleton/skeleton.glb` | `skeleton.py` (new) | skeletons in F01, F02, F03 | A human skeleton on **the same rig, bone names and proportions as `peasant_man`**, so it can take any townsperson's pose. Bones in Stone_CREAM with ink line art (ribs, joints and skull sockets drawn as lines, plus a few solid Ink_INK eye sockets). Clips: death (a collapse identical in timing to `peasant_man` death) and **lie** (held on the final collapsed pose). Include an empty `Grip1` attachment like the humans. |

All of these are seen from the steep orthographic top view (65°). The top silhouette and the line
art on the back and head carry the read, so make the backs as rich as the sheets: fur strokes,
tufts and the blaze. Make the key poses strong, because the game shows them in steps of about
12 fps.

## Line art

Every material that needs detail gets a UV line-art texture next to its GLB (white background,
ink-grey strokes, see the contract): fur strokes following the body, whiskers drawn on the face,
segmented tail rings, cage planks and bars, cloak folds. Hand-drawn quality: tapered, slightly
wobbly strokes. Don't paint shading.

## Self-check and report

- Render each model with an orthographic camera pitched 65° down, on a `#EFE3C8` background:
  `docs/work/models/<name>/top65.png` and a six-frame strip per clip `docs/work/models/<name>/<clip>_strip.png`
  laid out like the A-series sheets. Compare against the concept sheets and iterate until the
  silhouette, colours and line detail clearly match.
- Update `Assets/characters/README.md` rows for these models (sizes, triangles, material names,
  clips).
- In your final message, list every file made, triangle counts, material names, clip names, and
  anything you could not match.
