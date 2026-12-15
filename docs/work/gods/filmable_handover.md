# Filming the Church, the Gatewarden and Wrath

15 December 2026 · `gods-film` · playground only, uncommitted

## Replay on the old drawings

Take these six game files and `docs/testing.md` together. There are no test edits or art changes. The playground still requires a debug build.

| File under `scripts/modes/endless/` | Purpose |
|---|---|
| `playground.gd` | Validate guests and moves, refuse bad requests, dispatch the first script, share the move and camera logs, and give the boss walking room in a stationary probe. |
| `church/playground_church.gd` | Bring the real encounter through the Church schedule, select patterns and casts at free turns, and follow each encounter through its fall. |
| `church/schedule.gd` | Honour the playground's skipped introduction and keep rewards, progression and victory pages out of the recording. The Church still ticks and draws the dying encounter. |
| `church/sealed_fight.gd` | Yield the ring camera to an explicit playground frame. |
| `first_night/gatewarden.gd` | Offer a scripted turn during the walk. The normal rounds and the playground share the same swing and spent methods. |
| `playground_duel.gd` | Instantiate the Gatewarden or a hostile Wrath scene directly, choose turns and observe follow-throughs. Finish preparing the Rat King's existing figures before filming. |

`docs/testing.md` lists the new flags, kinds, grounds, moves and the three Abomination routes found in `tests/rites_flow.gd`. This file, `docs/work/gods/filmable_handover.md`, records the takes and checks.

## Full takes

Run one line at a time from this worktree. The `--playground-moves` value on each line is the move list in film order. The frame counts include room for the fall and are estimates from rehearsals. The recorder writes 30 frames per game second to the runner's `endless` folder. Use the zero-based `frame=` on `PLAYGROUND move=` in `godot.log` to cut, and `PLAYGROUND seen` for the projected position and phase. A hit-stop can add frames. A recorder reaching its frame count proves only that it recorded that many frames. Check for the death cue before cutting.

```powershell
pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 900 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--god','--seed=43','--rats=0','--playground-no-intro','--playground-frame','--playground=gatewarden','--playground-moves=chop,delayed,sweep,thrust,lantern,dash,roar,leap,spent,walk=2,bite,death','--frames=1020')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 900 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--god','--seed=43','--rats=0','--playground-no-intro','--playground-frame','--playground=inquisitor','--playground-moves=raise,strike,cast,haul,pull,stagger,great,walk=2,bite,death','--frames=1050')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 900 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--god','--seed=43','--rats=0','--playground-no-intro','--playground-frame','--playground=bell','--playground-moves=ring,toll,great,walk=2,bite,death','--frames=1110')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 900 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--god','--seed=43','--rats=0','--playground-no-intro','--playground-frame','--playground=reliquary','--playground-moves=bearers,blaze,great,walk=2,bite,death','--frames=870')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 900 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--god','--seed=43','--rats=0','--playground-no-intro','--playground-frame','--playground=cherub','--playground-moves=plough,roar,rise,stoop,sweep,name,walk=2,bite,death','--frames=1920')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 900 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--god','--seed=43','--rats=0','--playground-no-intro','--playground-frame','--playground=forsworn','--playground-moves=drag,cut,plant,split,gaze,reach,walk=2,bite,death','--frames=1620')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 900 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--god','--seed=43','--rats=0','--playground-no-intro','--playground-frame','--playground=archangel','--playground-moves=sweep,fan,cross,rain,wheel,eyes,judge,eyeline,field,fan2,star,sweep2,wheel_eyes,tempest,walk=2,bite,death','--frames=2640')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 900 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--god','--seed=43','--rats=0','--playground-no-intro','--playground-frame','--playground=wrath:great_crow','--playground-moves=warn,rush,walk=2,bite,death','--frames=450')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 900 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--god','--seed=43','--rats=0','--playground-no-intro','--playground-frame','--playground=wrath:tide','--playground-moves=warn,rush,walk=2,bite,death','--frames=450')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 900 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--god','--seed=43','--rats=0','--playground-no-intro','--playground-frame','--playground=wrath:great_bubo','--playground-moves=burst,walk=2,bite,death','--frames=450')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 900 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--god','--seed=43','--rats=0','--playground-no-intro','--playground-frame','--playground=wrath:danse','--playground-moves=warn,rush,walk=2,bite,death','--frames=450')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 900 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--god','--seed=43','--rats=0','--playground-no-intro','--playground-frame','--playground=wrath:maw','--playground-moves=pounce,walk=2,bite,death','--frames=450')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 900 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--god','--seed=43','--rats=0','--playground-no-intro','--playground-frame','--playground=wrath:drowned','--playground-moves=warn,slam,walk=2,bite,death','--frames=450')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 900 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--god','--seed=43','--rats=0','--playground-no-intro','--playground-frame','--playground=wrath:rat_wheel','--playground-moves=warn,rush,spin,walk=2,bite,death','--frames=450')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 900 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--god','--seed=43','--rats=0','--playground-no-intro','--playground-frame','--playground=wrath:rat_king','--playground-moves=warn,rush,walk=2,bite,death','--frames=450')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 900 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--god','--seed=43','--rats=0','--playground-no-intro','--playground-frame','--playground=wrath:wyrm','--playground-moves=warn,gather,rush,gape,roar,walk=2,bite,death','--frames=450')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 900 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--god','--seed=43','--rats=0','--playground-no-intro','--playground-frame','--playground=wrath:rider','--playground-moves=warn,rear,rush,ride,walk=2,bite,death','--frames=450')"
```

## What the camera sees

- All takes use the open Town square. No Church terrain flag is necessary. The first three are the street Inquisitor, Bell and Reliquary. The Cherub and Archangel seal the square and the Forsworn seals the spot where the trunk would be. There is no tree or field scenery. The Cherub uses its existing open-ground furrows.
- The chain needs a real hit. A stationary probe lets the Lead Rat back out for it. `stagger` snaps the hooked chain. A player can still dodge it. `ring` and `toll` each run the whole ringing action. The Reliquary carries itself on its real bearers, and the bite goes through their shared meter.
- During a script the Cherub's faces and the Forsworn's tasks resist Infection so that losing one cannot skip the requested pattern. Their lowered windows still play. The Archangel uses its plans, with `judge` for judgement. A walk is the boss's normal time between attacks, including drift or a return home. The Cherub has no separate walking cycle.
- The Gatewarden's `dash` follows the lantern warning. `leap` takes the solo crouch, rise, drop and landing, without the Watch or the First Night's gate. `spent` is his normal vulnerable opening.
- Wrath uses the hostile form with no player oath, growth or Trophy. Queuing a late phase alone starts its warning too. Two names for the same phase print on the same frame. The Drowned God's limb strikes from its warning without a rush. The Wheel spins throughout, faster in the rush. A real bite changes Infection, but Wrath has no special struck pose. Its death removes the form as in the Round. No new drawing was supplied.
- Use `death` last. These bosses have no playground respawn. For extra takes, `walk` means `walk=2` and any positive duration works. Use one Wrath form at a time.

## Headless rehearsals

For each full take above, use `-TimeoutSeconds 300`, omit `-Rendered -FixedFps -Resolution 1280x720` and replace `--frames=N` with `--limit=S` using the integer part of the reported age. Use the rat count in the result. The runs span the implementation and camera passes. Every `PLAYGROUND move=` list in this table matched its command above exactly, including the final bite and death. Run IDs identify `builds/test-runs/<run>/endless/godot.log`.

| Kind | Run | Result |
|---|---|---|
| `gatewarden` | `20261215-134747-48680-01e0ab23` | `PLAYGROUND PASS reason=limit age=36.02 clock=0.00 rats=80 crowd=0 finds=0` |
| `inquisitor` | `20261215-134947-10728-092b5f20` | `PLAYGROUND PASS reason=limit age=37.02 clock=0.00 rats=0 crowd=0 finds=0` |
| `bell` | `20261215-135030-20896-6afffb68` | `PLAYGROUND PASS reason=limit age=38.02 clock=0.00 rats=0 crowd=0 finds=0` |
| `reliquary` | `20261215-135143-44044-b500b854` | `PLAYGROUND PASS reason=limit age=35.02 clock=0.00 rats=0 crowd=0 finds=0` |
| `cherub` | `20261215-134857-49776-14afaa6d` | `PLAYGROUND PASS reason=limit age=69.02 clock=0.00 rats=0 crowd=0 finds=0` |
| `forsworn` | `20261215-134923-19128-6db89db6` | `PLAYGROUND PASS reason=limit age=55.02 clock=0.00 rats=0 crowd=0 finds=0` |
| `archangel` | `20261215-134712-50240-97a1afd7` | `PLAYGROUND PASS reason=limit age=95.02 clock=0.00 rats=80 crowd=0 finds=0` |
| `wrath:great_crow` | `20261215-133802-476-d2075f4d` | `PLAYGROUND PASS reason=limit age=18.00 clock=0.00 rats=0 crowd=0 finds=0` |
| `wrath:tide` | `20261215-133829-49180-9d7b9e2c` | `PLAYGROUND PASS reason=limit age=18.00 clock=0.00 rats=0 crowd=0 finds=0` |
| `wrath:great_bubo` | `20261215-133940-49516-3cc6db67` | `PLAYGROUND PASS reason=limit age=18.00 clock=0.00 rats=0 crowd=0 finds=0` |
| `wrath:danse` | `20261215-134007-49180-1bcf4037` | `PLAYGROUND PASS reason=limit age=18.00 clock=0.00 rats=0 crowd=0 finds=0` |
| `wrath:maw` | `20261215-134033-49224-cf0384f7` | `PLAYGROUND PASS reason=limit age=18.00 clock=0.00 rats=0 crowd=0 finds=0` |
| `wrath:drowned` | `20261215-134141-49340-ba3c6c8a` | `PLAYGROUND PASS reason=limit age=18.00 clock=0.00 rats=0 crowd=0 finds=0` |
| `wrath:rat_wheel` | `20261215-134302-19076-4eb281d7` | `PLAYGROUND PASS reason=limit age=18.00 clock=0.00 rats=0 crowd=0 finds=0` |
| `wrath:rat_king` | `20261215-134346-15180-d8228def` | `PLAYGROUND PASS reason=limit age=18.00 clock=0.00 rats=0 crowd=0 finds=0` |
| `wrath:wyrm` | `20261215-134814-416-aef64aac` | `PLAYGROUND PASS reason=limit age=18.00 clock=0.00 rats=0 crowd=0 finds=0` |
| `wrath:rider` | `20261215-134410-50200-7ee5df8c` | `PLAYGROUND PASS reason=limit age=18.00 clock=0.00 rats=0 crowd=0 finds=0` |

An additional Inquisitor run with 80 followers (`20261215-134331-27320-9809a775`) took `cast,pull,cast,pull,stagger,walk,bite,death` and printed `PLAYGROUND PASS reason=limit age=40.02 clock=0.00 rats=80 crowd=0 finds=0`.

All three invalid requests exited cleanly without a script or engine error.

- `20261215-134453-48404-dfc2e344` printed `PLAYGROUND REFUSED Unknown playground move 'rush' for wrath:maw. Known moves: walk=<seconds>, walk, bite, death, pounce`
- `20261215-134612-49356-12c928a2` printed `PLAYGROUND REFUSED Unknown playground move 'ward=1' for gatewarden. Known moves: walk=<seconds>, walk, bite, death, chop, delayed, sweep, thrust, lantern, dash, roar, leap, spent`
- `20261215-134643-49640-41e6dc3c` printed `PLAYGROUND REFUSED Unknown playground move 'plough' for bell. Known moves: walk=<seconds>, walk, bite, death, ring, toll, great`

## Rendered samples

The runner recorded the following excerpts on its hidden desktop at 1280×720, fixed 30 FPS. Use the full commands above with these shorter move lists and frame counts.

| Boss | Run | Moves by frame | Result |
|---|---|---|---|
| `inquisitor` | `20261215-134408-42748-fcd2f53e` | raise 1, strike 35, cast 121, haul 157, pull 163, stagger 172 | `FRAMES_DONE 205` |
| `gatewarden` | `20261215-134521-49268-bac2b8f6` | chop 129, sweep 190 | `FRAMES_DONE 226` |
| `wrath:rat_king` | `20261215-134601-5740-f3d8648d` | warn 72, rush 113 | `FRAMES_DONE 165` |

I counted the JPEGs and checked all logged positions against the 1280×720 picture. I also inspected these frames directly.

- Inquisitor, frames 26 and 164. The raised cross clears the top bar and the chain connects him to the Lead Rat. The projected centre stayed within x 725–789, y 321–409.
- Gatewarden, frame 152. His feet, the full halberd and the arc are in view. The projected centre stayed within x 800–893, y 373–389.
- Rat King, frames 2 and 145. The ring of rats is there at the entrance and stays in the picture as it rushes past the Lead Rat. The projected centre stayed within x 587–820, y 385.

The earlier Inquisitor take clipped the staff and the earlier Rat King take opened on incomplete figures. The listed takes supersede them after the camera and preparation fixes. Only these three bosses had rendered spot checks. The other move lists were exercised headlessly.

## Regression checks

Godot 4.6.3 through `pwsh -NoProfile -Command "./tests/run_tests.ps1 ..."` with `-LockWaitSeconds 600`. The first quick check hit the Windows root certificate store error. For the successful runs a temporary `override.cfg` pointed `network/tls/certificate_bundle_override` at Git's `C:/Program Files/Git/mingw64/etc/ssl/certs/ca-bundle.crt`. I removed the override after validation.

For the first row use `-Check run_checks`. The other rows use `-Check endless -TimeoutSeconds 400` with `--endless-check --seed=43` and the additional flags shown.

| Route | Run | Result |
|---|---|---|
| `run_checks` | `20261215-134733-49444-4cd0ab38` | `CHECKS_QUICK checks=138 failures=0 elapsed_ms=406` |
| `Endless` | `20261215-134748-47320-5c71a275` | `ENDLESS_FLOW checks=357 failed=0` |
| `--boss-review` | `20261215-134846-36428-759f7aff` | `BOSS_REVIEW checks=213 failed=0` |
| `--first-night=0 --first-night-check` | `20261215-134910-43184-5cfdd16e` | `FIRST_NIGHT_CHECK checks=61 failed=0` |
| `--rites-check --wrath-check` | `20261215-135018-46068-9083f3f2` | `RITES_FLOW checks=72 failed=0` |
| `--rites-check --beasts-check` | `20261215-135046-38052-a2405a55` | `RITES_FLOW checks=19 failed=0` |
| `--rites-check --beasts-town` | `20261215-135119-42960-7a3f429b` | `RITES_FLOW checks=2 failed=0` |
| `--church-check` | `20261215-135205-49776-76189035` | `ENDLESS_CHURCH checks=6 failed=0` |
| `--rites-check --colony-check` | `20261215-135229-26116-c9e7873f` | `RITES_FLOW checks=13 failed=0` |
