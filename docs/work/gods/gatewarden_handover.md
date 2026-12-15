# Gatewarden behaviour and enemy ground fire

15 December 2026 · `gods-gateb` from `777bf5f7` · left uncommitted for Opus. This handover is `docs/work/gods/gatewarden_handover.md`.

## 1. Second-phase rounds

`scripts/modes/endless/first_night/gatewarden.gd` appends Thrust → Hook and Delayed → Knock to the three existing second-phase rounds. The first phase, the phase change and the scripted Watch are unchanged.

| Blow | Mark in metres | Warn from → strike (s) | Recovery |
|---|---|---|---|
| Hook | 9, half-angle 0.16 radians, 0.5 at the feet | 0 → 1.10 | 0.80 hauling, then spent |
| Knock 1 | 0–2.5 | 0 → 0.95 | raises the butt again |
| Knock 2 | 2.5–4.5 | 0.60 → 1.55 | raises the butt again |
| Knock 3 | 4.5–6.5 | 1.20 → 2.15 | 0.90 open at `OPEN_CAP`, then the round ends |

I used the explicit 0.95 s per Knock in the behaviour spec, above its stated 0.85 s floor. The sheet also gives a general 1.15 s floor for circles. The lantern still has its full 1.15 s plus the dash.

- The Hook aims once. After a hit the Lead Rat moves to 2.5 m along that heading over 0.25 s by `move_and_collide`. A nearer rat stays near. It stops at collision, respects the yard's west edge even when he is chasing down the road, and stops before stepping into another active mark. A dodge can escape the pull. God mode still shows it. Surviving exposed followers including Pups move up to 2 m towards him on clear ground. Finishing the Hook takes priority over calling another Watch so the opening is there even with two Adults left.
- Each Knock has its own `WardenKnock` deadline. The first uses the same circle as the lantern. The others reuse `bosses/harbour_mark.gd` and its Light rings. A missing ring print cancels the attack. Leaving the action clears all its marks. Only one Knock can wound the Lead Rat, even after moving out to the next ring. Each has its own Adult cap.
- `scripts/game/impact.gd` adds `Impact.marked_boom`, the exact-mark variant for both moves. Ordinary `Impact.boom` uses a filled disc and native outward throw, which would hit the safe centre and fight the Hook's pull. The new path uses the live zone, kills at most two exposed Adults, settles real Colony deaths and calls the usual Lead Rat hit for a third of maximum health. `Impact.land` supplies `giant_land` and distance-scaled shake (0.30, 0.35, 0.45 for the Knock), paired with `Impact.jolt` even on a miss. Only a wound stops time. The old dash and drop already go through Impact, so their extra unscaled shakes are gone. The roar and takeoff use distance-scaled shake. No sound changes.

## 2. Movement and poses

The same Gatewarden script holds the first 1/12 s of the 0.42 s dash on `spring`, then carries him to the locked spot. The thrust hits from its original position, then moves 1.6 m on `lunge` and 0.6 m on `lunge2` if clear. He still flashes only while weak.

Figure samples the middle of a drawing. With a plain 12 fps clock the first plant would show early, and the second and third would miss their contact ticks. `knock_clock` starts each plant on contact. The last two drawings play into the 0.90 s opening so changing state does not hide the third blow. No changes to Figure or the meshes. This checkout has `DROP_SEEN = 0.5` despite 0.52 in the notes. I left visibility, leap, tracking and landing times alone.

Old tells in seconds remain chop 1.05, delayed 1.85, sweep 0.95, thrust 0.85, lantern 1.15 + 0.42, crouch 0.55 + leap 0.50 and drop 1.75 with 0.875 tracking. The old reach, marks, wounds and recovery times are unchanged, including the oil's existing 8.0, 8.25 and 8.5 s stagger.

## Playground files

- `scripts/modes/endless/playground_duel.gd` adds `hook` and `knock` to the allowed names. The existing ranged start calls his real `_swing`. Forced moves leave the next choice to the queue.
- `docs/testing.md` lists both moves, the ring sequence and a two-round example in Playground.

## 3. Enemy fire

- `scripts/components/weapon_component.gd` defaults FirePatch to `enemy_flame`, swaps the large and small tongues to black and trim, and tints the light after its warm initialization. All gameplay FirePatch callers here are enemies. Damage, lifetimes, geometry and the pooled Bone-Burner rim order are unchanged.
- The Burners also put a separate, solid white Light print over their patches. On first emission, including relighting, the first patch in each ring or line selects the existing `cut()` bone strokes with a black edge on that fire's print. The tongues supply the enemy colour. The Light pool resets these parameters on reuse. No boss, Church, shader or art files changed.
- `scripts/vfx/vfx.gd` reuses the Field-Burner's existing `flame` in a separate non-emissive particle pool with the same cap and Reduced setting. `scripts/vfx/vfx_recipes.gd` sends `enemy_flame` there at the caller's height. White as an instance multiplier preserves the cut's black, enemy key and bone vertex colours. Player and plague fire keep their original material, pool, colours and timings.
- `foe_blow` already uses the selected enemy accent. The arc shader's `swipe` calls `claw` with black and bone cuts. `giant_land` throws grit. Neither needed a colour change. Blood from casualties is separate.

## 4. Checks

`tests/boss_review.gd` adds `gate_blows()` on the existing `struck_at` clock, including the three plant times. `gate_tells()` uses the real Gatewarden scene, Lead Rat and native Colony on the review Square. It accelerates the actions, checks the old warnings and marks, exercises the two-step thrust and the dash, and follows both new choices through their marks, damage, pull, spared followers and openings.

`scripts/modes/endless/check_field_hunt.gd` places the paused cat 0.4 m in front of the stationary Lead Rat, previously always 0.4 m east. This fixes the already reported directional Swipe setup. The 14 Adults, time limit and death assertion stay the same.

Godot 4.6.3 headless, one isolated job at a time. Use `pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -TimeoutSeconds 340 ..."` with `-Check run_checks` or `-Check endless -Arguments @(...,'--seed=43')`. Durations include lock waits. Logs live at `builds/test-runs/<run>/<check>/godot.log`.

All accepted runs below exited 0. I used the temporary worktree Git CA override after the initial quick run printed 138 successes but failed the Windows root certificate read. I removed the override after each job. The initial field run failed only the cat assertion (31/32). The next run reached 32/32 but also caught a parse error from my Knock timing change in the wrong test helper. I moved it to `struck_at`, discarded that run and reran cleanly.

| Route | Result | Seconds | Run |
|---|---|---:|---|
| `--endless-check --first-night=0 --first-night-check` | `FIRST_NIGHT_CHECK checks=61 failed=0` | 280.38 | `20261215-175055-36968-48d5c8cf` |
| `--endless-check --first-night=7 --first-night-check` | `FIRST_NIGHT_CHECK checks=26 failed=0` | 306.27 | `20261215-175535-50064-2697957f` |
| Gatewarden playground | `PLAYGROUND PASS`, 14/14 cues | 273.62 | `20261215-180042-37036-485a8006` |
| `run_checks` | `CHECKS_QUICK checks=138 failures=0` | 35.66 | `20261215-181518-16876-1f4251e4` |
| `--endless-check` | `ENDLESS_FLOW checks=357 failed=0` | 601.75 | `20261215-180515-47948-4981523d` |
| `--endless-check --boss-review` | `BOSS_REVIEW checks=350 failed=0`, `CHURCH CUTS PASS over=0` | 353.00 | `20261215-181554-40488-40a7c367` |
| `--endless-check --area=pits --pits-hunt-check` | `ENDLESS_PITS_HUNT checks=30 failed=0` | 21.51 | `20261215-183337-8452-d2a9ba2d` |
| `--endless-check --area=countryside --field-hunt-check` | `ENDLESS_FIELD_HUNT checks=32 failed=0` | 76.35 | `20261215-183147-15912-c8546575` |
| `--endless-check --town-check` | `TOWN_FLOW checks=28 failed=0` | 27.65 | `20261215-183304-46084-d99a6884` |

The Pits repeat first timed out waiting 600 s for the shared slots before launching. The table shows its successful retry. The final boss review includes the ten oil patches and a Lead Rat moving out with the Knock after its first wound. `git diff --check` passed. C: had 25.9 GB free at handover.

Both First Night runs finished and passed the two leap assertions. The full route printed `FIRST_NIGHT drunkard dead bites=4`, `drop` at 30 s, `thrust` at 70 s, then `FIRST_NIGHT paid lesson=7 bones=110 wallet=274`. The gate start printed `landed` at 30 and 70 s and paid 112 Bones. The five-second samples did not name the new moves. Boss review checks selection and damage. There is no separate Town hunt switch in `check_flow.gd`. The main Town flow includes the Doctor's actual flask FirePatch and boss review runs `town_tells()` for all three Town hunters.

The rehearsal used `--endless-probe --god --rats=0 --playground-no-intro --playground-frame --playground=gatewarden --playground-moves=chop,delayed,sweep,thrust,hook,knock,lantern,dash,roar,leap,spent,walk=2,bite,death --limit=45 --seed=43`. All 14 starts logged in order, Hook at 12.767 s, Knock at 15.033 s, death at 33.433 s. It ended with `PLAYGROUND PASS reason=limit age=45.02 clock=0.00 rats=0 crowd=0 finds=0`.

## Risks and what Opus should run

- Repeat boss review after changing the pose expectations below. Repeat both First Night routes and the playground through the runner. For the visual pass use the hidden desktop at fixed 30 fps, 1280×720, with `--playground-cuts` and at least 1,200 frames. Inspect the actual frames of the spring, lunge, yank, three plants and the handoff into the opening. Check the known rendered Drunkard and leap failures separately.
- Try a dodge through the line, a wall between the Lead Rat and the Gatewarden, a pull near burning oil, low Adults, and stepping back through a spent ring beside the yard wall. Check ring projection and clipping against the wall, and normal and reduced-motion camera response on hits and misses. Native avoidance has a bounding circle for the rings. Damage uses the actual annulus.
- Film the oil, the Doctor's flask, repeated Bone-Burner throws including a reused ring, and the Field-Burner's moving gap in full and reduced effects over cobbles and rats. Check black mass, bone heart, trim coverage, frame cost and a different enemy pigment. The overlay selection reads the Burners' existing `fire_rings` and `fire_lines` entries. Recheck it if their storage changes. Headless checks cannot establish colour coverage, camera feel or visual alignment.

## Art needed

At existing Gatewarden scale (about 4.8 m to the crown anchor) beside the Lead Rat in the yard. All temporary keys are already wired in `gatewarden_meshes.gd`.

- Hook uses `draw`, `coil`, `coil3`, `coil2` and `recoil`, `recoil2`, `guard`. Cut aimed `hook0`, `hook1`, `hook2` extending low to 9 m with the hook turned in, then aimed `hooked`, `hooked2` and `haul` with the iron at his knees and his weight back.
- Knock uses `roar` / `roar2`, three `plant` contacts and the spent breath. Cut `knock_lift0`, `knock_lift1`, `knock1`, `knock2`, `knock3`, `knock_rest0`, `knock_rest1`. Raise the butt in both hands and land progressively harder against the 2.5, 4.5 and 6.5 m edges, feet off the ground on the third, then lean on the haft.
- No missing tokens or new ring artwork. The annulus and enemy flame already exist.
