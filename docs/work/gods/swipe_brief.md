# Brief: the Swipe on its own beat (code lane)

You work only inside this folder, `C:/Users/Home/Documents/plaag/.claude/worktrees/gods-swipe` (git branch `gods-swipe`). Edit files here and nowhere else. Do not draw anything (no meshes, textures, colours or shapes); if something needs a look that does not exist, list it under "Art needed" in your handover.

Read first: `AGENTS.md`, then the Gameplay verification policy in `docs/guidance/` (gameplay-verification.md) and `GLOSSARY.md` (the **Swipe**, **Bite**, **Lead Rat**, **Crowd**, **Elite**, **Prey** entries).

## What the user decided (2026-12-15)

The **Swipe** is the Lead Rat's own attack. It now behaves like the whip in Vampire Survivors:

1. **It fires on its own beat**, every `cooldown` seconds of the Lead Rat's `BiteComponent`, whether or not anyone is in reach. A Swipe with nobody in it is still drawn (a visible miss). It does not fire while the Lead Rat is dead, hidden in a house, or stunned; the beat resumes after.
2. **It always strikes the way the Lead Rat is heading**: the direction it moves, or the last direction it moved while it stands still (use what the figure faces, `_visual.global_basis.z` in `scripts/game/lead_rat.gd`, if that is the heading). Never toward the nearest target.
3. **It hits everyone inside its arc**: every enemy that a Bite could bite (townsfolk, people of the **Crowd** and its **Bands**, **Elites**, the **Anointed**, **Exterminators**, **Prey**), within the Swipe's reach and within its arc angle of the heading. Not just two. The arc that is drawn (`Vfx.play(..., &"swipe", ...)` in `scripts/modes/endless/lead_rat.gd` `_on_bit`, recipe in `scripts/vfx/vfx_recipes.gd`) and the area that hits must be the same shape: read the recipe and make the hit test match its reach and angle exactly (today the drawing is `bite_range + 0.9` long and `SWIPE_ARC` 78 degrees wide). When the reach is above 2.6 m a second Swipe already cuts behind; it hits whoever is in it too.
4. **Keep today's reach and beat** (1.6 m, 1.2 s, as Perks and the Glutton change them). The user tunes them after playing.
4a. **The Glutton widens the arc.** Its growth used to raise how many people the teeth hit (`colony.gd`, `cleave_targets`); now the Swipe hits everyone in its arc, so as the Glutton grows its Swipe sweeps a wider angle instead (its reach still grows as today). Draw the arc to match.
5. Each person hit takes the same Infection a Lead Bite gives today (`InfectionComponent.bite(chunk, rate_bonus)`), with the per-person "bitten" effect. Set `BiteComponent.lead_biting = true` around each of those calls and back to false after: another lane prints the Swipe's numbers bolder by reading that flag. Do not rename it.
6. On a Swipe that hits somebody, keep what a hit does today: `combat()`, the Glutton's `glutton.bite()`, the short lunge (`_lunge_t`) when the beat is slow, the `bit` signal and anything listening to it (find every `bit.connect` / `violent_bite` user). On a miss: only the drawing; no combat, no lunge, no Glutton bite, no signal.
7. The Adults' **Bite** is unchanged (nearest person in range, on its cooldown). Only the Lead Rat's teeth change. The Lead Rat's pounce on **Prey** it touches stays.

## Where things are

- `scripts/components/bite_component.gd`: the automatic Bite (`_physics_process`, `find_targets`, `lead_biting`, `is_lead`, `cooldown_progress`). The Lead Rat's teeth are a `BiteComponent` made in `scripts/modes/endless/lead_rat.gd` `_ready()` (`CLEAVE`, `SWIPE_ARC`).
- `scripts/game/lead_rat.gd`: the base class (`_on_bit` connection, `_lunge_t`, eyes and the ready glow from `bite_cooldown_progress()`, `has_bite_target()`, stun).
- `scripts/modes/endless/colony.gd` around line 330: the Glutton's bulk widens reach and cleave (cleave becomes arc width).
- The **Crowd** is a simulation (`crowd_host`, `crowd_minds.gd`, `pressure.gd`); find how a Lead Rat Bite reaches a person of the Crowd today and make the Swipe reach all of them inside the arc the same way.
- Perks that change the Lead's teeth (search `bite_range`, `bite_cooldown`, `cleave`, "Ravenous Maw"): keep them working; if a Perk's text now promises something the Swipe no longer does (for example "bites two"), do not rewrite the Perk, list it in your handover.

Another lane is reworking the bars and Damage numbers in `scripts/ui/world_overlay.gd` and how Infection is reported: do not edit `world_overlay.gd`, `infection_component.gd` or the Settings files; only call them.

## How you work (Astra lane)

- Read `AGENTS.md`, the Godot tooling guidance and the Gameplay verification policy in `docs/guidance/`, and `docs/testing.md`.
- Godot only through `pwsh -NoProfile -Command "./tests/run_tests.ps1 ..."` with `-LockWaitSeconds` at most 600. Headless only: no `-Rendered`, no `-Visible`, no import, no godot-mcp tools, one job at a time. Another lane runs beside you; the runner's lock keeps you apart. If your sandbox cannot run the runner, say so in the handover and list the exact commands for Opus to run.
- Do not commit (your sandbox cannot reach the git folder): leave the work uncommitted. Opus reviews and commits it.
- Never touch anything outside your worktree.
- Do not draw (AGENTS.md: only Opus draws). Reuse existing effects and inks; list any art you need under "Art needed".
- Add the smallest tests that prove the new behaviour, following the verification policy.

## Done means

- The Swipe behaves as above in a normal Endless run, the First Night, and with the Glutton.
- The ready glow in the eyes still reads (it now fills every beat).
- Headless safe: nothing assumes a figure or a viewport.
- Comments and docs near the code say what the Swipe now does (not the old nearest-target Bite).
- A handover at `docs/work/gods/swipe_handover.md`: every file changed and why; which checks Opus should run (name the test runner checks and any `--endless-check` / probe flags that cover the Lead Rat's attack, from `docs/testing.md`); risks; Perks whose text no longer fits; "Art needed" (likely none).
