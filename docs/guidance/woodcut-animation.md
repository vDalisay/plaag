---
type: howto
title: Woodcut animation guidance
description: How the HUD, picker, plates, Chain, crowds and effects get their hand-cut look and motion, and how to make a new one.
---

# Woodcut animation guidance

Read this before adding or changing anything animated in the HUD, the Endless picker, a full-screen plate or Endless street effects. The owner approved this direction on 2026-12-02. Recreate it; don't invent a second style.

## The look

- **Three blocks:** ink `Woodcut.INK`, bone `Woodcut.BONE`, rubric red `Woodcut.RED`. Endless adds one grey (`FOURTH_INK` in the Round). Red is the second printed block: danger, loss, blood, the top of a Chain. Nothing else.
- **Every shape is cut:** a bold black silhouette, a pale bone rim so it reads on any ground, a few bone nicks inside for fur, eyes and edges. Straight knife cuts and slight bows; never a perfect circle, ruled box or even stroke.
- **Poses, not tweens.** Everything steps at 12 fps: quantise time with `floorf(t * 12.0) / 12.0` and move between poses. Ease by uneven pose spacing. Two or three "boil" drawings keep a still thing alive.
- **No** glows, blur, gradients, drop shadows, rounded cards, boxes, particles that fade by alpha, or more than a word or two.
- `UiKit.reduce_motion()` swaps movement for a short fade; shake goes through `UiKit.shake_scale()`.

## Making a stamp

1. Draw it as SVG path data in a small box (20-60 units). Layers are `[path, colour, rim]`: the silhouette first with a rim of 1.5-2.6, then bone cuts, then red.
2. Put it in `Woodcut.STAMPS` (`scripts/ui/woodcut.gd`) or, for picker and plate art, as a motif in the generator beside the picker's work notes (`src/rats.py`, `src/things.py`, then `python -B export.py`; the generated file is never edited by hand).
3. Draw with `Woodcut.draw(ci, name, at, scale, tint)`, numbers with `Woodcut.number()`. One texture is rasterised per scale by `Image.load_svg_from_string` and cached, so **never animate the scale continuously**: step it through three or four sizes, or print once at the largest size and let the draw rect scale (the Chain does this; the first version rasterised a new texture per size and cost 1.2 s in one frame).
4. Rasterise anything large on `WorkerThreadPool`, and hold the animation at its "empty" beat until the image arrives.
5. Keep `PAD` units round the box, or rims clip.

## Recipes in the game

| Thing | Where | How it moves |
|---|---|---|
| Burning Candle | `scripts/ui/hud_candle.gd` | Height is seconds left. Drips spill from set heights, run down and set; the pool widens; five flame drawings at 12 fps; low and red in the last 12 s; smoke at zero; regrows in 0.7 s. |
| Contextual marks | `scripts/ui/hud_marks.gd` | A value shows when it changes, pops (`1 + amount * v * v`), holds 2-3 s, goes in 0.45 s. Ribs under the Lead Rat only when hurt. |
| Picker, in | `scripts/modes/endless/picker*.gd` | Street slows 0.14 s, the heap of rats surges with overshoot by 0.26 s, leaves land staggered by 0.51 s, a Rare leaf gets a second red strike. |
| Picker, pick | same | Struck (one frame inverted), bite holes grow over it (`shaders/ui/picker_print.gdshader`), rats climb it, scraps run to the Lead Rat; 0.26 s to the effect, 0.78 s in all. Others sink or drop. Reroll rips the leaf along a noisy line. |
| Emblem | `picker_emblems.gd` | A list of motifs `[name, x, y, scale, rotation, flipped]` in a 100-unit window. One distinctive motif per Perk. |
| Awakening plate | `scripts/modes/endless/awakening.gd` | Black block drops in 2 frames, emblem struck with a jolt and one oversized frame, title, then red rays struck with a second jolt, held, then the block tears across the middle. Any key skips. |
| Chain | `chain_marks.gd` | Digits printed once per fill; size, red and gates of five grow by tier; a tier punches in four steps; a break tips and drops off the page in eight poses. |
| Lead Rat's crown | `chain_marks.gd` | Steps in once 60 followers could hide it. |
| Crowds | `crowd_figures.gd`, `shaders/ink/ink_crowd.gdshader` | Each role's walk, run, attack and death poses are baked from its rig into two textures; one MultiMesh per role; `INSTANCE_CUSTOM` carries the pose. Bodies are a ring that forgets the oldest. |
| Abominations | `street_figures.gd`, `titan.gd`, `shaders/ink/ink_titan*` | Batched figures with a separate bone-rim shell; five growth stages; houses buckle into rubble timbers. |
| Street effects | `scripts/vfx/vfx_recipes.gd` | A recipe per event, pooled, following the VFX contract. |

## Order on the screen

Bottom to top: page grain and scenery, the swarm and figures, ground marks that must read, enemy telegraphs, the Lead Rat's crown, HUD marks, picker stage, plates. Two plates or a plate and a hand never share the screen: the second one waits (`round.gd`, `_awaken_plate`).

## Checking one

- Film it: save every 12th-second frame to a contact sheet and look at each pose. A still that isn't beautiful won't be saved by motion.
- Check at 1280x720, 1920x1080 and ultrawide, over a pale street *and* a black crowd, and with reduced motion.
- Measure the frame it starts on; under 20 ms.
