# Endless: review and feel pass, "absurd" pass (2026-12-02)

## What the user asked

> Afterwards do another pass on making the gameplay look and feel better of
> that mode [...]. Focus on extra fun abilities and "broken builds" with
> certain combinations that can lead to rather absurd outcomes. Search for
> extremes.

Three pieces are in and merged: build-based Perks (`../builds/`), street
weapons, chains and five Abominations (`../extremes/REPORT.md`, by another
model), the woodcut HUD (`scripts/ui/hud*.gd`) and the woodcut picker
(`../picker/REPORT.md`). You are the last pass: review all of it as a hard
game designer and make it land.

## What the coordinator saw in rendered runs (frames: `before_sheet.jpg`)

1. **Not absurd yet.** A granted Caffa kills about 110 people a minute, the
   Ossuary Clock 35, in streets with a handful of people on screen. The weapon
   is bigger than its prey. A broken build needs a *world to break*: crowds
   (market days, mobs with torches, pilgrim and flagellant processions,
   guards in ranks), arriving ever thicker the stronger you get, so that at
   minute 5-6 the screen boils and the player mows through it.
2. **The Colony got smaller.** The extremes pass caps it at 384 followers (the
   previous pass peaked near 1,000; the extension allows 6,000) and folds the
   rest into one giant that is hard to notice. Find the highest cap that holds
   frame rate on this machine, and make overflow spectacular (several
   giants, escalating sizes, a Rat King you steer).
3. **Abominations are thin.** Skeletons and wheels are small, dark, low
   contrast against the black swarm and the roofs; arrivals don't dominate the
   screen. Make the Abomination the thing a spectator would point at: scale,
   silhouette with the bone rim of the woodcut look, growth that visibly runs
   away with kills (no plateau at ten dancers or two wheels unless perf forces
   it; then evolve its form), and houses that break under it.
4. **Numbers don't run away.** Multipliers reach 7x; aim for the moment where a
   build goes from 5 kills a second to 50. Balatro-style stacking, and a
   visible escalation: e.g. a kill chain drawn in the HUD's cut tally marks,
   bigger and redder the longer it holds, that feeds the build.
5. **Interruptions.** In a granted build the picker opens every 2-3 seconds
   early on (levels at 2.2, 4.7, 7.2 s). Pace it: bank levels and offer them
   together, or let a fat Blight offer several picks in one hand, so the action
   gets long uninterrupted stretches. Early picks should still come quickly.
6. **Stalls.** Max frames of 150-570 ms (town streaming, reinforcement
   creation, the picker's 20 ms deal). Find and cut the worst, at least the ones this
   mode owns.

Judge the rest yourself: hitstop and shake budget, impact of each street weapon
(does a Bite from it *feel* like one?), corpses and stains piling up as a
record of the massacre, house falls, Landmark and Exterminator
moments, the awakening beat (it should stop the player's breath and be in
harmony with the picker's woodcut language), the death of the run, the
results. Add new Perks or absurd combinations where you see a better joke than
what exists. Fix what's bad instead of adding on top.

## Constraints

- Work in `C:\Users\Home\Documents\plaag` (branch `horde`), don't commit. You
  own everything under `scripts/modes/endless/`, `data/endless/`,
  `shaders/ui/`, new recipes in `scripts/vfx/`, and this folder. Small
  Endless-only hooks in `scripts/ui/hud*.gd` and shared files are allowed if
  Candle Rounds and Prospect keep behaving exactly the same. `native/` only if
  truly needed (rebuild as documented).
- Style: ADR 0002, `docs/dev/vfx_contract.md`, the woodcut language of
  `scripts/ui/woodcut.gd`. No glows, blurred blobs or gradients. The Lead Rat and
  boss telegraphs must stay readable in the chaos. Reduced motion and Reduced
  FX respected. GLOSSARY terms; update it and ADR 0004 if rules change.
- Early game stays tense and a scattered run still loses to time: the mode
  must still be able to kill you; a broken build is earned around minute 3-5.
- Performance: RTX 3070 at 1920x1080, at least 60 fps average and p95 under
  20 ms with a full broken build and crowd, explicit caps for everything.
  Other Godot processes (the user's) may run: note the machine's state with
  each measurement and never touch them.
- Godot rules: `docs/guidance/godot-tooling.md`,
  `docs/guidance/gameplay-verification.md`; 4.6.3 exe only, `--audio-driver
  Dummy`, isolated APPDATA/LOCALAPPDATA in `builds/test-runs/` (see
  `builds/test-runs/shot.sh`), `--windowed` only, rendered runs one at a time, never godot-mcp
  run/import. Runner from PowerShell with `@(...)` arguments, as in
  `../extremes/REPORT.md`.

## Verify and deliver

- Rendered frames and contact sheets (frame sequences) of each Abomination at
  awakening, +1 minute and +3 minutes in a natural or granted run; of a crowd
  event; of early game minute 1. Iterate until the sheets look absurd in the
  good sense, at least three rounds.
- Probe: natural drafts on two seeds per Abomination plus scattered: kills by
  minute, awakening time, survival, peak kill rate per second, frame stats.
- `--endless-check` and `run_checks` pass.
- Report as your final message (and in a file only if you can): what
  changed, numbers before/after, frames, caps, what is still weak.
