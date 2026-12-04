# Review

Nothing drawn is done until it has been filmed in the game and held against this. Read the godot tooling guidance and the gameplay verification policy before launching anything.

## Before the film

`preview.py <kind> all 38` for the sheet of poses, then three yaws (1.3, 2.7, -0.8), then 10, 20 and 32 pixels a metre. Fix what those show first; the engine is for hatch, page pass, street and neighbours.

## Film

- `--endless-probe --god --boss-gallery=<kinds> --gallery-tag=<t>` stops the street and shoots every drawing of the named Exterminators, then each beside townsfolk, a Reaper and great rats at 13, 34, 55 and 70 m; `--gallery-poses=` picks drawings.

- Through `tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080`, hidden desktop, short limit; one run with many shots. `--endless-probe --town-probe --god --seed=43 --start-at=<s> --town-shots=<s,s,s> --town-tag=<name>` saves to `builds/shots`; `--town-boss=<s>` brings an Exterminator, `--town-send=<kind:size@s>` a Band, `--town-watch=street|roof|engine` stands near; `--grant=<perks>` holds Perks; `--town-rats=<n>` adds that many Adults, which sets the zoom; without `--town-probe` nothing is saved; `--film-every=<s>` films evenly. `--perf-crowd=400 --perf-adults=220` is the crowded late street and prints frame rates. An effect under half a second is filmed with `Engine.time_scale = 0.12` around the shots, or the late drawings are all the film catches.
- Four views: 13 m, 34 m, 55 m and 70 m. At each a still of every pose, with **townsfolk standing beside the figure and one loved figure in the frame** (a Shroud, a great rat, an archer company). Sheet at 12 fps for anything that moves.
- Twice more: over a pale street and over the black swarm. Once with reduced motion.
- Crop at 100 % beside the loved sheet, same zoom. Squint: which one jumps out as a different hand? If yours does, redraw.

## Thresholds

| Test | Pass |
|---|---|
| Silhouette at 40 px, filled black | named at once; told from every other figure |
| Black share of the figure | 60-80 % (a pale figure is the same print turned round) |
| Colour share | 1-5 %, one or two places, right ink (a gaping mouth to 10) |
| Grey share | under 20 % |
| Largest unbroken black | 40 % or more |
| Smallest meaningful cut at the widest view | 2 px or more |
| Rim | 2-4 px, no second one inside, invisible on paper |
| Cuts | every one tapers; no two neighbours equal; none floats |
| Action line, wind-up to hit | turns 40 degrees or more; wind-up read without the mark |
| Beside townsfolk | 1.5-2 times as black and as bold, as detailed as they are |
| Colours on the screen | black, paper, grey, red, enemy ink, crown; no white, no amber |
| Frame it starts on | under 20 ms; late street 90 fps or more |

Measure shares by cropping the figure's box from a shot, counting pixels (black L < 62 of 255, bone > 175, red r > 110 and r-g > 60, else grey) and dividing by a polygon drawn round the figure: a box counts the paper and is worthless.

## Report

In the handover: the sheet (under `docs/work/.../playtestN/<lane>/`), the numbers against the table, what still looks different from the loved figure in the frame and why. "It reads" is not evidence; the sheet is.

## Reject list

If any is true, redraw: it looks like a sticker or a vector icon; cut like glass; even outline; coloured clothing; cartoon face; mirror halves; texture quieter or cleaner than the townsfolk; it hovers; the pose could be a resting pose of any other figure; it needs its label to be known.
