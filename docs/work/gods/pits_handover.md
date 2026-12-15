# Plague Pits behaviour handover

15 December 2026 · `gods-pitsb` from `2cddd621` · left uncommitted for Opus. Script paths below are relative to `scripts/modes/endless/` unless stated otherwise.

## Playground files

- `playground.gd` adds six names to `MASTER_MOVES`. Each boss's `playground_move` uses its ordinary attack start, refuses the new moves for Journeymen and uses the existing walk retry to reach the requested distance. As in the Harbour, forcing a move bypasses the rotation and cooldown. A scripted hurl stays a hurl even if it is the last command.
- `docs/testing.md` lists the new moves, dimensions and how to see the order. The order follows a real trench. Use `dig,walk=3` on either Captain.

## Shared behaviour

- **New file to stage** `bosses/pits_hunt.gd` extends Hunt for just these three. It owns the extra circle marks and flying tokens until impact or interruption, reads releases after Hunt poses the figure, resolves a mark against the Lead Rat and followers, and pairs distance-scaled `Impact.land` and `Impact.jolt`. There is no new hitstop, throw, stun or sound. The existing hit path handles the freeze.
- `bosses/figure.gd` exposes the current pose key before any quarter suffix. The Fumigator's Ward runs from its own start so the throw is independent of the street's drawing clock. I left the optional recovery flinches out to keep the attack returns visible.
- `bosses/marks.gd` sizes a throw relative to its token's `ASKED` size and uses the fallback until both `POSES` and `ASKED` include the new key. No drawing files changed.

Each new attack locks its mark, kills followers inside and deals 1.0 base damage there under the ordinary wound rules. The rest opens for Bites. Journeymen keep the original attacks.

| Move | Mark in metres | Warning in seconds | Open rest in seconds |
|---|---|---:|---:|
| Jet | 9 × 1.6 full width, starts 1 ahead | 1.65 | 1.4 |
| Censer | 2.2–4.6 ring | 1.65 | 1.3 |
| Tamp It Down | radius 2.8 centred 2.6 ahead | 1.35 | 1.3 |
| Spadeful | three circles of radius 1.8 at 7 | 1.4 | 1.3 |
| Thighbone | radius 2.6 centred 3 ahead | 1.4 | 1.3 |
| Bowl the Skull | radius 1.6 at 3.5, 6.5 and 9.5 | 1.4, 1.65, 1.9 | 1.2 from first contact |

## 1. Fumigator

`bosses/fumigator.gd` flies one or both pots at 1.8× from the right glove at 0.69 s to the existing spots at 1.15 s. Ward pots leave together at 0.6 s and land at 0.95 s. Landing still owns placement, smoke and Ward targets. The cloud burst and pot landings jolt on misses too.

Within 4.5 m the Censer has priority, six seconds between starts. Otherwise the Jet replaces the single pot in the three-turn rotation at 5–10 m. The existing Harbour mark supplies the exact Light strip or open ring and the matching hit test. The Jet prints herbs and leaves no smoke. A Censer without a drawable ring retries after half a second, preserving the safe centre.

## 2. Gravedigger Captain

`bosses/gravedigger_captain.gd` gives Tamp priority within 4 m with six seconds between starts. Otherwise every third ordinary turn throws the Spadeful. I chose 7 m and 0.54 radians to either side, leaving the circles just separate. All three clods leave the blade together at 0.63 s at 2×. One camera impact is measured from the nearest landing.

When a cave-in warning opens during a walk, the Captain faces that trench and follows its clock until collapse, then walks again. A busy Captain finishes his action. Dig, blocking, bank tests, damage and stun are unchanged. `bosses/barrage.gd` multiplies the existing splinter rise scale by 1.6 and adds the separate jolt to both Pits Barrages. Their wave timings and hits are unchanged.

## 3. Bone-Burner and enemy fire

- `bosses/bone_burner.gd` takes the Thighbone on every third ordinary draw within 6 m. The spec leaves Skull frequency open. I used the second draw in three when the Lead Rat is within the line's 1.9–11.1 m reach. Barrages retain priority. Every third actual hurl is still a pair. The skull leaves the hand at 0.77 s and bounces as one 2× token. I opened the kneeling recovery at the first contact while the other two marks count down. The small fires are visual only, avoiding an extra unmarked 2.0 wound.
- Ordinary and Ward bones leave the hand at 1.8×. `bosses/barrage.gd` also uses oversized bones in place of the red deck-fire tokens. The pyres use the Torchbearer's black-fire brand in place of the red bait lantern. The existing FirePatch ground tongues already use enemy trim and black. The Bone-Burner's RingPatch selects the enemy flame and resets the light to enemy ink on both creation and reuse.
- `scripts/components/weapon_component.gd` lets the patch choose the flame effect, defaulting to the original. `scripts/vfx/vfx_recipes.gd` routes `enemy_flame` through the same flame recipe with `EnemyInk.solid()` at the supplied height. Ordinary `flame` stays amber at ground level. No extra recipe, pool or colour. `effects.gd` and `vfx.gd` needed no edits. Player and plague fire retain their original calls.

## Checks

`tests/boss_review.gd` exercises the six ordinary choices on a real Square. It checks the warning, geometry, release or strike drawing, state just before contact, one wound, caught and spared followers, the last two bounces and exposed recovery. With `--steady` the real figures also check two normal pots and four Ward pots leaving the glove. The drawing assertions expect each new strike key once present in the pose table.

The old warning floors hold. Pot 1.15 s, cloud 1.65 s, Ward pots 0.95 s. Dig 1.05 s and Ward dig 0.8925 s. Cave-in 1.35 s and Ward II 1.1475 s, the original 0.85 multiplier. Spade line 1.2 s each, spaced 0.24 s. Draw 0.78 s or 0.85 s on entrance, hurl and Ward flight 1.25 s. Bones from above 1.35 s, then 1.5 s starting 1 s in. New minimum warnings of 1.65, 1.35 and 1.4 s clear the respective 1.0-damage floors of 1.15, 1.2 and 1.35 s.

### Final headless runs

Godot 4.6.3, one isolated job at a time through `pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -TimeoutSeconds 320 ..."`. Each row exited 0. Logs are under `builds/test-runs/<run>/<check>/godot.log`. Use `-Check endless` and `-Arguments` with `--seed=43` for every row except `-Check run_checks`. Durations include lock waits.

| Route | Result | Seconds | Run |
|---|---|---:|---|
| `run_checks` | `CHECKS_QUICK checks=138 failures=0` | 1.24 | `20261215-132428-44312-702374b8` |
| `--endless-check` | `ENDLESS_FLOW checks=357 failed=0` | 31.36 | `20261215-132443-31932-359a5d8c` |
| `--endless-check --town-check` | `TOWN_FLOW checks=28 failed=0` | 13.04 | `20261215-132516-49452-ab26bf59` |
| `--endless-check --first-night=0 --first-night-check` | `FIRST_NIGHT_CHECK checks=61 failed=0` | 17.86 | `20261215-132530-40248-23a4fe8d` |
| `--endless-check --boss-review` | `BOSS_REVIEW checks=213 failed=0` | 13.03 | `20261215-132254-50768-e194a004` |
| `--endless-check --boss-review --steady` | `BOSS_REVIEW checks=218 failed=0` | 13.50 | `20261215-132240-49628-09db4223` |
| `--endless-check --area=pits --pits-hunt-check` | `ENDLESS_PITS_HUNT checks=30 failed=0` | 12.37 | `20261215-132430-47184-691608ca` |

Playground arguments were `--endless-probe --area=pits --god --steady --playground-no-intro --rats=20 --limit=55 --seed=43` plus the two columns below. The figure path runs headlessly with `--steady`. All six logs show each move in order and end with `PLAYGROUND PASS reason=limit age=55.02 clock=0.00 rats=20 crowd=0 finds=0`.

| `--playground` | `--playground-moves` | Seconds | Run |
|---|---|---:|---|
| `fumigator` | `walk=2,pot,pots,fumigate,jet,censer,ward=3,ward,exhausted,bite,death` | 12.57 | `20261215-132308-27140-6f715801` |
| `gravedigger_captain` | `walk=2,dig,walk=3,spadeful,tamp,barrage,ward=3,ward,exhausted,bite,death` | 12.57 | `20261215-132322-48468-e080a7d6` |
| `bone_burner` | `walk=2,hurl,hurl,hurl,skull,club,barrage,ward=4,ward,exhausted,bite,death` | 12.46 | `20261215-132335-51172-3aa4eabd` |
| `fumigator:journeyman` | `walk=2,pot,pots,fumigate,ward=3,ward,exhausted,bite,death` | 12.56 | `20261215-132348-45616-0e3fda2c` |
| `gravedigger_captain:journeyman` | `walk=2,dig,walk=3,barrage,ward=3,ward,exhausted,bite,death` | 12.28 | `20261215-132402-2124-b0c77147` |
| `bone_burner:journeyman` | `walk=2,hurl,hurl,hurl,barrage,ward=4,ward,exhausted,bite,death` | 12.47 | `20261215-132415-48296-f6e73f55` |

Three preliminary failures were resolved. The first quick job failed reading the Windows certificate store. Subsequent jobs used the Git CA bundle in a temporary worktree `override.cfg` removed after each job. Boss review caught a one-tick discrepancy at the end of the Captain's order, then a member name collision with Exterminator. The order now follows the marked trench's clock and both reviews pass.

## Checks for Opus and risks

1. Include the new `pits_hunt.gd` when staging. No import ran here. Repeat both boss reviews and the playground sequences above after the cuts. Keep the throwing poses' `right` or `grip`, `axis` and `blade` data for release. If a new pose uses a different anchor, adjust its release read.
2. Film on the Pits ground at fixed 30 FPS with `--playground-frame=20`. Compare at 12 drawings per second from all four headings. Check glove and blade alignment, overshoot, returns, the order at collapse, and each Ward release. The current Spadeful borrows the dig, so the blade is still low at release. Check that the oversize props clear the crowd at street zoom.
3. Check enemy fire against the player's Sword and plague fire with two enemy pigments. Include the pyres, falling Barrage, relit rings and the skull bounces. Try a crowded Colony, a near miss, a distant miss, a hit without god mode, reduced motion and a Ward cutting a throw short. Headless checks cannot settle print, contact by eye or camera feel.

## Art needed

Keep the present figures beside the Lead Rat, roughly 5 m for the Fumigator, 4.8 m for the Captain and 4.65 m for the Bone-Burner at his 1.12× scale. Each strike needs its overshoot and returns. The Pits animation notes give the full pass sheet.

| Current fallback | Keys for Opus | Read beside the marks |
|---|---|---|
| Prime and burst | `jet0–3`, `jet_hit`, `jet_past`, `jet_back`, `jet_rest0/1` | Hose levelled down the 9 m lane, tank slack afterwards |
| Pot swing and bow | `censer0`, `censer1/1b`, `censer2/2b`, `censer_hit`, `censer_past`, `censer_back`, `censer_rest0/1` | Chain paid out over the 2.2–4.6 m band, reeled in. No separate world chain is used. |
| Dig and lever | `tamp0–2`, `tamp_hit`, `tamp_past`, `tamp_back`, `tamp_rest0/1` | Flat blade grows to 2.4×, hits 2.6 m ahead |
| Dig, splinter | `load0–2`, `heave_hit`, `heave_past`, `heave_back`, token `clod` | Heap leaves blade at 45%, three clods at 2× to 7 m. Suggest 0.8 m wide at life size. |
| Dig | Existing `order0/1` and new `order_hit` | Point at the marked trench as the banks collapse |
| Draw and hurl | `club0–2`, `club_hit`, `club_past`, `club_back`, `club_rest0/1` | Burning femur grows to 2.4×, breaks 3 m ahead |
| Ward throw, torch brand | `skull0–2`, `bowl`, `bowl_past`, `bowl_back`, token `skull` | Low release at 55%, skull at 2× over two 3 m hops after the first 3.5 m throw. Suggest 0.65 m across at life size. |
| Splinter for hurls, torch brand for Barrage | Token `bone` | The existing roughly 1 m thighbone flying at 1.8×, black fire, enemy ink and bone heart |
