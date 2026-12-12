# The First Night and pointer-led Surge (2026-12-11)

The decisions are docs/adr/0012 (Surge goes where the pointer is) and docs/adr/0013 (the First Night), settled with the user in a grilling session on 2026-12-11; the words are in GLOSSARY.md (Surge, First Night, Drunkard, Gatewarden). This plan is the brief for the lanes that build them. Owner decisions are binding; values marked **default** are proposals the builder may tune and must report.

**Status (2026-12-11): built.** All five lanes are done and merged into horde; what was built, the tuned values, the checks and the open points are in docs/handoffs/first-night.md.

It supersedes docs/adr/0011's line that the first Play goes Telling then a Town run, and changes Surge everywhere.

## Pointer-led Surge (everywhere)

1. Hold Surge (LMB): the Adults go to the ground spot under the pointer, anywhere on screen. Pups stay with the Lead Rat. WASD steers the Lead Rat freely meanwhile.
2. On the way they Bite whoever they pass within their reach without stopping; at the spot they swarm whoever is within the Surge radius (**default** 6 m, Surge Reach widens it) of the spot, and pool in rings round the spot when nobody is there.
3. Let go: they flow back into their Follow.
4. Pointing at the Lead Rat (within **default** 2.5 m of it) is the old Surge round it.
5. Everything aimed "on Surge" (Plague Ship, Living Tide, Great Crow, Rat King, Drowned God, Champion's Sword, the Press if it reads Surge, the Shire's thresholds) aims at the pointed spot instead of the Lead Rat's facing.
6. On a pad, teach the right stick alone to send and steer the Adults. RT also activates Surge and RB uses the Movement ability. Follow the [controller revision](../adr/0012-surge-goes-where-the-pointer-is.md) for zoom-relative reach.
7. In play the system cursor is hidden and a small bone-white woodcut reticle drawn in the page's inks follows the mouse; while Surge is held a thin ink ring lies on the ground under it. Menus and the picker keep the ordinary cursor.

Native: `ColonySim` takes a Surge point (`set_surge_point(Vector3)`); a surging Adult with no target goes to its ring slot round the point, and targets are found round the point (GDScript `_refresh_surge_targets`, Endless `ward.aim_surge`). Way-finding past walls toward a point not toward the Lead Rat slides along the wall (no second flow field in this pass).

## The First Night

### Flow

- First Play: the Telling, then the First Night, then the Shire. `Settings.story_seen` keeps its meaning; a new saved flag (**default** `[run] first_night_done`) says the night was finished or skipped.
- The pause menu has "Skip the night" in the First Night only; it marks the night done and goes to the Shire.
- On the Shire the First Night is a vignette of its own: a small bare tree on the road just outside the Town's gate. Bitten like a threshold, it starts the night again. Saves that have seen the Telling meet it only there.
- Finishing (the Gatewarden beaten and the gate passed) leads to the Nest lesson if it has not been seen, then the Shire in front of the tree.

### Not a Run

- It is built on the Endless Round so every control is the real one (Lead Rat, Colony, Prey, Perks, Movement, Rage, Scraps, Bones, the picker), with the Crowd's director, Vigilance, Bands, Exterminators, the Church, Landmarks and rites, Finds, Archers and engines turned off.
- No Results screen and no Bests. Bones earned go into the real wallet the first time through only (`first_night_done` false).
- Each lesson is a checkpoint: a snapshot of the Lead Rat (size, health), the Colony, the Perks and the Movement ability as the lesson begins. A Lead Rat that dies goes down to the Nest; leaving the Nest comes back to the First Night at the start of the lesson it died in, with any Nest boosts bought.
- The Nest lesson (first visit): a few lines that point at a chamber, the Bones it costs, and buying it. If the wallet cannot pay for the cheapest chamber, it says what Bones are for and moves on.

### The road

- Night, the lantern look in the game's own cool tones, like the rest of the game (the user, 2026-12-11: the warm cast was never meant as a filter over the night). Only the Gatewarden's lantern lights the page warm round it. Lit wide enough that telegraphs read.
- Built of the Countryside's own streets (field_chunk.gd) laid in one row of columns, left to right, the road between two hedged rows; hedges, walls and trees in front and behind shut the lane in. The road's ends are shut. The last streets open into the gate's yard, wide enough for the boss.
- Rain falls in the gate's yard from when the Gatewarden is met until he falls.
- A first-timer takes **default** 8 to 10 minutes, boss retries aside.

### Lessons (each a checkpoint; one plain line with its key at the foot of the page, fading in as the lesson starts and out when it is done)

1. **Under the tree.** The Hanged King's tree, crows. The Lead Rat, tiny, alone. WASD. Pigeons and chicks: touch to pounce.
2. **The hen.** A live hen: kill it, stand still on it to Feed. Blight fills: the first Perk hand, with one short note on Perks (the only pause for words). First growth jump. Then a cat that hunts the Lead Rat.
3. **Scraps** along the lane: walk over them for Pestilence and Bones.
4. **The Drunkard** asleep against a cart with his jug. He never wakes; about four swipes kill him. Stand on him: a big Gorge births about 8 Pups, which Mature into the first Adults a few seconds later. Follow: walk, and they stream after; stop, and they pool. Second growth jump. His Bones.
5. **Surge** (LMB) on a pig, then a stray dog: send the Adults, let go to call them back. Second Perk hand.
6. **The Movement hand:** Scurry, Burrow or Pack Leap. A dog that charges, marked before it comes: dodge it.
7. **The farmstead:** folk who flee, keep away or fight by how many rats are near; a Guard who fights regardless. Rage (Q) fills and is spent on them. Third Perk hand. Third growth jump: full size.
8. **The Gatewarden** in the gate's yard, in the rain.

### Fixed hands

- Hand 1: Swift Paws, Lead Rat Heart, Long Teeth.
- Hand 2: Plague Litters, Hungry Pups, Hardy Pelt.
- Hand 3: Surge Reach, Gnaw, Surge Shockwave.
- Movement: Scurry, Burrow, Pack Leap.
- Blight is filled by the lesson, so each hand comes on its beat; no rerolls, skips or banishes.

### Growth

Tiny (**default** 35% of a Lead Rat) → 55% after the hen → 74% (a Run's start) after the Drunkard → full size after the farmstead. Each jump is a moment: the Lead Rat swells in stages with an ink burst, not a smooth tween.

### The Gatewarden

A man with a halberd and a lantern who keeps the Town's gate. His Infection must reach 100%.

- Phase 1: an overhead chop on a line marked on the ground before it falls (kills every rat on the line), and a wide sweep (an arc marked before it). After two or three blows he leans on the halberd, spent, for **default** 2.5 s: the opening to Surge him.
- Phase 2, from half Infection: he dashes the lantern down, and a ring of the yard burns for a while (it hisses out in the rain, **default** 8 s); he adds a delayed chop that holds its windup and a lunging thrust that closes the distance.
- Three landed blows kill the Lead Rat (each takes a third of its health whatever the Perks). He is fair with each of the three moves.
- The Watch (the user, 2026-12-11): once, scripted, and again whenever the Swarm is down to 2 Adults or fewer, he leaps over the wall and is gone for a while. Cats and one aggressive guard of the Watch come in to fight; each one killed breeds Pups, so the Swarm grows back. When all are dead he drops on the Lead Rat, kneels open for a moment and fights on.
- Just before him, a Watchman torn open by a beast lies on the road holding a page: walking over it deals a Perk, to teach that the dead can hold one (the user, 2026-12-11).
- The lesson he teaches: Surge in on his openings, let go before his sweeps, dodge his chops.

## Art to draw (Opus only, woodcut-art skill first)

- The woodcut reticle and the Surge ground ring.
- The Drunkard: asleep against a cart with a jug (breathing loop, twitch on a swipe), dead.
- The Gatewarden: idle, walk, chop windup and fall, sweep windup and swing, spent, delayed chop, thrust, lantern dash, hurt, death; his halberd and lantern.
- The Town's gate and the gate's yard (wall, gatehouse, closed and opening gate).
- Rain in the yard (ink strokes falling, splashes on the stones).
- The First Night's tree vignette on the Shire.
- The lesson line and key cap use the existing prompt glyphs.

## Acceptance (behaviours to see in the real game)

- Holding LMB in a Town run sends the Adults to the pointer while the Lead Rat walks elsewhere; they Bite on the way and swarm there; letting go brings them back. Pointing at the Lead Rat swarms round it.
- A first Play goes Telling, First Night, Shire. Skip works. The tree on the Shire starts the night again.
- Each lesson completes in order with its line; each hand deals the fixed cards.
- Death in any lesson goes to the Nest (lesson on the first visit) and back to that lesson's start with what was had there.
- The Gatewarden can be beaten with each of the three moves; his blows are marked before they fall; three landed blows kill.
- The finished night pays Bones once; a replay pays none.

## Lanes (one Opus lane at a time)

1. Pointer-led Surge: native point, GDScript targeting, Abomination aims, pad, reticle and ring.
2. The First Night's frame: the area, the road, Round switches, checkpoints, death to the Nest and back, lesson line, flow from the title, skip, the Shire's tree.
3. The lessons and their creatures, the fixed hands, growth, the Drunkard.
4. The Gatewarden, the gate's yard and the rain.
5. The Nest lesson; the whole night played through in the game; handoff; merge to the branch playgame.bat runs.
