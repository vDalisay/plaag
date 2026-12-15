# Cerberus, the Piper and the Rooted Young

16 December 2026 · lane C on `gods-fb3c` from `1bfd1457`. Left uncommitted for Opus. No native changes, imports, meshes or new art.

## What changed

Paths without a directory below are in `scripts/modes/endless/`.

| File | Change |
|---|---|
| `elites.gd` | This checkout keeps the Houndmaster fight here. Lock three mouth positions from the held spit pose, print a charge strip and the existing 1.48 m circle per head, then launch after the full 1.10 s. Each goes straight to its own landing at 14 m/s. Sweep the ground projection with a 0.5 m radius each tick. A ball can wound the Lead Rat once across flight and burst. Followers die in the sweep or the burst. Each landing calls the existing enemy rupture, flame, scorch, distance shake and jolt. The Torchbearer keeps his own throw. |
| `elites/play.gd` | Time the existing breathe and spit poses to the release. Hold spit at the start of flight. |
| `scripts/vfx/vfx_recipes.gd` | Let the existing enemy flame move at the ball's velocity for a specified lifetime. The stationary recipe left a long trail on safe ground. Other callers keep their original motion. |
| `bosses/piper.gd` | Freeze one full sine wave on aim, amplitude half-width + 1 m. Offset both sides along the normal and join the ends straight. The same 64-segment outline governs Adult capture and the warning. Keep the two-Adult limit per beat and all dancer scaling. The leap uses one square strip and the reel uses four strips around a safe centre. |
| `scripts/ui/world_overlay.gd` | Only `_draw_music` changed. Project that same outline into the existing warning. |
| `scripts/game/impact.gd` | Allow a lethal blow to use the supplied mark for both Lead Rat and followers. Omit the circular crater for these marks. Preserve the surrounding shove, camera weight and wound-only freeze. |
| `street_arms.gd` | Replace only the Perk procession with stationary Young. Score living Crowd positions within 8 m by neighbours in lash reach, remove covered positions before choosing again, then fill spare places around the first cluster on open ground. In a street without Crowd, use other living street targets such as Prey or a lone boss. With no targets, retry on the next beat. Keep Amount, Reach, Might, stacks and the existing Manifest exclusions. |
| `data/endless/perks/march.tres`, `data/endless/perks/upgrade_march.tres`, `docs/work/gods/card_text.md` | Update the two cards and their text table. Keep the glossary's Dark Young title, the upgrade title and both IDs. |
| `picker_emblems.gd` | Correct the short picker summary for march. Only the text changed. |
| `art_film.gd` | Point the existing march rehearsal at a new root instead of the former spot on the trail. |
| `tests/boss_review.gd` | Exercise launch, flight, once-only wound and burst, capture on and off the S, square corners and safe ground, and planting in a real market with the Perk granted. |
| `docs/testing.md` | Clarify the existing Playground names, timing and shapes. |
| `docs/work/gods/fb3c_handover.md` | Record decisions, evidence and remaining work. |

Allow 0.24 s on the street weapon clock for the initial population after entering an Area. The Young stay for 4 s, then replant on the next ordinary strike. The existing beat is `max(0.09, 0.24 × haste())` seconds. At base speed a Young lashes on planting and on each subsequent beat for a nominal 24 / 0.24 = 100 Infection/s per target before scaling, with the same frame quantisation and shared hit budget as before. Movement out of reach now matters. No change to the herd, Clock, carts or graves.

## Cost and risks

- Cerberus uses three short-lived lane marks plus the existing circles. Up to three native strip sweeps and three native paired-cap tests per physics tick during flight, plus each landing once. Flame motion uses the existing particle pool at 12 samples/s per head. The borrowed fire of an Anointed without jaws keeps three starts around its body.
- The Piper caches the outline, projection buffer and ribbon per note. The overlay projects 130 edge points. During the capture window he takes a packed Adult position snapshot per music beat, culls by distance, tests the polygon and uses the existing exact-position lure query. The square hits use one follower pass per impact. The reel's inner half-side was unspecified. I used the leap's 2.2 m, leaving a 2 m band inside 4.2 m. Followers in the centre survive but the existing outer shove can still move them.
- Young reuse the 12 Hz figure batch. Neighbour scoring is quadratic in the local candidates per root only at planting. Street sweeps still share the 26-hit frame budget with other weapons. Tight walls can limit the spare placements. No separate performance benchmark was run.

## Art needed

| Poses or marks for Opus | Size and read |
|---|---|
| Cerberus `spit`, fireball in flight, burst | One roughly 1 m ball per jaw above the three 1 m lanes. Black flame, thin enemy edge and bone heart. Read the moving front beside the Lead Rat, then a violent 2.96 m diameter burst centred on each circle. Check the socket offsets again if the jaws move. |
| Cerberus `snarl0`, `snarl1`, swell, snap | Enlarge all three heads just before the 0.72 s bite closes. Aim for roughly 1.5–2 m heads beside the rat, directed into the three 1.93 m radius marks centred 2.1 m from the body. The player should see the last instant to leave. |
| Piper `note`, staff, square note-heads | Five lines along the locked S, square ends and roughly 0.4 m square heads. Base length 13 m, full width 2 m, amplitude 2 m. At 18 dancers these become 17.32, 3.98 and 2.99 m. Show which Adults are in reach beside the Piper. First capture no earlier than 0.99 s. |
| Piper `leap`, `leap_rest`, `reel`, `reel_spin` | A solid 4.4 m square landing after 1.50 s. A square frame of staves 8.4 m outside and 4.4 m inside after 1.40 s. Keep the middle plainly safe under his feet. Replace the curved sweep baked into the existing `reel_spin` body, visible on contact. |
| Rooted Young burst, rooted hold, lash, sink | A man-high body around 1.9 m beside townsfolk, fixed feet, ropes reaching 2.4 m in every direction. Read the first and last 0.2 s against the cobbles and repeated lashes through a crowded street. Keep the moving Young's poses for the other uses. |

## Rendered takes

All paths below start at `builds/test-runs/`. Each run has `summary.txt` and `endless/godot.log`. Frame numbers refer to `endless/f000000.jpg` and following files. The runner used Godot 4.6.3, the hidden desktop, `-Rendered -FixedFps -Resolution 1280x720`, seed 43 and `--endless-probe --god`. Both Playground takes had zero followers, `--playground-no-intro` and `--limit=24`. The films stop at the specified frame count. Headless checks below exercise actual damage.

| Run | Setup and observations | Exit / elapsed including lock |
|---|---|---|
| `20261215-232340-50300-570668b1` | `--playground-frame --playground=houndmaster --playground-moves=fire,jaws,bite --frames=309`. Warning starts 21, lanes and circles 51, hazard starts 54, moving black flames 59 and 64, three ruptures 76, jaws 195–216, flinch 297–299. The warning can obscure some of the flame. | 0 / 252.53 s |
| `20261215-232205-55640-8b32474d` | `--playground-frame=24 --playground=piper --playground-moves=note,leap,reel --frames=428`. Full S 121, square landing warning 249, continuous four-sided frame 395, old body sweep 402. An earlier take exposed gaps on the vertical sides. Turning those strips lengthwise fixed the clipping. | 0 / 93.91 s |
| `20261215-234638-53140-1ace7f59` | Town Round, `--town-probe --grant=march,upgrade_march --town-rats=16 --town-send=market:20@0 --limit=12 --frames=205`. Three Young in the first market at 18. The Lead Rat passes them at 60 and leaves them on the left at 90. Three fresh roots among the people to the right of the stalls at 150. | 0 / 82.01 s |
| `20261215-234802-56032-abeb6bcb` | Base Perk in Town, `--grant=march --art-film=march,13,16 --art-tag=fb3c --limit=16 --frames=450`. Finished on its own at 184 frames. In `builds/shots/fb3c_01_march_13_film.jpg` one Young rises beside the stall and stays there as the Lead Rat runs out of the crop. See `builds/shots/fb3c_01_march_13_page.jpg` for their separation. | 0 / 217.30 s |

## Headless checks

Each invocation used `pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -TimeoutSeconds 320 -Check endless -Arguments @('--endless-check','--seed=43')"` with the extra arguments below. Playground uses `--endless-probe --god` in place of `--endless-check`. The quick suite uses `-Check run_checks` alone with the same timeouts. Durations include the shared lock. Logs sit beside the rendered runs under `builds/test-runs/<run>/<check>/godot.log`. There is no separate `--perk-check` in this checkout. Boss review exercises both Perk grants.

| Run | Arguments | Passed | Exit / elapsed |
|---|---|---|---|
| `20261215-233559-37972-75446724` | `--boss-review` | 533 | 0 / 222.02 s |
| `20261215-233942-55396-f3ead243` | `--first-night=0 --first-night-check` | 61 | 0 / 73.32 s |
| `20261215-234057-56332-2aa2ea7b` | `--church-check` | 6 | 0 / 124.38 s |
| `20261215-234303-48656-4b960ae4` | `--area=pits --pits-hunt-check` | 30 | 0 / 15.83 s |
| `20261215-234320-55312-09cbf4d0` | `--rites-check --wrath-check` | 72 | 0 / 33.33 s |
| `20261215-234355-56396-1a334f4f` | `--playground=houndmaster:miller --playground-moves=jaws,strike,fire,bite,death --limit=40` | All moves | 0 / 109.03 s |
| `20261215-234546-37152-6a75ea14` | `--playground=knight:butcher --playground-moves=strike,chop,thrust,strike,bite,death --limit=45` | All moves | 0 / 50.70 s |
| `20261215-235143-49208-b081e1a5` | `--endless-check --seed=43` | 357 | 0 / 288.10 s |
| `20261215-235633-50740-889c4ae7` | `-Check run_checks` | 138 | 0 / 14.78 s |

### Earlier runs

- The first quick launch logged a Windows certificate error. Subsequent runs used the temporary Git CA bundle override from the brief, removed after each invocation.
- The first Piper launch exposed a missing argument on `_blow`. The corrected signature, strip layout and flame motion are in the reviewed takes above.
- Boss review `20261215-231924-49696-4cf0a9eb` exceeded the 20 ms Church drawing limit on `shrine_strain` at 23.25 ms. The rerun reported `CHURCH CUTS PASS over=0`. The drawing and limit are unchanged.
- Endless `20261215-232903-55992-e097806f` counted 44 rats in Harbour after carrying 43 from Town. The first strike could already lash the new population during entry. After allowing a beat before the first planting, the same seed passed the original equality check. The carry-over code and check are unchanged.
