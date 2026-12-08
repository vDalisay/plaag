# Handover: the Endless checks report honestly

Branch `steady` (worktree `C:\Users\Home\Documents\plaag-steady`, cut from `horde` at `e1963d5d`, with horde merged in up to `bf076adf`). An Opus code lane did the work from the brief Opus (the director) set for a Neon lane. It is code only: no art was made, and none is needed.

Before: every `--endless-check` run on this machine ended FAIL, even with all its checks passed, and a dozen checks failed now and then. After: 0 failed, no `material` line and no exit error, on every run of seeds 43 and 57 and on a sweep of seeds 40 to 52 (counts under "Runs").

Three kinds of fault were found, and each was fixed at its root:
1. **The material line.** Some inks lived only as long as the meshes that wore them, and a skinned mesh asks after its inks once more as it goes.
2. **A check that ran by the wall clock, or by the machine's speed.** Most checks waited "until X, or N ms": on a loaded machine N ms passed in fewer frames. The common dice were never seeded under `--endless-check`. Worker threads finished on whichever frame the machine allowed. So one seed played a different game each run.
3. **A check that measured more than its subject.** In the great blows the escort's own swings, and Sewer Kings grown earlier in the run, killed test rats. Rage compared numbers from two different frames. Black Lightning watched too few Runners, and made its Runners on a fire. The Gnaws read the swarm before it had stepped with its new rats, and let the street's plague take the pile the cat was waiting for. Black Fog's held people were bitten to death within a frame. Pinning the run (2) made these show on one seed every time instead of now and then, so a sweep of seeds found them.

Two were game faults, fixed in the game: a gut pile flung over a wall from the swarm (the Fishwife) and a crow pecking at a Corpse freed under it (a script error). One fault was this lane's own: the pinned clock's first commit broke the quick suite's compile, and the last commit mends it (`RunClock`).

Commits: `7562348f` (pinned check, inks, Trophies, escort, Rage, Black Lightning's watch), `024c58d4` (merge of horde `bf076adf`), `3fc32caa` (the seed sweep's faults), `10598e0a` (`RunClock`, the quick suite), and the commit with this handover.

## A. `ERROR: Parameter "material" is null.`

**Cause (found; reproduced with sentinels on every Material and node freed).**
- `Ink.convert_material` caches a converted ink on its source only weakly (`_ink_conversion`, a WeakRef). So the meshes that wear an ink are its only strong holders.
- When a skinned MeshInstance3D is freed, it lets go of its surface-override materials first, and the inks die there. Then it lets go of its skin. That marks its render instance dirty again, and freeing the instance updates it.
- In the headless (dummy) renderer, the update reads each surface's material through `material_get_instance_shader_parameters`. It reaches the freed ink's dead RID and logs the line, once per surface.
- The rendered renderer tracks material dependencies and clears a freed material from its instances, so the line is never seen with a window.
- Who it was: the Rat Catcher Journeyman's terrier, whose three skinned surfaces wore only shared inks. The Fights check brings in a catcher Journeyman and frees him. The line came a varying number of frames later (3, 6 or 12 times), whenever that terrier went.

**Fix.**
- `Ink.apply(root)` keeps every ink it hands out on `root` (`_inks`).
- `Dress.dye` keeps its dyed copies on the model (`_dyed`).
- A node's metadata outlives its children (they are freed first) and its own render instance (metadata goes in `~Object`). So an ink now outlives every mesh that wears it.
- `convert_node(n, kept := [])` gathers what it hands out. `InkStyle._flush` still calls it with one argument.
- Nothing is silenced or filtered.

**Proof.**
- The line is gone in every run since (see "Runs").
- With the one `set_meta` line removed, seed 57 logs it again (`Parameter "material" is null.` ×12 between the two logs).

### "N resources still in use at exit"

**Cause.**
- The Fights and Gnaws checks bring in an Elite. Afterwards they took its Trophy out of `rites.trophies` by hand.
- `rites._exit_tree` breaks the Trophy↔Band cycle (and the Band↔company cycles) only for Trophies still in that list. So the check's Trophy, its Band and its Sign's prints leaked at exit.

**Fix.** Both checks now take the Trophy off with `rites._unwear`, as the game does: the fight is cleared, the Band let go, the Sign freed.

**Proof.** `--verbose` runs before and after; the ERROR is gone in every run since.

### Left: one warning, which does not fail the run

`WARNING: ObjectDB instances leaked at exit` is counted as a warning (the runner passes it). It is older than this lane: it was in the baseline too.

`--verbose` lists the leaks:
- **The Archers' company cycles.** `archers.gd` `Company.band` ↔ `Band.company` is never broken. A dismissed Company is also still referred to by its fallen shields, and members read `p.band.company` while they leave.
- **A SceneTreeTimer** still pending at exit.
- **The GDScripts that hold them.**

Breaking the cycle safely needs a decision on when a dismissed Company may let go (after its last member and shield). That is not cheap, so it was not done here.

## B. The flaky checks

### Pinned checks (the shared cause)

**Cause.** Under `--endless-check` the game played a different game each run, and the checks waited by the wall clock:
- **The common dice were not seeded.** `round.gd` seeds `seed(town_seed)` only for versus pairs. Under `--endless-check` the global dice (`randf()`, `randi()`, `Array.pick_random()`) were random. Nine entity dice also called `randomize()` on their own: the Exterminator's, the terrier's, the Cat's, the Townsperson's, a District's resident types, Contagion's, the fleas', the Gnaws' and the Titan's blows.
- **Workers finished whenever.** Worker results were taken on whichever frame they finished: the nav bake thread, `crowd_paths`, the Sign prints and the chunk scenery join. Each is polled with `is_task_completed`.
- **Budgets read the machine.** Per-frame budgets read the machine's speed: `chunk_round` µs budgets and `Engine.get_frames_per_second()`, and the `wide_street` join budget.
- **Waits ran by the wall clock.** About 80 waits in the checks were "until X, or N ms of `Time.get_ticks_msec()`". A loaded machine reaches N ms in fewer frames, and the game's own clocks run by frames (fixed 30 FPS headless). So a busy machine gave a check less game time.
- **Rate limits ran by the wall clock too.** Game-side flashes and rate limits (a deflect flash, the arrival feel, the Sign's rattle, hit flashes) used it as well.

**Fix: `Run.pinned`, true under `--endless-check` only** (which `--areas-check` also runs under: `--endless-check --areas-check --area=X`).
- `Run._ready` seeds the common dice from the run's seed. `round.gd` seeds them with `town_seed` when pinned, as it does for versus pairs.
- Each entity die that called `randomize()` now takes `seed = randi()` from the common dice. That is random in play, and the seed's own under a check.
  - None of the game's own seeded dice (`round.dice`, `draft_dice`, a world seed's derived dice) changed: seeds 43 and 57 throw them exactly as before.
- `Run.now_ms()` is the frames' own unscaled time when pinned, and `Time.get_ticks_msec()` otherwise. Every check and every game clock that read the wall clock now reads it.
- `Run.task_done(task)` and `Run.group_done(task)` say "done" at the first asking when pinned. The caller then waits for the task, so a worker's result always arrives on the frame it is first asked for.
  - The nav bake runs at once instead of on a thread.
  - The scenery joins at once.
  - `chunk_round` counts steps, not µs (always the second step in reach, never a third). It reads no frame rate.
  - `wide_street` joins all that waits.
- `exterminator.gd` parted two who stand on one spot by `get_instance_id() % 7`. An object id depends on what else was allocated, worker threads included. It now uses the order they came (`_order`).
- **`RunClock` for scripts that cannot name `Run`.** The quick suite (`tests/run_checks.gd`) is a `--script` run and compiles its scripts before the autoloads are added, so a script in its chain cannot name `Run` (`hud_marks.gd` already said so of `ward.gd`). The first pinned commit had put `Run.now_ms()` and `Run.task_done()` into eleven such scripts, and the quick suite failed to compile ("Identifier not found: Run"); the endless runs did not show it. `scripts/game/run_clock.gd` (no `class_name`, so no new global class to import; preloaded by path) reads the Run autoload from the tree root when called, and falls back to the wall clock and the worker's own word without one. Those eleven call it instead: `exterminator`, `game_feel`, `infection_component`, `picker_emblems`, `hud_drop_card`, `hud_health`, `hud_marks`, `gnaw_menu`, `world_overlay`, `gorge_vignette`, `fire_light`. Every other script names `Run` as before.

**Why this weakens no check.**
- The game's rules are untouched; only where a clock is read changed.
- A pinned run is a run on a fast machine with that seed. Every wait a check makes is the same number of game frames as before on an idle machine, and never fewer.
- No threshold or window was changed. The 30 s, 12 s and 1.2 s windows are the same lengths, now in game time.

**Weak spot.** Pinned checks no longer exercise a worker that is late (a slow machine's path). The rendered runs, the probes and play still do, because none of them is pinned.

### Each check

**"Great blow (reliquary)" / "Great blow (bell)": rats in dodge survive (16-19/20).**
- **Cause (found).** Logged frame by frame: on the frame a dodge rat died, an escort soul's `swung` changed.
  - `encounter.fight(s)` swings every 1.7 s (1.5 s for the Inquisitor's). Each swing knocks back rats within 1.9 m and kills one follower within 1.6 m (`kill_one_follower_near`), if two rats stand within 2 m.
  - The pikes and censers walk with their boss, so they stood near the dodge or shape spot in some runs and not in others.
- **Fix.** While the check measures (its 5 s window), it holds each soul's swing clock (`s.t = 0.0` before every frame), so the escort never swings. The check already cleared the Crowd from the spots "so only the blow acts on test rats"; this does the same for the escort.
- **Why not weaker.**
  - The assertions are unchanged: 20/20 in the dodge, and seared exactly to the cap.
  - The escort's melee is not the great blow's, and it has its own checks.

**The same, once pinned: "rats in dodge survive (18/20 alive)" on seeds 44, 46 and 52, every run.**
- **Cause (found).** Logged the dodge rats frame by frame: two or three were thrown 4 to 6 m out of the dodge in one sim step, before the strike, and the blow then took them where they landed.
  - Sewer Kings grown earlier in the run (`rat_info.grown > 0`) were still in the Colony. The check holds the whole Colony on the one spot while it sets the blow up.
  - The sim's `king_push` (`crowd.cpp`) shoves each smaller rat inside a King's body part of the way out of it, every step. Unlike the Crowd's own push it is not capped per step, so with several Kings stacked on one spot the shoves add up to metres.
- **Fix.** The Kings go (`sim.kill_rat`) before the blow is set up. A King is no part of a great blow.
- **Why not weaker.** The 20 dodge rats are the same plain Followers, and the assertion is still 20/20. The Kings' shove is the sim's, and the Sewer Kings have their own checks (Evolutions).
- **Proof.** With the blow made to reach everywhere and uncapped, all three fail "rats in dodge survive (0/20 alive)" on seed 44.
- **Left (a note for the game, not changed).** In play, several Kings stacked together can still throw a smaller rat metres in a step. Nobody has reported it; a cap like the Crowd's push would settle it if it is ever seen.

**The Inquisitor's great-blow sear cap (killed = seared+1 or +2, seed 57).**
- **Cause (found).** The same as above: an escort swing killed one or two shape rats on top of the seared cap.
- **Fix.** The same hold.
- **Proof.** With the cap ignored in `GreatBlow` (`room = 1 << 20`), all three great blows fail: bell seared 133 of cap 84, Inquisitor 121 of 79, Reliquary 106 of 69.

**"Rage: the Colony's numbers come back" (and "Adults Bite harder...").**
- **Cause (found).** It failed with chunk 42.692/42.710.
  - `Colony._sync_params()` computes `synced_*` at the start of each sim step, from that frame's `bite_chunk` and the others.
  - The check read `synced_chunk` and `bite_chunk` one step later. By then `bite_chunk` had moved (the street's kills grow it), so the two numbers came from different frames.
- **Fix.** The check calls `colony._sync_params()` just before each read, so both sides of each ratio come from one frame. That is what the sim is handed at its next step.
- **Why not weaker.** The ratios must still be exactly Rage's multipliers while it burns (1.35, 0.8, 1.25) and exactly 1 after.
- **Proof.** With `Rage.mult` stuck on, the check fails (chunk 57.634/42.692, cooldown 0.816/1.020).

**"Evolutions: Black Lightning leaps the Runners..." (4 bolts, 2 leaps, false leaping, 2 Bites).**
- **Cause (best-supported suspicion; not reproduced pinned).** Bolts fired, and the sim counted leaps and Bites, yet no watched Runner was seen leaping.
  - The check watched the 64 Runners nearest the Lead Rat within 40 m, plus the 14 it made.
  - A bolt sends the Runner nearest each hop, and later hops zigzag up to 20 m out along people. With a big Colony the sent Runner was outside the watch.
  - Its 1.2 s window was also wall-clock (now pinned).
- **Fix.** It watches every Runner in the Colony, taken just before the bolt (one in the air is no longer among the nearest).
- **Why not weaker.** It still requires a bolt, a leap counted by the sim, a Runner seen in the air, and a Bite.

**The same, once pinned: "1 bolts, 0 leaps, false leaping, 0 Bites", seed 48, every run** (after the Black Fog fix below changed what stood in the street by then).
- **Cause (found).** Logged each frame: the bolt fired and queued its nine leaps, and on that same frame 13 of the check's 14 Runners died, the last one the next frame. So no sent Runner was alive when its leap came due.
  - Traced the kill to a `FirePatch` (`weapon_component.gd`) burning on the Lead Rat's spot. A fire kills every Follower inside it, every frame. Someone in the street had thrown it at the Lead Rat, who stands there unhurt (god mode) all through the Breeds checks. The check makes its Runners within 2 m of the Lead Rat.
- **Fix.** The street's fires are put out (`retire()`, as one that burns down is) just before the Runners are made, and on each frame of the 1.2 s window.
- **Why not weaker.** The assertion is unchanged. With the leap itself broken (`sim.leap` not called) the check fails (0 leaps).

**"Fights: Elites and Journeymen spawn again..." and "Gnaws: an Elite gets the shorter pile".** These were not flaky themselves. They are where the Trophy cleanup above changed. The Fights check frees its Journeyman with `queue_free()`, as before.

**"Inquisitor end: outrunning his chain breaks it..." (outrun=0, chain hooked 0.82, not over, seed 43 on a loaded machine).**
- **Cause (suspicion).** The waits before it were wall-clock (`_inquisitor_hooked` 15 s, `_inquisitor_bite_until` 30 s, `_inquisitor_quiet` 10 s).
  - On a loaded machine they ran fewer frames, so the fight reached this step in another state, with a different chain and hand.
  - Then 4 frames of running were not past the chain's length.
- **Fix.** Pinned: the same frames, the same chain, every run.
- **Why not weaker.** The step and its assertion are unchanged.

**"Gnaws: a townsperson gets the least pile..." (0 rats; 1 dropped: 1 near), every run of seed 45 once pinned.**
- **Cause (found).** Logged at the fall: `query_crowd` round the body found 1 rat on the first frame and 49 one frame later, the same 48 Brutes standing still.
  - `gnaw()` counts the rats round a body with `colony.query_crowd`, which reads the sim's spatial hash from its last step.
  - The check puts its rats down, calls `colony.settle()`, then lets the body fall. Before, it always waited out the piles of the step before, which gave the sim a step. When there were none to wait out, the body fell before the sim had stepped once with the new rats, so they were not in the hash yet.
  - `await get_tree().physics_frame` resumes before the nodes' `_physics_process` in that tick, so one await alone is not a step.
- **Fix.** Two physics frames after `settle()`, so the sim steps with those rats before anything falls.
- **Why not weaker.** The count, the pile's size and the tug are asserted as before. The game itself never drops a body on rats made that frame.

**"Gnaws: a cat that lies still gets the least pile" (0 rats; 4 piles of it), every run of seed 49 once pinned.**
- **Cause (found).** The pile was dropped because the street already had `STEPS[LEAST].most` (4) least piles. While the cat lay still, townspeople elsewhere in the street died of the plague, and each of those bodies took a least pile first.
- **Fix.** While the cat falls, everyone standing in the street is Warded (`ward_left = INF`), and their Wards are given back after. The cat check already cleared the bodies of earlier steps; this keeps new ones from coming in its window.
- **Why not weaker.** The quota is unchanged and still applies to the cat. The assertion (a least pile on the cat, its rats and tug) is unchanged.
- **Proof (both Gnaws fixes).** With `gnaw()` refusing every least pile, the townsperson, the cat and the "12 dying at once" checks fail on seed 44.

**"Evolutions: Black Fog joins the Bites into one fog that sickens" (0 ticks, 0 sickened), seed 51.**
- **Cause (found).** The fog lay on the bitten (0.1 m off), but all seven people the check held in it were dead before its first once-a-second tick.
  - `_hold` set their Infection back every frame so the swarm's own Bites would not take them first. Late in a run, the Bites landing on one person in one frame came to more than 100 (44 a Bite, several at once; a grown King's 233), so they died between two holds.
- **Fix.** While `_hold` holds people, their Bite chunks count for nothing (`chunk_multiplier = 0`, given back after). The fog sickens through `catch_plague`, which that multiplier does not touch.
- **Why not weaker.** The fog must still join the Bites, tick, and sicken someone standing in it. With `_sicken` broken (returns 0) the check fails (0 ticks, 0 sickened).

**"Harbour folk: fleeing Fishwife flings fish guts and pulls nearby Followers" (dist 7.32 -> 7.46), seed 41. A game fault.**
- **Cause (found).** Logged the pulled rats: all three ran at the pile at 3.8 m/s and stayed put. The straight line from each to the pile was blocked about half a metre on, by a wall just past the Lead Rat; the pile lay 7 m away on the far side.
  - Lured Followers run straight at the pile (the sim's lure steering takes no path).
  - `_pick_gut_landing` only asked that the landing be open ground in bounds, so a pile could land over a wall from the swarm and hold the rats against that wall for its 4 s.
- **Fix (game).** `_pick_gut_landing` also asks for a clear line from the Lead Rat to the landing (`nav.clear_line_xy`), and otherwise tries its next spot.
- **Why not weaker.** The check is unchanged. With the pull broken (lured rats sent to the Lead Rat) it fails (dist 1.86 -> 2.06).
- **The dice.** This draws the Harbour folk's own dice (`_dice`, seeded from the world seed) the same way. Their throws after a landing are moved on only where a landing that is now refused was taken before.
- **Left.** The pull still takes any Follower within 7.5 m of the pile, and a lured Follower still runs straight. One that stands behind some other wall from the pile (away from the Lead Rat) is still held against it. Steering the lured along the nav field would settle that; it was not needed here.

**A script error: "Invalid type in function '_corpse_alive'... (previously freed)", seed 47. A game fault.**
- **Cause (found).** A crow diving at or pecking a Corpse (`murder.gd`) keeps it as `b.corpse`. When the Corpse is freed under it (its remains taken), `_corpse_alive(body: Node3D)` is handed a freed object, which GDScript refuses for a typed argument. The bird's step stopped there each frame.
- **Fix (game).** `_corpse_alive` takes an untyped body, and `_take_corpse` reads the list's entry untyped, so a freed Corpse is simply not alive.

**Nest Gather, Cordon (seed 43), the other Evolutions, Results, "Breeds: Runners dart", "Cherub end: the Eagle's shadow follows...".**
- **Cause (suspicion; none failed in 6 unpinned baseline runs here).** Each reads state the unseeded dice and worker timing shaped:
  - which people stand where (Cordon's ring, the Gnaws' Elites, the Runners' darts at people near the Lead Rat);
  - which Finds and Bones lie about (Nest Gather);
  - the boss's place and blows (the Eagle's stoop must be hunting with a second left when the Lead Rat is moved).
  
  Each also waited by the wall clock (the Cherub's waits run 10-30 s; Results waits on the picker).
- **Fix.** Pinned.
- **Why not weaker.** No check was changed.
- **Proof.** All passed in every pinned run since (see "Runs"), on seeds 40 to 52.

### Left: not every run is yet the same game

With all the above, a pinned seed is not yet bit-for-bit the same run. Logging the town every frame (positions of people and rats) showed the people's positions part first, at a varying frame (6030, 7970, 10060). The dice, clocks and workers were the same by then.

- **Suspicion.** The physics server orders its pairs, contacts and `intersect_shape` results by object ids, RIDs or addresses. Those shift with what worker threads allocate (the Sign prints, nav and paths), so `move_and_slide` among people resolves in another order.
- **Not resolved.** It does not reach any check now: every check passed on every pinned run. A future check that leans on exact people positions late in a run could see it.
- **What would settle it.** Log per-person `move_and_slide` results around the first differing frame, and compare with the Sign prints made on the main thread when pinned.

## Runs

All through `tests/run_tests.ps1 -LockWaitSeconds 600`, headless, on this machine, with other lanes' runs sharing the lock. "PASS" is the runner's own verdict: 0 failed checks and no `ERROR:` line anywhere in the logs. The one warning in every run is the ObjectDB leak (part A).

| When | Runs | Result |
| --- | --- | --- |
| Before (horde `e1963d5d`, unpinned) | 43 ×3, 57 ×3 | **0/6 PASS.** The `material` line in 5 of 6 (3 to 12 times). Failed checks: Rage (1), Inquisitor sear cap (3), Bell dodge 19/20 (1). |
| Pinned, before the ink and Trophy fixes | 10 runs on 43 and 57 | 0/10 PASS, though every one had 0 failed checks: the `material` line (8) or "2 resources still in use at exit" (3). |
| Commit `7562348f` | 43 ×3, 57 ×3 | 6/6 PASS. |
| Sweep of other seeds on `7562348f` | 40, 41, 42, 44 to 52, once each | **4/12 PASS.** Each failure came back on every rerun of its seed: Fishwife (41), great-blow dodge (44, 46, 52), Gnaws least (45), Gnaws cat (49), `_corpse_alive` script error (47), Black Fog (51). |
| While fixing those | the failing seed, 1 to 3 times each | Black Lightning on 48 appeared after the Black Fog fix and failed every run until fixed. |
| Commit `10598e0a` (final) | 43 ×3, 57 ×3 | **6/6 PASS**, 293 checks, 0 failed, no `material` line, no exit error. |
| Commit `10598e0a` | 40, 41, 42, 44 to 52, once each | **12/12 PASS**, 293 checks each, 0 failed. |
| Commit `10598e0a` | `--endless-check --areas-check --seed=43`, town / pits / countryside | PASS: 50, 21 and 46 checks, 0 failed. |
| Commit `10598e0a` | quick suite (`run_checks`) | PASS. It failed to compile on `7562348f` and `3fc32caa` (see `RunClock` above). |
| Commit `10598e0a` | `--endless-probe --dodge --limit=900`, seeds 43, 44, 45 | PASS (no errors). Unpinned bot runs: the Lead Rat died at minute 11 (43), minute 4 (44) and minute 13 (45). Not compared with horde: probes are not pinned, so one run of each says little. |

**Deliberate breaks** (each on one seed, reverted after; at least one for each kind of fix):
- The inks kept on the root removed: the `material` line comes back (×12, seed 57).
- `GreatBlow` uncapped: all three "seared up to cap" fail (seed 57). Uncapped and reaching everywhere: all three "rats in dodge survive" fail, 0/20 (seed 44).
- `Rage.mult` stuck on: "Rage: the Colony's numbers come back" fails (seed 57).
- `gnaw()` refusing every least pile: the townsperson, cat and "12 dying at once" Gnaws checks fail (seed 44).
- `_sicken()` returning 0: Black Fog fails, 0 ticks (seed 41).
- Lured rats sent to the Lead Rat: the Fishwife check fails, dist 1.86 -> 2.06 (seed 41).
- `sim.leap` not called: Black Lightning fails, 0 leaps (seed 44).

## Decisions taken without asking

- **Pinned under `--endless-check` only** (and so `--areas-check`, which runs under it). The probes, films, rendered runs and play keep the wall clock and their workers.
- **Where a check set its scene up so that something else than its subject acted** (the escort's swings, the Kings' shove, the street's plague deaths, the swarm's Bites on held people, a fire on the Lead Rat's spot), that other thing is held off for the check's window, as the checks already did for the Crowd. Where the fault was the game's (a gut pile over a wall, a freed Corpse), the game was fixed and the check left alone.
- **The Kings' uncapped shove and the Fishwife's lure steering were left as they are** in the sim; see their notes above.
- **A pinned check takes a worker's result at the first asking**, and waits for it there. This costs a pinned check a little wall time and never a frame.
- **Entity dice take `randi()` from the common dice instead of `randomize()`.** In play this is still random, because Godot seeds the common dice at start. Under versus pairs (seeded) these dice now follow the pair seed too, and they draw from the common dice, which shifts later common-dice throws in a pair. The game's own seeded dice are unchanged.
- **Inks are kept on the model root** rather than made strong in the cache. A strong cache would keep every ink ever converted for the whole run.
- **The ObjectDB leak warning was left.** See part A.

## Commands for review

All are run through `./tests/run_tests.ps1 -LockWaitSeconds 600`. Run `-Check import` once first: `scripts/game/run_clock.gd` is new.
- `-Check endless -Arguments @('--endless-check','--seed=43')`, three times (and `--seed=57` three times).
- `-Check endless -Arguments @('--endless-check','--seed=N')` for any other N: a sweep finds a check that depends on one seed's town.
- The quick suite: `./tests/run_tests.ps1`.
- `-Check endless -Arguments @('--endless-check','--areas-check','--area=town','--seed=43')`, and the same with `--area=pits` and `--area=countryside`.
- `-Check endless -TimeoutSeconds 600 -Arguments @('--endless-probe','--seed=43','--dodge','--limit=900')`, and the same for seeds 44 and 45.
- To see what leaked at exit, the engine needs `--verbose` before the `--`. The runner puts everything in `-Arguments` after the `--` (as the game's own arguments), so this takes a local edit of `$engineArgs` in `tests/run_tests.ps1`, not committed. The details go to `stdout.log`.

## Weak spots

- **Pinned checks do not see a late worker.** The probes, rendered runs and play still do.
- **Not every pinned run is yet bit-for-bit the same game** (see "Left" in part B). Every check passed on every pinned run, but a check that leans on exact positions of people late in a run could part.
- **Held off, not removed.** The great blows, Gnaws cat, Black Fog and Black Lightning checks now hold off the escort, the Kings, plague deaths, the swarm's Bites and fires for their windows. A fault in how one of those meets its subject would not show in those checks; it would have to show in the subject's own checks or in play.
- **Only seeds 40 to 52 and 57 were swept.** Another seed's town may still find a check that leans on something else than its subject; a sweep is how to find it.
- **The sim's lure steering and the Kings' shove** are left as they were (notes under the Fishwife and the great blows).

## Incidents

Twice during this lane a file in the main checkout (`C:\Users\Home\Documents\plaag`, branch `horde`) was written by mistake: `[IO.File]` calls with a relative path resolve against the process's current directory, which was the main checkout, not the worktree. Both times it was `scripts/modes/endless/check_flow.gd`: first 84 lines of temporary debug tracing, then the Rage `_sync_params` and Gnaws `_unwear` lines of this lane. Both times `git status` there showed it, and `git checkout -- scripts/modes/endless/check_flow.gd` there put it back. The main checkout is clean. From then on every write used an absolute path into the worktree.

## Art needed

None. No art was made or altered.