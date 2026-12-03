# GLUTTON handover

Branch `playtest3-glutton`, worktree `plaag-p3-glutton`. No rendered run may be started in the foreground (user's note): headless only until told otherwise.

## State

- Runs. Headless `--build=maw --preview-build --seed=43 --limit=60` passes: 68 kills in 60 s, 36 rats eaten, bulk 3.47, girth 2.06, max health 32, arms mean 56 us. One seed, not a balance result.
- Rendered once, before commit 3a3b48d: `king_walk_3.0_60.jpg`, `king_pounce_5.6_40.jpg` here. 3a3b48d is the visual answer to those sheets and has never been rendered: check it first.
- Sprite, pngs, cut_king.py are gone. Nothing of BASE is merged here.
- Not run: `run_checks`, `--endless-check`, bot comparison, stuck tests, frame times, early-play check, plate, emblems (`blubber`, `table` are new).

## Files

- `scripts/modes/endless/king_meshes.gd`: the mesh. `JOINTS` (root, hips, chest, neck, head, jaw, tongue, ears; fat-only joints gut/hump/rump/throat/jowls; kick_0..2 hands pushing from inside; paws and feet are children of `ground`; tail_0..8). `Flesh` is a Block that records joints and weights. `cut()` runs on any thread. Also `half_eaten`, `slurp`, `spot`. -Z is forward, about 1.7 long.
- `king_poses.gd`: `MOVES` (pounce, haunch, bellow, retch, wobble, wake, die) as rows of drawings with `strike` and `air`; GAPE, SNAP, FEED, CALL, SIT. Key table at its top.
- `king.gd`: view only. Child of `lead._visual` (gets flash and blink, not the old model's lunge). Steps at 12 fps in `_draw_frame`; `_stand`/`_walk` (gallop when lean, waddle when fat), `_mouthful` over them, `_apply` poses the skeleton, `_swallow` runs lumps throat, hump, gut, `_kick`, `_wear` (rim width, lift 0.5 to 14 with size, crown). Own materials, not in `figures._inks`, so no hatched window.
- `glutton.gd`: logic, also headless. `_call`/`_pick`/`_meals`/`_eat`, `_swallow`/`_shake` (Bottomless Gullet takes a person), `_moves`/`_choose`/`_strike`, `_echoes`, `_stun`, `_make_room`, `_footfalls`, `_spit`, `padded` (Lard), `fed_on_body` (Royal Table).
- `lead_rat.gd` (endless): `bulk`, `girth`, `pace`, `set_bulk`, `damage_point` (ellipse), no hits while leaping. Hook: `crowd.gd _surge_breaks` is true from bulk 2.1. `colony.gd configure_bite` uses bulk.
- `king_film.gd`: `--king-film=<bulk>,<scene>[,<yaw>[,<view m>]]` prints every drawing of a scene into one sheet (rendered). `probe.gd` sample has bulk, max_health, gluttony [eaten, people, moves].

## Design

- Growth: bulk = 1 + 2.7 s/(s+26) + Maw King (0.6 + 0.3 stage), up to about 5.8. girth = 1 + 0.43 (bulk-1) for BASE's camera. Fatness in `king.fat()` scales the fat joints; head grows less, crown stays too small.
- Trade: an eaten rat leaves the sim at once (moved to 1e5 and killed, so no splat) and is drawn running to the front of the mouth and hopping in. Pays weight, health, Bite.
- Choice: moving or not Surging he only snaps Pups the Colony can spare (keeps 3 Pups, 8 followers), one per 2.4 s/sqrt(stacks). Standing still and holding Surge for 0.22 s calls a feast: Pups, from stack 2 Adults, 4 followers always left. So never zero by himself. Endless starts with 1 Adult, so in minute 1 nothing is eaten until there are more than 8 followers: verify the first Perk still feels alive, lower `SPARED` if not.
- BASE: `_outline` uses lead_mask/lead_outline shaders if they exist and then drops the red hull; `_ready` replaces `scene.figure` with the king (`head` marker carries chain_marks' crown) and `_make_crown` is skipped. Untested.

## Seen in the sheets

1. He reads as a hedgehog: rims round every tuft. 3a3b48d keeps tufts to the edge, coat smoother.
2. The bare grey belly was hidden from above. Raised up the flanks.
3. Teeth were mush, eyes small. Fewer, bigger; red palate; head larger. Throat turned up to the page for roar, retch, call.
4. Red hull did not show (page turns Woodcut.RED_COLOR black at that width; now Meshes.RED, wider).
5. Vfx ring and cracks draw over him at the pounce: consider a smaller crater or offsetting `thud`.
6. Outstretched limbs at the leap are thin flat planes at 5.6; hind legs bend oddly. Lean shape (bulk 1.0) has not been looked at: `builds/films/king_walk_1.0_120.jpg`.

## Next

1. Render (when allowed): walk at bulk 1, 2, 3.5, 5.6 and several yaws; every move; eat, call, sit, feed, die. At least two more rounds.
2. Early play: one Cannibal, 10 rats; zero rats; `--fixed-kit --grant=cannibal`.
3. Balance: `--build=maw` vs `--build=danse` on 10+ seeds headless. No people were swallowed in the one run: check `_swallow` (needs bulk 1.6 and the Evolution) and max health growth (32 may be too much).
4. Stuck tests at full size in lanes and doors; frame times in a late crowd.
5. Merge check with BASE, then `run_checks` and `--endless-check`.
