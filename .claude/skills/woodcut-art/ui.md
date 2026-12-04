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

## The gorging mouth

`gorge_vignette.gd`: 19 uneven teeth a jaw (gap, lean, length, blunt incisor pair, corners close first), bone with a sawn black shadow side (8 points), a 5.5 px ink rim. When redrawing: blood on a tooth runs down it as a drop that swells and hangs, following the tooth's own edges, at most one tooth in three, never a straight bar across it.

A boss plate shows what the thing does to people, close and head on, never its icon: the Bell is seen from below, its mouth gapes, the dead hang in it and hooded men pull the ropes. `_bell()` and `_angel()` in `plate_art.gd` are the pattern: three depths, one face, the enemy ink on one big shape.
