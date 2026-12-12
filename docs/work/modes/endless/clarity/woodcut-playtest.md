---
type: handoff
title: Woodcut and combat follow-up
description: Second December playtest list for Black Death and checks in the separate checkout.
---

# Black Death · second playtest

[Compare the game captures](woodcut/window.html) · [Menu art and flight drawings](../../../ui/menus/title-oak.md) · [Previous feedback](playtest.md) · [Earlier list](README.md#the-18-interrupted-requests)

## Swarm spacing and the Rat King

[Interactive comparison](spacing/index.html) · [Matched film](spacing/comparison.mp4) · [Straight run](spacing/line.jpg) · [Unlock](spacing/crowning.mp4) · [Blood detail](spacing/blood.gif) · [Animal models and attacks](animals.md)

Four runs of Town seed 43 used the same route, camera, 96 Adults and directional input. Spawning, incidental attacks and the Area clock were held for the comparison. The Lead Rat ran 24 units east, ran south for 1.8 seconds and stopped. Each clip uses every second frame of a fixed 30 fps run. The HUD includes the Lead Rat. The table gives the median of each follower’s distance to its nearest other follower at 4.2, 5 and 8.3 seconds in world units.

| Follow behaviour | Straight | Turn | Stop | Steam launch option | Run |
|---|---:|---:|---:|---|---|
| Current in the film | 0.56 | 0.56 | 0.60 | `-- --swarm=current` | `6599d75d` |
| Trail | 0.68 | 0.67 | 0.61 | `-- --swarm=trail` | `bbf8c7b7` |
| Fan | 0.80 | 0.76 | 0.74 | `-- --swarm=fan` | `2ccdd85b` |
| Elastic | 0.66 | 0.65 | 0.73 | Empty | `09f9c8e4` |

The owner selected Elastic after viewing this comparison. It is now the default. Current in the recording means the earlier quiet file. The three alternatives to that file change how the existing native solver spaces and steers followers. They do not change saved runs. Trail leaves a longer line and its tail briefly runs off the fixed view. Fan can occupy most of the street. Elastic tightens after a quiet straight stretch and widens on a turn, at a stop or in combat. Try it first. Spacing can change who gets caught in an attack. This comparison measures no combat advantage or late-game frame rate.

For the Rat King, granting the giant growth threshold in Town triggered the real Awakening and returned control after the tear. The shared print now gathers blood in two corners, holds each run by a thin thread, then releases a bead and a smaller follower under gravity. Seed 43 at 1920 × 1080 (`0cdb26a3`) produced 46 captured drawings. At 1280 × 800 with reduced motion (`4b6db5f4`) the title stayed clear and the animated blood was absent. Both runs ended unpaused. Other Abominations use this same print.

## Branching veins at the edges

[Two bites in motion](woodcut/feeding-pulse.gif) · [1080p](woodcut/feeding-veins.jpg) · [Reduced motion](woodcut/feeding-veins-reduced.jpg) · [401 rats](woodcut/feeding-swarm.jpg)

Ordinary meals now show curved, branching vessels in the dark margins. One side fills a drawing before the other, alternating with each bite. The pressure moves from the root to the tips over four drawings. Reduced motion keeps the two main vessels small and omits the pressure wave. The effect stays within the outer 12.4% on each side, even at maximum stretch. The hot path draws at most four cached shapes and two partial red overlays.

In the first 720p cut the top branch met the claw icon. Lowering its starting point left a gap. In the revised 1080p Town run `237b16e1` on seed 43, a cat, pigeon and pig showed the veins, a Knight brought the jaws, then another pigeon returned to veins. The final cat used reduced motion. All 21 checks passed. The one-second crop shows 30 consecutive frames with the art stepped at 12 drawings per second. The 720p Town run `e7362e0c` added 400 rats before the Lead Rat fed on a pig. The sides and crown remained distinct. This was a visual check with a staged swarm. It does not measure late-game performance.

## Earlier meal size and movement pass

[Cat](woodcut/quick-meal.jpg) · [Knight](woodcut/elite-meal.jpg)

Standing over ordinary prey darkens the edges of the page and pulls thin cracks in from the sides. The jaw, lunge and heavy hit belong to Elite or boss remains. A body can feed the Colony several times without being an Elite. The game still uses the original meal counts and breeding rules. Enemies that leave no edible body still leave none.

In the 1280 by 720 Town run `9f921e17`, the Lead Rat ate from a cat, pigeon, pig, Knight and another pigeon. The last pigeon returned to the thin cracks. The camera intensity settled at 0.18 on ordinary prey and reached 0.977 on the Knight. The run also checked the Clear Street bonus and its reset.

The fresh Lead Rat moved at 6.0 units per second under full directional input both immediately after combat and after two quiet seconds. Checks used seed 43 in the First Night (`53fdfa26`), Town (`9f921e17`), Harbour (`a9ce7ae0`), Pits (`ba61cac0`), Countryside (`47e78120`) and Abbey (`20aa8c5d`). A short probe that quit during the first lesson reported an open resource on exit. Repeating the movement check within the full First Night through the Gatewarden passed all 63 checks and exited cleanly.

The automatic 35% quiet run and 20% large meal boost are gone. Clear Street still adds 12% per stack after two quiet seconds. The Nest, Perks and movement abilities can change the pace.

## What to check in play

- Windowed mode. Look for the same spare cuts as the in-game plates along all four edges. Try the three caption controls and drag the window.
- Walk under a tree. Branches cover the Lead Rat, its red and bone outlines and hurt flash. The crown still shows.
- Before the first bite, find the Drunkard asleep by the cart. Watch the breathing, hit reaction and handoff to a meal.
- Cross the Shire and walk the street. The light should follow steadily as the camera moves.
- Keep a Colony in reach of a miniboss, then try pulling it out before impact. Retreat from the Fumigator’s cloud and come back when it clears.
- Look for yellow edges on ground pickups at normal play zoom.
- Inspect the main menu’s tree, hanging man, moon, Carrion flight and the church with a single bell on the left.

## What changed

### Window and title

The native Windows frame uses black margins, dry cuts along the edges, the three-point crown, a short Georgia title and three unboxed controls. The red field appears on hover over Close. The interactive preview places a Windows border capture around separate viewport stills because the hidden desktop returns a blank GPU client surface through GDI. Fullscreen keeps the screen to itself.

The left church now carries the only bell. A cross, rose window and lancets connect the tower to the nave. A brighter moon sits behind the hanging figure and a branching oak. The birds have new wing drawings and glides. See the [title handoff](../../../ui/menus/title-oak.md) for stills and flight poses.

### Sight lines and the tutorial

The coat, mask, both line weights and the hurt and shield flashes now respect foreground depth. The last two use a small bias over the coat so it cannot hide its own flashes. The existing HUD crown and optional Colony counter stay visible. The Shire light holds a fixed radius, carries its irregular edge with it and follows with a short ease. The in-game lantern follows the rat’s feet independently of the animation tick. Combat and collision use the actual position.

The fallen pose starts at the character’s feet. The old angle and placement carried the sleeper into the hedge, away from the bite target. He now lies across the clear lane. A single living drawing breathes and twitches independently of the corpse pool. Its chest stays on the bite point when the pale corpse takes over. The camera keeps 1.1 m of margin at the wall. A narrow strip of plain ground remains visible there. The preview outside the tutorial road may lay ground paper but cannot schedule a street.

Scraps, Finds and settled Blight motes use yellow edges. The bright rim goes away when a mote flies. Trophy and reward boards gain the edge when ready to collect. The yellow sits below danger warnings.

### Fighting a crowd

- The Fumigator alternates a single pot, a stationary cloud and a double pot. The 5.8 m cloud warns for 1.65 seconds, lasts 4.2 seconds and leaves 2.25 seconds of exposed recovery. The first lethal pulse comes 0.2 seconds after release, then every 0.65 seconds. The Lead Rat uses the existing smoke grace and damage interval. A Ward, relocation or death clears the cloud. The normal drifting plumes still wound gradually.
- The Doctor follows the second throw in his cycle with another fully marked dose. His purge now matches its warning. The Catcher swings farther and the Executioner sweeps a wider arc.
- Elite wearers resist more Infection, approach faster and take 14% less time between attacks. The Miller winds up again for a wider second hit. The Knight keeps his raised shield dangerous. The Sexton, Midwife and Houndmaster strike where their help arrives. The Butcher, Torchbearer and Leper cover wider ground.
- The simulation checks circles, overlapping trails and arcs in a single native pass. It gathers stable IDs before removing rats so a follower in two marks dies only once and death effects keep the existing order. The Lead Rat and followers in the funnel are outside this calculation.

## Evidence

Runs use isolated settings, dummy audio, Godot 4.6.3 and seed 43. The short staging controls for individual attacks and camera positions were removed after capturing the evidence.

| Run | Observation |
|---|---|
| `c4c600bd` | Windows returned the expected drag, left sizing edge and corner hits. The caption controls maximized, restored, minimized and closed the window. Fullscreen returned to windowed mode. |
| `48166113` | The rendered First Night passed 61 checks from the tree through the Gatewarden. [The sleeper](woodcut/sleeper.jpg) was visible before the first of four bites. [The meal](woodcut/meal.jpg) is a separate staged shot from `52a0692f`. |
| `65ae6991` | At 720p the shield flashed bone in the open and disappeared under the tree. The wound flashed red. With 0.1 m motion per physics step over 115 steps, peak measured lamp lag was 0.23 m. |
| `6076c4c8` | In a staged open Pits square, 37 of 37 followers survived the warning, 17 were alive after release and 16 remained after retreat. A six-health follower pinned inside died and one pinned outside survived. The circle cleared at recovery. The Lead Rat was invulnerable for this staging. |
| `34c4e1e4` | 21 targeted checks passed using eight live Elite fights with followers inside and outside the marks, the Miller’s second blow, shield re-entry and the Doctor’s two throws. |
| `01011eb8`, `d5559998`, `d002d079` | 138 quick checks, 295 Endless checks and 30 Pits checks passed. The shield depth bias and narrower tutorial camera margin were then checked in the focused render above. |

## Local Windows package

Package `921c4c99` contains both new shaders. The title test `0999e02b` used the release executable and extension with the benchmark override omitted. The three player files in `builds/black-death-woodcut` have matching hashes. The executable and pack share the player-facing base name `Black Death - Rise of the Rat King`. Keep the library beside them. This package has not been uploaded to Steam.

For reproduction, use the isolated runner as described in the [testing guide](../../../../testing.md). The rendered First Night uses `--endless-check --first-night=0 --first-night-check --first-night-film --seed=43`. The Pits flow uses `--endless-check --area=pits --pits-hunt-check --seed=43`. To reproduce the cloud in play, stay close enough to draw the first pot, then pull the Colony out of the next circular warning. For the Elite marks, lead the nearest Adult back into the Knight’s held arc and compare with a rat outside the shield. The second Miller circle should reach beyond the first one.

## Performance remains open

The moving 1080p street test used the release library, Rat Wheel, Wave, Miasma, Lash and Runner. Both versions ran while several unrelated Godot jobs were active. The tool isolated their data and windows but CPU load varied. The population and distance travelled also vary. These numbers cannot establish a speedup or a clean-machine frame rate.

| Build and run | Lap averages in fps | Frame time at p95 in ms | Followers at lap end |
|---|---|---|---|
| Woodcut `11756244` | 25.89 / 30.38 | 80.90 / 50.56 | 1009 / 991 |
| Previous `c14785fb` | 24.55 / 12.13 | 70.00 / 132.05 | 959 / 1014 |
| Woodcut `3b2de272` | 31.23 / 29.90 | 49.96 / 51.14 | 1052 / 1014 |

The repeat reached 4.78 and 5.18 ms at p95 for GPU time. Frames that included physics reached 49.96 and 51.14 ms. All measured frames exceeded 8.33 ms. The 120 fps goal remains unmet. The comparison needs an idle machine before drawing conclusions about the changes.
