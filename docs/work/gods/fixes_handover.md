# Boss throws for Opus to review

15 December 2026 · `gods-fixes` · uncommitted

## What changed

Paths below are relative to `scripts/modes/endless/` unless given from the root.

1. **Miller.** `elites/stage.gd` reads the midpoint of the two hands in `bowl`, the point where the rope starts, with the figure's actual turn, lean and size. `elites.gd` starts `sack0` there on entry to the hazard and rolls it into the original path at the second circle. An Anointed wearing another figure keeps its own strike and old start. The 1.20 s warning, four circles, 7.5 m lane and 0.50 s roll are unchanged. The existing code hurts across all four circles at release. The later stomps are prints, still timed from his feet.
2. **Doctor.** `doctor.gd` takes the world position of the right glove in `aloft1` before the body turns for `throw`. `bosses/figure.gd` samples the throw on the same tick as release, without rounding the phase down. `bosses/marks.gd` flies from that point to the old target with the same arc above the line between them. The 1.35 s warning still includes 0.837 s in flight, starting at 38%. `bosses/barrage.gd` also takes one origin per bottle from `dose_aloft`. The first wave starts immediately, with no preceding hold. The next three follow at 0.46 s intervals. Each keeps its own target and 1.18 s flight.
3. **Journeyman.** The same Doctor and flight code uses his own `aloft` glove and `cast` drawing. The bottle takes the figure's scale when thrown, after the director has set it. It flies at 1.28 times the token against the master's 1.6, about 1.6 m tall against 2 m. The existing vial in his hand is much smaller.
4. **Enemy fire.** `elites.gd` removes the trail and its clock from both the Torchbearer's hurl and Cerberus's three fires. A repository search found one caller of `fireball`, shared by these two. Only the recipe list and definition remain in `scripts/vfx/vfx_recipes.gd`. Neither it nor `scripts/vfx/vfx.gd` offers an enemy-ink fire trail. The brands, impacts, scorch and burning ground are unchanged.

**Visibility for 1–3.** In the first films the Lead Rat's visibility window still cut the sack away, and the Miller's shoulders covered it even at his own depth. `bosses/foundry.gd` gives just `sack0`, `sack1` and `bottle` separate settings using the existing token materials. `bosses/marks.gd` closes that window for them as for the bosses, and brings them forward in depth by one sack beyond the boss. Their world positions and the other tokens are unaffected. No new drawing, colour or sound.

## Checks

`tests/boss_review.gd` adds six checks in the rendered Round. They compare the sack with the rope grip before the first print, step both Doctors from 0.500 to 0.514 s across release and compare the drawn poses, origins and bottle sizes, and count live flame particles across a flight tick for each fire attack. Ordinary headless runs omit these visuals.

The first two rendered reviews passed those checks but failed the existing Sexton check. A temporary trace showed that the placed meal moved to the drawn body's middle, outside 4 m, and the Sexton chose a closer corpse from an earlier fight. The same test file now stages this case across the square and stands him 4 m from the actual meal. Its assertion and his behaviour are unchanged. The trace is removed.

Godot 4.6.3 through `pwsh -NoProfile -Command "./tests/run_tests.ps1 ..."`, with `-LockWaitSeconds 600 -TimeoutSeconds 300`. The first quick run failed the runner's error scan because Windows refused the certificate store. The passes used the Git CA bundle through a temporary `override.cfg`. Every Endless run used seed 43.

| Route | Result line | Run under `builds/test-runs/` |
|---|---|---|
| `-Check run_checks` | `CHECKS_QUICK checks=138 failures=0 elapsed_ms=446` | `20261215-123942-29968-33d492ea` |
| `--endless-check` | `ENDLESS_FLOW checks=357 failed=0` | `20261215-123735-46844-4b313a21` |
| `--endless-check --town-check` | `TOWN_FLOW checks=28 failed=0` | `20261215-123548-48640-603b945e` |
| `--endless-check --boss-review` | `BOSS_REVIEW checks=151 failed=0` | `20261215-123910-48012-737d8949` |
| Same review with `-Rendered -FixedFps -Resolution 1280x720` | `BOSS_REVIEW checks=157 failed=0` | `20261215-123825-37804-3cac5af8` |

Headless playgrounds used `--endless-probe --god --seed=43 --rats=8 --playground-no-intro --limit=14`. All five printed `PLAYGROUND PASS reason=limit age=14.00 clock=0.00 rats=8 crowd=0 finds=0`. The moves below are the starts recorded in each log.

| Playground | Moves and age in seconds | Run |
|---|---|---|
| `miller` | `bowl` 1.217 | `20261215-124046-41196-6167cede` |
| `torchbearer` | `hurl` 0.917 | `20261215-124150-45048-5fcb6d62` |
| `doctor` | `flask` 3.117, `barrage` 7.900 | `20261215-124251-35632-4915ab79` |
| `doctor:journeyman` | `flask` 3.117 | `20261215-124340-36084-fd2e673d` |
| `houndmaster` | `fire` 0.717 | `20261215-124457-49512-b7f42fa2` |

Removed the temporary certificate override after the last run. `git diff --check` passed.

## What to look at in the films

The hidden-desktop films are under `builds/test-runs/<run>/endless/fNNNNNN.jpg`, at 1280×720 and 30 fps. Seed 43, `--god --playground-no-intro --playground-frame=18`, 80 rats.

| Run | Frames for Opus |
|---|---|
| Miller `20261215-123448-37976-ff2d3035` | 71–87. The sack is visible at the rope on the first `bowl` frame (72) and clears his shoulders. Check its overlap with the crown and the turn onto the lane at the second circle. |
| Doctor `20261215-123614-46448-018cf74f` | 91–118. The flask separates above the glove on the throw. At 220–298 watch the four releases closer in. Three bottles are visible together at 248. |
| Doctor's Journeyman `20261215-123533-44092-16e6a8d9` | Compare 91–94 to the master's same frames. The bottle leaves the lower glove and flies smaller. Judge the step up from the little held vial. |
| Torchbearer `20261215-123716-47360-a8348d72` | 39–57. The black stick crosses the rats without red drops behind it. Check its silhouette over the swarm at 49. |

## Art needed

**An enemy fire trail** if a trace is wanted. A short trail in EnemyInk behind `torch_brand` on `hurl` and each `brand` on Cerberus's `fire`, both flown at 1.6×. For scale, the old tongues were about 0.45 m wide by 0.83 m high after the flame multiplier, at 12 drawings per second. It should show direction without red drops, ending at impact. Both fly without a trail for now.
