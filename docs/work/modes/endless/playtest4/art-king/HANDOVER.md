# The Maw King and the Living Tide, cut again

Branch `playtest4-art-king`. Only drawing changed; moves, damage, sizes and timing are as they were.

Sheets here: `king_before.jpg`, `king_after.jpg`, `tide_before_after.jpg`, `press_before_after.jpg`.

## What was cut

- **The Maw King** (`king_meshes.gd`, `king.gd`). One black sack of fur with one huge thing: the mouth, red in four cuts with bone teeth. He grows from a swollen rat (1.1) to the king (5.6) by the same mesh, its gut, mane, skull and jaw opening with his bulk. Small yellow crown, red rim kept, rings and swipes print under him so that nothing lies over his face. 12 fps poses for leap, sweep, bellow, retch, devour, hit and collapse. About 5,200 and 2,070 triangles.
- **His end.** `plates.gd` holds the page 1.25 s for the king's collapse; he falls on his back and his stitched belly is seen.
- **His plate and leaves** (`picker/src/rats.py`, `picker_cuts.gd`): a front-on, open-mawed sovereign and crown.
- **The Living Tide** (`tide_meshes.gd`, `tide_figures.gd`, `living_tide.gd`, `ink_tide_rat*`). One black breaker with three crests, 13 drawings, each with its mirror. The great crest stands at the end nearest the reader, so that from the side it is the hook of a wave. The lip is eight rats, one huge and two big; tails are the foam. Lit on one flank of each crest, the rest black. People who are carried lie on the lip (at most seven). Its runners are the crowd's little rats.
- **The Press** (`press.gd`). A rank of small black backs; one in seven is great and the line swells to its greatest in the middle. Its mouths are open before the line shuts.

## Hooks in files other lanes may be in

- `plates.gd` `_collapse`: a few lines, king only.
- `shaders/vfx_area.gdshader`: above height 11.5 only telegraphs (kinds 2, 6, 10, 11, 13, 16) print, so rings do not cover raised figures.
- `awakening.gd` `PLATES`: two rows. `picker_emblems.gd`: blubber burst moved.

## Measured (RTX 3070, 1080p, seven lanes running, so compare rather than trust)

| Run | fps | median ms | gpu p95 ms |
|---|---|---|---|
| Tide, 1,400 rats, stage 5: new | 67 | 14.2 | 4.4 |
| Tide, same, before this branch | 59 | 14.1 | 3.8 |
| King, stage 5 | 96 | 8.3 | 3.2 |
| King, late street 420-490 s | 71 | - | 4.4 |

The GPU is far under the 11.1 ms of 90 fps; the processor, shared with the other lanes and the street streaming, is what holds the numbers down. A rerun on a quiet machine should confirm the 90. The tide's drawings are cut on worker threads and inked one a frame while the awakening plays.
The profiling run of the tide exits with an access violation (0xC0000005) after its results are written; the code before this branch does the same, so it is not from here. Films exit cleanly. `--endless-check` passes on the final code.

Reduced motion: the tide's fur does not shake (`calm`), the king's poses hold; lower effects level halves the runners. These were read in code, not filmed.

## Weak

- At 1,000 Adults rolling away from the reader the tide is a black wall: its mouths are beyond it and the street under it is hidden. Two crests rolling at the reader overlap into one curtain.
- Broken flat (`crash`, `lie`) it is a black slab of fur with few marks.
- The king's bone prints somewhat grey beyond 34 m. Its ink outline was thinned (0.009) and looks better in the last film.
- He is a little spiky along the hem, and at bulk 1.1 the crown hides his head. From behind the mouth is only a crescent.
- Dead, he lies with his face foreshortened.
- The king's eating was seen in the quiet-street film only; the 13-70 m views were judged mostly in the previewer, and the Hellmouth was not filmed beside either of them.

## Seeing it without the engine

`preview/king_pv.py views|grow|small|<move> [yaw] [kick]` and `preview/tide_pv.py views|frames <yaw>|small` (run with `python -B`, pictures in the temp folder) draw the meshes as the shaders do. `figures.md` in the woodcut-art skill says how.

In the engine: `--endless-probe --king-film=...`, `--film-tide`, `--film-press --grant=press,press,press --rats=160`.
