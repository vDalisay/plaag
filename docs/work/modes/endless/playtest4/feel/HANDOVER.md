# FEEL handover

## Opening and rewards (11, 12, 17)

An unbought Endless run starts with the Lead Rat alone at 4 health. Each Starting Adults rank adds one follower. A peck, pounce, kick, stomp or armed jab costs 1.5 health before Perks or later Vigilance. At the starting health, three unhealed mistakes kill. Blight growth and health Perks can raise the pool later. The first broods have fewer birds, guarded hens have a rooster, cats come in pairs and dogs in threes. Two or three ratters carry the existing hunter pole and hunt the Lead Rat. The ordinary Band director and its first feast run one minute later. A Lead Rat that eats Prey can earn its first Pup even if it misses the rival rats.

Blight costs 1.5 times the previous threshold at every level. Earned levels accumulate until the first hand at 45 seconds, then until the next hand 36 seconds later. Up to three banked Perks can be taken together. Queued site choices and Blight share a 20-second minimum interval. An Elite or Exterminator drops its worn Trophy. Walking into it grants that Perk through the normal Evolution and Awakening transaction and shows its title. A capped Trophy pays three Bones. The existing Church reward grants an eligible rare Perk directly.

## Bot sample

Six fresh saves used the danger-reading bot on the actual Endless scene at a fixed 30 FPS, seeds 43–48, with a five-minute limit. One Lead Rat died before 3:00. All six acquired a first follower between 45.3 and 50.1 seconds, median 48.7. The five survivors opened 6 or 7 Blight hands, median 7. Counting Landmarks and Rat Altar visits, they opened 8 to 10 choices, median 9. The shortest measured interval was 20.0 seconds. A Blight hand could give one, two or three picks. Death Toll counts people and excludes Prey. For seed 43 the table gives the final toll.

| Seed | First follower | Lead Rat outcome | Death Toll by 3:00 | Blight hands | All choices |
|---|---:|---|---:|---:|---:|
| 43 | 0:49.2 | Rooster, 1:26.9 | 21 | 2 | 2 |
| 44 | 0:49.6 | Alive at 5:00 | 82 | 7 | 9 |
| 45 | 0:45.6 | Alive at 5:00 | 72 | 6 | 9 |
| 46 | 0:50.1 | Alive at 5:00 | 66 | 7 | 8 |
| 47 | 0:45.3 | Alive at 5:00 | 108 | 7 | 10 |
| 48 | 0:48.2 | Alive at 5:00 | 135 | 6 | 9 |

A separate rendered bot on seed 44 killed five people, ate five Prey including two cats, and died to a kick at 0:28.3. The frames at 4, 10 and 20 seconds show the Lead Rat alone and the animal warnings along its path. This 60 FPS run is independent of the fixed-step sample. [Opening filmstrip](opening.jpg)

The first five-seed pass exposed followers arriving with the opening hand at 22 seconds. The table uses the revised opening. These are bot outcomes with a small seed sample.

## Real-game checks

Godot 4.6.3 passed all 41 checks in the Endless flow, including the first purchased Adult, the multi-pick hand and an Exterminator Trophy that grants its Perk on pickup. In the rendered scene three successive unhealed blows yielded 2.5/4, 1/4 and 0/4. The third killed the Lead Rat. The filmed cat hit emitted 2.5/4 through HudMarks. An ordinary priority-two stop left Endless at 1.0 speed. The three eligible reasons each produced 0.15 in the same scene. An ordinary request produced 0.15 in the playable Candle and Prospect scenes.

The camera measured exactly 13, 34, 55 and 70 metres for the four requested sizes. Removing all 999 followers at once left the camera at 69.94 metres 0.2 seconds later. Each image in the view sheet comes from the same real street. [Four camera heights](views.jpg)

A cat at the right of the Lead Rat supplied the origin for the wound film. The first frame shows a white body and the right edge cut, the next shows red, and the settled frame clears both. The 3440 x 1440 run with Reduced motion, Reduced effects and damage numbers off held the red body and left the page clear. [Wound sequence and reduced settings](wounds.jpg)

A fatal Bite left the ordinary resident's gauge, the pooled cat's gauge and the Executioner's gauge on screen for the impact. At the 0.35-second check, all three had cleared. [Final hit in the street](last_hits.jpg)

The HUD sheet shows the Executioner's portrait and gauge before a Bite, on impact and after settling. The Chain below it rises from four to five, then returns to its normal size. [HUD crops](hud.jpg)

## Late street

The stress walk uses seed 43 at minute 20, a 1920 x 1080 Forward+ viewport, VSync off and no frame cap. After the starting chunks have loaded, the driver walks two ten-second squares. Every half-second it restores the native Colony to 999 followers and recruits to at least 384 Crowd actors. Existing residents, street weapons, bites, deaths, streaming and the HUD stay active. The driver holds choice pages, scheduled hunts, Church arrivals and new Rite spawns during the timed route. The camera follows losses normally near 70 metres. The workstation has a Ryzen 5 5600 and RTX 3070.

With naturally arriving Bands, the driver gives the Crowd 24 seconds to assemble, leaves Rites running and adds no people of its own. Both routes keep a full Colony. The packed route follows the previous round's walking benchmark at the new camera height. [Packed street near 70 metres](late_street.jpg)

| Minute-20 walk | Mean FPS | Frame p95 | Mean Crowd in view | Crowd at finish |
|---|---:|---:|---:|---:|
| Packed, previous session | 67.11 | 23.01 ms | — | 437 |
| Packed, previous repeat | 64.38 | 26.17 ms | — | — |
| Packed, per-section timing enabled | 28.94 | 67.69 ms | 379 | 436 |
| Natural Bands | 40.72 | 47.30 ms | 347 | 389 |
| Packed | 84.43 | 20.35 ms | 390 | 428 |
| Natural Bands, empty pose pools hidden | 39.64 | 52.57 ms | 347 | 388 |
| Packed, empty pose pools hidden | 78.78 | 20.86 ms | 393 | 432 |
| Natural Bands, final | 33.93 | 91.81 ms | 324 | 376 |
| Packed, final | **87.87** | **21.02 ms** | 402 | 429 |

The instrumented walk sampled 6.95 ms of GPU rendering per frame. The Crowd's physics tick spent about 2.8 ms in its per-person loop, of which about 1.6 ms went to decisions. Subsequent walks omit the per-section timers. The natural walk covered 90.6 m and submitted 3,279 draws per sampled frame. The packed walk covered 95.5 m and submitted 2,945. Hiding empty Prey, archer, and other prop batches brought those counts to 2,052 and 1,739 respectively. The same occupied poses, bodies and telegraphs remained visible.

**The 90 FPS acceptance target remains open.** On the final packed walk, the Lead Rat covered 95.7 m at 87.87 FPS. The scene finished with 991 followers. Physics averaged 12.01 ms per sample and the renderer submitted 1,733 draws. With natural Bands and Rites, the final walk covered 80.4 m at 33.93 FPS. It finished with 886 followers. Physics averaged 16.68 ms per sample and the renderer submitted 1,998 draws. The GPU and per-person timings above come from a separate run. They do not account for every frame-time spike.

## Reproduce the checks

From the repository root, run the short scene check before a longer run.

```powershell
$runner = './tests/run_tests.ps1'
& $runner -Check endless -TimeoutSeconds 40 -LockWaitSeconds 600 -Arguments @('--endless-check')
& $runner -Check endless -TimeoutSeconds 360 -LockWaitSeconds 600 -Arguments @('--endless-probe', '--repeatable', '--dodge', '--seed=43', '--limit=300', '--runs=6')
$film = @('--endless-probe', '--god', '--fixed-kit', '--seed=43', '--vfx-film=2', '--vfx-script=res://docs/work/modes/endless/playtest4/feel/film.gd')
& $runner -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 120 -LockWaitSeconds 600 -Arguments ($film + '--vfx-scenes=feel')
& $runner -Check endless -Rendered -Resolution 3440x1440 -TimeoutSeconds 120 -LockWaitSeconds 600 -Arguments ($film + @('--vfx-scenes=feel', '--reduce-motion', '--effects=reduced', '--no-numbers'))
& $runner -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 120 -LockWaitSeconds 600 -Arguments ($film + '--vfx-scenes=modes')
& $runner -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 120 -LockWaitSeconds 600 -Arguments ($film + '--vfx-scenes=last_hits')
& $runner -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 180 -LockWaitSeconds 600 -Arguments ($film + @('--vfx-scenes=street', '--uncapped', '--repeatable'))
& $runner -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 180 -LockWaitSeconds 600 -Arguments ($film + @('--vfx-scenes=street', '--uncapped', '--repeatable', '--street-bands'))
```

The runner prints the isolated directory containing `endless/godot.log` and the captured frames. The staged films grant their setup. The survival sample uses ordinary health and earns every Perk.

## Feedback and merge hooks

- **Hitstop (2).** GameFeel checks the active mode on every request. In Endless the default reason is silent. The Lead Rat wound, Exterminator defeat, Church defeat and Awakening paths opt in. This also filters the HUD's wound request and ordinary impacts with high priority. Candle and Prospect use their original durations and priority arbitration.
- **Wounds (3).** The source position travels with the accepted hit. HudMarks emits `wounded(current, maximum)` after updating both float fields. It receives the final zero as well. The material flash is on the drawn Endless body. WorldOverlay reuses the death plate's slash at the page edge nearest the blow for five drawings at 12 Hz (about 0.42 s). A centered or unlocated source uses all four edges. Reduced motion or Reduced effects holds one red drawing and suppresses the rim.
- **View (6).** Follow Camera targets 13, 34, 55 and 70 metres for the Lead Rat alone, 100, 400 and 1,000 total rats. The existing girth contribution and feeding close-up still apply. The steady view moves inwards at most 0.45 metres per second after losses. The crown, Lead Rat outline, HUD bars and edge warnings use screen dimensions. The ground warning keeps its true injury footprint, with its cut strokes sized for the camera.
- **Hits (8).** Instant Infection from a Bite or plague strike records `InfectionComponent.struck_until`. A bar flashes red with a bone fill for two drawings, independently of damage numbers. Pooled infections reset the timestamp. Crowd and Prey bar records carry it to WorldOverlay, and a Band can show the hit on its shared gauge. HudMarks uses the displayed boss's timestamp on its gauge and the existing portrait at 32% tint. RAIDS can supply the same timestamp for a new Church boss gauge.
- **Chain (10).** A rising visible Chain prints its existing digits at three stepped sizes over 0.25 seconds, up to 10% larger. It uses cached digits and honours Reduced motion.
- **STREET.** Crowd has the early ratters, delayed Band timing, armed hit damage and the bar timestamp. Colony passes the source through its damage queries and leaves the Endless wound rim to WorldOverlay. Prey owns its packs and hits. A new elite with a Crowd Infection inherits the feedback. Crowd decisions skip wall resolution on open ground. The body and prop batches enter the renderer when occupied and leave it when empty.
- **RITES.** Round owns the hand bank, shared choice clock and `grant_trophy(id)`. Rites hands should continue to enter through the Round's choice queue. The Trophy pickup calls the direct grant and keeps the existing falling and lying states. A boss Trophy now waits on the street like an Elite Trophy.
- **RAIDS.** The Church schedule requests death hitstop from its common fallen signal. The Inquisitor and the shared Church light pass their attack origins. The Exterminator defeat signal reaches the Round once for all four kinds.

## Art needed

Opus owns the numbered health mark and its crack. Supply intact, struck/cracked, settled and empty states for the chosen jaw, thorn heart or ribcage. The struck state needs a single held-red alternative. The current candle reserves 230 by 290 pixels at the 1080p design scale, a reference box for the three health concepts. Keep the number readable at 1920 x 1080 as well as ultrawide. Review it in the real 3440 x 1440 HUD at 4/4, 2.5/4, 1/4 and 0/4. The hook supplies fractional health before display rounding.

For the ratters' short stick, the existing hunter pole stands in during this playtest. Its shaft is 0.12 m across and 3.3 m tall, with the shaft centred at local x = 0.38 m and z = 0.30 m. Use its grip as the reference for the shorter prop. Check it in the ordinary person's walk, wind-up and jab, including at the 13 m opening view. All other FEEL feedback uses existing figures, cuts, stamps and materials.
