# The Maw King and the Living Tide, cut again

Branch `playtest4-art-king`. Only drawing changed; moves, damage, sizes and timing are as they were.

Sheets here: `king_before.jpg`, `king_after.jpg`, `tide_wave.jpg` (30 right; 30 at the reader; 30 away; 100 right, at, away; 400; 1,000: rise, roll, thrown over, broken, lying), `tide_lip_splash.jpg` (third pass, the last word on lip and splash: 100 and 400 from the side at 34 m, 1,000 from the side at 70, away twice, the Colony still near 1,000 there), `tide_hellmouth_calm.jpg` (Hellmouth 34 m, the wave at 400 and 1,000; below, reduced motion), `press_before_after.jpg`.

## What was cut

- **The Maw King** (`king_meshes.gd`, `king.gd`). One black sack of fur with one huge thing: the mouth, red in four cuts with bone teeth. He grows from a swollen rat (1.1) to the king (5.6) by the same mesh, its gut, mane, skull and jaw opening with his bulk. Small yellow crown, red rim kept, rings and swipes print under him so that nothing lies over his face. 12 fps poses for leap, sweep, bellow, retch, devour, hit and collapse. About 5,200 and 2,070 triangles.
- **His end.** `plates.gd` holds the page 1.25 s for the king's collapse; he falls on his back and his stitched belly is seen.
- **His plate and leaves** (`picker/src/rats.py`, `picker_cuts.gd`): a front-on, open-mawed sovereign and crown.
- **The Living Tide**, second pass after the Director's review (`tide_meshes.gd`, `tide_figures.gd`). A wave is named by its profile, so the page always sees it: a relief of the old woodcut wave (hook, hollow under the lip, six flow cuts up its face, tongues and runners behind) stands on the ground it sweeps, its foot at the near edge, and curls the way it rolls. Lip, crest and foam are rats with bone teeth and red eyes. Up the page it shows its back: cuts from foot to crest, spines, tails, the crest's edge. 13 drawings from the side, 10 from behind, each mirrored, about 8,700 triangles each; a crest that follows prints behind the one before it. Roll, timings, hit shapes and the runners are as they were; people carried lie in the body of it (at most seven).
- **Its lip and its splash, third pass.** The lip ends in four whole rats (`_tumbler`): a great one, 1.8 long to about 0.8 high, two beside it, one below; the black behind is the wave's. Broken it is fourteen whole rats thrown out low along the ground, the greatest in the middle, tails back, over a torn bone line. One `_rat` is cut for all. 8,679 triangles in the rolling drawing (8,705 before), the same batches. `tide_wave.jpg` and the lower row of `tide_hellmouth_calm.jpg` still show the second pass there.
- **The Press** (`press.gd`). A rank of small black backs; one in seven is great and the line swells to its greatest in the middle. Its mouths are open before the line shuts.

## Hooks in files other lanes may be in

- `plates.gd` `_collapse`: a few lines, king only.
- `shaders/vfx_area.gdshader`: above height 11.5 only telegraphs (kinds 2, 6, 10, 11, 13, 16) print, so rings do not cover raised figures.
- `probe.gd`: four lines for `--tide-film`.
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

Reduced motion: the tide's fur does not shake (`calm`), the king's poses hold; lower effects level halves the runners. The tide was filmed so (`tide_hellmouth_calm.jpg`); the king's was read in code.

## Weak

- Rolling at the reader or away, the wave curls to one side while it travels down or up the page. Its feet stand where the front is; it is a sign of a wave more than a view of one.
- The picture is as tall on the page as the footprint is wide: at 1,000 Adults it covers about a third of the view at 70 m, and the great lip reaches past the front by half the hook.
- Broken and rolling away from the reader the rats still stand rather tall on the page (the ground is sheared up it); from the side they lie flat. A diagonal roll tips the foot line.
- In the film's rising drawing two tails looked like horns on the crest; they were taken off the crest afterwards and seen in the previewer only.
- Black is about 69 % in the previewer, not 60-65. Camera distances in the films are asked for; the game may hold it nearer.
- The second pass was not profiled again; the mesh count is 46 against 26, one to three drawn at once, as before.
- The king's bone prints somewhat grey beyond 34 m. Its ink outline was thinned (0.009) and looks better in the last film.
- He is a little spiky along the hem, and at bulk 1.1 the crown hides his head. From behind the mouth is only a crescent.
- Dead, he lies with his face foreshortened.
- The king's eating was seen in the quiet-street film only; the 13-70 m views were judged mostly in the previewer, and the Hellmouth was not filmed beside him.

## Seeing it without the engine

`preview/king_pv.py views|grow|small|<move> [yaw] [kick]` and `preview/tide_pv.py views|frames <yaw>|small` (run with `python -B`, pictures in the temp folder) draw the meshes as the shaders do. `figures.md` in the woodcut-art skill says how.

In the engine: `--endless-probe --king-film=...`, `--tide-film=<Adults>,<degrees>,<metres>[,calm]+...` (`tide_film.gd`), `--film-press --grant=press,press,press --rats=160`.
