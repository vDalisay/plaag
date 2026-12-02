# Plaag FX and animation review

Godot 4.6.3, Windows Forward+, RTX 3070, 1920 × 1080. The frames were judged at the gameplay camera. The paired close-ups crop that same render. Work is uncommitted on `horde` at `9b0e7e9`.

## Chimneys and vents

The original pale hook repeated across both chimneys and tiny torches. The new billboard draws a seeded patch of ash-coloured hatching. The top travels farther downwind than the foot, the plume broadens as it rises, and gaps eat through the strokes. A fixed MultiMesh supplies the variation, with a half-size live pool in Reduced, including chunk rounds. The shader cuts out the spaces between strokes, antialiases the edges and fades the last third of life. It needs no disk texture. The Prospect collectible still uses its original three-frame atlas.

![Before and after at the same chimneys and vents](plumes.jpg)

![Six consecutive samples of a seed-43 chimney](smoke_motion.jpg)

Full seed-43 Prospect frames at four seconds. The mode still draws its own status strip with the supplied capture flags. [Before](before_smoke.png) · [After](after_smoke.png)

## Contact, death and feeding

| Beat | What the player sees |
| --- | --- |
| Bite | A tapered ink cut points along the attack. A shorter pale fang distinguishes the Lead Rat. A narrow jet breaks into droplets and the victim recoils. The brief victim flash follows Reduce Motion. |
| Human death | The person staggers into a half-second fall. The initial plague spatter leaves the torso visible. Dust and fragments kick out when the body lands, then the existing flies settle around it. |
| Feeding | Native rats plant their feet, dip their shoulders and pull back on staggered drawings. The Lead Rat turns towards its meal. The corpse contracts with actual feeding progress, kicks sideways, sheds short strips and dark droplets, and leaves a darker spreading stain. |
| Gorge completion | The last meal reveals the skeleton and its tool. The page edge and camera ease in more gently during feeding. A 35 ms slowdown and one small shake punctuate a built-up gorge. Reduce Motion suppresses the feeding zoom. |
| Lead Rat hurt and death | Hurt gives a brief ink impact with an open, broken rim. Reduced Motion keeps the Lead Rat visible during invulnerability and suppresses the hit flash and marker pop. Death retains the immediate ink splat used when the round pauses. |

One ordinary corpse supplies one meal. The rendering reads the longest live feeding progress for that specific corpse. A rat's packed colour alpha carries its stride weight or feeding pose through the existing opaque MultiMesh. The simulation owns the positions, meal, damage and birth decisions.

![Lead bite, scraps, rupture and boss-break grid at two delays](strikes.jpg)

![Stagger and landing on the same actor rig](fall_detail.jpg)

![Three followers feeding on an outdoor corpse](feed_detail.jpg)

![Feeding in the busier street beside the well](feeding.jpg)

## Buildings, abilities and other effects

| Beat | Change |
| --- | --- |
| House fall | One end of the batched house settles over 230 ms and rebounds slightly. Plaster falls at that eave, dust slips along the ground, and a smaller plague burst appears above the ridge. The door cross and roof X follow the settled building. A nearby collapse gives a directional camera bump. The deformation sits under the cutaway pivot. |
| Hide and Raid | Short threshold scratches and dust follow the direction of travel. Entering Hide and dispatching raiders pull inward. Leaving Hide throws dust out. Eave shivers use scaled time and reuse the house. |
| Surge and scraps | A brief low dust kick marks the press before the reach ring opens. A collected scrap gets a small ink glint. |
| Bosses | The Rat-catcher braces sideways for a sweep. Heavy sweeps, slams, incense throws and cane lunges shift weight back before the existing strike key. Break has a sharp ink centre and a spaced red spray. The defeat bloom leaves gaps. Break and defeat slowdowns last 55 and 75 ms. |
| Weapons, infection, births and ambient ground FX | Shared tapered strokes give broom straw, trap teeth impacts, stars and plaster chips a fine end. Shared puffs have a lower, uneven profile in dust, coughs, herb smoke and landing effects. Existing attack ranges, telegraphs, HUD numbers, payouts, flame tongues, flies and ground-mark pools retain their roles. |

![Foundation settling and the plague cross being drawn](collapse.jpg)

![Sweep and lunge at three points in their wind-ups](windups.jpg)

![Threshold and collection captures](door_and_pickup.jpg)

## Motion at game zoom

The swarm run still uses its 16 VAT drawings. Stride amplitude falls with speed and stops at rest. The shader samples the scaled scene clock. Townsfolk scale their walk and run playback with ground speed, and fleeing adds forward lean and alternating lifted shoulders. The rig stepper carries fractional time forward for a stable 12 Hz cadence. Off-camera looping gaits can rest while actions continue to advance. The authored attack clips, strike times and movement remain gameplay-owned.

The open street gives a clearer read on the skeleton and the body becoming smaller. A crowd around the well can still cover the corpse, individual scraps and the glint. On pale ground, the oldest smoke strokes are faint. The house fall reads primarily as the ridge dropping at one end. The roof X remains the clearest persistent marker from overhead.

## Verification

- Captured the original grid, seed-43 Prospect scene and three 40-follower District bot frames before production edits. Repeated the same scene, flags and delays after editing. Bot choices, model variants and particle seeds can vary between launches. The colony started with 40 followers plus the Lead Rat. The final 15-second bot capture recorded three births and three Surges.
- Staged a fatal infection, colony feeding, the last meal, the fall of an occupied house and both boss wind-ups through the real District components. The final eight-follower sequence reached zero meals, recorded the house dead, sent the Raid and collected the scrap. A second sequence held the victim rig fixed and added three followers after the fall. It recorded active feeders and the one-to-zero meal transition. Control sequences used the original gameplay sources, original extension and the same imported game assets.
- Built both native DLLs with `native/build.ps1`. The first link could not write the system temp directory. The rebuild with a writable temp directory succeeded for debug and release.
- The documented headless quick suite ran two assertions with zero failures in 152 ms. The strict runner exited 1 in 0.51 s because the engine logged a Windows root-certificate-store error on startup. The same error appeared in the original and updated renders. The directed capture sessions also logged an ObjectDB leak warning on exit on both versions. One supplemental control capture also failed during kit allocation and was recaptured in the isolated control project.
- Reduced FX with Reduce Motion ran the existing VFX carousel through all 41 registered kinds, then looped. The rendered process exited 0. The full-screen status UI, town dressing and ground were outside the edit set. No assets required an import.
- Every engine invocation used the 4.6.3 executable, Dummy audio and a fresh private data directory under `builds/test-runs`. Rendered runs were serialized and windowed. `git diff --check` passed.

| Capture at 1920 × 1080 | Before | After |
| --- | --- | --- |
| District FX grid, 2.10 s | [Grid](before_grid.png) | [Grid](after_grid.png) |
| Focused recipes, 2.08 s | [Impact](before_impact.png) | [Impact](after_impact.png) |
| Focused recipes, 2.25 s | [Settle](before_settle.png) | [Settle](after_settle.png) |
| Bot, 5 s | [Street](before_swarm1.png) | [Street](after_swarm1.png) |
| Bot, 9 s | [Street](before_swarm2.png) | [Street](after_swarm2.png) |
| Bot, 15 s | [Street](before_swarm3.png) | [Street](after_swarm3.png) |

## Performance

The contract runs used the District with `--perf --fill --start-colony=40`, HUD visible, VSync off, 1920 × 1080, seed 43. Each row pairs the original checkout and final build under the same flags. The game reported FPS every two seconds over a 17-second round segment. The table gives the median and range of all eight counter readings. The last column also shows the range after the first reading.

| District | Before FPS, median (range) | After FPS, median (range) | After FPS, remaining seven readings |
| --- | --- | --- | --- |
| Market Square / Slums | 215.5 (176–240) | 210 (95–226) | 175–226 |
| Merchant | 266 (204–276) | 255.5 (135–271) | 237–271 |

The first final Slums reading was 95 FPS. The strict 120 FPS floor was missed in that sample. Host load varied substantially. Earlier nine-second, HUD-hidden baselines ranged from 70–97 FPS in Slums and 84–191 in Merchant. With GPU timing enabled, the final build recorded median FPS readings of 195.5 and 230, with viewport GPU medians of 1.42 and 1.26 ms respectively. The timing runs support a comparison of this checkout on this machine, with considerable run-to-run variation.

A separate Full FX run combined the moving bot, filled Slums, 40 starting followers and the VFX carousel. It played all 41 kinds, recorded five births, one maturation and four Surges, and exited 0. Sampled FX update time was 0.06–0.17 ms, median 0.09 ms. FPS readings ranged from 165 to 334. That run hid the HUD.

Market Square / Slums. [Control log](../../../../builds/test-runs/fx-control-perf_slums-fj0on4dv/output.log) · [Final log](../../../../builds/test-runs/fx-contract-perf_slums-pdkvocup/output.log).

Merchant. [Control log](../../../../builds/test-runs/fx-control-perf_merchant-svhqrice/output.log) · [Final log](../../../../builds/test-runs/fx-contract-perf_merchant-hq1tb4iv/output.log).

[Full active FX log](../../../../builds/test-runs/fx-signed-fulltest-bbldne8q/output.log) · [Reduced FX log](../../../../builds/test-runs/fx-release-test-qfriqfvl/output.log) · [Headless runner summary](../../../../builds/test-runs/20261202-002639-29356-f9b449f2/summary.txt) · [Headless engine log](../../../../builds/test-runs/20261202-002639-29356-f9b449f2/run_checks/godot.log)

## Files touched

| Area | Files |
| --- | --- |
| Chimneys | `scripts/world/chimney_smoke.gd`, `shaders/ink/smoke_wisp.gdshader` |
| Pooled effects | `scripts/vfx/vfx_meshes.gd`, `scripts/vfx/vfx_recipes.gd` |
| Street actors, abilities and feel | Under `scripts/game/` — `character_model.gd`, `colony.gd`, `exterminator.gd`, `follow_camera.gd`, `game_feel.gd`, `house.gd`, `lead_rat.gd`, `scrap.gd`, `townsperson.gd` |
| Posing | `scripts/style/ink_style.gd`, `shaders/swarm_rat_vat.gdshader` |
| Native render inputs | Under `native/src/` — `colony_sim.cpp`, `colony_sim.h`, `colony_step.cpp`, `render_pack.cpp`, `render_pack.h`, `sim_core.h` |
| Rebuilt binaries | `bin/plaag_native.windows.template_debug.x86_64.dll`, `bin/plaag_native.windows.template_release.x86_64.dll` |
| Evidence | This report and its linked frames and contact sheets in `docs/work/look/fx/` |
