# CHURCH lane handover (playtest 3)

## Rendered playtest, 3 December 2026

The Reliquary sags as its poles lose their bearers. Its shared ward limits how quickly an area attack can kill the entire procession. The Inquisitor's chain can catch the Lead Rat, break at range and leave him kneeling. The widened bell swings under the beam, warns the counter-toll separately and leaves the ringer hanging after a stroke.

The Archangel's flight feathers join the shoulder along a black leading edge. The sword sweeps and sticks, feathers rain and return, and the wheel gives way to Judgement. At 33 and 66 percent Infection the choir changes. A kneeling pose and shut eyes expose the heart. The seven-second death sheds pinions from the tips, drops the sword, burns out the page and leaves the broken halo. Exterminators give ground during the encounter. Archers and trebuchets finish any order already given and then hold fire. They can still be killed.

### Beat times in seconds

| Colony, seed 43 | Reliquary | Inquisitor | Bell | Archangel |
| --- | ---: | ---: | ---: | ---: |
| 250 | 46.8 | 35.0 | 38.1 | 69.0 |
| 1,000 | 38.0 | 30.6 | 50.2 | 69.0 |
| 1,000 with Danse Macabre | 35.6 | 32.0 | 28.7 | 69.0 |

The combat bot targeted openings, had an invulnerable Lead Rat and replenished followers to the listed floor. The 250 run and the 1,000-rat lesser encounters were filmed at 1920 x 1080. The latter averaged 60.3 fps with 18.36 ms frame p95. The separate 1,000-rat Archangel timing starts at minute nine. The Danse sequence was filmed at 1920 x 1061. Its original Reliquary lasted nine seconds. The 35.6-second figure is the repeat after the shared ward change.

### A weak Colony and both endings

Six rats and four starting health, with ordinary damage and natural recruitment. The attacking bot died to a townsperson's stomp at 24.3 seconds. A second bot kept to open streets as all four encounters arrived 28 seconds apart. After 155 seconds all four were still active. The Lead Rat had travelled 930 metres and had eight health. The Colony had grown to 42.

The two-win check exercised the actual victory buttons. Walk on started the first pilgrimage and brought the Reliquary back earlier. End here opened the named results. Reloading the isolated save recovered two victories and the final run name. Nine assertions passed. The headless check logged one ObjectDB warning on exit.

### Performance and evidence

At true 1920 x 1080 the 250-Colony film averaged 60.7 fps with 18.36 ms frame p95 and 2.73 ms GPU p95. The final minute-nine Archangel replay on the RTX 3070 peaked at 440 townspeople and 1,193 rats. Over 4,593 gameplay frames it averaged 59.66 fps, with 18.91 ms frame p95, 21.09 ms p99 and 3.39 ms GPU p95. Church drawing peaked at 1.34 ms on the CPU. The 285 ms worst frame came during the synthetic setup at 540.3 seconds. The measurement includes that setup and excludes modal pages. The rendered runner reserved both engine slots.

Before the Crowd and artillery changes the uncapped replay recorded 39.27 ms frame p95. The first 30 Hz Crowd replay with ordinary vsync reached 22.98 ms. The final replay used ordinary vsync, separated Crowd movement and drawing across ticks, and held new artillery orders during the Archangel. Frame p95 meets the 20 ms target. The measured average fell 0.34 fps short of 60.

Six rounds of rendered review shaped the final cuts. The five JPGs show gameplay at its original aspect ratio. They cover the three processions, the Archangel's attacks and openings, and its death through the completed tally. For reproduction, use the hidden rendered runner with seed 43, `--church=reliquary,inquisitor,bell,archangel --church-bot --church-rats=250 --god --church-film`. Use `--church-start=6 --church-retreat` in place of the combat bot, refill and god flags for the survival route. For the late timing run, use `--seed=43 --start-at=540 --church=archangel --god --church-bot --church-rats=1000 --limit=675 --gpu-perf`. Add `--endless-probe` to each probe invocation. Run `--endless-check --church-check` for the two choices and save reload.

### Integration hooks

`round.gd` holds hands and awakenings over plates, critical openings and deaths, and defers escorts during the Archangel. `crowd.gd` and `woodcut.gd` expose the off-screen Church marks. During the Archangel a Crowd of 250 or more moves at 30 Hz and prints its poses on the intervening physics ticks. `archers.gd`, `volleys.gd` and `siege_engine.gd` hold new musters and firing orders. `spawner.gd` and `exterminator.gd` space hunts and send existing bosses back. `colony.gd` resolves follower-only and simultaneous hits. `world_overlay.gd` discards Bite numbers for actors already freed. `probe.gd` hosts the opt-in filming, steering and timing. The hidden runner passes its requested client size to the probe.

## Previous handover (before the hidden-desktop playtest)

The previous pass used headless runs. The engine slot is shared; waits of 5 to 8 minutes are normal (`-LockWaitSeconds 600` is the maximum).

## What was learned when it ran

- v1 (a275e06) ran without errors but was front-elevation icons. All of its drawing (`blocks.gd`, `street_print.gd`, old `encounter.gd`) is deleted. Rules, hours, run names and the win-page idea were kept.
- One rendered run was made of the new **Reliquary** (seed 43, start 400, 1080p, 58 fps, p95 21.9 ms in a late crowd on a busy machine; the light shader's cost has not been isolated). It looks right: shrine, bearers, censers, verdigris warning arms with hand-cut edges, arms bleaching paper to white while rats and black ink stay. Afterwards the shrine was enlarged (`BIG` 1.72) and its posts moved out. Not seen since.
- **Inquisitor, Bell, Archangel, plates and win page have never been seen rendered.** What the headless run found is at the end of this file.
- The page pass eats white and the enemy ink, so everything of the Church is drawn after it: unshaded, `ALPHA` written, `render_priority` 3 and up (page is 0). Use `EnemyInk.mark()` here, never `solid()` (the INK lane turns it into a key colour only the page understands). `Cast.bright()` derives the bright form from `mark()`, so it survives that merge.
- Light finds the surface again from the depth texture, so shapes climb walls and roofs. It reads the pre-page picture (`screen_texture`) to leave black things unbleached.
- CutFigures rim hulls use `cull_front`: never mirror with a negative scale, rotate instead.
- Vfx kinds `blood` and `dust` do not exist for `play` (`rat_splat`, `stomp`, `topple` do; `mark` has `blood`, `crack`).
- `InfectionComponent.gain_cap` gives one rat nearly the full rate, so beat time is set by openings and caps, not by Colony size. That is what keeps 1000 rats from deleting them and lets a weak Colony win.
- Figures are baked on a worker at Round start (`schedule._cut`) and turned into meshes at the first spawn (`schedule._print`). The hitch of `_print` is unmeasured.

## Files (`scripts/modes/endless/church/`)

- `schedule.gd` hours, `entry()` (a street out of sight), `spawn()`, `won()`, `log` of [kind, seconds, rats taken], `peak_us`
- `encounter.gd` base: `Soul` (bitable person), `danger()` (own-mark DangerZones, rebuilt each step), `sear(inside, most, lead_damage)` (kills at most `most`), `bless`, `burst`, `fight`, `scatter`, `keep_up`, `bait()`/`burns()` for the bot
- `cast.gd` palette by number and pools; `people.gd` (poses), `works.gd` (shrine, bell, cart, links, shards), `bits.gd` (debris), `light.gd` + `shaders/church/light.gdshader` (ROUND, LANE, CONE, RING, JUDGE, CROSS; WARN, LIT, ASH), `shaders/church/figure*.gdshader*`
- `seraph.gd` (feather, eye, halo, sword, body poses), `wings.gd` (feather layout and wing poses), `archangel.gd`
- `plate_art.gd` (SVG), `page.gd` (plates, win page), `check.gd` (`--church-check`)
- Hooks: `round.gd` (3 lines, from v1), `dev_menu.gd` row, `check_flow.gd` branch, `probe.gd`: `--church=a,b,c` (one after the other), `--church-bot`, `--church-rats=N`, `--film-every=S`, `--church-walk-on`

## Design

**Reliquary.** Four bearers (cap 36 %/s) under two poles, two censers ahead, two candles behind (pikes on pilgrimage). WALK about 3.6 s between blazes; OPENING 1.3 s, doors half open; BLAZING 5 s, three arms (half angle 0.36, reach 16 m) turn at 0.46 rad/s, safe in the dark between, opened so that the Lead Rat stands in a dark. 22 % of the Colony at most per blaze; the Crowd in it is Cleansed. A dead bearer tilts the shrine; an escort runs to the pole. Under two bearers the light shuts; nobody left means it topples, bursts, routs the Crowd, and the hulk stays.

**Inquisitor.** Hooded, 2.35 times a man, cross staff, chain, three halberdiers. STALK, RAISE (cross warned 1.25 s, two lanes 9.5 m burning 4.2 s as walls; two crosses past 50 %), every third turn CASTING (chain lane, follows 0.75 s then locks 0.42 s). A miss costs him 2.2 s (REEL, cap 8). A hit drags the Lead Rat to a pyre in pulls; break it by getting 11.5 m away or biting any of three links. Broken means OPEN 4.6 s on his knees (cap 15). Dragged in: pyre `boom`, 1.6 s REEL. At 50 % he prays behind a ward and three crosses land round him. Death: kneels, light breaks out, bursts, the staff is left standing.

**Bell of Saint Roch.** Cart on four wheels, four pulling penitents, ringer on the bed, two escorts. ROLL; WINDING 1.7 s shows the whole ring with three gaps (never on the Lead Rat, always near); the toll runs out at 10.5 m/s to 25 m, 13 % at most. Every third toll is double with counter gaps. HANGING 2.8 s: ringer cap 46 (4 otherwise). A puller climbs up (at most 3 ever); killing pullers slows the cart and shortens the list. Death: shakes, splits, drops, rolls away down the street over people, then one last clang that routs the Crowd.

**Archangel.** Flat to the page, own cast redrawn at 12 fps, wings sized from `cam.size` so they span any aspect. Descends in a shaft of light, wings snap open at 2.7 s with a shove. Guarded while eyes are open (cap 0.15); wards at 66 and 33. I: sweep, rain (feathers, then called back along lanes), sweep, strike: the sword sticks, kneels, face wings open, eyes shut, OPEN 6.4 s at cap 7. II: wheel (five spinning arms), rain, Judgement (3.4 s warning, the page white but for 2 or 3 wing shadows), sinks spent, OPEN 6.6 s. III: halo breaks, all of it faster. Within 3 m the sword and wheel do not reach. Death 7 s: struck, feathers shed, the whole page white with the figure blank, burst, sword and half halo left, then `church.won()`.

**Plates.** Blocks at the right edge for three, full page in three drawings for the Archangel; they wait for other plates. Win page: broken halo, run name, time and dead, two plain choices with a red underline.

## Original follow-up list

1. Headless: `probe.gd` runs with `--church-bot` for beat times (25 to 70 s; Archangel 60 to 120 s), `--church-rats=1000`, `--church-rats=6`, `--preview-build=danse`. Tune `CAPS` in `inquisitor.gd`, `HANGS`/cap in `bell._toll` block, `OPEN_CAP` and `PLANS` in `archangel.gd`.
2. `-Check endless` with `--endless-check`, again with `--church-check` (both win choices, saved meta: `schedule.record`), then `run_checks`.
3. When windows are allowed: film all four and the plates. Look first at `archangel._pose_wings` (wings may hide too much; `want_wide` poses in `wings.gd`), body scale against a zoomed camera, sword hand positions in `_draw_sword`, quill scale, bell lying and rolling (`bell._draw_fallen`), the chain's slack (`inquisitor._draw_chain`), `light.gdshader` WARN density of JUDGE.
4. `fight()` uses direct knockback; after INK merges, use `Impact.sweep`/`pin`. `lead.hit` values pass Endless vigilance scaling: check they are survivable.
5. Offscreen marks: add `unseen()` to `schedule.gd` and one line in `crowd.edge_marks()`; needs stamps.
6. Trebuchets and Exterminators still act during the Archangel; consider holding bands back.
7. Frame times at 1080p with the Archangel and 1000 rats; `church_us` is in ENDLESS_SAMPLE. JUDGE covers the whole screen.
8. Contact sheets here; `blocks.jpg` is v1's and can go.

## Headless results (bot, god mode, 250 rats kept topped up, seed 43)

- All scripts parse; `-Check endless` probe run with Inquisitor then Archangel: PASS, no script errors (a leak warning at exit only).
- Beat times: Reliquary 21.9 s (a little quick), Bell 22.4 s (too quick: target 25 to 70), Inquisitor 49.2 s. Rats taken: 108, 132, 305 (the Colony was refilled, so the last is many small losses; check it).
- The Archangel was spawned at about 249 s and was still alive at 330 s when the run stopped; its full length, death and win page are untested. Its modal plate pauses the tree: check it closes headless.
- A headless run needs no window and goes faster than real time (130 s of Round in 70 s).
- Not run at all: `--endless-check`, `--church-check` (rewritten for the new classes), `run_checks`, 1000 rats, Abomination, weak Colony, pilgrimages. Figure shaders compiled only in the one Reliquary film; the `hole`, `blank` and JUDGE paths, `feather` and seraph meshes have not been compiled by a renderer.
