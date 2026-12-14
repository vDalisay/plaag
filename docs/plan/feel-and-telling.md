# Feel and telling

Plan of 2026-12-07. It follows docs/plan/contrast-and-pressure.md and replaces none of it. The user sent fifteen notes after playing horde. They were settled in two rounds of questions on the same day. The words are in GLOSSARY.md.

## Decisions

### Already built (merging 2026-12-07)
1. **The tail is not caught under the Lead Rat's outline.** The red line now runs thin along the tail (lane `look`).
2. **Enemy bars are cut as blocks.** They have slanted ends and a bone lip instead of flat rectangles (lane `look`). If a nearly empty bar reads too black, give the empty slot a dark grey.
3. **Gorging closes the night in from the page's edge,** under the mouth, and each bite pulls it in a step (lane `look`). The user asked for "a bit": it is set to three quarters of the filmed strength.
4. **No Elites or Journeymen during a boss fight.** A boss fight is any active Church foe, a living Exterminator or the Archangel. Those already in the street stay (lane `fights`).
5. **A boss shrugs off its gnawers when its stun ends.** Its ring warns for 0.6 s in the enemy ink. Then it throws the rats out, sears at most 6% of the Colony and shoves the Lead Rat if he is inside. Exterminators and Church bosses both do it (lane `fights`).
6. **Automatic leaps don't break a gorge.** The Pounce waits while the Lead Rat eats. The setting "Leaps break a gorge" turns this back on, and is off by default. Movement moves the player chooses still end a gorge (lane `fights`).
7. **The Colony's count shows over the crown,** shortened: 999, 1K, 1.1K, 10K, 1.2M. It rounds down. The setting "Colony count over the Lead Rat" is on by default (lane `fights`).

### Hands
8. **One pick at a time.** A Run starts with one pick per hand. Banked hands come back to back, each a 1-of-3 hand, instead of one hand with several picks.
   - A new two-rank Nest upgrade lets one hand take 2 picks, then 3.
   - **Wide Hand** gets two ranks: a hand shows 4, then 5 cards. The default is 3.
   - The Perk "Choice" stays.

### The arsenal
9. **A new save starts with a base arsenal, and the Nest grows it.** The locks sit on the Nest's trunk, so a player has to buy them to go deeper. Locked things never turn up in a hand.
   - **Abominations:** a new save has six: the Rat Wheel, the Maw King, the Great Bubo, the Living Tide, the Drowned God and the Bell Foundry. Each of the other five is its own purchase, the Black Mother first: the Black Mother, the Hellmouth, the Ossuary Clock, the Plague Ship and the Great Crow. A locked form never wakes. Its two Evolutions still work on their own.
   - **Movement:** start with Scurry, Tail Swing and Pack Leap. Burrow, Rooftop Run and Swap are bought.
   - **The Breeds:** each Breed's Perk is bought.
   - **Rare Perks:** some rare Perks are bought. Which ones is settled when the lane starts, from what a first Run needs to learn.

### Bosses
10. **Screen-wide blows belong to the Church.** The three street Church foes each get one charged blow that reaches the whole screen: the Reliquary, the Inquisitor and the Bell of Saint Roch. It is telegraphed in the enemy ink and leaves a dodge. Exterminators keep local blows. Until now only the Archangel's reached the screen.
11. **Lesser gnaws.** The swarm piling onto a stunned boss stays the big one. Smaller, plainer versions mark the lesser meals:
    - a Journeyman or Elite: a shorter pile;
    - a cat or a townsperson: a handful of rats and a quick tug.

    Each still satisfies, but is clearly less than a boss.

    Both lesser sizes were removed after the second beta (20).

### The screens
12. **Loading.** Play goes to a loading screen. In the middle, a ring of rats runs nose to tail round the red stone. Under it, a cut groove fills left to right as the street loads (a threaded load, so the ring keeps moving).
13. **Death.** The crown falls. The stone pops out of it, and a scurry of rats crosses the screen left to right, covering it, and carries the stone off. The scurry wipes in the results. Changed after the second beta: no rat comes to the body or the stone (21).
14. **Results.** The numbers count up, with a cut icon for each: time, kills, Colony at its height, Bones. Personal bests are kept, and a new best is marked.

### The Telling
15. **Grim, dark medieval fantasy, no cartoon figures.** The user: the art should have "a more grim look to it all".
    - The kings, the king, the crow and the rat are cut as figures from a period woodcut, not drawn in outline.
    - The fat round-eared rat goes. The Rat King is the lean one from the title.
16. **Follow the stone.** One continuous camera. The stone holds the same place on the screen, and the world changes round it in match cuts, not fades. Scenes run full bleed, with no moon disc framing them. The stone stays one colour, red.
    - **Cold open,** three beats: a star falls, burning. The crown lands in the mud. A lean rat bites down on the stone, and its eyes take the red.
    - **Earned beats** slot in between, one per milestone: the stone set in the crown, kings kneeling, the daughter who would not, the rope, the crows.
    - Words come on three or four beats only, and never say what the picture already shows.
17. **The title's Rat King moves better.** Its animation is redone with the new figure.

### After the Telling was merged
18. **The Telling is cut like the cards.** The user turned down the merged pass's textured look ("it doesnt fit the style we have right now in game"). It is redrawn like the hand's Perk art, improved: big flat bone-white and black shapes, a few placed gouges, no texture filling grounds, skies or robes. The story, camera, beats and milestones stay.
19. **The end is more horrifying and over the top.** The death and the Results stay as built, but go further. The Lead Rat is torn apart. The scurry is huge and hungry, picks his body to bone and fights over the stone. The dark it leaves fills with eyes. The Results sit on a plate of the aftermath. All of it is in the cards' cut, with no glows or effects. Changed after the second beta: the scurry no longer picks the body or fights over the stone (21).

### After the second beta (2026-12-13)
The user's notes from Steam beta 0.1.0.1011, settled in a grill (docs/work/gods/feedback_beta2.md).

20. **No ring round a corpse.** The lesser gnaws of 11 are gone in both sizes, a person's and an Elite's or Journeyman's: no rats run in to ring a body, tug and run off. Each kill keeps its blood spill and small shake. Real Feeding, Trophy gnawing, the gorge and the swarm piling onto a stunned boss stay (row G1).
21. **Nobody eats the Lead Rat.** The crown is drawn above the swarm as it passes. No rats come to the corpse: the body, the crown and the stone lie where they fell while the scurry crosses and the Results open behind it (row P5). The blow, the torn body and the dark full of eyes stay.

## Order and lanes
Lane rules are as in docs/plan/contrast-and-pressure.md: one Opus lane at a time, and up to two Neon lanes, which code with art that already exists.

| # | Step | Lane | Notes |
|---|------|------|-------|
| 1 | Decisions 1-7 | `look` (Opus), `fights` (Neon) | Built; review and merge 2026-12-07. |
| 2 | Hands and the arsenal (8, 9) | Neon `arsenal` | Both touch the Nest tree and the picker. List the icons needed for the new Nest nodes. |
| 3 | Church screen-wide blows (10) | Neon `blows` | Uses the bosses' own kit. List the art needed. |
| 4 | Loading screen (12) | Opus | Draws the ring of rats and the groove, and codes the threaded load. |
| 5 | Death and results (13, 14) | Opus | |
| 6 | The Telling and the title rat (15-17) | Opus | |
| 7 | Lesser gnaws (11) | Opus `gnaws` | Built and merged 2026-12-07 (docs/work/modes/endless/gnaws/HANDOVER.md). |
| 8 | The Telling cut like the cards (18) | Opus `recut` | Merged 2026-12-07, then turned down by the user as too simplistic (stick-figure kings, a rat's feet not joined). A Fable 5.2 trial panel (branch `fable`) did not convince either. On hold at the user's word: "lets just leave those story panels for now". The "A scene" section in the woodcut-art skill describes the rejected level and wants rewriting when this returns. |
| 9 | A more horrifying end (19) | Opus `dread` | After the recut. |
| 10 | Art debt | Opus | Nest icons, the Lock mark, the Nest ground, the sealed bosses' art, the Evolutions' fixes. |
