# Plan: two game-feel prototypes, Prospect and Endless

Status: draft for user confirmation (2026-11-30). It is built after the water and wind/cloth look
passes. Terms follow `GLOSSARY.md`.

## Why

We want to find which direction makes Plaag most fun. Two prototype modes sit next to the current
game in one build, so they can be played back to back:

- **Candle** (baseline): the current game, untouched. It has 75 s Rounds, two Districts, the
  35-node Upgrade Tree, Outcry and Exterminators.
- **Prospect**: Astro Prospector × Be My Horde. Very short Rounds feed a large Upgrade Tree in
  which every node is felt, and the Rounds climb through a chain of Zones.
- **Endless**: Vampire Survivors × Be My Horde. You wander a town that never ends, get random
  Perks from Blight level-ups and Landmarks, and the run lasts until the Lead Rat dies.

Each mode is a **playable slice** of 15–20 minutes of real play, built on the current art, swarm,
townsfolk and Exterminators. Judging is by feel; no extra instrumentation is planned.

## Shared foundation (Phase 0)

1. **Mode select.** The title screen offers New Plague (Candle), Prospect and Endless. `Run`
   gains a `mode`, and each mode has its own save slot, so the modes never touch each other's
   progress.
2. **Chunk town generator** (`scripts/town/`):
   - It builds streets from kit-house chunks of 24–32 m. The chunk kinds are alley, market,
     churchyard, riverside, merchant row and square, plus Landmark chunks: well, chapel and
     granary.
   - Chunks join edge to edge with matching street openings. Each one carries its own
     nav-field, decor and Scraps.
   - **Endless** streams chunks around the Lead Rat and frees those behind it.
   - **Prospect** builds one fixed bounded patch per Zone from a Zone seed and a theme.
   - It reuses `district.gd`'s kit placement (`_place_kit_house`, `_kit_prop` and the
     densify dressing), refactored into a reusable builder. The Candle District build must
     stay pixel-identical.
3. **Mode-aware Round flow.** `RoundDirector` and `Spawner` take a mode config instead of
   hard-coded rules: the timer kind, the end reasons, the spawn schedule, and the Outcry and
   Exterminator rules. Candle's config reproduces today's behaviour exactly.
4. **Swarm at scale.** At 3,500 rats the sim runs at about 6 fps today. Endless needs big
   hordes, so cap the sim cost: budgeted per-frame updates, a cheaper far-rat LOD, and a Colony
   display cap with "+N" stacking if needed. Target 1,500 rats at ≥ 100 fps and 3,000 at ≥ 60.

## Prospect

- **Round:** the Candle is fixed at **45 s** at the start, and only the tree lengthens it, by up
  to about +60 s. The Round ends when the Candle burns out, the Lead Rat dies, or the Zone's
  Exterminator is beaten. Controls are the same as Candle: move, Surge, Hide and Raid.
- **Wisps:** every 4–6 s a Wisp drifts in somewhere nearby. Running the Lead Rat through it adds
  a stacking bonus for the rest of the Round: +Bite rate and +loot, and every 5th Wisp gives a
  short Frenzy. This gives a route to chase between fights. The tree improves Wisps: more of
  them, bigger stacks, Wisp magnetism.
- **Zones:** six Zones built by the chunk generator, each harder and better paying.
  1. The Alleys
  2. The Market Square (themed on the existing District)
  3. The Churchyard
  4. The Riverside
  5. The Merchant Row
  6. The Cathedral Close

  Each Zone has an Exterminator gate, using the existing Outcry rule. Beating it opens the next
  Zone. Bosses are the Rat-catcher, the Plague Doctor, and new variants recombined from the
  existing kit and boss scripts.
- **Upgrade Tree:** about 100–120 nodes in the existing tree UI, which the user likes. It is a
  separate tree resource from Candle's. Every node must change play. Branches:
  - **Teeth:** Bite, Surge and rat types (Biters, Runners, Bruisers).
  - **Brood:** Feed, Pups, start pack and Carry-over.
  - **Plague:** Miasma, Contagion and Fleas.
  - **Cunning:** Hide, Raid, Wisps and Scraps.
  - **Candle:** time.
  - **Nests:** automation. Scout rats that bring Scraps home, nests that keep breeding between
    Rounds as an idle trickle, and auto-Surge.

  Some nodes unlock by tasks, for example "Feed 100 times" or "beat the Churchyard". Every
  branch shows its goal node from the start, so the tree has visible targets. Costs are in
  Pestilence and Bones. The first Round must afford 3–4 cheap nodes, which fixes the slow-start
  problem the reference game is criticised for.
- **Pacing target:** about 20–25 Rounds of 45–100 s to clear Zone 6, so the slice is about
  20–30 minutes.

## Endless

- **Controls:** move and Surge. Everything else fires on its own.
- **World:** the chunk town streams forever. Landmark chunks appear about every 150–250 m of
  walking, and an edge-of-screen arrow points towards the nearest one.
- **Blight:** Pestilence (first infections) fills Blight. Each fill pauses the run and offers
  **3 random Perks**. The target cadence is one choice every 20–40 s early on. Rerolls start at 2.
- **Perks:** a flat pool of about 40–50 Perks that stack, with no slots, tags or evolutions.
  - Most are drawn from existing tree effects: Bite rate, Bite infection, Swift Paws, Miasma
    size and rate, Fleas, Contagion, Plague Litters, Carrion Tide, Tide of Teeth, Rat King,
    Hardy Pelt and Hide.
  - Some are new run-only ones: Pup burst on level-up, Wisp-like auras, corpse explosions and
    Lead Rat regeneration.
  - Some are capped. Rare Perks are a stronger tier that only Landmarks and boss drops offer.
- **Landmarks:** reaching one offers 3 rare Perks and gives back a reroll. The Landmark then falls
  to the plague and is inked over.
- **Escalation:**
  - Vigilance climbs every minute, and the townsfolk mix shifts over time: plain, then brooms,
    then cats, then guards, then torches, then clubs.
  - Every 4 minutes an Exterminator hunts the Lead Rat as a mini-boss and drops a rare
    Perk choice.
  - Crowd density rises.
  - The run ends only when the Lead Rat dies. The score is the time survived, the distance
    walked and the peak Colony.
- **Meta:** Bones earned in Endless buy about 10 permanent ranks on their own small screen:
  start Colony, Lead Rat health, rerolls, luck, Blight gain and Pickup reach. They also unlock
  extra Perks into the pool. No townsfolk join the horde; the Colony grows only through Feed,
  Pups and Perks.
- **Results:** the existing Vampire Survivors-style results panel, with time, distance, Perks
  taken, peak Colony and Bones.

## Build plan (Astra `gpt-6.2-astra`, `--effort high`, Opus reviews)

| Phase | Work | Agent |
|---|---|---|
| 0 | Mode select, mode-aware Run/RoundDirector/Spawner, chunk town generator, swarm scaling, Candle unchanged | 1 Astra job; Opus review + bot run in all modes |
| 1a | Prospect: 45 s Candle, Wisps, 6 Zones, 100–120-node tree + tasks + Nests | Astra job A (paths: `scripts/modes/prospect/`, `data/prospect/`, `scenes/modes/prospect/`) |
| 1b | Endless: streaming town, Blight + Perk picker, ~45 Perks, Landmarks, escalation, meta screen, results | Astra job B (paths: `scripts/modes/endless/`, `data/endless/`, `scenes/modes/endless/`), in parallel with 1a |
| 2 | Opus playtests each mode with the bot and by hand-scripted runs; notes rounds until each slice is fun-shaped and stable | Astra notes rounds |
| 3 | The user plays all three and picks a lean | — |

**Rules for every job:**
- Candle mode must stay identical: the bot smoke run, the pixel-identical District frames and the
  same save.
- Phase 1 jobs touch shared files only through the hooks Phase 0 adds.
- No git commits until the user says so.
- Perf target: 1,500 rats at ≥ 100 fps at 3440 × 1440.
- Every job ends with a report, a screen capture strip, and a bot run of at least 5 minutes in
  its mode.
