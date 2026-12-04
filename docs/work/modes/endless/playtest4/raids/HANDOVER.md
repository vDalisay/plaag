# Endless playtest four · Raids

## Playing the encounters

At 60% and 25% **remaining health** (40 and 75 Infection), the boss stops its ordinary attack. Bites, area damage and Contagion pass through the same Ward check. The boss holds an existing rimmed pose inside a hard ground outline. Five crossed tally marks cover its gauge, with the current objective below. Breaking the Ward stops the boss for four seconds. The same incoming Bite pressure then earns twice its ordinary Infection.

| Boss | What the player does during each Ward |
| --- | --- |
| Rat-catcher | Gnaw four of six bait lanterns. The other two go out. |
| Plague Doctor | Strike the three kneeling patients in the vapour. The Doctor bleeds the first after seven seconds, then one every four. Each one he takes restores three points of his health when the Ward breaks. |
| Executioner | Get inside the clear wedge before the axe circles the Square. The moving edge can fell a house. |
| Piper | Stand in a silent lane on three beats. A clear beat releases the rats he holds. A missed beat repeats. |
| Reliquary | Kill the two bearers who step away from the poles. Biting the rest of the procession feeds the shrine's meter between Wards. |
| Inquisitor | Find the clear cell between the burning crosses, twice. |
| Bell of Saint Roch | Pass through the gap in each of two expanding rings. Houses under the sounding part can fall. |
| Archangel | Get through the wheel, take shelter at Judgement, then kill the three singers. The sword and the wheel can bring houses down. |

The meter still runs to 100 Infection. Each hunt adds 3.5 to the bite pressure needed for half the normal damage rate, starting at 5. Each completed Pilgrimage raises that resistance by another 18% of the base. The Archangel takes a quarter of that resistance and admits sustained bites while airborne. The resistance is set at arrival, so earning a stronger build shortens the fight.

The Candle reserves a 56 × 40 m Square ahead with ten seconds left before the hunt. Existing and subsequently streamed lots share the reservation. The Lead Rat can walk out. The same boss hunts on, with its current Infection and completed objectives. Breakers use the existing house fall, rubble, collision removal and saved destruction. The Rat King yields to the side of the Living Tide while it rears. Reduced effects or motion hold Judgement in hatching and omit the Archangel's white death page.

## Developer controls

In a debug Endless game, open F9. Choose **Arrival**, **Ward 60%** or **Ward 25%** in the Exterminators row, then press any Exterminator or Church button. The Ward selection applies to both rows.

The following arguments go to `tests/run_tests.ps1 -Check endless` via `-Arguments`. The probe starts a fresh playable Round for each comma-separated boss. Use `-LockWaitSeconds 600` and add `-Rendered -Resolution 3440x1440` for full-width exposures.

- `--endless-probe --seed=43 --raid=catcher,doctor,executioner,piper,reliquary,inquisitor,bell,archangel --raid-endurance` measures full fights.
- `--endless-probe --seed=57 --raid=archangel --ward=25 --ward-only --raid-film --raid-gentle --raid-endurance` starts the second Ward, captures warning, strike, objectives and exhaustion, then ends the case. Substitute `--ward=60` for the first Ward. Rendered Ward films use the F9 buttons.
- `--raid=archangel:weak:60,archangel:strong:600` compares builds at the same hour. A case can also use the common `--raid-build=` and `--raid-rats=` options.
- `--endless-check --church-check` exercises both victory choices and the saved ending. `--endless-check --foundations-check` exercises the shared house fall and return to the district.
- `--endless-probe --raid=executioner --raid-rats=999 --raid-endurance --raid-pursuit --raid-film --seed=57` walks out of the Square toward a street 48 m away. At 3440 × 1440 it measures a sudden zoom to the full Colony, samples the ground under all four camera corners and records when the boss catches up. Add `--raid-street-ready` to begin the same walk in a fully streamed district.
- `--endless-probe --street-laps --start-at=1200 --seed=43 --crowd-gates --repeatable --street-only --fixed-kit --god --profile-1080 --uncapped` runs the minute-20 walk. Use `-Rendered -Resolution 1920x1080`. It waits for the starting town and 384 Crowd actors, then walks two ten-second squares, topping up to 999 followers and admitting replacements through normal Crowd gates. `STREET_PRESENTED` reports presented frames divided by wall time. Add `--profile-from=1200` for render timings and per-frame percentiles over the same walk.

## Measurements

Seed 43, level 8 with Gnaw, Rend and Tide of Teeth. Each boss arrived at its listed game time with the listed starting followers. The bot used movement and Surge. It replenished the Lead Rat's health after each wound to measure a complete fight. Followers fought, fed, died and recruited normally, so cumulative losses can exceed the starting Colony. Time runs from arrival to defeat and includes both four-second openings.

| Boss | Minute | Followers at start | Fight (s) | Followers lost | Warded (s) | Warded share | Reachable / offered | Longest walk (m) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Rat-catcher | 4:00 | 60 | 71.9 | 90 | 11.3 | 15.7% | 12/12 | 12.0 |
| Plague Doctor | 4:00 | 90 | 62.6 | 123 | 3.1 | 5.0% | 6/6 | 6.0 |
| Executioner | 8:00 | 120 | 62.4 | 187 | 8.0 | 12.9% | 2/2 | 4.5 |
| Piper | 8:00 | 150 | 71.2 | 268 | 19.9 | 27.9% | 6/6 | 4.5 |
| Reliquary | 6:00 | 180 | 71.1 | 259 | 7.4 | 10.4% | 4/4 | 5.0 |
| Inquisitor | 7:30 | 200 | 62.3 | 330 | 13.3 | 21.3% | 4/4 | 4.5 |
| Bell of Saint Roch | 9:00 | 230 | 75.8 | 397 | 16.1 | 21.2% | 4/4 | 4.5 |
| Archangel | 11:00 | 250 | 64.4 | 439 | 22.1 | 34.3% | 10/10 | 6.0 |

For casts, the last two columns measure the refuge from the Lead Rat at the warning. For lanterns, patients, bearers and singers, they measure the approach to each target from its placement. The game checks the navigation field across the rat's width and sweeps its physical collider along the route. If every route is blocked, the cast puts the safe place under the Lead Rat. The table counts a reachable refuge even if the bot subsequently takes a hit.

The bot also avoided all 20 Ward casts in the eight-fight run, including all six Piper beats. Ordinary attacks still reached the Lead Rat. It took 16 wounds against the Doctor and 44 against the Bell, the lowest and highest counts in the run. In the separate Archangel build comparison it took 50 wounds with the weak build, 19 with the typical build and five with the strong build. These endurance results measure the fight through defeat of the boss. Unaided player survival is a separate outcome.

## Real-game checks

The same 11:00 Archangel faced three builds in a separate replay on seed 43. All three cleared both Wards and had 10/10 reachable refuges and singers. The earlier full eight-boss pass above measured the same middle build at 64.4 seconds.

| Archangel build | Starting followers | Fight (s) | Lost | Warded share |
| --- | ---: | ---: | ---: | ---: |
| Weak, base bites | 60 | 98.6 | 61 | 28.9% |
| Typical, Gnaw, Rend and Tide of Teeth | 250 | 57.4 | 389 | 30.2% |
| Strong, three Gnaw, two Rend, Hollow Fangs, Surge Reach and Tide of Teeth | 600 | 53.4 | 703 | 28.9% |

Both full-width Ward starts cleared for each of the eight bosses. At 60%, the film exercised the F9 buttons and sampled all four camera corners every quarter second. All 948 samples had a completed town chunk. The 25% film exercised each encounter's later Ward. The Executioner, Bell and Archangel each felled four houses in that film. The other five felled none. The foundations check passed all 15 assertions, including walking through the ruin and returning to the same district. In a separate pursuit the Executioner caught the bot outside the Square in 10.7 seconds. [Eight Ward frames at 3440 × 1440](wards.jpg)

With 999 starting followers, the Executioner caught the Lead Rat beyond the Square in 10.7 seconds at 3440 × 1440. Immediately after the forced camera zoom, 20 of 168 corner samples were still streaming their buildings. Existing street paper covered all 168. The same test before prioritizing the projected camera footprint had 123 unfinished corners, two of them bare. Starting with the full Colony already in a streamed district, the same moving chase had a completed chunk under all 168 corners and took 10.7 seconds. In the revised film there are houses across the advancing edge. Separate reduced-effects and reduced-motion runs kept Judgement hatched across the whole danger area with the shelter clear. [Leaving the Square and taking shelter under reduced motion](street-and-judgement.jpg)

The 40-second smoke check passed 38/38 on seed 57. The Church flow passed 9/9, including immunity under repeated bites, both choirs, Walk on, the next Pilgrimage, End here and reloading the saved victories. Seed 43 also served as the combat seed. Its existing smoke failures reproduce on the pre-RAIDS baseline for the drawn shaft wounding the Lead Rat and the health cost of Hollow Fangs.

At 1,004 followers, the Living Tide spanned 36.2 m. In the linked frames the King stood 17.7 m from the Lead Rat during the roll and 18.2 m during the break. The initial film saved both frames before a native access violation on exit. The picker now joins the background job it starts when it offers a Glutton perk, even when the player chooses a different build. I inspected both poses in the repeat. The King stayed beside the crest at 16.9 and 18.0 m, the game wrote its final report, and the ordinary exit passed. A Tide-only control also exited cleanly. [The King giving the Living Tide room](king-and-tide.jpg)

### Late-street frame budget

**The shared 90 fps target remains open.** On the Ryzen 5 5600 and RTX 3070, the final native 1920 × 1080 Forward+ walk presented 1,015 frames in 20.143 wall seconds, **50.39 fps** with GPU timing off. The first lap started with 999 followers and 384 Crowd actors. The four samples reached 440 Crowd actors, 20 streamed cells and 2,552 draw calls. Camera height stayed between 44.6 and 44.8 m and wide-view batching remained active. The sampled wide-street drawing work took 0.17–0.40 ms. The walk kept hunts and card hands on hold.

Two instrumented runs measured 51.57 and 46.46 fps. The latter started with 999 followers and 384 Crowd actors. Its 95th-percentile frame took 37.58 ms, with 3.28 ms of renderer CPU time and 4.80 ms of GPU time at their respective 95th percentiles. The Crowd physics callback took 8.36 ms and streaming took 3.15 ms at that percentile. The performance gap persists on the ordinary street between fights. The previous playtest's BASE lane recorded 91.74 fps with the camera held at 45 m.

## Integration points

- `scripts/game/spawner.gd` asks an Endless district for its reserved arrival position. `scripts/game/colony.gd` counts follower deaths when native events settle.
- `scripts/components/infection_component.gd` rejects incoming damage during an objective Ward and carries the Reliquary's shared meter. `scripts/components/bite_component.gd` and `scripts/modes/endless/colony.gd` keep an in-range quarry available to a directed Surge.
- `scripts/modes/endless/round.gd` prepares the Square, opens arriving chunks and places ordinary street paper under pending lots. `rites.gd` respects Square reservations. `wide_street.gd` culls against the current camera rectangle.
- `scripts/ui/hud.gd` and `hud_marks.gd` select and display the active Ward. FEEL can apply its hit flashes to the same gauge and portrait. `dev_menu.gd` and `probe.gd` dispatch to the encounter. `giants.gd` yields to the Tide. `prey.gd` checks that a cached neighbour still exists before using it and excludes Ward objectives from ordinary pedestrian kicks.
- `picker.gd` calls `king.gd` once on exit to collect the Glutton preparation worker. The last giant starts preparing the existing Rat King poses 800 births before the knot forms.

## Art needed

The gameplay uses the existing figures, poses, area marks, lantern and tally. The following redraws remain for Opus. The numbers above come from this RAIDS branch before the other playtest-four lanes change feeding, follower durability and camera scale.

Sizes below are proposed world-space targets, with the original joint, foot or pole as the registration point. Each needs to read in a crowd at both 1080p and ultrawide. Hold the Ward shape steady under reduced motion.

| Subject | Current pose or prop | Redraw target |
| --- | --- | --- |
| Rat-catcher | `whistle` → `bait`, wall lantern | About 4.3 m tall. A planted arm protecting the lanterns and a spent, folded posture. Bait lantern about 1.3 m high. |
| Plague Doctor | `vapour` → `bow`, `kneel` | About 4.5 m tall, patients about 2 m. Distinguish the doctor's beak and raised cape from a kneeling patient's bowed head even under vapour. |
| Executioner | `arc` → `stuck`, `axe` | About 5.6 m tall. Held throw and spent shoulders. Preserve the existing axe token's pivot and make its cutting edge readable at about 1.6 m. |
| Piper | `note` → `curtsy` | About 4 m tall. Raised pipe for the beat, lowered pipe when the dancers run home. |
| Reliquary | `shrine0/1/2`, `bear0/1` | Shrine about 6.7 m between outer ends of its poles. Bearers about 2 m high, readable solo when they step away. Keep pole heights and foot pivots. |
| Inquisitor | `inq_pray0/1` → `inq_stagger1/2` | About 4 m tall. Staff raised between crosses, then planted aside in the opening. |
| Bell | `ring0/1/2` → `ring2/3`, cart and rope | Ringer about 2 m tall, bell about 4 m. Show the difference between tension in the rope and a spent ringer hanging from it. |
| Archangel | `curse`, `call` → `kneel0`, `candle0` | Keep the current responsive wingspan, roughly the full screen width. Singers about 2 m tall. A dedicated choir pose should survive the wings in silhouette. |
| Ward presentation | Existing hard rims, tally stamps and area marks | A stronger Ward outline in each redrawn silhouette and one crossed-gauge cut registered to the existing 190 × 10 HUD-unit slot. Preserve the exact wedge, gap, lane, cross and wing-shadow boundaries used by the collision rules. |
