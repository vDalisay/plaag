# Astra review notes M3b, round 1: Town Guard

You are modelling for Plaag (Godot 4.6, `C:\Users\Home\Documents\plaag`) with Blender 4.4 headless
(`C:/Program Files/Blender Foundation/Blender 4.4/blender.exe --background --python-exit-code 1
--python <script>`). You built the townsfolk earlier from `docs/work/models/astra_brief_m3b.md`;
read it, `docs/dev/ink_model_contract.md` and `tools/blender/folk_town_guard.py` and
`tools/blender/ink_folk.py` again. Same rules: rig, bone names, height, clips, 61 % hit timing and
unskinned `Tool`/`Tool2` meshes on the grips. Write only to `tools/blender/folk_town_guard.py`,
`Assets/characters/town_guard/` and `docs/work/models/town_guard/`. Another agent is editing the
Lead Rat and the Cage Bearer in parallel: do not touch `ink_folk.py` (copy anything you need into
`folk_town_guard.py`), other models, `character.py` or any `.gd`, `.gdshader`, `.tscn` or
`project.godot` file.

The other seven townsfolk are approved. In game they read well at play scale.

## Town Guard (`docs/concept/A11_town_guard.webp`, `F02_catchers_and_watchmen.webp` "Town Guard")

- **Helmet.** It must read as a domed METAL kettle helmet: a round raised dome with a central
  ridge rising to a small point, a narrow brim (about 15 % of the dome radius) and an ink rim
  line, as drawn. Today it reads as a flat, wide-brimmed straw-hat shape.
- **Shield.** A flat CREAM kite shield on the left forearm, longer than it is wide, with a
  rounded top and a pointed bottom, a RED diagonal or horizontal band and a dark rim. Seen from
  the top it should read as a long kite, as on the sheets. Today it reads as a heart.
- **Spear.** Keep it. The head should be a clear leaf-shaped METAL blade.

## Self-check

Re-render `docs/work/models/town_guard/top65.png` and the strips, and compare them against the A11
and F02 crops in `docs/work/models/town_guard/compare_r1.png`. In your final message, list the
changes and the triangle count.
