# Plaag — parchment & ink rendering

A Godot 4.6 (Forward+) project that renders ordinary 3D models as an old
manuscript illustration: sepia ink outlines with hand-drawn wobble, flat tone
bands filled with hatching instead of smooth lighting, parchment paper with
grain and stains, and a small palette of ink accents (red, amber, blue).

![preview](docs/preview_v4.png)

Reference material lives in `docs/`: the plague square illustration is the
main target, the Potion Craft screenshot and the house / castle sheets set the
pen-and-wash texture.

Everything is done in one full-screen post-process shader,
[shaders/parchment_ink.gdshader](shaders/parchment_ink.gdshader), so any model
gets the style for free. The demo scene builds a town square out of primitive
meshes ([scripts/demo_town.gd](scripts/demo_town.gd) lays it out, the props
come from [scripts/town_props.gd](scripts/town_props.gd)); swap in real models later.

## The game

Plaag is a plague roguelite with one game, Endless: you are a rat Colony
spreading the Black Death through a medieval town that never ends, growing a
build from Perks until the Lead Rat dies, with lasting upgrades bought with
Bones in the Nest between runs. Terms: [GLOSSARY.md](GLOSSARY.md) · decisions:
`docs/adr/` (the Candle and Prospect games were removed, see
[docs/adr/0007-plaag-is-one-game.md](docs/adr/0007-plaag-is-one-game.md); the
last version with them is the git tag `pre-one-game-removal`).

Press Play (or run `playgame.bat`): the main scene is the title screen
([scenes/ui/title.tscn](scenes/ui/title.tscn)) with Play, The Nest, Settings
and Quit. The loop is **title → run → results → Nest → run**. Esc / P / Start
opens the gnawed pause menu: Resume, Settings, End the run and Quit.

The shared UI look lives in [scripts/ui/ui_kit.gd](scripts/ui/ui_kit.gd):
palette, fonts, buttons and input prompts that switch between keyboard and
gamepad glyphs. Player settings (screen shake, damage numbers, reduce motion,
effects, HUD size, fullscreen) are kept in `user://plaag_settings.cfg`, apart
from the Run save (`user://plaag_endless.cfg`).

Every event in a run has a hand-drawn effect, from `scripts/vfx/`; see
[docs/dev/vfx_contract.md](docs/dev/vfx_contract.md). All effects are pooled
opaque geometry, so the page inks them. The Effects setting (Full / Reduced)
halves them.

Any round flag skips the title and goes straight into a run (`--title` forces
the title). Useful flags (after `--`): `--fresh` wipes the save, `--dev`
unlocks Hide, Raid, Fleas, Contagion and Miasma and enables R to restart,
`--seed=<n>`, `--stage=<0..2>`, `--start-colony=<n>`, `--god`, `--bot` (the
Lead Rat plays itself), `--perf`, `--screenshot=<png>`; HUD flags
`--results-test=<reason>`, `--pause-test`, `--toast-test`, `--pad`,
`--reduce-motion`, `--no-numbers`. The full list is in the headers of
[scripts/game/district.gd](scripts/game/district.gd),
[scripts/ui/hud.gd](scripts/ui/hud.gd) and the Endless probe. Checks and
films run through `tests/run_tests.ps1` (see [docs/testing.md](docs/testing.md)).
## Running the style demo

The original style test is [scenes/main.tscn](scenes/main.tscn). Open it in
the editor and press F6, or from a shell:

```bash
"C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe" --path . res://scenes/main.tscn
```

Press **Tab** in the running scene to toggle the effect and compare with the raw render.

Debug flags (after a `--` separator) let you override any float uniform and
save a screenshot without touching the scene:

```bash
"C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe" --path . res://scenes/main.tscn --resolution 1280x720 -- --set=hatch_spacing=10 --set=wobble_amount=3 --screenshot=C:/temp/shot.png
```

`--no-shadows` disables the sun's shadows, `--set=effect_mix=0` shows the plain render.

## Using it in your own scene

1. Make sure the project uses the **Forward+** renderer (the shader reads the
   normal-roughness buffer, which Mobile and Compatibility do not provide).
2. Add a `MeshInstance3D` as a child of your `Camera3D`:
   * mesh: `QuadMesh`, size `(2, 2)`, `flip_faces = true`
   * `extra_cull_margin = 16384` so it is never frustum-culled
   * `material_override`: a `ShaderMaterial` using `parchment_ink.gdshader`
   * script: [scripts/parchment_overlay.gd](scripts/parchment_overlay.gd), with
     its `sun` export pointed at your `DirectionalLight3D` (it passes the light
     direction to the shader for the normal-based tone bands and handles Tab).
3. In the `WorldEnvironment` set the tonemapper to **Linear** so the palette
   colours come out exactly as picked. Background colour is irrelevant: the
   shader paints sky pixels as blank paper.

See [scenes/main.tscn](scenes/main.tscn) for a working setup.

### How to colour your models

The shader decides what a pixel becomes from the rendered colour, so the
materials are the only "style sheet" the artists need to follow:

| Albedo you give a model                      | What the shader draws                       |
|----------------------------------------------|---------------------------------------------|
| Pale, low-saturation (cream, grey, dull wood)| Parchment, with hatching where it is dark   |
| Saturated red                                | Red ink wash (hatching still applies)       |
| Saturated orange / yellow                    | Amber wash; if emissive it glows, un-hatched|
| Saturated green                              | Sage-green wash (bushes, grass, cloaks)     |
| Saturated blue                               | Blue ink wash                               |
| Near-black                                   | Solid ink (rats, ravens, iron)              |

Saturation is measured in gamma space, like the colour picker shows it; the
cut-off is `accent_saturation_threshold` (0.45). Purple and cyan have no ink
and are drawn as plain parchment. The washes themselves are fixed palette
colours, so a bright crimson and a dull brick red both come out as the same
dusty red: the model's colour only picks the ink, the palette uniforms decide
how it looks.

Textures work too: the style is applied to the final lit colour. Keep textures
fairly flat; fine detail turns into noise under the hatching.

### Tuning

All knobs are shader uniforms, grouped in the inspector:

* **Palette** — the two parchment tones, ink colour, four accent inks, accent
  opacity (how much paper shows through a wash).
* **Ink lines** — `silhouette_width` for object outlines and `line_width` for
  creases inside a surface (both in pixels), depth/normal edge sensitivity,
  `line_halo` / `line_halo_radius` for the grainy ink bleed beside lines,
  `wobble_amount` / `wobble_scale` for the hand-drawn jitter, `line_boil_speed`
  (> 0 makes lines shimmer like hand-drawn animation).
* **Shading** — the three brightness thresholds (paper / single hatch / cross
  hatch / solid ink), `shade_from_normals` (0 = use rendered lighting incl.
  shadows, 1 = pure surface-normal shading), hatch spacing, width, angle and
  strength, `stipple_strength` for pen dots in the shaded bands, and
  `tone_strength` for the flat darkening of hatched areas.
* **Paper** — `paper_grain` (tone variation), `surface_grain` (fine noise over
  everything, ink included), `paper_mottle` / `paper_mottle_scale` for the
  plaster-like cell pattern, stains, `ink_speckle` for stray flecks, vignette,
  and `effect_mix` to fade the whole effect.
* **Plague** — `plague_stain` (0..1) creeps a rust-brown wash in from the
  screen edges with an ink tide line (one fbm sample, skipped at 0);
  `plague_stain_color` sets its tint, and it multiplies, so blue and green
  washes keep their hue. `glow_lift` (0..1) lifts lit amber windows and
  lanterns towards warm paper so they read as light.

Line width and hatch spacing are in screen pixels, so they stay the same size
on screen regardless of zoom. If you render at a different resolution scale,
adjust them.

## Known limitations / ideas

* Forward+ only (needs the normal-roughness texture). A port to Mobile would
  have to drop normal edges and derive them from depth instead.
* MSAA is disabled in project settings because the normal-roughness buffer is
  not multisampled; the wobble and paper grain hide the aliasing well.
* Surface detail must be real geometry: the demo's cobbles are a MultiMesh of
  low bevelled slabs (`town_props.gd`, `cobbles()`); the bevel slope sets how
  dark their joints are inked, and stones grow with distance so the far
  pavement does not turn into a mesh of pixel-wide lines.
* Shingles, timber framing and other "drawn" details come from geometry.
  Thin raised strips on a roof become hatched lines, exactly like the
  reference illustration.
* Decorative page borders / illuminated capitals are best done as a 2D
  `CanvasLayer` on top.
