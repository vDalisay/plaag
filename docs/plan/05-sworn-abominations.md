# Sworn Abominations and a town that answers: the build

2026-12-13. Builds ADR 0016 (two sworn Abominations) and ADR 0017 (the town answers the Colony's strength) on the `gods` branch, which starts from Codex's `codex/plaag-clarity` at 1796dff5. This supersedes the Perk model of [plan 04](04-abomination-rewards.md) and its [roster](04-abomination-roster.md): no Sources race to four stacks, and there are no Combination Perks. Values marked **default** are proposals for the playtest to tune; everything else was decided by the user.

**Changed after the second beta, 2026-12-13** (docs/work/gods/feedback_beta2.md; ADR 0016 and ADR 0017 amended): the Bone Wyrm comes from an Egg and is fed rat by rat, the Pale Rider guards on one scythe's load, the Siege Cow is The Siege of Caffa, and the town comes on a fixed clock instead of the staircase. Where the text below says otherwise, the section "After the second beta" at the end holds.

## The catalogue

A Perk's `source` names its Abomination, or `Colony`. Every Abomination has seven Perks: two green, two blue, two purple and one legendary, which manifests it. **New** marks a Perk to be made; the rest exist and move or stay.

| Abomination | Green | Blue | Purple | Legendary |
|---|---|---|---|---|
| Rat Wheel | Tail Flail (`lash`), Tide of Teeth (`teeth`) | Drawn Sinew (`sinew`), Overbite (`overbite`) | Millwheel (`upgrade_lash`), Jawbreaker (`upgrade_teeth`) | The Rat Wheel |
| Great Crow | Carrion Call (`crow_call`), Carrion Tide (`carrion`) | Eye-Pecker (`crow_peck`), Black Wings (`crow_wings`) | The Murder Dives (`upgrade_crow_call`, keeps its choice of two flights), The Star's Eyes (`upgrade_crow_peck`) | The Great Crow |
| Great Bubo | Weeping Sores (`pox`), Bubo Rupture (`bubo`) | Dirty Lancet (`lancet`), Plague-bearers (`plague_bearers`) | Confluent Pox (`upgrade_pox`), Black Orchard (`upgrade_bubo`) | The Great Bubo |
| Maw King | Pounce (`pounce`), Cannibal (`cannibal`) | Second Stomach (`belly`), Royal Belch (`bellow`) | Kingfall (`upgrade_pounce`), Bottomless Gullet (`upgrade_cannibal`) | The Maw King |
| Living Tide | The Press (`press`), Surge Shockwave (`wave`) | Runners (`runners`), Strength in Numbers (`numbers`) | The Crush (`upgrade_press`), Black Lightning (`upgrade_runners`) | The Living Tide |
| Drowned God | What Is in the Well (`deep`), Miasma (`miasma`) | Choking Vapour (`vapour`), Quarantine (`quarantine`) | The Open Well (`upgrade_deep`), Second Breath (`upgrade_miasma`) | The Drowned God |
| Black Mother | Dark Young (`march`), Blight Litter (`birth`) | Plague Litters (`litters`), Needle Teeth (`milk`) | The Thousand Young (`upgrade_march`), Firstborn (`upgrade_birth`) | The Black Mother |
| Rat King | Rat King's Crown (`crown`, from the Wheel), Sewer Brutes (`sewer_brutes`, from the Ship) | Royal Guard (`king`, from the Wheel), Knotted Tails (`knot`, from the Ship) | Sewer Kings (`upgrade_sewer_brutes`), **new** The Giants' Table | The Rat King |
| Bone Wyrm | **new** The Wyrm's Skull (The Wyrm's Egg since the second beta), Saint Anthony's Fire (`fire`, from the Clock) | **new** Charnel Hoard, **new** Embers | **new** The Pyre, **new** Brimstone | The Bone Wyrm |
| Pale Rider | **new** The Pale Horse, Powder Pups (`runner`, from the Hellmouth) | **new** And Hell Followed, Bloaters (`bloaters`, from the Hellmouth) | **new** The Sickle, Split Litter (`upgrade_runner`) | The Pale Rider |

The legendary Perks are new resources (`manifest_<form>`), one each.

**Colony Perks** (grey) are the 21 that exist, plus Gnaw and Long Teeth (from the Wheel), Contagion (from the Bubo), Surge Reach (from the Tide), Red Heels (from the Crow), and the Perks that belong to no god by nature: the Calamities (The Blazing Star, Saint Vitus' Dance, Locusts, The Wild Hunt), Rosary of Teeth, Pilgrim Teeth, The Reckoning, the Cursed Rib Cage, Porcelain Teeth, Pied Piper and The Siege Cow (The Siege of Caffa since the second beta), Gnawed Foundations, and The Champion's Sword (still only from the Forsworn).

**Parked** (kept on disk, never offered): every Bell Foundry Perk; the Plague Ship's Plague Trail, House Clouds and Plague Tide; the Hellmouth's Short Fuse, Last Meal, Marrow Nest, Rain of Bodies, Ravenous Frenzy, Hollow Fangs, Last of the Litter and The Swollen Dead; the Bubo's Fleas, Foul Air, Flea Swarm and Black Fog; the Tide's Muster, Shoulder to Shoulder, Sheltered Brood and Drumbeat; the Maw King's Lard, Ham Hocks, Bad Supper and Royal Table; the Drowned God's Black Bile, Ceaseless Breath and Wisp Breath; the Black Mother's Cradle of Lead, Rotten Milk, First Supper, Red Litter and Burrow Feast. Parked forms (Ossuary Clock, Plague Ship, Hellmouth, Bell Foundry) never manifest.

**Removed**: the 55 Combination Perks and their effects.

### The new Perks (texts are **default**)

- **The Wyrm's Skull** (`wyrm`, green, up to 5): a skull on a spine of bones crawls beside the Colony and breathes a short gout of hellfire at the nearest crowd every 4 s. Each level lengthens the gout and shortens the wait. Replaced after the second beta by the Wyrm's Egg (below).
- **Charnel Hoard** (`wyrm_hoard`, blue, up to 3): every Adult the Wyrm holds adds 1% to its hellfire per level.
- **Embers** (`wyrm_embers`, blue, up to 3): hellfire leaves burning ground for 3 s that Infects whoever crosses it.
- **The Pyre** (`wyrm_pyre`, purple): Adults that fall within 6 m of the Wyrm go into it, as if Sacrificed.
- **Brimstone** (`wyrm_brimstone`, purple): the gout sweeps across the street in an arc, twice as wide.
- **The Pale Horse** (`rider`, green, up to 5): on each Surge, Death rides out from the Lead Rat to the pointed spot and back, cutting down whoever is on his line. He rides at most once every 3 s. Changed after the second beta: he guards, and a Surge spends a full scythe (below).
- **And Hell Followed** (`hell_follows`, blue, up to 3): the Hellmouth's jaw follows the Rider, swallows whoever he cuts down and brings them back up as Pups, one Pup for every three swallowed (fewer per level).
- **The Sickle** (`rider_sickle`, purple): his cut is three times as wide.
- **The Giants' Table** (`giants_table`, purple): births feed the Giants from 200 followers instead of 320.

## Rules

- **Rings open by holding.** A god's green Ring is always open. Holding either Perk of a Ring opens the next (the Wyrm's Egg excepted since the second beta, below); levels open nothing. A Perk's colour is its Ring (grey, green, blue, purple, legendary); the old Common-to-Legendary tier no longer decides colour or eligibility.
- **A prerequisite comes along.** A Perk whose prerequisite within the same god is missing is still offered. Taking it grants the prerequisite at level 1 too, and its card says so ("Brings Carrion Call"). No ring can be a dead end.
- **Levels.** Taking a held Perk again raises its level, up to its existing `max_stacks`, never above 5.
- **Hands** keep their size, banking, rerolls, banishes and skip. Colony Perks are offered from the first hand. Every Perk taken from a god adds to that god's weight in later hands (**default** +35% each, up to ×3). The god chosen with the Nest's Starting Lean starts with its rank's lean. A Landmark shows its god from afar and its hand leans to that god. Once a god's legendary Perk is open, it is offered at least every other hand until taken (**default**).
- **Swearing.** Taking a god's first blue Perk while fewer than two Patrons are sworn makes that god a Patron. Its card says "Swear to <god>". Once two are sworn, a hand offers the Patrons' Perks and Colony Perks, and at most one Temptation: a Perk from another god's open Ring.
- **Temptation and Wrath.** A Temptation card shows each Patron's chance of Wrath, e.g. "Wrath · The Drowned God 1 in 7". The chance (**default**) is 5% for a green, 10% blue, 15% purple and 25% legendary, plus 3% for every Temptation already held, times (1 − the Nest's Luck). It is rolled for each Patron when the card is taken. A third god can be climbed to its legendary and manifest.
- **Wrath.** The angered Patron's form comes for the Lead Rat as a boss in the enemy's ink: its own attacks, aimed at the Lead Rat and the Colony, telegraphed like every other danger. A manifested Patron leaves the Colony to do it. While it lives, its Perks sleep. Killing it wakes them and drops its Trophy: the next Perk of its own Rings, or a level of one held.
- **Renouncing.** A Rat Altar offers to renounce a Patron. Its Perks burn, a manifested form leaves, and its place is free to swear another. Nothing else.
- **Manifesting.** A legendary Perk manifests its god for the rest of the Run, and up to three forms can stand together (two Patrons and a Temptation). Each form keeps its own growth. Codex's one-winner state becomes a list.
- **The Rat King.** Births past 320 followers feed Giants only while a Rat King Perk is held. Its legendary Perk knots whatever Giants there are into the Rat King, which then grows with them. With none yet it comes at its smallest.
- **The Bone Wyrm.** Swearing to it replaces the Movement ability with Sacrifice: on the same input, every Adult within 6 m of the Wyrm goes into it (**default** at most once every 5 s). Each Adult it holds adds to it: ribs at 40, legs at 120, wings at 300 (**default**). Its legendary Perk lets it fly, and it sweeps hellfire where Surge points. Changed after the second beta: Sacrifice is rat by rat, and it flies only with wings (below).
- **The Pale Rider.** His legendary Perk has him ride at every Surge without rest, twice as fast, and the Hellmouth at his heels swallows his whole line. Changed after the second beta: a ride still spends a full scythe (below).
- The world's Lean (streets and Bands) stays as Codex left it.

## The town answers (ADR 0017)

- **Tiers.** A hostile Band's Tier is its rung on its Area's pressure ladder: in the Town, ratters 1, the torch mob 2, the Watch 3, pikemen 4, the Fire Watch 5, men-at-arms 6, with the same order in the other Areas.
- **Strength.** The Colony's weight is its Adults by Breed (**default**: plain and Runners 1, Plague-bearers and Bloaters 1.5, Sewer Brutes 3, Giants 10, Pups 0).
- **The staircase.** The clock sets the lowest Tier that comes. When the Colony's weight reaches 1.5× the break line of the highest Tier now coming, the next Tier arrives now. That is never more than one Tier ahead of the clock. The kill rate still sets how many people come. Replaced after the second beta by the clock alone (below).
- **Break lines.** A Surge breaks a line by the weight round the Lead Rat. The Town's **default** lines are ratters 6, mob 8, the Watch 12, pikemen 40, the Fire Watch 55 and men-at-arms 80. The five-rung Areas use 6, 10, 30, 55 and 80. The Abbey uses 8, 20 and 60. Bulk of at least 2.1 breaks only Tiers 1 to 3 on its own.
- **Losses by Band.** Each hostile Band earns blows against followers at its Tier's rate. The **default** rates are 0.8, 1.2, 2, 4, 4 and 6 a second in the Town, the first five of those in the five-rung Areas, and 1, 2 and 4 in the Abbey. Multiply by followers in contact divided by 10, clamping that multiplier to 0.3–3. Halved after the second beta (below).
- **Rout.** During a Surge, Adults on a ranked Band of Tier 3 or higher scatter after 1.5 s of contact if its break line exceeds twice their weight. Letting go of Surge within 2 s calls them back. Those left out are lost.
- **Standards.** Every hostile Band carries a Standard over its middle: notches for its Tier, drawn cracked when the Colony's weight reaches its break line. Opus draws it.

## Lanes

Two Astra lanes build, each on its own branch from `gods`; Opus reviews each feature in the game before it merges, and draws every new figure in a lane of its own. A final review by another Astra and Opus closes the build.

1. **Rings** (Astra): the catalogue, Rings, prerequisites, levels, the dealer, swearing, Temptation cards with their odds shown, the picker's words and colours, manifesting as a list (the seven existing forms and the Rat King), Giants gated by the Rat King. Bone Wyrm and Pale Rider stay out of hands until their lane lands.
2. **Town** (Astra): Tiers, strength, the staircase, break lines, losses by Band and rout, with each Band exposing its Tier and whether it can be broken for the Standard.
3. **Wrath** (Astra, after 1): Wrath bosses for each form, sleeping Perks, the Trophy, renouncing at the Rat Altar.
4. **Wyrm and Rider** (Astra, after 1 and the art): their Perks, Sacrifice, growth, flight and the ride.
5. **Art** (Opus): the Bone Wyrm's stages and hellfire, the Pale Rider and his horse, the Standards, the insignia of the three new gods, and the Wrath look.

## Acceptance

- In a Town run the first hands mix Colony Perks and green Perks of several gods; a blue Perk's card says "Swear to …", and after two oaths hands hold only the two Patrons, Colony Perks and at most one Temptation with its odds.
- A purple taken without its base brings the base; a god never stalls with its next Ring unreachable.
- A legendary Perk manifests its form; two Patrons' forms stand together; a Temptation climbed to legendary makes a third.
- A Rat King run feeds Giants only once a Rat King Perk is held; its legendary knots them.
- Wrath brings the Patron's form against the Lead Rat, its Perks sleep, killing it wakes them and drops a Perk.
- Renouncing at a Rat Altar burns a Patron's Perks and frees its place for a new oath.
- A Bone Wyrm run swaps the Movement ability for Sacrifice at the oath, the Wyrm grows by stage, and its legendary flies.
- The Watch, pikemen and men-at-arms come earlier for a large Colony than for a small one at the same minute, never two Tiers ahead; a thin Surge into men-at-arms routs and loses the rats that are not called back; a full Surge breaks the line.

The second beta replaced the last two cases: its acceptance is in docs/work/gods/feedback_beta2.md, "How it is built". The rout and the break stay.

## After the second beta (2026-12-13)

Settled with the user in a grill after Steam beta 0.1.0.1011 (docs/work/gods/feedback_beta2.md, the row named after each rule). These rules replace the ones marked above.

- **The Wyrm's Egg** (`wyrm`, green, one level) replaces The Wyrm's Skull. It hatches after 500 kills by the Colony's side, counted from when it is taken, and shows the count. Hatching turns the card into The Bone Wyrm at level 1, up to 5: hellfire 6 m every 4 s, each level 1 m more reach and 0.4 s sooner (W1, W2). It is the one card that brings the Wyrm; Saint Anthony's Fire is its burning dance again (W4).
- **The Egg opens nothing.** Nothing else of the Bone Wyrm is offered until the Egg hatches, by any way a Perk is got. Hatching is not swearing: the blue Perks come only after it, and until one is taken the Lead Rat keeps its Movement ability (W3).
- **An Egg again.** A Banish, a trade or Wrath sends the Wyrm back to an Egg at 0 of 500. The Adults it held stay held (W1). A Wyrm in Wrath loses its levels, and beaten it pays three Bones in place of a Trophy.
- **Sacrifice** is rat by rat: a tap gives the nearest Adult within 6 m of the Wyrm, whenever the player likes, and holding gives one after another from 2 a second climbing to 10. With Pounce on the same input a tap leaps and holding past 0.4 s feeds (W6).
- **Growth and flight.** The Wyrm hatches really small and steps up at 40, 120 and 300 held. Its legendary aims hellfire with Surge at once; it flies only with wings and the legendary (W2, W8).
- **The Pale Horse.** Death circles the Lead Rat. His scythe fills in 3 s. Full, he cuts the nearest foe within 6 m of the Lead Rat, one winding up a blow first, or a new Surge sends him riding out to the pointed spot and back. One load is one strike or one ride; holding Surge and the Rat Bell's forced Surge spend nothing. On a pad a full scythe waits while the right stick is tilted. His legendary fills the scythe and rides twice as fast, and the Hellmouth swallows his whole line (R1, R2).
- **The Siege of Caffa** replaces The Siege Cow: the plague-dead in shrouds flung over the walls, with the cow's shadow, crater, six meals and harm to the Lead Rat; the sweep at landing is the plague splash (C1).
- **The town comes on a clock** (ADR 0017 amended). One table of Area minutes sets what comes and when: the opening street from the first second, lone guards from 0:30, one named arrival a minute from 1:20, the End boss at 15:00. Each Tier comes at its minute and never sooner. The kill rate sets nothing. Ratters, the mob and residents never strike; the armed Bands fight back from the first Exterminator. Each Band's rate of blows is halved: 0.4, 0.6, 1, 2, 2 and 3 a second in the Town and 0.5, 1 and 2 in the Abbey. Strength and break lines now decide only fights (T1 to T4).
