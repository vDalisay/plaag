You are designer N = 3 on the Plaag HUD round 2. Read `docs/work/hud/round2/BRIEF.md` (direction 3, **The Dying Scribe**: roughly drawn). Revise your `design_3.html`, `design_3.png` and `src/design_3_*` (stay strictly inside those files; other designers work in this folder; don't commit, don't launch Godot).

Review of your second version (rendered in real Chrome): real progress. Keep these: the struck-out 512 → 511 with the smear, the struck 0:54 → 0:53, the scratched-out *Calm* and gouged *Wary* underline, the torn census note, the skinny candle, and the gouged tallies.

It still reads as a *neat* hand with a few accidents. The user asked for some designs to be "more roughly drawn", and this is the rough one, so push one step further. Keep every value legible and the layout as it is.
1. The serif lettering is too clean and even; it reads as type with a filter. Make the hand visibly shake: per-glyph baseline jitter (±2 px), slight rotation per word, letters that are heavier where the nib was pressed. Some ink pooling at stroke ends, and an occasional doubled stroke where the scribe went over a letter twice.
2. More blots and spatter, placed with intent:
   - one big blot beside the Colony count, where the quill was dropped;
   - a fan of fine spatter flung toward the top-right from a jab at the Outcry tallies;
   - a thumbprint smudge in grey ink on the torn note;
   - a second drip under the Rat-catcher's name.
   Use textured fractal-noise edges, not round CSS dots.
3. The ability row (Surge / Raid / Hide) is the cleanest thing on screen and floats on the roofs. Write it on a second, smaller torn strip of the same paper as the census note, pasted crooked at bottom-left, or scrawl it with the same shaking hand and give the strokes a hairline paper-coloured outline. Raid's 40% recharge should be a stroke still being written: a partly drawn line that ends in a wet blob.
4. The rules everywhere should wander, double back and restart, like the one under the census.

Chromium worked for you last time; use the profile dir `C:/Users/Home/Documents/plaag/docs/work/hud/round2/src/design_3_chrome` and delete it when done. At least two render-and-review rounds with zoomed crops; check every value in the brief is still there. Final message: what changed.
