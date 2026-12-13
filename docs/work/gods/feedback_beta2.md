# Second beta playtest, grilled (2026-12-13)

The user played Steam beta 0.1.0.1011 (`gods` at 9b0e3e21) and gave this feedback; every item was settled with the user in a grill. It is built on `gods`. Only Opus draws: an item marked **Opus** needs art, and a lane builds with existing art and lists what it needs.

## The clock (pure time, as Vampire Survivors)

| # | Item | Decision |
|---|---|---|
| T1 | Too much too soon in minutes 0-7 | Threats come on a fixed clock; the Colony's strength changes nothing about what comes or when. One table in a data file. Starting table, tuned by playtest: |
| | | 0:00 ratters, mob, residents (they never strike) · 0:30 lone guards, one or two at a time · 1:20 first Elite · 2:20 second Elite · **3:20 first boss, an Exterminator; armed Bands fight back from here; the Watch** · 4:20 pikemen, Elites every 60 s from here · 5:00 the Church's first boss · 6:40 second Exterminator, the Fire Watch · 8:20 the Church's second boss · 10:00 third Exterminator, men-at-arms · after that an Exterminator every 3:20, the Church between them, Bands and Elites growing each minute. The 60 s gap between boss-class arrivals stays. |
| T2 | Ordinary townsfolk | Ratters, the mob and residents never strike the Lead Rat or the rats. Before the first boss only lone guards do. From the first boss the armed Bands (the Watch, pikemen, Fire Watch, men-at-arms) fight back. |
| T3 | Band bite | Each Band keeps its own attack budget (ADR 0017), roughly halved. |
| T4 | Tiers called early | Gone: a Tier comes by the clock alone. Break lines and Routs stay for armed Bands. |
| T5 | The Midwife and the Knight hang back | They walk at the Lead Rat and close in; the swarm defence turns only their blow, never their walk. They stop near their reach, not at 0.72 of it, walk about as fast as the Lead Rat, and strike sooner. The Midwife's blow lands on her target. |
| T6 | The Rooster | Kill all his hens first and he is enraged: twice the damage, speed and Health (his current Health doubles with it). **Opus**: his enraged look. |
| T7 | Cerberus | Three heads attack: up close three bites at once in a fan in front of him; at range three fireballs, one from each head, spreading toward the Lead Rat. **Opus**: the bites' marks, the fireballs. |
| T8 | The Executioner's dash | Slow to very fast, no sliding, and it ends in a wide arc slash (a telegraphed hit of its own). **Opus**: the dash drawings, the arc and better particles. |
| T9 | A boss's health bar | Shows only once the boss is on screen and its intro has played; with no intro (a second entrance in the Run), once it is on screen. |
| T10 | Projectiles | Enemy arrows sink into the ground and stick out of it for a few seconds (only for show). A catapult rock leaves a crater with its stone in it for 10 s; the stone blocks the Lead Rat and the swarm alike, as a wall does. **Opus**: the stuck arrow, the crater and stone. |

## The Bone Wyrm

| # | Item | Decision |
|---|---|---|
| W1 | Level 1 is far too big; it is a late-game Abomination | Its first card is **the Wyrm's Egg**: an egg with a bone skull on it. It hatches after **500 kills by the Colony** (any rat, the Lead Rat or a Perk), counted from when it is taken; the count shows on it. The egg card has no levels and is not offered again until it hatches. **Opus**: the egg. |
| W2 | Hatching | It hatches into a really small Wyrm that grows by the rats sacrificed to it (ribs, legs, wings as now). After hatching the Wyrm card is offered again; each level adds 1 m of reach and breathes 0.4 s sooner, as the Skull's levels do now. **Opus**: the hatchling's size and the hatching. |
| W3 | The oath | Nothing of the Wyrm's past the egg is offered until it hatches: its blue cards (Charnel Hoard, Embers), which swear the oath, come only then. Until it hatches the Lead Rat keeps its Movement ability. |
| W4 | Saint Anthony's Fire | Only its burning dance again; the egg is the one card that brings the Wyrm. |
| W5 | Fire | Burning ground that hurts over time stays Embers' effect, made far easier to see and said plainly on its card. **Opus**: a better gout, a visible burning strip. |
| W6 | Sacrifice | Fed rat by rat: a tap feeds one Adult, whenever the player likes (no wait); holding feeds them one after another, faster the longer it is held. With the Maw King's Pounce on the same input: a tap leaps, holding past 0.4 s feeds. **Opus**: a gorge-like feeding of the Wyrm. |
| W7 | The circle | The Lead Rat's see-through window no longer cuts the Wyrm or the Pale Rider (`window_radius` 0 on their materials), and both stand above the Surge ring. |

## The Pale Rider

| # | Item | Decision |
|---|---|---|
| R1 | Not intuitive | A bodyguard: he circles the Lead Rat on his own and strikes the enemy closest to it. |
| R2 | His clock | His scythe shows it: red, filling from low to high. A full scythe is one strike, or, if the player Surges, one ride out through the Surge line and back, which spends it. Surge with an empty scythe does nothing for him. The Hellmouth keeps swallowing those he kills into Pups. **Opus**: the red scythe filling. |

## Cards and the page

| # | Item | Decision |
|---|---|---|
| P1 | Choosing speed | Any press during the Perk-choosing animation plays the rest of it at 2×. |
| P2 | Drama by rarity | The rarer the card, the more over the top its choosing: a common barely moves, an uncommon about 1 s, a rare about 1.5 s, a legendary about 4 s of full spectacle, as if the player became the lord of pure evil (the page burns red, the god rises, the swarm kneels, a roar). Halved by P1. **Opus**. |
| P3 | Card text | As Vampire Survivors: one plain line of what it does, with its numbers; a later level says only what that level adds; one short line of flavour under it, set apart. Every card is rewritten. **Opus** writes them. |
| P4 | The counts | Over the Lead Rat only the Colony's count; in the top left count / cap. |
| P5 | The death | The crown stays above the swarm's transition. No rats come to eat the corpse: the corpse and the crown lie there. **Opus**: the layering. |
| P6 | The loading screen | Its circle of rats moves again, to show loading, and stays a circle on a 16:10 screen (Steam Deck). |

## Added after the grill (2026-12-13)

| # | Item | Decision |
|---|---|---|
| C1 | The Siege Cow is weird and not thematic | It becomes **The Siege of Caffa**: plague-dead in their shrouds hurled over the walls by a trebuchet, as the besiegers of Caffa did in 1346 (said to have brought the Black Death to Europe). The cow's shadow, crater and meal stay; each body also splashes Infection on the townsfolk it lands among. **Opus**: the flung shrouded dead, the card. |
| C2 | The other curses | Opus reviews all nine for theme and clarity and proposes any further swaps; nothing else changes without the user. |
| D1 | The death screen | It says what killed the Lead Rat, by name with its head cut beside it ("Slain by the Executioner", "Slain by an archer of the Watch"), from the last blow's cause. **Opus**: any head not yet cut. |
| D2 | After death | Death page → results (time, Death Toll, peak Colony, Bones, and "Slain by …") whose default button is **Go to the Nest**, with **Try again** beside it → the Nest to spend Bones → **Try again** (the same Area) or **The Shire**. Today Continue goes straight to the Shire and nothing offers Try again. |
| G1 | The circle of rats round a corpse | That is the Lesser gnaws (`gnaws.gd`, feel-and-telling decision 11): on most kills a few Colony rats run in, ring the body, tug and run off. The ring goes; each kill keeps its blood spill and small shake. |
| W8 | The Wyrm's size | It hatches really small and grows a step at each stage: ribs at 40 rats fed, legs at 120, wings at 300 (flight with its legendary). Today its size never changes. **Opus**. |
| W9 | The Wyrm's motion | Snakelike: the head steers at a set turning rate and the spine follows the head's path (today it is one rigid figure turning instantly about its skull). Hatchling and ribbed stages slither; with legs it walks low like a lizard along its trail; winged and flying it glides in S-curves. **Opus**: the Wyrm cut in pieces that follow a trail; the lane keeps the trail. |

## How it is built

- Lane **Clock** (Astra): T1-T5, T9, P1, P4, P6. The director, `pressure.gd`, `crowd.gd`'s strikes, `elites.gd`, the HUD and the loading screen.
- Lane **Beasts 2** (Astra), beside it: W1-W4, W6 and W7, R1-R2, and the behaviour of T6, T7, T8 and T10. The Wyrm, the Rider, `movement.gd`, `sources.gd`, the Rooster, Cerberus, the Executioner and the projectiles.
- **Opus**, while they run: the card text (P3), then every item marked Opus, and P2 once Clock has merged its picker change. Opus reviews each lane in the game before it merges, then a final review as before.
