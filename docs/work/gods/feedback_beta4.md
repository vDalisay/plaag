# The owner's boss feedback, 16 December 2026: what was decided (binding for every lane)

The owner watched the boss pass film and gave twelve points. Each was grilled with him the same day and his answers are below. Words follow `GLOSSARY.md`, which is already updated for the Wrath copy, the five new foes, the Gravedigger Captain's graves, the Bell's toll and charge, and the Mother of Cats' packs. Paths are relative to `scripts/modes/endless/` unless stated.

The status line under each point is the verify lane's, 16 December 2026: takes are rendered on the hidden desktop at play zoom, named by their run time, and their stills and sheets are in `builds/verify/` of the gods worktree (not tracked).

## New foes in five old places

Each one gets a new name, look and attacks, keeping its slot and strength: the same Infection gain and cap, walking pace and warning times as the foe it replaces. The old meshes and attacks go. Opus draws every figure, mark and emblem; the Black page and dense-cut rules of the woodcut skill apply.

1. **The Starving Bear** replaces the Midwife (Elite; `elites.gd` KINDS, `elites/midwife_meshes.gd`). A wild bear starved to the bone, not a dancing bear, with no showman's chain. It has two attacks, used in turn:
   - **Maul**: it rears up tall (that is the warning) and slams both paws down in a close circle.
   - **Rush**: a 5 m straight starving charge that ends in a bite.
   - It stops to eat any corpse it passes.
   - Fixed 16 Dec: the Rush's lane now starts at the drawn jaws and runs 5 m, and the hit and the bite land along it (`elites.gd`, a46b4752). Before, in take 175433, the head was drawn 1-3 m into the lane and bit past its end. After, in take 182250, the lane's near edge stays at the snout through the charge, and the bite lands at its end on both sides. Maul rears and slams (f216), and the Bear stops to eat (f135-167). All takes were in the playground. Evidence: bear_before_rush_f45-72.jpg, bear_after_rush_f45-72.jpg, bear_after_rush_right_f300-326.jpg, bear_after_bite_f62-72.jpg, bear_maul_sheet.jpg. Open: on a rush straight up the screen, the clamped drawing stays side-on and its head sits about 3.7 m beside the lane. Mending that needs a drawn up-screen pose.
   - Fixed 16 Dec: the Bear has its own drawings for a rush up and down the screen. Up the page it is drawn from behind, spine and haunches to the viewer, the head thrown forward up the lane and turned a little to show the gape; down the page it comes head-on, jaws wide and fore paws splayed; each has its crouch, three rush drawings, the bite and after. A rush within 45 degrees of straight up, or 40 of straight down, takes them (side rushes keep the old drawings, and the cause stays bear_rush), the lane starts at the drawn jaws for each way, and the turned drawing is put back when the bite's rest ends. Takes from four sides with the new `--playground-from`: the head runs along the lane up, down, left and right. Bear drawings 2620-2786 tris, 8.1-9.6 ms (worst Bear drawing 10.5 ms, fall1). Commit "The Starving Bear rushes up and down the screen head first". Evidence: builds/draw12/bear_rush_up.jpg, bear_rush_down.jpg, bear_rush_left.jpg, bear_rush_right.jpg.
   - Fixed 16 Dec: the up-page rush keeps the real heading. The stage holds the bite through f111 and turns back in six steps from f113 to f126. It faces the meal at f132 and leaves it at f177 without a second reversal. Also checked down, left, right and diagonally up. See `builds/finish/bear.jpg` and `angle.jpg`.
2. **The Manticore** replaces the Miller (Elite; `elites/miller_meshes.gd`). A lion with a man's face, three rows of teeth and a scorpion's tail. Two attacks, used in turn:
   - **Spines**: the tail whips over its back and flings a fan of 5 spines, which stick in the street as caltrops for 10 s.
   - **Pounce**: it leaps 4 m onto a marked circle with its mouth open.
   - Verified 16 Dec: playground take 181100. Spines: the tail whips over the back and fans 5 spines over 60 degrees, which stick as caltrops from f78 to f372 (about 10 s). Pounce: it leaps onto a marked circle with its mouth open (f215-225). Evidence: manticore_spines_sheet.jpg, manticore_pounce_sheet.jpg, manticore_caltrops_f84-400.jpg.
3. **The Charnel Abbot** replaces the Bone-Burner (Plague Pits; `bosses/bone_burner.gd`, `bone_burner_meshes.gd`). A forsaken abbot who made the plague pit his church: a mitre of bones, and a crozier hung with a burning lantern of skulls.
   - **Lantern sweep**: the lantern spills a crescent of fire that burns for 8 s.
   - **Bone wall**: a wall of bones heaves up across the Lead Rat's path for 10 s and cannot be walked through.
   - **Burning bones**: thrown in a row that lands as one line of fire across the street.
   - **Barrage**: his pyre bursts and burning skulls roll outward.
   - **Ward**: break his burning pyres, as now.
   - Verified 16 Dec: Plague Pits film 182910 (`--pits-hunt-film`, rendered). The bone wall heaves up. The burning bones land as one line of fire. The lantern spills a crescent of fire. The pyre bursts and burning skulls roll out along spokes. The ward pyres crumble. Durations are from code, because the film skips time. Evidence: pits_hunt_sheet_a.jpg, pits_hunt_sheet_b.jpg.
4. **The Burning Rider** replaces the Field-Burner (Countryside; `bosses/field_burner.gd`). A sack-hooded horseman dragging chained bales of burning straw.
   - **Gallop**: a straight ride that leaves a line of fire for 8 s and cuts the Lead Rat off.
   - **Ring**: a ride round the Lead Rat that leaves a ring of fire with one gap, which then closes.
   - **Bale**: he cuts a bale loose, and it rolls and bursts.
   - **Barrage**: a rearing charge at the rat.
   - **Ward**: the stubble stacks, as now, while he rides.
   - Verified 16 Dec: Countryside film 183053 (`--field-hunt-film`, rendered). He leaves a ring of fire with one gap, which then closes. The gallop leaves a line of fire. A bale cut loose rolls and bursts. Barrage is a rearing charge, and the stubble stacks ward him. Evidence: field_rider_sheet.jpg.
5. **The Gaoler** replaces the Rat-Knotter (Countryside; `bosses/rat_knotter.gd`). A hooded giant with a prisoner's iron ball chained to his wrist and a ring of keys. He is a brute, not a knight.
   - **Swing**: a wide chain swing.
   - **Slam**: an overhead slam that leaves a crater and breaks houses.
   - **Throw**: he throws the ball 9 m and drags it back along the same line, which hurts both ways.
   - **Barrage**: he spins the ball round himself, its reach growing.
   - **Ward**: the old Ward's shape: he swings at the Lead Rat two or three times, and each landed swing is a step.
   - Verified 16 Dec: Countryside film 183053. The chain swings in an arc, the overhead slam leaves a circle, and the ball is thrown out along a lane and dragged back. The spin barrage grows, and the ward is his swings. Evidence: field_gaoler_sheet.jpg.

## Changes to foes that stay

6. **Gravedigger Captain** (`bosses/gravedigger_captain.gd`): his trenches become open graves with heaped spoil that no rat can cross for **12 s** (now 3.2 s). Then they fill with loose earth. He reshapes the street into a maze while he fights. They still never seal the Lead Rat in (the rule at :233). The cave-in stays.
   - Verified 16 Dec: Plague Pits film 182910. Open graves with heaped spoil block the street, then fill with loose earth. The cave-in stays, and the quicklime burns. The 12 s (`TRENCH_OPEN_TIME`) is from code, because the film skips 9.8 s of it. Evidence: pits_hunt_sheet_a.jpg.
7. **The Knight** (Elite, `elites.gd:162`): his thrust becomes **two quick thrusts**. Each is a short sharp lunge of about 3 m that carries his body forward, and the second is re-aimed at the rat. The marks are a thin spear-length strip, not today's three circles.
   - Verified 16 Dec: playground take 181412. His marks are two thin spear-length strips. The first lunge carries him about 3 m (f57-63); the second is re-aimed and carries him again (f69-75). Evidence: knight_two_thrusts_f51-75.jpg, knight_thrust_sheet.jpg.
8. **Cerberus still shows a torch.** The real path (`elites.gd` `_fly_fire`/`_draw_fire`) uses the hellfire tokens. However, the tail flames and burst particles use `Vfx.enemy_flames` (`vfx/vfx.gd:162`), whose mesh is the Field-Burner's torch flame (`Burner.flame`). An Anointed mix can also draw the Torchbearer's torch pose or throw `torch_brand`.
   - Cerberus's fire must read only as the enemy's fireballs of beta3 point 6, from the jaws, in every case, Anointed included.
   - No torch mesh is ever a projectile or a trail.
   - Verified 16 Dec: two playground takes: 180012 (an Anointed drawn as the Houndmaster, with the Torchbearer's attacks) and 180203 (drawn as the Torchbearer, throwing the hound's fire). In both, every Cerberus fire is three black hellfire balls from the heads, bursting black and bone. No torch and no orange show. Evidence: cerberus_fire_f54-74.jpg, anointed_torchbearer_cerberus_fire_sheet.jpg.
9. **The Church** (Reliquary, Inquisitor, Bell, Cherub, Archangel):
   - **Lit by their own light**: they keep a black mass, but faces, wings and robes catch big bone planes, about 35-45 % bone instead of 8-20 %, cut in fine slivers so every face and feather reads. This applies to the Church only; the Cherub and Archangel come first (both too dark now).
   - **Holy effects**: haloes and sunbursts are cut as bone rays. Marks are rays round a bare-page centre. Holy fire is one joined sheet of bone flame with a black rim, never loose particles side by side; the Cherub's fire is the first case. Still no white, glow or alpha.
   - **One more attack each**, and every Church mark is **1.5x** bigger:
     - Reliquary, **Sunburst**: twelve rays of bare light fan from the shrine, with gaps to stand in.
     - Inquisitor, **Auto-da-fe**: a ring of burning stakes round the Lead Rat closes in.
     - Bell, **Toll arcs**: see point 10.
     - Cherub, **The Wheel**: a rolling ring of joined holy fire set with eyes.
     - Archangel, **Seven Seals**: seven pillars of light fall one after another along the rat's path.
   - Verified 16 Dec: playground takes (the Church comes late in a Run). Reliquary 183446: a Sunburst of twelve bone rays with gaps. Inquisitor 183525: the Auto-da-fe ring of burning stakes closes in. Cherub 183621: the Wheel, a ring of joined bone fire, rolls down its lane, and his wings and robe carry large bone planes. Archangel 183709: seven pillars fall one after another onto a round of rays with a bare centre. The Bell is point 10. Evidence: reliquary_sunburst_sheet.jpg, inquisitor_autodafe_sheet.jpg, cherub_wheel_f112-166.jpg, archangel_seals_f166-246.jpg. Open: the Bell's figure is still mostly black and teal, short of 35-45 % bone. It needs a redraw by an Opus drawing lane. The owner's note on the Inquisitor still holds: his cross mark reads as an X (inquisitor_cross_sheet.jpg).
   - Fixed 16 Dec (the Inquisitor's cross): every cross he marks on the street is now a Latin cross stood up the page, a short head, a beam and a long foot, never an X: the raised cross leans at most 7 degrees, the Brand and the Sentence stand upright, the great cross leans 3 degrees and runs its long foot down the page. What hurts is the drawn cross (lanes per arm). The cross in his hands is cut Latin too (the head over the beam 0.30 of its size, was 0.56) and held aloft it leans out at most 29 degrees (was 60), so swung or raised it reads as a cross. Fixed 16 Dec (the sealed fight): in the Plague Pits' sealed fight his volley crosses and his lattice now stand up the page too, leaned at most 11 degrees. Standing them up had broken the seed-43 flow's gnaws check; the cause was a Crowd bug it uncovered, not the check: a blow landing on someone already sent off the street put them in the idle pool twice, so one person was later handed to two Bands (the market got 7 people for 12 places). A person sent off no longer falls (`crowd.gd` `_fall`). Inquisitor drawings within (worst 7.2 ms, inq_rise; most 2293 tris); his cross 308 tris. Commit "The Inquisitor marks and carries Latin crosses". Evidence: builds/draw12/inquisitor_cross_marks.jpg (raise, brand, sentence, great), inquisitor_cross_held.jpg.
   - Fixed 16 Dec (the Bell's figure): the Bell of Saint Roch is lit by its own light. Each of the bell's three faces carries a broad bone plane from its shoulder to its lip, torn into teeth towards the cross and cut back with two black nicks, cut in narrow columns that follow the curve (before, one flat piece edge to edge sank inside the black and only its teeth showed); the turn cuts moved to the dark side of each cross; the Church's ink is one bitten row of the lip, not three. Every face of the cart's timbers that looks up is bone between black arrises with a black grain split; every other bed plank is scrubbed pale; the wheels' faces are pale but for the split plank; the ringers' and the team's capes are linen and their robes carry bone tongues. Bone share on game frames (take seed 43, f274, figure traced by hand): 37.1 % bone, 44.8 % black, 15.8 % hatched grey, 2.3 % teal. Its pop on each toll, the three toll arcs, the Cart Run and the Knell are as before. Bell 1334 tris, 3.4 ms; cart 1114 tris, 3.2 ms; worst Bell drawing 6.7 ms (ringer_half_eaten). Commit "The Bell of Saint Roch is lit by its own light". Evidence: builds/draw12/bell_lit_f274_f450.jpg (full size), bell_play.jpg (toll, arcs, Cart Run, Knell), bell_share_outline_f274.png.
   - Fixed 16 Dec: the Colony now avoids the full lengths of the printed arms. Warning, steering and hit agreed at all 336 samples, including the 17.81 m foot. The sealed volley and lattice stand upright. The exhausted cast now keeps the way in open without turning to an X. Six stale blows left one idle entry each and two Bands got 12 distinct people. See `builds/finish/crosses.jpg`, `latin.log`, `sealed.jpg` and `market.log`.
   - Verified 16 Dec: lit faces, pale boards and wheels remain visible during the toll, run and Knell at 55 m. At f274 the pale share was about 38% in the 21 m take and 25% at 55 m. Opus still needs to check the wider view, hoods and rim against pale paving. See `builds/finish/bell.jpg` and `measure.txt`.
10. **Bell of Saint Roch** (`church/bell.gd`, `bell_meshes.gd`):
    - The bell sometimes sticks in a pose; find it in a real take and fix it.
    - Every toll **pops** the bell: it swells out and snaps back, so each ring is seen.
    - Every toll sends **three short 60-degree arcs** of sound rolling at the Lead Rat one after another, each dodgeable on its own.
    - Her cart's charge (the Cart Run) leaves **scars on the ground and dust**.
    - Verified 16 Dec: playground take 183341 (toll, run, ring, toll; 22 s). No stuck pose shows in 22 s. Each toll swells the bell and snaps it back (f276-296), and three short arcs roll out one after another (f297-327, f626-659). The Cart Run leaves a band of cracked scars and dust (f247-327). Evidence: bell_pop_f276-322.jpg, bell_toll_arcs_f598-659.jpg, bell_cart_run_sheet_f167-327.jpg.
    - Verified 16 Dec: the bell swings through the toll at f62 and settles as the arcs travel, the team runs at f241 and the Knell fills at f420. See `builds/finish/bell.jpg`.
11. **Mother of Cats** (`bosses/mother_of_cats.gd`, `feral_cat.gd`):
    - She fights by numbers, like the Colony. Her skirts pour **packs of about 10 cats, one pack after another**, with a short gap between.
    - Each cat is weak, dying to one or two Swipes; today's cats have gain 4.2 and at most 6 live at once.
    - The thrown tom starts the next pack.
    - Her area mark prints **black**, which is a bug. The candidate cause is the Light.RING patch's near-black `ink` uniform (`church/light.gd`); confirm it in a take and fix it.
    - Verified 16 Dec: Countryside film 183053 and playground take 183241. Packs of cats come one after another, and the thrown tom starts a litter. Her pour mark is a teal-ringed round and her claw a teal-edged cone, with no black area mark. Evidence: field_cats_sheet.jpg, mother_claw_pour_marks.jpg, mother_pour_sheet.jpg.
12. **Wrath is a cursed sludge copy of the Lead Rat** (`bosses/wrath.gd`).
    - The copy is a dripping tar-black Lead Rat, a size bigger. Its crown is sunk and black, and its eyes and drips are in the enemy's ink. The Patron's sign grows out of it (crow feathers, the Wyrm's bones, the Rider's scythe), so the player knows whose power it has.
    - A small swarm of sludge rats follows at its heels and fights.
    - It uses that Patron's Wrath attacks, both the ordinary and the new one of the boss pass.
    - The Patron's own form does not come.
    - Killing it does what killing Wrath does now.
    - Verified 16 Dec: playground take 183850 (`wrath:danse`, the Black Mother's Wrath; Wrath comes late in a Run). Wrath is a dripping tar-black Lead Rat copy a size bigger, edged in enemy ink, with its sludge rats at its heels. It runs the Patron's lanes (f90-120, f200, f470), and the Black Mother's own figure never comes. The headless `--wrath-check` covers the other Patrons. Evidence: wrath_black_mother_copy_x2.jpg, wrath_rise_lane.jpg, wrath_black_mother_sheet.jpg.
13. **The Danse Macabre**: the take "Wrath as the Danse Macabre" was the Black Mother in Wrath. The film card used the retired name. She stays as she is.
    - No card, film or text calls anything the Danse Macabre again.
    - With point 12 her figure no longer appears in Wrath.
    - Verified 16 Dec: take 183850: the boss bar reads 'The Black Mother' (wrath_title_f30.jpg). git grep finds 'Danse Macabre' only in the Avoid line of GLOSSARY.md and in a code comment, never on a card, a title or a film card.

## Thrown things

14. **Every thrower gets its own throw, and it leaves something on the field for 6-10 s.** No identical triplets, and no throw that vanishes on landing. A thrown thing flies with weight, lands with an impact and leaves its mark. Only a few of each kind lie at once, so the street is cut up but never sealed.
    - **Fumigator**: pots burst into poison clouds that stay about 8 s and drift with the wind. His new **Bellows gust** is a marked cone toward the Lead Rat that pushes every cloud inside it about 8 m toward the rat over 1.5 s.
    - **Torchbearer**: a brand that rolls out a line of fire across the rat's path, 8 s.
    - **Doctor**: a vitriol flask, a pool that eats the ground for 6 s.
    - **Gravedigger Captain**: spadefuls of quicklime that burn for 6 s.
    - **Catcher**: snap traps that wait 10 s and close on rats.
    - **Net-Caster**: nets that lie for 6 s and tangle rats.
    - **Quarantine Master**: posts that stand as a fence for 10 s.
    - **Mother of Cats**: the thrown tom starts the next pack.
    - **Cerberus**: straight fireballs, as in beta3 point 6.
    - The Manticore's spines, the Charnel Abbot's bones, the Burning Rider's bales and the Gaoler's ball are in points 2-5.
    - Fixed 16 Dec: the Fumigator's thrown pots no longer lay a round of light under their clouds. Its ash outlived the clouds as a black ring (`fumigator.gd`, 1e68f74c). In take 182757 the clouds drift for about 8 s and then go, leaving the street bare (fumigator_pots_expire_f130-395.jpg). The throws take 183138 (25/0) verified the others: the Doctor's vitriol pool, the Catcher's open snap traps, the Net-Caster's nets, the Quarantine posts standing as a fence, and the Bellows cone pushing the clouds (throws_sheet.jpg). The Torchbearer's brand rolls a line of fire, still burning at f210 (torchbearer_brand_line_f48-210.jpg). The Gravedigger's quicklime burns (pits_hunt_sheet_a.jpg). The tom is point 11 and Cerberus is point 8.

## Order and rules

- Order: fix the merged lanes' last failing check, then upload what is merged to the Steam beta for the owner to test. Then build this ledger. Opus draws, Astra codes, and lanes run in parallel within the agent limits. Then the final performance pass, which is still paused until every boss is done. Then a verified take of every point, and the next upload.
- Still binding: warnings never get shorter; heavy blows jolt and shake by distance (`scripts/game/impact.gd`); a boss blow that touches a house smashes it (beta3 point 11); a slain boss is a feast (beta3 point 14); no health bars over figures; no sound.
