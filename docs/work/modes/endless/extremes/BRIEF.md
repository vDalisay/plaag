# Endless extremes: broken builds (2026-12-02)

## What the user asked

> Do another pass on making the gameplay look and feel better of that mode
> [Endless]. Focus on extra fun abilities and "broken builds" with certain
> combinations that can lead to rather absurd outcomes. Search for extremes.

The previous pass (`../builds/{BRIEF,DESIGN,REPORT}.md`, ADR 0004) gave
Endless archetypes, two-ingredient Evolutions and Cursed Perks. It is sound
but polite: numbers rise, rings pulse, and no run ends in "what on earth is
happening on my screen". This pass goes for exactly that.

## Goal

1. **Abilities you can see from across the room.** Add Perks that put
   something *new* on screen: a projectile, a creature, a moving hazard, a
   transformation. Not another Infection-in-a-radius pulse with a new name.
2. **Broken builds.** Combinations that multiply instead of add, feed back
   into themselves and run away. The player should be able to assemble
   something that feels like cheating, and realise it as it happens.
   - *Triggers that chain*: today secondary Infection never emits a Bite. Open
     that up with a proc coefficient or depth decay (Risk of Rain 2) so chains
     run far, but provably end.
   - *Uncapped or rule-breaking scaling*: overcrits, "each stack doubles",
     "each Bone held", "each Landmark fallen", "each missing health".
   - *Second-tier transformations*: holding **two Evolutions** from different
     archetypes (or an Evolution and a Cursed Perk) awakens a one-per-run
     absurdity. Choose its glossary name (e.g. an *Abomination*).
3. **A moment when it happens.** Awakening an Evolution or an absurdity needs
   a beat in play: a short hitstop, a burst, the thing arriving. Not text.
4. **It must still be a game.** Early minutes stay tense. The absurd payoff
   typically comes around minutes 3-6 for a player who steers, and the threat
   answers (denser streets, harder hunts, more than one Exterminator, elites)
   so a broken build has something to break. A scattered run still struggles.

## Seeds (take, twist or beat these; you are the designer)

Research first: Vampire Survivors (evolutions, unions, arcanas), Risk of Rain
2 (proc chains, lunar items, rule-benders), Binding of Isaac (transformations
and item synergies that change the rule), Noita, Balatro (multiplied
multipliers), Brotato, Nova Drift, Halls of Torment, 20 Minutes Till Dawn, Be
My Horde. Extract *why* a broken build is delightful, then invent for rats.

- **Rat King**: tails knot; the Colony rolls as one great ball that grows
  with every Adult and crushes houses and people under it.
- **Caffa**: Corpses are flung by the swarm as plague shot, bursting on
  landing; the bursts make more Corpses, which are flung in turn.
- **Danse Macabre**: the infected cannot help but dance in a growing line
  behind the Lead Rat, and every one that drops raises rats.
- **The risen**: Corpses get up as plague-bearers and bite for you.
- **Powder Pups**: Pups run ahead and burst on first contact; each burst that
  kills births two more.
- **Domino street**: a fallen house brings down its neighbours.
- **Giant rats**: fifty Adults merge into one monster with its own behaviour
  (also solves unbounded Colony counts).
- **Moving hazards**: a roaming whirl of fleas, a flea cannon, a tail whip
  orbiting the Lead Rat, grave geysers, locust crows.
- **Overbite**: Bites can land twice; every further stack adds a chance for
  the extra Bite to land again, without end.
- **Cursed bargains with teeth**: a one-health Lead Rat for triple
  everything; the Colony eats itself to feed one monster; every reroll costs
  a rib.

Target: 14-20 new Perks, 3-5 new Evolutions, 5-7 two-Evolution absurdities,
2-3 new Cursed Perks. Cut or merge weak fillers so the pool stays around
60-70 and offers stay rich. Use GLOSSARY words exactly; add new terms to
GLOSSARY.md (terms only); extend ADR 0004 or add 0005 if the trade-off lasts.

## Look

- Ink look only: ADR 0002, opaque pooled woodcut shapes, 12 fps posing, red
  only where ADR 0002 allows; `docs/dev/vfx_contract.md`. New recipes and
  meshes in `scripts/vfx/` or `scripts/modes/endless/`.
- The absurd things must look drawn and physical (a real rolling knot of
  rats, real skeletons dancing). Reuse existing models and the
  townsperson skeleton and corpse assets where possible. Big and readable,
  never a fog of particles that hides the Lead Rat or boss telegraphs.
- Hitstop, shake and punch go through `game_feel.gd`, with a budget per second
  so chains don't stutter the game.

## Constraints

- **Scope:** Endless only. Classic Round and Prospect stay unchanged. Don't
  touch `scripts/ui/**` (the HUD is being rebuilt in the main checkout),
  `scripts/modes/endless/meter.gd` or `picker.gd` (another agent redesigns
  the picker next). Keep `picker.present(...)`'s call signature and the
  `PerkDef` fields (you may add fields). For the picker and HUD, expose which
  Evolution and which absurdity a Perk feeds and its progress, as pure,
  documented functions, and emit a signal from `round.gd` such as
  `awakened(kind, title, text)`.
- **Performance:** every chain, pool and creature has an explicit cap and a
  per-frame work budget. A fully broken build must hold the Endless budget;
  measure headless sim cost and list the caps in the report. The extension's
  Colony cap must never be exceeded: overflow converts (e.g. into a giant).
- **Verification:** follow `docs/guidance/godot-tooling.md` and
  `docs/guidance/gameplay-verification.md`. Godot 4.6.3 exe only, never
  godot-mcp, `--audio-driver Dummy`, isolated APPDATA/LOCALAPPDATA under
  `builds/test-runs/`, headless only via `tests/run_tests.ps1`, max two jobs.
  If `%TEMP%\plaag-godot-test-slots` can't be created, set TEMP and TMP to
  `builds/test-runs/_tmp`. Ignore the Windows certificate-store diagnostic.
  Never touch other Godot processes (the user's are running).
- **Workspace:** worktree `../plaag-extremes`, branch `horde-extremes`. Work
  only here, don't commit. `.godot` was copied; if new assets need an import,
  say so in the report.

## Verify and report

- Extend `check_flow.gd` minimally (chains terminate, absurdities awaken and
  stay within caps) and `probe.gd` with `--build=` policies that steer to each
  absurdity, plus `--preview-build=<absurdity id>` granting it at once for
  capture.
- Probe each absurdity and scattered on at least two seeds: survival, kills
  per minute by minute (does it visibly run away?), peak counts, worst frame
  work.
- `REPORT.md` in this folder: the design (a table of new Perks, Evolutions
  and absurdities with "what you see"), numbers, caps, checks, the exact
  windowed command per absurdity for the coordinator's captures, what is weak.
- Don't end your turn until REPORT.md exists and all your workers are done.
