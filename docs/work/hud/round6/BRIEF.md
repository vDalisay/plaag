# HUD round 6: six generations of Woodcut icons (2026-12-01)

The user picked round 5 **#4 Woodcut icons** (`../round5/design_4.png`,
generator `../round5/src/design_4_build.py`; open both, and
`../round5/closeups.png`, and `../frame_nohud.png`, before you start):

> I like 4 but I still think it's too cluttered, but more so due to
> information fatigue. E.g. no need to show ability cooldown stuff through the
> HUD, so remove it. And it's now a bit too small, so iterate on this idea
> further with more generations.

## What to keep from #4

- The woodcut voice: bold black silhouettes with a pale cut-out rim, rubric
  red as the second printed block, numerals in the cut, heavy hand.
- The timer with the flame rising from its zero: the single biggest read.
- The Rat-catcher's woodcut head with the red bubo and a thin Infection
  gauge, top centre, only while he lives.
- Health as ribs at the Lead Rat (screen centre), with lost ones in red.
- Zero persistent words.

## What changes

- **No abilities on the HUD.** Surge, Raid and Hide and their cooldowns are
  gone. (In-game the Lead Rat's own animation and a sound carry that.)
- **Less to read at once.** Information fatigue, not just pixel count, is the
  problem. Every resident value costs attention every second. Make most
  values contextual: they appear when they change or matter, and leave. Show
  this frame with only what would be on screen right now, and state in your
  final message what is resident and what triggers each contextual value.
- **Bigger.** #4 was too small. Woodcut needs size to read: icons roughly
  40-72 px, the timer numeral at least 48 px cap height, any other numeral at
  least 24 px. Fewer things, each larger.

## The moment

Same moment: Candle 0:53 of 2:00 · Lead Rat health 6 of 8 (just lost one) ·
Colony 511 Adults, +4 Pups just born · Pestilence 11, Bones 13 · Outcry
9 of 12 · Vigilance Wary (2nd of 4) · the Rat-catcher present, Infection 23%.
The camera follows the Lead Rat, so in-game he is at the screen centre
(960, 540); draw anything that belongs to him around that point (the frame
has no character there).

## Six generations

Each is a different answer to "what does the player need to see right now".
Clearly different from each other; all in #4's woodcut voice.

1. **#4, grown.** The same layout as #4 with the abilities removed and
   everything about 1.5x. The baseline.
2. **Two reads.** Only the timer and health are resident. Everything else is
   contextual; in this frame that is the boss gauge, the +4 and the Outcry
   (alarm is rising). The quietest.
3. **The crown.** One centred woodcut line at the top: health (the rat's
   ribs), the timer, the Colony. Nothing at the Lead Rat and nothing in the
   corners except contextual pickups.
4. **Red means now.** Ink for what is resident (timer, Colony); red woodcut
   cuts appear only for danger: lost health, the Outcry near full, the boss.
   The eye is drawn by colour, not by quantity.
5. **Three seals.** At most three large woodcut emblems, each a whole value
   with its numeral cut into it (e.g. the candle carrying 0:53, the rat
   carrying 511 and its ribs, the bell carrying the Outcry), placed with lots
   of space around them.
6. **The rat's own mark.** Health and the Outcry live at the Lead Rat as one
   bold woodcut mark (ribs plus a bell or cut-count), the timer top centre,
   nothing else resident. The player never looks away from the swarm except
   for time.

## Rules

- **Words: 0** (numerals only).
- **Footprint: at most 3%** of the frame (`python ../tools/footprint.py N`,
  round 6 tools in `round6/tools/`, limit 3.0).
- **Clusters: at most 3**, counting anything at the Lead Rat as one.
- No glows, blurred blobs, drop shadows, gradients for their own sake,
  panels, paper, plates, boxes, frames, taglines.
- Contrast: numerals at least 7:1, red text 4.5:1, red marks 3:1, drawings
  carrying information 4.5:1, measured against the stroke's immediate ground
  (the pale rim). Both the normal and the **stress** frame
  (`design_N.html#stress` flips the background layer vertically, not the
  HUD) must pass.

## Technical

- Your files: `design_N.html`, `design_N.png`, `design_N_stress.png` in
  `docs/work/hud/round6/`, generators in `round6/src/design_N_*`.
  1920x1080, body margin 0, background `url(../frame_nohud.png)`, no scaling.
  Self-contained HTML + CSS + inline SVG. No JS libraries, no external URLs,
  no downloaded assets.
- Copy freely from `../round5/src/design_4_*.py` (and other rounds' src)
  into your own files. Don't edit other rounds.
- Fonts: installed only (Palatino Linotype, Constantia, Georgia, Cambria,
  Sitka, Gabriola, Sylfaen, Times New Roman, Ink Free); numerals as SVG glyph
  outlines like #4.
- Render: `python docs/work/hud/round6/tools/render.py N`. If your sandbox
  can't launch Chrome, use a fallback limited to SVG/CSS that Chrome renders
  the same; I re-render and judge in Chrome.
- Tag numerals and information-carrying drawings with `data-box` and
  `data-group` (`num`, `redtext`, `redmark`, `gauge`); run
  `tools/contrast.py N` and `tools/footprint.py N`.
- At least three render-and-review rounds with zoomed crops on both frames.
  For every mark ask: would the player miss it right now? If not, remove it.
- Stay strictly inside your own files; five other designers work in this
  folder at the same time. Don't commit, don't launch Godot.

## Deliver

Final message: the name, two sentences on the idea, what is resident and
what is contextual (and the triggers), word count, footprint, contrast
table, anything still weak.
