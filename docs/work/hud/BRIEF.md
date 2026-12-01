# HUD design brief (Plaag, 2026-12-01)

Five HUD directions for the in-Round HUD, drawn at real fidelity over a real
game frame so the user can pick one to build in Godot.

## The game

Plaag: you steer a Lead Rat leading a Colony of hundreds of rats, spreading
the Black Death through a medieval town in short timed Rounds. The world is a
top-down ink illustration on warm, light parchment (see `frame_nohud.png`, a
real 1920x1080 frame with no HUD). The world look is signed off and stays.

## What the user asked for

"UI designs for the HUD in game. References: Salt & Sanctuary, Dark Souls,
Fear & Hunger. It needs to evoke dark medieval fantasy, minimalist gothic and
dark emotions."

What the user has said before about UI:
- Rough, low-fidelity sketches were rejected ("none of these look good").
  Mockups must look like a shipped game's HUD.
- They dislike flashy "AI-generated" flourishes: no glows, no lens flares, no
  gratuitous red slashes, no taglines, no decorative bullet lists, no
  gradients-for-the-sake-of-it. Restraint. Fewer elements, quiet confidence.
- They like the current Upgrade Tree screen (parchment medallions, serif type).
- They dislike the current HUD (`frame_hud.png`: boxed panels, a big red top
  bar, a tier strip, a boss box). Don't repeat its layout.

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

## Technical

- Write `design_N.html` in this folder (`docs/work/hud/`), 1920x1080, body
  margin 0, background `url(frame_nohud.png)` (no scaling). Self-contained:
  CSS + inline SVG only, no external URLs, no JS libraries. Hand-drawn feel
  can come from SVG paths and SVG filters (feTurbulence/feDisplacementMap for
  rough ink edges) — keep it subtle.
- Fonts: only fonts installed on this Windows machine: Palatino Linotype,
  Constantia, Georgia, Cambria, Sitka (variable, has Banner/Display optical
  sizes via font-family "Sitka Banner"/"Sitka Display"), Gabriola, Sylfaen,
  Times New Roman, Ink Free. No blackletter is installed; don't fake one.
- Render with:
  `"/c/Program Files/Google/Chrome/Application/chrome.exe" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 --window-size=1920,1080 --screenshot="C:/Users/Home/Documents/plaag/docs/work/hud/design_N.png" "file:///C:/Users/Home/Documents/plaag/docs/work/hud/design_N.html"`
- Look at your PNG (Read tool), crop-zoom the HUD regions (Python PIL is
  available) and iterate until it looks shippable: readable at 1080p, crisp,
  aligned, consistent. At least two review rounds.
- The HUD must not hide the middle of the screen where the Colony plays.
- Don't touch any file outside `docs/work/hud/design_N.*`.

## Deliver

`design_N.html`, `design_N.png`, and in your final message: the design's name,
2-3 sentences on the idea and how it answers the references, and anything
you'd change if built in-engine.
