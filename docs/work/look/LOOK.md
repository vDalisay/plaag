# Look lane: three value ladders to choose from

The user is weighing the street's values against 20 Minutes Till Dawn: enemies in grey, white and black, with red kept for the HUD, bosses and danger. Today the parchment ground, the hatched grey houses, the props and the townsfolk all sit in the mid-greys, and the enemy gets lost among them. This lane builds three trial looks beside today's as a dev switch, using the game's own inks, and films them so the user can choose.

The switch is `--look=today|quiet|night|dusk` (after `--`). The default is `today`, and it runs today's code path unchanged. Every new branch is gated on the global shader value `ink_look`, which stays 0 unless the flag is given.

## Films

All films are in `films/` (3440x1440, JPG 85). For each scene, every look was taken in one run with the Round paused between them (`--film-looks`), so the four prints show one moment:

- `look_<today|quiet|night|dusk>_street.jpg`: a mid-run street. The carrion bot runs on seed 43, filmed at 135 s (level 8). It shows the swarm with the Lead Rat, a Black Knight (an elite) beside it, market townsfolk, striped awnings, torches and a strip of cobbles.
  - Level 8, not 10: in the same run, the later moments (145-165 s) were covered by the gorge frenzy or had no elite near the swarm.
- `look_<...>_fight.jpg`: a late fight. The Plague Ship is awake 12 s after waking, with 300 adults, Exterminators, the Bell, archers and their marks.
- `sheet_street.jpg`, `sheet_fight.jpg`: each scene's four looks as a 2x2 sheet (today, quiet / night, dusk), with each name small in the lower left.
- `before_street_1920.jpg`, `before_street_3440.jpg`: horde's street (3d4d960), taken for the identity check.
- `after_<look>_street_1920.jpg`: the four looks at 1920x1080.

Commands (all through `tests/run_tests.ps1 -Check endless -Rendered -Resolution 3440x1440 -Command ...`):

- street: `--endless-probe --bot --build=carrion --seed=43 --repeatable --film=135,145,155,165 --film-looks --limit=168` (frame `t135`)
- fight: `--endless-probe --preview-build=ship --bot --god --perf-adults=300 --start-at=420 --seed=43 --repeatable --film-awake=10,12,14 --film-looks --limit=438` (frame `a012`)

A rendered run does not repeat from one launch to the next, because the bot reads real frame times. Two launches of the same command reach different streets, which is why all four looks are taken inside one run. To see a look live: `--look=night` on any launch.

## What each look changes, and where

One global, `ink_look`, carries the choice. It is registered in `scripts/style/ink_style.gd` and set from the command line by `scripts/style/look.gd`. These files read it:

| Where | quiet | night | dusk |
|---|---|---|---|
| The page, `shaders/ink/page.gdshader` (`look_inks`) | four tiers: black, a pale grey (`8a8175`), cream lifted toward bone (`f1e7ce`); narrow seams | four tiers: black, a street ink near black (`27221e`), today's fourth ink, and the paper's cream as bone. A page line that falls in black on a figure (not on the street) is cut in bone | four tiers: black, dark grey (`4a433b`), mid grey (`857c70`), bone |
| All three | the street prints in the look's inks from the first second, with no colour drain. Our red and the enemy's ink are still read from the street and kept |||
| Street surfaces: `ink_surface_shared.gdshaderinc` (houses, props, cloth, townsfolk), `town_ground.gdshader`, `ink_water.gdshader` | no colour. Houses and props are squeezed into display 0.74-0.98, ground 0.80-0.97, townsfolk 0.40-0.96, water 0.55-0.98. Hatching at 0.6, ground marks at 0.35, cast-shadow ink 0.2 (today 0.56) | no colour. Houses and props 0.20-0.42, ground 0.19-0.23, townsfolk 0.30-0.62, water 0.18-0.40 | no colour. Houses and props 0.36-0.62, ground 0.49-0.55, townsfolk 0.30-0.74, water 0.34-0.64. Hatching at 0.6, ground dirt at 0.25, cast-shadow ink 0.35 (today 0.56) |
| The street marks itself for the page | roughness is 0.5 instead of 1. The ink shaders have no specular, so this costs nothing. The page reads it to keep night's bone line off houses, props and townsfolk |||
| The Colony, `swarm_rat_vat.gdshader` | as today | fur multiplied by 0.3, down to true black under the street's near-black, so the page cuts its lines in bone | as today |
| Foes, `ink_titan.gdshaderinc`: the `foe` instance value on prey_figures' cats, dogs and rival rats, and `#define FOE` in the five `ink_exterminator*` shaders (Exterminators, hounds, Elites, the Church's cast) | black mass to grey (0.46), bone kept, black rim | black mass to grey (0.52), bone kept, bone rim | black mass to bone (0.88), cuts to the hatched seam under bone (0.74), black rim |
| The Watch's cloth (crowd vertex colour in the enemy key) | a foe's value: 0.30 | 0.56 | 0.92 |
| Prop flames, `ink_flame.gdshader` | rim grey `756e63`, body `ccc2ab`, core bone `f5ebcc`, inside today's black pen line ||| 
| Flat townsfolk marks in the key, `crowd_figures.gd` via `Look.street_flat` | mob torch fire in bone `ece0c4`; pole cloth and the ratter's cudgel ring in grey `8a8175` |||

The HUD is not touched. The dev route that filmed the sheets is `--film-looks` in probe.gd. It skips the plate shots, which would overlap.

## What turned grey and what kept its colour

Turned grey or bone in every trial look:

- every colour of the street surfaces: red, madder and ochre roofs and thatch; striped and plain awnings; blue tiles and cloth; indigo, sage and green leaves; water's blue; the market's stalls;
- the townsfolk's cloth, including the cloth of the Watch, lantern watchmen and unplated guards, which today prints in the enemy key;
- prop torch and brazier flames. Choice: a bone core, a light body and a grey rim, all inside today's black pen line, so a flame reads as a lit shape and not as a mark;
- the mob's torch fire (bone), the pole cloth on those who hunt the Lead Rat or ring an Exterminator, and the ratter's cudgel ring (grey).

Kept as today (these renders do not decide ADR 0005):

- the enemy's ink:
  - telegraphs and areas (vfx_area), volleys, and archer and trebuchet marks;
  - boss trim;
  - the 2 px enemy edges on Elites, Exterminators, hounds, cats, dogs and rival rats;
  - the danger rings round the townsfolk (`crowd.gd` DangerZone, kept by its key albedo);
  - bars and the HUD's boss gauge;
- our red: the HUD, bites, blood, mouths and eyes, the Lead Rat's red line and blaze, our crows' line, and the Surge ring.

Unsure, noted rather than decided:

- The code describes the pole cloth as the mark "on those who hunt the Lead Rat", which makes it arguably a danger badge. It went grey as the coordinator asked.
- The townsfolk's shout strokes (`crowd_figures.gd` `_shout`, three strokes over a head) stay in the key, because an alarm reads as danger.
- The Lead Rat's yellow crown stays.
- `deep_figures.gd` draws with the crowd shader, so the trial looks treat whatever it draws as townsfolk. Nothing it draws appears in these films.

## Frame cost

Not measured, because the lane ran out of weekly usage. No pass was added. In the trial looks only, the page reads one more texel per pixel (the normal-roughness buffer); every other change is a uniform branch in an existing shader. In `today` the extra work is a handful of untaken branches. Before any look becomes the default, a 300-adult Ship fight should be timed (`--perf-adults=300`) in today and in that look.

## Checks

- `--endless-check`, headless: seed 43 PASS (ENDLESS_FLOW checks=49 failed=0, 10 s); seed 57 PASS (49/0, 14 s).
- The quick suite: PASS (CHECKS_QUICK checks=66 failures=0).
- The rendered films (after at 1920, before at 1920 and 3440, the look films at 3440): every run PASS.
- Identity: `today` takes horde's code path unchanged. All new code sits under `ink_look > 0.5`; `look_lines()` returns exactly 1.0; the ground-mark factor is exactly 1.0; roughness stays 1.0; the swarm and foe branches are not taken. By eye, the horde frames `before_street_*` and the `today` frames print the same page. A pixel comparison is not possible, because two rendered launches reach different streets.

## Weak spots

- **Night**
  - The flames are the brightest thing on the street: white teardrops pull the eye as hard as the foes do.
  - The cobbles print in the fourth ink and stand out as a mid-grey block.
  - Grass tufts, bones and prop edges carry pale outlines that speckle the dark.
  - The swarm's bone rims are moderate, and there are no bone eyes: the rats' eyes are drawn red, and red is ours to keep. The swarm reads as a black mass with bone flecks against a near-black street. It holds, but not by much.
  - Boarded houses' X planks and some trees are drawn by shaders outside the street family, so they get bone lines and pop.
  - The Lead Rat is still easy to find: its red line and blaze carry it, with the crown above.
- **Quiet**
  - The game's final palette pass, which is untouched, tints the near-white ground cool blue-grey. This is closer to snow than paper.
  - With hatching cut back, houses are white boxes with black outlines and lose the woodcut's cut texture. The street looks drawn rather than cut.
  - The swarm and foes are clearly strongest. This is the closest to the brief.
- **Dusk**
  - The foes' cuts are faint: a bone foe reads as a pale shape with a thin black rim and little inner drawing.
  - A dead, turned-over print may read like a live foe.
  - The ground is flat and calm, as asked, and the black swarm and bone foes stand out well.
- **All looks**
  - The Watch drawn by the crowd shader get only a value cue (a foe's value), not a foe's rim.
  - The pole cloth went grey.
  - The street frame is level 8 rather than 10.
  - The fight frame's enemy count is moderate.

## What it would take to make each look the default

- **Quiet** is the nearest to ready.
  - It needs the final palette pass warmed or made look-aware, so the ground is paper and not snow.
  - It needs one more pass on house cutting, so houses keep some woodcut texture at low contrast: a lighter hatch on roof backs rather than thinner lines everywhere.
  - Then a playtest to check that the foes' grey sits far enough from the townsfolk's pale grey in a crowded market, plus a frame-cost check.
  - The art (figures, plates, the HUD) needs no change.
- **Night** needs the most.
  - Flames, cobbles and the small props' pale outlines must be pushed down, so that only foes and the swarm carry light.
  - The non-street shaders (boarded houses, trees, the hellmouth's ground) must join the street mark.
  - The swarm needs a deliberate bone rim (a rim term in the rat shader rather than the page's line), and probably bone eyes. Bone eyes go against "eyes are red and ours", so the user would have to choose.
  - The plates and the HUD were drawn for parchment and would want a night check.
  - This is several days of art work, not a switch.
- **Dusk** is close in mechanics.
  - The foes need their inner cuts drawn darker at bone value, perhaps a hatched seam that holds under 0.88.
  - Dead prints need to drop out of the foe ink, so they stop reading as live.
  - The mid-grey ground is calm and cheap. Like quiet, it needs a frame-cost check and a crowded-fight playtest.

## quiet2 and night2: quiet and night with their cuts kept

The user asked for a quiet and a night that keep more of the houses' and the enemies' drawing. These are two more looks on the switch, `--look=quiet2|night2`. Each is quiet or night (`ink_look` 1 or 2) with a second global, `ink_look_detail`, set to 1 (registered in `ink_style.gd`, set by `look.gd`). Today, quiet, night and dusk are unchanged.

- **quiet2**
  - Houses and props keep their dark cuts. In `look_street`, kind 0 maps the value through `smoothstep(0.10, 0.45)` onto 0.15-0.98, so planks, timbers and windows fall to the pale grey or black and the rest stays near white.
  - They keep their full hatching (`look_lines` 1.0, not 0.6).
  - The ground's cast-shadow ink rises from 0.2 to 0.32 (`town_ground.gdshader`).
  - The cool snow tint comes from the game's final palette pass, which is shared by every look and by the HUD. Warming it is not a look-only change, so it is left as it is.
- **night2**
  - Houses and props are cut the other way, as on a white-line block. Their light parts sit in the street's near-black ink, and their dark parts (planks, windows, shingle lines) are cut in a low grey (display 0.50 to 0.22).
  - Their hatching strokes are drawn in that grey too, instead of black (`look_line_ink`; not on the townsfolk or the ground).
  - The edges of what is built print in the page's fourth ink (`page.gdshader`, the `built` mask), so a house reads as a building and not as a hole. The ground marks itself apart (roughness 0.25 instead of 0.5 in `town_ground.gdshader`), so a figure's outline over the ground stays black. In a first try the whole street took the grey edge, and every figure, the swarm above all, got a grey outer line.
  - Prop flames burn below the foes: rim `38332e`, body `665e54`, core `948c7a`.
  - The cobbles are now a faint pattern rather than a mid-grey block. This follows from the white-line cut, since cobbles are drawn as props.
- **Both:** a foe's cuts are drawn in black wherever its tone turns: `fwidth` of its value in `look_foe_ink`, `smoothstep(0.10, 0.30)`. The grey mass keeps its folds, face, weapon and armour.
- **Tried and taken out:** a bone rim on the swarm from the angle of the fur to the eye (an emission term in `swarm_rat_vat.gdshader`). Together with the first try at the grey edges, the whole swarm turned into a grey web and lost its black. A firm bone rim wants a drawn silhouette line in the rat's shader, which is art work for later.

Films (3440x1440, all six looks of one moment per scene, taken in one run): `films/look_quiet2_<street|fight>.jpg` and `films/look_night2_<street|fight>.jpg`. The sheets `films/sheet2_street.jpg` and `films/sheet2_fight.jpg` show quiet, quiet2 / night, night2. Their quiet and night frames come from the same new run, so each pair shows one moment. The older `look_quiet_*` and `look_night_*` frames are kept as they were. The street is the carrion bot on seed 43 at 135 s, level 10 in this run. The fight is the Plague Ship 12 s after waking.

Checks after these looks: `--endless-check` seed 43 PASS (49/0), seed 57 PASS (49/0), quick suite PASS (66/0), both film runs PASS.

Weak spots of the new pair:

- quiet2: a tree whose crown is dark prints as a solid black silhouette, which competes with the swarm. Roof hatching on pale roofs reads as a grey stipple more than clean strokes.
- night2:
  - Grass tufts and small props still carry pale outlines.
  - The swarm is as in night: a black mass with moderate bone flecks.
  - Townsfolk keep night's values.

## Round 3: cold, cold2, lantern, hardsun (looks 6-9)

The user liked quiet2 and night, and asked for an improved, colder today plus two high-contrast ideas unlike the others. Index 10 is kept free for a look being made on another branch. Each new look lives in its own `ink_look == N` branches. The trial-look code of 1-3 (and of quiet2 and night2) is now gated to `ink_look < 3.5`, so looks 6 and up start from today's page.

Shared by 6-9:
- Street surfaces lose their colour and keep their values (`ink_surface_shared.gdshaderinc`). Red and the enemy's ink are meanings, never a roof's or a coat's; danger rings keep the key.
- Prop flames are bone and grey (`ink_flame.gdshader`).
- The crowd's flat key marks are grey (`look.gd` `street_flat`).
- Foes, the swarm, the HUD, our red and the enemy's ink are as today.

The four looks:
- **cold (6):** today's three inks moved to slate (`page.gdshader`): black `080a0d`, grey `696e75`, paper `bfc4c9`. The paper is clearly not white. The black is deeper, and its split from the paper is cleaner: the dark cut is raised by 0.04 and the seam narrowed to 0.6 of today's.
- **cold2 (7):** cold, plus houses and props lifted toward the paper with their dark cuts kept in the grey (display 0.34-0.97). Because the darkest stops at the grey, a dark tree crown no longer prints as a black blot. Hatching is cut as whole strokes, not stipple (`smoothstep(0.30, 0.50)` on the strokes).
- **lantern (8):** today's page in a pool of light round the Lead Rat (`endless_lead_at`, from 6 to 15 world units), with night beyond it. Out there, today's tone is put at 0.55 into black, the street ink and the fourth ink, and the lines are cut in grey so shapes still read.
- **hardsun (9):** a white paper and solid black, nothing between: two tiers at 0.46. The district's sun drops to 26 degrees (`look.gd` `sun`, called from `district.gd`), so houses, props and figures throw long shadows, and the ground's cast shadows are solid.

Sheets: `films/sheet3_street.jpg` and `films/sheet3_fight.jpg` (quiet2, night, cold / cold2, lantern, hardsun). The sheet script is `docs/work/look/sheet.py`. It takes the looks in order, two rows, and the sheet is ceil(n/2) wide.

The round 3 frames are in `films/round3/` (all six from one run per scene: the street at 135 s, level 10; the Ship 12 s after waking). To rebuild a sheet with one more look added, put its `look_<name>_<scene>.jpg` in that folder and run:

`python C:\Users\Home\Documents\plaag-look\docs\work\look\sheet.py C:\Users\Home\Documents\plaag-look\docs\work\look\films\round3 street C:\Users\Home\Documents\plaag-look\docs\work\look\films\sheet3_street.jpg quiet2 night cold cold2 lantern hardsun <new>`

(Same for `fight`.) `--film-looks` films every look in `look.gd` `NAMES`, so a new index appears in the run's frames by itself.

Weak spots of round 3:
- **cold:**
  - The game's final palette pass, which is shared and untouched, pushes the slate toward periwinkle.
  - The cobbles are still a grey block, as today.
  - A dark tree crown still prints black, as today.
- **cold2:** the houses' pale fronts are close to the paper, so a house reads mostly by its outline and hatching.
- **lantern:**
  - The pool is a soft disc round the Lead Rat, so it reads partly as a vignette.
  - A foe beyond it is a black shape with grey lines on near-black, and is found late. That is the idea, but it is a gameplay cost to playtest.
- **hardsun:**
  - At 26 degrees the shadows of houses are long black wedges. Figures and swarm in them lose their silhouette (the 2 px enemy edge and the red line still show).
  - The flat bone of the HUD stands far apart from the white street.

## Round 4: lantern1-5 (looks 11-15)

The user liked lantern, but found the others too cold and blue. They asked for lanterns lit more like a vignette, with no detail falling away, on papers of varying whiteness in a slight yellow zone, never blue. Index 10 is a placeholder name ("neon") for the look being made on another branch, and prints today until that lands. lantern (8) is kept for reference.

How the variants are made:
- Each is today's page, so the cuts of houses, props and foes are today's. The street loses its colour, as in 6-9.
- The paper and grey inks are set against the final palette pass's blue lift. I fitted the pass from four measured frames: R ≈ 235R − 2, G ≈ 253G, B ≈ 217B + 67G + 3, in 0-255 output from 0-1 input. The printed paper keeps R ≥ G ≥ B.
- The light is a plain multiplicative vignette in screen space, from 0.55 to 1.3 of the half height (aspect-corrected). Every line and mark keeps its contrast. Red, the enemy's ink (telegraphs, edges, marks) and the HUD are laid on after it and never dim.

Measured page sRGB of open ground (`page_rgb.py`, street frame), in the lit middle / at the left and right edges:

| look | idea | vignette | lit | left / right edge |
|---|---|---|---|---|
| lantern1 | bright off-white, near neutral | 0.30 | 232 229 220 | 205 201 195 / 203 199 193 |
| lantern2 | bright off-white, a touch yellow | 0.45 | 230 223 205 | 187 180 170 / 183 177 167 |
| lantern3 | light cream-grey, cooler | 0.55 | 221 213 200 | 166 162 154 / 162 158 151 |
| lantern4 | parchment, yellower | 0.40 | 214 201 182 | 177 168 154 / 174 164 153 |
| lantern5 | darker parchment, strongest light fall | 0.65 | 197 180 162 | 135 127 115 / 130 123 112 |

Frames are in `films/round4/`; the sheets are `films/sheet4_street.jpg` and `films/sheet4_fight.jpg` (lantern, lantern1, lantern2 / lantern3, lantern4, lantern5). Measure any frame with `python docs/work/look/page_rgb.py <frame.jpg> ...`.

Weak spots:
- The five are close cousins. At sheet size the vignette in lantern1 and lantern4 is barely seen.
- Houses keep today's mid-grey, so on the darker papers (4, 5) the grey roofs sit nearer the paper.
- lantern5's edge falls to about 130, where a black foe at the very edge is found later than in the middle.
- The vignette is centred on the screen (the camera follows the Lead Rat), not on the swarm's mass.

## Step 1: lantern is Plaag's look; the trial looks are pruned

The user chose lantern (the original, look 8). It is now the default, and the switch holds only `today` (0, the old parchment page, `--look=today`) and `lantern` (1). docs/adr/0008 records the decision. Every other look's code is removed from `look.gd` and the shaders: quiet, night, dusk, quiet2, night2, cold, cold2, hardsun, the `neon` placeholder and lantern1-5. The shaders that only the trial looks touched are back to horde's own: ink_titan and the Exterminators' FOE define, swarm_rat_vat, ink_water, town_ground, prey_figures' `foe` value, and district's low sun. The films and sheets above stay as the record.

The removed looks live in git history:
- `1bb2635` and `a3a4347`: today, quiet, night, dusk.
- `4ed4d94` and `e4c6d78`: quiet2, night2.
- `f25ce57`: cold, cold2, lantern, hardsun.
- `71862ab`: lantern1-5.
- `e00e910`: the last commit that holds them all.

Lantern's pool is now measured on the screen round the Lead Rat's projected position: full to 0.30 of the screen height, gone by 0.70. It keeps its share of the screen at every zoom, so the pool no longer shrinks as the swarm grows and the camera pulls back.

### Danger-ink pass, boss bar and bosses in lantern

What changed:
- The boss bar's fill flashed bone on every hit. Under a long fight it read white, not as the enemy's ink. Now the fill is always the enemy's ink. A hit flashes bone only at the draining end, and three uneven black knife nicks cross the fill, so the strip reads cut, not ruled (`hud_marks.gd` `_draw_layered_bar`). The name, rims and stacked layers are as they were.
- The street drops its colour in lantern (`ink_surface_shared`). A danger ring keeps the key. Prop flames are bone and grey, and the crowd's flat key marks are grey (`look.gd` `street_flat`). Telegraphs, Cordon lines, elite and foe outlines, boss trim and marks keep the enemy's ink, laid on after the light, so they stay in it in the dark beyond the pool.

Boss films, in lantern at 3440x1440 (`films/step1/sheet_bosses.jpg`: catcher, doctor, executioner, piper / inquisitor, bell, reliquary, archangel). The Exterminators were filmed walking in with `--boss=<key> --boss-rats=150`, and the Church with `--church=inquisitor,bell,reliquary --church-film`. The Archangel is from the late film, before the boss bar recut.
- They read as distinct shapes: the Rat-catcher (cage box and trim), the Executioner (axe and hood), the Piper (pipe lines in the key), the Inquisitor (the great cross telegraph), the Bell (its cart with the key rim) and the Reliquary (the striped mass).

Art needed (Opus, per the woodcut-art skill):
- **The Doctor, walking in, at about 8 % of the view's height.** Done on `doctor`, 2026-12-06. The beak is one skin now, with one broad cut wrapped over its ridge from the hood to before the bend (`Knife.crest`, BONE_FAR). The crook is larger, with a copper collar at its neck and a strip down the back of the bend in the key. The Journeyman has his master's cut on his stub and a key cap on his cane's knob. Before and after are in `docs/work/modes/endless/bosses/films/doctor_lantern/` (`compare_dark_0061`, `compare_close_13`, `compare_sheet_19_dark`).
  - Still weak: under 22 m he is not printed again, so in the dark beyond the pool the page turns the beak cut, like every bone on him, to the fourth grey. It is the largest pale shape on him there, and the key on the crook is what survives. In the spent drawings and the bent strikes the body hides the beak, and the crook, the lancet and the flask carry him.
- **The Archangel, all poses.** It is still lace: many equal white feathers and key strokes that make a grey shimmer, which the woodcut-art skill already names. Group the wings into 7-12 large black shapes with three bone cuts, the key only on the blade and the halo's edge. It fills 12-25 % of the view.
