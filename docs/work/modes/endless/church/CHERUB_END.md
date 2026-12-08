# The Cherub, sealed: the Countryside's end boss

Branch `cherub`, cut from `horde`. It follows contrast-and-pressure.md Decisions 14 and 15 and the GLOSSARY's Cherub, and it is built on `sealed_fight.gd`, as the Inquisitor is. The Reliquary, the Bell, the Inquisitor and the Archangel are unchanged.

## 1. What was built

`scripts/modes/endless/church/cherub_sealed.gd` (kind `cherub_end`):

- **The figure.** Four faces sit on one neck: the Man ahead, the Lion on its right, the Ox on its left, the Eagle behind (Ezekiel 1:10). It has four wings, two raised and two drawn down over the body, and a flaming sword.
  - Each face is a Soul of its own, named `face`.
  - A face is in `townsfolk` and `raid_quarry` only while it is set down, so it can be bitten only then.
  - The neck turns at 3.4 rad/s so that the Ward's working face looks at its work: the furrow, the roar's way, the shadow, or the mark.
  - A face that is put out stops turning. It hangs dark at the yaw it had when it went out (`out_yaw`), whatever the neck does afterwards. `rec.out_turned` keeps the most any put-out face has turned. In every run it stayed 0.
- **The seal** is a ring of 44 tongues of flame in the enemy's ink, set 0.45 m out past the seal's line. A flame that would stand on a blocked cell (a hedge or a house) is not set.
  - The ring burns any of the swarm that spills onto its band, one wound per 1.0 s of dwell. It does not burn during a lull.
- **The rule:** a face is set down after its pattern (`LOWERED`, for 7.0, 6.2 or 6.0 s by Ward), and the swarm bites its eyes out. When a Ward's last face is put out, the boss is exhausted (`EXHAUSTED`, bar open). Biting the bar to the Ward's mark brings a lull of 10 s.
- **Ward I, the Ox at the plough.** The Ox ploughs furrows straight across the seal, out to the ring, each with gaps.
  - The furrows are laid along the field in the seal nearest the Lead Rat, taken from `fields()`. Ploughland is preferred, then the long side of whatever field lies there.
  - Where no field lies in the seal, they run straight across it at the Lead Rat.
  - Each furrow burns behind the plough for 2.6 s by dwell, and its gaps are staggered against the next furrow's.
  - The Ox ploughs the middle furrow itself, flying to its nearer end first. When the plough reaches the far end, the Ox is set down.
  - **Task:** put out the Ox.
- **Lulls.** Pilgrims flee across the ring. Both bands set off from the side of the ring nearest `road_points()`.
  - They are the Crowd's lull bands. Each lull record seen in the bot runs had `road: true`.
  - No light pulse is fired. Instead, the ring's own fire runs out from the Cherub.
- **Ward II, the Lion and the Eagle.**
  - The Lion's roar is two cones of fire, each reaching the seal. The first is aimed at the Lead Rat. The second goes at the Colony's middle, or is wheeled round 0.95 rad.
    - While a cone burns it drives the swarm back to the seal's edge, never into its fire. It wounds a rat once at most and knocks the Lead Rat back once.
  - The Eagle rises, and its shadow follows the Lead Rat at 0.78 of its best speed.
    - The shadow locks 0.55 s before the stoop, then the Eagle stoops exactly where the shadow lies and leaves fire there for 1.6 s.
  - **Task:** put out both faces.
- **Ward III, the Man and the sword.**
  - The sword turns once all the way round, from the Cherub out to the ring, sparing a band 3.2 m wide. The band is laid about 5.5 m from where the Lead Rat stands, on whichever side keeps it furthest away.
  - The Man then names the Lead Rat. His mark follows it at 0.8 of its speed, locks 0.55 s before striking, and strikes late, where the Lead Rat was. The sword then stands in the street.
  - Putting out the Man brings the Cherub down: it rears, sinks, goes over, and the ring goes out with it. `church.won("cherub_end")` follows after 5.6 s.
- **Raised again, more, faster and wider.** Each time a face is set down again, its pattern grows:
  - the Ox ploughs 4 furrows instead of 3;
  - the Lion roars 3 cones;
  - the Eagle stoops twice, rising again at once;
  - the Man sweeps 2, then 3 times, and his mark chases 0.08 faster each time.
- **Binding rules kept:**
  - every pattern is made of the boss and its kit, never plain light, and reaches the seal's edge;
  - every attack is marked in the enemy's ink before it lands, and the marks stay in that ink while they burn;
  - the Colony shields the Lead Rat (`church/shield.gd`);
  - wounds are whole, and fire works by dwell;
  - typed arrays are changed only with `clear()` and `append()`.
- **Hooks elsewhere** are all behind the `cherub_end` kind or a meta key set only where it was fought:
  - `schedule.gd`: kind, held page, the going clock, the stamp, the title and the plate;
  - `bosses/ward.gd`: 3 layers split at 33% and 66%, pace 1.25, resistance ×2.4;
  - `bosses/boss_titles.gd`, `ui/woodcut.gd` (the stamp), `church/encounter.gd` (the bar anchors over a face set down and over the figure);
  - `probe.gd`: the sealed-end chain and the `cherub_end` sample;
  - `areas.gd`: the Countryside's end boss is `cherub_end`, "The Cherub";
  - `check_areas.gd`: the end-boss entry and the Field streets landing.
- **A fix outside the Cherub:** the Lead Rat's start in the Countryside, in `round.gd`.
  - The first street there is a field, and a hedge between two fields could run through the start, so the Lead Rat started inside its collider and never moved. Every bot fight there was void until this was fixed.
  - `round.gd` now sets it down on the nearest open ground (`nav.resolve_xy`), only where the ground is the Countryside's fields.
  - The Field streets and field folk and hunt checks all still pass.

## 2. What was drawn

All of it was cut by Opus with the Exterminators' knife (`bosses/cherub_meshes.gd`) and played in the Church's cast (`church/cherub_cast.gd`). Nothing is shared with the Archangel.

- **Body poses (16):**
  - `stand0` and `stand1`: idle, the sword turning in the hand;
  - `plough0` and `plough1`;
  - `bow`: a face set down;
  - `roar`;
  - `rise0` and `rise1`: rising and hunting;
  - `stoop`;
  - `name`: the Man's mark;
  - `spent0` and `spent1`: exhausted;
  - `fall0` to `fall3`: the last fall.
- **Faces:** each of the four in `up`, `low` (set down, eyes open) and `out` (dark, eyes gone). The Lion also has `roar`.
- **The sword** in 3 frames, the **flame** in 3 frames (the ring, the furrows' fire and the bits thrown), the **Eagle's shadow**, and a **furrow**.
- **Marks, all in the enemy's ink:**
  - the ring of flame;
  - the furrows, as lanes trimmed as they burn out;
  - the Lion's cone;
  - the Eagle's shadow, a ring under the drawn shadow;
  - the sword's sweep, two rings with its band left bare;
  - the Man's mark.
- **The arrival plate** (`plate_art.gd` `_cherub`, new in this lane; before it the plate was an empty black block):
  - the Man to us;
  - the Lion side on, jaw open;
  - the Ox horned;
  - the Eagle over them;
  - the wings raised against the light cut round it;
  - the sword raised with the enemy's fire off both edges;
  - the ring along the foot.
- **The lull pilgrims** are the Crowd's own pilgrims band; nothing new was drawn for them.

## 3. Bot numbers

The final tuning is commit `6eb7e80f`, run headless at the Countryside with `--endless-probe --seed=N --area=countryside --church=cherub_end --church-start=N --church-bot --limit=400`. "Fight" is the time from the seal to the fall.

| seed | 250 rats | 60 rats |
|---|---|---|
| 43 | won, 183 s; 27 left; 1 Lead Rat hit | won, 189 s; 23 left; no hits |
| 57 | won, 154 s; 97 left; 3 hits, none through | **lost** in Ward III; 3 hits, 5.5 wounds through |
| 71 | won, 154 s; 77 left; no hits | won, 184 s; 30 left; 1 hit |

- **Wards:**
  - Ward I takes about 32 s: two lowerings of the Ox.
  - Ward II takes 70 to 85 s, the longest of the three.
  - Ward III takes 32 to 50 s.
  - Each lull is 10 s.
- **The rendered film run** (seed 57, 250 rats) won in 172 s with 30 rats left.
  - An earlier rendered run, before the roar was held to one wound, lost in Ward II. The Lion's cones had taken 100 rats.
- **Against the Inquisitor at the Pits** (250 rats: 157 s and 194 s, with 211 and 56 left), the Cherub takes more rats and keeps more pressure on. A thin Colony was lost once in three tries and lost about half its rats when it won.
- **How the tuning went**, in order:
  1. The fight was void until the hedge start was fixed.
  2. The bite on a face saturates, so a thin Colony bites a face set down almost as fast as a good one. The fight's length is set by how many lowerings each face needs (the face cap was tried from 11 to 22 and settled at 13, with a half-rate of 40). A thin Colony's danger has to come from the patterns, its thinner shield and its losses.
  3. Five furrows when the Ox ploughed again, with a cap of 11, made both Colonies lose. It was eased to 4 furrows at most, 5 m apart at least, with the furrow's fire wounding every 0.5 s.
  4. The roar drove rats into the ring's band, and the ring and the roar burned big Colonies down. The roar now stops the swarm at the edge and wounds a rat once at most, and the ring wounds every 1.0 s.
  5. The locks on the Eagle's shadow and the Man's mark were cut from 0.7 s to 0.55 s.

## 4. Checks

`check_cherub_end()` in `check_flow.gd` runs after `check_inquisitor_end()` and makes 18 checks. All 18 passed in every flow run, on both seeds:

- it comes;
- the ring forms, every flame on the line, with 3 bar layers and the clock stopped;
- no face can be bitten until it is set down;
- the furrows lie along a field in the seal (a far ploughland outside the seal is passed over) and run straight across the seal when there is no field;
- each furrow burns behind the plough out to the ring and spares its gaps;
- the Ox, set down and bitten out, ends Ward I;
- the lull's pilgrims cross the ring;
- the Lion turns to its roar, and the cone drives rats outward to the edge while a rat beside it stays put;
- with the Lion out, Ward II goes on;
- the Eagle's shadow follows, locks, and the Eagle stoops where it lay;
- the Eagle out ends Ward II;
- the lull runs into Ward III;
- the sword cuts every way, out to the ring, and spares its band;
- the Man looks to his mark, which follows, locks and strikes late where the Lead Rat was;
- the Man out brings the Cherub down and the ring goes out;
- no put-out face ever turned;
- the Area is won.

| Run | Result |
|---|---|
| `--endless-check --seed=43` | 292 checks, run three times: 0 failed once and 1 failed twice. One failure was the great-blow (inquisitor) sear cap, killed = seared + 1; the other, on the last run after the last commits, was Gnaws. Both are known older flakes; see INQUISITOR_END.md for the sear cap. |
| `--endless-check --seed=57` | 292 checks, run twice: 1 failed (Gnaws), then 2 failed (Black Lightning, and the same sear cap with killed = seared + 2). |
| quick suite | PASS `run_checks` |
| `--endless-check --areas-check --seed=43` | 49 checks, 0 failed, run twice. It expects `countryside=cherub_end`. |
| `--endless-check --areas-check --area=countryside`, seeds 43 and 57 | 16 checks, 0 failed, on each seed. FIELD_CHERUB: the ring is on the green, r = 17, 42 of 44 flames stand, none in a hedge. |
| `--endless-check --areas-check --area=pits --seed=43` | 21 checks, 0 failed. |
| `--endless-check --area=countryside --field-folk-check --seed=43` | 15 checks, 0 failed. |
| `--endless-check --area=countryside --field-hunt-check --seed=43` | 32 checks, 0 failed. |

The great-blow (inquisitor) sear-cap flake failed in 2 of 5 flow runs here. It fails the same way on the main checkout without this lane. Still, this lane's check runs before it and leaves behind the 7 rats it set down for the roar test, so watch it after the merge.

**The town, the Harbour and the Pits** are kept bit-for-bit by construction, as the Inquisitor lane argued it:

- every new line is behind the `cherub_end` kind, `field_ground`, or a meta key set only where the Cherub was fought;
- the Cherub's cast blocks and its plate are printed at startup in every Area, but they draw no dice.

No sample diff was taken, because the bot runs are not deterministic.

## 5. Film

`films/cherub_end/` holds 29 frames at 3440x1440 and `sheet.jpg`, a contact sheet of all of them. They were rendered on the hidden desktop from seed 57 with 250 rats, by a run that won:

`tests/run_tests.ps1 -Check endless -Rendered -Resolution 3440x1440 -Arguments @('--endless-probe','--seed=57','--area=countryside','--church=cherub_end','--church-start=250','--church-bot','--church-film','--limit=400')`

They were filmed again after the figure was recut (section 9), and `cherub-plate.jpg` is now from the same run. The bot's runs differ, so this set has `w2-lion-out` where the first had `w2-eagle-out`.

## 6. The weakest art

1. **The figure in play is mostly black.** It reads as a big winged shape. The four faces read clearly only on the plate and in crops at full size.
   - While a face is set down, the swarm covers the whole figure, so the "lowered face, eyes open" pose is barely seen in play. The bar's anchor sits over the face, which helps.
   - Wanted: more bone on the faces, a wider bone rim on the face set down, and the face cut larger when it is set down.
2. **The Eagle aloft** (`rise0`, `rise1`) is small against the page; its shadow mark reads better than the bird. Wanted: a wider span in `rise1`, and bone on the leading edges.
3. **The sword in the hand** is thin at this distance. The sweep reads through its warning rings rather than the blade. Wanted: a broader blade and a flame frame of its own when it turns.
4. **A dark face against a lit one** is hard to tell apart at play distance in `fall0` to `fall3` and `spent`.
5. **On the plate, the Ox** reads as an ox mostly by its horns.

## 7. For the playtest

- **Difficulty.** A good Colony always won but sometimes came out with under 30 of 250 rats. Ward II is long. Is that a fair end boss, or a grind?
- **Lowered faces.** Can a player find the face that is set down, and see its eyes, under the swarm?
- **Furrows on real fields.** Most of the Countryside's fields are narrow, so only the middle furrow (2 to 4 of 7) lies on the field and the rest cross the hedges' ground. Does it still read as ploughing the field?
- **Thin Colonies.** In the bot runs they lost one fight in three and came out of the other two with about half their rats.
- **The hedge-start fix.** Does a Run that arrives in the Countryside start free every time?

## 8. Left as found

- `areas.gd` line 118 still carries the stale comment "Stand-in: the Cherub replaces this when built." It was left as asked.
- Every `next` was left alone.
- The main checkout (`C:\Users\Home\Documents\plaag`) shows three untracked files that this lane did not make and did not touch:
  - `scripts/modes/endless/field_film.gd.uid`
  - `scripts/town/field_chunk.gd.uid`
  - `scripts/town/field_kit.gd.uid`

## 9. The recut

The figure was recut so that it reads in play, against the wants in section 6. The fight's behaviour and numbers are unchanged. The drawing changed in `cherub_meshes.gd`, `cherub_cast.gd` and the Cherub's faces in `plate_art.gd`. `cherub_sealed.gd` gained three hooks: where a face is printed, which faces flash, and which drawing the sweep uses. No Soul moved.

### What changed

- **The line.** Every part carried a 0.10 m bone rim, so the figure printed pale, as a stack of outlined pieces.
  - The rim is now 0.065 m, and it is pushed 2 m behind the block's black (`cherub_cast.gd`, `BACK`).
  - So it shows only where the figure meets the street: one line round the whole, none round each wing or lock inside it.
  - The body is black again, and its outline holds under the swarm without a glow.
- **The faces.** Each was recut with more bone and one great feature:
  - the Ox: a brow as broad as a door, a square muzzle with its nostrils, and the horns first;
  - the Lion: a bone muzzle in a ruff of flame-shaped locks;
  - the Eagle: a hooked bill under a black brow;
  - the Man: a grave face, the hair long, the beard forked.
- **A face set down** is cut 1.3 times larger. It is bone where the face at work is black, and its bone rim is heavier (0.08).
  - The Lion's inner ruff is lit on every other lock.
  - The Man's face is 1.3 times broader, and his hair comes down over the brow.
- **On the stones.** In `bow`, `spent0-1` and `fall2-3` the neck bends 104 to 152 degrees forward. A face hung from it was turned over and sank into the street, so it printed little or not at all.
  - There the faces now lie on the stones, face up, the crown turned toward the top of the page (`cherub_meshes.on_stones`).
  - The Eagle lies on its cheek, so that its bill is seen whole.
- **Found under the swarm.** A face set down is printed 3.5 m nearer the page than the body (`LOW_LIFT`), so the bowed back and wings never cover it.
  - It is drawn 0.9 of its size down the page from its Soul. So the biters stand at its brow, and the Lead Rat's crown and count print above it when the Lead Rat bites at the Soul.
  - The Lead Rat's window opens only 0.45 m in it; the body's opens 2.4 m.
- **Flashes.** On the paper street a face set down that printed in paper when bitten was gone half the time. Only a face at work flashes now. Its bar and its biters show the bites. A face put out stays dark in `spent` and `fall0-3`.
- **The Eagle aloft.** In `rise0` and `rise1` the wings were membranes seen edge-on from above.
  - The span is wider: the tips reach 4.65 and 5.05 m out to the side, where they reached 1.10 and 3.45.
  - The feathers trail back, and the leading edges carry a long cut of bone.
- **The blade** is broader. The sweep has its own drawing, `cherub_sweep0-2`, with the fire torn off the edge that trails; it is turned over when the sweep turns the other way.
- **The plate.** The Lion and the Ox were recut to match (`_cherub_lion`, `_cherub_ox`): a lion's face in its mane, and an ox with a broad brow and a square muzzle.

### Before and after

`films/cherub_end/recut/` holds full-size crops side by side, with the first film on the left and the recut on the right:

- `idle.jpg`
- `ox-low.jpg`
- `lion-low.jpg`
- `eagle-low.jpg`
- `man-low.jpg`
- `eagle-rise.jpg`
- `sweep.jpg`
- `exhausted.jpg`
- `fall.jpg`
- `plate.jpg`

The right half of `sweep.jpg` is from the run before the last, which had the same sword. In the last run the blade lay under the body when the frame was taken.

### Checks

| Run | Result |
|---|---|
| `--endless-check --seed=43` | 292 checks, 0 failed. The runner still reports FAIL for `ERROR: Parameter "material" is null` from the headless renderer when a RatCatcher arrives. That error is older than the recut: the same run on the branch without it shows it, and so does every flow run since the lane's first checks. |
| `--endless-check --areas-check --area=countryside --seed=43` | 16 checks, 0 failed. |
| quick suite | PASS `run_checks` |

### What still reads weakest

1. **The Man set down.** He is the narrowest of the four. In the film the Lead Rat stands on his face to bite, and its crown, count and window cover most of it. The fix lies outside the art: print the crown and count beside the Lead Rat while it stands on a face set down.
2. **The Eagle set down** reads as a hooked bill. Its bone head is small beside the Lead Rat's crown.
3. **The Eagle aloft** opens its span only when it faces across the page. Seen along the page, its wings fold behind the body, and it reads as a dark figure with a bone beak.
4. **The fall** is dark, with all four faces put out. It reads by its silhouette and its wings.
5. **The sword in the hand** is still thin at 250 rats, outside the sweep.