# HUD round 5: minimal, the Nodebuster-like way (2026-12-01)

Six new HUD directions. The user liked round 4's **1 Cut-outs, 2 One Figure,
3 Bas-de-page and 5 Woodcut** (`../round4/design_{1,2,3,5}.png`; open all
four and `../frame_nohud.png` first) but:

> I'm not sold on any of them yet. Still too cluttery. Minimalize it. Use
> inspiration from other Nodebuster-like games and how they present their HUD
> in game and present information.

## What "Nodebuster-like" teaches

Plaag's loop is the same family: short timed runs (a Round is a 2:00
Candle), a swarm, currencies spent between runs on an upgrade tree, a boss.
Nodebuster, Astro Prospector, Minutescape, Vampire Survivors, Brotato,
20 Minutes Till Dawn and Holocure all present a run with very little:

1. **The run timer is the one big thing.** One number (or one thin bar)
   in a fixed place, usually top centre. It is the run.
2. **Health lives on or next to the player**, small: a few pips or a short
   bar under the character, because that is where the eye already is.
3. **One currency counter**, an icon and a number, in a corner. Pickups pop
   a small "+n" at the player or by the counter and fade.
4. **Contextual, not permanent.** Things appear when they matter and leave
   when they don't: the boss bar exists only while the boss is alive (top
   centre, a thin bar with a tiny name or portrait); a level-up or alarm is a
   short flash, not a resident widget.
5. **Abilities are a few small icons with a cooldown sweep**, no key text
   once learned.
6. **No decoration around HUD elements.** No frames, no labels, few clusters,
   lots of empty screen. One accent colour for danger.

Carry Plaag's voice into that grammar: the round 4 drawings (the opened rat
with ribs, the candle, the lancets, the Rat-catcher's neck and red bubo, the
woodcut silhouettes), iron-gall ink, a pale cut-out rim, rubric red only for
danger and loss. But the drawings shrink to icon size, appear only where they
carry a value, and the screen is mostly world.

## Budgets (hard limits, checked by me in Chrome)

- **Words: 0** persistent words. No *Wary*, no *hold*, no *LMB*, no *E*:
  key prompts are tutorial-only. Numerals are fine; keep them few.
- **Footprint: at most 2.5%** of the 1920x1080 frame differs from the bare
  frame (round 4 ranged 1.3-3.8%). `python ../tools/footprint.py N`
  (this round's tools are in `round5/tools/`; the limit is 2.5).
- **Clusters: at most 3** separate places on screen, counting anything drawn
  around the Lead Rat as one.
- **No glows, blurred blobs, drop shadows, gradients for their own sake,
  panels, paper, plates, boxes, frames, taglines.**

## The moment and what it needs

The same busy moment as before. Decide per value whether it is **resident**
(always on screen) or **contextual** (shown because something just happened
or the boss is alive), and draw this frame with the contextual ones visible
as they would be right now:

| Value | Note |
|---|---|
| Candle 0:53 of 2:00 | the run timer: the most prominent thing |
| Lead Rat health 6 of 8 | lost 2 in red; small; on or by the player, or a tiny countable mark |
| Colony 511 Adults (+4 Pups just born) | the size of the swarm; +4 may be a fading popup |
| Pestilence 11, Bones 13 | currencies; one tiny emblem each, or show only Pestilence resident and Bones only on pickup |
| Outcry 9 of 12 | how close the Exterminator is; contextual or a thin countable mark |
| Vigilance Wary (2nd of 4) | a state, not a word: e.g. the Outcry mark's colour/shape, an eye, the bell |
| The Rat-catcher present, Infection 23% | contextual boss gauge; the win condition |
| Surge ready, Raid 40% back, Hide ready | three small icons with a cooldown state |

The camera follows the Lead Rat, so in-game he is at the **screen centre
(960, 540)**. Anything drawn around him must be small, sit just below or
around that point, and leave the swarm readable. The frame shows no
character there; draw the HUD as if he stood at the centre.

## The six directions

Each must be clearly different from the other five.

1. **Corners, whispered** (from round 4 #1). Two corners at most, each one
   line: a tiny engraved icon and a numeral. The Candle top centre as one
   numeral with a small candle. The quietest version of the four-corner idea.
2. **The Plate in the corner** (from #2). Everything resident in one small
   corner vignette, half the size of round 4's: the rat whose ribs are health
   and the candle beside it. The boss gauge appears top centre only while he
   lives. Nothing else.
3. **The foot line** (from #3). One low line along the bottom centre, like
   Vampire Survivors' bar turned to ink: the candle and timer in the middle,
   a few icons either side. The top of the screen is empty except the boss
   gauge while he lives.
4. **Woodcut icons** (from #5). Bold black woodcut silhouettes at icon size
   (24-40 px), the strongest read of the six; red as the second block. Timer
   top centre, a few icons in one corner.
5. **On the rat.** Almost nothing on the screen edges. Health ribs, the
   ability lancets and a thin Candle arc form one small ring or crescent drawn
   under the Lead Rat at the screen centre, in ink with a pale rim, like a
   diagram drawn around the specimen. Only the Colony count (corner) and the
   boss gauge (while he lives) live elsewhere.
6. **The wick.** The Candle is a single thin burning line across the very
   top edge of the screen, its flame moving left as time burns; the Outcry
   is scored onto the same line. Everything else is as small as it can be.
   The most Nodebuster-like: one bar, one counter, the rest contextual.

## Contrast

Same rule as round 4: numerals at least 7:1, red text 4.5:1, red marks 3:1,
information-carrying drawings 4.5:1, against the stroke's immediate ground
(a pale cut-out rim, 2-4 px, is the expected way). Numerals at least 17 px
cap height; the Candle numeral clearly the largest. Both the normal and the
**stress** frame (`design_N.html#stress` flips the background layer
vertically, not the HUD) must pass.

## Technical

- Your files: `design_N.html`, `design_N.png`, `design_N_stress.png` in
  `docs/work/hud/round5/` and generators in `round5/src/design_N_*`.
  1920x1080, body margin 0, background `url(../frame_nohud.png)`, no scaling.
  Self-contained HTML + CSS + inline SVG; no JS libraries, external URLs or
  downloaded assets.
- Copy code freely from `../round4/src/design_{1,2,3,5}_*.py` and
  `../round3/src/build.py` into your own files. Don't edit other rounds.
- Fonts: installed only (Palatino Linotype, Constantia, Georgia, Cambria,
  Sitka, Gabriola, Sylfaen, Times New Roman, Ink Free); hand-lettered
  numerals as SVG glyph outlines as round 3/4 do.
- Render both frames: `python docs/work/hud/round5/tools/render.py N`.
  If your sandbox can't launch Chrome, use a fallback renderer limited to
  SVG/CSS that Chrome renders the same; I re-render and judge in Chrome.
- Tag each numeral and information-carrying drawing with `data-box` and
  `data-group` (`num`, `redtext`, `redmark`, `gauge`) and run
  `tools/contrast.py N` and `tools/footprint.py N`.
- At least three render-and-review rounds with zoomed crops on both frames.
  Ask of every mark: would the player miss it if it were gone? If not,
  remove it.
- Stay strictly inside your own files; five other designers work in this
  folder at the same time. Don't commit, don't launch Godot.

## Deliver

In your final message: the design's name, two sentences on the idea, which
values are resident and which contextual (and what makes each appear and
leave in-game), word count, footprint, contrast table, anything still weak.
