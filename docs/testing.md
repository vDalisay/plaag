# Testing the game with a small feedback loop

Use native Godot checks while editing, then exercise the affected flow in the game before handing off a completed gameplay change. A headless engine runs actual GDScript, state and physics without a game window. It cannot establish appearance, input feel, audio quality or controller usability. Read the Godot tooling guidance first; it owns the engine path, Godot MCP restrictions and isolation rules.

## Local commands

Requires Windows, PowerShell 7.2+ and an imported Godot 4.6.3 checkout. Select the exclusive import route once before running checks.

```powershell
$env:GODOT_EXE = 'C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe'
./tests/run_tests.ps1 -Check import -LockWaitSeconds 600
./tests/run_tests.ps1                    # quick suite
./tests/run_tests.ps1 -Check run_checks  # one named check
./tests/run_tests.ps1 -Check run_checks -Rendered  # same check with a window
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 340 -Arguments @('--endless-probe', '--bot', '--build=carrion', '--seed=43', '--limit=315')
./tests/run_tests.ps1 -Check shire -Arguments @('--shire-check', '--shire-reached=pits', '--shire-reveal')
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--surge-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check', '--town-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -Rendered -FixedFps -TimeoutSeconds 240 -Arguments @('--endless-check', '--town-check', '--film-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -Arguments @('--endless-check', '--first-night=0', '--first-night-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -Rendered -TimeoutSeconds 400 -Arguments @('--endless-check', '--first-night=7', '--first-night-check', '--first-night-film', '--seed=43')
./tests/run_tests.ps1 -Check shire -Rendered -Resolution 3440x1440 -Arguments @('--shire-film=start,land,plate,bite', '--shire-reached=pits')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 200 -Arguments @('--endless-check', '--rites-check', '--quest-tour', '--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 320 -LockWaitSeconds 600 -Arguments @('--endless-check', '--rites-check', '--beasts-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 320 -LockWaitSeconds 600 -Arguments @('--endless-check', '--rites-check', '--beasts-town', '--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 320 -LockWaitSeconds 600 -Arguments @('--endless-check', '--rites-check', '--wrath-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1280x720 -TimeoutSeconds 180 -Arguments @('--endless-check', '--rites-check', '--trade-check', '--film-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -Rendered -FixedFps -TimeoutSeconds 240 -Arguments @('--endless-check', '--rites-check', '--discovery-tour', '--area=abbey', '--film-check', '--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -Arguments @('--endless-check', '--areas-check', '--area=countryside', '--seed=43')
./tests/run_tests.ps1 -List
```

| Route | Purpose | When to use it |
|---|---|---|
| `quick` (default) | Small real-state contracts and a boot of the main scene | Normal edit feedback |
| A named `-Check` | One affected component or diagnostic route | Changes with a specific risk; use `-List` for names |
| `-Rendered` | The same check in a window at `-Resolution` (default 1920x1080) | Presentation checks; takes the machine alone |

The opt-in `shire` route opens the Shire (scenes/modes/endless/shire.tscn) and needs `--shire-check` or `--shire-film=<names>` (scripts/modes/endless/shire/shire_check.gd says what each does). `--shire-reached=<id>` makes that Area the furthest reached for the launch, and `--shire-reveal` plays its reveal again. The check bites through the furthest Area's threshold with the real Surge, follows the run it starts, comes back through the results' way home and bites into the Nest.

`--surge-check` holds Surge with the pointer away from the Lead Rat in a real Town Round: the Adults go to the pointer and Bite on the way, the Lead Rat walks on, and letting go brings them back (`SURGE_POINT checks=`).

`--town-check` plays the starting street of a real Town Round (`tests/town_flow.gd`). It sees ratters and the mob there from the first second, and that residents, ratters and the mob cannot wind up or land a blow on the Lead Rat or a follower while a lone guard can. It raises the Year and grants Adults to see that neither calls the Watch, then moves the Area clock on to each Tier's minute and watches its Hue and Cry come there. It holds and releases Surge against men-at-arms, sees 200 Adults fail to call the last Tier, breaks the line, Feeds on ratters and the mob and weighs the Breeds and Giants. The check also lands two Bites, one with the Swipe flag, and plague on a Band member. Another person takes direct Infection on the same pooled node before the first number rises. It checks four separate hits, their positions and the emphasis on the Swipe alone. Add `--no-numbers` to check the Settings override. The log reports `TOWN_FLOW checks=`. With `--film-check` on a rendered run, look for `town_rout.jpg` and `town_broken.jpg` in the run's `endless` folder.

With `--rites-check`, choose one route. `--quest-tour` plays through the recurring sites and the Altar trade. `--trade-check` spends a Colony of Bloaters and tries a blind Chest redraw and a paid recipe. `--discovery-tour` visits a guardian and a signature quest in the chosen Area. Use seed 43 and one of `town`, `harbour`, `pits`, `countryside` or `abbey`. These routes shorten downtime and supply a Colony. Add `--film-check` to a rendered run for local stills. To check progression, `--areas-check` from the Countryside takes Walk on into the Abbey. Starting it in the Abbey checks the final Area and the end of the road.

`--first-night=<lesson>` starts the First Night (docs/adr/0013) at that lesson, 0 the hen to 7 the gate, with what a player would have had there. With `--first-night-check` the real night plays from that lesson to its end: each lesson's goal is met by moving the Lead Rat and Surging at the pointer, each hand is taken from the fixed cards, the Gatewarden is fought until the gate opens, and the night pays its Bones once (scripts/modes/endless/first_night/check_night.gd; `FIRST_NIGHT_CHECK checks=`). `--first-night-check=death` kills the Lead Rat in that lesson instead, sees the Nest teach on its first visit and comes back to the same lesson. `--first-night-film`, rendered only, saves stills of the Mauled (`mauled`), the road's dead (`road_<x>`), the gate's yard, the fight's moves (the Watch and the drop among them) and the Nest's lesson in the run's `first_night/` folder. The gate's check also takes the Mauled's page and its Perk, and sees the Gatewarden go over the wall, call the Watch and come down on the Lead Rat. The Shire's check also bites the First Night's tree, skips the night from it and comes back to the tree.

The opt-in `endless` route runs the actual Endless Round. Its headless probes use fixed 30 FPS and take both runner slots. `-FixedFps` gives a rendered `endless` run the same fixed 30 FPS, so the probe's `--frames=<n>` recorder (`scripts/modes/endless/frame_film.gd`, any probe mode, the raid driver too) saves every drawn frame however slowly it renders and quits after n. `--frames-zoom=<start>[:<end>]` draws the picture closer (a push-in) without the Round seeing the closer view, and `--frames-slow=<from>:<to>:<scale>` slows the Round's clock between those Round seconds. `tools/steam/trailer.ps1` films the Steam trailer that way. (Godot's Movie Maker is no use here: it fixes its size when the engine starts, and on the hidden desktop the window starts at 1280x720 until the probe resizes it.)

`--endless-check` is pinned (`Run.pinned`): the common dice follow `--seed`, `Run.now_ms()` counts the frames' own time instead of the wall clock, worker results (nav bake, scenery, crowd paths, sign prints) are taken at the first asking, and no budget reads the machine's speed. One seed then plays out the same way on a loaded machine as on an idle one. New code that times by the wall clock or polls a worker should use `Run.now_ms()` and `Run.task_done()` so that it stays pinned too. A script the quick suite compiles (`tests/run_checks.gd` is a `--script` run, compiled before the autoloads exist) cannot name `Run`: it preloads `scripts/game/run_clock.gd` as `RunClock` and calls the same two through it. See docs/work/tests/STEADY.md.

Each invocation writes logs and private user data beneath a unique `builds/test-runs/` directory (`-OutputRoot` changes it). The runner keeps a `.gdignore` in `builds/` and the output root so the editor never imports run output. It sets `APPDATA`, `LOCALAPPDATA` and the XDG folders before Godot starts, so a check cannot overwrite the player's settings or saves, and passes `--audio-driver Dummy` unless `-Audible` is given.

At most two headless engine processes run concurrently through the runner; rendered runs are exclusive. The runner bounds lock waits and execution, returns nonzero on failure, and kills its child engines on timeout or exit. A script printing PASS before crashing is still a failed run: the runner scans the engine log and both output streams, and any `ERROR:`, `SCRIPT ERROR:` or parse error fails the check. Warnings are counted and shown. Add `-Verbose` to include the engine’s shutdown diagnostics in `stdout.log`.

## Playground

Run `playground.bat executioner` for a windowed fight with normal controls. Extra arguments go to the Round. The playground requires the debug editor executable and is unavailable in exports. It uses a separate save slot and the Town's open square ground, or the Harbour's quays with `--area=harbour`. The Area clock stays at zero. There are no street encounters, pickups or Perk hands.

| Flag | Effect |
|---|---|
| `--playground=<kind>[,<kind>...]` | Spawn the named hunters about 12 m away. Use the keys in `bosses/roster.gd`. Each is a Master unless marked `:journeyman`, as in `executioner:journeyman,doctor`. An Elite is named in lower case (`butcher`, `leper`, `sexton`, `bear`, `manticore`, `knight`, `houndmaster`, `torchbearer`); `<elite>:<elite>` is an Anointed that carries the second one's blow, as in `manticore:knight`. The batch file takes this list as its first argument. |
| `--rats=N` | Start with N followers and replace losses throughout the fight. Defaults to 80. |
| `--god` | Protect the Lead Rat from damage. |
| `--playground-respawn` | Bring each defeated hunter back three seconds after the fall. |
| `--playground-no-intro` | Skip the boss's announcement and entrance card. |
| `--endless-probe` | Hold position. Without a frame recording the probe runs for at least 45 seconds, allowing 10 seconds per listed move. Override the duration with `--limit=<seconds>`. |
| `--playground-lead=circle` | In a probe, walk slowly around a circle of radius 5 m. |
| `--playground-moves=<move>,...` | Give the first hunter an opening sequence, then let it fight normally. A move out of reach stays queued while the hunter walks. |
| `--area=harbour` | Stand on a row of the Harbour's quays instead of the Town's square: their water, its walls and the moored boats, with no buildings. `--area=pits` stands on the Plague Pits' square: its trenches, great pyre, gibbet and bell, with no buildings. `--area=countryside` stands on the Countryside's stubble: its rows and the road's ruts, with no hedges, stooks or buildings. Any other Area keeps the Town's square. |
| `--playground-frame[=<metres>]` | Hold the view halfway between the Lead Rat and the first boss, including Elites, the Church, the Gatewarden and Wrath. A number sets the minimum view height in metres. The larger figures also ask for room of their own. |

| Hunter | Moves | Master only |
|---|---|---|
| All | `walk=<seconds>` (stand briefly, then walk), `bite` (show one flinch while open), `ward`, `ward=<seconds>` (a Ward broken after that long, as `exhausted` breaks one at once), `exhausted`, `death`, `barrage` (those with one: not the Fumigator) | |
| Quarantine Master | `pen` (a pen marked where his turn would put it), `boat` (the nearest moored deck set alight, rats aboard or not; needs `--area=harbour`) | `gavel` (Order! strikes within 3.4 m), `cordon` (a 9 × 0.9 m chain lane starting 1.2 m ahead, leaving no wall) |
| Net-Caster | `net` (a cast where his turn would put it; it hauls only if it catches rats, so give `--rats=`) | `bolas` (the ring from 3.4 to 5 m, safe inside), `trawl` (an 8 × 2.2 m lane that pulls followers to his feet and releases them immediately) |
| Executioner | `arc` (one swing), `block` (leap), `dash` (his barrage) | |
| Fumigator | `pot`, `pots` (one or two pots, their smoke downwind), `fumigate` (the cloud round him). He has no `barrage`. | `jet` (9 × 1.6 m lane starting 1 m ahead), `censer` (2.2–4.6 m ring, safe at his feet) |
| Gravedigger Captain | `dig` (a trench that caves in 4.55 s after opening). Use `dig,walk=3` to see him give the order while walking. | `tamp` (2.8 m radius centred 2.6 m ahead), `spadeful` (three clods in a fan 7 m ahead) |
| Bone-Burner | `hurl` (a bone drawn from his pyre and thrown where his turn would aim it, two every third throw) | `club` (Thighbone, 2.6 m radius centred 3 m ahead), `skull` (three bounces at 3.5, 6.5 and 9.5 m, 0.25 s apart) |
| Field-Burner | `line` (one line of fire marked upwind of the Lead Rat where his turn would put it, with its gap), `pincer` (the two that close on him from either side); a layout that would seal him in waits for the next turn | `sheaf` (four circles of radius 1.5 m downwind, 2.4 m apart, bursting 0.2 s apart), `round` (1.8–4.4 m ring, safe at his boots) |
| Mother of Cats | `pour` (her skirts ringed, then two cats poured out, three every third; it waits while six of hers live) | `claw` (4.5 m arc, safe inside 0.6 m), `tom` (a throw to the Lead Rat's marked spot, radius 1.9 m, then a one-second run back) |
| Rat-Knotter | `snatch` (the grab marked in the swarm's nearest edge; it catches only with `--rats=`), `swing` (the knot swung at the Lead Rat, its reach and width by the rats in it) | `flail` (radius 2.4 m at 85% of his reach), `whirl` (ring from 1.4 m to his reach). Use `snatch` with followers first to put rats in the knot. |
| Rat-catcher | `whistle`, `bait`, `sweep` (taunt then rage), `rage` (swing alone) | `drop`, `snare` |
| Plague Doctor | `flask`, `vapour`, `bleed` | `gape`, `lance` |
| Piper | `note` (one S, square ends, first capture after 0.99 s), `curtsy` | `reel` (square frame, half-sides 2.2 and 4.2 m), `leap` (4.4 m square) |
| Every Elite (in place of the hunters' list) | `walk=<seconds>` (no blow for that long), `strike` (its blow at its next turn), `bite` (one flinch, 3 Infection), `death` | |
| Butcher | `chop` | |
| Leper | `embrace` | |
| Sexton | `coffin` | |
| Starving Bear (`bear`) | `rush` (5 m charge to a bite), `eat` (drops a Crowd Corpse for the Bear to stop at for 1.5 s), `maul` (both paws, radius 2.2 m) | |
| Manticore (`manticore`) | `spines` (five lanes in a 60° fan, then ten seconds of caltrops), `pounce` (4 m leap) | |
| Knight | `thrust` (both lunges, the second aimed 0.4 s into the first warning). Use `strike` for the arc and wall. | |
| Torchbearer | `hurl` (the brand rolls 3 m to lay a 5 m fire line for 8 s, falling back to the sweep if no line is safe) | |
| Houndmaster | `dogs`, `jaws`, `fire` (the Lead Rat walks within 3.4 m for the jaws and beyond 5.6 m for the fire first). After 1.1 s the three fireballs travel along their lines to the circles. Use `jaws` for the triple bite and `bite` for the flinch. | |

The Church, the Gatewarden and Wrath use the open Town square by default. Omit `--area`. The Cherub, Archangel and Forsworn bring their own seals. The Forsworn uses the centre of his ring in place of the tree. Use the street encounters for the Inquisitor, Bell and Reliquary. These bosses bypass the roster. Give each kind at most once and choose one Wrath form per launch.

| `--playground=` | `--playground-moves=` |
|---|---|
| All kinds below | `walk` (two seconds) or `walk=<seconds>`, `bite`, `death` (last). A stationary probe lets the Lead Rat back away during a walk to give the boss room. Flying bosses drift or return home. |
| `inquisitor` | `raise,strike` (cross), `cast,haul,pull,stagger` (chain, hook, hand-over-hand pull, then snap it to open him), `brand` (7 m cross at his boots), `sentence` (three crosses at 6, 10 and 14 m, 0.3 s apart), `great` (great cross). The stationary probe also backs out for a close cast. |
| `bell` | `ring` or `toll` (wind, toll and hang), `run` (cart rolls 12 m in 0.8 s along a 13 m lane, 2.4 m either side), `knell` (2.2–6.5 m ring), `great` (great toll). Death takes the last ringer. |
| `reliquary` | `bearers` (two seconds of carrying), `blaze` (open and sweep the light), `hand` (the saint throws a bone at a 2.4 m spot that burns for two seconds), `setdown` (drop the shrine, 2–5 m ring), `great` (great sweep). The bite goes through a bearer to the shared meter. |
| `cherub` | `plough` (fly to the furrow first), `roar`, `rise,stoop` (including the hunt), `dart` (across a 3 m lane and back), `sweep,name` (sword and mark), `ways` (four 2.6 m lanes, then the diagonals and the name). Allow the full bow after each pattern. |
| `archangel` | `sweep`, `fan`, `cross`, `rain`, `wheel`, `eyes`, `judge` (judgement), `eyeline`, `close` (wings cut both outer thirds of the seal), `field`, `fan2`, `star`, `sweep2`, `wheel_eyes`, `tempest`, `cleave` (a 3 m lane down the page, then the feathers return). Each uses the first plan containing that cast. |
| `forsworn` | `drag`, `cut`, `round` (2.5–10.5 m ring, then a seal opens for 1.2 s), `plant`, `split`, `gaze`, `hooks` (five lanes out and back together), `reach` (includes the haul). |
| `gatewarden` | `chop`, `delayed`, `sweep`, `thrust`, `lantern,dash`, `hook` (9 m line, hauls the Lead Rat to 2.5 m), `knock` (three knocks at 0.95, 1.55 and 2.15 s covering 0–2.5, 2.5–4.5 and 4.5–6.5 m), `roar`, `leap` (solo crouch, leap, drop and landing), `spent`. Try `thrust,hook,spent,delayed,knock` for the two new second-phase rounds. The Watch stays away. |
| `wrath:great_crow` | `warn,rush`, `stoop_sun,drop` (dives straight down on a 3 m radius circle after 1.6 s) |
| `wrath:tide` | `warn,rush`, `undertow,drag` (1.35 s warning along the same lane in reverse after a missed break). Use `--god` to let a stationary Lead Rat avoid the break. |
| `wrath:great_bubo` | `burst`, `spatter` (three circles of radius 1.8 m, 3 m apart, after 1.5 s) |
| `wrath:danse` | `warn,rush`, `ring,close` (six Young close a 1.2–4 m ring after 1.6 s) |
| `wrath:maw` | `pounce`, `bellow` (6 m cone, half angle 0.55 radians, after 1.35 s) |
| `wrath:drowned` | `warn` or `slam` (the warned limb slam), `sweep` (9 m arc, half angle 0.7 radians, after 1.2 s) |
| `wrath:rat_wheel` | `warn,rush` with `spin` at the rush, `bound,leap` (three landings of radius 2.45 m, 4 m apart at 1.35, 1.65 and 1.95 s) |
| `wrath:rat_king` | `warn,rush`, `crush,fall` (4 m radius circle after 1.5 s) |
| `wrath:wyrm` | `warn,rush` or `gather,gape,roar` (the roar starts its rest), `wide,gout` (7 m arc from the jaw, half angle 0.6 radians, after 1.5 s) |
| `wrath:rider` | `warn,rush` or `rear,ride`, `reap,ring` (one circuit of a 2–4.4 m ring in 1 s after a 1.5 s warning) |

Ask for a later phase alone to run the whole lead-in, or list successive phases to log each in a single attack. For instance, `dash` starts with the lantern warning. `lantern,dash` prints both starts. Two names for the same Wrath phase can share a frame. A wrong move prints `PLAYGROUND REFUSED` with that boss's list. These kinds ignore `--playground-respawn`. There is no Trophy or victory page.

To rehearse the release and contact drawings, start with `--endless-probe --god --rats=0 --playground-no-intro --playground-frame --seed=43 --limit=12` and add one row per run. Check for each `PLAYGROUND move=` and a final `PLAYGROUND PASS`. Headless runs check the sequence. Use a film to judge the drawings.

| Arguments | What to watch |
|---|---|
| `--playground=wrath:great_bubo --playground-moves=burst` | The enemy pigment on the rupture and the black flame with a bone heart. |
| `--playground=reliquary --playground-moves=hand` | The relic leaves the open palm and lands on the original spot. |
| `--playground=bell --playground-moves=toll` | The ringer drops at the rail and returns to his post after 0.3 s. |
| `--area=pits --playground=fumigator --playground-moves=censer` | The spent ring follows both edges of the warning. |
| `--area=pits --playground=bone_burner --playground-moves=skull` | The sockets stay visible through all three flights. |
| `--area=pits --playground=gravedigger_captain --playground-moves=spadeful` | The broad faces of the three clods stay in view. |
| `--playground=gatewarden --playground-moves=hook,knock` | The haul ends before the three knocks travel outwards. |

Add `--steady` to the three Pits runs to exercise the figure sockets and token rotations headless. `--endless-check --boss-review --seed=43` also exercises Burrow through the Hook, a haul across the lantern's oil, a haul against the shut gate and a return through a spent Knock beside it.

Wrath flinches on a Bite and falls for 1.3 s on defeat. A forced move skips the ordinary two turns between new attacks. Asking for Undertow alone still plays the break first and retries until it misses. Try `--playground=wrath:tide --playground-moves=warn,rush,undertow,drag,walk=2,bite,death --god --rats=0 --limit=21`. Outside the playground, use `--endless-check --boss-review --seed=43` for the tells and contacts, and `--endless-check --rites-check --wrath-check --seed=43` for oaths, Temptations, Elite minutes, hostile Patrons and their rewards.

For a clean film use `--endless-probe --god --rats=0 --playground-no-intro --playground-frame --seed=43`. Add e.g. `--playground=cherub --playground-moves=plough,roar,rise,stoop,sweep,name,walk=2,bite,death`. The `PLAYGROUND seen` lines give the projected centre and phase, including during the fall. For a headless rehearsal allow time for warnings and recoveries with `--limit`. The rendered recorder stops at `--frames` even if moves remain.

An Elite is worn through the real `elite_roster.gd` `wear()` and fights with its own `elites.gd`; the Crowd runs for it, but sends nobody else. Its moves are taken at its free turns, when its rest after a blow is over. `strike` asks for the original attack of the kind whose turn it is (the Bear, Manticore and Cerberus choose by their normal rules). The Lead Rat walks into range for a named move. An Anointed accepts moves from both kinds and waits for the right turn, letting the other kind attack in between. Try `--playground=knight:butcher --playground-moves=strike,chop,thrust,strike,bite,death`. The `PLAYGROUND move=` line gives the acting kind and adds `blow=` for named attacks. While the first Elite still has moves to show it takes at most 0.4 Infection a second from the rats, so that it lives to show them; `death` and the end of its moves give it back its own. `--playground-respawn` does not bring Elites back. In a film each drawn frame also prints `PLAYGROUND seen frame=<index> x= y= phase=`, where the first Elite stands in the picture and what its fight is doing, so that contact sheets can be cut round it; a first Master or Journeyman prints the same line, its `phase` his action.

A forced Ward spends no Infection threshold, even for a Journeyman. Put `ward` last to watch a rule that requires player input. Put `exhausted` immediately after it to break it at once, or use `exhausted` alone for the same exhaustion and Shrug. The empty square has no patient, so a scripted `bleed` plays through the interrupted drain without healing. Use `death` last unless respawning. Allow time for the fall and any long walks with `--limit`.

To compare fire in both directions use `--playground=houndmaster:torchbearer --playground-moves=fire,hurl` and `--playground=torchbearer:houndmaster --playground-moves=hurl,fire`. Compare the three straight shots with `--playground=houndmaster --playground-moves=fire`. A hound borrowing the hurl spits a single ball. For the new beasts try `--playground=bear --playground-moves=rush,eat,maul` and `--playground=manticore --playground-moves=spines,pounce`. Use `--god --rats=0 --playground-frame=16 --seed=43 --endless-probe` for each.

Headless example

```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -LockWaitSeconds 600 -Arguments @('--endless-probe','--god','--playground=executioner','--playground-moves=arc,arc,arc,block,dash,ward')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -LockWaitSeconds 600 -Arguments @('--endless-probe','--god','--playground=houndmaster:manticore','--playground-moves=jaws,strike,fire,bite,death','--limit=40')
```

Film the leap and the Axe sweep on the runner's hidden desktop

```powershell
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 480 -LockWaitSeconds 600 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--god','--playground=executioner','--playground-moves=block,ward','--frames=600')
```

Each scripted start prints `PLAYGROUND move=<move> boss=<kind> age=<seconds>` in `endless/godot.log`. A film adds `frame=<index>`, the zero-based number in `f000000.jpg` and following frames. Use that number for cuts. The playground's age stops for the entrance page and follows slow motion. The recorder keeps rolling. The usual `--frames-zoom` and `--frames-slow` options work here too.

## Measuring a crowded Round on Windows

Install the Godot 4.6.3 Windows release templates and build both native targets. Use the same DLL and pack throughout a comparison. The runner exports the current checkout into a private directory and stages its template and native library there. Only that directory has the Round override. Choose the run directory printed by the pack step. The example uses its name in place of `<run>`.

```powershell
./native/build.ps1 -Target both
./tests/run_tests.ps1 -Check release_pack -TimeoutSeconds 160
$exe = (Resolve-Path 'builds/test-runs/<run>/release_pack/Plaag.exe').Path
$lap = @('--endless-check','--rites-check','--street-laps','--late-build','--seed=43')
./tests/run_tests.ps1 -Check endless -PackedEndless -Godot $exe -Rendered -Resolution 1920x1080 -TimeoutSeconds 160 -Arguments $lap
./tests/run_tests.ps1 -Check endless -PackedEndless -Godot $exe -Rendered -Resolution 1920x1080 -TimeoutSeconds 160 -Arguments ($lap + '--live-stream')
```

The first route pins worker completion in the same way as other checks. The second uses the game's ordinary worker schedule during the laps. Removing `--late-build` gives the original populated street without the staged Rat Wheel kit. With the kit, the driver grants 20 Perks, seeds Bloaters and repeatedly aims and holds Surge. The camera, elapsed time, population replenishment and scripted movement make this a stress measurement. Each lap is ten wall-clock seconds. Never use `-FixedFps` to time it. Adding `--film-check` captures the action for visual inspection and invalidates timing comparisons.

Read `RITES_STREET` for throughput and p95 frame time. In `LAP_COST` the first fraction is the share of frames slower than 8.33 ms. The times after p99 are median and p95 in milliseconds. Physics and idle classify complete frame intervals by whether any physics step occurred. The other columns sample subsystems and can overlap. A passing check establishes the setup and a clean run. It does not impose a speed threshold.

## Adding or changing a check

A check is a `tests/<name>.gd` script that `extends SceneTree`, prints one summary line and calls `quit(failures)`. Register its name in the runner's `$suites` or `$extra` list; there is no discovery. Keep one small check only when it protects an important invariant, concrete regression or difficult edge case, and use real production scenes and components rather than mocks.

For the handoff, record starting state, command or actions, observed result, process exit, duration, log location and remaining limitations. Run the affected flow in the actual game at the end.
