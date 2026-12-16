# Round 4 Elites · lane E · 16 December 2026

Uncommitted in gods-fb4e. This is the behaviour pass. All takes use existing drawings. Opus still owns the final art and merge.

## Rules and decisions

- The Bear keeps the fourth deck slot, Brood preference, size, speed, Infection gain and cap. The Manticore keeps the fifth slot and Glutton preference. The ordinary and Anointed rewards still use the same wear and death code. The retired Midwife had no named Trophy, Perk or card. The roster picks the first eligible Perk in the family or the first available Perk. If a separate name is wanted, I suggest **The Starving Bear’s Claw**. No reward text added.
- I followed the brief’s distance choices where the ledger says “in turn”. At 3.5 m or closer the Bear mauls after 0.80 s, otherwise it rushes after 0.72 s. Its paws hit a 2.2 m radius 1.5 m ahead. The charge crosses a 5 × 1.9 m lane in 0.42 s, catching each slice as it passes and jolting at the bite. One Lead Rat wound per rush. No carpenters. A Bear free to walk takes one meal from a Crowd Corpse within 1.5 m and loses 1.5 s, including a pause on its attack clock. I recommend keeping it hungry. Taking a meal already denies the Colony food, and the pause rewards leading it across a corpse. Healing would also give an Elite a Cleanse.
- At up to 4.5 m the Manticore warns for 1.15 s and leaps 4 m in 0.42 s, rising 1.9 m, then hits a 1.6 m radius. From farther out it warns for 1.20 s and shoots five 8 m lanes 15° apart. The extended acquisition distance lets it use Spines. Each flies at 14 m/s, half-width 0.28 m, then leaves a 0.9 m radius patch for 10 s. A patch can wound again after invulnerability ends.
- The Knight still alternates with the arc and wall. I treated each strip as a spear-length 3 × 0.7 m rectangle, ending where the body arrives. The first hits at 0.80 s, the second is aimed from its tip at 0.40 s and hits at 1.20 s. Each hit starts a 0.16 s lunge. The recoil fills the gap. A sidestep or reversal changes the final displacement. In a straight open run it is 6 m. New charges and spine lanes shorten at obstructions. Beta 3 point 11 exempts Elites from smashing houses. The existing four-meal Elite and five-meal Anointed falls are unchanged.
- Hurl warns for 1 s with the old 1.5 m impact and a perpendicular 5 × 1.2 m line. Aim follows travel, or the throw direction against a stationary rat. The first 2 m light at landing and the brand rolls the last 3 m in 0.45 s. The line expires 8 s from landing. A continuous crossing wounds once. A later entry can wound again. The old 2.5 s Hurl follow-through remains. At aim, the roster tests the new line with all existing lines against NavField’s pocket check, tries both sides, then warns the sweep if none fits. At landing it checks again. If the rat has stepped onto the proposed line or the layout would now trap it, only the warned impact lands.
- Cerberus keeps three straight jaw shots. His existing hellfire tokens include a cut tail. The detached torch particles are gone from flight and burst. An Anointed hound borrowing Hurl spits one hellfire token from the middle jaw, and uses hellfire for the roll, line and borrowed sweep. The reverse mix holds the wearer’s flared idle pose and launches the three shots from a common estimated mouth point. The Torchbearer still holds his own basket there. No basket swing launches the volley.

## Files

Paths below are relative to scripts/modes/endless/ unless rooted at the repository.

| File | Reason |
|---|---|
| elites.gd | Deck keys, range choice, eating, marks, flight, impacts, movement, timed second aim and all fire paths. |
| elite_roster.gd | Own landed marks across wearers, preserve kill attribution beyond death, cap the street, test escape and advance the roll. |
| elites/play.gd | Replacement keys, draw6 block, temporary pose and token lookups, borrowed attack rules. |
| elites/stage.gd | Drop sack socket and ring clock, restart the second thrust pose, lift the leap and batch the burning ground. |
| elites/anoint.gd | Carry over the two glory sizes under the new keys. |
| elites/playground_elites.gd | Multiple moves per kind, probe spacing and a real Crowd Corpse for Eat. |
| elites/midwife_meshes.gd, elites/midwife_meshes.gd.uid, elites/miller_meshes.gd, elites/miller_meshes.gd.uid | Remove retired figures and their sidecars. |
| bosses/portraits.gd | Re-key existing HUD heads only. |
| bosses/token_meshes.gd, bosses/marks.gd | Remove both sack tokens, their scales, preloads and obsolete placement note. |
| slayer.gd | Resolve the new causes and show the two names after death. |
| finds_film.gd, street_study.gd | Wear the Manticore in place of the old fifth slot. |
| rat_burst_film.gd | Stage the Adults on the pounce and photograph the landing. |
| tests/boss_review.gd (repo root) | Exercise the real marks, two edges, travel and recovery clocks, re-aim, late entry, expiry, meal and both fire mixes. |
| docs/testing.md (repo root) | Current keys, forced moves and example takes. |
| docs/work/gods/fb4e_handover.md (repo root) | This record. |

### Outside my files

| File | Narrow change |
|---|---|
| rites.gd | Tick the street hazards once per unpaused Elite step, including after a wearer dies. Show “The Starving Bear” in the arrival toast. |
| bosses/foundry.gd | Drop sack special cases and pass the brand and hellfire through the existing thrown-token visibility settings. |
| scripts/vfx/vfx_recipes.gd (repo root) | Remove only the torch-particle loop from the hellfire burst. Keep the flash, stones, dust and ink ring. |

## BORROW

The table is in elites/play.gd. Change the two KINDS preloads, STRIKE entries and rows between the draw6 markers when switching to the new cuts. Replace BORROW references in pose, anointed, the projectile and ground code and boss review. Keep the old FALLBACK for unrelated kinds.

| Requested | Existing |
|---|---|
| Bear and Manticore bodies, gather, walks, idles, flinch, falls and dead | Houndmaster, corresponding poses |
| rear0, rear1 | hold2, hold3 |
| slam, slam1, slam_after0, slam_after1 | snap, shrink0, coil0, coil1 |
| crouch0, crouch1 for both | snarl0, snarl1 |
| rush0, rush1, rush2, bite, bite_after | bare0, bare1, bare2, snap, point |
| eat0, eat1 | shrink0, shrink1 |
| tail_cock0, tail_cock1, tail_whip, tail_after | breathe0, breathe1, spit, point |
| leap, land, land_after0, land_after1 | lunge, snap, coil0, coil1 |
| thrust_recoil, thrust2 | thrust_couch, thrust |
| spine, caltrop, roll | splinter, snapped, torch_brand |
| Other existing resources | Charge lane, DangerZone circle, blaze0–2 for the Torchbearer, hellfire0–2 for the hound. Portrait paths retain the previous occupants’ cuts. |

## Art needed

- **Starving Bear** beside the Lead Rat and Crowd. Wild and starved, no chain. Current head clearance is 4.90 m local × 1.14. Confirm the final height and the 1.5 glory scale. Maul warns with gather, rear0, rear1, then both paws down in slam, slam1, slam_after0, slam_after1. Rush warns with crouch0, crouch1, runs through rush0, rush1, rush2, ends in bite and recovers in bite_after. Eat needs head-down eat0, eat1 over a corpse within 1.5 m.
- **Manticore** beside the same Crowd. Current clearance is 5.15 m local × 1.12 with glory scale 1.5. Lion, human face, three rows of teeth, scorpion tail. Spines needs gather, tail_cock0, tail_cock1, tail_whip at release with the tail socket (currently 3.8 m over the feet), then tail_after. Pounce needs crouch0, crouch1, leap and open-mouthed land, land_after0, land_after1. The stage supplies the rise.
- Both need idle0–1, walk0–3, flinch, fall0–3 and dead, with Anointed glory and flare support on living poses. Replace both HUD heads and stamps in the existing 96 × 92 portrait box. Check with the elite beside ordinary people and the Lead Rat at near and crowded views.
- A readable flying spine about 1 m long inside each 0.56 m lane and a stuck caltrop patch 1.8 m across for ten seconds. Keep five separate 60° fan lanes with endpoint circles.
- **Knight** at existing 1.12 scale. Keep thrust_couch, thrust_hold0, thrust_hold1. Match the first travelling thrust, thrust_recoil with weight forward, thrust2, thrust_over and thrust_back to the two 3 m lunges. Thin spear strip 3 × 0.7 m, legible when both are present. Preserve the wall and arc.
- **Torchbearer** at existing 1.14 scale. Keep the existing hurl rows. A rolling brand that reads against the Lead Rat, a 3 m roll and a joined 5 × 1.2 m enemy-fire line with a matching warning. Check the right edge at the end of the roll.
- **Cerberus** at existing 1.12 scale. A separate enemy-fire tail and burst flecks for the 1.7 m fireball if desired, without a torch. A jaw-fired rolling coal and matching ground hellfire for the borrowed Hurl. Anointed wearers need mouth sockets and a flared breath/release with the hands still, especially the Torchbearer with the basket lowered. Verify at the 1 m flight width and the 1.48 m burst radius.

## Costs and risks

- Bear approach scans at most 144 pooled meal slots every 0.12 s. A blocked endpoint costs up to seven extra visibility queries. Line placement tries at most four layouts and checks again on landing. No navigation flood per frame.
- Five projectiles at most in one fan. Each uses the existing lane and circle nodes and one rendered token. Flight sweeps use native lane and paired-cap calls. Landed caps are ten patches and three lines across the whole street, oldest first. Patches share one native circle batch per occupied physics step and each fire line uses one native lane call when followers exist. The stage draws at most fifteen pooled line placements. The borrowed hound ground uses up to three lazy 16-slot pools. No node per follower, no new audio, no native changes. These bounds describe the work per step. I did not measure frame times.
- Temporary meshes, HUD heads and sockets cannot establish final art acceptance. Forced takes hold the Lead Rat invulnerable and empty the Colony. The real damage and follower deaths are checked in boss review. No human input or crowded performance pass. Historical ledgers and the glossary’s retired entries retain their original names.

## Checks

Godot 4.6.3 through pwsh -NoProfile and tests/run_tests.ps1, one job at a time, LockWaitSeconds 600. Pre-existing imported cache and debug native DLL. Runner times below include waiting for other lanes. All listed passes exited 0. Read builds/test-runs/20261216-<ID>-*/endless/godot.log or run_checks/stdout.log for the quick suite.

| Route | Checks | Runner seconds | ID |
|---|---:|---:|---|
| run_checks | 138 | 80.73 | 115953 |
| --endless-check --seed=43 | 358 | 97.88 | 120202 |
| same with --boss-review | 572 | 43.78 | 120116 |
| --first-night=0 --first-night-check | 61 | 117.87 | 120341 |
| --town-check | 29 | 51.41 | 120541 |
| --rites-check --beasts-check | 19 | 31.56 | 120633 |
| --rites-check --wrath-check | 72 | 51.37 | 120706 |

The first run_checks reported 138 successes but the runner correctly failed the job on the Windows root certificate store error. Subsequent invocations used the common brief’s Git CA override in a worktree-only override.cfg removed after each invocation. The first boss review exposed two setup errors. I let the Bear’s 0.12 s scan come due on an isolated body and left the Lead Rat at its initial position for Hurl. Teleporting it to the centre of the new line had correctly vetoed ignition. The review now checks the late entry and expiry separately. It also checks the enemy flame particle count through both mixes.

## Rendered evidence

Files in builds/fb4e/ are local, ignored by git. Each stem has an MP4, a sampled JPG contact sheet and a log. The hidden desktop runner used -Rendered -FixedFps -Resolution 1280x720, with --endless-probe --god --rats=0 --seed=43 --playground-no-intro --playground-frame=16. The films stop at the indicated --frames count. All exited 0. Frame numbers are zero-based. The runner IDs locate the original logs under builds/test-runs/ as above.

| Stem | --playground | --playground-moves | Frames | Seconds / ID | Observed |
|---|---|---|---:|---|---|
| bear | bear | rush,eat,maul | 275 | 39.86 / 114957 | Rush mark at 33 and body crossing at 61. The Bear stops over the corpse at 132. Paws mark at 213 and fall around 237. |
| manticore | manticore | spines,pounce | 250 | 47.53 / 121030 | Five lanes at 50, spines in flight at 72, five stuck props clear of the rat at 212. The body rises over the marked landing at 220 and comes down by 226. |
| knight | knight | thrust | 132 | 50.80 / 115117 | One strip at 41, both at 53. Body moves at 57, recoils at 66, lunges at 69 and passes the rat by 75. |
| cerberus | houndmaster | fire | 115 | 64.55 / 115316 | Three jaw paths at 40, shots at 56–66 and three bursts by 79. |
| anointed-cerberus | houndmaster:torchbearer | fire,hurl | 270 | 65.25 / 120922 | Triple at 56–63. Single jaw shot at 211–221 rolls into a row of hellfire by 248. |
| anointed-torchbearer | torchbearer:houndmaster | hurl,fire | 306 | 63.91 / 121306 | Own throw first. Review the borrowed fire at 235–276. The shots start together at face height and spread to three marks. The earlier brand is rolling at 61–68. |
| torchbearer | torchbearer | hurl | 120 | 79.98 / 120801 | Landing circle and line together at 48. Brand rolls from 58 to 70. Full line at 76. |

The initial rendered checks revealed that the warning printer hid child tokens after landing, and the borrowed Hurl was hard to see by the Lead Rat. The final Manticore, Torchbearer and Anointed Cerberus takes above show the corrected paths. All seven encodes were checked for dimensions, 30 fps and frame count before the raw frames were removed.

Two additional headless playground runs reached PLAYGROUND PASS at 40.02 s of simulated time with no strangers, finds or Area clock advance. Both used the same probe options and --limit=40.

- 121119, 57.95 s, exit 0. knight:butcher took strike,chop,thrust,strike,bite,death in order.
- 121220, 42.63 s, exit 0. houndmaster:manticore took jaws,strike,fire,bite,death. The Manticore chose Pounce on its turn.

## Wiring round

16 December 2026, gods-fb4e at bae72268. Opus merged the behaviour pass as 4670b056 and supplied draw6’s drawings. This section supersedes the temporary Elite mappings and prop costs above. The original films and logs remain available for comparison.

### Files

Paths are relative to `scripts/modes/endless/` unless rooted at the repository.

| File | Change |
|---|---|
| `elites/play.gd` | Removed both substitution tables. Regular and flared poses use each kind’s own drawings. The new generic rows now cover other kinds’ moves on an Anointed, including the Manticore’s tail warning. |
| `elites.gd` | Both thrusts set the spear flag before Charge marks the lane and sets warning priority. The stage and damage sweep share the projectile position. The ordinary airborne brand still uses `torch_brand`. Cerberus uses hellfire. |
| `elite_roster.gd` | Landed spines no longer create token nodes. On landing, release the ordinary thrown token. Only the hound carries its hellfire token along the advancing end of the line. |
| `elites/stage.gd` | Register both prop pools. Face each spine along its flight at 1.8×. Keep each patch variant fixed to its zone. Place the rolling brand at the growing end at 12 fps. Mirror alternate patches 0.62 m apart and cycle the three prints at 8 fps. Shrink the fire in eight steps over its last second. |
| `docs/work/gods/fb4e_handover.md` | Recorded this round’s evidence and art review. |

### Outside my files

- `scripts/modes/endless/round.gd` clears the two new prop caches with the other street meshes.
- `tests/boss_review.gd` requires every row of all eight kinds to name real poses and checks both priority spear marks at 0.35 m half-width.

The last timestamp in a recovery row also sets standing rest. I kept draw6’s drawings and their transitions, and restored the reviewed rests of 1.5 s for Rush, 1.2 s for Maul, 1.8 s for Spines and 1.6 s for Pounce. Rush switches to `bite` at the start of recovery, on arrival. No changes to warnings, damage footprints, gallery, shaders or mesh sources.

### Cost

Eleven new MultiMesh pools reserve 184 slots in total. The spine pool has 24, the three caltrop pools 16 each, the four brand pools 4 each and the three fire pools 32 each. Each fan makes up to five flight placements. The street can show ten caltrop patches, three rolling brands and 24 fire patches at once. Each hound line uses five existing hellfire placements. No per-spine or per-caltrop art node. Physics still owns the marks and expiry clocks. These are counts, without a frame-time benchmark.

### Rendered takes

Use `builds/fb4e/wiring/` for this round. Each stem has a 1280 × 720, 30 fps MP4, a JPG contact sheet and the runner log. Frames start at zero. The same hidden desktop settings as above used `-Rendered -FixedFps -Resolution 1280x720` and `--endless-probe --god --rats=0 --seed=43 --playground-no-intro --playground-frame=16 --limit=40`. The two longer scripts add a walk so the camera stays on the hazards until they clear. The takes exercise actual fights with an invulnerable Lead Rat and an empty Colony. Boss review checks damage, followers and lifetimes separately.

| Stem | Playground | Moves | Frames | Seconds / ID | What to look for |
|---|---|---|---:|---|---|
| bear | bear | rush,eat,maul | 275 | 61.24 / 131314 | Crouch at 45, gallop at 60, bite at 68 and head down for the meal from 132 through 176. It rears at 221 and brings its paws down at 237. |
| manticore | manticore | spines,pounce,walk=8 | 402 | 58.71 / 131026 | Five lanes at 51, tail at 61 and five live spines at 72. Five patches from 79. Airborne at 220 and down on the circle at 225. Patches visible at 378 and gone at 379. |
| knight | knight | thrust | 132 | 44.51 / 131228 | First spear at 41. At 54 the first is in enemy ink while the second is filling. Lunge at 57, recoil at 66, second spear in enemy ink at 67 and second lunge at 69. The body passes the rat. |
| torchbearer | torchbearer | hurl,walk=10 | 320 | 84.27 / 131843 | Line and landing circle at 51. The brand lands at 57 and rolls through 70. Full line at 76, shrinking at 281, last flecks at 296 and clear at 297. |
| anointed-cerberus | houndmaster:torchbearer | fire,hurl | 270 | 63.33 / 131418 | Three jaw shots at 55–62 and three bursts by 78. One jaw shot at 213, rolling hellfire at 231 and a line of hellfire at 247. No brand or torch flame. |
| anointed-torchbearer | torchbearer:houndmaster | hurl,fire | 306 | 74.38 / 132009 | Own brand at 46 and roll at 60–67. The basket stays still as the three hellfires leave face height at 249 and separate by 258. |
| cerberus | houndmaster | fire | 115 | 45.48 / 132126 | Three jaw paths at 40, the three fires at 55–69 and three bursts by 75. |

### Art notes for Opus

- In `manticore-release.jpg` (63, 66, 69, 72, 76, 80), the fan included in `tail_whip` reaches ahead of the live projectiles. When the tail comes back the body briefly hides them, then they emerge at the face. The live spines track the actual hit positions. Consider cutting the fan out of that pose or pulling it back. The top of the cocked tail and part of the leap leave the frame at this close zoom.
- Bear frames 68–72 show the extended muzzle well beyond the end of the lane. The body reaches the warned end and the bite pose starts there. The Lead Rat overlaps the snout during the meal in this setup. Check the reach of the head before changing any damage.
- `knight-strips.jpg` (41, 50, 54, 57, 67, 69) shows the spear prints on the production Charge lanes. The shield covers the near end of the first strip. The second point and guard are visible before the first lunge. The thrust drawing angles down the page from the horizontal strip.
- `torchbearer-roll.jpg` (51, 58, 61, 65, 68, 76, 281, 296, 297) shows the handoff, roll and fade. Compare `torchbearer-first` (59.97 s / 131127, same settings and 320 frames) at the original width. I kept 1.3× across the road because the initial patches looked thin inside the 1.2 m mark. The printed boundary stays full size until expiry. Near the Lead Rat, diagonal hatching breaks up the near part of the fire and the impact partly obscures the rolling stick. Check the pool material’s Lead Rat window if the tongues should remain solid there.
- The playground still labels the hound “The Houndmaster” and “The Anointed Houndmaster”. I left those existing names in place.

### Checks

Godot 4.6.3, `pwsh -NoProfile` and `tests/run_tests.ps1 -LockWaitSeconds 600`, one job at a time with the same temporary Git CA override and isolated data as above. All films and checks exited 0. Seconds include lock waits. Check logs are under `builds/test-runs/20261216-<ID>-*/`. All Endless checks used `--endless-check --seed=43`.

| Route | Checks | Runner seconds | ID |
|---|---:|---:|---|
| run_checks | 138 | 41.36 | 130903 |
| --boss-review | 570 | 38.45 | 130946 |
| Endless | 358 | 61.61 | 131523 |
| --first-night=0 --first-night-check | 61 | 69.58 | 131626 |
| --rites-check --beasts-check | 19 | 55.57 | 131738 |
| run_checks after widening | 138 | 17.87 | 132213 |
| --boss-review after widening | 570 | 267.00 | 132232 |

Verified each frame count before clearing the raw frames. All eight encodes match the logged totals and play at 1280 × 720, 30 fps. The Elite files and their review have no substitution table left. The separate Exterminator mappings belong to lane X and draw7. The temporary override and capture scripts are gone. No commit.
