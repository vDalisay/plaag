# The Forsworn: the optional boss under the Hanged King's tree

Branch `forsworn`, cut from `horde`. It follows contrast-and-pressure.md Decision 16 and the GLOSSARY's Forsworn, King's signet and Hanged King, under the end-boss rules of Decision 14. It is built on `sealed_fight.gd`, as the Cherub is. It is not the Countryside's end boss: beating him wins nothing and offers no Walk on; the Countryside goes on, and its Cherub still comes at 15:00.

## 1. The design

Numbers are where tuning started; section 4 gives where they ended.

### Who and how he looks

The Hanged King's champion, who took the Church's oath and stood by while the daughter's land burned. The broken oath rots him and the Starstone's dream fills what is left. He is about 9 m tall (the Cherub is about 7.5 m).

- **One sentence, with a verb:** a knight bowed under his own greatsword, dragging it behind him through the furrows, his plate split down the front where something too big for it pushes out.
- **Silhouette at 40 px:** a tall wedge of plate with shoulders much broader than the hips, a hunched back, a ring of hooks standing round a helm that has no face, and a blade nearly as long as he is trailing from one hand along the ground. Nothing else in the game has the dragged blade or the hook halo. He shares nothing with the Archangel (wings, wheel of eyes) or the Cherub (four faces, four wings).
- **Masses:** 70 % black plate (the mass), the split down the breastplate and the helm (the counter-mass: the dark inside, cut with a few bone ribs of whatever is in there), one spark: the eye, bone with a red heart, and the enemy ink only on the sword's edge and the three oath seals.
- **The helm:** a great bucket helm with no slit; where the face should be the plate is torn open round a vast eye that looks out of the dark. Shut until Ward III (a crack of bone across it), open in Ward III.
- **The halo of hooks:** seven to nine black iron meat-hooks of three sizes on a broken ring behind the helm, uneven, one missing.
- **The greatsword:** a long black blade with a bone fuller cut down it and its edge in the enemy ink; its point drags a furrow. In the cut it is the line of action.
- **What is inside:** never seen whole. Through the split plate, black limbs of several joints with hooked ends; in Ward III they come out and reach across the arena (three, then four, then five), each a long tapering black limb with a bone cut along its top and a hook at its end. The eye looks down from among them.
- **The crows** know him: they sit on the tree, they ride on his shoulders while he hangs, and they dive on him.

### Finding him

- **The King's signet.** Any named Elite, in any Area, plain or Anointed, rolls once on its death: 3.5 % (`CHANCE`, church/signet.gd) to drop the signet where it fell. The roll is on the signet's own `RandomNumberGenerator` (seeded `hash([world_seed, "signet"])`), so no other die in the game moves. It lies where it fell until the Lead Rat walks over it (1.4 m), and never times out. Taken, it is carried: a small black ring on the HUD under the Colony's count says so, and it rides through Walk on in the run's snapshot (`signet`). Only one is carried; none drops while one is carried or once he is beaten in the run.
- **The Hanged King's tree.** Every Countryside run, a block of four streets round one back-to-back seam is the tree's lea: one open pasture shut in by hedges only along its roads and its outer sides (gates in each), no houses, no hedge inside, the dead tree standing where the four meet with the crows on it. The block is chosen by its own die (`hash([world_seed, "hanged_tree"])`) among the blocks 70 to 130 m from the start that are not a village green, and its four cells are reserved, so no rite, Square or green takes them and the same seed always puts it in the same place. The nearest hedge stands about 24 m from the trunk, so a ring of 21 m seals on open ground with nothing to clear.
- **Under the tree.** With the signet, the Lead Rat walking within 3 m of the trunk calls him, if no Church foe is fought and none is being announced. The signet is spent. Without it the tree is only a tree. While the signet is carried in the Countryside, an arrow at the page's edge points to the tree when it is out of sight.

### The arena

- He climbs out of the roots (2.8 s). His halo throws its hooks out round the tree, one after another from where he faces: 40 iron hooks driven into the ground at 21.45 m, in the enemy ink, linked by a sagging chain. That is the seal: the base's ring holds the Lead Rat in and the Crowd out, stops the Countryside's clock and the Vigilance director, and frames the whole ring. Rats that spill onto the hooks' band are torn, one whole wound per 1.0 s of dwell (not during a lull).
- The ring is centred on the trunk (not drawn toward the Lead Rat as a Square's is). The trunk is solid.
- The Church's hours wait while he is fought: no end boss is announced until he falls.

### The rule

Three Wards, a big bar of three layers split at 33 % and 66 % (pace 1.25, resistance x2.6, harder than the Cherub's 2.4). In each Ward his patterns make the swarm move, and the task is set on his body or his kit. When the task is done he stands exhausted for 14 s and the bar is open to its Ward's mark; biting it there brings a lull of 10 s, pilgrims fleeing across the ring as food (from where the ring meets the road). Every pattern is made of him and his kit and is marked in the enemy ink first; fire wounds by dwell, one whole wound a tick; blows are shielded by the Colony packed round the Lead Rat.

**Ward I, the Oath.** Task: bite out the three oath seals on his plate.

| Pattern | Made of | Marked | Then | The way out |
|---|---|---|---|---|
| drag | he walks a straight line ring to ring through where the Lead Rat stands, the greatsword dragging | the line, 2.2 s before he sets off | the point cuts a burning line 1.0 m either side behind it at 7.5 m/s; it burns 3.0 s | off the line, or cross behind once it is out |
| cut | he heaves the greatsword over and brings it down at the Lead Rat | a lane from him to the ring, 1.7 m either side, 1.7 s | a blow down the lane, then it burns 2.0 s | step out of the lane |
| plant | he drives the greatsword into the ground as a cross | four arms from the sword to the ring, 1.2 m either side, 2.0 s | fire runs out along the arms at 16 m/s and burns 2.4 s | a quarter between two arms |

He walks between them. After the plant he kneels at the sword as at his oath, his breastplate down to the ground: the next of the three seals is bitable for 7.0 s (a meter that climbs at most 12 %/s, half of it at 40 bite pressure, cleansing 0.4 %/s). Bitten out, the seal breaks and gives 8 % of the bar; not bitten out in time, he rises with what is left of it. Each round grows: the drag drags twice, crossing; the cut comes twice, the second at where the Lead Rat went; the plant throws the saltire 1.0 s after the cross. With the third seal out he is exhausted.

**Ward II, the Rope.** Task: bite through the three ropes that bind him to the tree.

He is hoisted on the tree's ropes as his king was, his feet 3.5 m off the ground under the great bough, swinging; three ropes run from him over the bough and down to three stakes driven 9 to 11 m from the trunk, a third of the ring apart. A rope can be bitten at its stake all through the Ward (cap 9 %/s, half 40, cleanse 0.4). A rope bitten through drops him 1.1 m and gives 8 % of the bar; with the last he falls out of the tree, exhausted.

| Pattern | Made of | Marked | Then | The way out |
|---|---|---|---|---|
| nooses | the tree's ropes let down nooses | a rope ring 2.4 m round on the Lead Rat, on the Colony's middle and on the stake most bitten, 1.7 s | the noose drops and hauls up what is in it (a blow; the Lead Rat is struck, the rats in it are taken) | out of the ring |
| crows | the crows dive on him from the ring's edge | six lanes from the ring to him, 1.1 m either side, 1.5 s | the crows rake down each lane (a blow) | between two lanes |

They come by turns, a pattern every 3.4 s. Each rope cut adds a noose and a lane; once a rope is through, a second volley of crows follows the first 0.9 s later, turned half a lane. The great bough is 14.5 m up and reaches 4.8 m out from the trunk, so he hangs clear of it.

**Ward III, the Split.** Task: blind the eye.

His plate splits from within, the helm opens, and the eye looks out.

| Pattern | Made of | Marked | Then | The way out |
|---|---|---|---|---|
| gaze | the eye looks down the arena | a lane from him through the Lead Rat to the ring, 1.9 m either side, with prints showing the way it will turn, 1.9 s | it burns along the lane and turns 0.6 rad over 1.8 s | step out of it against its turn |
| reach | what is inside reaches across the arena | three lanes from him to the ring, 1.5 m either side, one after another 0.3 s apart, 1.8 s | each limb slams down its lane (a blow), then is hauled back along it 0.6 s later (a second blow) | between the lanes, and stay out until the haul |

After them he bows and the eye comes down to the ground before him for 6.0 s: the eye can be bitten (cap 11 %/s, half 40, cleanse 0.4). Each time he lowers it again the patterns grow: the gaze becomes two, a V; the reach becomes four limbs, then five. Blinded, he falls.

**Exhausted.** As the Cherub's: on his knees for 14 s, the bar open; once that is spent, while he is still open, a ring of his hooks scythes round his knees every 4.6 s, marked first, so whoever bites him pays.

**Damage** (shares of the Lead Rat's health, shielded): drag fire 0.50, cut 0.70, cross fire 0.55, noose 0.60, crows 0.55, gaze fire 0.60, reach 0.75, haul 0.60, spent 0.45. Ceilings per blow (share of the Colony a blow may take): cut 0.09, noose 0.06, crows 0.08, reach 0.09, haul 0.07, spent 0.05. Fire: drag and cross 1 wound per 0.5 s of dwell, gaze 1 per 0.4 s.

**The fall.** He drops to his knees, then forward over the sword; what is inside goes slack; the crows come down on him. The hooks fall out of the ground, the lantern's pool opens, the Countryside's clock and Crowd come back. The Champion's Sword is given (the Perk's drop card; no picker), and the tree is only a tree again.

### What he gives: the Champion's Sword

A rare Perk (General, one stack) that nothing else offers: it is kept out of every random draw (`PerkDef.only_from = "forsworn"`, skipped in `shuffled()`), and his fall grants it directly. With it, pressing Surge drags a greatsword cut 16 m down the street the Lead Rat faces (stopped by a wall or hedge), over 0.4 s, 1.2 m either side: everyone it passes is bitten hard (90 x Might, the Nest's damage), and the line burns for 3.0 s behind it, biting again whoever stands in it (12 every 0.35 s). Once every 4.0 s (the Nest's Cooldown shortens it). A second kill of him gives Bones instead (the stack is full).

### Probe flags

- `--forsworn-start`: the Countryside run starts with the signet and the Lead Rat is put down under the tree after 1.5 s, so the arena seals at once; the probe stops the Church's own hours and ends 3.5 s after his fall, as the sealed-end chain does. With `--church-bot`, `--church-start=<n>`, `--church-film` and `--god` as for the Church's bosses.
- `--signet`: the run starts carrying the signet (for walking to the tree in a film).
- `--church=forsworn`: brings him straight in, at the tree where there is one.

### The Telling

The Telling's beat for his first fall (the champion standing by as the land burns) is settled but not built: story panels are on hold.

## 2. What was built

Commits on `forsworn`: 0814d1ea and c1eda248 (the behaviour), d24d8edb (horde merged in), 1782a620 (the art), and the commit holding this section (the tuning, the crown taken out of the tree, the films and sheets).

- **The sealed fight** (`church/forsworn_sealed.gd`, on `sealed_fight.gd` as the Cherub's is): the arena of 40 hooks, three Wards and their patterns as in section 1, the bites on seals, ropes and eye (`_task_soul`), the exhausted stand and the spent scythe, the lulls, the fall, the Perk. It faces by `heart.yaw`. The drawing alone turns him to the page (`_shown_yaw`, below), so nothing he aims moves.
- **The tree** (`church/hanged_tree.gd`): the lea, its solid trunk, the call under it, the crows' perches along the bough and limbs, the arrow at the page's edge while the signet is carried. `town/field_chunk.gd` and `town/chunk_round.gd` reserve its block.
- **The signet** (`church/signet.gd`, `church/signet_mark.gd`): its own die, the drop, the take, the HUD mark, the snapshot through Walk on (`round.gd`).
- **The Champion's Sword** (`data/endless/perks/champions_sword.tres`, `effects.gd`, `perk_def.gd only_from`).
- **The Church's hours** wait while he is fought (`church/schedule.gd`, `church/encounter.gd`).
- **Probe flags** as in section 1, and `stage_film.gd`'s `--church-stage=plates+forsworn` and `--signet-drop`.
- **Checks:** `check_flow.gd check_forsworn` (46 checks on the Countryside's streets, run by `--areas-check --area=countryside`), and in `check_areas.gd` the signet carried through Walk on.

## 3. What was drawn

All of it was cut by Opus with the Exterminators' knife and inked as the street's engines are. Nothing was drawn as a sprite or a flat board.

- **The Forsworn** (`bosses/forsworn_meshes.gd`, about 1,700 to 2,100 blocks a pose, 5 to 6 thousand triangles with the sword): poses stand0/1, walk0/1, climb, heave, drag, cut, plant, kneel, hang0/1, split, gaze, reach, bow, spent0/1 and fall0 to fall3. His plate is one black mass with its light cut along the tops of the pauldrons' lames. His helm is shut by a broken crack of bone until Ward III, then torn open round the eye (bone, red heart). His halo is a broken ring of iron hooks of three sizes, one missing. The greatsword is black iron with a bone fuller and the enemy's ink on its edge only. In Ward III the limbs from inside reach across the arena, each with a bone cut along its top and a hook at its end. The crows ride him while he hangs.
- **Turned to the page.** Facing away he shows no more than a three-quarter turn (`forsworn_sealed.gd _shown_yaw`, `SHOWN_FAR` 1.35 rad), so the hook crown and the dragged blade never go edge-on. While he aims (plant, kneel, cut, heave, gaze, reach, bow) he shows his true facing.
- **Nearer than the tree.** He and his held kit print 5 m nearer the eye than the tree (`forsworn_cast.gd NEARER`). The great bough is 14.5 m up, nearer the camera than his head, and his black would otherwise sink into it.
- **The Hanged King's tree** (`forsworn_meshes.gd tree`, about 1,200 blocks): a fluted dead trunk split at its head, the great bough he hangs from, a reaching limb, a back limb, a broken stub, five roots sunk in the furrows, the King's rope wound three times round the trunk and over the bough with its end frayed. An iron crown lay in the grass under it; it was taken out because at the arena's camera it printed as a small ring, the signet's own shape.
- **The King's signet** (`forsworn_meshes.gd signet`, 127 blocks): a black band, an octagonal bezel, a bone face with the gallows cut in it. It lies tilted up to the page so the eye sees through its band, rolled in its own plane so the seal stands up to one side (`signet.gd TILT`, `ROLL`). With the seal square on top it read as a padlock; stood on its band it printed as a black puck, the camera looking down through it.
- **HUD stamps** (`ui/woodcut.gd`, made by `forsworn/stamps.py`): `forsworn` (the helm, the shoulders, the ring of hooks with the enemy's ink on their barbs), `hanged_tree`, `signet` (a low ring with its seal standing off the middle; an upright pair of loops read as an 8 at the HUD's size).
- **His plate** (`plate_art.gd _forsworn`): seen from below by three pilgrims, the bough and the rope, the broken ring of hooks, one black body under one bone line, the eye through the split helm, the tabard with the gallows, the sword coming down at us in black iron with the enemy's ink only on its edge.
- **The Champion's Sword emblem** (`picker/src/things.py greatsword`): the greatsword with chips in its edge, the noose knotted on its grip, blood at its point.

Sheets in `forsworn/`: `silhouettes.png` (row 1, the knife's blocks all in ink at the gameplay camera's tilt, the Forsworn's poses face-on and turned, the Cherub's; row 2, film frames made flat black: the Archangel, the Cherub, the Forsworn hoisted by the tree and reaching), `light_masses.png`, `stamps_sheet.png`, `emblem_sheet.png`, and the tools that made them.

## 4. Where the tuning ended

Changed from section 1: the seal's meter `SEAL_CAP` 30 %/s over `SEAL_TIME` 8.0 s, the rope's `ROPE_CAP` 18, the eye's `EYE_CAP` 22, all at `TASK_HALF` 50 bite pressure (it was 40: at 40 a 60-rat Colony won seed 71 with 2 left). The drag runs at 10 m/s and the cross burns 1.8 s. The saltire lights 0.9 s after the cross. The cut's ceiling is 0.07 and its fire wounds 0.45. The rest is as in section 1.

The dodging bot, one run each: `forsworn/fsw_bot.ps1`, that is `--endless-probe --seed=N --area=countryside --forsworn-start --church-start=R --church-bot --limit=420`.

| Seed | 250 rats | 60 rats |
|---|---|---|
| 43 | won, 208.8 s; 30 left; 1 Lead hit | lost in Ward I at 44 s (a cross and a cut) |
| 57 | won, 198.7 s; 34 left; 1 hit | lost in Ward I at 70 s (two cuts) |
| 71 | won, 213.2 s; 24 left; 3 hits | lost in Ward I at 70 s (two cuts) |
| 89 | won, 381.6 s; 2 left; 4 hits, the eye lowered 13 times | lost in Ward I at 70 s (two cuts) |
| 101 | won, 201.9 s; 32 left; 1 hit | lost in Ward I at 44 s (a cross and a cut) |

Beside them, from their own notes, with the same bot:

- **The Archangel** (ARCHANGEL_SEALED.md): 250 rats won in 194.7 s with 7 left and 200.5 s with 3 left. 60 rats won both seeds, with 2 and 4 left.
- **The Cherub** (CHERUB_END.md): 250 rats won in 154 to 183 s with 27 to 97 left. 60 rats won two seeds of three.

So he lasts as long as the Archangel or longer, and he is the only one of the three no thin Colony beats. A good Colony wins every seed but comes out with 34 of its 250 rats at most. Runs vary a lot: on seed 43 the same build came out with 4 left at `TASK_HALF` 40 and 30 at 50. The rendered film (seed 57, 250 rats, the bot) won at 209.2 s with 25 left; at `TASK_HALF` 40, before the crown came out, it had won at 228.4 s with 7 left.

## 5. The signet: how often a run sees it

Each named Elite that falls (a rite's trial, plain or Anointed, in any Area) rolls the signet's own die once: 3.5 % (`signet.gd CHANCE`). Nothing else in the run moves with it.

Measured with the probe's own bot (`--endless-probe --seed=N --area=town --limit=900`), which loses the town before its end:

| Run | Lasted | Named Elites fallen | Signets |
|---|---|---|---|
| town, seed 43 | 484 s | 9 | none |
| town, seed 57 | 524 s | 7 | one, at the 3rd Elite; the Lead Rat took it at 211 s |

From the rites' schedule (first trial at 62 s, the gap shrinking from 45 to 25 s by 13:00, two at once after 9:00), a whole Area gives 15 or more. The chance of at least one signet is 1 - 0.965^n:

| Named Elites fallen | Chance of a signet |
|---|---|
| 8 (half an Area, as measured) | 25 % |
| 15 (a whole Area) | 41 % |
| 24 (the town, the Harbour and the Pits at 8 each) | 57 % |
| 45 (those three Areas whole) | 80 % |

The Countryside is the road's fourth Area and the signet rides through Walk on. So a run that reaches the tree has more often than not carried a signet there, and a run that dies in the town sees one about a time in four, without the tree to spend it at. Whether that is too often for a secret is for the playtest. A run started in the Countryside (as in the Countryside probes) died at 80 and 98 s with no Elite fallen, so those runs say nothing about the odds.

## 6. Checks

Run on `forsworn` at the art and tuning commit, with horde (e1963d5d, holding c0897f77 and 9a5561d1) merged in. Each endless run is marked FAIL by the runner for its `Parameter "material" is null` lines, so the counts are what was read.

| Check | Result |
|---|---|
| `--endless-check --seed=43` | 293 checks, run twice: 2 failed (Gnaws; the bell's great-blow dodge, 18 of 20 alive), then 0 failed. |
| `--endless-check --seed=57` | 293 checks, run three times: 1 failed each time. Black Lightning failed once, then the Inquisitor's great-blow sear cap twice (killed = seared + 1, then + 2). All three are known older flakes (CHERUB_END.md, INQUISITOR_END.md). |
| quick suite (`run_checks`) | PASS |
| `--endless-check --areas-check --seed=43` | 50 checks, 0 failed (the road from the town through Walk on, the signet carried). |
| `--endless-check --areas-check --area=countryside`, seeds 43 and 57 | 46 checks, 0 failed, on each seed (`check_forsworn` and the Countryside's streets). |
| `--endless-check --field-folk-check --area=countryside --seed=43` | 15 checks, 0 failed. |
| `--endless-check --field-hunt-check --area=countryside --seed=43` | 32 checks, 0 failed. |
| `-Check import` | PASS |
| the rendered film and the stage | PASS, no script error |

**The town, the Harbour and the Pits are unchanged** on seeds 43 and 57 until a signet drops. Every new line outside the Countryside is behind `field_ground`, the `forsworn` kind or the signet:

- The signet's die is its own.
- The Champion's Sword is skipped in `shuffled()` before the draft's die is drawn. It is General, so the lean's roll never sees it.
- The no-house street path in `chunk_round.gd` is new: a street with no house could not finish building before.
- `crowd.edge_marks` adds nothing without the tree.

This was read from the diff against horde, not measured with a layout dump. The main checkout is horde and was not to be touched.

## 7. Films

`films/forsworn/` holds the whole fight in 32 frames at 3440x1440, rendered on the hidden desktop from seed 57 with 250 rats by a run that won, and `sheet.jpg`, a contact sheet of every frame:
`tests/run_tests.ps1 -Check endless -Rendered -Resolution 3440x1440 -Arguments @('--endless-probe','--seed=57','--area=countryside','--forsworn-start','--church-start=250','--church-bot','--church-film','--limit=420')`

Frames: the plate and the seal, Ward I (idle, the drag, the cut and the plant with their warnings, a seal low, a seal out, exhausted), the first lull, Ward II (the hoist, idle, the nooses, the crows, a rope out, exhausted), the second lull, Ward III (the split, the gaze, the reach and the haul, the eye low), and the fall at 0.50, 1.45 and 2.70 s with the Champion's Sword given.

`films/forsworn/stage/` holds him beside the Cherub and a great rat at 13, 34, 55 and 70 m, the signet lying in the street, his plate and the Church's HUD stamps: `--endless-probe --seed=43 --area=countryside --signet --signet-drop --church-stage=plates+forsworn --limit=200`.

## 8. What reads weakest, what wants playtest, what is still to be drawn

**Weakest, worst first:**

1. **Hanging does not read as hanging.** From the gameplay camera his 3.5 m off the ground shows only as a gap to his shadow. The rope to his neck is short on the page, so in Ward II he looks as if he stands beside the trunk. Wanted: his feet visibly clear of the ground, a longer, heavier rope from the bough to his neck, perhaps his legs hanging slack.
2. **At 55 m the hook crown and the Cherub's wings are both spiky.** The two bosses part there by the dragged blade and his square shoulders. They are never on the same page, but the hooks could stand further apart and fewer.
3. **The tree's split head echoes his hooks** in silhouette. When he stands at the trunk the two blacks are parted only by his bone line.
4. **His plate** is the Church's outline style (as the Cherub's is), and its pilgrims' heads are rimmed like stickers.
5. **The cut seen from the front** folds him into a ball with the blade behind him (row 1 of `silhouettes.png`, cut). It is shown for 0.25 s.
6. **The signet in the street** is about 1.1 m across. It reads as a ring with its seal at 13, 34 and 55 m (`films/forsworn/stage`). Beside the swarm it is small, and it does not shine: a player finds it by walking over it.

**Wants playtest:** whether a thin Colony dying in Ward I (44 to 70 s, two cuts) is a fair answer to an optional boss or a wall; whether a good Colony's 24 to 34 rats left (2 on one seed) feels earned; whether 3.5 % a named Elite makes the signet too rare or too common (section 5); whether players find the tree without being told; whether the eye's 13 lowerings on seed 89 are a grind.

**Still to be drawn:** the Telling's beat for his first fall (the champion standing by while the land burns), held with the story panels. Polish: the hanging (above), a broader blade tip for the drag's furrow, and a pose for the crows coming down on him in the fall.