# Anim Astra • Executioner • 14 December 2026

Branch `gods-anim-astra`, left uncommitted for Opus. The master throws his back after the iron. He cuts sideways, folds vertically over the chop, then skids round a planted hand at the end of the run. The three accents are a hooked sweep, a falling stroke and a rake of long cuts behind the heel.

## What changed

- `scripts/modes/endless/bosses/executioner_meshes.gd` adds nine poses, recuts the existing attack keys and changes their exposure sheets. The Foundry bakes each stroke with the body. The blade keeps a black face even at long range, with two chips through the light on the enlarged print. Only the edge and belt badge take enemy ink. The old back seam is linen. The thrown token retains its old scale and ink. Aimed cuts show the flat of the blade in each quarter, carrying it farther round when his back would hide it.
- `scripts/modes/endless/bosses/figure.gd` starts the master's attack drawings on the action boundary. Otherwise the global tick can skip a one-frame contact. Bite flash and rim remain live. A flinch or hurt tilt cannot substitute for the first five drawings of stuck or land.
- `scripts/modes/endless/bosses/hunt.gd` names the master's post-lane warning `turn` for the artist. The barrage, heading, expiry, hit and rest are unchanged. No Journeyman drawings, other hunters, impact rules, street marks, time scale or camera code changed.

## Exposures

Zero-based at 12 drawings per second. Ranges include both ends. An action cuts off its final exposure at expiry, including fractional frames. All scales are relative to the normal master axe. A single number multiplies blade height, blade breadth and shaft thickness above the hand. Grip to head stretches by its square root, keeping the fist and butt in place. At 1× the crescent spans 4.08 m and the head is 2.55 m from the grip. At 1.68× those become 6.85 m and 3.31 m. The numbers are mesh dimensions. Danger remains the original mark.

### Arc

| Action | Frames | Drawing | Axe | Read |
| --- | --- | --- | --- | --- |
| arc | 0–2 | gather | 1× | Sink back behind the heel |
| | 3–4 | raise | 1× | Pull up through the shoulders |
| | 5–11 first, 5–8 later | hold | 1× | Arched, arrested |
| | 12–13 first, 9–10 later | unwind | 1.14× | Hips go first, blade stays outside. Switch at phase ≥ 0.86 |
| stuck | 0 | sweep | 1.62× | Hard contact on the sweep itself. One torn crescent from his right to left |
| | 1–2 | hit | 1.26× | Trail gone. Hold the clean blade for two drawings |
| | 3–4 | past | 1× | Shoulder winds past the lead foot |
| | 5–8, 13–16 | stuck1 | 1× | Let go with the off hand |
| | 9–12, 17–19 | stuck0 | 1× | Lean back against the haft |

First arc 1.10 s, then 0.86 s. Ordinary stuck ends at 0.95 s, during frame 11. Third ends at 1.60 s, during frame 19. The original ground stroke still runs 0.38 s. After frame 4, bites can interrupt recovery.

### Leap and chop

| Action | Frames | Drawing | Axe | Read |
| --- | --- | --- | --- | --- |
| block | 0–5 | crouch | 1× | Hand to ground |
| | 6–8 | coil | 1× | Wind tighter and sit lower |
| | 9–12 | leap | 1× | Rise 0.42, 1.42, 2.12, 2.49 m |
| | 13–16 | leap2 | 1× | Hang 2.60, 2.60, 2.52, 2.12 m |
| | 17–18 | drop | 1.16× | Hands lead at 1.38, 0.52 m |
| land | 0 | split | 1.68× | Hard contact on boom. Falling black hook, off hand flung high |
| | 1–2 | bury | 1.26× | Two-drawing hold at deepest compression, off hand hits stone |
| | 3–8, 11–20, 24–34 | chop | 1× | Settle on the embedded iron |
| | 9–10, 21–23, 35–37 | wrench | 1× | Three pulls on the same side of his feet |
| | 38–39 | hoist | 1× | Pull free into the walk |

Block lasts 1.55 s, with travel still at phases 0.47–0.94. Land lasts 3.3 s. Only the body rises in steps.

### Dash and return cut

| Action | Frames | Drawing | Axe | Read |
| --- | --- | --- | --- | --- |
| dash | 0–6 | gather | 1× | Pull back |
| | 7–11, 15–16 | drag0 | 1× | Heel of the axe down |
| | 12–14, 17–19 | drag1 | 1× | Lower, braced against the lane |
| | 20, 22, 24 | lunge0 | 1× | Drive through front foot |
| | 21, 23, 25 | lunge1 | 1× | Opposite foot passes |
| | 26–27 | rush | 1.58× | Hold the longest stride and rake behind him through peak speed |
| turn | 0–1 | brake | 1.23× | On lane arrival. Heading reversed, palm down. Hold two drawings |
| | 2 | gather | 1× | Catch the shaft |
| | 3–4 | raise | 1× | Rewind |
| | 5–8 | hold | 1× | Show the return cut |
| | 9–10 | unwind | 1.14× | Release |
| barrage_rest | 0–19 | stuck sequence above | as above | The return slash lands at frame 0 |

The moving front still crosses the Lead Rat and swarm throughout the 0.68 s run after 1.65 s drawn back. The separate 0.85 s warning faces back down the lane. Rest lasts 1.65 s.

No world hitstop, inversion or extra camera kick. The game already handles kicks through FollowCamera. Reduced motion or zero shake selects ordinary-size holds. Arc and turn show gather then hold, stuck stays on stuck1, block uses crouch then leap without rise, land holds chop, dash uses drag0 then lunge0. Opus films both lanes.

## Checks and timings

Godot 4.6.3, isolated PowerShell 7 runner, one job at a time, hidden desktop. All use `-TimeoutSeconds 300 -LockWaitSeconds 600`. Logs are in `builds/test-runs/<id>/endless/godot.log` or `run_checks/godot.log`. Times include slot waits. This Windows sandbox cannot read the root certificate store. After the first baseline I used a temporary project override for `network/tls/certificate_bundle_override` pointing to Git's installed CA bundle and removed it after checks.

| Route | Result | Runner s | Run ID |
| --- | --- | ---: | --- |
| quick | PASS 138/138 | 13.32 | 20261214-131744-37996-ec72ffb1 |
| --endless-check --seed=43 | PASS 357/357 | 130.13 | 20261214-132022-33676-d69af6c8 |
| same with --boss-review | PASS 28/28 | 16.00 | 20261214-131759-39636-7de44c7e |
| same with --boss-review --film-check, rendered 1920×1080 | FAIL 23/25, Piper page once and Stun immunity | 60.81 | 20261214-131816-36848-dd723273 |
| same rendered review with -FixedFps | PASS 25/25 | 52.65 | 20261214-132356-11040-64f66e47 |
| --endless-probe --boss-gallery=executioner --gallery-tag=astra, rendered 1920×1080 | PASS, 9 stills | 60.11 | 20261214-131919-27992-1c528d28 |
| --endless-probe --journeymen-film, headless, stock | FAIL despite ok=true, roster mismatch below | 19.85 | 20261214-132234-40112-9829642d |
| same, temporarily measuring master, limited to defined action lists including turn | PASS | 48.05 | 20261214-132307-25100-6db1a2b7 |

Passing runs exited 0, failed runs 1. In the rendered review the axe arc still gave six bleed ticks and 1.1 m knockback, dash 5 m. The seeded defence case took the knot from 48 to 33. See `strike.jpg` in the rendered run. The review steps the barrage manually with the hunter's physics off, so its mid-dash screenshots alone cannot validate drawing cadence. The fixed run follows the project's earlier rendered review procedure. No test expectations were changed.

The stock Journeymen route visits twelve entries in Roster.SCENES with action, warning and strike tables for just the four Town entries. The eight other keys cause script errors in _drawings and _live, starting with fumigator. This also happened before the art edits. The stock run cut all 38 Executioner Journeyman meshes. Its route never times the master. I left that check untouched in the diff.

### Cost of the Foundry

Cold synchronous Foundry.now calls timed individually in the headless Journeymen route with temporary instrumentation. Both measurements used the master's key including aimed quarters. Total includes the action enumeration and triangle counts. The rendered gallery reported 0 ms on already warm keys.

| Print | Poses | With quarters | Total ms | Median ms | Worst ms | Max triangles |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Before | 34 | 49 | 387.8 | 7.724 | 8.697 roar | 2779 |
| After | 43 | 103 | 819.5 | 7.633 | 12.352 walk2 | 2980 |

Baseline `20261214-130705-44004-5af48d75` completed the measurements but failed on the certificate store and roster errors. The after run is the focused measurement above. Among the 33 new cuts including quarters the slowest was rush@1 at 8.238 ms. More headings cost another 54 cached meshes overall. The normal worker prepares them ahead of use and the Foundry still commits one at a time.

## Pictures and frame checks

Start with [the three blows at 55 m](../work/modes/endless/playtest4/anim-astra/executioner.jpg). These are native-size crops from the paused Endless street. Read across each row. Arc, leap and dash each have six keys. The existing marks and figures in the background are held for scale. This is a comparison of the drawings, independent of the live telegraph.

Under `builds/shots/` in this worktree are the following files.

- `astra_executioner_sheet0.png` through `sheet4.png` and `astra_executioner_{13,34,55,70}.png` are the stock gallery. Its five-column layout overlaps some strokes, and the distance views select two or eight poses.
- `astra_rows_{13,34,55,70}.jpg` gives all 43 drawings in POSES order at each distance. `astra_blows.jpg` collects 24 attack keys at 34 m. For the individual PNGs see `close_<pose>_13.png` and `all_<pose>_{34,55,70}.png`. The close pass reframes the highest and lowest extremes. The earlier uncentred `all_*_13.png` stills clip some tips.
- For those extra sheets I temporarily placed one printed block at a time in the existing paused gallery with eight market people on the right and rats on the left. The leap poses are on the ground for comparison. No video or separate test scene. The quick preview also covered eight headings, including the rear angles where the back can swallow the axe.

At 34 m the broad blade and the negative space between it and the hood separate the three actions more clearly than the small hand cuts. The rats have more broken contours and finer interior cuts. The master's heavier, smoother black crescent and coarser hatched back keep the direction legible at 70 m. A diagonal rear view still foreshortens the chop. The arm and shaft can merge for a drawing. The edge, the nicks in its bevel and the counter-swing of his free hand carry it there.

Approximate percentages inside hand-traced polygons on the 34 m PNGs, including visible rim. Luma below 62 for black, above 175 for paper, teal separated first by G−R above 45 and G above 74. Largest is the biggest connected patch of black relative to the figure.

| Drawing | Black | Paper | Grey | Teal | Largest |
| --- | ---: | ---: | ---: | ---: | ---: |
| sweep | 75.5 | 19.4 | 0.0 | 5.1 | 54.1 |
| split | 71.5 | 23.0 | 0.1 | 5.4 | 43.2 |
| rush | 71.8 | 22.1 | 0.1 | 6.1 | 35.2 |

The page's existing enemy contour counts as colour here. With that rim included, teal runs above the 5% guide, and paper above 20% on split and rush. The cord and cuff separate the trailing axe from the runner, leaving the biggest continuous black below 40% on rush. I kept that separation to make the backward pull clear. No extra coloured areas were cut. The blade's centre trim on these three drawings is 0.43–0.45 m across before projection, roughly 6–7 pixels at 70 m. Fine nicks may disappear. The line from the loin to the upper back changes by over 40 degrees between hold and sweep and between leap and split. The dash changes from a low crouch to a stretched horizontal silhouette with the long axis running back down the lane.

### First appearances

I used temporary instrumentation in the rendered gallery before saving stills. With the street paused, the same Figure.pose received each exposure of arc → stuck → dash → turn → stuck → block → land, then again with reduced motion. The logs' EXPOSE lines give reduced motion, action, frame, actual mesh key, CPU pose microseconds and microseconds until the next process frame. At 34 m, front heading, uncapped with VSync off, the worst first appearances among the nine new poses were as follows.

| Setup | Max new pose CPU | Max new frame | Runner s | Run ID |
| --- | ---: | ---: | ---: | --- |
| 1920×1080, no walk before arc | 1.40 ms | 5.71 ms | 107.93 | 20261214-132451-36224-b1593c9c |
| 1920×1080 after walk | 2.65 ms | 6.28 ms | 117.31 | 20261214-132650-15868-e40af815 |
| 1280×720 after walk, swarm | 1.07 ms | 4.80 ms | 117.51 | 20261214-132850-41804-f4d9cd41 |
| 3440×1440 after walk, swarm | 0.84 ms | 4.61 ms | 61.36 | 20261214-133051-42368-602b2353 |

All four passed, exit 0. One outlier matters. When gather was the very first Exterminator mesh displayed, that frame took 179.55 ms despite 0.81 ms in pose. Gather is an existing drawing. This test skipped his normal walk and entrance. With a walk shown first, the highest first exposure across all attack keys was 7.05 ms at 1080p and 10.74 ms across the three resolutions. The measurements isolate mesh changes. They cannot establish full-speed late-street performance or rule out cold renderer startup hitches. The supplemental swarm runs requested 220 Adults and the opening cap gave 100. See `small_*_34.png`, `wide_*_34.png`, and the ordinary-size holds in `wide_calm_*.png`. The hood and edge remain separate from the swarm.

All temporary instrumentation and the CA override have been removed. The stock Journeymen failure, variable-rate review failures and the cold first-boss frame remain recorded above. No video, no commit. Opus has the comparison shoot and the choice stays with the user.
