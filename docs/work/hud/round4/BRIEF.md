# HUD round 4: six ways to say less (2026-12-01)

Six new HUD directions grown from round 3, **The Scribe's Anatomy**
(`../round3/design.png`, built by `../round3/src/build.py`). Open that PNG
first, then `../frame_nohud.png`.

## What the user said about round 3

> Looks better but it's still too much text I think and too cluttery. The
> papery stuff is too much UI now. But I like the idea of the drawings and
> the vibes.

So, from round 3:

- **Keep**:
  - the drawings: the opened rat whose ribs are Lead Rat health (lost ribs as
    empty red sockets), the Rat-catcher's neck study with the red bubo, the
    lancet blades for the abilities, and the graduated candle clock;
  - the vibes: a plague scribe's and anatomist's hand; iron-gall ink; a
    bright vermilion **rubric red** used only for what matters right now;
  - the shaking hand-lettered numerals of `../round3/src/build.py` (glyph
    outlines with jitter), where numerals are needed.
- **Lose**:
  - **the paper**: no torn leaves, notes, panels, plates or strips behind
    groups. A torn sheet behind a group reads as a UI panel;
  - **most of the words**: no small-caps labels (LEAD RAT, COLONY, OUTCRY,
    VIGILANCE, CANDLE, EXTERMINATOR, INFECTION, SURGE ...). A drawing that
    is obviously the Candle needs no "Candle". Drop "Fig." captions, struck
    and rewritten numbers, "press E", the District name and year, and ¶ marks;
  - **the clutter**: blots, spatter, thumbprints, wandering rules, extra
    flourishes. Every mark on screen must carry information.

## Budgets (hard limits, checked by me in Chrome)

- **Words**: at most **4 words** of persistent text on the whole screen
  (numerals and the key glyphs LMB / E do not count; "The Rat-catcher" is 2
  words). Zero is fine.
- **Footprint**: at most **7%** of the 1920x1080 frame differs from the bare
  frame (round 3 was 15.7%). Check with `python ../tools/footprint.py N`.
- **Pieces**: at most **5 separate clusters** on screen. The middle of the
  screen stays clear.

## What must still be readable in a glance

Same moment as round 3. Every value must be on screen and readable, either
as a numeral or as a drawing that can be counted or read exactly:

| Value | How it may be shown |
|---|---|
| Lead Rat health 6 of 8 | countable (ribs, or any 8 countable parts), 2 lost in red; a numeral is optional |
| Colony 511 Adults, +4 Pups | numeral 511 required; Pups may be a small "+4" |
| Pestilence 11, Bones 13 (currencies) | numerals required, each with a tiny drawn emblem instead of a word (e.g. a flea or bubo drop; a bone) |
| Candle 0:53 of 2:00 | the candle drawing burnt to 0:53 of 2:00; numeral 0:53 recommended |
| Outcry 9 of 12 | countable (tallies, bell strokes, ...), the newest in red |
| Vigilance Wary, 2nd of 4 (Calm, Wary, Alarmed, Hunting) | a 4-state drawing (an eye half open, a bell, a lantern, ...) or the word *Wary* in red |
| Exterminator The Rat-catcher, Infection 23% | his drawn head/neck with the red bubo; 23% numeral recommended (the win condition) |
| Surge ready (hold LMB), Raid 40% back (E), Hide ready (E) | the three lancets; cooldown shown on the blade; the key as a tiny glyph |

The District name and year are shown in-engine only on arrival, so leave them
out. Order of importance for the eye: health, Candle, Infection, Outcry, then
the rest.

## Contrast without paper

The world scrolls under the HUD (light square, dark slate roofs, thatch,
trees, a crowd of rats). Without paper, each drawing and numeral carries its
own ground:

- a **solid cut-out rim** in pale paper colour hugging the drawing's own
  silhouette (SVG `feMorphology dilate` + flood, or a stroke with
  `paint-order: stroke`), 2-4 px; or
- a drawing designed to read on both (e.g. a black silhouette with a pale rim).

Not allowed: paper sheets, boxes, plates, soft blurred blobs, glows, drop
shadows, gradients for their own sake, taglines, full-height side panels,
anything like the old boxed HUD (`../frame_hud.png`).

Targets, measured on the render against the stroke's immediate ground (rim
included), WCAG relative luminance: numerals at least **7:1**, red text 4.5:1,
red marks 3:1, information-carrying drawings 4.5:1. Numerals at least 17 px cap
height. Must pass on both the normal and the **stress** frame (below).

## The six directions

Each must be clearly different from the other five, not the same layout with
new parts.

1. **Cut-outs.** Round 3 with the paper and words taken away: the four
   engravings cut out of the plate and laid straight on the world in the four
   corners, each with a thin pale rim, numerals in the scribe's hand beside
   them. The closest to round 3 and the baseline the others are judged
   against.
2. **One Figure.** Everything in a single corner: one anatomical composition
   (the opened rat, the candle burning beside or through it, the Outcry
   tallies scratched on the dissection board, the lancets laid out below)
   reads the whole state. The rest of the screen stays empty except a small
   Rat-catcher neck study while the boss is present.
3. **Bas-de-page.** All figures stand along the **bottom edge** only, like the
   drolleries at the foot of a manuscript page: a low, broken frieze of small
   drawings with gaps of open world between them. No band, no rule, no
   backing. The top of the screen is completely clear.
4. **Wounds.** The most disturbing. The drawings are the gauges and show
   state physically: the rat's lost ribs are torn out and bleeding red, the
   candle's wax runs, the bubo swells and weeps, the Outcry is cuts scored into
   skin. Hardly any numerals; the eye reads damage. Unpleasant but clear.
5. **Woodcut.** The drawings recut as bold black woodblock silhouettes with a
   pale rim (Holbein's Dance of Death), large flat shapes that read at a
   glance even at the corner of the eye, red as a second printed block. The
   strongest contrast of the six.
6. **Quill Sketch.** The fewest strokes: each drawing reduced to a quick,
   loose quill sketch of a few lines (still clearly the rat, the candle, the
   neck, the blades), red only for state. The lightest visual weight of the
   six; the HUD feels jotted, not engraved.

## Stress frame

`design_N.html#stress` flips the background vertically (a background layer,
not the HUD), so dark roofs sit under the top of the screen and the open
square under the bottom. Render both; both must pass.

## Technical

- Your files: `design_N.html`, `design_N.png`, `design_N_stress.png` in this
  folder (`docs/work/hud/round4/`) and generators in `src/design_N_*`.
  1920x1080, body margin 0, background `url(../frame_nohud.png)`, no scaling.
  Self-contained HTML + CSS + inline SVG. No JS libraries, no external URLs,
  no downloaded assets.
- Reuse code from `../round3/src/build.py` and `../round2/src/design_3_draw.py`
  and `design_5_plate.py` freely by copying into your own `src/design_N_*`
  files. Don't edit any round 2 or round 3 file.
- Fonts: installed fonts only (Palatino Linotype, Constantia, Georgia, Cambria,
  Sitka, Gabriola, Sylfaen, Times New Roman, Ink Free). Hand lettering as SVG
  glyph outlines, as round 3 does.
- Render in Chrome (both frames):
  `python ../tools/render.py N` (from `round4/src`, or give the full path).
  It uses a private profile dir and deletes it after. If your sandbox cannot
  launch Chrome, use a fallback renderer, but only SVG/CSS that Chrome renders
  identically: I re-render and judge in real Chrome.
- Tag each numeral and information-carrying drawing with `data-box="name"` and
  `data-group` (`num`, `redtext`, `redmark`, `gauge`), then run
  `python ../tools/contrast.py N`; it exits non-zero on a failure.
- Do at least three render-and-review rounds with zoomed crops of every
  cluster, on both frames. Count your words and check your footprint.
- Stay strictly inside your own files; five other designers work in this
  folder at the same time. Don't commit, don't launch Godot.

## Deliver

The files above, and in your final message: the design's name, two sentences
on the idea, the word count, the footprint, the contrast table, and anything
still weak.
