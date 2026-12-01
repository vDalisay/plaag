# HUD design brief, round 2 (Plaag, 2026-12-01)

Six new HUD directions for the in-Round HUD, drawn at real fidelity over a real
game frame. The user picks one (or a mix) to build in Godot.

## What happened in round 1

Five directions were drawn (`../design_1..5.png`). The user liked two of them
and wants this round to grow out of those:

- **`../design_3.png`, Ink of the Chronicler** (Salt & Sanctuary): no panels;
  the HUD is brushed straight onto the page in the game's own ink, like a
  scribe's marginal notes. Brush-stroke health bar, Outcry as tally marks,
  Vigilance as a row of words with the current one underlined, round ink-ring
  ability badges. Weak spot: a faint lightened patch behind the abilities where
  they sit over dark roofs.
- **`../design_5.png`, Memento Mori**: the quietest. Four engraved corners of
  spaced small-caps type with small emblems (skull, candle, rat, crossed
  bones), year in Roman numerals, hairline rules, red used only for Infection.
  Weak spot: soft cream fades behind the bottom corners read as blotches.

Open both PNGs (and `../design_3.html`, `../design_5.html` to see how they
were made) before you start. They are the main references, together with the
original ones: **Salt & Sanctuary, Dark Souls, Fear & Hunger**. The HUD must
evoke dark medieval fantasy, minimalist gothic and dark emotions.

The user asked for the six to spread across three moods: some **more
disturbing**, some **more roughly drawn**, some **more minimalistic**. Each of
the six has its own assigned direction below. They must be clearly different
from each other and from round 1: not the same layout with a new font.

## The six directions

1. **The Parish Ledger** (minimal). The HUD as a plague-year death register
   kept in the margins: ruled hairlines, a clerk's columns, old-style figures,
   small caps, entries and sums. Type and rules only, almost no pictures. The
   quietest of the six; quieter than design 5.
2. **The Bleed** (minimal, unsettling). Almost nothing on screen. Health is ink
   soaking in from the screen edges (more ink as the Lead Rat is hurt), the
   Candle a single thin wick-line burning along one edge, numbers tiny and few.
   The world carries the mood; the HUD is felt more than read, but every value
   must still be findable in a glance.
3. **The Dying Scribe** (rough). The scribe's notes from design 3, but written
   in fever: frantic quill strokes, blots and spatter, crossed-out and
   rewritten numbers, tallies scratched hard into the page, a shaking hand.
   Rough but still legible and still a coherent layout.
4. **Danse Macabre** (rough and disturbing). Woodcut marginal figures in heavy
   carved black line: a skeleton in a corner holding the Candle, Death leading
   the Rat-catcher by the hand, the bell for the Outcry. Crude woodblock
   cutting, few figures, used sparingly so it stays a HUD and not a frame.
5. **The Anatomist's Plate** (disturbing, precise). A physician's engraving:
   a small dissected-rat diagram whose numbered parts are the Lead Rat's
   health, fine leader lines to labels, a bloodletting chart, the
   Rat-catcher's Infection drawn as a swelling bubo on a figure outline.
   Clinical, cold, unpleasant.
6. **Rotting Marginalia** (disturbing). A manuscript margin being eaten:
   drolleries and border rules, initials with bitten edges, mould and
   wormholes creeping in, flies, a rat drollery chewing the border. The rot is
   a readout too (it spreads with the Outcry, say). Beautiful going bad.

## What the user has said before about UI (still in force)

- Rough, low-fidelity sketches were rejected ("none of these look good").
  Mockups must look like a shipped game's HUD.
- No flashy "AI-generated" flourishes: no glows, no lens flares, no gratuitous
  red slashes, no taglines, no decorative bullet lists, no
  gradients-for-the-sake-of-it. Restraint, quiet confidence. ("Rough" and
  "disturbing" come from the drawing and the subject, not from effects.)
- They like the Upgrade Tree screen (parchment medallions, serif type).
- They dislike the current HUD (`../frame_hud.png`: boxed panels, a big red
  top bar, a tier strip, a boss box). Don't repeat its layout.

## The game

Plaag: you steer a Lead Rat leading a Colony of hundreds of rats, spreading
the Black Death through a medieval town in short timed Rounds. The world is a
top-down ink illustration on warm, light parchment (see `../frame_nohud.png`,
a real 1920x1080 frame with no HUD). The world look is signed off and stays.

## What the HUD must show (sample values for the mockup)

Show one busy-but-real moment, all of it at once:
- **Lead Rat health**: 6 of 8 (discrete points; it is hit a few times a Round).
- **Colony**: 511 Adults, +4 Pups (Pups are young rats).
- **Pestilence** (common currency): 11. **Bones** (rare currency): 13.
- **Candle** (the Round's timer, burns down): 0:53 left of 2:00.
- **Outcry** (town's alarm; fills as people die; when full the Exterminator
  boss comes): 9 / 12, in **The Market Square** (District name). Year 1347.
- **Vigilance** (how alert the town is): 2nd of 4 tiers: Calm, *Wary*,
  Alarmed, Hunting.
- **Exterminator** boss is present: **The Rat-catcher**, Infection 23%
  (the player wins by infecting him to 100%; he can Cleanse himself).
- **Abilities**: Surge (hold; ready), Raid (on cooldown, ~40% back),
  Hide (ready). Keyboard prompts: Surge = hold Left Mouse, Raid/Hide = E.
- Optional: one transient notice, e.g. "A house has fallen".

Glossary words to use exactly: Lead Rat, Colony, Pups, Pestilence, Bones,
Candle, Outcry, Vigilance, Exterminator, Infection, Surge, Raid, Hide.

## Legibility over the dark roofs

The bottom of the frame is a row of dark roofs, and both liked designs had
their weakest spot there (lightened patches, cream blotches). Solve it in a
way that belongs to your direction, e.g. a hairline paper-coloured outline
under the type (CSS `paint-order: stroke` / SVG stroke), a torn paper strip
or label that is clearly an object, placing elements where the page is light,
or making the element dark-on-dark on purpose. No soft blurry blobs.

## Technical

- Write your files in this folder (`docs/work/hud/round2/`): `design_N.html`
  and `design_N.png` for your assigned N. 1920x1080, body margin 0,
  background `url(../frame_nohud.png)` (no scaling). Self-contained: CSS +
  inline SVG only, no external URLs, no JS libraries, no downloaded assets.
  Hand-drawn feel can come from SVG paths and SVG filters
  (feTurbulence/feDisplacementMap for rough ink edges). Generating SVG paths
  with a small Python script is fine; keep any generator in
  `round2/src/design_N_*.py`.
- Fonts: only fonts installed on this Windows machine: Palatino Linotype,
  Constantia, Georgia, Cambria, Sitka (has optical sizes via font-family
  "Sitka Banner"/"Sitka Display"/"Sitka Small"), Gabriola, Sylfaen,
  Times New Roman, Ink Free. No blackletter is installed; don't fake one with
  a non-blackletter font. Hand-lettering may be drawn as SVG paths if it
  looks right.
- Render with your own Chrome profile dir so parallel renders don't clash:
  `"/c/Program Files/Google/Chrome/Application/chrome.exe" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 --window-size=1920,1080 --user-data-dir="C:/Users/Home/Documents/plaag/docs/work/hud/round2/src/design_N_chrome" --screenshot="C:/Users/Home/Documents/plaag/docs/work/hud/round2/design_N.png" "file:///C:/Users/Home/Documents/plaag/docs/work/hud/round2/design_N.html"`
- Delete your `src/design_N_chrome` profile folder when you are done.
- Look at your PNG, crop-zoom the HUD regions (Python PIL is available) and
  iterate until it looks shippable: readable at 1080p, crisp, aligned,
  consistent. At least three review rounds. Check every value from the list
  above is on screen and correct.
- The HUD must not hide the middle of the screen where the Colony plays.
- Don't touch any file outside `docs/work/hud/round2/design_N.*` and
  `docs/work/hud/round2/src/design_N_*`. Other designers are working in this
  folder at the same time. Don't commit.

## Deliver

`design_N.html`, `design_N.png`, and in your final message: the design's name,
2-3 sentences on the idea and how it answers the references, and anything
you'd change if built in-engine.
