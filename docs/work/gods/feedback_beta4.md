# The owner's boss feedback, 16 December 2026: what was decided (binding for every lane)

The owner watched the boss pass film and gave twelve points. Each was grilled with him the same day and his answers are below. Words follow `GLOSSARY.md`, which is already updated for the Wrath copy, the five new foes, the Gravedigger Captain's graves, the Bell's toll and charge, and the Mother of Cats' packs. Paths are relative to `scripts/modes/endless/` unless stated.

## New foes in five old places

Each one gets a new name, look and attacks, keeping its slot and strength: the same Infection gain and cap, walking pace and warning times as the foe it replaces. The old meshes and attacks go. Opus draws every figure, mark and emblem; the Black page and dense-cut rules of the woodcut skill apply.

1. **The Starving Bear** replaces the Midwife (Elite; `elites.gd` KINDS, `elites/midwife_meshes.gd`). A wild bear starved to the bone, not a dancing bear, with no showman's chain. It has two attacks, used in turn:
   - **Maul**: it rears up tall (that is the warning) and slams both paws down in a close circle.
   - **Rush**: a 5 m straight starving charge that ends in a bite.
   - It stops to eat any corpse it passes.
2. **The Manticore** replaces the Miller (Elite; `elites/miller_meshes.gd`). A lion with a man's face, three rows of teeth and a scorpion's tail. Two attacks, used in turn:
   - **Spines**: the tail whips over its back and flings a fan of 5 spines, which stick in the street as caltrops for 10 s.
   - **Pounce**: it leaps 4 m onto a marked circle with its mouth open.
3. **The Charnel Abbot** replaces the Bone-Burner (Plague Pits; `bosses/bone_burner.gd`, `bone_burner_meshes.gd`). A forsaken abbot who made the plague pit his church: a mitre of bones, and a crozier hung with a burning lantern of skulls.
   - **Lantern sweep**: the lantern spills a crescent of fire that burns for 8 s.
   - **Bone wall**: a wall of bones heaves up across the Lead Rat's path for 10 s and cannot be walked through.
   - **Burning bones**: thrown in a row that lands as one line of fire across the street.
   - **Barrage**: his pyre bursts and burning skulls roll outward.
   - **Ward**: break his burning pyres, as now.
4. **The Burning Rider** replaces the Field-Burner (Countryside; `bosses/field_burner.gd`). A sack-hooded horseman dragging chained bales of burning straw.
   - **Gallop**: a straight ride that leaves a line of fire for 8 s and cuts the Lead Rat off.
   - **Ring**: a ride round the Lead Rat that leaves a ring of fire with one gap, which then closes.
   - **Bale**: he cuts a bale loose, and it rolls and bursts.
   - **Barrage**: a rearing charge at the rat.
   - **Ward**: the stubble stacks, as now, while he rides.
5. **The Gaoler** replaces the Rat-Knotter (Countryside; `bosses/rat_knotter.gd`). A hooded giant with a prisoner's iron ball chained to his wrist and a ring of keys. He is a brute, not a knight.
   - **Swing**: a wide chain swing.
   - **Slam**: an overhead slam that leaves a crater and breaks houses.
   - **Throw**: he throws the ball 9 m and drags it back along the same line, which hurts both ways.
   - **Barrage**: he spins the ball round himself, its reach growing.
   - **Ward**: the old Ward's shape: he swings at the Lead Rat two or three times, and each landed swing is a step.

## Changes to foes that stay

6. **Gravedigger Captain** (`bosses/gravedigger_captain.gd`): his trenches become open graves with heaped spoil that no rat can cross for **12 s** (now 3.2 s). Then they fill with loose earth. He reshapes the street into a maze while he fights. They still never seal the Lead Rat in (the rule at :233). The cave-in stays.
7. **The Knight** (Elite, `elites.gd:162`): his thrust becomes **two quick thrusts**. Each is a short sharp lunge of about 3 m that carries his body forward, and the second is re-aimed at the rat. The marks are a thin spear-length strip, not today's three circles.
8. **Cerberus still shows a torch.** The real path (`elites.gd` `_fly_fire`/`_draw_fire`) uses the hellfire tokens. However, the tail flames and burst particles use `Vfx.enemy_flames` (`vfx/vfx.gd:162`), whose mesh is the Field-Burner's torch flame (`Burner.flame`). An Anointed mix can also draw the Torchbearer's torch pose or throw `torch_brand`.
   - Cerberus's fire must read only as the enemy's fireballs of beta3 point 6, from the jaws, in every case, Anointed included.
   - No torch mesh is ever a projectile or a trail.
9. **The Church** (Reliquary, Inquisitor, Bell, Cherub, Archangel):
   - **Lit by their own light**: they keep a black mass, but faces, wings and robes catch big bone planes, about 35-45 % bone instead of 8-20 %, cut in fine slivers so every face and feather reads. This applies to the Church only; the Cherub and Archangel come first (both too dark now).
   - **Holy effects**: haloes and sunbursts are cut as bone rays. Marks are rays round a bare-page centre. Holy fire is one joined sheet of bone flame with a black rim, never loose particles side by side; the Cherub's fire is the first case. Still no white, glow or alpha.
   - **One more attack each**, and every Church mark is **1.5x** bigger:
     - Reliquary, **Sunburst**: twelve rays of bare light fan from the shrine, with gaps to stand in.
     - Inquisitor, **Auto-da-fe**: a ring of burning stakes round the Lead Rat closes in.
     - Bell, **Toll arcs**: see point 10.
     - Cherub, **The Wheel**: a rolling ring of joined holy fire set with eyes.
     - Archangel, **Seven Seals**: seven pillars of light fall one after another along the rat's path.
10. **Bell of Saint Roch** (`church/bell.gd`, `bell_meshes.gd`):
    - The bell sometimes sticks in a pose; find it in a real take and fix it.
    - Every toll **pops** the bell: it swells out and snaps back, so each ring is seen.
    - Every toll sends **three short 60-degree arcs** of sound rolling at the Lead Rat one after another, each dodgeable on its own.
    - Her cart's charge (the Cart Run) leaves **scars on the ground and dust**.
11. **Mother of Cats** (`bosses/mother_of_cats.gd`, `feral_cat.gd`):
    - She fights by numbers, like the Colony. Her skirts pour **packs of about 10 cats, one pack after another**, with a short gap between.
    - Each cat is weak, dying to one or two Swipes; today's cats have gain 4.2 and at most 6 live at once.
    - The thrown tom starts the next pack.
    - Her area mark prints **black**, which is a bug. The candidate cause is the Light.RING patch's near-black `ink` uniform (`church/light.gd`); confirm it in a take and fix it.
12. **Wrath is a cursed sludge copy of the Lead Rat** (`bosses/wrath.gd`).
    - The copy is a dripping tar-black Lead Rat, a size bigger. Its crown is sunk and black, and its eyes and drips are in the enemy's ink. The Patron's sign grows out of it (crow feathers, the Wyrm's bones, the Rider's scythe), so the player knows whose power it has.
    - A small swarm of sludge rats follows at its heels and fights.
    - It uses that Patron's Wrath attacks, both the ordinary and the new one of the boss pass.
    - The Patron's own form does not come.
    - Killing it does what killing Wrath does now.
13. **The Danse Macabre**: the take "Wrath as the Danse Macabre" was the Black Mother in Wrath. The film card used the retired name. She stays as she is.
    - No card, film or text calls anything the Danse Macabre again.
    - With point 12 her figure no longer appears in Wrath.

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

## Order and rules

- Order: fix the merged lanes' last failing check, then upload what is merged to the Steam beta for the owner to test. Then build this ledger. Opus draws, Astra codes, and lanes run in parallel within the agent limits. Then the final performance pass, which is still paused until every boss is done. Then a verified take of every point, and the next upload.
- Still binding: warnings never get shorter; heavy blows jolt and shake by distance (`scripts/game/impact.gd`); a boss blow that touches a house smashes it (beta3 point 11); a slain boss is a feast (beta3 point 14); no health bars over figures; no sound.
