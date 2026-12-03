# Emblems, plates, HUD marks

Drawn as SVG layers `[path, colour, rim]` in `Woodcut` units, rasterised once per scale by `Woodcut.raster` and cached. `PAD` is 9 units: stay inside.

## A stamp

1. Box 20-60 units. Silhouette path in `INK`, rim 1.5-2.6 (bone, printed under it).
2. One mass. 12-30 points, mostly straight knife cuts, `Q` bows slight and few. No symmetric halves, no circle from an arc command, no rectangle with parallel sides.
3. Two to five bone cuts: long slivers along one edge, tapering to a point. Cuts run out of the mass in places so the outline breaks.
4. One coloured layer (`RED` or `ENEMY`), at most 8 % of the area. No red: fine.
5. Look at 1x and at the size it will have on 3440x1440.

```gdscript
"pestilence": [Vector2(20, 26), [
    ["M11 -1 Q12 6 17 11 Q21 16 19 21 Q16 26 9 26 Q1 25 1 18 Q1 13 6 8 Q10 4 11 -1Z", RED, 2.2],
    ["M6 14 Q4 19 8 22 L7 18Z", BONE, 0.0]]],
```

## A Perk's emblem

`EMBLEMS` in `picker_emblems.gd`: motifs `[name, x, y, scale, rotation, flipped]` in a 100-unit window. One distinctive motif fills 60 % of the window, at most two more, centres 1 to 98. New motifs are added in the generator beside the picker's work notes (`rats.py`, `things.py`, `export.py`); the generated file is never edited. Compare with the twelve nearest emblems at leaf size: the same black share, rim and cut density, and a shape nobody has.

## A portrait

`catcher`, `doctor`, `executioner`, `piper`, `inquisitor` in `STAMPS` are 30-40 units wide. A head is half of it: hat, hood, beak first; face a wedge of bone with a black eye hole; one enemy-ink sign. A profile cut as one mass. No line-drawn mouth. The loved plate is a black hat over one bone profile with three cuts (the Rat-catcher of playtest 1), not a full dressed bust.

## A plate

`plates.gd`: a black block with a torn edge and a bone inner line (`_block`), one emblem struck with a jolt, rays cut unevenly behind (`_rays`: count odd, lengths 1:2, gaps), the name in the plate's lettering. At most one or two words. Poses and timing are in the animation guidance. Two plates never share the screen.

## A HUD mark

Says a value by itself changing shape (ribs, candle, teeth, drops), shown when it changes, pops, holds, leaves (`hud_marks.gd`). Three to five sizes or states drawn, stepped between. Number only for what is asked to have one. `show_when changed`, not always on, except health. Bars: a hand-cut strip, black, bone and red with notches, 4-6 px, ends uneven; a hit flashes the red one drawing to bone.

## A mark that counts and changes (health)

`hud_health.gd`, blocks in `health_cuts.gd`, generator beside its work notes. What held over four rounds:

- Draw the whole animal or organ first, the counting part second: teeth set along two gum lines, ribs per pair, a level through a ring. One block per state, cached; nothing is redrawn while it stands.
- Fur all over turns to grey at 120 px. Black mass, light along the top only, the cheek dark: 70 % black.
- A lost point leaves a hole with blood hanging out of it (a neck and a fat round end), never a grey or hollow copy of the whole one.
- Up to about 16 parts a part is a point; over that each stands for several. Grow the block 8 % at 9, 15, 25, 35; the figure keeps its size. Current figure 2 : 1 over the most, outside the mass, never in the mouth.
- Struck: one red print, five poses of jolt along the blow (11, -5, 4, -2, 1), a thin forked red crack between bone lips from that side (a fissure that tapers, uneven corners, no even zigzag), the lost part and three drops fly, all gone in 0.75 s. Reduced motion: the crack held, no jolt.

## A mouth, teeth, gums

`gorge_mouth.gd`, pieces in `gorge_cuts.gd`:

- Never a row. Corners carry the masses (two fangs three times the smallest), the middle two chisels of a rat, the rest stumps and gaps. Seven to eight teeth a piece, widths 22-66.
- A tooth is a ribbon along a bent spine: it swells a little out of the gum, tapers late (`1 - t^1.75`), never a straight-sided triangle. Dark side one shape whose edge is cut by 3-6 uneven nicks, the first and last longest; two long cuts from the root; a chip in one of two big ones.
- The gum goes on last, over the roots: raised over each tooth, hanging in a tag between two, a broken band of red along its wet edge with a thin cut of light, red ridges running back from the roots into the black.
- Blood hangs behind the gum so that no root shows: gather, hang, stretch, thread, tear, fall; 16 poses, five to nine of rest, no two in step.
- Prints 2 px a unit on the worker pool, one texture uploaded a frame: on the main thread a print of a mark this big takes 10 ms, 28 ms at worst. The last print stands until the next is dry.