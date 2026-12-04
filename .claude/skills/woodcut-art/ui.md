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

`hud_health.gd` and `health_jaw.gd`, parts in `health_parts.gd`, cut by `icon.py` beside the hud2 work notes (with `rig.py` and `look.py` of the art-hud notes). What held:

- An icon, not an illustration. The user found the detailed jaw (fur, hatching, seven-drawing teeth with cracks) "too complex"; the one kept is one black head, one jaw, a red mouth, three to five bone slivers, six bold teeth, two whiskers, at about 100 page units across at 720 lines. Read it at the HUD's real size, not the sheet's.
- One animal doing one thing, and its body is the count. A row of small equal parts (a tooth a point) is a comb at 31 of 42: draw six or seven big shares and wear each down through six or seven drawings (crack, chip, split, snapped, stump, out). 6 x 7 drawings let every blow at 42 change a drawing.
- A puppet of parts, each printed once (rim and ink apart), all rims first, then all prints; poses are transforms on 12 fps drawings. Idle, bite, lick and jolt then cost no new prints.
- Growth makes the parts bigger and adds scars, horns or one more rat; never more small ones.
- A rat's head: long wedge, nose past the lip, chisel incisors in pairs then a gap, round naked ear torn once, small eye under a brow that falls toward the nose. Fangs or a short muzzle make it a dog; a round eye with a round pupil makes it a cartoon.
- The last point: ink and red change places (`health_swap.gdshader`, a fit of bone and red in ink; a 3x3 inverse fails because ink and bone are nearly one direction). Seen from the corner of the eye, with no word and no blink.
- Struck: the same exchange for one drawing, five poses of jolt along the blow, three gashes from that side that taper and bow (a forked crack reads as lightning), the piece and three drops fly. Reduced motion: held, no jolt.
- Until a new print is dry the last whole drawing stands, or the mark is gone for a frame.
- Figure: 2 : 1 over the most, outside the mass, or in bone on a black middle without a rim (a rim fills the counters).
- Number, jolt and rim stay 12 units clear of the page's edge.

## A mouth, teeth, gums

`gorge_mouth.gd`, pieces in `gorge_cuts.gd`:

- Never a row. Corners carry the masses (two fangs three times the smallest), the middle two chisels of a rat, the rest stumps and gaps. Seven to eight teeth a piece, widths 22-66.
- A tooth is a ribbon along a bent spine: it swells a little out of the gum, tapers late (`1 - t^1.75`), never a straight-sided triangle. Dark side one shape whose edge is cut by 3-6 uneven nicks, the first and last longest; two long cuts from the root; a chip in one of two big ones.
- The gum goes on last, over the roots: raised over each tooth, hanging in a tag between two, a broken band of red along its wet edge with a thin cut of light, red ridges running back from the roots into the black.
- Blood hangs behind the gum so that no root shows: gather, hang, stretch, thread, tear, fall; 16 poses, five to nine of rest, no two in step.
- Prints 2 px a unit on the worker pool, one texture uploaded a frame: on the main thread a print of a mark this big takes 10 ms, 28 ms at worst. The last print stands until the next is dry.

## A boss plate

A boss plate shows what the thing does to people, close and head on, never its icon: the Bell is seen from below, its mouth gapes, the dead hang in it and hooded men pull the ropes. `_bell()` and `_angel()` in `plate_art.gd` are the pattern: three depths, one face, the enemy ink on one big shape.
