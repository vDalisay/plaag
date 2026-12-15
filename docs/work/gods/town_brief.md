# Brief: the Town's bosses, behaviour (Astra lane)

15 December 2026 · worktree `gods-town` (branch gods-town, from gods) · for gpt-6.3-astra xhigh

## What this is

The owner asked for every boss's attacks to be animated the way the Executioner's are (heavy, readable, exaggerated) and allowed new attacks that sharpen each boss's character. The Opus lane has redrawn the Town's three bosses (Rat-catcher, Plague Doctor, Piper) and their Journeymen, designed new attacks, and written a behaviour spec for you.

**Your whole task is the section "The behaviour spec for the Astra lane" in `docs/work/gods/anim/town.md`, items 1 to 8.** Read the whole file first: "New attacks" gives each new move's mark, warning, tell timing, strike and recovery, and the spec refers to it.

Also read, before writing code:

- `docs/guidance/woodcut-animation.md`, section "A boss's attack" (the eleven lessons and the pass checklist).
- `GLOSSARY.md` for the words (Exterminator, Journeyman, Ward, Shrug, Swipe, Lead Rat, Damage number).

## What the owner decided (binding)

- Warnings may grow, never shrink. Every new attack's warning is at least that boss's shortest for the same damage (1.05 s Rat-catcher, 1.18 s Doctor, 1.35 s Piper). New attacks deal 1.0.
- New attacks are for the masters only; a Journeyman never takes them.
- Impact: every heavy blow jolts and shakes the view, scaled by distance, hit or miss. The freeze (hitstop) happens only when a blow actually hits the Lead Rat. Item 6 applies this in `scripts/game/impact.gd` for every boss that uses it, not just the Town's: do it, and say in the handover which bosses' blows it changes.
- Thrown things fly at 1.6 times their size (the bait at 1.5, as the spec says).
- No sound in this pass.

## Already on gods (do not redo)

- The Lead Rat's Swipe (`scripts/components/bite_component.gd`, `scripts/modes/endless/lead_rat.gd`): an automatic cut every beat along the Lead Rat's heading.
- Damage numbers for every hit, no bars on small enemies (`scripts/ui/world_overlay.gd`, `scripts/components/infection_component.gd`). Bosses keep their HUD bar; Journeymen keep the bar under the emblem.
- The Opus lane's drawings: `catcher_meshes.gd`, `doctor_meshes.gd`, `piper_meshes.gd` and the Journeymen's, with `BLOWS` and `BRACED` lists and `drawing()` already answering the new action names (falling back to an existing pose until the Opus lane cuts the missing ones). **Do not edit any `*_meshes.gd` except to move the Executioner's blow list into `executioner_meshes.gd` (item 2).** The Opus lane is cutting the new poses in another worktree at the same time.

## How you work (Astra lane)

- Read `AGENTS.md`, the Godot tooling guidance and the Gameplay verification policy in `docs/guidance/`, and `docs/testing.md`.
- Godot only through `pwsh -NoProfile -Command "./tests/run_tests.ps1 ..."` with `-LockWaitSeconds` at most 600. Headless only: no `-Rendered`, no `-Visible`, no import, no godot-mcp tools, one job at a time. Other lanes run beside you; the runner's lock keeps you apart. If your sandbox cannot run the runner, say so in the handover and list the exact commands for Opus to run.
- If the runner fails reading Windows root certificates, a temporary worktree `override.cfg` with `network/tls/certificate_bundle_override` pointing to Git's CA bundle worked for the last lane; remove it after each job.
- The disk filled once today. Before a long run, check there are a few GB free; delete only your own run folders under this worktree's `builds/test-runs`, never anything else.
- Do not commit (your sandbox cannot reach the git folder): leave the work uncommitted. Opus reviews and commits it. Item 1 asks for "a commit of its own": instead keep the playground work clearly separable and list its files on their own in the handover.
- Never touch anything outside your worktree.
- Do not draw (AGENTS.md: only Opus draws). No new meshes, colours, sprites or effects recipes beyond reusing and resizing existing ones as the spec says. List any art you need under "Art needed".
- Add the smallest tests that prove the new behaviour, following the verification policy.

## Done means

- Items 1 to 8 built, each new attack working in the playground (`PLAYGROUND PASS` for every forced move of the three masters and `kind:journeyman`).
- The warning check passes, and no existing warning got shorter.
- The Executioner's behaviour is unchanged after his blow list moves.
- `journeymen_film.gd` no longer fails on area bosses without an entry.
- Headless safe: nothing assumes a figure or a viewport.
- `docs/testing.md` "Playground" documents the new moves.
- A handover at `docs/work/gods/town_handover.md`: every file changed and why, grouped by spec item (playground files on their own); the checks you ran with their results; the checks Opus should run (name the runner checks and flags); risks; the bosses item 6 changes; "Art needed" (pose keys the behaviour asks for that still fall back).
