# Plaag

A plague roguelite: you play a rat colony spreading the Black Death through a medieval town that never ends, one **Run** at a time, with lasting upgrades in the **Nest** between Runs. Plaag is one game, **Endless**.

## Language

### Player

**Lead Rat**:
The single rat the player steers directly, the one that ate the **Starstone** and wears the **Hanged King**'s crown. The rest of the Colony follows it. While stunned, it cannot steer, **Surge** or use its **Movement ability** for up to 0.8 seconds. It then resists stuns for three seconds. A bleeding wound costs it more health over the next three seconds.
_Avoid_: Player rat, hero, avatar

**Colony**:
All of the player's rats, the **Lead Rat** included. The Lead Rat can start a **Run** alone and Feed to produce **Pups**.
_Avoid_: Swarm, horde, pack

**Colony cap**:
The most followers the **Colony** can hold, counting **Adults** and **Pups** together and leaving out the **Lead Rat** and **Giants**. It starts at 100. Each level of a god's blue or purple **Perk** adds 20. Each level of any Ring of the Living Tide, Black Mother, Rat King or Pale Rider adds another 80. The Living Tide's legendary sets the cap to 1,400. Sleeping and burned Perks give no places. Births with no place are lost.

**Adult**:
A full-grown rat. Only Adults fight (Bite), and only Adults produce Pups.
_Avoid_: Grown rat, soldier

**Pup**:
A young rat born when an Adult Feeds. It travels with the Colony but doesn't fight until it Matures.
_Avoid_: Baby rat, small rat, spawn

**Breed**:
A kind of rat in the **Colony** other than the plain one, brought in by a **Perk** of the same name. A Breed looks different and fights differently, and the more the Perk stacks, the larger the share of births it takes. The first four are Bloaters, Plague-bearers, Sewer Brutes and Runners.
_Avoid_: Unit type, class, variant

**Feed**:
A rat eating a corpse to produce a **Pup**. The **Lead Rat** Feeds by standing still on the corpse, or tears a mouthful off one it runs over.
_Avoid_: Eat, consume, raise

**Mature**:
A Pup becoming an Adult once its maturity time runs out.
_Avoid_: Grow up, level up

**Bite**:
An **Adult**'s automatic attack: it bites the nearest person in range, on a cooldown, adding a chunk of **Infection**. The **Lead Rat** does not Bite; it has the **Swipe**.
_Avoid_: Attack, hit

**Swipe**:
The **Lead Rat**'s own attack: on a steady beat, whether or not anyone is in reach, its claws lash out in one long, thin stroke to the side it faces, and everyone the lash crosses takes **Infection**. A **Glutton** lashes the other side too.
_Avoid_: Fang, Bite, claw, whip

**Follow**:
How the **Colony** moves when it is not **Surging**. While the **Lead Rat** moves, the Colony streams along the path it took, with **Pups** at the tail; when the Lead Rat stops, the Colony pools around it.
_Avoid_: Formation, flocking, swarming

**Surge**:
The **Colony**'s **Adults** leaving their **Follow** for the spot the player points at, for as long as the player holds the Surge input: they stream there, Bite whoever they pass close by, and swarm whoever they find at it, while the **Lead Rat** moves on its own. When it is released, the Colony flows back into its Follow. Whatever acts on Surge aims at the pointed spot.
_Avoid_: Charge, attack mode, offensive stance, command, rally

**Rage**:
A meter the **Colony** fills by killing and Biting. With enough of it the player enrages the Colony: until the meter burns out, every **Adult** Bites harder and runs faster. Unlike **Surge**, Rage is spent.
_Avoid_: Frenzy, fury, berserk

**Miasma**:
The **Lead Rat**'s own attack, unlocked as an upgrade: a ring of **Infection** that pulses outward from the Lead Rat and hits everyone it reaches.
_Avoid_: Aura, plague aura, Lead attack

### Plague

**Contagion**:
An infected person passing the plague to people near them. Unlocked as an upgrade; not available from the start.
_Avoid_: Chain spread, NPC spread

**Hide**:
The whole Colony slipping into a house with the Lead Rat, done at a door while not **Surging**. Pursuers lose track of it while it Bites the people inside.
_Avoid_: Duck, take cover

**Raid**:
Sending a few Adults into a nearby house, on a cooldown, to infect the people inside while the Lead Rat keeps moving. It is done at a door while **Surging**.
_Avoid_: Send rats, infiltrate

### Townsfolk

**Fear**:
How frightened a townsperson is, based on how many rats are near them. It has three bands: Fight, Uneasy (they keep their distance) and Flee (they run). Only someone with leave to fight attacks in the Fight band: the lone guards, the armed Bands from the first Exterminator's minute, Elites, keepers and bodyguards. Ratters, the mob and residents never strike; at most they keep away or flee.
_Avoid_: Panic, morale

**Vigilance**:
The measure that climbs through an **Area**, shown as the **Year** and tolled by a bell at each rise. It starts in the Dark Ages and passes through the Middle Ages, climbs faster under the Nest's Curse and each Pilgrimage, and deepens the **Lead Rat**'s wounds as it rises. It brings and hastens nothing: the **Area clock** decides what comes and when.
_Avoid_: Alarm, difficulty, threat

**Year**:
How far through history the current **Area** has come. Each Area starts in AD 476. The bell shows a later Year with each rise of **Vigilance**. The tenth toll reads 1347, the year of the Black Death.
_Avoid_: Era, age, level, date

**Exterminator**:
A boss who comes for the **Colony** during an **Area**, at a **Square**, and tries to wipe out the plague. Each Area has its own, except the Abbey, where only **The Church** hunts. Its Infection must reach 100% to beat it.
_Avoid_: Boss, hunter, rat-catcher (as the generic term)

**Journeyman**:
A lesser **Exterminator**, smaller than his master, with no **Ward**: the Journeyman of the Executioner, of the Piper and so on. He drops a **Trophy** as an **Elite** does, pays no bounty, and gives way when a real Exterminator comes. The **Area clock** has no minute for him, so an ordinary **Run** does not meet one.
_Avoid_: Mini-boss, apprentice, lesser boss, champion

**Infection**:
A person's plague meter, from 0 to 100%. Anyone above 0% is infected, and it shows as dark ink blotches spreading over them; the person dies at 100%. A **Bite**, a **Swipe**, **Miasma**, **Contagion**, **Perks** and **Abominations** can all spread it. Contagion keeps adding to it after the first hit.
_Avoid_: Health, HP, Resistance, damage (except in **Damage number**)

**Damage number**:
The figure that pops up over a person, or over an **Exterminator**, each time the plague hits them: the **Infection** that one hit added. It floats up a little and is gone. Nothing in the street wears a health bar; these numbers take its place. The one place "damage" is the word, because players know it.
_Avoid_: Hit number, Infection number

**Cleanse**:
Lowering a person's Infection. Only Exterminators (the Plague Doctor among them) can Cleanse; ordinary townsfolk never recover.
_Avoid_: Cure, heal

**Corpse**:
The body a person leaves in the street when their Infection reaches 100%. It holds one meal for the Colony (see **Feed**) and is gone once it has been eaten or left to rot. A slain **Exterminator** leaves one too: a feast of eight meals, which the **Lead Rat** eats before any other body in reach.
_Avoid_: Body, dead townsperson

**Shroud**:
A winding sheet sewn shut round one of the dead and stitched up over the head, as the town buries them. The Dead Carts gather their dead in shrouds, a tipped cart leaves one lying, and **The Siege of Caffa** hurls the shrouded plague-dead over the walls. A shroud is cloth, not a creature: nothing in one stands or rings for the Colony, which has the **Black Mother**'s **Dark Young** and **Cauls** for that. Death, on the Black Death card alone, goes hooded in one. Nothing in Plaag but the **Bone Wyrm** is drawn as a bare skeleton.
_Avoid_: Skeleton, zombie, ghost, mummy

**Guard**:
A townsperson who attacks rats whatever their Fear, once they have leave to fight: a lone guard from the start, the Watch and the other armed Bands from the first Exterminator's minute. A resident in a guard's uniform never fights.
_Avoid_: Soldier, watchman

### Currencies

**Pestilence**:
The common currency, paid once when a person first becomes infected.
_Avoid_: Points, infection currency

**Scraps**:
Small items lying in the streets that the **Lead Rat** picks up for a little **Pestilence** or **Bones**. They are worth the most early on, before kills pay well.
_Avoid_: Pickups, loot, drops, Gleanings

**Bones**:
The rarer currency, paid when an infected person dies.
_Avoid_: Souls, death currency

**Find**:
A rare object lying in an Endless street or dropped by the dead, which the **Lead Rat** takes by walking over it. Every **Elite** leaves one and every **Exterminator** two. There are eight: the Knell calls all the **Blight** lying in the street to the Lead Rat; the Censer sickens everyone in sight; the Hourglass holds the town still for a few breaths; the Rind closes a wound; the Tithe Purse pays **Bones**; the Plague Cart brings **Pups**; the Black Candle doubles the **Blight** taken for a while; the Rat Bell sends the whole **Colony** into a harder **Surge** without the input.
_Avoid_: Item, pickup, power-up, loot

### Structure

**Endless**:
The game: the **Lead Rat** wanders a town that never ends, and the **Colony** grows a build from **Perks** until the Lead Rat dies or the **Archangel** is beaten. It is Plaag's only game.
_Avoid_: Survivors mode, infinite mode, Wander, mode

**First Night**:
Plaag's tutorial: the night the **Lead Rat** ate the **Starstone**, walked once after the **Telling** on the first Play and again from its own vignette on the **Shire**. A fixed road from the **Hanged King**'s tree to the Town's gate, taught one lesson at a time, where the Lead Rat starts tiny, grows in jumps, gorges on the **Drunkard** for its first **Pups** and ends at the gate against the **Gatewarden**. Its **Perks** are always the same. It is not a **Run**: a Lead Rat that dies in it goes down to the **Nest** and comes back at the start of the lesson it died in.
_Avoid_: Tutorial, prologue, training (in text the player reads), level

**Drunkard**:
The man asleep drunk on the road in the **First Night**, the first person the **Lead Rat** kills. He never wakes; gorging on him births the **Colony**'s first **Pups**.
_Avoid_: Sleeper, drunk, victim

**Gatewarden**:
The keeper of the Town's gate, met at the end of the **First Night**: a man with a halberd and a lantern whose few slow blows are marked before they fall and hurt a great deal, and who stands spent after each round of them. Once in the fight, and again whenever the **Colony** is down to two **Adults**, he leaps over the wall and sends cats and one **Guard** to fight in his place, each of whom dies into **Pups**. When they are dead he comes down on the **Lead Rat** and kneels open a moment. His **Infection** must reach 100% to beat him, and beating him opens the Town.
_Avoid_: Gatekeeper, tutorial boss, Guard (a townsperson), Exterminator

**Mauled**:
The man lying torn open by a beast on the road below the Town's gate in the **First Night**, holding a page. The **Lead Rat** takes it by walking over it, and it deals a **Perk**: the night's lesson that the dead can hold one.
_Avoid_: Corpse (any dead body), Find

**Run**:
One game of **Endless**, from the first step of the **Lead Rat** until it dies or the player ends it. Only the wallet, the **Nest** and the **Bests** last from one Run to the next. After a death the results lead down to the Nest, and Try again starts a fresh Run in the **Area** the dead one began in.
_Avoid_: Round, level, wave

**Area**:
A place an **Endless** run passes through, with its own ground, buildings, townsfolk and **End boss**. A run starts in the town, or in any Area a run has reached before, chosen on the **Shire**; beating an Area's End boss and walking on leads to the next.
_Avoid_: Level, map, biome, stage, District (retired)

**Area clock**:
The fixed table of minutes, counted from the start of each **Area**, on which its threats come, whatever the **Colony**'s strength. The street is peopled from the first second, and outside the Abbey lone guards patrol from 0:30. From 1:20 one named arrival comes a minute: an **Elite**, an **Exterminator** or a foe of **The Church**, with the **End boss** at 15:00. None comes during a boss fight or within a minute of the last; an Elite whose minute passes is skipped. Walking on starts it again.
_Avoid_: Schedule, timer, wave clock, Vigilance (the Year)

**End boss**:
The last enemy of an **Area**, a foe of **The Church** who lands in a **Square**, seals it and fights in phases until it falls. The **Archangel** is the last of them. In the Abbey the Reliquary, Inquisitor and Bell of Saint Roch come before it.
_Avoid_: Final boss, area boss, stage boss, mid boss (for Exterminators)

**Blight**:
The meter in **Endless** that fills from Blight the **Colony** picks up where people and **Prey** die, drawn as a gnawed rat's tail growing along the top of the page toward the level's number. Each time it fills, the player is owed a **Perk**. Each level owed waits for a separate hand.
_Avoid_: XP, experience, level bar

**Perk**:
An upgrade to the **Lead Rat** or the **Colony** for the current **Run**, usually one of three offered in a hand. Each belongs to one **Abomination** or is a **Colony Perk**, and its colour is its **Ring**. Taking a Perk again raises its level up to its limit, at most five. A missing prerequisite of the same Abomination comes with it at level one. A premium offer at a site may cost living **Adults**.
_Avoid_: Mutation, power-up, card

**Chest**:
An occasional discovery in an **Area**, guarded by a local foe. Defeating the guardian reveals a free prize, usually one **Perk**, sometimes a pair or a double stack. The player can spend **Adults** once to replace the prize at random.
_Avoid_: Find, Trophy

**Abomination**:
A god of **Endless**, worshipped through the **Perks** that belong to it. Its legendary Perk makes it **Manifest** in the street for the rest of the **Run**.
_Avoid_: Source, Archetype

**Colony Perk**:
A **Perk** that belongs to no **Abomination**: health, speed and basic growth. The Colony Perks are the grey **Ring**.
_Avoid_: General Perk, shared Perk

**Ring**:
One step of **Perks** towards an **Abomination**. The grey Ring holds the **Colony Perks**. Each Abomination then has a green, a blue and a purple Ring of two Perks each, and its legendary Perk. Holding either Perk of a Ring opens the next, except the **Wyrm's Egg**, which opens nothing until it hatches. If every Perk in a Ring is parked or locked by the **Nest**, the player skips that Ring.
_Avoid_: Tier, rarity, branch

**Patron**:
One of the two **Abominations** a player has sworn to in a **Run**.
_Avoid_: Main god, favourite, Source

**Swear**:
To make an **Abomination** a **Patron** by taking its first blue **Perk** while fewer than two are sworn.
_Avoid_: Pledge, commit, worship

**Manifest**:
An **Abomination** taking form in the street through its legendary **Perk**. Each **Patron** can manifest, and so can a third Abomination climbed through **Temptations**. The form stays for the **Run** unless its Patron turns against the **Colony** or the player **Renounces** it.
_Avoid_: Awaken, transform, evolve

**Temptation**:
A **Perk** of an **Abomination** that is not one of the player's **Patrons**, once two are sworn. At most one appears in a hand. It shows each Patron's chance of **Wrath**, which rises with its Ring and every Temptation held. The Nest's Luck lowers that chance.
_Avoid_: Heresy, off-path Perk

**Wrath**:
A **Patron** turned against the player by a **Temptation**. It sends a cursed sludge copy of the **Lead Rat**, with a small swarm of sludge rats at its heels, to fight with the Patron's power on the next free **Elite** minute of the **Area clock**, in the Elite's place. The Patron's own form does not come. While the copy fights the **Colony**, the Patron's **Perks** sleep. Killing it wakes them, returns its manifested form and drops a **Trophy** from its **Rings**. A **Bone Wyrm** in Wrath loses its levels: killed, it leaves a **Wyrm's Egg**, its form waits for the hatching, and it pays three **Bones** in place of a Trophy.
_Avoid_: Anger, jealousy, betrayal

**Renounce**:
To give up a **Patron** at a **Rat Altar**. Its **Perks** burn, its form leaves even in **Wrath**, and its place is free for a new oath.
_Avoid_: Abandon, unswear

**Bone Wyrm**:
The **Abomination** that is a dragon of bare bones. It comes as a **Wyrm's Egg** and hatches small, a skull and a spine that slithers beside the **Colony**, its spine following its skull. It grows with every **Adult** given to it by **Sacrifice**. Its legendary **Perk** aims its **hellfire** where **Surge** points, and with wings it flies.
_Avoid_: Dragon, skeleton, Charnel Wyrm

**Wyrm's Egg**:
The **Bone Wyrm**'s first **Perk**: an egg with a bone skull on it, which hatches into the Wyrm after 500 kills by the **Colony**'s side, counted from when it is taken. It has no levels, and nothing else of the Wyrm is offered until it hatches. Hatching is not swearing. Losing the Wyrm, by a **Banish**, a trade or **Wrath**, makes it an Egg at 0 again; the Adults it **held** stay held.
_Avoid_: Wyrm's Skull, dragon egg

**Pounce**:
The Maw King's leap on the **Movement ability** input. The **Lead Rat** jumps where the player points and strikes on landing. It recovers in three seconds before cooldown bonuses. With **Sacrifice** too, a tap Pounces and holding past 0.4 seconds Sacrifices; letting go of a hold never Pounces. Pounce keeps its own recovery, and Sacrifice has none.

**Sacrifice**:
Giving the **Bone Wyrm** **Adults** one at a time, in place of the **Movement ability** of a **Lead Rat** sworn to it. A tap gives the nearest Adult follower within 6 m of the Wyrm; holding gives one after another, faster the longer it is held. The Adults leave the **Colony**.
_Avoid_: Feed (rats Feed on corpses), tithe, offering

**held**:
Said of the **Adults** the **Bone Wyrm** keeps through **Sacrifice** or The Pyre for the rest of the **Run**, even while it is an Egg again. At 40 held it grows ribs, at 120 legs and at 300 wings. Each Adult held strengthens its **hellfire**, and Charnel Hoard raises that gain.
_Avoid_: Fed, eaten

**hellfire**:
The fire the **Bone Wyrm** breathes in a short gout. Whoever stands in the gout takes **Infection**. Embers leaves the street burning and Brimstone sweeps the gout in an arc.
_Avoid_: Breath weapon, beam

**Pale Rider**:
The **Abomination** that is Death on a starved pale horse, who guards the **Lead Rat**. He circles it, and whenever his scythe is full he cuts down the enemy nearest it within his reach. A new **Surge** with a full scythe sends him riding out through the pointed line and back instead: one full scythe is one strike or one ride. The **Hellmouth** follows him and brings whoever he cut down back up as **Pups**.
_Avoid_: Death, horseman, reaper

**Plague Ship**:
A parked **Abomination**: a galley crewed by rats that sails the streets on a tide of rats with the **Lead Rat** at the helm. Its ram breaks houses, its oars are tails, its crow's nest hurls rats and the Black Mother's **Cauls**, and the rats breaking under its bow carry the **Crowd** along and heap it against the walls. It grows from a cog to a galley and then leads a fleet. **Surge** is full ahead, and letting go of it drops the anchor.
_Avoid_: Boat, ghost ship, pirate ship

**The Black Mother**:
The **Abomination** of birth: a hill of black rope on goat legs, all mouths and lashing ropes, who walks beside the way the **Lead Rat** came while her young follow him in a herd. Every few seconds the herd closes into a ring and stamps the street flat. Whoever falls to her young is born among them, each kill they make births two **Pups**, and her black birth lies wet along the way she walked. Her herd grows with the dead. Her young also stand round the Ossuary Clock, climb out of open graves and lead the Dead Carts, and the **Plague Ship** hurls her **Cauls**.
_Avoid_: Danse Macabre, Death, goat god, Shub-Niggurath

**Dark Young**:
One of the **Black Mother**'s young: a heap of black rope the height of a man on two goat legs, split by a red mouth full of teeth, its ropes lashing. By the **Perk** of the same name a young bursts up out of the street where the **Crowd** is thickest near the **Lead Rat**, stands rooted there a while lashing everyone round it, then sinks back; under the Black Mother they follow in a herd. Twelve stand at the hours of the Ossuary Clock and strike them, they claw up out of the Open Grave's graves, and one leads each Dead Cart. They are never drawn hooded or sewn in a sheet.
_Avoid_: Shroud, dancer, spawn, tentacle monster

**Caul**:
One of the **Black Mother**'s birth sacs: black, long, swollen with her young, her bitten cord trailing from it. The **Plague Ship** hurls them; a caul that lands splits, the rats in it run out, and the torn caul stays on the stones. An open grave leaves one when it shuts.
_Avoid_: Shroud, bundle, egg, sack

**Hellmouth**:
The beast's jaw of a painted doom that follows the **Pale Rider**, swallows whoever he cuts down and brings them back up as **Pups**. As a parked **Abomination** of its own it opens in the street and heaves itself after the **Lead Rat**, tongues of rats drag the **Crowd** into it, and in the end the street itself is a jaw that bites on a beat.
_Avoid_: Monster, mouth, portal

**Sore**:
A swelling that comes up out of an **Endless** street where the infected walk and die, by the **Perk** Weeping Sores. Sores ripen, tie themselves together with veins and burst; whoever crosses a vein sickens.
_Avoid_: Mine, pustule, trap

**Great Bubo**:
The **Abomination** of the plague itself. A mother **Sore** beats under the cobbles, every beat runs out through the veins and splits whatever is ripe, and each burst seeds two more. Boils grow on houses until they split, and the sick swell and burst over the next.
_Avoid_: Plague heart, tumour

**The Drowned God**:
The **Abomination** of what is in the well. The street sinks into black water wherever the **Lead Rat** goes, all but the ground under it. Limbs rise round it, slam in lines, sweep crowds and pull houses under, small ones drag people down, and whoever its eye rests on becomes a Cultist. **Surge** brings every limb down at once, the way the Lead Rat is heading.
_Avoid_: Kraken, Cthulhu, sea monster

**Limb**:
One arm of what is in the well. A small one takes a person; a great one belongs to **The Drowned God**.
_Avoid_: Tentacle (in text the player reads)

**Cultist**:
One of the **Crowd** whom the Drowned God's eye has rested on: robed, kneeling, then walking into the water. Each feeds it as three deaths would.
_Avoid_: Minion, convert, zombie

**Calamity**:
A **Colony Perk** that sends for something nobody aims and that comes back on its own clock. The four Calamities are the Blazing Star, Locusts, Saint Vitus' Dance and the Wild Hunt. One that can hurt the **Lead Rat** is Cursed and shows itself first.
_Avoid_: Disaster, event, ultimate

**Prey**:
The animals an **Endless** run begins on, before its **Colony** is worth fearing: pigeons, hens, a pig, a stray dog and rival rats. Adults Bite them and the **Lead Rat** pounces on what it touches. They give **Blight** and births, and a beaten rival joins the **Colony**. None of them counts as a death, and they thin out after two and a half minutes.
_Avoid_: Animals, critters, mobs, wildlife

**The Siege of Caffa**:
A Cursed **Colony Perk**: the plague-dead in their **Shrouds** are flung into the street from beyond the walls, as the besiegers of Caffa did in 1346. Each leaves a crater, a plague splash and a meal. Nobody aims them, so they can land on the **Lead Rat** as well.
_Avoid_: Siege Cow, cow bomb, meteor

**Crowd**:
The town coming out in numbers during an **Endless** run: from the first second of an **Area**, and more with every minute of its **Area clock**. How fast the **Colony** kills changes nothing. They come in Bands.
_Avoid_: Wave, spawn, mob (a Torch Mob is one kind of Band)

**Band**:
People of the **Crowd** who come together: a Market Day stands in a street and runs when the **Colony** reaches it, a Procession of pilgrims or flagellants walks straight through, and ratters and a Torch Mob turn out against the rats but never strike and run from the swarm. Before the minute of the **Area**'s first **Exterminator** only a lone guard or two strike; from then on the armed Bands (the Watch, pikemen, the Fire Watch, men-at-arms and their like elsewhere) hunt the **Lead Rat** and strike at it. About once a minute three Bands of one kind come at once. A hostile Band has a **Tier** and carries a **Standard**.
_Avoid_: Squad, pack, group

**Tier**:
A hostile **Band**'s place on its **Area**'s ladder, from ratters to men-at-arms in the Town. Each Tier comes at its own minute of the **Area clock**, and nothing the **Colony** does brings one sooner. The weight of the Colony's **Adults** by **Breed** and its Giants decides only whether it can break a Tier's line. **Pups** weigh nothing. Bands outside the ladder have Tier 0.
_Avoid_: Level, rank

**Standard**:
The banner a hostile **Band** carries in the enemy's ink, notched for its **Tier** and shown cracked when the **Colony**'s **Adults** are enough to break its line.
_Avoid_: Banner, flag, health bar

**Rout**:
**Adults** scattering during a **Surge** after 1.5 seconds against a ranked **Band** of **Tier** 3 or higher whose line needs more than twice their weight to break. Letting go of Surge within two seconds calls them back. Those left out are lost.
_Avoid_: Retreat, panic, morale

**Hue and Cry**:
A **Band** raised against the **Lead Rat**: it comes from out of sight and chases the Lead Rat until it is beaten. Each new kind of Band is first announced by a Hue and Cry of it.
_Avoid_: Squad, hunt (the Wild Hunt is a Calamity), ambush

**Cordon**:
A ring of an armed **Band** that forms round the **Lead Rat** at a distance and closes in until the **Colony** bites through it. Its line is marked in the enemy's ink. None forms before the **Area**'s first **Exterminator** has come (in the Abbey, the first foe of **The Church**), nor during a boss fight.
_Avoid_: Encirclement, ring event, trap

**Chain**:
Deaths in **Endless** that follow one another without a gap. Each tier of the Chain makes the **Colony**'s street weapons stronger, wider and faster and births **Pups**, and the gap it allows grows shorter. When too few die in time it breaks and loses three tiers.
_Avoid_: Combo, streak, multiplier

**Volley**:
Arrows a company of **Archers** shoots into an **Endless** street, in patches marked on the ground first. Volleys come closer together and bite harder the longer the run lasts, and a company that is dead or broken shoots none.
_Avoid_: Barrage, arrow rain, bolts

**Archers**:
A company of hooded bowmen in **Endless** who stand off behind shields or on a roof and shoot **Volleys** on their captain's flag. They draw knives once the **Colony** is among them. More companies come as the **Area clock** runs, the first at 3:30.
_Avoid_: Garrison, crossbowmen, bowmen

**Trebuchet**:
An engine a crew wheels into an **Endless** street to throw stones, burning barrels and hives at marked ground. What lands breaks houses and kills the town's own people too, and a stone lies in its crater for ten seconds, blocking the **Lead Rat** and the **Colony** as a wall does. Its crew can be killed and the engine gnawed until it collapses.
_Avoid_: Catapult, siege engine, mortar

**Giant**:
A great rat in **Endless** fed by births after the first 320 followers and up to the **Colony cap**, while the player holds a **Perk** of the **Rat King**. The Giants' Table lowers the threshold to 200 followers. There can be six Giants of growing size.

**Rat King**:
The **Abomination** of the **Giants**, who knot together by their tails when it **Manifests**. It goes where the **Lead Rat** is heading and charges with the **Surge**.
_Avoid_: Boss rat, final form

**Rat Wheel**:
The **Abomination** of flails: rats knotted by their tails into wheels that roll round the **Lead Rat**, heavier for every **Adult**.
_Avoid_: Flail wheel, Rat King

**Cursed Perk**:
A **Perk** of any **Ring** whose benefit comes with a lasting drawback the player sees before choosing it.
_Avoid_: Lunar item

**The Flagellants**:
A **Cursed Perk** that doubles street weapon damage. Every reroll costs **Adults**. A **Chest** charges them only once.
_Avoid_: Rib Cage

**Landmark**:
A notable place in an **Area** that belongs to one **Abomination** and shows it from afar, such as a charnel pit or a pest house. Once the **Colony** defeats its keepers, the player chooses from a free hand that leans to its Abomination, or spends **Adults** on a stronger offer.
_Avoid_: Checkpoint, shrine, waypoint

**Signature quest**:
An optional objective unique to one **Area**, such as freeing a trapped boat in the Harbour. Completing it earns a choice of **Perks**.

**Death Toll**:
Everyone killed since the start of an **Endless** run. It never falls.
_Avoid_: Kill count, score, kills

**Best**:
The most any **Run** has come to in time, **Death Toll**, **Colony** at its height and **Bones** banked, each kept from one Run to the next. The Results mark a Best that a Run beats.
_Avoid_: High score, record

**Lean**:
What an **Endless** run favours. Hands lean towards the **Abominations** the player has taken **Perks** from, and from the start towards the one chosen in the **Nest**. The streets and **Bands** lean too, differently each run, unseen.
_Avoid_: Seed, bias, strain

**Rat Altar**:
A place in an **Endless** street where the player can inspect a trade and give up **Adults** and one held **Perk** for a Perk of the altar's **Abomination**, or **Renounce** a **Patron**.
_Avoid_: Trade shrine, printer, shop

**Plague Bonfire**:
A heap in an **Endless** street that is lit by killing people beside it. Once it burns, the player throws one **Perk** into it, and that Perk is not offered again during the run.
_Avoid_: Banish, purge

**Banish**:
Burning one **Perk** offered in a hand, so that it is not offered again during the **Run**; the hand is dealt again without it. The **Nest** gives the banishes a Run starts with.
_Avoid_: Ban, remove, Plague Bonfire

**Trophy**:
A **Perk** dropped by a fallen **Elite**, **Journeyman**, **Exterminator** or **Patron** in **Wrath**. The **Lead Rat** stops to gnaw it before the Perk or its choice appears. If taking it would **Swear** an oath or risk **Wrath**, the player can leave it. A Trophy whose Perk can no longer be taken pays three **Bones** instead.
_Avoid_: Drop, loot

**The Press**:
A street ability in **Endless**: a rank of the **Colony**'s own Adults rushes ahead of the **Lead Rat**, Bites and returns, wider for every rat there is.
_Avoid_: Wave, charge

**The Living Tide**:
The **Abomination** of the **Colony** itself. The whole **Colony** rears into one breaking wave of rats as wide as the street, which carries the **Crowd** along. How large it is comes from how many rats there are, and **Surge** throws it.
_Avoid_: Tsunami, rat wave

**Glutton**:
A **Maw King** build that feeds the **Colony** to the **Lead Rat**: he devours Pups and then Adults and grows, and the Colony shrinks.
_Avoid_: Solo build, king build

**The Maw King**:
The **Abomination** of gluttony: the **Lead Rat** as one monstrous rat who fights for himself.
_Avoid_: Giant (those are the fed great rats), Rat King

**Gnawed Foundations**:
The only **Perk** with which the **Colony** brings houses down in **Endless**. A fallen house is ground anyone can walk over.
_Avoid_: Demolition

**The Church**:
The enemies who come late in an **Endless** run to wash the plague away: the Reliquary, the Inquisitor, the Bell of Saint Roch, the Cherub and the Archangel. Each is the **End boss** of an **Area**. Where its light falls the page is bare. The Inquisitor warns of his crosses, chains and pyre in the same ink as the **Exterminators**.
_Avoid_: Holy faction, paladins, crusaders

**Reliquary**:
A shrine of **The Church** carried through the street by bearers. Inside its light **Infection** is washed away and rats burn. It falls when its bearers do.
_Avoid_: Ark, shield

**Inquisitor**:
A man of **The Church** who lays burning crosses over the street and chains the **Lead Rat**.

**Bell of Saint Roch**:
A bell of **The Church** on a cart. Every toll sends short waves of sound rolling at the **Lead Rat**, and rats they cross turn to ash. Its cart charges down the street and scars it. It stops when its ringer dies.

**Cherub**:
An angel of **The Church** with four faces on one neck (a man, a lion, an ox and an eagle), four wings and a flaming sword that turns every way. It guards the road to the Abbey as the **End boss** of the Countryside.
_Avoid_: Cherubim (as the singular), putto, cupid

**Archangel**:
The last enemy of **The Church** and the goal of an **Endless** run. It ends the road as the **End boss** of the Abbey. It bears the largest shard of the **Starstone** and wears the **Hanged King**'s daughter's circlet. Defeating it wins the run.
_Avoid_: Final boss, angel

**Starstone**:
A stone that fell from the sky, a shard of something vast beyond the stars that still dreams through whoever holds or eats it. Set in a crown it gave kings their power; **The Church** keeps its other shards, and its miracles are that power tamed. The plague is its dream spreading, and the Drowned God is a glimpse of what it is.
_Avoid_: Meteorite, gem, artifact

**Hanged King**:
The last king to wear the **Starstone** crown. After **The Church** let his daughter's land be overrun because she would not kneel to it, he hanged himself from a tree; animals and crows fed on him, the crown fell and the stone came loose, and a rat ate it and became the **Lead Rat**.
_Avoid_: Dead king, old king

**Forsworn**:
The **Hanged King**'s champion, who swore to the King and to **The Church** and broke both, standing by while the daughter's land burned. The **Starstone**'s dream fills what the broken oath left: a towering knight split open, with an eye where his face should be. An optional boss of **Endless**, met only under the Hanged King's tree with the **King's signet**, and harder than the **Archangel**. He comes on the next free **Elite** minute of the **Area clock**, in the Elite's place, if the **Lead Rat** is still under the tree with the signet.
_Avoid_: Knight (a person of the Crowd), Oathbreaker, Champion, black knight

**King's signet**:
The **Hanged King**'s ring, a rare drop from an **Elite**. Carried to the Hanged King's tree in the Countryside, it calls the **Forsworn**.
_Avoid_: Key, ring, relic

**Telling**:
The story told in woodcut before the first run, following the **Starstone**: one camera stays on the red stone while the world changes round it in match cuts. The cold open is three beats: the stone falls burning, the crown lands in the mud, a lean rat bites the stone and its eye takes the red. Five earned beats slot in between, each once its milestone is met in a run: the stone set in the crown, the kings kneeling, the **Hanged King** before his daughter's burning land, the rope, the crows. Words come on three beats only. Shown once by itself on the first Play; "The Starstone" on the title tells it again with every beat earned since. The daughter is never shown.
_Avoid_: Intro, cutscene, story mode

**Murder**:
The crows that serve the **Colony** in an **Endless** run: they dive on people, blind them, carry the plague from roof to roof and eat the dead. Carrion Call summons one, two, then four birds. Each dives every two seconds. A fourth pick commits the flock to four explosive divers or eight full-strength birds.
_Avoid_: Flock, birds, crow swarm

**Great Crow**:
The **Abomination** of carrion: the **Murder** gathered into one great crow wheeling over the **Lead Rat**, growing from a flock to a great crow to a sky that blacks out the page. **Surge** sends it diving down the street the Lead Rat faces. Dive-bombers end this flight with one blast. Sky Swarm follows with a delayed pass.
_Avoid_: Raven, bird boss

**Executioner**:
An **Exterminator** in **Endless**: slow, hooded, with an axe whose arcs cut through the swarm. His dash builds from slow to very fast and ends in a wide, warned slash.

**Piper**:
An **Exterminator** in **Endless** who lures the **Colony**'s own Adults to dance behind him. Striking him frees them.

**Quarantine Master**:
An **Exterminator** of the Harbour who hangs yellow flags and chains off the quays into pens that cut the **Colony** apart, and has moored boats with rats aboard set alight.

**Net-Caster**:
An **Exterminator** of the Harbour who casts weighted nets over the **Colony** and hauls what they hold to the water to drown, until the rats bite through.

**Fumigator**:
An **Exterminator** of the Plague Pits whose smoking pots of sulphur and herbs send a choking smoke drifting with the wind.

**Gravedigger Captain**:
An **Exterminator** of the Plague Pits who digs open graves across the street, which no rat can cross until they fill again, and caves the earth in on the rats caught in them.

**Charnel Abbot**:
An **Exterminator** of the Plague Pits: an abbot who fled his abbey and made the plague pit his church. Under a mitre of bones, with a crozier hung with a burning lantern of skulls, he burns the dead on pyres, flings burning bones and raises walls of bone.
_Avoid_: Bone-Burner (his old name), monk, priest

**Burning Rider**:
An **Exterminator** of the Countryside: a sack-hooded horseman dragging chained bales of burning straw, who gallops lines of fire across the fields to cut the **Lead Rat** off and closes them into rings.
_Avoid_: Field-Burner (his old name), **Pale Rider** (the Colony's own Abomination), horseman

**Mother of Cats**:
An **Exterminator** of the Countryside, a crone whose skirts pour out packs of feral cats, one pack after another, weak alone but many, that hunt the **Colony**'s edges; she grows fatter with every rat they bring her.

**Gaoler**:
An **Exterminator** of the Countryside: a hooded giant with a prisoner's iron ball chained to his wrist and a ring of keys at his belt, who swings the ball wide, slams it down hard enough to break houses and throws it out to drag it back.
_Avoid_: Rat-Knotter (his old name), flail knight, **Forsworn**

**Elite**:
A named person or beast of the **Crowd** in **Endless** who walks at the **Lead Rat** with a warned attack of their own and wears a **Trophy**: the Butcher, the Leper, the Sexton, the Starving Bear, the Manticore, the Knight, Cerberus the Houndmaster or the Torchbearer. The Starving Bear is a wild bear starved to the bone. The Manticore is a lion with a man's face and a scorpion's tail that throws spines. The Knight thrusts twice, lunging forward with each. Cerberus, a three-headed hound, has three moves by turns: three bites at once up close, three fireballs from afar and a call for dogs. Elites come on the Elite minutes of the **Area clock**; one whose minute passes during a fight is skipped, and **Wrath** or the **Forsworn** can take its minute.
_Avoid_: Miniboss, champion

**Anointed**:
A much harder **Elite** blessed by **The Church**: it carries two Elites' attacks, using them by turns, takes far longer to sicken and leaves two Trophies' worth when it dies. The **Area clock** has no minute for one, so an ordinary **Run** does not meet it.
_Avoid_: Champion, blessed elite, tier-2 elite, overloaded

**Ward**:
The stretch of a fight in **Endless** in which an **Exterminator** or a boss of **The Church** cannot be hurt and sets the player a task. When it ends the boss stands exhausted.
_Avoid_: Invincibility phase, shield phase, immunity

**Square**:
The open ground a town in **Endless** makes ahead of the **Lead Rat** for an **Exterminator** to come to. Only houses out of sight are cleared for it; the houses in view stand until the Exterminator's blows, or the Exterminator walking into them, smash them to rubble the Colony can cross.
_Avoid_: Arena, boss room

**Gallows**:
A place in an **Endless** street where the player has half a minute to kill as many as they can. The more die, the higher the **Ring** the player can earn.
_Avoid_: Challenge, kill rush

**Movement ability**:
The move the **Lead Rat** chooses early in a **Run** and keeps to its end. The hand offers three of Scurry, Burrow, Tail Swing and Pack Leap. The **Nest** can add Rooftop Run and Swap to the pool. The **First Night** always offers Scurry, Burrow and Pack Leap. Taking **Pounce** or swearing to the **Bone Wyrm** replaces it with Pounce or **Sacrifice**. The chosen move returns when neither takes its place.
_Avoid_: Dash, skill, active

**Nest**:
The rats' warren under the city, where Bones buy lasting boosts to the **Lead Rat**, the **Colony** and the **Run** between **Endless** runs, rank by rank, each rank far dearer than the last. Each boost is a chamber that fills as it is bought. After a Run's death the results lead down to it, and it leads out to Try again in the **Area** that Run began in, or to the **Shire**.
_Avoid_: Shop, meta menu, hub, unlocks

**Shire**:
The land between **Runs**, a printed scroll map in woodcut, lying on a desk in a window's light, that the **Lead Rat** walks with a small **Colony** at its heels. Roads join the doors of the **Areas** a run has reached, each a small black vignette (the Town's walled gate, the Harbour's warehouse, the Pits' church, the Countryside's farmstead and the Abbey's three spires). The **First Night** stands as a small bare tree on the road outside the Town's gate. An Area lies under ink until a run reaches it. When a run walks on from an Area, or wins at the Abbey, that land lies ravaged, its vignette in ruins, its land burnt, the paper scorched. The **Colony** bites through a door in a **Surge** to start a Run in that Area, and bites its way into the **Nest**'s burrow and to the **Starstone** in the same way. Play on the title leads to it, and a won Run ends on it. After a death the **Nest** leads to it, or past it straight back into the Area the Run began in, as often as the player tries again.
_Avoid_: Overworld, map, world map, level select, hub

## Retired

Words of the games Plaag no longer has, and of Endless's older builds. They stay here so older notes can be read; none of them names anything in **Endless** now.

- **Candle**: the removed timed game, and the timer of its Rounds.
- **Round**: one stretch of play in a District of the Candle game; in Endless say **Run**.
- **District**: one fixed area of the city in the Candle game, with its own Exterminator.
- **Scroll Map**: the Candle game's map of the Districts between Rounds.
- **Upgrade Tree**: the Candle game's permanent upgrades; the **Nest** holds lasting upgrades now.
- **Outcry**: the Candle game's alarm bar that summoned the Exterminator.
- **Decay**: the ageing of the page as the Outcry filled.
- **Carry-over**: the share of the last Round's Colony the next Round started with.
- **Hygiene**: a District trait that made people harder to infect.
- **Prospect**: the removed game of very short Rounds and a large upgrade tree.
- **Archetype**: a family of Endless Perks for one way of playing; Perks belong to an **Abomination** now.
- **Evolution**: an Endless ability woken by fully stacking one Perk and holding its partner; Abominations no longer come from recipes.
- **Source**, **Favoured Source**, **Transformation**: the Abomination reward prototype's words for an Abomination, a favoured one and the first to four stacks; say **Abomination**, **Lean** and **Manifest**.
- **Upgrade**, **Combination Perk**, **Dormant Perk**: the prototype's Perks that needed a base or two parents; a **Ring** opens Perks now, and there are no pairings.
- **Rarity**: the prototype's Common to Legendary; a Perk's colour is its **Ring**.
- **Siege Cow**: the Perk that flung dead cows; it is **The Siege of Caffa** now.
- **Midwife**, **Miller**: two Elites of the older builds; the **Starving Bear** and the **Manticore** took their places.
