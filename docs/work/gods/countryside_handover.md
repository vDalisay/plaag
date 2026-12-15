# Countryside behaviour handover

15 December 2026 · `gods-countryb` from `13616338` · left uncommitted for Opus. Script paths are relative to `scripts/modes/endless/`. This handover is `docs/work/gods/countryside_handover.md`.

## Playground files

- `playground.gd` adds the six names to `MASTER_MOVES`. The three hunters also guard their own forced starts against Journeymen. A forced move waits for range, bypasses the normal rotation and cooldown, then uses the real mark, strike and recovery. The existing generic playground commands, including forced Barrage and Ward, remain available on the Journeymen.
- `docs/testing.md` lists the moves under Playground, with dimensions and the snatch setup.

## 1 and 2. Field-Burner

- `bosses/field_burner.gd` selects `enemy_flame` for line ignition, every moving FirePatch and the periodic creep. Each patch sets its light to the existing enemy trim after it enters the tree. His Ward stacks use `torch_brand` in place of the bait lantern. The fire already had enemy tongues. No changes were needed to the shared fire code or player or plague calls.
- Each line including each half of a pincer and Ward lines takes the flame root on the posed torch (1.45 m from the right fist) and runs enemy flame to the closest point of a burning stretch over the first two sweep drawings. Only the marked line burns. The trace adds no new hazard. Gaps, safety checks, ignition, creep and dwell times are unchanged.
- `bosses/barrage.gd` keeps the two original waves and retires their props at impact. The Field-Burner flies four `torch_brand` tokens per row at 1.6× from that drawing's torch. The supplied `brands` table actually opens on `fling`, then `raise1`, then the accented `fling`. I used the accented drawing (index 2 at 2/12 s) for release and the second mark opening at 0.95 s for the next row. Both rows still land at 1.50 and 2.45 s.

## 3. Mother of Cats

- `bosses/mother_of_cats.gd` uses the directions of the three leapers in `spring.burst` at 2.4 m, resolving blocked ground as before. Her held facing is computed from heading and the figure's turn limits even headlessly. Extra Ward cats come out between those directions. I kept the requested radius fixed as she grows and on the Journeyman.
- `bosses/feral_cat.gd` starts the cat facing outward in the existing leap drawing. It hunts immediately, without a new state, attack or delay. No changes to pounces, carrying or how the swarm bites cats.

## 4. Rat-Knotter

- `bosses/barrage.gd` passes the landing wave's direction, reach and half angle to the Knotter. `bosses/rat_knotter.gd` reads the front wave while winding and the landed wave while sweeping. The second mark turns him at 1.20 s, before the first strike at 1.35 s. Both sweeps use 92% of 9.8 m, with the opposite one landing at 2.55 s.
- The cord follows the current drawing's `knot_hand` after Hunt poses it. The rats use 1.25× Prey size (previously 0.78×), the cord 1.6× its old thickness. Reach, angle, catches and release on defeat stay with the original logic. With no catches there are still no rats on the cord.

## 5. New master turns

The three boss scripts above own their attacks. Barrages still get their scheduled turns first. Close moves take priority on ordinary turns and measure cooldown from the start. I counted every third remaining line or skirt turn for Sheaf or Tom, keeping line and pincer alternating and the original pour counter separate. Flail replaces every third swing opportunity. I read “within 0.6 of his reach” as 60% of the current reach.

| Move | Locked mark in metres | Warning in seconds | Base wound | Open rest in seconds |
|---|---|---:|---:|---:|
| Pitch the Sheaf | Four circles of radius 1.5, first at Lead distance clamped to 7–9, then 2.4 apart downwind | 1.6, 1.8, 2.0, 2.2 | 1.0 each | 1.3 from first contact |
| Burning Round | Ring 1.8–4.4, chosen within 4.2 every 6 s at most | 1.5 | 1.0 | 1.3 |
| Claw | Reach 4.5, half angle 0.9 radians, safe inside 0.6, chosen within 4.5 every 5 s at most | 1.35 | 1.0 | 1.2 |
| Fling the Tom | Radius 1.9 at the locked spot | 1.5 | 1.0 | 1.3 |
| Flail | Radius 2.4 at 85% of current reach | 1.35 + 0.02 per rat | 1.25 | 1.3 |
| Whirl | Ring from 1.4 to current reach, every 6 s at most | 1.5 | 1.25 | 1.4 |

- Field-Burner and Mother reuse `pits_hunt.gd` for mark and throw lifetime, including interruption. Sheaf leaves the tines at 50%, Tom leaves the midpoint of her hands at 55%. He returns in one second including the leap back up. He never counts against the six cats. The Flail whirls overhead then strikes its circle and is hauled out. The Whirl stays low and makes a full turn at contact.
- The rings use `harbour_mark.gd`. The Claw uses its Light patch with a hollow cone because an ordinary arc includes the attacker's feet. A missing print retries the turn. All six kill followers within their marks. Fire on the new marks is an impact only, with no second FirePatch wound.
- All three use distance-scaled `Impact.land` and `Impact.jolt` on misses too. The old swing already gets both from `Impact.sweep`. Barrages now get the separate jolt. No added freeze or sound. I left out the optional recovery flinch to preserve the strike and returns, following the animation guidance.
- `tests/boss_review.gd` extends `country_blows()` and checks ordinary choices with real hunters and Colony rats on the Square. It checks the warnings and shapes, the instant before contact, wounds, spared and killed followers, each later Sheaf burst, recovery and the earlier tells. With `--steady` it also exercises the throws and Barrage contacts.

## Checks

Old warning floors in seconds are Line and Pincer 1.10, Ward 0.90, Brands 1.50 (+0.95), Pour 1.05, Ward 1.00, Rakes 1.25 (+0.95), Snatch 0.95, Swing 1.15 + 0.02 per rat, Ward sweeps 1.30 and 1.12, Great swings 1.35 (+1.20). The original swing still delegates to Impact, where reach + 1.2 is the throw ring and the Lead Rat wound requires the core. I preserved that code despite the wider wound range described in the notes.

Godot 4.6.3 headless, one isolated job at a time through `pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -TimeoutSeconds 340 ..."`. Logs are in `builds/test-runs/<run>/<check>/godot.log`. Use `-Check endless` and `-Arguments` with `--seed=43` except for `-Check run_checks`. Durations include slot waits. The initial quick job printed 138 successes but exited 1 on Windows root certificates. Subsequent jobs used the temporary Git CA bundle override, removed after each job.

| Route | Result | Exit | Seconds | Run |
|---|---|---:|---:|---|
| `run_checks` | 138 passed | 0 | 308.73 | `20261215-145226-48292-04e71395` |
| `--endless-check --area=countryside --field-hunt-check` | 31 passed, 1 failed | 1 | 441.08 | `20261215-150737-16980-a6534222` |
| `--endless-check --area=countryside --areas-check` | 54 passed | 0 | 27.22 | `20261215-152917-42980-0396e5e9` |
| `--endless-check` | 357 passed | 0 | 94.16 | `20261215-152945-49480-1b6110d6` |
| `--endless-check --town-check` | 28 passed | 0 | 28.31 | `20261215-153120-2016-a0152f54` |
| `--endless-check --first-night=0 --first-night-check` | 61 passed | 0 | 32.02 | `20261215-153149-2744-7197a801` |
| `--endless-check --boss-review` | 273 passed | 0 | 28.27 | `20261215-153222-33872-59909a1e` |
| `--endless-check --boss-review --steady` | 285 passed | 0 | 67.72 | `20261215-153251-45484-682f76e4` |

The field hunt's only failure was `Mother of Cats: the swarm can kill her feral cats (killed=0->0)`. The owner traced it to the fixture after the Swipe became directional. Another lane is correcting the fixture. The Swipe, field-hunt check and performance files are untouched here.

The disk guard paused launches when shared free space dropped below 10 GB during the field job. Runs resumed once space recovered. The final gameplay edit was at 15:55 local time. The logs for the two tables span 15:57–16:34 local time on 15 December, including the final Field-Burner rehearsal. The run IDs use UTC start times.

Playground arguments were `--endless-probe --area=countryside --god --steady --playground-no-intro --rats=20 --limit=55 --seed=43` plus the two columns below. Each log records every move in order, exit 0 and `PLAYGROUND PASS reason=limit age=55.02 clock=0.00 rats=20 crowd=0 finds=0`.

| `--playground` | `--playground-moves` | Seconds | Run |
|---|---|---:|---|
| `field_burner` | `walk=2,line,pincer,sheaf,round,barrage,ward=6,ward,exhausted,bite,death` | 58.54 | `20261215-153400-29796-9625808e` |
| `mother_of_cats` | `walk=2,pour,pour,claw,tom,barrage,ward=4,ward,exhausted,bite,death` | 128.22 | `20261215-145736-45236-ac17001a` |
| `rat_knotter` | `walk=2,snatch,swing,snatch,flail,whirl,barrage,ward=6,ward,exhausted,bite,death` | 134.02 | `20261215-145946-28076-67be8f09` |
| `field_burner:journeyman` | `walk=2,line,pincer,barrage,ward=6,ward,exhausted,bite,death` | 68.77 | `20261215-150201-17604-3aae6824` |
| `mother_of_cats:journeyman` | `walk=2,pour,pour,barrage,ward=4,ward,exhausted,bite,death` | 82.10 | `20261215-150311-36412-af2b30bd` |
| `rat_knotter:journeyman` | `walk=2,snatch,swing,snatch,barrage,ward=6,ward,exhausted,bite,death` | 180.97 | `20261215-150435-39372-91979af0` |

## Checks for Opus and risks

1. Repeat the two boss reviews and the playground sequences after cutting. Update the fallback expectations in `country_blows()` with the final drawings. Keep the release data on the pitch and fling poses (`left` and `fork`, or `right` and `left`). Check the tom's return against the shoulder on the bow. Rerun the field hunt after the directional Swipe fixture fix lands.
2. Film on the stubble at fixed 30 FPS with `--playground-frame=20`. Check the first and second throws from four headings, both pincer strokes, the runnable gap, Ward releases, and the turn between the two great swings. Try a full knot and an empty one, the Mother after feeding, and a crowded swarm. Check the cat at the hem against the drawing, especially when her size or facing changes.
3. Compare the brands, patches and Sheaf to player and plague fire with two enemy pigments. Check near misses, distant misses, a hit without god mode, reduced motion and a Ward cutting a throw short. Headless checks cannot settle alignment, legibility, colour or camera feel.

## Art needed

No drawing files changed. These are the remaining fallbacks beside the Lead Rat. Keep the current sizes, about 4.8 m for the Field-Burner, 5 m for the Mother before feeding and 4.65 m for the Knotter including his 1.12× scale. Journeymen still wear their masters' drawings at 0.8×.

| Current drawing | Keys for Opus | What should read |
|---|---|---|
| Line wind-up and cough, `torch_brand` | `sheaf0`, `sheaf1`, `sheaf2`, `pitch`, `pitch_past`, `pitch_back`, token `sheaf` | Fork lifts the burning bundle, 1.6× then 2×, leaving at 0.80 s for the first 1.5 m radius circle. Suggest about 1 m at life size. |
| Line wind-up and cough | `round0`, `round1`, `round_hit`, `round_past`, `round_back`, `beat0`, `beat1` | Low torch covers the 1.8–4.4 m band, then he beats out his sleeve. |
| Pour and rest, Prey cat leap and run | `tom0`, `tom1`, `fling_tom`, `tom_past`, `tom_back`, versions of `bow0/1` with `cat = -1`, token `tom` flying and running | About 1.3 m at life size, 1.6× on release at 0.825 s. Keep the shoulder empty until the return at 1 s into recovery. The current poses still carry him. |
| Whirl, wind, grab and pull | `flail_hit`, `flail_past` | Knot driven into the 2.4 m circle, then hauled out. |
| Swing and haul | `spin0`, `spin1`, `spin_hit0`, `spin_hit1`, `dizzy0`, `dizzy1` | Full turn at the knees out to the 3.6–8.08 m reach, then stagger. Keep `knot_hand` on every drawing. |

Claw already uses the cocked and raking hand with its trail. For new tokens add both `POSES` and `ASKED`. If Tom needs distinct running keys, wire the token changes for his return too.
