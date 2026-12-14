---
status: accepted
---

# An Endless build swears to two Abominations

Through beta 0.1.0.972 a build worked backwards through Evolution recipes to one Abomination. Codex's plan on the `codex/plaag-clarity` branch (its ADR 0015) then gave every Perk one home Abomination, left every pick free and let the first Abomination to four stacks win. On 2026-12-13 the user asked for something closer to Vampire Survivors than to Hades: free choices early, a commitment that limits which Abominations can be combined, and a way to break that limit at a price. Every Abomination is a god. It was settled in a grilling session.

## The decision

- **Ten Abominations, all of them in every Run:** the Rat Wheel, the Great Crow, the Great Bubo, the Maw King, the Living Tide, the Drowned God, the Black Mother, the Rat King, the Bone Wyrm and the Pale Rider. A Perk belongs to one of them, or it is a Colony Perk.
- **Four are parked:** the Ossuary Clock, the Plague Ship, the Hellmouth and the Bell Foundry are not offered. Their Perks that fit a kept Abomination move to it (Saint Anthony's Fire to the Bone Wyrm, the Hellmouth's to the Pale Rider, the Rat Wheel's royal Perks to the Rat King). The rest wait with them.
- **Rings.** The grey Ring is the Colony Perks: health, speed and basic growth. They are offered from the first hand and count towards no Abomination. Each Abomination then has a green, a blue and a purple Ring of two Perks each, and one legendary Perk. Holding either Perk of a Ring opens the next. A Perk's colour is its Ring, and luck never opens one.
- **Levels.** Taking a Perk again raises its level, up to about five. Levels open no Ring.
- **Hands** mix Colony Perks and Abominations' Perks from the first. Every Perk taken from an Abomination makes it a little likelier in later hands. The Abomination chosen in the Nest starts with that lean, and a Landmark shows its Abomination from afar.
- **Swearing.** The first two Abominations the player takes a blue Perk from become their Patrons. From then on a hand offers the Patrons' Perks, Colony Perks and at most one Temptation.
- **Manifesting.** An Abomination's legendary Perk manifests it for the rest of the Run. Both Patrons can manifest, so two can stand in the street together.
- **Temptation and Wrath.** Any other Abomination can still be climbed to its legendary Perk, so a third can manifest. Each such Perk shows, for each Patron, the chance that the Patron turns on the player. The chance rises with the Perk's Ring and with every Temptation already held, and the Nest's Luck lowers it. A Patron in Wrath comes for the Lead Rat as its own Abomination (a manifested one leaves the Colony to do it), and its Perks sleep while it lives. Killing it wakes them and drops its Trophy.
- **Renouncing.** At a Rat Altar the player can renounce a Patron. Its Perks burn and its place is free to swear another. Nothing else follows.
- **No pairings.** Two Patrons work side by side. There are no Combination Perks.

## The new Abominations

- **The Bone Wyrm** is a dragon of bare bones. Its first Perk brings it as a skull and a spine crawling beside the Colony and breathing short bursts of hellfire. Its green Perks strengthen the fire and cost nothing. Swearing to it replaces the Lead Rat's Movement ability with Sacrifice, which gives it every Adult near it. (The user called this feeding the dragon; Feed already names a rat eating a corpse.) Each rat fed adds to it for the rest of the Run: ribs, then legs, then wings. Its legendary Perk lets it fly, and it sweeps hellfire where Surge points.
- **The Pale Rider** is Death on a starved pale horse, as in Dürer's Four Horsemen. On Surge he rides through the Bands' lines and cuts them down. The Hellmouth's jaw follows him, swallows whoever he cut down and brings them back up as Pups.
- **The Rat King** becomes an Abomination. Births past 320 followers feed Giants only while the player holds one of its Perks, and its legendary Perk knots them into the Rat King. Without its Perks those births feed nothing.

## Considered options

- Hades' limit, one god on each of the Colony's verbs, was rejected: every verb would have to be balanced against every Abomination.
- Free picks with one winner (Codex's ADR 0015), and no limit at all, were rejected. By the end of a Run every build would hold everything and Runs would stop differing. Two Patrons keep a build nameable, keep a crowded page down to two Abominations' effects and limit what must be balanced to pairs.
- Waking only four or five Abominations in each Run was rejected for all ten in every Run, with hands leaning towards what the player has taken.
- Combination Perks for every pair, and a rule that lets each Patron's attacks carry the other's effect, were rejected for no pairings: less to build and balance.
- A visible anger gauge was rejected for a chance shown on each Temptation.
- The Piper (the Pied Piper, the dancing plague of 1518 and Lovecraft's flutes) and Wormwood were considered for the Ossuary Clock's place. The Pale Rider was chosen.
- Paying the Bone Wyrm through its Perks' price in Adults, or by Surging rats into it, was rejected for Sacrifice, which takes the Movement ability's place: a Wyrm build gives up its escape.
- Cutting the Bone Wyrm as bones fleshed with living rats, which would have kept ADR 0004's rule, was rejected for a bare skeleton.
- Rings of three Perks were rejected for Rings of two, which comes close to the number of Perks that exist.

## Consequences

- This supersedes the Perk model of ADR 0015 on `codex/plaag-clarity`, the Perk half of the Lean in ADR 0005 (the Lean still varies streets and Bands), and the Evolutions, recipes and pair table of ADR 0004.
- The Bone Wyrm is the one exception to ADR 0004's Shrouds instead of skeletons. The rule held because a skeleton at game scale reads as a thin, jolly figure. The Wyrm's late form is large enough to read, but its early skull and spine are small, and they must be drawn to hold up at that size.
- The system is built on Codex's catalogue of home Abominations: seven kept, four parked. Each Abomination needs seven Perks (two in each of three Rings and a legendary). The Bone Wyrm, the Pale Rider and the Rat King need theirs made.

## The Egg and the guard (second beta, 2026-12-13)

At the second beta the Bone Wyrm's first level was a late-game Abomination at the start of a Run, and the Pale Rider could not be read (docs/work/gods/feedback_beta2.md, rows W1 to W9 and R1 to R2). The user settled the changes below in a grilling session. The rest of the decision above stands.

- **The Wyrm comes from an Egg.** Its first Perk is the Wyrm's Egg. It has no levels and hatches after 500 kills by the Colony's side, counted from when it is taken: whatever the rats, the Lead Rat or the Perks kill, not deaths the town causes itself or people who leave (W1). Saint Anthony's Fire no longer brings the Wyrm; it is only its burning dance (W4). This replaces "Its first Perk brings it as a skull and a spine".
- **The Egg opens nothing.** It is the one exception to "holding either Perk of a Ring opens the next": nothing else of the Bone Wyrm is offered until it hatches, by any way a Perk is got (W3). Hatching makes the Egg level 1 of the Wyrm and is not swearing. The blue Perks that swear the oath come only after it, and until one is taken the Lead Rat keeps its Movement ability.
- **Losing the Wyrm makes an Egg again.** A Banish, a trade or Wrath sends it back to an Egg at 0 of 500. The Adults it held stay held and are its size again when it hatches (W1). A Wyrm in Wrath loses its levels: beaten, it leaves the Egg, its manifested form waits for the next hatching, and it pays three Bones in place of a Trophy.
- **Sacrifice is rat by rat.** A tap gives the Wyrm the nearest Adult within 6 m of it, whenever the player likes. Holding gives them one after another, from two a second climbing to ten (W6). This replaces "gives it every Adult near it".
- **It grows from small.** It hatches really small and grows a step at ribs (40 held), legs (120) and wings (300) (W2, W8). Its legendary Perk aims its hellfire at once, and it flies only with wings and the legendary. This replaces "Its legendary Perk lets it fly". It moves like a snake: its spine follows the path its skull takes (W9).
- **The Pale Rider guards.** He circles the Lead Rat and strikes the enemy nearest it, within his guard's reach, whenever his scythe is full. A full scythe is one strike or one ride: a new Surge sends him out through the pointed line and back, and spends it. Surge with an empty scythe does nothing for him (R1, R2). This replaces his ride on every Surge. His legendary fills the scythe twice as fast, rides at double speed and has the Hellmouth swallow his whole line.
