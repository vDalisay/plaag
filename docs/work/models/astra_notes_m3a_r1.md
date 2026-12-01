# Astra review notes M3a, round 1: Lead Rat and Cage Bearer

You are modelling for Plaag (Godot 4.6, `C:\Users\Home\Documents\plaag`) with Blender 4.4 headless
(`C:/Program Files/Blender Foundation/Blender 4.4/blender.exe --background --python-exit-code 1
--python <script>`). You built these models earlier from `docs/work/models/astra_brief_m3a.md`;
read that brief, `docs/dev/ink_model_contract.md` and your own `docs/work/models/m3a_review.md`
again. The same scope, naming, budget, bone and clip rules apply. Write only to
`tools/blender/lead_rat.py`, `tools/blender/rat_catcher.py`, `tools/blender/ink_beast.py`,
`Assets/characters/lead_rat/`, `Assets/characters/rat_catcher/` and `docs/work/models/`. Another
agent is building townsfolk in parallel: do not touch other folders, `character.py`, or any
`.gd`, `.gdshader`, `.tscn` or `project.godot` file.

The cat, terrier, swarm rat and skeleton are approved. Two models need another pass.

## 1. Lead Rat ("Bristle", `docs/concept/A22_bristle.webp`, `F04_lead_rat_explorations.webp`)

The current rat is too sleek: from the top it reads as a bigger Swarm Rat with a red stripe.
On A22, Bristle is defined by its silhouette.

- **Bristling outline all round.** The whole body outline from the neck to the haunches is
  jagged: 8–10 sharp tufts per flank, pointing backwards and outwards, plus tufts along the
  spine. The top silhouette should look like a spiky oval (a hedgehog-like rat). Today only
  the shoulders and the blaze have points.
- **Fuller body.** The body is a broad oval, wider at the haunches than the shoulders, about
  1.3× the current width. Keep the overall length and the bone names, clip names and timings.
- **Blaze.** The red mark is a **small oval patch in the middle of the back** (about a fifth
  of the body length), with fur strokes over it. It is not a long ridge from the neck to the
  rump.
- **Head and ears.** A shorter, pointed muzzle; big round ears with a pale (`BROWN_LIGHT`)
  inner and an ink rim, set wide.
- **Line art.** Denser and darker fur strokes following the body (as on A22), and whiskers
  drawn on the muzzle texture. The tail stays segmented and ringed.
- **Poses.** The A22 HURT row flares the bristles out; the COLLAPSE row ends splayed, legs out
  sideways and flat. Match both in `hurt` and `death`.

## 2. Cage Bearer (`rat_catcher`, `docs/concept/F02_catchers_and_watchmen.webp`, top left)

- **Hood.** The head is completely covered by a CREAM_SHADE hood that points forward and down
  over the face. From the top you see hood, not a face or hair. The current head reads as a
  bald or blond head.
- **Cloak and clothes.** A RED cloak over the shoulders and back, under the cage straps, with a
  BLUE tunic visible at the front and arms in CREAM_SHADE sleeves. Add a BLUE material
  (`Cloth_BLUE`).
- **Cage.** The cage is big and sits high on the back, about shoulder width, square, with
  planks at the corners and a grid of bars on top (as drawn). Add two `Leather_BROWN_DARK`
  straps over the shoulders and across the chest.
- **Crook.** Keep the long crook staff, held diagonally across the body in the right hand.

## Self-check

Re-render `docs/work/models/lead_rat/` and `docs/work/models/rat_catcher/` (top65.png and the
clip strips), and replace `docs/work/models/m3a_top65.jpg`. Put each new top65 beside the matching
concept crop in `docs/work/models/m3a_r1_compare.png` and iterate until the silhouettes match.
Update the README rows. In your final message, list the changes, triangle counts and anything
still unmatched.
