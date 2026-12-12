# Reading the fight and hunting for Perks

Owner decisions, 2026-12-12, rounds 1–5. This replaces plan 02's Surge-opened store experiment with a guarded Chest and updates the controller rule in ADR 0012 and the First Night plan. These are the accepted decisions for the first implementation. Tune the odds and prices against play. The [playtest handoff](../work/modes/endless/clarity/README.md) records the first results.

## What the player must see

Gameplay clarity comes first. Where friendly effects overlap the Lead Rat, hostile warnings or escape lanes, retain each effect's boundary and first impact. Automatically fade repeated flashes, smoke and debris there until the danger passes. Keep big effects at full strength elsewhere. Judge this in motion with a large Colony and several abilities firing together. The player must be able to locate the Lead Rat, read the next hostile warning and see a way out while continuing to play. The same test applies to a redesigned boss and to a busy quest site.

## How players steer a build

Keep the [hidden Lean](../adr/0005-endless-runs-lean.md) of each Run. A player can hunt an unfavoured Archetype by reading sites and spending Adults. Keep enough room in the hand for an unexpected supporting Perk to change the next choice. A player who set out for Contagion might deliberately visit a Landmark to finish Black Fog, then find a reason to pursue a feeding Perk at a Chest.

Use Common, Uncommon, Rare and Legendary. Cursed is an independent drawback at any rarity. Show the drawback before commitment and always give a way to avoid it. Legendary Perks can appear at sites, in Chests, as boss drops and very rarely in a free Blight hand.

| Source | What the player controls | What the Run can change |
|---|---|---|
| Blight | Choose from the free hand. Every few hands, favour an ingredient of a started recipe. | The Lean, other choices in the hand and a small chance at Legendary keep routes open. |
| Landmark or signature quest | Choose from the earned free hand or take one fully previewed paid alternative. Taking one closes the other. | The alternative advances a matching recipe or adds a useful extra stack. |
| Rat Altar | Choose one eligible held stack. Preview the family choices and exact Adult costs. Go back to compare another trade. Trade once or leave for free. | The family is visible on approach. Its available Perks depend on the Run and the current build. |
| Gallows | During the 30-second trial, earn Common at 1 kill, Uncommon at 8, Rare at 18 and Legendary at 30. | The earned tier determines the reward pool. Keep visible Cursed choices alongside a safe choice. Fall back through lower tiers, then to three Bones. |
| Chest | Fight a guardian, inspect a free prize and decide whether to risk it on one blind reroll. | The prize is usually one Perk. An occasional unusual pair or double stack is a single prize. |

### Adult prices

Apply [the payment rules](../adr/0014-perks-can-cost-adults.md) to optional site purchases. For the first playable tuning pass, charge the base plus the number of whole Year bells in this Area times the tier's increase. Walk on starts the new Area at the base again. Colony size determines affordability. It never sets the price.

| Rarity | Base at AD 476 | Increase per bell | After 5 bells | After 10 bells, AD 1347 |
|---|---:|---:|---:|---:|
| Common | 2 | 1 | 7 | 12 |
| Uncommon | 4 | 2 | 14 | 24 |
| Rare | 8 | 3 | 23 | 38 |
| Legendary | 16 | 5 | 41 | 66 |

At the tenth bell, a player with 40 Adult followers can pay 38 for a Rare offer and see that two will remain. With 38 the same offer leaves zero. With 37 it is unaffordable. The Lead Rat and Pups stay alive in all three cases. Take the closest Adults to the site immediately. Every sacrificed Bloater bursts where it stood, with the bursts spread over a short sequence. Surge can position them before payment.

For this pass, Rib Cage keeps its weapon bonus. Spending a hand reroll while holding it costs the current Common price in Adults in place of maximum health. A Chest has its own single fee.

### Hunting a Chest

During a roughly 15-minute Area, usually give the player one opportunity to spot a Chest. Some Areas have none, others two, and exceptional rolls may reach three or four. Four is the hard maximum per Area. Keep a distant Chest hidden. Give a nearby clue, then mark the Chest for return once spotted. A player can still miss it or choose to walk past.

Give each Chest a local guardian with one readable trick. Keep the fight in the open so the player can retreat and return. Defeat the guardian to reveal the prize. The reroll costs the displayed prize's tier price, replaces the whole prize once and binds the player to the result, even if it is weaker. Never force a Cursed Perk. The replacement can commit the Run to an eligible Abomination or to Cannibal. Respect normal stack limits, replace excess rolls with another useful Perk and awaken an [Evolution](../adr/0004-endless-perk-evolutions.md) immediately when its recipe completes.

## What makes a detour worth taking

Give each Area one signature encounter with its own location, model, objective and Perk reward. Preserve the Area layout and normal enemy pressure after success. Keep familiar activities across Areas and allow occasional secrets that span Areas, as the King's signet does.

| Area | Signature quest | Skill tested with existing controls |
|---|---|---|
| Town | Raid a granary | Aim Surge into the granary doors while the Lead Rat keeps moving. |
| Harbour | Free a trapped boat | Reach and cut the moorings along the quay. |
| Plague Pits | Extinguish a pyre | Hold the ground against people trying to relight it. |
| Countryside | Outrun a harvest fire | Read a route through the fields and race ahead of the fire. |
| Abbey | Silence a bell tower | Spot and interrupt the ringers before they sound the bell. |

## The road to the Abbey

Build the whole Abbey in this pass. Walk on after the Cherub leads into the Abbey. Give the player long, eerie stretches of mostly empty halls punctuated by a few large Church encounters. Put small groups of fleeing Nuns and Prey in side rooms between encounters. A fresh Shire start and a Colony spent down to the Lead Rat both need a route back to fighting strength. The Archangel ends the road at the Abbey's 15-minute mark.

The [Area decisions](contrast-and-pressure.md) establish the inhabitants and the Church hunt. Monks push the Colony aside with smoke, Lay brothers hold the ground, Nuns flee to chapels and may ring for help, and the Abbey Guard answer the Hue and Cry and form the Cordon. Keep its lack of Exterminators when designing local guardians.

## First playtest

The owner approved these odds and retry rules on 12 December. The comparisons below are playtest goals.

1. **Check the Town first.** Reconcile the interrupted input and collision work. Play the Piper at normal and wide zoom. Use the same crowded encounter to check that friendly effects yield around danger and that the swarm can pass a wall without trapping a boss. Keep the First Night's fixed hands intact.
2. **Compare two routes on the same Run seed.** Take convenient hands on the first attempt. On the second, hunt a matching Landmark, choose an Altar trade and follow a Chest clue. Compare the next two hands, Adults spent, time away from the main fight and the first moment the player steers differently. Repeat on a seed that favours another family. The objective is a plausible way to pursue a family on either seed and a different reason to improvise each time.
3. **Try the following odds.** Draw the Area's total Chest opportunities once. Use 15%, 65%, 17%, 2% and 1% for zero through four. Roll a single Perk 80% of the time, a pair 10% and a double stack 10%. Charge once at the highest displayed tier. Give eligible non-opening Blight hands a 1% chance of one Legendary offer. Preserve a free choice from outside the started recipe where the pool permits. Keep the [Lean](../../scripts/modes/endless/lean.gd) responsive to deliberate site choices. A random Chest should leave the Lean alone.
4. **Try all five detours.** Give the player time to recognize the task before it starts. Allow another attempt within the same Area, with travel and the advancing Year as the cost of failure. Keep the same reward roll across attempts. Compare the travel, danger and reward with a familiar site. Check that the [ordinary reinforcement rules proposed in plan 01](01-spawning-and-builds.md) leave a way to dodge a guardian's trick, especially on quays and around hedges.
5. **Follow the road.** Check the remaining boss roster and Area locations along the way. Walk on from the Cherub and compare the Abbey with a fresh Shire start. Try three large Church encounters before the Archangel with time between to hunt in side rooms. Check that a player can distinguish the signature quest's ringers from the Year bell and the Archangel's warning.

## What to verify in play

- **A last-Adult purchase.** Start with exactly enough followers. Show the cost and zero remaining, preserve the Lead Rat and Pups, and check that the Lead Rat can swipe, Feed and rebuild. Repeat with one too few and confirm the free choice remains available. The [HUD count](../../scripts/game/colony.gd) includes the Lead Rat. Calculate spendable Adults from living followers.
- **A reversible preview.** Leave a Rat Altar, come back and commit a trade once. Check the original Perk and Adults are removed exactly once and the new Perk works. Walk on and check that the sacrificed stack stays gone. The current [sacrifice](../../scripts/modes/endless/forsaking.gd) changes stacks while [Walk on](../../scripts/modes/endless/round.gd) replays the acquisition order.
- **A return to a Chest.** Retreat during a fight, return to defeat the guardian, then leave the street and return to the revealed offer. Check for duplicate guardians, free rerolls or repeated grants. Recheck eligibility before taking payment. Exercise a full stack, an immediate Evolution and an exhausted pool. Never charge for an unavailable result.
- **The price clock.** The [director](../../scripts/game/round_director.gd) resets the displayed Year to AD 476 on entering each Area and keeps total Run time across Walk on. Verify a fresh Shire start and a carried Colony both pay base prices. At the tenth bell verify the quoted table values. Where a Perk immediately raises Adults, distinguish followers left after spending from new arrivals.
- **A large sacrifice.** Check an expensive purchase while the Colony contains many Bloaters. The existing [burst queue](../../scripts/modes/endless/breeds.gd) drops ordinary arrivals at 48 pending entries and processes up to three per tick. Compare the deaths, combat effects and visible flashes. Check whether a player can still follow the next hostile warning on returning to play.
- **An unexpected pair.** Check the entire prize against [eligibility and timing](../../scripts/modes/endless/round.gd), including both copies of a double stack. With Miasma and six stacks of [Plague-bearers](../../data/endless/perks/plague_bearers.tres), one more stack should awaken Black Fog. Replace an eighth stack with another useful Perk. Preserve the order of the grants through Walk on and the existing protection against an Abomination in the first 150 seconds of the Run.
- **A clean way out.** Check a player who has several Blight picks banked can take every earned pick without a Cursed Perk. At the Gallows compare 7 and 8 kills, 17 and 18, then 29 and 30. Check the outcome when every eligible Perk at the earned tier has a drawback.

## Boss scope

Use the [Fumigator redesign](../work/modes/endless/announce_reset/fumigator/README.md) as the quality reference. Carry the character's identifying feature from the animated introduction to the portrait, HUD head, stamp, 3D figure, motion, props and attack tells. Revise attacks and phases where timing, fairness or identity warrants it. Check whether a player can recognize the attack before it lands and tell when the boss is vulnerable.

| Area | Remaining pack redesigns | Church End boss |
|---|---|---|
| Town | Rat-catcher, Executioner, Piper | Reliquary |
| Harbour | Quarantine Master, Net-Caster | Bell of Saint Roch |
| Plague Pits | Gravedigger Captain, Bone-Burner | Inquisitor |
| Countryside | Field-Burner, Mother of Cats, Rat-Knotter | Cherub |
| Abbey | — | Archangel |

Start with the Piper. Use his v2 silhouette to set the quality bar at the scale of an early Town fight. Codex and an Astra reviewer evaluate the work together. The owner delegated the art review to them. Review the Plague Doctor, Gatewarden, Forsworn and Journeymen as well. The v2 pack supplies portraits and illustrated modelling references for the ten listed Exterminators and the already revised Fumigator. The Church fights need their own briefs.

The owner authorized Astra 6.3 to make and review the art for this pass. The project's standing art rule remains in place for other work. Each art handoff needs poses, size in metres, comparison at the gameplay camera, and the identifying motion or warning the player must see. Use the existing Fumigator and the HUD stamp at 40 × 36 as review references.

### Piper review brief

The v2 portrait and sheet use a sickle feather and a hollow pipe bell. At gameplay zoom the feather identifies the Piper, the bell points along the capture lane and the lowered curtsy signals the opening to attack. Keep the raised knee as the travelling pose. Plant the feet to aim so a player can distinguish that beat from the dance. The shoulder rat is a detail of the portrait.

The initial Astra review found a timing mismatch in the previous fight. The [note](../../scripts/modes/endless/bosses/piper.gd) could catch Adults just after 30% of 1.65 seconds (0.495 s). The [pose sequence](../../scripts/modes/endless/bosses/piper_meshes.gd) first switched to its aimed poses at 34% (0.561 s). The ground lane already gives warning. The Piper now plants, aims and holds the lane until 60% of the note (0.99 s) before capture can begin. Review with sound off at wide zoom against both open street and a dense Colony. Verify that the player can anticipate the lane, see stolen Adults and recognize when a Bite has freed them. The [crowded Piper check](../work/modes/endless/clarity/README.md#reading-a-crowded-fight) records the lane after this change. Recognition and timing still need player feedback.

## Reconcile the interrupted Claude work

The owner asked to reconcile, verify and finish both lists from the local Plaag session ending on 12 December at 00:05 CET. The main checkout contained partial edits when this worktree branched from 2d4aad08. Compare against the live checkout again before integrating. The following items are acceptance requirements, not a record of passes.

| # | Behaviour to verify |
|---|---|
| 1 | Centre “Dig this one out” in the right half of the Nest. |
| 2 | Make it an actionable button. |
| 3 | Remove the rats' flicker during loading. |
| 4 | Let the right stick alone direct the swarm. |
| 5 | Give the player finer, slower control of the target circle. |
| 6 | Make the Lead Rat's outline darker under cover. |
| 7 | Allow a full gorge on the Gatewarden and show the maximum. |
| 8 | After the Gatewarden falls, guide the player to the gate with blood fog. |
| 9 | Prevent the swarm from body-blocking bosses. Check other bosses as well as the Gatewarden. |
| 10 | Let the Gatewarden leap towards a player who stays outside melee reach for over five seconds. |
| 11 | Weaken tutorial townsfolk and tune a standard attacking foe to take about five swipes. |
| 12 | Correct the backwards walk of the Lead Rat in the Shire. |
| 13 | Keep controller swarm reach proportional to the visible field as the camera zooms out. |
| 14 | Give the Colony count above the Lead Rat a readable red outline. |
| 15 | Fix clipped Shire scroll corners and restore rolled ends. |
| 16 | Stop the swarm glitching around walls and other collisions. |
| 17 | Enlarge the Shire's Area cards and bring them in from the left. |
| 18 | Use the game's palette on the Shire desk props. |

The session ended before recorded changes for 13, 15, 16 and 18. The other fourteen have partial work or reported progress. Check the actual results in the game. Follow the [gameplay verification policy](../guidance/gameplay-verification.md) for isolated saves, real reward transactions, minimal written checks and rendered acceptance.
