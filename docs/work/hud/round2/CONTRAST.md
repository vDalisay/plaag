# Round 2b: contrast pass on designs 3, 5 and 6 (2026-12-01)

The user picked **3 The Dying Scribe**, **5 The Anatomist's Plate** and
**6 Rotting Marginalia** from round 2 and said "some might lack contrast".
Improve each one's legibility without losing its character.

## The rule

The world scrolls under the HUD. Any element can end up over light
parchment, dark slate roofs, bright thatch, green trees, smoke or a crowd
of rats. Every word, number and gauge must read at a glance at 1080p over
all of those, not only over the background the mockup happens to show.

Targets, measured on the rendered PNG:
- **Contrast:** ink against the glyph's immediate background (what surrounds
  the strokes, halo or backing included), using the WCAG relative-luminance
  formula. At least 4.5:1 for text under 24 px; at least 3:1 for larger text
  and for gauges.
- **Size:** no essential text under 15 px cap-to-baseline. Tiny flavour
  captions (e.g. "Fig. II. Bubo cervicalis") may be smaller, but still at
  least 4.5:1.
- **Live values** (0:53, 6/8, 9/12, 511, 23%, ability states) are the
  highest-contrast things on screen.

## How to get there in each design's own language

Allowed:
- **Halo:** a solid halo, from a hairline up to 3 px, in the page colour under
  dark ink (or in ink colour under light type), via SVG stroke and
  `paint-order: stroke`. Solid, not blurred.
- **Backing object:** an object that belongs to the style, placed under a
  group:
  - #3: torn paper notes like the census note, pasted crooked;
  - #5: a pinned specimen label or engraved plate;
  - #6: a scraped, bitten vellum patch or slip (the scroll already works).
- **Stronger type:** heavier strokes, bigger values, fewer weights.
- **Fewer, more solid blocks.**

Not allowed:
- soft blurred blobs, cream fades, glows, drop shadows;
- full-height side panels;
- anything that looks like the old boxed HUD (`../frame_hud.png`).

Keep each design recognisably itself; the user liked them.

## Prove it

1. Render the normal frame: `design_N.png`.
2. Render a **stress frame**: `design_N_stress.png`.
   - It is the same HTML with the background flipped vertically, so the dark
     roof row sits under the top HUD and the open square under the bottom one.
   - Add a toggle: `design_N.html#stress` applies `transform: scaleY(-1)` to a
     background layer, not to the HUD.
   - Both renders must pass.
3. Write `src/design_N_contrast.py`.
   - It takes the list of text and gauge boxes.
   - For each box, on both renders, it reports the ink luminance against the
     background around the ink inside that box.
   - Fix anything under target, then paste the final table into your final
     message.

Render command (Chrome). If your sandbox can't launch Chrome, use your existing
fallback renderer, but use only SVG/CSS that Chrome renders the same way: the
reviewer checks in real Chrome.

```
"/c/Program Files/Google/Chrome/Application/chrome.exe" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 --window-size=1920,1080 --user-data-dir="C:/Users/Home/Documents/plaag/docs/work/hud/round2/src/design_N_chrome" --screenshot="C:/Users/Home/Documents/plaag/docs/work/hud/round2/design_N.png" "file:///C:/Users/Home/Documents/plaag/docs/work/hud/round2/design_N.html"
```

For the stress frame, use the same command with `design_N.html#stress` and
`design_N_stress.png`. Delete the profile folder when done.

The original brief, values and glossary are in `BRIEF.md` in this folder.
Every value from it must stay on screen and correct.
