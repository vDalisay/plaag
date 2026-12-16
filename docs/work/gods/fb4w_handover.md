# Wrath and the throws, round 4, lane W

16 December 2026 · gods-fb4w · base bae72268 (E, X and C merged) · uncommitted

## What plays

The copy wears the existing boss star and uses the Lead Rat's own meshes at 1.5 times its scale. It has the same Infection fight, ordinary turns, third turn, warnings, contact geometry, 1.6875 base hit, exposed rests, fall and eight meals. The Round still owns withdrawal, sleep, return, Trophies and the Wyrm's Egg and three Bones. The copy hands its last pose to the feast. No friendly attack runs on its behalf.

The pack starts at 12 plus four per highest **held** Ring from this Patron, including sleeping cards, capped at 30. Today's highest Ring is IV so a full pack has 28. It follows at heel and hunts the nearest outdoor follower or Lead within 8 m. A bite takes one follower wound or half a Lead wound every 1.2 s per attacker, subject to normal protection. A Swipe, including its return cut, takes one of one or two hits from each sludge rat in the cut. They pay nothing. Defeat or departure clears the pack and releases the Swipe listener.

| Thrower | Flight and ground |
| --- | --- |
| Fumigator | One pot or two in depth, 2.5 m apart. Circles of radius 2.2 m drift at 0.36 m/s for 8 s. The Master follows with a 1.65 s Bellows tell, 9 m and 50° total. Each caught centre travels 8 m over 1.5 s toward the locked Lead position, then resumes drifting. Quicker exposure during the push lets a passing cloud hurt. Four pot slots. Ward takes priority and uses the existing breakable pots and longer plumes. Fumigate and Jet stay separate. |
| Doctor | One heavy flask, a repeat with a fresh warning on his double turn, or four staggered snapshots 0.46 s apart in the Barrage. The impact keeps its reach. Up to four 2 m vitriol pools last 6 s, pulse every 0.75 s and leave 70% walking speed. |
| Catcher | Five traps on a bowed front, 2.8 m apart, radius 1.7 m. A trap snaps once on contact or expires at 10 s. The separate bait lob keeps its lure and 0.8 s arming delay and can also snap on the Lead. |
| Net-Caster | Two opposing pairs 0.55 s apart around an open middle. Four 2.45 m nets for 6 s. Adults and Pups entering later are held too. Lead walking speed is 60% inside. A missed ordinary weighted cast also lies in wait. A loaded cast still hauls to water and can be bitten through, as required by the Harbour fight. Trawl and Ward retain their own rules. |
| Quarantine Master | Four posts, 3 m apart across the path 2.8 m beyond the target. A 9 m chain with open ends uses the pen's physical and navigation walls for 10 s. The existing limit of two non-Ward structures is shared with pens. Biting a post breaks the row. At impact a row too near the Lead or failing the pocket check falls without raising a wall. It never relocates to an unmarked line. |

Persistent throws expire on the hunter's clock. Defeat clears them and a full set replaces its oldest member. Overlapping slows take the stronger one. Leaps and special movement retain their own rules.

## Files

Paths below are relative to scripts/modes/endless/ except where noted.

- bosses/wrath.gd replaces the ten standing forms, times the borrowed poses and retains the powers and attack paths.
- bosses/sludge.gd owns the pack, hunt, contact, Swipe response and single Adult batch. bosses/sludge.gd.uid and bosses/throw_site.gd.uid are their Godot resource identities.
- bosses/fumigator.gd owns moving poison, Bellows, wind and Ward separation.
- doctor.gd replaces the flask fire with vitriol and lands the blow.
- bosses/catcher.gd arms traps and extends bait to the Lead.
- bosses/net_caster.gd leaves tangles and preserves successful hauls.
- bosses/quarantine_master.gd builds and checks the fence through existing chain and post lifetimes.

### Outside my files

- bosses/barrage.gd dispatches these four thrown Barrages to their owners. Posts and net weights now travel from the thrower. Captures replace the generic area kill for traps and nets.
- bosses/hunt.gd and bosses/throw_site.gd keep the landed circles alive across turns, retire them on defeat and reuse existing Light marks and tokens.
- lead_rat.gd samples active slows at the feet. scripts/components/bite_component.gd emits both Swipe rectangles, including a cut that found no townsfolk.
- native/src/sim_core.h holds active net circles. native/src/colony_sim.h and native/src/colony_sim.cpp register and retire by instance ID. native/src/colony_step.cpp holds outdoor rats before they move, Bite or Feed. Both tracked bin/plaag_native.windows.template_debug.x86_64.dll and bin/plaag_native.windows.template_release.x86_64.dll were rebuilt with native/build.ps1. Rebuild on integration.
- elites/play.gd restores four recovery durations from lane E after the drawing merge. The last timestamp in each row also controls play through Elites._recover. Bear Rush 1.5 s, Maul 1.2 s, Manticore Pounce 1.6 s, Spines 1.8 s. The two default rows follow their named moves. Kept the merged pose sequence and every Elite test and warning.
- check_flow.gd checks the Doctor's own marked pool, radius, duration and slow in place of the old fire group.
- playground.gd accepts bellows. check_pits_hunt.gd measures actual circle displacement in place of growth of a stationary lane, retaining poison, recovery and Ward coverage.
- tests/boss_review.gd checks both turns, the copy's poses, real Swipes and the landings. tests/rites_flow.gd checks swarm removal in the existing ten defeat transactions.
- docs/work/gods/fb4w_handover.md is this record. Local rendered evidence is in builds/fb4w/.

## Wrath expectations

The Rites flow never asserted a drawing. All existing sleep, withdrawal, return, Trophy and Egg expectations remain. It now also checks the pack after the lethal Bite settles. The isolated boss review clears each pack with two real Swipes before measuring the attack alone.

| Boss review | Change from the old body |
| --- | --- |
| Great Crow | A diving lunge replaces the fold, then slam and gather replace flare and mantle. |
| Bone Wyrm | Lunge opens both gouts in place of gape. |
| Pale Rider | Lunge opens the ride and continues round the one-second circuit in place of the inward strike and ride. |
| Black Mother | No pose expectation changed. The ring still closes. |
| Rat Wheel | Slam at the three contacts and roll in the air replace squash and rise. Keep the 1.2 m height and 0.3 s spacing. |
| Rat King | No pose expectation changed. Check the same landing. |
| Great Bubo | Slam replaces the pulse at contact and lunge replaces drawing in during flight. The sores still land and clear. |
| Maw King | Slam replaces the numbered pounce and bellow drawings. |
| Living Tide | Lunge replaces both breaking and reversing crests. The missed lane must still reverse. |
| Drowned God | Keep both numbered limb contacts unchanged. |

## Name audit

Searched scripts, data, tests and film tools. No player or film string with the retired name was present. art_film.gd uses the internal key only. abominations.gd already gives the correct title, verified on the rendered boss bar. The only prose hit in scripts was a historical mesh comment. builds/tools_pits/pass_film.py was absent from this worktree. Check that external card table before cutting the combined film.

## Checks and evidence

Godot 4.6.3 ran one isolated tests/run_tests.ps1 job at a time with -LockWaitSeconds 600. Every Endless route builds on --endless-check --seed=43. Both Windows native builds completed. Timings include lock waits and are unsuitable as performance measurements.

| Route | Checks passed | Run suffix |
| --- | ---: | --- |
| run_checks | 138 | 75bdf7e4 |
| --endless-check --seed=43 | 358 | 2747c1ed |
| --boss-review | 613 | 08b3599f |
| --rites-check --wrath-check | 82 | d2ba594c |
| --area=pits --pits-hunt-check | 42 | 6b69fb51 |
| --area=harbour --harbour-hunt-check | 38 | 79c84638 |
| --town-check | 29 | ae4c6cce |
| --first-night=0 --first-night-check | 61 | d3c80f5c |
| --boss-review --throw-check --film-check | 25 | 03c5f0dd |

All ten special attacks registered exactly 1.6875 damage in isolation. Their warning floors are 1.6 s for Stoop from the Sun and Ring, 1.5 s for Spatter, Crush, Wide and Reap, 1.35 s for Undertow, Bellow and Bound, and 1.2 s for Sweep. The review also covers the ordinary contact, a dodge, both Swipes, single-use traps on both kinds of victim, late net entry, movement inside and outside, poison drift and damage during the shove, rejected fence placement and expiry. Harbour separately checks the closed pocket.

The first full review caught the four recovery mismatches above. The first seed run still looked for fire. The first pack check ran before the queued Bite settled, so it now observes the result after the existing wait. Windows rejected the default certificate store. The documented temporary override.cfg pointing to Git's CA bundle worked for game jobs. The extra editor import (95fbc529) generated the two UIDs and finished scanning, but the runner marked it failed on the Windows root store error even with the override.

### Rendered takes

Local only, under builds/fb4w/. All game captures used the runner's hidden desktop, fixed frame rate and 1280 by 720 resolution. No new drawings. Four silent 11 s clips at 30 fps. Playground used --endless-probe --god --rats=4 --playground-no-intro --playground-frame=16 --seed=43 --frames=330, with --playground=wrath:<id> and --playground-moves as below.

| Film | Internal id | Moves | Run suffix |
| --- | --- | --- | --- |
| great_crow.mp4 | great_crow | warn,rush,stoop_sun,drop | c432ade6 |
| bone_wyrm.mp4 | wyrm | warn,rush,wide,gout | c3ab8f40 |
| pale_rider.mp4 | rider | warn,rush,reap,ring | a0b8e7b9 |
| black_mother.mp4 | danse | warn,rush,ring,close | c0c4fbbf |

In the retakes, the Crow drops at frame 245, the Wyrm starts the wide gout at 245, the Rider starts the circuit at 244 and the Black Mother closes her herd at 247. The crown and the boss star are visible together, but the two packs share identical drawings and the hatch marks partly obscure the Crow's impact. In the Rider take, the counter is down from four to three followers during the orbit. Invulnerability is on for the Lead Rat only, so use the contact checks for damage.

For doctor, catcher, net_caster, quarantine_master and fumigator compare each _flight.jpg, _land.jpg and _late.jpg. The three bellows stills show the warning, halfway and end. Both pots cross the Lead Rat. The waiting row has three of its five traps left after the Lead Rat and one follower trigger one each. These use the review Square with the hunter clock stepped to the relevant instant. Late means 0.01 s before expiry on that clock. The HUD clock measures scene time. The review steps 0.02 s more and checks that the hazards clear. The Pits and Harbour routes separately exercise the fights in their Areas.

## Costs and risks

- One copy mesh instance sharing the cached Lead poses. One MultiMesh with 30 slots sharing the Colony Adult mesh and material. Three packed arrays, no sludge nodes. At 12 Hz the hard limit is 360 nearest queries and 10,800 short separation comparisons per second. Actual hits use the Colony's contact and settlement path. Each waiting trap probes the spatial hash before asking the Colony to pick a single victim. No frame time claim.
- Up to four native circle tests per outdoor rat per step per Net-Caster. Only placement and retirement write the net registry. No per-frame transfer of a rat list for nets. The Fumigator retains the existing four smoke samples per second over the Colony. Walls pay the pen's pocket probe and nav rebuild at placement and removal.
- Borrowed rats are hard to distinguish from Adults. The boss star helps at close range but can overlap the warning. Check late zoom and combined swarms after the art pass. The pack uses a short-range steering probe and the Colony flow when blocked. It can bunch in narrow streets. Review bite pressure with a full oath build.
- The Harbour keeps its established pen, haul, drowning and rescue moves. The new stationary hazards are the thrown Barrages. The four-cloud limit applies to pots. Ward clears the loose clouds so every Ward target can be kept.

## Art needed

Opus only. Replace the borrowed poses and marks without changing the clocks or damage.

- Tar copy beside the Lead Rat, 1.5 times its current size (roughly 2 m body plus tail at base scale). Dripping black coat, sunken black crown, enemy eyes and drips. Four walk drawings, gather, rear, lunge, slam, roll, flinch and fall to a legible feast pose. Keep its silhouette clear under the boss star and above its followers.
- Sludge Adults at the Colony Adult's size (about 1 m nose to rump). Stand, gallop, bite and melt. Keep a single batch. They must read as the hostile pack beside ordinary Adults.
- Each sign grows from that same body, roughly 0.6–1 m high. Each power leaves the copy. Never put the full Patron in the street.

| Patron and sign | Power to cut |
| --- | --- |
| Great Crow, feathers | Diving lunge across a 6 m lane and a high stoop onto a 3 m radius circle. |
| Bone Wyrm, ribs and jaw | Gout down a 2.4 m lane and across a 7 m fan from the jaw 1.4 m ahead. |
| Pale Rider, scythe | The copy charges a 2.4 m lane and rides the 3.2 m orbit. Reap only the 2–4.4 m band. |
| Black Mother, horns | The copy rears and sends three Young down a 5.3 m lane or six to close a 1.2–4 m ring. |
| Rat Wheel, bound tails | The copy rolls itself along the 4.9 m lane, then bounds through three landings of radius 2.45 m. |
| Rat King, knotted tails | Spinning charge across 11.6 m, gather and crush at radius 4 m. |
| Great Bubo, swollen sore | Pulse and burst at radius 4.08 m, then three flying sores to 1.8 m circles. |
| Maw King, split jaw | Crouch and pounce at radius 2.65 m, open jaws into a 6 m bellow. |
| Living Tide, breaking crest | A 7 m front breaks off the charging copy. Reverse the crest along the same lane for Undertow. |
| Drowned God, eye | A limb from the copy slams along 3.3 m of width and sweeps a 9 m arc. |

- Fumigator beside the existing Ward pots. Thrown pot, poison cloud 4.4 m across, drifting edge and moving centre, bellows in both hands (about 1.5 m), bellows and bellows_rest poses and a 9 m gust across 50°. Keep the wind and shove distinct.
- Doctor beside his flask. A tumbling bottle and a 4 m wide eating edge that stays readable under rats.
- Catcher beside his bait. Open, waiting and snapped jaws on the 3.4 m marks, smaller bait on the 1.7 m mark.
- Net-Caster beside the weighted haul. Opening weights, then a lying 4.9 m net (5.2 m for a missed ordinary cast). Keep the middle of the four throws open.
- Quarantine Master beside the pens. Flying and standing posts spaced 3 m apart, chain 9 m long and 0.84 m thick on the ground, broken post and fallen chain. Show both open ends.
