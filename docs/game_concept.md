# Plaag: game concept

> **Superseded (2026-12-04).** Plaag is one game, Endless (docs/adr/0007). This document describes the removed Candle game (Districts, Rounds, the Candle, Years, the Outcry, the Upgrade Tree and the Scroll Map) and is kept as history; the last code with it is the git tag `pre-one-game-removal`.

**Working pitch:** a Black Plague incremental. You start as a single rat in a
medieval town and spread the plague until the whole city is crossed off the map.

Transcribed and organized from handwritten notes, then refined in grilling
sessions. Open questions are kept as questions, not decisions.

## Inspiration

- **Be My Horde**: the swarm feel. Killing enemies grows the horde around you, and the horde does the fighting for you.
- **Astro Prospector**: the progression loop. Short Rounds on a timer, the same level re-rolled each time, and an upgrade tree between Rounds that lets you see yourself getting further.
- **Unharvest**: theme first, and currencies spent on a tree.
- **Plague Inc.**: spread and upgrade a disease until everything is infected
- **Vampire Survivors / bullet heaven**: short rounds, automatic attacks, an ever-growing swarm
- **Nodebuster**: incremental upgrade loop between rounds
- **Wanderburg**: worth trying for reference
- **Attack on Titan**: the city layout, with poor districts on the outside and richer ones further in

## Core idea

- You walk around a medieval city as a single rat and spread the black plague.
- You start as a small pack and grow into a huge colony within each Round.

## Game direction (chosen, 2026-11-28)

**Be My Horde in the moment, Astro Prospector between Rounds.**

- **In a Round:** you steer the Lead Rat. Your swarm is your weapon. Every
  kill feeds it, and it visibly grows around you until you feel unstoppable.
  Holding Surge sends the whole swarm hunting.
- **Between Rounds:** you spend what you earned on the Upgrade Tree, then light
  the next Candle in a District whose layout you already know. With each
  upgrade you fill the Outcry further, until you reach the Exterminator and
  beat it.
- **Theme first, like Unharvest:** you start out genuinely weak in a harsh
  medieval world, and the power fantasy is the plague taking hold as you grow
  stronger.
- **The world reacts:** ordinary townsfolk fight a small swarm and flee a big
  one. Exterminators are the bosses.

This replaces the earlier blend of Vampire Survivors, Nodebuster and
Wanderburg. The reasons are in [ADR 0001](adr/0001-horde-swarm-with-candle-rounds.md).

## Design decisions (grilling session, 2026-11-28)

These replace the prototype decisions from 2026-11-22 wherever they differ.
Terms are defined in [GLOSSARY.md](../GLOSSARY.md).

**Round loop**
- A Round lasts one Candle. The Candle burns at a fixed rate, and only Upgrade
  Tree nodes make it longer. Nothing during a Round adds time: no time per
  kill and no time per fallen house.
- A Round ends when the Candle burns out, the Lead Rat dies, or the
  Exterminator is beaten.
- **Same District, new contents:** a District's layout (streets, houses) stays
  the same every Round. Who stands where, who lives in each house, the tougher
  or richer folk and the Scraps are re-rolled each Round.
- Every Round starts fresh. The Colony starts as a small pack (3 Adults by
  default), plus whatever the Upgrade Tree and Carry-over add.

**Controls**
- Move: WASD / left stick.
- **Surge:** hold left mouse button / right trigger. The Colony breaks
  formation and swarms the townsfolk around the Lead Rat. Release it and they
  fall back into a tight follow, like Be My Horde's defensive stance.
- **Door button** (E / A) near a house, once unlocked: **Hide** if you are not
  Surging, **Raid** if you are.

**The swarm (Be My Horde feel)**
- The Lead Rat does not Bite. At first only Adults attack.
- **Miasma**, the Lead Rat's own attack, is a cheap early Upgrade Tree unlock.
  It is a ring of Infection that pulses outward from the Lead Rat and hits
  everyone it reaches, Exterminators included (at their reduced Bite gain).
  The tree upgrades its radius, strength and pulse rate.
- **Feeding:**
  - At first only the Lead Rat Feeds, and only by standing still on a corpse.
    Each corpse makes one Pup.
  - An upgrade lets the Lead Rat Feed just by touching a corpse.
  - A later upgrade lets the rest of the Colony Feed too.
- Pups take 15 s to Mature and don't fight until then. Hungry Pups shortens
  this. Pups count toward Fear.
- Rats and the Lead Rat have health pools, raised through the Upgrade Tree.
  Pups have their own smaller pool, which the tree can also raise. Nothing
  heals during a Round, so losses stay losses.
- When you're not Surging, the Colony stays tight around the Lead Rat but
  still Bites anyone who comes within reach. Mobbing an Exterminator takes a
  Surge.
- The Lead Rat dying ends the Round.
- Carry-over stays: upgrades let a Round start with 20 → 50 → 70 → 100% of the
  previous Round's Colony size.
- Succession (another rat taking over when the Lead Rat dies) is a later upgrade.

**Plague**
- There is no HP. Every person, Exterminators included, has an Infection meter
  from 0 to 100%. At 100% the person dies.
- **Two stages:**
  1. **Bites kill fast.** For ordinary townsfolk, Infection only rises when
     they are Bitten (or hit by Miasma). It never climbs on its own, so a
     person the swarm surrounds drops within seconds.
  2. **Contagion is the slow plague.** It is an Upgrade Tree unlock: infected
     and dead townsfolk pass the plague to the people around them, and it
     kills over time.
- Ordinary townsfolk never recover. Only Exterminators (the Plague Doctor
  among them) can Cleanse.

**Townsfolk**
- Fear has three bands, based on how many rats are nearby:
  - Few rats: they Fight.
  - Middling: they're Uneasy and keep their distance.
  - Many: they Flee. A Surging swarm is faster than anyone fleeing, so the
    chase pays off, and people who flee carry Contagion further.
- Guards (richer Districts) attack rats at any Fear level.
- How townsfolk fight back:
  - Everyone: a telegraphed stomp.
  - Broom (slums): a sweep that knocks rats back and is especially deadly to Pups.
  - Cat (slums): chases single rats, but is scared off by a big Colony.
  - Torch (merchant Guards): leaves a short-lived fire patch.
  - Club (merchant Guards): a slow, heavy stomp over a large radius.

**Houses**
- Hide: the whole Colony enters a house, pursuers lose track, and the rats Bite
  the people inside. You're forced back out after a few seconds or once
  everyone inside is infected.
- Raid: on a cooldown, a few Adults go into a nearby house. They infect the
  people inside and then return.

**Outcry and the Exterminator**
- The **Outcry** is a bar on the HUD that fills as people die. When it is
  full, the District's Exterminator arrives. Each District sets how many deaths
  fill it, and the number rises with the Year.
- Beating the Exterminator ends the Round with a bounty and opens the next
  District on the Scroll Map.
- Progress you can see: how far you filled the Outcry, and whether you reached
  and beat the Exterminator. The results screen compares this with your best
  Round in that District. The HUD doesn't show the comparison.
- You beat an Exterminator the same way as anyone else: its Infection must
  reach 100%. What makes it tough: Bites add far less Infection to it, and it
  keeps Cleansing itself, so you need many rats on it at once.
- Slums: the **Rat-catcher**. A terrier hunts the Lead Rat while the
  Rat-catcher lays traps.
- Merchant quarter: the **Plague Doctor**. Cleanses everyone around them, so
  you have to infect them fast.

**Economy**
- Pestilence is paid once, when a person first becomes infected. Bones are paid on each death.
- **Scraps** (crumbs, bone scraps, a rare valuable item) lie in the streets.
  The Lead Rat picks them up for a fixed amount of Pestilence or Bones. They
  are the main income in the first Rounds and fade into small change as the
  tree multiplies what kills pay. A tree node widens the pickup radius.
- Upgrade Tree nodes (Nodebuster-style, drawn on parchment) cost Pestilence,
  Bones or both. Currency is the only gate: no level, task or boss
  requirements.
- **The Evolve mutation shop is cut.** Its best effects (e.g. Bursting Womb,
  Tide of Teeth) become Upgrade Tree keystones. The timer Mutations (Blood
  Clock and the like) are dropped, because only the tree extends the Candle.

**Scroll Map**
- Shown between Rounds. You pick any unlocked District here. Beaten Districts
  are inked over, and the houses killed in your best Round are crossed out.

**Escalation**
- **Year:** one Year for the whole city, starting in 1347. It advances by 1
  the first time each District's Exterminator is beaten. Beating it again
  later doesn't move the Year, so replaying a beaten District is safe farming.
  Dying never advances the Year.
  - Each time the Year advances, a full-screen cutscene shows the Year
    changing to the next.
  - Each Year, townsfolk get better equipment and are cleaner (more Hygiene).
  - The Year unlocks new townsfolk types. For example: stompers first, then brooms, then cats, and eventually Guards patrolling even the slums.
  - The map shows the Year in 3 visual stages: puddles and wells cleaned up, cobbles replacing mud, houses with shutters and lime-wash.
- **Vigilance:** the in-Round difficulty. It rises with time in the Round and
  starts higher in later Years. The higher it is, the more often the
  strongest unlocked types spawn. It is separate from the Outcry.
- **Spawning:** each District starts with a population. More townsfolk walk in through District gates and step out of houses during the Round.
- **No deadline:** the Years only make things harder. The cure is the story ending after the last District, not a way to lose.
- The result is an arms race: your Upgrade Tree against human progress.

**Upgrade Tree contents** (direction, not a final list)
- Swarm: starting pack size, rat health, rat speed, Bite range, Bite cooldown, Bite chunk.
- Lead Rat: Lead health, Miasma (unlock, then radius, strength and pulse rate).
- Growth: Feed on touch, Colony Feeding, Litters, Hungry Pups, Carry-over.
- Candle: Candle length.
- Scavenging: Scrap pickup radius.
- Plague: Fleas, Contagion.
- Houses: Hide and Raid unlocks and their upgrades.
- Keystones folded in from the old mutation shop.

**Unchanged**
- Gorge frenzy stays as visual juice when feeding (vignette, zoom, shake).

## Prototype decisions (grilling session, 2026-11-22), superseded

Kept for history. Where these differ from the 2026-11-28 decisions above, the
newer ones win. The main changes:
- The Infection meter no longer climbs on its own.
- The Lead Rat no longer Bites. It gets Miasma from the tree instead.
- The Exterminator is summoned by the Outcry, not by 50% District Infection.
- The Year advances on first wins, not on deaths.
- Rats have health pools instead of dying in one hit.
- The round timer became the Candle.
- Districts re-roll their contents.
- Surge and the door button replace click-to-Raid and walk-in-to-Hide.
- The mutation shop is cut.

## Camera

- Options considered: third person, or switch to an RTS view once the colony grows.
- **Chosen: top-down**, for the "wow" effect of a large swarm.

## Spreading the plague

Infection methods unlock in order:

1. **Biting** people directly, by the swarm.
2. **Miasma**: the Lead Rat's own pulsing attack.
3. **Flea transfer**: a chance to infect people who walk nearby.
4. **Contagion**: the slow plague that spreads from the infected and the dead.

## Threat and growth

- **Small colony:** people try to kill you. You hide in houses.
- **Large colony:** people flee from you, and a Surge runs them down.
- **Skill:** when to Surge, and sending rats into houses.

## World and progression

- **Start in the poor slums** (Attack on Titan style: the outer ring).
- **Richer districts are "harder"**, with more:
  - deterrents
  - hygiene
  - guards

## Presentation

- **Scroll map:** a scroll shows the map of the area you're working on.
  Dead houses are crossed out on it.
- **Year cutscene:** a full-screen moment each time the Year advances.
- **End cinematic:** hands roll up the scroll, while the bourgeoisie work on a cure.
- This fits the parchment-and-ink rendering this project already has
  (see the [README](../README.md)).

## Demo scope

- A **small town**.
- Ends with a dramatic move out of the town to a **bigger city**.

## Open questions

- Exact numbers: base Candle length (75 s today), starting pack size, rat, Pup
  and Lead Rat health, Miasma strength, Outcry death counts, Scrap values. To
  be tuned while building.
