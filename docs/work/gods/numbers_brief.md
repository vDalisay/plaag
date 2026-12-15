# Brief: no bars on small enemies, a number on every hit (code lane)

You work only inside this folder, `C:/Users/Home/Documents/plaag/.claude/worktrees/gods-numbers` (git branch `gods-numbers`). Edit files here and nowhere else. Do not draw anything new (no new shapes, icons, textures or colours beyond what the brief names); if something needs a look that does not exist, list it under "Art needed" in your handover.

Read first: `AGENTS.md`, then the Gameplay verification policy in `docs/guidance/` (gameplay-verification.md) and `GLOSSARY.md` (**Bite**, **Swipe**, **Infection**, **Crowd**, **Band**, **Elite**, **Anointed**, **Exterminator**, **Journeyman**).

## What the user decided (2026-12-15)

1. **No bars over small enemies.** Remove the bars drawn over the heads of townsfolk, people of the **Crowd**, **Bands**, **Elites** and the **Anointed**. **Exterminators** keep their boss bar in the HUD and **Journeymen** keep the bar drawn under their emblem (`_draw_boss_emblem`). The "nearly turned" signal that went with the bars (the skull beside the bar, the fill flickering between inks) goes too, with nothing in its place: the figures' own buboes and colour show it.
2. **A number on every hit instead.** Every source of **Infection** that lands on any of those people prints a rising number: every **Bite** (every Adult's), every **Swipe** (the Lead Rat's own attack), **Miasma**, **Contagion**, Perk strikes and the **Abominations**' blows. Find every place Infection is added and route it through one reporting point. It prints as the Bite numbers do today: summed per person over `NUMBER_WINDOW`, at most `NUMBER_MAX` alive at once, the oldest reused, and "one number speaks for its neighbours in a press". Today small Bites print nothing while the Crowd is out ("The bars and buboes tell the rest" in `add_bite`); that hold-back goes. Exterminators keep their numbers as today (the resisted style).
3. **The Swipe's numbers print bolder** than the swarm's, so the player's own hits stand out: the same font and rise, about 1.3 times the size, in bone (`f4e6c3`) inside the same dark rim the numbers already use. A number is the Swipe's if any part of its sum came from the Lead Rat: at bite time `BiteComponent.lead_biting` is true for the Lead Rat's hits (another lane is reworking the Swipe and keeps that flag). Swarm numbers keep today's look.
4. The Settings switch stays and keeps its name, **Damage numbers** (the glossary's **Damage number**); update its description if it says "townsfolk" or "bites" only.
5. Bites inside a house still show on the house, not as numbers.

## Where things are

- `scripts/ui/world_overlay.gd`: everything above. Its header comment lists what it draws. `_draw_bars` (townsfolk Infection bars), `_print_crowd` (the Crowd's strips via `crowd_strips.gd`, the Band bars, the Elite and Anointed bars, `ELITE_BAR`, `ANOINTED_BAR`, `BAND_BAR`), `_draw_boss_emblem` (Journeyman bar: keep), `add_bite`, `_spawn_number`, `_draw_numbers`.
- The **Crowd** is a simulation (`crowd_host`, `bitten_near`, `crowd_minds.gd`, `pressure.gd`): its people may not be nodes. Find where a Bite on a person of the Crowd lands and give that hit a number at that person's position, summed per person like the rest. Same for Band members and Elites if their hits do not already go through `add_bite`.
- `scripts/ui/settings.gd` (`damage_numbers`, `--no-numbers`), `scripts/ui/settings_panel.gd` (its label).
- Tests and checks that look for these bars (search the `tests/` folder and `scripts/modes/endless/check_flow.gd` for the bar names, `bitten_near`, `CROWD_BAR`, `add_bite`): change them to the new design, do not delete coverage.

Another lane is reworking the Lead Rat's Swipe (`scripts/game/lead_rat.gd`, `scripts/modes/endless/lead_rat.gd`, `scripts/components/bite_component.gd`, `colony.gd`): do not edit those files; read the `BiteComponent.lead_biting` flag as it is.

## How you work (Astra lane)

- Read `AGENTS.md`, the Godot tooling guidance and the Gameplay verification policy in `docs/guidance/`, and `docs/testing.md`.
- Godot only through `pwsh -NoProfile -Command "./tests/run_tests.ps1 ..."` with `-LockWaitSeconds` at most 600. Headless only: no `-Rendered`, no `-Visible`, no import, no godot-mcp tools, one job at a time. Another lane runs beside you; the runner's lock keeps you apart. If your sandbox cannot run the runner, say so in the handover and list the exact commands for Opus to run.
- Do not commit (your sandbox cannot reach the git folder): leave the work uncommitted. Opus reviews and commits it.
- Never touch anything outside your worktree.
- Do not draw (AGENTS.md: only Opus draws). Reuse existing effects and inks; list any art you need under "Art needed".
- Add the smallest tests that prove the new behaviour, following the verification policy.

## Done means

- In a normal Endless run no bar floats over anyone but a Journeyman; numbers rise over everyone the Colony and the Lead Rat hit, and stay readable at 1000 rats (the caps hold).
- Headless safe; no per-frame allocation storm (numbers are summed before they are spawned).
- Docs and comments match (the overlay's header, `docs/` mentions of the bars and numbers).
- A handover at `docs/work/gods/numbers_handover.md`: every file changed and why; which checks Opus should run (name the test runner checks and flags from `docs/testing.md` that cover the overlay and the Crowd); risks; "Art needed" (likely none).
