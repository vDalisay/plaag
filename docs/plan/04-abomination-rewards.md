# Build toward an Abomination

Design interview, 12 December 2026. **Accepted 13 December 2026.** Beta 0.1.0.972 used Archetypes and Evolutions. This design revises the build direction in [plan 03](03-clarity-and-discovery.md) and the Perk portion of [the hidden Lean](../adr/0005-endless-runs-lean.md). Keep [Adult payments](../adr/0014-perks-can-cost-adults.md), the five Areas, and the independent Rat King milestone.

[Explore any two Sources](04-abomination-pairings.html) · [Read the full roster](04-abomination-roster.md)

## What the player should feel

“I went looking for the Rat Wheel. A Crow site was closer, I took a dive, and now I’m circling crowds to line up the dive. I can finish Wheel here or keep hunting Crow.” The player chooses which opportunities to pursue. The street still gets to surprise them. The commitment is in what they take, and the permanent consequence is which form wins first.

## What to borrow from the original Hades

| How a reward works in Hades | What it buys the player | Translation to Black Death |
|---|---|---|
| A door shows the reward symbol before the fight. A god's boon usually gives three choices. Other doors can improve health or strengthen a boon. [Chamber rewards and doors](https://teemo.dev/game-design/hades/systems/chamber-reward-routing-and-door/) | Decide where to go before knowing exactly what to take. | Show a Source mark on a nearby site. Keep movement continuous and let the player judge the detour against the next bell. A mark signals better odds. |
| A run normally settles around four regular Olympians. Hermes is outside that pool and a keepsake can pull in a fifth. [Olympian pool and keepsakes](https://gamerofpassion.com/hades-best-keepsakes/) | Learn a smaller offer pool and plausibly complete a plan. | Favour three unlocked Sources. Leave every other unlocked Source eligible throughout the Run. |
| An Olympian keepsake points the next eligible boon at that god and can improve rarity. [Keepsake effects](https://gemelog.jp/en/games/hades/keepsakes/) | Start with intent while the exact power remains a surprise. | The Nest attracts one favourite. The player still hunts for the particular Perk. |
| Attack, Special, Cast, Dash and Call anchor a build. Support boons change their interactions. Boon rarity and Pom levels affect different parts of progression. [Boon guide](https://gemelog.jp/en/games/hades/boons/) | A new pick can change a familiar action or strengthen it. | Keep Surge, positioning, eating and Colony growth as the actions. Show stack count, rarity and transformation progress separately. Every eligible stack advances the race by one. |
| Specific parent boons unlock a chance at a Duo. For example, eligible Ares and Athena attacks can enable Merciful End. A deflect can then trigger Doom, making the player actively follow a hit. [Merciful End prerequisites](https://gemelog.jp/en/games/hades/boons/) | Two effects create a new reason to move or time an action. | Give each pair a distinctive Perk. The underlying powers must still interact if the combination never drops. |
| The Mirror lets players choose between changing an upcoming door reward and rerolling a set of offers. [Mirror choices](https://teemo.dev/game-design/hades/systems/rooms-rewards-and-heat-reference/) | Decide how much control to spend on routing versus the exact choice. | Use visible destinations for routing, ordinary hand tools for selection and the one paid blind Chest reroll for a risky exception. |

These are design analogies. Hades uses rooms, a bounded arsenal and its own drop rules. Here the player can keep collecting powers on an open map and may carry them across five Areas. A strict two-Source limit would turn interesting discoveries into dead rewards.

## What changes in this game

The starting catalogue had 109 Perk resources across Frenzy, Brood, Contagion, Carrion, Glutton and General. In the previous build, [the dealer](../../scripts/modes/endless/round.gd) looked for started recipes. Tail Flail at three stacks plus Drawn Sinew wakes Millwheel. Powder Pups at three stacks plus Short Fuse wakes Split Litter. [The pair table](../../scripts/modes/endless/abominations.gd) can then turn those Evolutions into the Rat Wheel. A player has to work backwards through two recipes to understand that goal.

The agreed direction replaces the old families. Each ordinary Perk belongs to one named Abomination or to the shared Colony pool. Health, movement, basic Colony growth and utility remain broadly available. No trial picks, no two-Source lock. Deliberate picks commit immediately. Keep taking Perks from any unlocked Source even after transforming.

**Four currently held stacks across at least two distinct Perks from one Source** awaken it immediately, including before 2½ minutes. Every rarity counts equally. Three Tail Flails and one Drawn Sinew would qualify if both belong to Wheel. Two Wheel, one Crow and one Bubo would leave the player untransformed. Show a decisive choice as **Become the Rat Wheel** before accepting it. Every other Source can keep contributing abilities. Removing a stack at an Altar reduces unfinished progress. A completed transformation is permanent.

Retire Evolutions and their partner recipes. Move their distinctive effects to higher-tier Perks. Carry the entire build, the winner and the three favourites when walking on. The Rat King still comes from feeding Giants. The Maw King remains a separate Abomination that can win the transformation race.

### Carrion Call

One, two and four birds take turns diving. Each has a two-second clock. Surge aims the flock at one point. Eye-Pecker, Black Wings and Carrion Feast require Carrion Call. Its fourth pick is a deliberate Rare upgrade in a Blight hand, never an automatic drop or blind roll. Four Dive-bombers hit a primary target once and deal half damage to other enemies within 2.6 metres. Sky Swarm sends eight full-strength birds. Great Crow adds an ending blast or a delayed return pass respectively.

## What an offer promises

- **Nest and start.** Draw three distinct unlocked favourites per Run. If the player has Starting Lean and chooses a Source, put it among the three and apply its rank bonus of +25%, +50% or +75%. Keep the ranks. Retire a saved Archetype selection that has no unambiguous successor and let the player choose again. A new Area keeps these three favourites.
- **Free Blight hands.** Mix favoured, shared and other unlocked Perks. Every third hand helps a Source the player has deliberately pursued, including one outside the three. Preserve room for a surprise. If that Source is exhausted, use a legal alternative. Keep the existing spacing between decisions and the extra choices from Grasp.
- **Marked sites.** Apply ×1.25 to the pictured Source's usual weight on the first two draws only. Draw all remaining slots normally. A miss is legal. Explain the mark as “More likely here” and show the actual candidates before payment. Avoid promising a matching reward. Preserve the free hand and the optional fully previewed premium offer at Landmarks and signature quests.
- **Chest.** The free reveal and the single paid replacement stay random and do not steer future hands. Warn about all forms within reach of the possible prize before charging. A blind replacement can win the race or include a non-Cursed feeding change. Respect stack limits. Process a pair in display order, so the first qualifying form wins. Preview that winner on a visible prize, including when a double stack alone qualifies.
- **Rat Altar.** Simulate the removal, dependencies, new offer, Adult payment, then final active stacks before asking for commitment. Show sleeping abilities, missing bases, changes in progress and any resulting winner. Decide the winner on committed grants only. An Altar preview or cancelled interaction grants nothing. Apply payments and normal death effects exactly once.
- **Combination Perks.** One active ordinary Perk from each parent makes that pair eligible. The pair is a Rare reward, can appear in hands, sites or Chests and never adds transformation progress. At most one combination can be offered in a hand. Limit ownership to one copy per pair. All other pairs remain available. When three or more pairs qualify, give pairs involving the most recent deliberate Source pick a modest bonus. A Chest result never changes that preference.
- **Higher-tier upgrades.** An old Evolution becomes a Rare or Legendary upgrade that requires its base ability, with no former partner requirement. An active upgrade counts as a distinct Perk from its base Source. An upgrade of a shared Perk stays shared. Losing the base suspends its effect and progress. Losing either parent also suspends a combination. Keep the cards and restore their effects automatically when the missing Perk or parent returns. Suspended cards cannot sustain their own dependencies.
- **After Awakening.** Supply the signature attack even if the player qualified on supports. Owning the actual signature Perk strengthens it. The free built-in attack cannot unlock other rewards or substitute for a traded Perk. No second transformation, including when restoring progress or walking on. Retain the winning form's existing growth after Awakening.

### The two kinds of randomness

A 25% weight bonus is small. If the marked Source normally has one tenth of the eligible draw weight, its first-draw chance rises from 10% to about 12.2% (1.25 ÷ 10.25). The next draw depends on which card left the pool. Measure how often a player sees no match after making a detour. If repeated misses make the mark feel dishonest, the first lever is how often sites appear on plausible routes.

The three favourites and every-third-hand assistance steer a longer plan. The decision to risk a Chest reroll is more immediate. For example, with three Wheel stacks and three Crow stacks, a visible prize of Drawn Sinew followed by Carrion Call can say “Rat Wheel wakes first • Great Crow stays as support”. Before a blind reroll, show both possible winners without revealing the replacement.

### Three situations to try

| Before the choice | Decision | What should happen |
|---|---|---|
| Two Tail Flails, Millwheel and one Carrion Call | Trade the last Carrion Call after earning Carrion Spokes | The preview names Carrion Spokes as dormant. Wheel keeps three stacks. Any new active Crow Perk restores the combination. |
| One Tail Flail, Millwheel and one Drawn Sinew | Trade away Tail Flail, then find it again | Millwheel sleeps and Wheel falls from three active stacks to one. Reacquiring Tail Flail restores three. A further Wheel stack wakes the form. |
| One each of Drawn Sinew, Gnaw and Overbite | Take Long Teeth with no Tail Flail | Four distinct Wheel Perks qualify. The form supplies a working wheel immediately. Taking Tail Flail later adds its signature benefit, with no second transformation. |

## Implementation order and boundaries

1. **Catalogue.** Assign the 109 existing resources, convert the 22 former Evolution effects and add the 55 pair entries in the [full review roster](04-abomination-roster.md). Keep stable identifiers, enforce a single home per ordinary Perk and give each combination one unordered pair key. Use the existing Arsenal locks and keep Great Crow in the starting seven. Its former Nest node has been removed separately, with Revival attached to Plague Ship and no refund.
2. **Progress and consequences.** Replace the recipe path in [the Round](../../scripts/modes/endless/round.gd) and [the pair table](../../scripts/modes/endless/abominations.gd) with one calculation for preview, grant, removal, restoration and display. Count active owned stacks by Source and distinct identifier. Store the first winner before resolving downstream effects. Rebuilding an effect must never replay a one-time grant of health, followers, currency or a meal. Preserve the actual winner on Walk on even if its qualifying stacks were later traded away.
3. **Dealer.** Separate Source weighting from [world generation](../../scripts/modes/endless/lean.gd), which also adjusts street types and enemy bands. Keep that world variety independent. Filter prerequisites, bans, unlocks and caps first. Use a single bounded chance at a combination slot, then choose among eligible pairs. Adding more pairs should never crowd ordinary Perks out of every hand. Reuse existing rarity, safe-choice and exhaustion rules, including a non-Cursed alternative at the Gallows.
4. **Readability.** In [the picker](../../scripts/modes/endless/picker.gd), use the existing insignia, a source name, active count and a single line about the next consequence. At four stacks of one Perk show “Needs a second Perk”. At a winning pick show “Become the Great Crow”. For a suspended upgrade show “Sleeping · Needs Tail Flail”. Keep rarity colour separate from the source mark. Replace old recipe language in the Nest, help, results, previews, reward drops and controller focus text.
5. **Combat.** Reuse the current transformation controllers. Prove Wheel, Crow and Bubo internally first, including each of their pairings, then complete the other eight and the remaining 52 pairs. Register only active effects. Keep combination effects from triggering each other recursively. Use existing impact budgets, hero visibility and hostile warning priority. No three-Source public or playable preview. Deliver the complete eleven-Source game together.
6. **In-game acceptance.** Start a fresh Town run, a developed Nest run and a later Shire start. Pursue a favourite and an outsider. Verify a finishing choice before the old time gate, a Chest tie in both orders, a dormant upgrade and pair returning together, and a transformation without its signature. Walk on after an Altar trade, check the winner and continue toward the separate Rat King. Verify a held or rerolled offer cannot change the winner without being taken.

### Tuning evidence to collect before release

Compare routes on the same seeds. Record hands and minutes until the first signature, first eligible pair, first offered combination and transformation. Count misses at marked sites, the fraction of favourite versus outsider winners and how often the last committed pick surprised the player. Ask a tester to name the next card that would transform them and the direction they would move for each combination. Log crowded late-game frame times alongside results for the same route without combinations. A 120 fps target leaves about 8.33 ms per frame. The animal and Nest checks do not establish that budget.

## Three examples from the full roster

[Review every Source and combination here](04-abomination-roster.md).

Use the following as a design sketch. Perk names in the first two columns are already in the game. The last column changes how players obtain those effects.

| Source | First choices | Former Evolution to convert |
|---|---|---|
| Rat Wheel | Tail Flail and Drawn Sinew reward skimming a pack at the right distance. | Millwheel adds a second flail turning against the first. |
| Great Crow | Carrion Call and Eye-Pecker let the player choose an opening before diving through a line. | The Murder Dives upgrades the flock. |
| Great Bubo | Weeping Sores and Dirty Lancet reward drawing pursuers over ground the player has prepared. | Confluent Pox improves the sores. |

### How the three pairs could play

These effects and names are proposals. Give each ordinary power a behaviour that is useful alone. A flail can hit the nearest active sore, a dive can strike a marked target, and blinded enemies linger in a dangerous patch. Each special pairing should change the movement decision a second time.

| Pair and proposed Perk | New player action | Constraint for a busy street |
|---|---|---|
| Wheel × Crow · **Carrion Spokes** | Graze a group with the flail, then Surge across the street. A crow dives through the last target clipped and continues down that line. | One marked target. Replace its mark on a new pass. |
| Wheel × Bubo · **Lancing Wheel** | Circle a sore to hook it. Surge toward a pack to roll the sore into the front rank, then double back through the cleared path. | One carried sore. Reuse its outline and suppress repeated splashes. |
| Crow × Bubo · **Pestilent Flight** | Guide a dive across an infected crowd. A single ripe sore lands at the far end of the dive. Turn the next wave back over it. | One transplant per dive. A transplanted sore cannot launch another dive. |

The same two powers should still feel different depending on which form won. Wheel wants to keep a rim of enemies in range and call the bird across it. Crow wants a brief close pass to set up a much longer flight. Make the differences legible through movement, steering and impact. Keep the Lead Rat, boss warnings and escape lanes visible.
