# Glutton · Endless playtest 3

Cannibal lets the Lead Rat eat spare Pups while travelling. At one stack he keeps six followers and one Pup. Standing still and holding Surge calls a feast, down to four followers. From the second stack Adults can answer. A meal leaves the Colony immediately and grants mass, health and Bite when it arrives at his jaws. Royal Table pays for Feeding on a body, including touch Feeding. Lard absorbs one hit every nine seconds.

Bottomless Gullet takes up to three spare rats at once and can seize a living member of the Crowd crosswise, tip them into the mouth and award their death to the Death Toll. Evolving Pounce as well wakes the Maw King. His four attacks are Pounce, tail sweep, Bellow and Retch. The awakened king’s walking impacts and blows grow wider with bulk, stage and Chain. Movement keeps the ordinary Lead Rat collision shape. Incoming blows meet the visible body ellipse.

## Drawing the king

The king is one skinned block. `king_meshes.gd` cuts the surfaces and skin weights. `king_poses.gd` holds the numbered drawings and strike frames. `king.gd` plants the feet by distance travelled, rolls the shoulders over the planted hand, and lets the gut, jowls and tail follow. Reduced motion keeps the planted silhouette and mouth tells. `glutton.gd` owns the transactions, damage and timing in both rendered and headless games.

The first two passes exposed a spiny back, a patchwork belly, too many teeth and a crater drawn across the landing. The third established the smooth-sided body, long bare tail and two incisors. The fourth moves the little crown forward and carries a grey plane down the bridge of the nose. The picker family and awakening use the seated sovereign block in the picker drawing source.

## Reproducing the checks

Use `tests/run_tests.ps1` from this worktree. Rendered checks use `-Rendered -Resolution 1920x1080` on the hidden desktop. Use `-LockWaitSeconds 600` and retry slot timeouts. All arguments below follow `-Check endless`.

- `--endless-check --glutton-check --seed=43` exercises the one-stack start, recovery from zero followers, Royal Table, Lard, living prey and full-size steering at three house doors.
- `--endless-probe --bot --seed=43 --build=maw --preview-build --fixed-kit --limit=240 --versus=danse,10` runs matched four-minute rounds on seeds 43–52. Each half gets its own fresh scene and empty run. Use a 1,500-second execution timeout for the batch.
- `--endless-probe --bot --walk --god --seed=43 --build=maw --preview-build --fixed-kit --start-at=600 --king-mass=480 --hold-stage=5 --measure-from=622 --limit=646` is the rendered late-crowd timing course. The extra second belongs to the walk probe.
- `--endless-probe --seed=43 --fixed-kit --king-film=1,walk,60,14+5.6,pounce,38,34` films several performances in one hidden session. Each group is bulk, action, facing in degrees and camera height in metres. Add `--king-leaves` for the eight actual picker leaves.

## Integration

The focused scene check passed seven assertions on seed 43. One Cannibal stack ate one Pup from ten starting followers and grew the Lead Rat to 1.10 bulk. After all followers died, a single Crowd corpse produced one new Pup and Royal Table weight. Lard absorbed the first hit. A swallowed baker paid one death. At 5.8 bulk, the Lead Rat walked 7.83 m along the lane and backed out 2.33, 3.39 and 1.04 m from three different doorways.

Street Arms owns the Glutton and advances it alongside street weapons. Abominations registers Maw. The two Colony scripts supply contact-feeding and Bite hooks. Crowd uses bulk when resolving Surge contact. Picker warms the cut and prints the family emblems. Awakening uses its own plate. BASE supplies the screen-space outline and draws its crown on the king’s head marker when its Lead Rat figure is present. The headless paired probe uses a SceneTree counter in the Endless round and the shared round seed getter to reproduce each town.

## Four-minute balance

Fixed evolved kits, player bot, normal damage, equal town seed. The time limit censors survivors at 240 seconds.

| Seed | Maw kills | Danse kills | Maw / Danse | People swallowed |
| ---: | ---: | ---: | ---: | ---: |
| 43 | 10,737 | 10,903 | 98.5% | 7 |
| 44 | 10,050 | 11,154 | 90.1% | 7 |
| 45 | 9,713 | 11,558 | 84.0% | 13 |
| 46 | 9,272 | 10,641 | 87.1% | 2 |
| 47 | 9,349 | 10,830 | 86.3% | 7 |
| 48 | 9,795 | 10,560 | 92.8% | 11 |
| 49 | 10,621 | 10,775 | 98.6% | 8 |
| 50 | 10,126 | 9,719 | 104.2% | 6 |
| 51 | 9,654 | 10,525 | 91.7% | 3 |
| 52 | 9,808 | 11,983 | 81.8% | 6 |

Maw scored 99,125 kills against 108,648 for Danse (91.2%). Maw survived 10/10 and Danse survived 10/10. The initial paired tuning scored 74,773 against 114,465 (65.3%).

## Late frame times

Seed 43, RTX 3070, stage five. The king began at minute ten with 480 mass. The probe measured the walk from second 622 to 647. The Crowd column is the mean number of living people during those frames. The ordinary street thinned as the king killed people. The two replenishment modes use real recruits and keep the street near its live cap.

| Street | Render target | Mean Crowd | Average FPS | p95 ms |
| --- | ---: | ---: | ---: | ---: |
| Lane, ordinary entrances | 1920 × 1061 | 76.7 | 127.4 | 12.86 |
| Lane, replenished around king | 1920 × 1080 | 439.7 | 69.4 | 20.75 |
| With BASE, replenished around king | 1920 × 1080 | 439.8 | 67.1 | 22.64 |
| With BASE, replenished at normal entrances | 1920 × 1080 | 428.4 | 76.0 | 19.26 |

Use the late timing command above with `--start-colony=60 --pups=180`. Add `--full-crowd` for the packed stress case. It enforces a 1920 × 1080 render target and replenishes in a 36 × 20 m rectangle around the Lead Rat. Add `--crowd-gates` to admit those recruits through the regular band entrances instead. The ordinary windowed run captured a 1920 × 1061 viewport. BASE comparisons temporarily merged `2c89223e`.

The packed case meets the 60 FPS average target and misses the 20 ms p95 target on both branches. The king outline uses two stencil passes. A change to the shared Crowd body renderer did not improve the packed trial and was reverted.

## Visual evidence

Five sheets cover growth and gait (`growth.jpg`), the four attacks (`moves.jpg`), rat and human meals (`supper.jpg`), eight picker emblems (`perks.jpg`), and the awakening and late street at game zoom (`street.jpg`). The fifth visual pass moved a captured person forward so their boots project beyond the incisors. BASE supplies one crown and a red outline. Overlapping attack rings can still cross the face, and the death overlay hides much of the collapse.
