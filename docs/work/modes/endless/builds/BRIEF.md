# Endless: build-defining upgrades (2026-12-02)

## What the user asked

> Make the Endless game feel impactful in the upgrades you choose, like
> Vampire Survivors and Risk of Rain, where it's very "build based" per run.
> Use those two games as research and leading examples, implement as an
> expert game designer.

## Today

- **Upgrades:** Endless offers Perks at checkpoints through a card picker.
  - Definitions: `scripts/modes/endless/picker.gd` and `perk_def.gd`.
  - Data: 49 Perks in `data/endless/perks/*.tres`.
  - Flow: `check_flow.gd`, `round.gd` and `meta.gd`.
- **What a Perk is:** a `PerkDef` with an id, title, text, `rare`,
  `max_stacks`, an `effects` dictionary of stat changes, an optional
  `prerequisite` and a `custom_hook`.
- **The problem:** most Perks are small stat bumps. Picking one rarely
  changes how a run plays, so runs feel alike and choices feel minor.

Read before designing:
- `GLOSSARY.md` and use its words exactly: Lead Rat, Colony, Pups, Candle,
  Outcry, Vigilance, Exterminator, Surge, Raid, Hide, Bite, Pestilence,
  Bones, ...;
- `docs/adr/` (especially 0001, horde swarm with Candle rounds);
- `docs/game_concept.md` and `docs/horde_build_plan.md`;
- `docs/work/modes/endless/phase1b_report.md` and its images;
- the Endless code above;
- `scripts/game/colony.gd` and the Colony's stat plumbing (`Run.stat(...)`),
  so you know which knobs exist and which the C++ sim (`native/`) reads.

## What the two references teach (start here; research further if you can)

### Vampire Survivors

- **Choices:** level-ups offer 3-4 choices from *weapons* (active attacks)
  and *passives* (stat items).
- **Limited slots** (6 weapons, 6 passives) force a build identity: what you
  don't take matters as much as what you do.
- **Evolutions:** a weapon at max level plus a specific passive evolves into
  a much stronger, visibly different weapon. Players plan toward these, and
  that pairing is the backbone of "build" thinking.
- **Visible escalation:** every pick changes what is on screen (more
  projectiles, bigger areas, new attack patterns). Power is *seen*, not only
  read on a number.
- **Control over luck:** reroll, skip and banish (limited charges) let the
  player steer toward a build.
- **Big moments:** treasure chests occasionally give several upgrades at
  once, a spike of power.

### Risk of Rain (1 and 2)

- **Items stack**, each with a distinct mechanic, and stacking scales them
  (linear, hyperbolic or chance-based).
- **On-hit and on-kill procs chain into each other** (proc coefficients):
  combinations multiply and runs snowball in a recognisable way.
- **Rarity tiers** (common, uncommon, legendary, boss, and lunar/cursed
  items with a real downside). Legendaries are run-defining.
- **Shaping the build:** printers and scrappers let players trade items to
  shape their build.
- **Difficulty scales with time**, so building fast matters. The build is
  the answer to the escalating threat.

## Goal

Redesign Endless upgrades so each run becomes a *build*:

1. **Every pick visibly changes how the swarm plays.** Prefer new mechanics
   and behaviours over flat percentages. For example:
   - the Colony leaves a plague trail;
   - Bites chain to a nearby human;
   - corpses burst into fleas;
   - Pups hatch from gorged corpses;
   - Surge leaves a miasma cloud;
   - Raid makes a house burst;
   - Hide spawns a litter.
   Flat stats may stay as the minor filler.
2. **Archetypes.** Several distinct build archetypes, each fed by a few
   Perks that combine, e.g. *Brood* (Pups, numbers), *Contagion*
   (spread/infection), *Carrion* (corpses, gorging), *Frenzy* (Bite speed,
   Surge), *Shadow* (Hide/stealth, low Outcry). Mixing two archetypes should
   give a recognisable hybrid.
3. **Evolutions or synergies.** VS-style evolutions (a Perk at max stacks +
   a partner Perk → a stronger, transformed Perk) and RoR-style triggered
   effects that combine (on-Bite, on-kill, on-gorge, on-Pup-born,
   on-house-fall triggers).
4. **Rarity with teeth.** Commons, rares that change the run, and a few
   cursed ("lunar") Perks with a real downside (e.g. more Outcry, a shorter
   Candle, a weaker Lead Rat) for a big upside.
5. **Steering.** Some control over the offer, e.g. a reroll and a banish or
   skip with limited charges, and offers weighted toward Perks that pair
   with what you already hold, so a build can be pursued and not just hoped
   for.
6. **Readable in the picker.** Each card says what it does in plain words,
   shows its archetype and rarity, shows a stack count, and shows when it
   completes a pair or evolution (e.g. "Evolves with X"). Keep the picker's
   existing style; this is not a UI overhaul.
7. **Escalation.** Endless's threat scales over time; tune so a good build
   visibly outpaces it and a scattered one struggles, without making early
   minutes trivial.

Use the existing 49 Perks where they fit, rework or cut weak ones, and add
new ones. Aim for a pool of roughly 40-60 Perks, about 6-8 evolutions or
signature combos, and 3-5 cursed Perks. Record the design: archetypes, the
Perk list with numbers, the evolutions, and the offer rules. Write it as an
ADR if the trade-off is lasting (see the domain-modelling and ADR formats in
`docs/adr/`), and add any new term to `GLOSSARY.md` (terms only, no
implementation).

## Constraints

- **Mode scope:** Endless only. Prospect and the classic Round must not
  change (shared code must keep their behaviour).
- **Performance:** new behaviours must respect the performance budgets
  (`docs/dev/vfx_contract.md` and the Endless perf numbers in
  `phase1b_report.md`); the swarm is hundreds of rats. Put hot per-rat logic
  in the C++ Colony only if needed (rebuild as the repo documents);
  otherwise keep it in GDScript events.
- **Visible effects:** keep them small and in the ink look (opaque, pooled,
  `scripts/vfx/` recipes). Another agent is improving the effects in the main
  checkout at the same time, so add new recipes rather than rewriting
  existing ones.
- **Verification:**
  - Follow `docs/guidance/godot-tooling.md` and
    `docs/guidance/gameplay-verification.md`.
  - Use the 4.6.3 executable only and never godot-mcp `run_project` or
    imports.
  - Pass `--audio-driver Dummy` and an isolated `APPDATA`/`LOCALAPPDATA`
    under `builds/test-runs/`.
  - Use **headless runs only, through the test runner** (it takes the shared
    slots, so it waits for other sessions). Don't open game windows: another
    session uses the machine for rendered runs, and the coordinator will
    take the rendered frames.
  - Never touch other Godot processes.
  - The `.godot` cache was copied from the main checkout. If an import is
    needed after you add assets, say so in the report rather than running it.
- **Workspace:** you are in a git worktree (`../plaag-builds`, branch
  `horde-builds`). Work only here. Don't commit.

## Verify

- **Balance probe:** use the existing headless probe
  (`scripts/modes/endless/probe.gd`, the `--bot` Lead Rat; see
  `phase1b_report.md` for command lines) to compare runs of different
  builds:
  - at least three archetype-focused builds and one scattered build;
  - over several minutes and seeds;
  - report survival time, Colony size and kills per minute.
- **Checks:** the smallest useful checks for evolutions, offer weighting and
  cursed downsides, per the verification policy.
- **Report:** write `REPORT.md` in this folder:
  - the design;
  - what changed in code and data;
  - probe numbers per build;
  - the checks run;
  - what the coordinator should look at in a rendered run (exact command
    lines that show each archetype's signature effect);
  - anything still weak.
