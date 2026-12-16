# Performance audit 3, Opus: today's build and the plan after the three

16 December 2026 · worktree `gods-audit4` (branch gods-audit4, frozen at gods `01d84d91`) · read and measured only; nothing tracked was edited · Opus 5.5

Independent of `audit3/neon.md` and `audit3/astra.md`, which I did not open. The raw lap lines of every run quoted here are in `opus_notes/` beside this report.

## 1. Baseline

Pack `20261216-172256-56108-b1c34fd1` (`perf_run.ps1 pack`, PASS 43.7 s). Fixed laps at 144 fps, 1920×1080, rendered on the hidden desktop, thread model 1, MSAA 2D 2 / 3D 0. Runs alternated late and street; one street run (`172539-64320-539102b3`) timed out waiting for the shared lock and was replaced at the end (`174459-50292-3e4a6847`). Every run passed (`RITES_FLOW checks=10 failed=0`), and **every run's four signatures agree**:

| Lap | Signature (all runs) |
|---|---|
| Street 1 | 2287857979 |
| Street 2 | 3548198569 |
| Late 1 | 2580043370 |
| Late 2 | 2985972666 |

| Run | Log (`opus_notes/`) | Street 1 p95 / p99 | Street 2 p95 / p99 | Late 1 p95 / p99 | Late 2 p95 / p99 |
|---|---|---|---|---|---|
| late `20261216-172417-61536-2609c62e` (disturbed) | `base_01_laps_late_fixed_…2609c62e.txt` | | | 17.09 / 20.35 | 20.29 / 24.03 |
| late `20261216-173540-46416-594735cd` | `base_03_laps_late_fixed_…594735cd.txt` | | | 16.36 / 19.06 | 18.44 / 21.72 |
| street `20261216-173750-64088-286849d9` | `base_04_laps_street_fixed_…286849d9.txt` | 8.88 / 11.11 | 10.15 / 12.05 | | |
| late `20261216-174045-36868-0b3bc323` | `base_05_laps_late_fixed_…0b3bc323.txt` | | | 15.77 / 18.59 | 18.20 / 20.88 |
| street `20261216-174146-55156-4c7b9ab9` | `base_06_laps_street_fixed_…4c7b9ab9.txt` | 8.74 / 11.19 | 10.10 / 11.83 | | |
| street `20261216-174459-50292-3e4a6847` (street 1 disturbed) | `x_01_base_street_…3e4a6847.txt` | 10.14 / 12.74 | 10.37 / 12.85 | | |
| **Median (spread)** | | **8.88 (1.40) / 11.19 (1.63)** | **10.15 (0.27) / 12.05 (1.02)** | **16.36 (1.32) / 19.06 (1.76)** | **18.44 (2.09) / 21.72 (3.15)** |

Four lanes shared the runner's lock during these runs (two Astra performance lanes, an Opus verify lane and this one). The lock serialises the Godot runs, but other lanes' builds, imports and packs still ran beside mine. The first late run and the last street run were slower in every phase, idle frames included (late 2 idle 7.18 against 6.54 and 6.53 ms; street 1 idle 4.08 against 3.72 and 3.69), which is what another lane's compile or film looks like; the medians keep them out. Draw calls and primitives at the end of each lap: street 1 1,401 / 1.18 M, street 2 1,656 / 1.19 M, late 1 2,101 / 2.58 M, late 2 2,264 / 2.73 M. GPU p95: street 2.29 / 2.33, late 3.67 / 3.76 ms. No pipeline compiled at draw time in any lap (`LAP_PIPELINES … draw=0`).

**Against the targets.** Late lap 2 is 18.44 / 21.72 ms: 9 % / 11 % under audit2's 20.30 / 24.43, against the 50 % asked (10.15 / 12.2), and slower than the 15.30 / 17.61 that lanes A and B reached on 15 December. Street 2 is 10.15 / 12.05 against the standing 8 / 11 (it was 8.38 / 9.63 on 15 December). The game has changed since then (signatures differ): the per-bite damage numbers alone cost late lap 2 about 1.4 / 1.8 ms at p95 / p99 (one `--no-numbers` run, §2), the HUD with the overlay 2.4 / 3.0 ms (`--no-hud`), and the late street now also carries the Whip's lash, the torch pools and the bosses' and the Wrath's preparation.

## 2. Where the frame goes

Medians of three runs, ms; spread in brackets. A frame is a "tick" frame when a physics tick ran in it (600 of 1,440 frames a lap at 144 fps); every p99 frame of late lap 2 is a tick frame, and 72 or 73 of the 73 p95 frames.

| Late lap 2 | Frame | Callbacks (tick) | Process | of which nodes / deferred | Draw (main thread) | Rest |
|---|---|---|---|---|---|---|
| Idle frames (840) | 6.54 (0.65) | — | 2.53 | 1.79 / 0.66 | 3.59 (0.44) | 0.44 |
| Tick frames (600) | 15.03 (1.15) | 7.00 (0.49) | 2.94 | 1.82 / 1.01 | 4.31 (0.40) | 0.78 |
| p95 frames (73) | 20.76 (2.96) | 10.04 (1.95) | 4.71 | 3.34 / 1.18 | 5.07 (1.13) | 0.94 |
| p99 frames (16) | 24.16 (3.95) | 11.63 (3.44) | 5.66 | 3.88 / 1.46 | 5.83 (1.38) | 1.04 |

| Street lap 2 | Frame | Callbacks | Process | nodes / deferred | Draw | Rest |
|---|---|---|---|---|---|---|
| Idle | 4.40 | — | 1.53 | 1.02 / 0.43 | 2.60 | 0.27 |
| Tick | 8.06 | 3.00 | 1.61 | 1.08 / 0.44 | 2.94 | 0.51 |
| p95 | 11.41 | 4.19 | 2.60 | 1.54 / 0.90 | 3.89 | 0.73 |
| p99 | 13.05 | 4.88 | 3.15 | 1.70 / 1.43 | 4.22 | 0.80 |

"Rest" is driver, front, native step, flush and servers together; none of them is above 0.35 ms.

**The tick (callbacks), late lap 2.** Mean per tick: effects 2.69 ms, crowd 2.08, Colony sim 1.25, StreetArms 0.65 (in process, not here), targets 0.24, residents 0.31, prey 0.23, breeds 0.16. At the tail the order is the same but steeper (`LAP_COST` p95 of each: effects 5.56, crowd 3.80, sim 2.14, breeds 0.65). In the street (no Perks) the tick is crowd 1.35, residents 0.54, sim 0.52, targets 0.26, prey 0.25.

What effects is: the Colony's plague areas pulsing (`Effects._tick_areas` → `TownTargets::tick_areas` → `pulse`, `effects.gd:471-478`, `native/src/town_targets.cpp:297-359`) and everything a pulse hit sets off. `pulse_us` is 1.13 ms a frame on average for 90 hits (2.7 ms a tick for 216), 4.2 to 4.9 ms in p95 frames (311 to 338 hits), 4.1 to 5.6 ms in p99 frames (300 to 386 hits), 10.3 ms in the worst pulse frame (533 hits). **About 12.5 µs a hit**, deaths included.

What a death is: 550 people die a second in the late street (3.83 a frame). The tail frames carry 14 to 21 deaths, and three counters that do not overlap put **about 230 µs on each**: `death_us` (the meter's `_death_events`, including `died.emit` → `Crowd._fall`) 1.38 to 2.12 ms, `rest_us` (the body landing) 0.55 to 0.81 ms, `payout_us` 0.45 to 0.72 ms, in p95/p99 frames. The worst strike frame of run `2609c62e` had 34 deaths and 8.0 ms of cascade.

**Process.** On idle frames 1.8 ms of nodes and 0.66 ms of deferred calls. Named: the damage numbers' drawing 0.33 to 0.52 ms (it runs in the deferred phase: `queue_redraw` → `_draw`; with `--no-numbers` deferred falls from 0.80 to 0.45 ms a frame), Vfx 0.14, streaming 0.14, the overlay's own step 0.08, motes and prey 0.07. About 1.0 ms of idle nodes has no counter; the A/B runs below put 0.23 ms of it in the HUD's `_process` and about 0.13 ms in the torch pools. On tail frames the Lead Rat's arms, which strike in `_process` (`street_arms.gd:703`), add 1.5 to 3.3 ms (`strike_us` at p95/p99), most of it the deaths they cause; the worst single strike frame was 9.1 ms.

**Draw.** With thread model 1 the main thread culls, builds and records the frame: 3.59 ms on idle frames, 4.31 on ticks, 5.07 at p95, 5.83 at p99. The viewport's render CPU time is 2.39 median, 3.66 at p95; the remainder is canvas (HUD, overlay, page), RenderingServer sync and uploads. The shadow pass is 715 of late lap 2's 2,264 draw calls and 0.40 M of its 2.73 M primitives, and costs 0.67 ms of the draw phase on idle and tick frames alike (`--no-shadows`: draw 2.92 against 3.59 on idle frames, 3.64 against 4.31 on ticks; render CPU p95 2.79 against 3.66; GPU p95 3.53 against 3.76). The rest, about 1,550 draws, is the main pass. The HUD's canvas is 147 draws and 0.72 ms of the draw phase (`--no-hud`), and the torch pools 0.29 ms with no draws of their own (`--no-torch-pools`, one run, inside the draw phase's spread). The census (`--lap-census`, run `182554-55532-63a82501`, end of late lap 1) counts 1,440 "other" nodes (houses and props) with 1,763 surfaces, 667 of them casting shadows; 241 wind props with 805 surfaces; 65 wide-street nodes with 253; 80 ground pieces; the Crowd's figures 26 nodes, 32 surfaces, 20 casting shadows; the Colony 4 nodes.

**Measured shares (late lap 2, one A/B run each against the three-run baseline median; each run's four signatures equal the baseline's).** One run each, because of the shared lock: a p95 or p99 difference under about 2 ms is inside the baseline's own spread (2.1 / 3.2 ms), and so is an idle or tick mean difference under 0.65 / 1.15 ms. What is firm: the HUD row, the shadows' draw and draw-call counts, and counters that move with the work switched off (`pulse_us`, the deferred phase).

| Switched off (measurement flag) | Late 2 p95 | p99 | Idle frame mean | Tick frame mean | What else moved | Run |
|---|---|---|---|---|---|---|
| Damage numbers (`--no-numbers`) | 17.08 (-1.36) | 19.89 (-1.83) | 6.16 (-0.39) | 13.90 (-1.13) | `pulse_us` 0.88 against 1.13 ms a frame (2.8 µs less a hit); process deferred 0.45 against 0.80 | `174900-33200-493ce2ce` |
| Every shadow (`--no-shadows`) | 17.34 (-1.10) | 20.37 (-1.35) | 5.73 (-0.81) | 14.10 (-0.93) | draw -0.67 on every frame; 715 fewer draws | `175013-33200-26e69ccc` |
| Torch pools (`--no-torch-pools`) | 17.93 (-0.51) | 20.65 (-1.07) | 6.12 (-0.42) | 14.51 (-0.52) | idle draw -0.29 and process -0.13; draws unchanged; all inside the spread | `182113-55532-f11c6c75` |
| HUD with the world overlay (`--no-hud`) | 16.01 (-2.43) | 18.74 (-2.98) | 4.92 (-1.62) | 12.82 (-2.21) | idle process -0.78 (deferred -0.55), draw -0.72; 147 fewer draws | `182418-55532-04367c26` |

The HUD row includes the numbers (the overlay is a child of the HUD), so the HUD's own share is the HUD row less the numbers row: about 1.2 ms on every frame, 1.1 ms at p95 and 1.2 ms at p99.

**Unknowns.**

- In some tail frames the named counters do not reach the callbacks: late 2 rank 1 of run `2609c62e` had 21.2 ms of callbacks and 11.5 ms named (27 deaths, 102 pulse hits, 41 births, volleys 0.9 ms). The per-frame component times (crowd, sim, effects …) are kept only as tick means, not per p99 frame, so I cannot say which system it was.
- The Crowd's tick is 1.42 ms median and 3.80 at p95, but its named parts in p95 frames add up to under 1.5 ms.
- About 0.8 ms of each idle frame's process nodes once the HUD (0.23) and torch pools (0.13) are counted, and how the 1.2 to 2.2 ms between the draw phase and the viewport's render CPU time splits between canvas, sync and uploads.
- The per-hit split (callbacks into GDScript versus property traffic versus the numbers) is from reading the code; only the total and the numbers' share are measured.

## 3. The plan

Ranked by expected gain at late lap 2 p99, then p95. Gains are against today's medians (18.44 / 21.72 ms) and are not additive with the in-flight three (§4), which cut the same tails. Every item keeps the four fixed-lap signatures unless it says otherwise.

### Item 1. A native hit path for ordinary Crowd walkers (lane A)

**Expected:** p99 -1.9 to -2.6 ms, p95 -1.7 to -2.4 ms; mean frame -0.6 ms; idle frames -0.3 ms. Medium confidence.

**Evidence.** A late pulse hit costs 12 to 16 µs on the main thread: `pulse_us` 1.13 ms for 90 hits a frame on average, 4.2 to 4.9 ms for 311 to 338 hits in the p95 frames, 10.34 ms for 533 hits in the worst pulse frame (`LAP_TOP` lap 2 rank 3, run 2609c62e). The native query itself is a few hundred nanoseconds a target; the rest is what each hit calls back into GDScript:

- `StreetStrikes::number` calls `WorldOverlay.add_impact` per impact (`native/src/street_strikes.cpp:51-64`), which calls `VfxAreas.surge_hit` (`scripts/vfx/vfx_areas.gd:228`), fills a ring slot and searches the last 12 for a lane (`scripts/ui/world_overlay.gd:140-172`). Measured inside, after the surge call: `number_spawn` 0.68 to 0.86 ms in the tail frames for 340 to 420 numbers; `--no-numbers` takes 1.36 / 1.83 ms off late lap 2 p95/p99 (one run), 1.13 ms off the mean tick frame and 0.39 ms off the mean idle frame; `pulse_us` falls by 2.8 µs a hit and the deferred phase by 0.35 ms.
- `StreetStrikes::mark` emits `struck` and `StreetStrikes::apply` emits `value_changed` (`street_strikes.cpp:72-104`); for a Crowd person each is a bound GDScript callable, `Crowd._band_struck` and `Crowd._wounded` (`scripts/modes/endless/crowd.gd:1138-1166`), the second with a String-to-StringName `is_in_group("townsfolk")` and a static `Armour.shed` call that only acts on plated people at 50 or more.
- About 25 `Object::get`/`set` calls on the GDScript meter per hit (`ordinary()` alone reads four; `plague()` reads `gain_multiplier` twice and `slow_rate`, `_dead`, `gain_cap`, `batch`, `slot` after `apply`), each a script-instance hash lookup.
- The numbers are drawn on every frame, tick or not: `numbers` 0.33 to 0.52 ms (`world_overlay.gd:506`, up to 128 unprojections and a triangle array rebuilt in GDScript).

**The change.**

1. *A native number ring.* A small C++ class beside `StreetStrikes` (`native/src/impact_ring.*`) holds the 128 entries and the `_first`/`_count` ring exactly as `add_impact` does, including the lane fan-out over the last 12 within 0.4 s and 0.8 m and the overwrite of the oldest. `StreetStrikes::number` pushes into it directly, with no GDScript call. GDScript callers (`add_hit` for Exterminators, Elites and the Church) push through the same ring, so the order of all impacts is the order today. Time stays identical: `WorldOverlay._process` writes its `_time` into the ring once per frame where it increments it today, and every push stamps `started` from that value, as `hit.started = _time` does now. The surge test moves too: `VfxAreas.hold_surge` and `update` write `_surge_tick`, `_surge_at`, `_surge_reach` and `_clock` into the ring, and read `_last_pop` back before they use it (`vfx_areas.gd:245`). `_draw_numbers` asks the ring once per redraw for the visible entries' screen positions and glyph rows and fills the batch's one triangle array from packed arrays, or the ring fills it itself.
2. *The Crowd's two listeners done natively.* When `Crowd._new_person` connects `_band_struck` and `_wounded` it instead registers the person with `StreetStrikes` (a flag on the native `StreetWalker`). For a registered person with no other `struck` or `value_changed` listener, `mark` and `apply` do the bookkeeping in C++: the flashed set (Crowd reads it from the native side where it reads `_flashed` today), `bitten_at` (a native field on the walker; `Person.bitten_at` becomes its property), and only at 50 or more with the `plated` meta (`Object::has_meta`, no script) do they call `Armour.shed`. The signals are still emitted when anybody else is connected, so Exterminators, residents and terriers keep the general path.
3. Keep `PerfCounters.add` out of the per-hit path: today `add_impact` makes two calls per hit when measuring, which inflates the lap's own numbers by about 0.2 ms in a tail frame.

**Thread and native boundary.** Everything stays on the main thread, in the same order; the work just stops crossing into GDScript per hit. The ring is read by the overlay on the main thread in `_process`, as today.

**Risk and proof.** No rule or look change is intended. Proof: the four signatures equal the baseline's; a `numbers_hash` printed per lap (a hash of every ring entry's `started`, position, amount, lane and row at each overlay redraw) equals the baseline's; `--lap-census` post-draw PNGs of both laps identical pixel for pixel to the baseline's (the numbers are in them); the per-bite numbers check (`fb3a`'s) passes.

**Verify.** Three and three fixed laps; quote `pulse_us`/`pulse_hits` and `number_spawn` before and after (target: under 5 µs a hit with deaths excluded).

### Item 2. The death cascade (lane A; instrument first)

**Expected:** p99 -1.6 to -2.4 ms, p95 -1.2 to -1.8 ms; mean frame -0.3 ms. Low to medium confidence until step 0 splits it.

**Evidence.** A late street kills 550 people a second (3.8 deaths a frame at 144 fps). The tail frames carry 14 to 21 deaths (`death_calls` 13.7 to 16.6 at p95, 13.8 to 20.8 at p99) and the measured cascade costs about 230 µs a death across three counters: `death_us` 1.38 to 2.12 ms (`InfectionComponent._death_events`, `scripts/components/infection_component.gd:295-307`, which includes `died.emit` and so `Crowd._fall`, `fall_us`), `rest_us` 0.55 to 0.81 ms (`Bodies.lay` when the body lands, `scripts/modes/endless/bodies.gd:54-90`) and `payout_us` 0.45 to 0.72 ms (two payouts a death, `effects.gd:212-245`). The worst strike frame (rank 2, run 2609c62e) had 34 deaths and 8.0 ms of cascade. Process's deferred phase also rises from 0.65 ms on idle frames to 1.0 ms on ticks and 1.3 to 1.6 ms on p99 frames, which looks like deaths' deferred work.

Where it goes, by reading (step 0 must confirm): `Crowd._fall_now` (`crowd.gd:1977-2024`) asks the breeds whether a Bloater threw the body (`thrown_from`, `thrown_near`, `breeds.gd:412-440`: cheap, both return at once without a recent swell), retires the person (`_send_off`, 8 µs), takes a meal from the pool and re-adds it to the `corpses` group, and launches the flung body; `RoundDirector._on_died` (`scripts/game/round_director.gd:446-453`) emits `payout`, whose three listeners are `Effects._payout_now` (motes, Finds, the Chain, the arms' `on_death`, births, Bubo bursts), `Rites._died` and the HUD's lambda that calls `WorldOverlay.add_payout` (an `unproject_position` and a flight per death); `Bodies.lay` stamps the body field twice, adds a stain and places the body.

**The change.**

- Step 0 (lane A): counters for each part named above (`death_fall_breeds_us`, `death_send_off_us`, `death_meal_us`, `death_flung_us`, `death_director_us`, `payout_effects_us` split into motes/finds/chain/arms/births, `payout_rites_us`, `payout_hud_us`, `rest_field_us`, `rest_stain_us`, `rest_place_us`, and the deferred calls a death queues).
- Then, in order of what step 0 shows: move the per-death bookkeeping that has no gameplay order (the HUD flights' unprojection: compute at draw time from the stored world position, which gives the same pixels; the body field stamps: batch them into one native call per frame before anything samples the field) out of the per-death path; give `Effects._payout_now` one native helper for the motes' drop and the Finds' roll if they show.
- What must not move: births, Bubo bursts, motes and anything that touches the dice stay at the death, in the same order (they are in the signature).

**Thread and native boundary.** All of it stays on the main thread and in today's order within a tick; what moves is per-death work that no rule reads (unprojection, field stamps) to one batched call per frame, and scans to native lookups. Nothing moves to a worker, because births, motes and Finds use the Run's dice.

**Risk and proof.** Signatures equal; deaths, payouts and births per lap equal (already printed); the HUD's flights compared on census captures.

**Verify.** Three and three fixed laps; `death_us + rest_us + payout_us` per death (today about 230 µs) before and after, from `LAP_COUNTERS` p95/p99 divided by `death_calls`.

### Item 3. The HUD and the world overlay redrawn only where they changed (lane B, with lane A for the overlay)

**Expected:** p95 -0.6 to -1.0 ms, p99 -0.6 to -1.1 ms at late lap 2, and -0.5 to -0.9 ms on every idle frame, in the street as well. Medium confidence: the ceiling is measured.

**Evidence.** `--no-hud` hides the HUD's CanvasLayer (`district.gd:298`), which also holds the world overlay, so the damage numbers go with it. It takes late lap 2 to 16.01 / 18.74 ms (-2.43 / -2.98, one run, signatures equal) and the mean idle frame from 6.54 to 4.92 ms (-1.62): process -0.78 (deferred -0.55, nodes -0.23) and draw -0.72 (147 fewer draws: the HUD's canvas). The numbers' own share is measured apart (`--no-numbers`, -0.39 ms an idle frame), which leaves about 1.2 ms a frame for the HUD and the overlay's other drawing. Why, by reading:

- `HudMarks` redraws its whole canvas (boss bars, ribs, the Colony's count, rows, bell, year: `scripts/ui/hud_marks.gd:396-402`) whenever the follower count changes (`hud_marks.gd:67-73`; `hud.gd:208` sets it every frame, and in the late street it changes on nearly every tick) and at 12 Hz for the woodcut boil (`hud_marks.gd:389-393`). Every block's glyphs are drawn again in GDScript each time.
- `WorldOverlay` queues a redraw of itself and of the numbers' layer whenever the camera moved (`world_overlay.gd:103-121`), and the trailing camera moves on nearly every frame.

**The change.** Lane B: split `HudMarks` into one CanvasItem per block, each redrawn when its own values change and at the 12 Hz boil as today: a follower count that changes on nearly every tick then redraws the count alone, not the boss bars, ribs, rows, bell and year with it. Lane A, in `world_overlay.gd` beside item 1: keep the overlay's anchored marks (emblems, payout flights) as child canvas items whose positions are set each frame, rounded as the draw code rounds them today, instead of re-recording the whole overlay when only the camera moved. First, step 0: counters around `HudMarks._draw`, `WorldOverlay._draw` and `_draw_numbers`.

**Thread and native boundary.** Main thread, canvas only; nothing the simulation reads.

**Risk and proof.** Look: census post-draw PNGs of both laps identical pixel for pixel (the HUD is in them), plus the HUD's own UI checks; signatures cannot move.

**Verify.** Fixed laps; the idle frame's deferred phase (0.66 ms today) and draw phase (3.59 ms); a `--no-hud` run afterwards shows what is left.

### Item 4. The draw phase: scenery merged per chunk (lane B)

**Expected:** p99 -0.6 to -1.5 ms, p95 -0.6 to -1.4 ms, and the same on every idle frame. Low to medium confidence: depends on the pixel gate.

**Evidence.** The main thread draws (thread model 1): late lap 2's draw phase is 3.57 to 4.00 ms on idle frames, 4.29 to 4.69 ms on ticks and 4.73 to 5.86 ms on p95 frames, of which the viewport's render CPU time is 2.34 to 2.61 ms median, 3.33 to 4.14 ms p95. GPU p95 is 3.75 to 3.90 ms, so the GPU never limits. `--no-shadows` takes 0.67 ms off the draw phase of every frame (715 of 2,264 draws); `--no-hud` 0.72 ms (item 3); `--no-torch-pools` 0.29 ms (item 6). Draws are 2,264 at the end of late lap 2, with 2.73 M primitives; the census puts 1,763 of the street's 2,951 surfaces in 1,440 houses and props ("other"), each its own instance, and 667 of them cast shadows (§2).

**The change.** Merge each chunk's static, non-wind, same-material scenery into one mesh per material when the chunk is built (on the worker that builds it), keeping the shader's object terms: `ink_surface_shared.gdshaderinc:90-93,157` hatches in object space (`v_local = VERTEX * length(MODEL_MATRIX[1].xyz)`) and washes by the object's origin (`ink_hash21(MODEL_MATRIX[3].xz)`), so the merged vertex must carry its original local position and origin in CUSTOM0/CUSTOM1 and the shader must read them when present. Lane B2's wind-prop batching failed its pixel gate (`lane_b2_handover.md`); terms like these, read from the model matrix, change when meshes are merged, so this design carries them in the vertex instead of losing them. Shadow casting follows each source mesh's setting (merge casters with casters only).

**Thread and native boundary.** The merge runs on the streaming worker that already builds the chunk; the main thread only adds one `MeshInstance3D` per material per chunk instead of one per prop. Chunks unload as they do today.

**Risk and proof.** Look risk is real: the census PNGs of both laps must match the baseline's pixel for pixel; if they do not, stop and put the merge under Needs approval. Signatures unaffected.

**Verify.** Three and three fixed laps plus one `--lap-census` run each side: draws and primitives in `RITES_STREET`, the idle frame's draw phase (today 3.59 ms) and render CPU p95 (3.66 ms).

### Item 5. The meter's hot fields native (lane A, after item 1)

**Expected:** p99 -0.7 to -1.0 ms, p95 -0.6 to -0.9 ms. Medium confidence.

**Evidence.** After item 1, a hit still reads and writes about 25 GDScript members of `InfectionComponent` through `Object::get/set` (`street_strikes.cpp:66-127`).

**The change.** A native base class `InfectionCore` (C++) carries the fields the hit path touches (`value`, `slow_rate`, `gain_multiplier`, `chunk_multiplier`, `struck_until`, `flash_from`, `_dead`, `_was_infected`, `killed_by`, `shared_meter`, `ward_left`, `gain_cap`, `cleanse_rate`, `bites_raise_rate`, `slot`, `batch`); `InfectionComponent` extends it and keeps its signals and methods. C++ casts and reads fields directly. GDScript reads of the same fields become native property reads, which are a little slower per access in script; the lane must measure the Crowd's and the Colony's scripts after it.

**Thread and native boundary.** Main thread, same order; only the storage of the fields moves into C++.

**Risk and proof.** Signatures, `run_checks`, the boss review (Exterminators and Elites use the same meter).

**Verify.** Fixed laps; `pulse_us / pulse_hits` (target under 3 µs a hit with item 1), and the Crowd's and Colony's tick means unchanged or better.

### Item 6. The process phase: torch pools and the rest (lanes B and A; instrument first)

**Expected:** p99 -0.4 to -1.1 ms, p95 -0.3 to -0.9 ms, and -0.2 to -0.5 ms on every idle frame. Low confidence: the torch pools' share is bounded by one run, the rest is unattributed.

**Evidence.** Process is 2.5 to 2.7 ms on idle late frames (nodes 1.77 to 1.92, deferred 0.65 to 0.68), 4.7 to 5.0 ms at p95 and 5.5 to 6.6 ms at p99. The named counters on idle frames cover about 0.8 ms of the nodes' 1.8 (the numbers 0.34, Vfx 0.14, streaming 0.14, overlay 0.08, motes and prey 0.07). The torch pools, new on 16 December, measure 0.42 ms an idle frame in one `--no-torch-pools` run (process -0.13, draw -0.29, no draws of their own); that is inside the baseline's idle spread (0.65 ms), so read it as "at most about 0.4 ms". The HUD's `_process` work is in item 3. On tail frames the arms' strikes run in `_process` (`street_arms.gd:703`), up to 9 ms on a strike frame (`arms_body_us`, rank 2), most of it deaths (item 2).

**The change.** Step 0: a counter in each per-frame `_process` that runs in the late street (lane B for `district.gd`, `round.gd`, `parchment_overlay.gd`, `wide_street.gd`, `street_figures.gd`, `plates.gd`, `scripts/world/*`; lane A for `bodies.gd`, `street_arms.gd`, `world_overlay.gd`). Then fix what shows. Already measured and visible by reading: the torch pools walk the whole `FireProps.POOL_GROUP` every frame (`parchment_overlay.gd:82-98`: `get_nodes_in_group`, `is_visible_in_tree` and `global_position` per light, then `sort_custom` with a lambda) to pick the 8 nearest standing torches and braziers, which do not move; keeping their positions in a packed array refreshed when the group changes, and sorting only the candidates within reach as today, gives the same 8 in the same order and the same flicker values; and `district.gd`'s cutaway and `round.gd`'s `_process` run every frame; all of this keeps every pixel. The arms' strikes in `_process` are item 2's deaths.

**Thread and native boundary.** Main thread; no order changes. **Risk and proof.** Signatures and census pixels equal. **Verify.** Fixed laps; idle frame process nodes (today 1.79 ms) and p95 process (4.71 ms).

### Item 7. The Crowd's own tail (lane A; instrument first)

**Expected:** p95 -0.3 to -0.8 ms. Low confidence.

**Evidence.** The Crowd's tick is 1.42 ms median and 3.80 ms at p95 in late lap 2 (`LAP_COST`, median of three runs), 1.00 and 2.51 ms in street lap 2, but its named parts in p95 frames add to under 1.5 ms (act 0.27, native walk 0.34, look 0.32, volleys 0.2, people copy 0.07). The rest is the redraw ticks (`crowd.gd:1355-1364`: archers, resident shields, standards, residents and flash drawn at 12 or 24 Hz), the march, the strikes and the far-people pass.

**The change.** Step 0 counters for `_march` over bands, `_step_strikes`, `_step_flung`, the redraw block and `leave`. Then fix what shows; the redraw block is the likely one, and can be spread across the ticks between drawings without changing what is drawn on a drawing tick.

**Thread and native boundary.** Main thread; what is drawn on a drawing tick is unchanged, only when the arrays are prepared moves. **Risk and proof.** Signatures and census pixels equal. **Verify.** Fixed laps; `LAP_COST` crowd median/p95 (today 1.42 / 3.80 ms late, 1.00 / 2.51 street).

### Beyond the street: the fights

These do not move the late street, and the fights measured cheap next to it (§5); they matter once the street is fast, and F1 is small and safe.

- **F1. Burning ground scans every rat in GDScript** (`scripts/modes/endless/bosses/street_hunt.gd:131-143`): every 0.15 s, for every Colony rat, two native calls (`rat_state`, `rat_position`) and a GDScript `danger_contains` per lit fire, then `damage_rat`. With 600 rats and three fires that is about 2 to 4 ms by count, in one tick every 0.15 s; the two burning fights bound it lower, at about 1 to 3 ms in one frame in twenty (§5). A counter would settle it (§8). Change (lane A, a named small change in `street_hunt.gd`): one native `ColonySim.damage_rats_in(zones, amount, max_state)` that takes the lit fires' shapes (lane rectangle, arc sector, round) as a packed array and applies `damage_rat` in rat-id order, the order `rat_ids()` gives today. Same rats, same order, same amounts; signatures of the boss checks equal.
- **F2. A flame burst per metre of every fire every 0.15 s** (`street_hunt.gd:127-130`). Keep the look; if F1's measurement shows the Vfx calls cost, make them one `Vfx.burst_many` call per fire.
- **F3. Church light patches.** Each holy mark, lane, cone and round fire opens a `PlaneMesh` patch with its own `ShaderMaterial` (pool of 96, `church/light.gd`), drawn over its bounds plus 2.6 m and 10 m up the page. The Archangel's fight has GPU p95 3.45 ms (§5): it is a GPU cost and the GPU has room, so this is not a priority; if it ever is, one shared material per patch kind with per-instance parameters lets the patches batch.

### How far the plan gets

Late lap 2, from today's 18.44 / 21.72 ms. Items 1 and 5 are counted in sequence (5 after 1); item 6's arms strikes are mostly item 2's deaths; items 1 and 3 both touch the numbers' drawing and it is counted once. Sums are discounted for the remaining overlap.

| Step | p95 | p99 | Confidence |
|---|---|---|---|
| Today | 18.44 | 21.72 | measured (spread 2.1 / 3.2) |
| Plan items 1 to 7, no approval | 11.0 to 13.0 | 13.0 to 15.0 | medium-low |
| … plus the in-flight three (4a after items 1 and 2: -0.2 to -0.5 at p95, -0.3 to -0.8 at p99; 4b -0.2 to -0.4; 4c about 0) | 10.5 to 12.5 | 12.0 to 14.5 | low |
| … plus the render thread (Needs approval 1; worth less once items 3 and 4 have shortened the draw phase: -2.5 to -3.5 / -3.0 to -4.0) | 7.0 to 10.0 | 8.0 to 11.5 | low until its preconditions are met |

- **50 % target (10.15 / 12.2):** not reached without approval. At the good end of every estimate p99 is met (12.0) and p95 just misses (10.5); at the middle the plan and the three give about 11.5 / 13.2, 43 % / 46 % below audit2. With the render thread it is reached.
- **Standing target (8 / 11) in the late street:** only with the render thread, and at its middle (8.5 / 9.8) p99 is met and p95 is not.
- **The three alone, on today's code:** about 17.0 to 17.6 / 19.0 to 20.5 (4a -0.8 to -1.3 / -1.5 to -2.5; 4b -0.2 to -0.5; 4c about 0): 13 to 16 % below audit2 at p95, nowhere near 50 %.
- **The plain street** (street lap 2, 10.15 / 12.05; no Perks, so effects, hits and deaths are 0.01 ms a tick): items 1, 2 and 5 do nothing here. Items 3, 4, 6 and 7 with 4b and 4c take about 1.6 to 3.5 ms, to about 6.7 to 8.6 / 8.5 to 10.5: **the standing 8 / 11 is within reach in the street without any approval** at the middle of the estimates (about 7.6 / 9.5).

## 4. The in-flight three

Estimated on today's measurements, each on its own against the baseline above. They overlap with each other and with plan items 1 and 2 (all three cut the same hits and deaths), so they do not add.

### 4a. Hits over two ticks (lane perf4a)

**Estimate:** p95 -0.8 to -1.3 ms, p99 -1.5 to -2.5 ms at late lap 2. Medium confidence.

Why: a late tick lands 216 plague-pulse hits on average (90 a frame, 2.4 frames a tick), 311 to 338 in the p95 ticks and 300 to 386 in the p99 ticks, with peaks of 713. Each costs 12 to 16 µs with what it sets off, and 14 to 21 deaths ride on those tails at about 230 µs each (§2). Capping a tick near 250 hits and carrying the rest takes 60 to 130 hits and 3 to 6 deaths off the tail ticks, about 1.5 to 3 ms at the very worst. But the carried hits land on the next tick, which is an ordinary 216-hit tick: it becomes a 280-to-300-hit tick, close to today's p95 threshold. The distribution flattens rather than drops, so p95 gains less than the peaks suggest.

Critique and what to insist on:

- **The pulses are the hits that matter.** Effects (the plague areas' pulses, `TownTargets::pulse` at `native/src/town_targets.cpp:297`) are 2.7 ms of a 7.0 ms average tick and 4.2 to 4.9 ms of a p95 tick; the Lead Rat's arms hits are 7 to 14 per tail frame. A budget that only counts `StreetArms` hits will barely move p95. The budget must count pulse hits, and it must be a hit budget inside a pulse, not fewer areas per tick (`AREA_STEP`): fewer areas per tick is on the not-approved list.
- **Arms strikes run in `_process`, not the tick** (`scripts/modes/endless/street_arms.gd:703`). "One tick late" for them means one frame late at 144 fps, or the lane must move the carry into the physics step. Say which.
- **"Damage numbers still sum per person" is out of date.** Since `c806ab6e` every bite and every pulse hit prints its own number (`native/src/street_strikes.cpp:51-64` calls `add_impact` per impact). The carried hit must print its own number when it resolves, at its own `started` time; summing would change what the player sees.
- **The budget must sit above the mean.** At 216 hits a tick on average, a budget below about 260 carries every tick into the next and the "at most one tick late" rule then forces the backlog through anyway. Pick it from the p75 of hits per tick, not from half of a crowded tick.
- **Deaths ride with hits.** A death's cascade (§2) is 20 to 30 times a hit's cost. Spreading hits without spreading the deaths they cause leaves most of the tail. The brief allows a cascade to be spread; it should be.

### 4b. Crowd and Colony decisions on alternating ticks (lane perf4a)

**Estimate:** p95 -0.2 to -0.5 ms, p99 -0.2 to -0.5 ms. Medium confidence. Lane A6 estimated 1.48 ms a tick (`lane_a6_handover.md:238`); I do not see that much.

Why: the Crowd's decisions on the main thread are small. In late lap 2 p95 frames the native walk's act calls take 0.27 ms, `cpp_walk_us` 0.34 ms, the look 0.32 ms and the people copy 0.07 ms; halving the decision part saves 0.2 to 0.4 ms. The Colony's step already runs on a worker (`scripts/game/colony.gd:500-535`: `begin_step` on the worker, `finish_step` on the main thread; `wait_us` is 0.09 ms at p95): halving its decisions shortens the worker, not the main thread, so it gains under 0.1 ms on the frame. The Crowd's p95 of 3.80 ms against a 1.42 ms median comes from something other than its decisions (the falls, the strikes, the redraw ticks: §2's unknowns), and alternating does not touch it.

Critique: worth keeping only if it costs no drift the checks can see. Measure it alone. If it is under 0.3 ms at p95, take it out: it changes every signature for little.

### 4c. Shorter shadows for small crowd figures (lane perf4b)

**Estimate:** frame p95/p99 0.0 to -0.2 ms; GPU p95 -0.1 to -0.4 ms. High confidence that it is small.

Why: the late street is CPU-bound. GPU p95 is 3.7 to 3.9 ms against 18 to 22 ms frames, so the GPU never makes the CPU wait. The crowd's figures are drawn as a few large MultiMesh batches (today's census: the Crowd's figures are 26 nodes, 32 surfaces and 20 shadow casters, against 667 shadow casters among houses and props and 859 in all); turning shadows off for some of their instances saves rasterising those instances in the shadow map (GPU) but not the shadow pass's draw calls or culling (CPU). Every shadow together costs 0.67 ms of the draw phase a frame and 0.23 ms of GPU p95 (`--no-shadows`, 715 draws); the crowd figures are about 20 of those 715 shadow draws, so their CPU share is a few hundredths of a millisecond, and their GPU share is a part of 0.23 ms that the frame does not wait for.

Critique: per-figure switching inside a MultiMesh is impossible; it needs either a second "no-shadow" batch per figure kind (more draw calls, more uploads: a net CPU cost) or a shader that collapses a far figure's vertices in the shadow pass (`IN_SHADOW_PASS`), which keeps every draw call and saves only fill. If the lane does it, it should be the shader route, and the pixel proof is the right one. The CPU side of shadows is the 667 house and prop shadow casters, which the owner's approval does not cover (plan item 4 and Needs approval).

### What comes after them

Plan items 1 and 2 cut the same tail the hit spread cuts, but by making each hit and each death cheaper rather than later, so they keep paying after 4a. Do item 1 first: once a hit costs 4 µs instead of 13, the spread's budget can rise and fewer hits are carried at all. Then item 2 (deaths), then the HUD (item 3) and the draw phase (item 4), which no in-flight lane touches. Re-measure 4a's budget after items 1 and 2 land: it may then be possible to keep it as a safety valve for the 700-hit peaks only.

## 5. Hitches, and beyond the late street

### Where a drawing is cut or made on the main thread, and when

| What | Worker part | Main-thread part | When it lands on the main thread in a Round |
|---|---|---|---|
| Exterminators' drawings (`bosses/foundry.gd`) | `warm(kinds)` cuts every pose of the area's hunters, the tokens (the 26 throw drawings), the hound and the Wrath copy at Round setup (`plates.gd:96-97`; walks first, journeymen last) | `_commit` (the ArrayMesh and its upload) for each drawing: either one per idle frame under `PrintBudget` (`foundry.gd:109-120`, `plates.gd:324-330`) or synchronously on first use (`Foundry.drawing`/`now`, `foundry.gd:149-164`, called from `figure.gd:152-156` on every new drawing) | Commit: the first time each pose is shown if the idle-frame trickle has not reached it. Cut (13 to 18 ms): only if a pose is asked for before the worker has cut it: in a Round, a boss arriving in the first seconds, or any kind not in the warm list. **`warm()` ignores every call after the first while `_task >= 0`, and `_task` is only reset by `rest()`** (`foundry.gd:54-58`): one warm per Round; `figure.gd:91`'s `Foundry.warm()` with no kinds does nothing. |
| Half-eaten (`feast.gd:43-50` → `figure.gd:200-208`) | cut with the rest of the kind's poses (it is in each `*_meshes.gd` POSES) | `Foundry.now(drawn, "half_eaten")`: commit, or the whole cut if it was not cut | The moment the feast reaches half its meals. |
| Elites (`elites/foundry.gd`) | `Stage._of` → `Foundry.warm(kind)` when a person is worn (`elite_roster.gd:141-142`, `stage.gd:203-220`), idle and walk poses first | `PoseLookup` → `now()` (`elites/foundry.gd:159-169`): a full cut on the main thread for any pose asked before the worker reached it, **and a second, duplicate cut of a pose the worker is cutting at that moment** (`_make` only checks finished cuts) | The moment an Elite is worn: a person out of sight about 34 m from the Lead Rat, or one walking in from a street end (`elite_roster.gd:21-76`). The Stage asks for its first drawings (idle, walk) at once, before the worker can have cut them, so the first poses of every kind new to the Round are cut on the main thread, 13 to 18 ms each (by reading: the Elite fights below start profiling at 1.5 s, after them). The order of kinds is a deck shuffled from the world seed (`elite_roster.gd:80-90`), so the next kind is known long before. |
| The Wrath's sludge (`bosses/sludge.gd`) | `warm()` cuts the 13 drawings at Round setup (`plates.gd:98`, about 0.1 s on a worker) | `spawn()` → `_baked()` (`sludge.gd:54-56`) waits for that task, then `Cut.bake` (`colony_cut.gd:952-976`) makes the pose texture and two meshes, then the ink, the body pass, the MultiMesh and the split rim, all in the frame the Wrath is built (`wrath.gd:156-178`) | The Wrath's arrival, the same frame as `Copy.ink()` (`Foundry.now("wrath", "walk0")`, a commit). Measured below: the bake is 0.27 ms once the worker's cut is in, so this is not a hitch unless the Wrath is built within 0.1 s of setup. |
| The Church (`church/schedule.gd`) | the street cast cut on a worker at setup (`schedule.gd:104-120`); the Archangel 60 s before he lands | one pose a frame under `PrintBudget` (`_print(false)`), but `_print(true)` uploads **everything still waiting in one frame** when a fight spawns, a Ward precedes the first encounter, or the Archangel is announced (`schedule.gd:266, 399, 502`); if the Archangel's worker cut (`schedule.gd:358-361`) has not started, `_cut_angel()` cuts every Seraph drawing on the main thread (`schedule.gd:150-152`); and `_print(true)` first waits for the street cast's worker task if it is still running (`schedule.gd:137-141`) | The first Church encounter of a Round if it comes before the trickle is done; the Archangel's announcement if forced early (a developer spawn always). |

### Measured in fights

Playground fights (`--endless-probe --god --seed=43 --playground=<kind> --playground-no-intro --profile-1080`, debug build, rendered at 1920×1080 on the hidden desktop, uncapped). One run each because of the shared lock. These streets have no Crowd (`crowd=0`), so p50 (about 6.1 ms in every run) is the debug build's empty-street floor, and what a fight adds shows in p95 and p99 above it. Profiling from 0 s includes the playground's first frames; from 1.5 s leaves them out. Run ids are under `builds/test-runs/20261216-…`; extracts and logs are in `opus_notes/boss_*`.

| Fight (what it shows) | Moves | Rats | From | p50 | p95 | p99 | GPU p95 | Worst frame | Run |
|---|---|---|---|---|---|---|---|---|---|
| Charnel Abbot, round 4 (bone walls as barriers, lingering fire, houses smashed) | wall, bones, lantern, barrage, wall, bones | 600 | 0 s | 6.09 | 7.51 | 8.86 | 3.20 | 432.6 ms at 0.27 s | `175246-59584-c1b686dc` |
| Burning Rider, round 4 (moving fire fronts, trails) | gallop, ring, bale, barrage, gallop, ring | 600 | 1.5 s | 6.09 | 7.29 | 8.06 | 3.56 | **90.0 ms at 3.63 s**, 1.6 s into the first gallop | `180827-53604-6cc94d80` |
| Archangel, Church (1.5x attacks, new attacks, holy marks, fire bands) | sweep, fan, cross, rain, wheel, eyes, judge, field, tempest, cleave | 300 | 0 s | 6.10 | 7.56 | 8.65 | 3.45 | 407.7 ms at 0.27 s | `175703-59584-387ed7ab` |
| Wrath copy of the Rat King, with its sludge swarm | warn, rush, crush, fall, warn, rush | 300 | 0 s | 6.08 | 7.26 | 8.18 | 3.58 | 366.4 ms at 0.27 s | `180554-59584-98aa031f` |
| Manticore, Elite (spines, caltrops, pounce) | spines, pounce, spines, strike | 300 | 1.5 s | 6.07 | 7.80 | 9.19 | 3.22 | 18.2 ms at 23.1 s | `181031-53604-66fe09ce` |
| Net-caster, thrower (lasting nets, bolas, trawl) | net, bolas, trawl, net | 300 | 1.5 s | 6.10 | 7.27 | 8.72 | 3.23 | **82.6 ms at 2.12 s**, 0.09 s after the first net | `181341-53604-2cd4c35e` |
| Starving Bear, Elite (its rush; its death and gnawed halves with 600 rats feeding) | rush, death | 600 | 1.5 s | 6.06 | 7.23 | 8.14 | 3.22 | 18.3 ms at 5.58 s, 1.35 s after its death | `181738-25964-3affabc2` |

**Cut timings on the main thread** (`--playground-cuts`, best of three, cut + prepare + commit, run `181537-25964-da48d114`): the Wrath's tar copy is 7.1 to 7.9 ms a drawing (2,567 to 2,823 triangles; the first, `walk0`, 14.3 ms with its warm-up), its half-eaten drawing 13.8 ms (3,442 triangles), its signs 2.2 ms. **The sludge's bake on the main thread is 0.27 ms** once the worker's cut is in (`sludge_bake13`): the 0.1 s cut stays on the worker, so the sludge is not a hitch in a Round unless the Wrath is built within a tenth of a second of the Round's setup.

What the fights say:

- **No fight comes near the late street's cost.** With 300 to 600 rats the fights add 1.2 to 1.7 ms at p95 and 2 to 3 ms at p99 over the empty floor, in a debug build. Burning ground with 600 rats (Abbot, Rider) is no worse at p95 than a fight without it, which bounds F1 and F2 at about 1 to 3 ms in one frame in twenty. In a real fight these costs sit on top of the street's (the late street is 18 ms at p95), so they matter only once the plan has brought the street down.
- **The fights' hitches are most likely first drawings.** The Net-caster's 82.6 ms came 0.09 s after its first throw, and the Burning Rider's 90 ms in its first gallop: both are where `Foundry.drawing` makes a drawing on the main thread that the worker has not yet cut (the playground spawns the boss 0.02 s after setup, while the worker is still cutting; it cuts walks first and tokens and journeymen last). In a Round the worker has finished long before a boss arrives, so there it is a commit, not a cut; how long one commit takes is not measured, and a `HITCH` line would prove which drawing it was (§8).
- **Every playground's first frames cost 354 to 433 ms** (at 0.27 s, all four runs profiled from 0 s): the developer spawn's first drawings, the Church's whole edition and the Seraph cut (`_print(true)` → `_cut_angel()`), the Wrath's copy ink, and first-use pipelines, all together. A developer spawn is not a Round; the Round's own versions of these are in the table above.
- **Half-eaten feasts are a boss's, not an Elite's** (an Elite's death is the gnawed halves, `elites/stage.gd:381-459`: the Bear's worst frame, 18.3 ms, came 1.35 s after it fell). A boss's half-eaten drawing is cut on the worker with its other poses and committed in the idle-frame trickle during the fight, so in a Round it is usually made before the feast halves; on the main thread it costs 13.8 ms to cut (the Wrath copy's, above). The boss feast run was dropped to spare the shared lock.
- **GPU** p95 is 3.2 to 3.6 ms in every fight, the Church's included: the 1.5x Church patches and holy marks are not a GPU problem at this resolution.

### Fixes (lane B, named small changes in the bosses' folders)

1. **Foundry: warm per kind, not once per Round.** Let `warm(kinds)` queue kinds onto the running task (as the Elites' `_ask` does) and reset `_task` when the task completes, so a later warm is not dropped. Commit in the trickle in the order the fight will need them: the arriving kind's walk and first blows before anything else.
2. **Foundry and Elites: never cut a pose twice.** Track in-flight keys; when `now()` finds its key in flight on the worker, wait for that one cut (it is already running) instead of cutting it again, and when a pose is asked for while its kind is still being cut, move the asked pose to the front of the worker's queue. (Showing another drawing for the frames in between would change the look: §6.)
3. **Elites: warm the next kind before it is worn.** The kinds come from a deck shuffled from the world seed (`elite_roster.gd:80-90`): warm the deck's first kind at Round setup and, each time one is worn, the next one (peek at `elite_order` without drawing; the deck's own RNG is used by nothing else, so filling it earlier draws the same order). This is a named small change in `elite_roster.gd`. The worker then has minutes, not frames.
4. **Sludge: nothing to do.** The bake on the main thread is 0.27 ms and the cut stays on the worker; leave `Sludge.warm()`/`rest()` as they are.
5. **Church: no whole-edition upload.** Make `_print(true)` upload only what the spawning kind needs and leave the rest to the trickle; start the Archangel's cut on the worker as soon as the street cast's cut finishes, not 60 s before.
6. **Proof:** the boss review and `--wrath-check` pass; the `HITCH` lines (lane B step 0) show no main-thread cut, commit or bake over 4 ms in the forced fights above, except the first frame of a developer spawn.

### Fight costs that are not hitches

Read from the code, sized by counting; the fights above put an upper bound on them (their p99 less their p50).

- **Burning ground** (Charnel Abbot, Burning Rider, Gravedigger's fire, the brand's fire line): every 0.15 s `_step_fire` scans every Colony rat in GDScript (F1) and plays one flame burst per metre of every lit fire (F2). With 600 rats and three lit fires that is about 600 × (two native calls + three `danger_contains`) ≈ 2 to 4 ms, plus 40 to 60 `Vfx.play` calls ≈ 0.5 to 1 ms, in one tick every 0.15 s: about one frame in 20 at 144 fps, which is exactly where a p95 sits. The two burning fights (Charnel Abbot and Burning Rider, 600 rats) are no worse at p95 than the others (7.29 and 7.51 ms against 7.26 to 7.80), so the measured ceiling is lower than the count suggests: 1 to 3 ms in one frame in twenty.
- **Bone walls, graves and pens as barriers:** each change calls `Colony.set_dynamic_blockers` → `_refresh_dynamic_nav` (`colony.gd`), which restamps every owner's blockers into a clone of the nav grid and sends the whole grid to the sim, on the main thread, in the frame the wall rises or falls. Not measured (§8); a one-frame cost per wall, not a per-tick one.
- **Houses smashed by bosses:** `Squares.crush` runs every tick a boss walks (`exterminator.gd:283-288`) over the houses of the chunks within 7 m; `Squares.lane` scans every wall of the square once per lane strike. Both are short loops; a house falling is a one-off.
- **The Church at 1.5x, holy marks and joined fire bands:** every mark, lane, cone and round fire is a pooled `PlaneMesh` with its own `ShaderMaterial` (`church/light.gd`, up to 96), so each is one draw that cannot batch, drawn over its bounds plus 2.6 m and 10 m up the page. At 1.5x the patches cover 2.25 times the pixels: GPU fill, and the GPU has room. Measured: the Archangel's fight has GPU p95 3.45 ms, against 3.20 to 3.58 for the other fights.
- **The Wrath's sludge swarm** (up to 30): `Sludge.step` compares every pair at 12 Hz (about 900 pairs), well under 0.3 ms a step; one MultiMesh of up to 60 instances.
- **Lasting throws** (nets, chains, poison, vitriol, the Manticore's spines and caltrops, the Knight's spear strips, the Torchbearer's fire line): ground patches stepped once a tick (`elite_roster.gd:237` `step_ground`, the bosses' `fires`), each a containment test against the Lead Rat; their drawings come from the Foundries (the hitch table above).
- **Half-eaten feasts:** a feast keeps its meals as a `MultiMesh` per kept batch (`feast.gd`); the cost is the half-eaten drawing's commit (hitch table), not the feast.
- **Per-bite numbers and the Whip's lash** are in every late lap: the numbers are measured in §2 (1.4 / 1.8 ms at p95 / p99); the lash is a fragment-shader change (`shaders/vfx_area.gdshader`, `07901a68`) on the GPU, which is not the limit (late GPU p95 3.76 ms).

## 6. Needs approval

Ranked by gain at late lap 2 p95/p99. None of these is built or measured as a change; each gain is estimated from today's phases.

1. **A render thread (`thread_model = 2`), after its preconditions are met.** Expected p95 -3.5 to -4.5 ms, p99 -4.0 to -5.0 ms at late lap 2 on today's code (less after items 3 and 4: §3), and -2.5 to -3.0 ms in the street: the main thread's draw phase (4.3 ms on a tick, 5.1 to 5.8 ms on tail frames) would overlap the next frame's tick instead of following it, less 0.3 to 0.8 ms of command-queue and sync cost. No look change by design. It is the only item that gets late lap 2 to the 50 % target with room to spare. Lane B3 rejected it on evidence (`lane_b3_handover.md`, B4b): `_texture_2d_update` received an empty image 2 to 7 times a run, and none of 12 signatures matched, so the simulation's path depended on render timing. Preconditions, in order, before anyone measures it again: (a) find and fix the empty-image texture update (it points at a texture updated from an image that another thread has not filled yet); (b) make the lap harness's pacing independent of render signals, so that thread model 2 runs the same ticks; (c) show two thread-model-2 runs give the same four signatures; (d) then three and three laps and a census pixel comparison. Risk: anything in gameplay that reads render state (`get_image()` on a viewport texture, RenderingServer getters) stalls or races; (a) to (c) find those.
2. **Shadow max distance fitted to the view** (`district.gd:101`, 110 m today). Expected -0.2 to -0.4 ms of draw on every frame, against a ceiling of 0.67 ms for every shadow together (`--no-shadows`); fewer casters fall inside a box fitted to the view, so the shadow pass draws fewer of its 715 draws. It changes the look of every shadow (a tighter orthogonal shadow box gives denser shadow texels, so edges sharpen) and drops casters beyond the box, buildings included; the owner approved shadows off for small crowd figures only.
3. **Static scenery merged without the object terms**, if item 4's custom-channel route fails its pixel gate: the hatch's object-space scale and the per-object wash (`ink_surface_shared.gdshaderinc:93,157`) would become world-space or constant for merged props. Expected the same -0.6 to -1.5 ms as item 4, with a visible change in the hatching of small props.
4. **Fewer plague areas per tick** (`AREA_STEP`). Expected p95 -0.8 to -1.5 ms, p99 -1.5 to -2.5 ms (it does to the pulses what 4a does to hits, but by delaying whole areas). On the not-approved list; listed because it is the cheap way to cut the pulse tail if item 1 and 4a fall short.
5. **A stand-in drawing while a first pose is cut.** When a pose is asked for before the worker has cut it, show the nearest already-cut drawing of the same action for the frame or two until the worker delivers, instead of cutting on the main thread. Removes the 13 to 18 ms (and the 82 to 90 ms first-throw and first-gallop frames, if they are cuts) at the price of a pose held a frame or two late, rarely. Only if fixes 1 to 3 of §5 leave such frames.
6. Not recommended even if approved: **30 Hz physics** (each tick would carry twice the hits and deaths, so the tick frames, which are nearly all of p95 and all of p99, get worse), **`msaa_2d` off** (2D MSAA costs GPU fill on the HUD and overlay; the frame is CPU-bound, so it would gain nothing measurable), **12 Hz movement** for the crowd, prey or effects (movement is not where the tick goes: decisions plus movement of the Crowd are under 1.5 ms of a p95 tick), **Mobile renderer** (another renderer and another look, for a GPU that is not the limit), **`lod_bias` / Colony LOD** (the Colony's rats are 4 draw nodes; primitives are not the bottleneck), **shorter corpse keep** (bodies cost at landing, not while they lie: `bodies` is 0.00 ms a tick).

## 7. Work split for two Astra implementers

Two lanes, no shared files. Lane A owns native code and the simulation; lane B owns rendering, streaming, the harness and script outside the simulation. A file not listed belongs to neither: ask Opus. The bosses' folders are touched only by the named small changes below.

### Lane A: native and simulation (all C++, plus the GDScript hooks it needs)

**Files:** `native/**`, `bin/**`, `scripts/components/infection_component.gd`, `scripts/modes/endless/crowd.gd` and `crowd_*.gd`, `effects.gd`, `street_arms.gd`, `bodies.gd`, `breeds.gd`, `motes.gd`, `scripts/game/colony.gd`, `scripts/game/round_director.gd`, `scripts/ui/world_overlay.gd` (the numbers and the payout flights), `scripts/vfx/vfx_areas.gd` (the surge state only); named small change: `scripts/modes/endless/bosses/street_hunt.gd` (`_step_fire`'s rat pass, F1).

1. **Step 0, instrumentation (no behaviour change; signatures must stay equal):** per-hit sub-timers in `StreetStrikes` (number, struck, value, property traffic, schedule) behind its existing `measure` flag; the death counters of item 2; the Crowd tick split of item 7; a `numbers_hash` per lap (item 1's proof). Report one fixed late lap pair with them.
2. Item 1 (native number ring and the Crowd's two listeners), with item 3's overlay half in the same file (anchored marks moved, not re-recorded). Rebuild both DLLs; signatures, `numbers_hash`, census pixels equal.
3. Item 2 (deaths), guided by step 0.
4. Item 5 (the meter's hot fields native).
5. Item 7 (the Crowd's tail), guided by step 0.
6. F1 (fires' rat pass native) with the boss checks.

### Lane B: rendering, streaming and script

**Files:** `tests/rites_flow.gd`, `scripts/ui/**` except `world_overlay.gd`, `scripts/town/**`, `scripts/modes/endless/wide_street.gd`, `scripts/game/district.gd`, `scripts/modes/endless/round.gd`, `scripts/parchment_overlay.gd`, `scripts/modes/endless/plates.gd`, `print_budget.gd`, `street_figures.gd`, `scripts/world/**`, `scripts/vfx/vfx.gd`, `shaders/**`, `scripts/modes/endless/probe.gd`, `colony_cut.gd` (the sludge bake only); named small changes: `bosses/foundry.gd`, `bosses/figure.gd`, `bosses/sludge.gd`, `bosses/wrath.gd` (`Copy.ink` only), `elites/foundry.gd`, `elites/stage.gd`, `scripts/modes/endless/elite_roster.gd` (warming the next kind), `church/schedule.gd`, `church/light.gd`.

1. **Step 0, instrumentation:** `LAP_TOP` gains the per-frame component times (crowd, sim, effects, arms, breeds, prey, residents, stream) for every p99 frame; a counter in every per-frame `_process` lane B owns; a `HITCH` line from the boss probe for every main-thread cut, commit or bake over 4 ms, with its key (Foundry, Elites, Church `_print`, sludge); A/B runs of `--no-shadows`, `--no-hud`, `--no-torch-pools` and `--no-vfx`, one each, three only where a decision rests on one (the runner's lock is shared by four lanes).
2. Item 3, the HUD half (`HudMarks` split into blocks), behind the census pixel gate.
3. Item 6 (process: torch pools first), guided by step 0.
4. Item 4 (static scenery merged with the object terms kept), behind the census pixel gate.
5. The hitches of §5.
6. If the owner approves the render thread: its preconditions (a) and (b) of §6, then the measurement.

Both lanes measure with the fixed presets (`laps_late_fixed`, `laps_street_fixed`) three and three, alternating, and quote medians with spread; boss items also with `perf_run.ps1 boss_<kind>` and the playground runs of §5.

## 8. What could not be measured, and what would measure it

- **Which system the unattributed tail callbacks belong to** (late 2 rank 1: 9.7 ms unnamed). Probe: per-frame component times in `LAP_TOP` (lane B step 0).
- **Where a death's 230 µs goes**, and **where a hit's 12.5 µs goes** beyond the numbers' measured share. Probe: lane A step 0 sub-timers.
- **The Crowd's tick tail** (3.80 ms at p95 against 1.5 ms named). Probe: lane A step 0 split.
- **About 1.0 ms of each idle frame's process nodes.** Probe: a counter per `_process` (both lanes, step 0). A debug-build script profiler would also do it, but it needs a debugger session the runner does not have.
- **The draw phase's split** between culling, shadow pass, canvas, sync and buffer uploads. Godot 4.6 release builds have no per-pass CPU timers; the A/B flags bound it from outside. An engine build with a frame profiler (Tracy) would split it properly; the A/B runs are the practical answer.
- **Fights on a fixed cadence.** The playground runs only in a debug build and uncapped (vsync off, `probe.gd:614-615`), so a tick's cost lands on a varying number of frames; its numbers cannot be compared with the packed fixed laps directly, and it has no per-system counters. Probe: a fixed-cadence fight lap in `rites_flow.gd` (lane B) that forces one named boss into the late street and reports `LAP_*` lines with a signature.
- **Hitches in a real Round** (the first Elite of each kind, the Wrath arriving, the first Church encounter). Probe: the `HITCH` lines in a long `--endless-probe` street run with Perks and a forced Wrath.
- **What one drawing's commit costs** (`Knife.commit`, the ArrayMesh and its upload) apart from its cut. Probe: the `HITCH` lines split into cut and commit.
- **The fires' rat pass and flame bursts** (F1, F2) and **the nav refresh when a bone wall, grave or pen rises or falls** (`colony.gd` `_refresh_dynamic_nav`: every owner's blockers restamped and the whole grid sent to the sim on the main thread). Probe: two counters, `fire_rats_us` and `nav_refresh_us`, printed by the boss probe as p95/max.
- **The render thread's effect**, until its preconditions are met (§6).
