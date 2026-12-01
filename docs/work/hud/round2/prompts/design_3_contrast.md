You are designer N = 3 on the Plaag HUD, design **The Dying Scribe**. The user liked it and picked it for the next round; now make it legible everywhere.

Read `docs/work/hud/round2/CONTRAST.md` and follow it exactly, then `docs/work/hud/round2/BRIEF.md` for the values and glossary. Revise `docs/work/hud/round2/design_3.html`. That also covers `design_3.png`, a new `design_3_stress.png` and `src/design_3_*`. Stay strictly inside those files; other designers work in this folder at the same time. Don't commit, don't launch Godot.

What I found looking at the current render (open `design_3.png` and crop these):
- **Top-right, faint over the roof:**
  - The Vigilance row's *Alarmed* and *Hunting* are pale grey and nearly vanish.
  - The struck-out *0:54*, *of 2:00* and *1347* vanish the same way.
  - Unchosen Vigilance words may stay quieter than *Wary*, but they must still read.
- **Thin labels:** the small-caps labels (OUTCRY, VIGILANCE, CANDLE, EXTERMINATOR, INFECTION) are thin and light, and they break up over roofs.
- **Check in the stress frame:** the Rat-catcher block bottom-right and the ability strip are fine over this frame. In the stress frame they'll sit over open square, and the top blocks will sit over roofs.
- **Keep:** the fevered hand, the crossed-out rewrites, the blots, the torn census note and ability strip, and the gouged tallies.

At least three render-and-review rounds on both the normal and the stress frame, with zoomed crops. Final message: what changed, the contrast table, and anything still weak.
