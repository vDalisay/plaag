# Exterminators, beta 4, lane X

16 December 2026 · gods-fb4x · The original behaviour round below used borrowed drawings and was committed as `230bfca1`. See [Wiring round](#wiring-round) for the updated art, checks and review after the merge.

## Files

Under `scripts/modes/endless/bosses/` unless stated.

| File | Change |
| --- | --- |
| `bone_burner.gd` | Charnel Abbot. Sweep, rising walls, thrown rows, rolling spokes, retained breakable pyres. |
| `field_burner.gd` | Burning Rider. Straight rides, burning trail, circle with an exit, loose bale and orbiting stack Ward. Removed wind. |
| `rat_knotter.gd` | Gaoler. Swing, slam, throw and return, expanding spin and counted Ward swings. Removed capture, knot and release. Ordinary Hunt death, feast and Trophy. |
| `street_hunt.gd`, `street_hunt.gd.uid` | Godot script and generated identifier. Shared moving fronts, lingering fire and physics barriers. Uses existing DangerZone, charge lane, Light and enemy flame effects. |
| `gravedigger_captain.gd` | Four blocking graves at most. Rechecks the warned spot instead of moving a dig. Cave warning inside the 12 or 8 seconds, immediate reopening on collapse, three seconds of filled ground. Three six-second quicklime patches. |
| `mother_of_cats.gd` | Latest litter, timer, population cap, tom landing, single enemy warning. |
| `feral_cat.gd` | Opening Swipe × 2 at gain 2.5. Distributed approach bearings, outer rat selection, one pounce warning, catch bounded by the mark, landing crush. |
| `barrage.gd`, `ward.gd` | Keep ranges and slots. Retire the three old volleys and update Ward goals' captions. |

### Outside my files

The following paths start at `scripts/modes/endless/` except those with an explicit root.

* `bosses/hunt.gd` removes the Abbot's obsolete draw-bone prerequisite. He uses the ordinary free turn and unchanged three-turn reset.
* `bosses/boss_titles.gd`, `bosses/roster.gd`, `announce/film.gd` and `areas.gd` update names, title lookup, film labels and Area descriptions. `scenes/modes/endless/bosses/bone_burner.tscn`, `scenes/modes/endless/bosses/field_burner.tscn` and `scenes/modes/endless/bosses/rat_knotter.tscn` supply the actors' displayed titles. Kept the ids and left intro drawings alone.
* `playground.gd` and `docs/testing.md` replace obsolete move requests with the playable turns.
* `field_film.gd`, `field_hunt_film.gd` and `pits_hunt_film.gd` stage the replacement moves in actual Areas. The two hunt films take the stills listed below.
* `check_field_hunt.gd`, `check_pits_hunt.gd` and `tests/boss_review.gd` replace retired attack checks with real contact, warning, clock, escape, pack, Ward and drop checks. Retained the unchanged pose checks. Opus should check the new release drawings at merge.
* `tests/town_flow.gd` changes the test player's aim within each fleeing Band. The default check twice reported 3 ratters, 0 mob and 7 births, with the spawner disabled. The driver followed the first recruit in storage order. It now pursues the nearest member of that same Band. The six-second pursuit budget, enemies and three success conditions stay unchanged. No Town gameplay changed.
* `docs/work/gods/fb4x_handover.md` records this work.

## Combat and timing choices

The three replacements use the existing scenes' walk speeds and Ward tuning. Barrage ranges remain 19, 16 and 9.5 m. Blows use Squares and the existing distance-based Impact calls. Shots use fixed targets. The directional lane shortens to the portion still ahead of the moving front.

| Hunter | Warning and contact |
| --- | --- |
| Abbot | Lantern 1.4 s, wall 1.4 s, row 1.5 s including the Ward throw. Eight spokes warn together for 1.55 s and travel 19 m over 1.9 s. The persistent pyre is his Barrage origin and relocates if the Lead gets more than 15 m away at the next burst. |
| Rider | Gallop 1.5 s then 14 m in 1.6 s. Ring 1.6 s then a 4 s circuit. Bale 1.6 s then 6 m in 0.95 s. Charge 1.6 s then 20 m in 1.25 s. Stacks remain two or three. |
| Gaoler | Swing 1.45 s including the Ward, slam 1.65 s. Cast and drag each get 1.5 s of warning, with 0.65 s outbound and 1.1 s inbound travel. Spin 1.5 s then two expanding turns and one full turn in 3 s. |
| Captain | Dig 1.05 s, ×0.85 in Ward. Cave 1.35 s, ×0.85 in Ward II. Quicklime keeps the spadeful's 1.4 s. |
| Mother | Pour 1.05 s, Ward 1 s, tom 1.5 s, pounce 0.48 + 0.22 s. Normal packs target ten, request the next at one third surviving or in time for a six-second interval, and respect the current attack and recovery. The tom starts a pack on every third ordinary pack turn. Ward retains four or six quarry cats. |

A wall rechecks the Lead and current NavField on rising. The marked hit still lands if the Lead ran onto the line, but the wall does not stand there. Graves retry an unsafe dig. Only hard barriers change navigation. Fire leaves movement open. The Lead can cross fire in the 0.25 s grace period and takes one wound event per continuous stay. Followers take 0.45 every 0.15 s after ignition grace. A ride lights behind the horse and leaves eight seconds of fire after completion. A bale also leaves an eight-second burning burst. The ring probes a clear exit before committing, checks remaining travel and stun after the lap, then closes over three seconds. Getting clear freezes the remaining gap. A Ward interrupting a ride keeps only what was already laid.

## BORROW

Historical mappings used in the original behaviour takes. The wiring round removes all three tables.

| Script | Requested → existing |
| --- | --- |
| `bone_burner.gd` | lantern → club, lantern_rest → club_rest, wall → draw_bone, wall_rest → recover, bones → skull, bones_rest → skull_rest, barrage → hurl_bone, rolling_skull → skull, burning_bone → bone. Roll continues barrage. |
| `field_burner.gd` | gallop, ring_ride and charge → walk, turn → recover, bale → sheaf, bale_rest → sheaf_rest, rear → brands, charge_rest → brands_rest, burning_bale → sheaf. Line warning uses rear, ring approach uses ring_ride, loose roll uses bale_rest. |
| `rat_knotter.gd` | swing → mark_swing, swing_rest → recover, slam → flail, slam_rest → flail_rest, throw → great_swing, drag → tie, spin → whirl, spin_rest → whirl_rest, ball → knot. Outbound continues throw, haul uses drag and whirling uses spin. |

## Art needed

Dimensions below are gameplay footprints or proposed token sizes in metres. Only existing prints were used in this lane.

* Abbot beside a burning pyre. `lantern`, `wall`, `bones` and their rests, `barrage` and `ward_hurl`. Cut a 4.5 m, 140° burning crescent with the swept side readable. Bone wall 8 × 0.8, rise, stand and crumble, visibly impassable beside the rats. Five burning bones about 1 m each in flight, a joined 7 × 1.7 fire strip. Rolling skulls about 1 m across on eight 19 × 1.3 spokes.
* Rider beside burning stacks. `gallop`, `turn`, `ring_ride`, `bale`, `bale_rest`, `rear`, `charge`, `charge_rest`, mounted `ward`. Chained bales about 1.5 m across, dragging, loose flight, rolling along 6 × 1.6 and bursting at radius 2. Fire line 14 × 1.6. Ring radius 7, width 1.6, opening 3 along the circumference narrowing to zero. Keep the opening visible beside the horse. Charge lane 20 × 2.7.
* Gaoler beside the Lead. `swing`, `slam` and rests, `throw`, `drag`, `spin`, `spin_rest`, `ward_swing`. Ball about 1 m across, chain paid out to 9 m along a 1.7-wide lane, taut then dragging back. Swing reach 5.5, half-angle 1.32 radians. Overhead impact 4 m forward, walkable rubble crater radius 2.4 for the existing ten-second crater effect. Spin from 3 to 7. The old knot token cannot show the chain or new grip.
* Captain beside the split swarm. Grave 9.2 × 1.1 with heaped spoil, cave corridor 9.9 × 4.1. Open and filled earth need distinct cuts. Existing band remains three seconds after collapse. Three quicklime loads about 1 m each and burning patches of radius 1.8 on a fan 7 m ahead.
* Mother beside a pack. Keep the existing tom, hem radius 2.4, pour radius 2.65 and pounce radius 1.2. The existing cats at 0.96 scale can be used. If a smaller cut is needed, aim for a 1 m body beside a Follower with leap, run, coil, carry and fall still distinct.
* All three replacements also need the common walk, walk_in, entrance, taunt, rage, ward, exhausted, death and half_eaten drawings at their current scene scales. The last lies beside the eight meals.

## Verification

Godot 4.6.3 through `tests/run_tests.ps1`, one job at a time with the shared lock. After the Windows certificate error on the baseline, each job used the temporary Git certificate bundle override from the lane notes. Times include waiting for the lock. Find each log under `builds/test-runs/20261216-<time>-*/`. Rows with options used `-Check endless` and the listed game arguments.

| Check | Passed | Run time (UTC) | Elapsed |
| --- | ---: | --- | ---: |
| `run_checks` | 138 | 121855 | 1.55 s |
| `--endless-check --seed=43` | 358 | 115317 | 104.97 s |
| `--endless-check --boss-review` | 514 | 121205 | 170.03 s |
| `--endless-check --boss-review --boss-street` | 9 | 115847 | 81.85 s |
| `--endless-check --area=pits --pits-hunt-check` | 42 | 120828 | 135.25 s |
| `--endless-check --area=countryside --field-hunt-check` | 47 | 121952 | 15.58 s |
| `--endless-check --first-night=0 --first-night-check` | 61 | 120010 | 63.62 s |
| `--endless-check --town-check` | 29 | 121045 | 78.49 s |
| `--endless-check --town-check --seed=43` | 29 | 121707 | 38.36 s |

The first boss review at 115518 caught a miss when a long physics step spanned whole rotations. The spin now sweeps in segments of at most 30° and the test checks that a rat six metres away survives the first turn. Reruns at 120301 and 121205 passed. The two Town failures at 120114 and 120616 are described above. Seed 43 passed at 120649 even before the aim change.

The extra editor import at 121747 completed the filesystem scan and generated `street_hunt.gd.uid`. The runner flagged it as failed because the editor could not read the Windows root certificate store even with the temporary override. This was the only error in its log. The 138 quick checks, the final field film and the 47 Countryside assertions passed after import. `git diff --check` passed.

### Rendered evidence

All files below are in `builds/fb4x/`, outside git. Stills are 1280 × 720, with contact sheets for review. Both hunts use `--endless-probe --seed=43 --god` in the actual Areas. The film drivers position actors and Followers, request the attacks, suppress unrelated events and clear residual fires between demonstrations. The grave film advances 9.8 seconds of the open interval. The checks exercise the expiry boundaries separately.

* `mother-before.jpg` is from the baseline playground at 114355. With the light manager, there was a black stroke over the coloured ring. The original code requested both a DangerZone and a Church ring. The shader has a near-black ink default, but this take did not reproduce an entirely black mark or isolate the uniform as the sole cause. I removed the second print on both pour and pounce and selected the existing enemy rim. The claw keeps its own cone with the hole at her feet. See `mother.mp4`, `cats.jpg` and the `cats-*.jpg` frames at 114740, made with `--endless-probe --god --rats=12 --area=countryside --playground=mother_of_cats --playground-moves=pour,tom,claw --playground-frame=23 --playground-no-intro --seed=43 --frames=430`.
* `--area=pits --pits-hunt-film` passed at 121611 in 54.50 s. In `graves.jpg` and `pits_hunt_03*` through `06*`, the Colony splits around the open grave, the wider cave warning appears and the crossing reopens. The filled band stays while the three quicklime patches ignite. In `abbot.jpg` and `pits_hunt_07*` through `09*`, Followers bunch against the new wall then run round the ends. Shots 08 to 08g show the five bones, joined fire, lantern warning and burn, the pyre warning and outgoing skulls.
* `--area=countryside --field-hunt-film` passed at 121858 in 41.80 s. See `rider.jpg` and `field_hunt_01*` through `02*` for the lap, gap on the right, closure, gallop and trail, rolling bale, burst, charge and stacks. The film also checks that the gap reaches zero. `packs.jpg` and `field_hunt_03*` through `06*` show the pour, flanking, pounces, thrown tom and losses. The log counted 20 born and six killed before the Ward. `gaoler.jpg` and `field_hunt_07*` show swing, slam and crater, the outward cast, the reversed warning and drag, and increasing spin reach. The sheet follows play order.
* Earlier films at 120407 and 120519 showed separate flame points. I connected the existing ground effects to the full contact shapes. The 121456 film showed the Rider obscuring the opening over a dark track, so the final take sets him off from a different bearing. The field checks separately test both escape and closure.

## Costs

* Each moving front makes one native Colony lane query and one house sweep per physics tick. Eight simultaneous skulls for 1.9 seconds are the busiest case. Each spin step tests one arc at normal tick rates.
* Each fire retains one zone and reuses a pooled ground print when available. Every 0.15 s each hunter with fire makes one pass over outdoor Followers, testing the union of live footprints. Work scales with Followers × fires. The existing flame effect samples up to 45 positions on a ring, 14 on a straight ride, 12 on a crescent and seven on a bone row. The positions are prepared once. The gap updates at about 12 Hz.
* Each hard barrier adds one physics body and box. At most two walls or four open graves per hunter. The navigation overlay changes on placement and removal. Safety probes run at placement and again at activation. The Rider tests exit routes when choosing the circle and when starting closure.
* Up to 20 live cat scene instances plus brief death poses. Flanking scans the Followers when choosing a target. There are no new per-cat decorative nodes. These are work counts. No frame-rate comparison was run.

## Risks and merge notes

* Keep the ids, replace the borrowed action and token lookups together, and review releases, feet, chain and ground edges with the final cuts. The old bodies, portraits and borrowed props cannot convey the mount, iron chain, rising bones or filled soil accurately. The takes verify the existing enemy marks and movement. Final readability and ordinary player-controlled difficulty still need review.
* The usual Hunt defence rule can redirect an attack to Followers after the Lead stays out of reach. Fire and the crater are walkable. The ring checks the route at commitment and again before closure. It does not reserve the street against later independent hazards.
* The Countryside and Pits tests use real scenes with selected moves and stepped clocks. The escape case moves the Lead through the gap using the physics body at its running speed in 1/60 s steps, testing fire contact throughout. This does not measure acceleration or a player's reaction time. Check this in the mounted drawing, especially where the horse passes the opening.


## Wiring round

16 December 2026 · after the draw7 merge at `f742e9f8` · left uncommitted for Opus. This section supersedes the art request and the three borrowing tables above. No drawing, shader, intro page, hit area, warning or damage value changed in this round.

### Files

The production paths below start at `scripts/modes/endless/`.

* `bosses/bone_burner.gd` sends the Abbot's real actions. The sow drawing starts with the 0.85 s flight. The Ward winds up to the same release. The five flight tokens change to `bone_laid` along the line. Eight skulls cycle through `skull_roll0` to `skull_roll3` on their marked spokes. The wall stands at the physics box centre, along its long axis. It uses two 12 Hz exposures per step for stages 0, 1, 3 and 4, with stage 2 held between them.
* `bosses/field_burner.gd` uses the mounted poses, including the bales already on the chains. The loose `sheaf` changes to the four rolling drawings at the start of the lane. The burst stays at the marked landing until the fire expires.
* `bosses/rat_knotter.gd` uses the Gaoler's real actions and Ward follow-through. The drawing owns the iron whenever its mesh carries `ball`. During throw and return, draw7's `throw1`, `drag0` and `drag1` already carry links from `chain_hand` to `run`. The external `gaol_chain` continues from that last link to the moving ball's centre, with the wrist as the anchor if the cut has no links. The ten-second `gaol_crater` replaces the old generic crater at the marked point.
* `bosses/street_hunt.gd` places the tokens with their existing lean and retires the bone and bale props with their fire. `bosses/hunt.gd` lets the existing pose phase override run on ordinary attacks too. This lets the Abbot release before impact and the Gaoler hold the released drawing through flight.
* `field_hunt_film.gd` and `pits_hunt_film.gd` add exposures for the release, cast, early bale roll and both ends of the wall's life. `tests/boss_review.gd` samples the new drawings on their own clocks and checks the moving attacks against the actions the hunters actually request. `docs/work/gods/fb4x_handover.md` records this round.

### Outside my files

The first review (132639) passed the new Pits and Countryside drawing lists and reported four failures in 576 checks, all in the Elite recovery checks. `elites.gd` reads recovery from the last time in the corresponding `after` row in `elites/play.gd`. The merged draw6 rows and the pre-merge expected times differed. I updated just the four expected times in `tests/boss_review.gd` to 1.4 s for rush, 1.8 s for maul, 1.4 s for pounce and 1.2 s for spines. The checks still require the full recovery, the motionless interval and the subsequent approach. No Elite code changed.

### Takes and notes for Opus

The new sheets and full-size stills are in `builds/fb4x/wiring/`. The parent directory holds the earlier behaviour review. Both runs used `--endless-probe --god --seed=43` with `-Rendered -FixedFps -Resolution 1280x720` on the hidden desktop. These are staged hunts in the actual Areas. The film controls the attack order and starting positions. It leaves the marks, movement and impacts to the hunters.

* **Abbot** · `--area=pits --pits-hunt-film` passed at 133018 in 52.56 s. In `abbot.jpg` and `wall.jpg` the strip, rising wall and stopped Followers line up. They split round its ends. The last two shots show the break and heap, then the film verifies removal. The bones land along the joined strip, the lantern sweeps the crescent and the rolling skulls spread from the pyre. The face of the wall shows skulls and long bones in the front view. Seen lengthwise it reads as a black slab. See `side_pits_hunt_07b_wall_1280x720.jpg` from 132542. If revisiting it, put more of the pale detail on the top of the 8 × 0.8 m wall.
* **Rider** · `--area=countryside --field-hunt-film` passed at 132850 in 87.04 s. `rider.jpg` shows the rides and stacks. In `ring.jpg` the opening on the right is visible after the lap, narrows under the horse and closes. The horse overlaps one lip during the turn. The first run at 131932 also had a dark road under the gap, so I moved the film up the street. In `bale.jpg` the loose bale crosses the marked strip and the burst sits at the centre of its landing circle. The rolling face reads very dark from this angle.
* **Gaoler** · `gaoler.jpg` shows the marked swing and slam, the crater, both passes and the spin. The first run showed two chains leaving the hand. The new `chain.jpg` shows a single continuous chain. The film also checked its end within 1 cm of the ball centre in flight, at rest and during the drag. The fixed section and the moving one differ in edge treatment and meet at a visible angle. Late in the haul the loose section doubles back. Removing the fixed run from the three drawings and their pose data would allow a straight pull from `chain_hand` all the way in. The release drawing also holds the ball several metres forward before the marked lane starts to clear. The spin drawings include their own ball at two radii (2.8 and 4.2 before figure scaling). The danger grows continuously to 7 m and extends beyond the drawn ball on the last turn. A cut with a separate spin ball would allow exact tracking.
* `graves.jpg` and `packs.jpg` preserve the other two sequences from the same films. No changes to either hunter this round.

The wall has one token per blocker. The five thrown bones change mesh on landing and retire with the fire. The eight rolling skulls and loose bale reuse their flight nodes and swap cached drawings at 12 Hz. The chain takes one transformed token per throw, with no generated mesh per frame. The crater has one token and one expiry timer. No performance benchmark was run.

### Checks

All six passed through `tests/run_tests.ps1`, one job at a time with `-LockWaitSeconds 600`. Run keys are the time part of the 16 December folders in `builds/test-runs/`. Times are runner wall times including any lock wait.

| Check | Run | Passed | Elapsed |
| --- | --- | ---: | ---: |
| `run_checks` | 133401 | 138 | 56.77 s |
| `--endless-check --seed=43` | 133317 | 358 | 42.30 s |
| `--endless-check --boss-review` | 133459 | 576 | 61.12 s |
| `--endless-check --area=pits --pits-hunt-check` | 133112 | 42 | 28.82 s |
| `--endless-check --area=countryside --field-hunt-check` | 133141 | 47 | 34.43 s |
| `--endless-check --first-night=0 --first-night-check` | 133217 | 61 | 59.65 s |

`git diff --check` passed. A search of the three hunter scripts found no `BORROW` references.
