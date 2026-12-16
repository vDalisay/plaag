# The Church and the Bell · round 4 · lane C

16 December 2026 · `gods-fb4c` · uncommitted for Opus

## What changed in play

The five Church fights use 1.5 times the previous attack dimensions. Widths stored as half-widths or half-angles grow at the source, as do the reaches, lane lengths and holes. The new attacks use the requested final dimensions. The Square, the places where the figures stand, the width of angular exits and the locations of objectives still belong to the fight. The Cherub's perimeter and the Inquisitor's contracting seal stay on those boundaries, with wider bands. Enlarged attacks can extend beyond a seal. A rat outside it can now be caught where a mark extends past the line.

| Foe | Rotation and effect |
|---|---|
| Reliquary | Every fourth street turn can open Sunburst within 18 m. Alternate sealed candle volleys fan out from the shrine. Twelve fixed rays, 18 × 1.2 m, warn for 1.8 s and burn for 1 s. The open wedges widen with distance. |
| Inquisitor | Auto-da-fe takes every fourth street turn. The sealed fight waits for a pause in the chains and other blows and holds the next haul until the stakes finish. Ten circles of radius 0.78 m warn for 1.8 s around the rat's position, then contract from radius 7 to 2 m over 3 s. Neighbouring edges start about 2.77 m apart and meet at about 2.52 m from the centre. |
| Bell | Toll, counter, Knell, the end of the Run, Great Toll, Ward, sealed strikes and the Archangel's Bell shade all trigger the same three bands. Each toll locks its own direction. One 0.65 s warning covers the 60° path. The bands travel at 9 m/s, 1.4 m deep, 0.35 s apart, to an outer radius of 14 m. There is 1.75 m of clear ground between them. The gapped toll remains. |
| Cherub | The Wheel takes the second of every three pattern turns without advancing the face order. A 1.9 s lane warning precedes a 20 m roll at 5 m/s. Only the annulus from radius 0.95 to 1.75 m hurts. The hole is safe at the current position of the moving wheel. |
| Archangel | Seven Seals is the third turn in each of the first three plans. Every 0.45 s a fresh prediction looks 0.55 s ahead and keeps the full 2.2 m circle inside the seal. Each gets the phase's full warning and a 0.32 s fall. The last phase still uses the shades. |

### Bell diagnosis

The old Run held the bell at −1.05 through the charge. The Ward can suspend the very step that would wind the bell back, and the sealed echo and returning toll can strike after the ringer's original animation. The Run now rocks by distance. The pop and decay follow the actual strike clock. Interruptions clear the swing, held previews and queued counter. A house falls under the cart and the Run continues to the end of the lane.

Existing scale and cart movement give a 1.25× swell, a short hold and a snap back by 0.2 s, subject to reduced motion. Nine existing printed fissures last 6 s at 2.25 m intervals. The existing collapse burst alternates between the front wheels. The flat crack and scorch decals were hard to see on the playground paving even with nine active decals. The final take uses the same printed crack as the other charges.

### Warning changes

Base seconds before existing haste rules. Other warnings keep their lengths. Wider lanes need more time to sidestep, moving targets need a longer locked interval, and closing wings need enough time to walk from the far edge.

| Fight | Previous → current |
|---|---|
| Reliquary | Blaze 1.3 → 1.8, heave 1.4 → 1.7, both sealed arm tells 1.9 → 2.3, candle flare 1.85 → 2.2 |
| Inquisitor | Cross 1.25 → 1.55, verdict 1.4 → 1.7, chain lock 0.42 → 0.65. Sealed chains 1.45/1.3/1 → 1.7/1.55/1.25, crosses and trenches 1.9 → 2.2 |
| Bell | Wind 1.7 → 2, heave 1.8 → 2.1, counter 1.15 → 1.4. Sealed first wind 1.9 → 2.2, echo 1.85 → 2.15, outward 1.95 → 2.25, inward 2 → 2.3 |
| Cherub | Roar 1.55 → 2.25, stoop and name locks 0.55 → 1.1, Dart 1.9 → 2.2, return 0.8 → 1.1, Ways 1.6 → 1.9, sweep 1.9 → 2.3, spent 1.7 → 2.1 |
| Archangel | Sweep adds 0.5, recall 1.05 → 1.35, Cleave 1.8 → 2.1, wheel 1.6 → 2, eyes 1.8/1.5 → 2.1/1.8, eyeline 1.6 → 1.9, field 2.6 → 3.4. Close 2 → 3.2 with a floor of five sixths of the Square radius divided by current top speed plus 0.4 s |

## Files and ownership

Under `scripts/modes/endless/church/` the files have the following roles.

| Files | Reason |
|---|---|
| `encounter.gd` | Common size factor, Sunburst, stakes, arcs, street damage and cleanup, shared Bell pop curve and fall flash. |
| `sealed_fight.gd` | Carry the same timed shapes through the sealed blow, Shield, follower ceiling and interruption rules. Scale the lull pulse for Church fights. |
| `light.gd`, `printed_mark.gd` | Mark Church patches with `holy`, including print-only danger zones. Set the pooled material's white uniform to `Cast.K_BONE`. |
| `great_blow.gd`, `schedule.gd` | Grow the Great Blow and house query together. Enlarge and flag the Archangel's arrival warning. |
| `reliquary.gd`, `reliquary_sealed.gd` | Sunburst, arm apertures, rays, Hand, Set Down, candle circles, hits and timings. |
| `inquisitor.gd`, `inquisitor_sealed.gd` | Stakes, crosses, chain lanes, pyres, trenches and lattice. Grow the lattice spacing with the arms so the enlarged refuge circles fit. Allow fewer cells in a contracting Square. |
| `bell.gd`, `bell_sealed.gd` | Ring and lane dimensions, timing, swing recovery, arcs, jolt, scale, wheel effects and interruption handling. Cart Run is a street move. |
| `cherub_sealed.gd` | The Wheel and the enlarged face patterns. The rim is one band. Each continuous stretch of furrow has a moving front and tail. The sweep has two continuous spans split by its deliberate safe gap. The original ground furrows remain. |
| `archangel.gd` | Seals, wing and feather footprints, eyes, shelters, beam, arrival, shade attacks, hit tests and warnings. Returning light starts farther out, picks up its planted feather and leaves the enlarged refuge clear. |
| `playground_church.gd` | Select `sunburst`, `stakes`, `wheel` and `seals` in the playground. Every Bell turn already rings. |

### Outside my files

| Path | Reason |
|---|---|
| `scripts/modes/endless/bosses/ward.gd` | Church Ward and bearer objective ring sizes and flags. Reconcile this shared file with lane X. |
| `scripts/modes/endless/bosses/ward_cast.gd` | Church-only scaling for Ward shapes, matching hit and house queries, and the Bell strike callback. Check shared hunks when merging. |
| `shaders/church/light.gdshader` | The default white uniform becomes bone `#f4e6c3`. Only its two descriptive comments also change. The material assignment in `light.gd` covers reuse. |
| `scripts/modes/endless/check_flow.gd` | Exercise expanded endpoints, gaps, warning times and the joined Cherub perimeter in the real flow. |
| `scripts/modes/endless/check_areas.gd` | Check the continuous rim and sample open ground at the 44 former flame positions. |
| `tests/boss_review.gd` | Original dimensions and warning floors, real turn and pose checks, new inside/outside cases, closure, ordered seals and Bell recovery. |
| `docs/work/gods/fb4c_handover.md` | This review record. |

## Verification

The final runs used Godot 4.6.3 through the isolated PowerShell runner, one job at a time. Each job used a temporary Git CA bundle override because the Windows certificate store failed here. It was removed after each job. IDs below are the time component of the local test-run directories.

| Route | Result | ID |
|---|---|---|
| `run_checks` | 138 passed | 123146 |
| `--endless-check --seed=43` | 358 passed | 123056 |
| `--endless-check --boss-review` | 554 passed | 123029 |
| `--endless-check --church-check` | 6 passed | 123148 |
| `--endless-check --area=abbey --church-check` | 6 passed | 123206 |
| `--endless-check --first-night=0 --first-night-check` | 61 passed | 123221 |
| `git diff --check` | Clean | |

The additional Countryside `--areas-check --area=countryside --seed=43` passed the Cherub seal check with 34 of 44 samples on open ground. The route finished with two failures in 54 checks, both Forsworn. The second saltire check reported false and the haul total was eight where the check expected three. I repeated it against the starting revision `68f2a4ea` in a temporary project under this worktree, verifying the restored files against their Git blobs. Both failures reproduced there. See `areas-current.txt` and `areas-base.txt` in the evidence directory. I left those unrelated assertions and the Forsworn fight alone.

### Safe ground

An additional seed-43 Town run (123008) exercised 46 pattern cases on the real actors. The temporary driver sampled unblocked points on a 2 m grid at least 2 m inside the seal, 30 times per simulated second while blows were live. All cases had safe ground at every sample. `safe.txt` records the minimum counts, including all three Archangel plans, beam, all four Cherub faces, the return dash, Wheel, exhausted stab, overlapping tolls with arcs, both sizes of lattice, arms with flares and the new attacks. Close had the smallest fraction at 45/223. Its central aisle is one third of the Square radius across. Wheel with eyes left 139/223. The Cherub's smallest count was 188/277 during Roar. The contracting lattice left 76/88 at its smallest tested radius.

This samples geometry on one layout. It cannot certify every path from every start, every combination of concurrent foes or player reaction time. The review checks cover the new attack boundaries, early and late stake gaps, the rolling hole, the order and timing of seven independent targets, and representative old dimensions and warning floors. Dynamic marks also use the same dimensions for the patches and damage tests. There is no pixel-by-pixel comparison of every mark.

### Rendered evidence

Local, ignored files under `builds/fb4c/`. The runner used the hidden desktop, fixed frame rate and 1280 × 720 output. Start with the sheets, then look at the individual stills in `town/`, `abbey/` and `cart/`. Their names carry the shot order. The Town and Abbey directories include the clocks and swing readings in `takes.txt`.

| Evidence | What to look for |
|---|---|
| `before.jpg`, `scars.jpg`, `cart/` | Playground Run before the fix and final normal-speed Run after it. The cracks and alternating dust are clearest in 85–93. The later frames show the separate bands moving away. |
| `bell-run.jpg`, `counter.jpg`, `interruptions.jpg`, `town/bell-*` | A real house falls at 10.48 m. Three Runs, Knells and tolls, including the counter on the third toll. Shots 086–090 interrupt a Run with a Ward. Shots 091–093 interrupt one with a lethal hit and the split. Both reset swing to zero. |
| `great-toll.jpg`, `abbey/bell-*` | Three fresh Great Tolls, each with a full charge, strike, pop, arcs and recovery. The earlier attempts during post-shrug grace did not cast and are excluded. Street rest readings in the successful cycles were below 0.01 radians in magnitude. |
| `bell-sealed.jpg`, `town/bell_end-*` | Four first-Ward strikes including the echo, then six second-Ward strikes in three pairs. Both sequences ended at zero swing. |
| `reliquary.jpg`, `sealed.jpg` | Street Sunburst and Blaze, sealed arms and Sunburst, sealed crosses and stakes, the rolling Wheel and Roar. |
| `auto-and-sweep.jpg`, `abbey-seals.jpg` | Street Auto-da-fe closing, the joined sweep, Seven Seals following a moving rat and the opening between the wings. |

The playground ran in game time. For the selected Town and Abbey stills, temporary capture drivers chose turns in the real Church check, advanced the actors in 1/60 s steps and rendered selected instants. These are staged takes. The final set has 225 full-size stills and 11 contact sheets. The drivers and safety probe remain with the evidence for review. Their temporary hook was removed from the game. Early takes predate final hit-boundary refinements and the final wheel dust and crack choice. Use `scars.jpg` for the final Run effects.

## Costs and risks

- Sunburst takes 12 Light patches, the stakes 10, each toll 3, Wheel 2 while warned and one live. Seven Seals opens seven in succession. A counter or inward toll can overlap an earlier set of arcs. These use the existing 96-slot Light pool. Each cast keeps its directions and patch references. There is no new per-rat node, mesh, sound, native change or save field.
- Sunburst tests at most 12 lanes per candidate, stakes 10 short distances and arcs three radial intervals after the angle test. Street damage samples every 0.1 s, every 0.05 s for arcs. Sealed blows retain their own damage cadence and limits. The Wheel checks each step. House tests use the lane swept by each flying feather, a local check when an eye opens, and expanded searches for long strokes. Those searches can visit more lots while a Square is sealed. The Run adds nine fissures and nine pooled dust bursts per full charge.
- The Cherub replaces 44 separate perimeter placements with one live band. A furrow reserves a warning and a fire patch per uninterrupted span, sorted once when cast. The sword keeps its central hole, safe band and 0.12 s trail. Both hit tests and the two Light cones use the blade width at each span's midpoint. This changes the edge slightly compared with a constant-width blade near the ends.
- A rectangle scaled on both axes covers 2.25 times the area before clipping, and large offscreen arms can overlap. These are geometry and pool counts. I did not measure a frame-time budget. Watch overdraw, overlap with an echo, and how early the stake gaps read with a packed Colony. Check the delay to the next face and overlapping hazards at higher pilgrimage counts in play.

## Art needed

Opus owns all drawing. The current takes use existing figures, poses, Light patches and printed marks. No new mesh, pose, particle recipe or substitute art was drawn here.

- Brighten the five figures, Cherub and Archangel first. Keep the black mass and cut faces, feathers, robes and wings with roughly 35–45% bone planes at the existing figure sizes. The street and sealed poses share this need.
- Use `Light.Patch.holy` and the print-only zones' `holy` metadata to distinguish these marks. Cut rays around a bare-page centre, leaving the warning outline and dangerous extent legible. The white clamp is already in place. The existing poured body and enemy-coloured cuts remain for the art pass. No white, glow or alpha.
- **Sunburst** uses the shrine opening and blaze poses. Cut twelve straight 18 × 1.2 m rays, clear all the way to their tips. Leave the 30° intervals open between them.
- **Auto-da-fe** uses the existing read, raise and strike poses. Ten upright burning stakes each need a clear radius-0.78 m footprint. Keep the separate circles and their narrowing exits readable as they close from 7 to 2 m.
- **Toll arcs** use the existing haul, drop and hanging poses. Give the three separate 60° sound fronts a clean leading edge, 1.4 m depth and open ground between fronts. The maximum outer radius is 14 m. The existing transform supplies the pop and jolt. No additional pop drawings are required.
- **The Wheel** currently uses the standing or walking Cherub. A gathering and releasing pose can point down the marked 20 m lane. Cut a single rolling ring 3.5 m across, 0.8 m thick, with a clear 1.9 m opening. For the rest of the Cherub, cut joined sheets of bone flame with a black rim at the live band edges. The perimeter is 1.35 m thick and furrows are 3.15 m across. Preserve the plough gaps and the 4.8 m clear band in the sweep.
- **Seven Seals** uses the existing call and hit poses. Give each radius-2.2 m warning a separate pillar and falling beat. Keep the next warnings visible as the earlier pillars land.
- Inspect the enlarged fine edges at play zoom, especially the 165 m feather lanes, 330 m Cleave, long trenches, thin candle and ringer rings, and the far side of the great toll. The stock ink edges can look thin beside the wider bodies. The lamp and fire passes should leave the centres, wheel hole and safe aisles readable.
