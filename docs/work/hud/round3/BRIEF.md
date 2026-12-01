# HUD round 3: The Scribe's Anatomy (2026-12-01)

One design that combines two round-2 designs the user picked, with a major
step up in contrast and a little colour. This is the direction the game's HUD
will be built from, so it has to be right.

## What the user said

> I like the font and paper feel of #3 but I like the drawings of #5, can you
> combine it? In terms of conveying gameplay information and contrast I think
> it should have a major improvement with contrast and some color (brighter
> red for some detailed and noteworthy points for example).

## The two sources (in `../round2/`)

- **#3 The Dying Scribe** (`design_3.html`, `design_3.png`, generator
  `src/design_3_draw.py`). Take its **lettering and paper**:
  - the shaking hand-written type, drawn as glyph outlines with per-letter
    jitter, lean and pressure;
  - the small caps labels (Constantia bold) and the italic script values
    (Palatino italic / bold italic);
  - the torn notes from one sheet: deckled, fibrous, with a dark broken edge;
  - the scribe's marks: crossed-out and rewritten numbers, gouged tallies,
    *Calm* scratched out and *Wary* underlined, blots, spatter, thumbprint,
    drips, wandering rules.
- **#5 The Anatomist's Plate** (`design_5.html`, `design_5.png`, generator
  `src/design_5_plate.py`). Take its **drawings**:
  - the rat pinned on its back and opened, its ribs as Lead Rat health,
    numbered on leader lines, with lost ribs as empty sockets;
  - the Rat-catcher's engraved neck study with the bubo as Infection;
  - the lancet blades for the abilities (Raid's edge 40% honed back);
  - the graduated candle clock for the Candle;
  - the Fig. captions.
- Drop #5's printed specimen labels and its pins; the paper is #3's torn
  notes now. Drop #5's typefaces; the type is #3's hand.

The result should read as one object: a plague scribe's notebook, the
anatomist's engravings pasted or drawn into it, the margin notes in a fevered
hand. Not two styles side by side.

## Colour: rubrication

Medieval scribes wrote in iron-gall black and picked out what mattered in red
(rubrics). Use that rule; it is the period's own way to flag what matters.

- **Ink**: a near-black iron-gall (darker than #3's brown-black), for all
  normal text and drawing.
- **Rubric red**: a bright vermilion/cinnabar red, clearly brighter and more
  saturated than the old dull brick red, but still a pigment, not a neon UI
  red. Use it only for what is noteworthy or dangerous right now:
  - the lost health (the two empty rib sockets and their struck numerals),
  - the Rat-catcher's bubo and Infection 23% (Infection is the win
    condition: make it the one red number),
  - the Outcry: the tallies that bring the Exterminator closer (e.g. the
    last stroke or the 9 / 12 itself), and the active Vigilance tier *Wary*
    with its underline,
  - the Candle flame,
  - a scribe's rubric initial or paragraph mark (¶) at the start of each note
    is welcome; keep it small.
  Red never fills large areas and is never used for decoration alone. If
  everything is red nothing is.
- Optionally **one** second, muted accent if it really earns its place (for
  example a dull gilt or verdigris for the currencies). No more than that.
- Every red element must still pass contrast on its own ground.

## Contrast: a major step up

Round 2 passed WCAG AA. This round aims higher. Measure on the rendered PNG,
ink against its immediate ground (halo or paper included), with the WCAG
relative-luminance formula.

- **Live values** (511, 6 / 8, 11, 13, 0:53, 9 / 12, Wary, 23%, Ready, 40%):
  at least **9:1**, and they are the darkest/strongest things on screen.
- **Labels and all other essential text**: at least **7:1** (WCAG AAA).
- **Red elements**: at least 4.5:1 for red text, 3:1 for red marks.
- **Gauges and drawings that carry information** (ribs, tallies, candle,
  blades, bubo): at least 4.5:1.
- **Size**: no essential text under 17 px cap height; live values clearly
  bigger than their labels.
- **Paper**: the torn notes are a lighter, more opaque paper than #3's so
  the ink sits on a clean ground; keep their texture subtle under text.
  Drawings sitting on the world get a solid cut-out margin (#5's
  feMorphology dilate) at least 3 px.
- **Gameplay reading**: the eye should find, in this order, health, the
  Candle, Infection, the Outcry, then the rest. Use size, weight and red to
  build that order.

Hard rules (from the user's earlier feedback): no glows, no blurred blobs,
no drop shadows, no gradients for their own sake, no taglines, no full-height
side panels, nothing like the old boxed HUD (`../frame_hud.png`). Nothing in
the middle of the screen where the Colony plays. Keep the number of paper
pieces small (three or four).

## Values (same moment as before; see `../round2/BRIEF.md` for meanings)

Lead Rat health 6 / 8 · Colony 511 Adults, +4 Pups · Pestilence 11 ·
Bones 13 · Candle 0:53 of 2:00 · The Market Square, 1347 · Outcry 9 / 12 ·
Vigilance Wary (Calm, Wary, Alarmed, Hunting) · Exterminator: The
Rat-catcher, Infection 23% · Surge (hold Left Mouse, ready), Raid (E, 40%
back), Hide (E, ready). Use the glossary words exactly.

## Technical

- Write `design.html`, `design.png`, `design_stress.png` and generators in
  `src/` in this folder (`docs/work/hud/round3/`). Background
  `url(../frame_nohud.png)`; `design.html#stress` flips the background
  vertically (the HUD stays put). Self-contained HTML + inline SVG.
- Reuse code from the two generators freely (copy into `src/`; don't edit
  round 2's files).
- Render in Chrome with your own profile dir:
  `"/c/Program Files/Google/Chrome/Application/chrome.exe" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 --window-size=1920,1080 --user-data-dir="C:/Users/Home/AppData/Local/Temp/hud_r3_<yours>" --screenshot="<out>.png" "file:///C:/Users/Home/Documents/plaag/docs/work/hud/round3/design.html"`
  (append `#stress` for the stress frame). Delete the profile dir after.
- A contrast checker `src/contrast.py` that reads boxes from the page (as
  #5's did via `data-box`) and checks the targets above on both frames, red
  elements included, and exits non-zero on a failure.
- Installed fonts only (see `../round2/BRIEF.md`).
