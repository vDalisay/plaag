# The Shire (2026-12-09)

The decision is in docs/adr/0011, and the word is in GLOSSARY.md (Shire, Area). This plan is the brief for the lane that builds it. Owner decisions are binding; values marked **default** are proposals the builder may tune and must report.

**Look changed, 2026-12-09:** the user asked for a printed scroll map after seeing the first build (docs/adr/0011, "The look"). Where this plan describes a 3D field, 3D thresholds or black page lifted over hedges, the scroll's landmarks, roads and ink now stand in; the behaviour below is unchanged.

It supersedes the title's The Nest and The Starstone entries (scripts/ui/title.gd). It changes where Play and the end of a run lead.

## What the player does

1. **Title → Play.** The first Play ever is unchanged: the Telling, then a Town run. Every later Play goes to the Shire behind the Transition's swarm. The title keeps Play, Settings and Quit only.
2. **The Shire.** The view is zoomed out over open, rolling field land: hedges, lanes, a few trees, stooks, a pond. It is a small real 3D world under the page pass and the lantern look, seen from high up with a tilt, the camera following the Lead Rat. **Default:** about 120 × 80 m, camera at the run's 100-rat view (34 m of height). Its edge fades into black page.
3. **The swarm.** The real Lead Rat with **default** 30 rats from the Colony sim in its Follow. Movement and Surge are the run's own controls and feel. There are no enemies and no fighting.
4. **Areas set about the land**, not on one road. Each reached Area has its own patch of land and a threshold:
   - **The Town:** a gatehouse door in a stretch of town wall with roofs and a spire behind;
   - **The Harbour:** a net-shed door at the water's edge, with a mast;
   - **The Plague Pits:** a lych-gate with pyre smoke beyond;
   - **The Countryside:** a field gate in a hedge, the stubble behind.
   - The **Abbey** is not on the Shire until its streets exist. Its patch can stay black.
   - Places are fixed and hand-set, the same every visit.
5. **Unreached land is black page.** An Area is reached when `Areas.index_of(id) <= Areas.index_of(Run.furthest_area)`. The Town is always reached. Unreached patches are black page with no threshold, and you can't walk into them.
6. **Reveal.** The first time the Shire is shown after a run reached a new Area, the camera turns to that patch and the black page is cut away from it once, in woodcut with no fade-blur. **Default:** about 2.5 s, skippable with any input. Keep the revealed set in the save (**default** `[run] shire_revealed`), so each reveal plays only once.
7. **Biting a threshold.** Near a threshold, **default** 6 m, a plate slides in from the screen's left edge (the owner's ask of 2026-12-11; it rose from the foot before): a woodcut plate with the Area's name, its difficulty step, your best there and its Exterminators' heads. Hold Surge on the threshold and the Colony swarms it and gnaws it through. Bites and splinters fly, the threshold breaks in stages, and it takes **1.5 s** (owner decision). Letting go of Surge or walking off stops it, and the damage heals back over about 1 s. When it breaks, the run starts in that Area with only the Nest's boosts and a fresh Colony. Use `Run.carry["area_id"]` / `walk_on_to`, or a fresh-start variant that clears the snapshot, through the loading screen.
8. **The Nest and the Starstone** are bitten the same way and take the same 1.5 s.
   - The Nest is a burrow mouth in a bank near the Town. Biting it opens the Nest scene (`Run.open_nest`).
   - The Starstone is the red stone in a ring of standing stones. Biting it plays the Telling with every beat earned and comes back to the Shire. Set `story_after` to a new value, `"shire"`.
9. **After a run** (death or End), the results lead back to the Shire. The player stands in front of the threshold they left from, with a fresh small swarm. A pending reveal plays here.

## Data

- **Reached:** `Run.furthest_area`, which already exists. Nothing new.
- **Revealed:** a new saved list. Areas reached but not yet in it play a reveal.
- **Last threshold:** where to put the rat after a run. Kept in memory and saved, **default** `[run] shire_at`.
- **Per-Area best for the plate:** **default** the best time survived in a run started or passed through there, `[run] area_bests`. The global bests stay as they are.
- **Areas:** every name, step, Exterminator and order comes from `scripts/modes/endless/areas.gd` ROAD. Add a Shire threshold position per Area there or in a small Shire table. Nothing is hardcoded twice.

## Flags and tests

- Every debug flag that starts a run directly keeps skipping the title and the Shire (the title's forwarding rule). Add `--shire` to open the Shire straight from the command line, and `--shire-reached=<id>` / `--shire-reveal` to film it in each state.
- Follow the Gameplay verification policy: a minimal check (reached and unreached sets, a reveal plays once, biting starts the right Area at the right step, a run ends back on the Shire) and real-game acceptance. Film it on the hidden desktop through `tests/run_tests.ps1`, at 3440×1440 and 1920×1080.

## Art

Only Opus draws. Read the woodcut-art skill and ADR 0010 first.
- The Shire is the rat's side, but it is the land, not a card: the Countryside's field woodcut, seen from high up.
- The thresholds, burrow and stones are 3D blocks in the world, cut like the loved meshes. They are not Sprite3Ds.
- The plate is a bone window, like the Perk cards, with the Exterminators' existing stamps on it.
- The black page over unreached land is the same black page as the enemy's ground, with the cut-away edge rough and gouged.

## Done when

The user can launch `playgame.bat`, press Play, and walk the Shire with the swarm. They can bite into the Town, and into any further Area they have reached. They can bite into the Nest and the Starstone, and come back to the Shire after a run. A reveal plays once for a newly reached Area. Tests pass, and films and stills of each state are in the work notes. The handoff records what was built, what was tuned from the defaults, and what is left.
