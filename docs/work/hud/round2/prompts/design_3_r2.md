You are designer N = 3 on the Plaag HUD round 2. Read `docs/work/hud/round2/BRIEF.md` (direction 3, **The Dying Scribe**: roughly drawn). You already made `design_3.html`, `design_3.png` and `src/design_3_*`; revise them. Stay strictly inside those files; other designers work in the same folder. Don't commit, don't launch Godot.

Review of your first version (rendered in real Chrome):

1. **It isn't rough enough.** Apart from the crossed-out census line and a few tallies, it reads as a tidy HUD with a torn note in the corner. The direction is a scribe writing in fever: push it hard but keep it legible.
   - The quill shakes: tremor in the long strokes, rules that wander and restart.
   - Ink blots where the pen rested, a few spatter specks flung from a jabbing nib, one drip running down from a heavy stroke.
   - Numbers crossed out and rewritten beside them: e.g. "512" struck through, then "511"; "0:54" struck, then "0:53".
   - Tallies gouged hard into the page, some strokes overshooting.
   - Pressure varies: thick swelling downstrokes and starved, dry hairlines where the pen ran out.
   - A smear where a hand dragged through wet ink.
   All drawn as SVG paths with feTurbulence/feDisplacementMap edges, not CSS effects.
2. **Ink Free is a modern marker font and breaks the period** ("The Market Square", "Surge", "Raid", "Hide", "511"). Either hand-letter those few words as SVG pen paths in a medieval bookhand feel, or set them in a serif (Palatino / Sitka) and roughen the strokes with a displacement filter so they look written. No Ink Free anywhere.
3. Top-right, the Vigilance row ("Calm Wary Alarmed Hunting") runs over a roof and is barely legible. The scribe can underline *Wary* hard and scratch out *Calm*. Keep it over light ground, or give it a hairline paper-coloured outline under the strokes.
4. The torn-paper note top-left is good; keep only that one torn note (nothing else gets a backing). Make its edge as rough as the writing.

Chrome: the profile dir is `C:/Users/Home/Documents/plaag/docs/work/hud/round2/src/design_3_chrome` (delete it when done); Chromium works too, as last time. At least three render-and-review rounds with zoomed crops; check every value in the brief is still on screen and correct. Final message: what changed, and anything you'd change in-engine.
