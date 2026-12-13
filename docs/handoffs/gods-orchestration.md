---
type: handoff
title: Sworn Abominations build: orchestration handoff
description: State of the gods branch, the two Astra lanes running on it, what is left, and how the next overseer runs, reviews and merges lanes.
---

# Sworn Abominations build: orchestration handoff

2026-12-13, from Claude Opus (overseer until now) to the next overseer (Codex). Opus paused because its usage is near the limit, then picked the build up again and finished it; "Where it stands" is current.

## What the user asked for

> "i want you to be the orchestrator and in between reviewer of each feature to make sure the look and feel is going in the right direction. Let max 2 Astra 6.3 Extra high be implementers and 1 final review done with another astra 6.3 extra high and you. Build on a seperate branch based on the latest worktree /commit we have now from codex. cause im gonna playtest that version first."

Then: "Let Codex take over as overseer as well."

So:

- The overseer plans, briefs, reviews each feature (diff, checks, stills) for look and feel, and merges it.
- At most **two** Astra implementers (`gpt-6.3-astra`, effort `xhigh`) run at once, each in its own worktree.
- The **final review** is one more Astra xhigh plus the overseer.
- **Do not touch** `C:\Users\Home\.codex\worktrees\plaag-clarity` (branch `codex/plaag-clarity` at 1796dff5). The user is playtesting it.

## Binding rules (from AGENTS.md and the user's standing feedback)

- **Only Opus draws.** No other model makes or alters art: no figure, mesh, pose, emblem, mark, colour, effect or substitute. Neither Codex nor Astra draws. Each lists what is needed under "Art needed" in its handover, and those items wait for an Opus session. Read the "Who draws" section of `.claude/skills/woodcut-art/SKILL.md`.
- Wiring existing art into behaviour is allowed. For example, placing the Standard (below) is behaviour.
- Before planning or validating, read `docs/guidance/gameplay-verification.md` and `docs/guidance/godot-tooling.md`, then `docs/testing.md`.
- Godot 4.6.3 only: `C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe`.
  - Never use godot-mcp `run_project`, `launch_editor` or import (that server runs 4.6.1).
  - Run checks through `./tests/run_tests.ps1`.
  - At most two headless jobs at once. Rendered, import and performance runs take the machine alone.
  - Nothing may open in the foreground. Rendered runs go through the runner's hidden desktop; never pass `-Visible`.
- Commit only lane merges and the overseer's own work on `gods`. Never commit to `main` or `horde`, and never push unless the user asks.
- `playgame.bat` in the main checkout must keep working. Leave the main checkout (branch `horde`) alone.
- Run planned milestones without stopping to ask, and report once at the end.

## The design (read these first)

- `docs/adr/0016-two-sworn-abominations.md`: ten Abominations; Rings (grey Colony, green, blue, purple, legendary; 2 Perks each, either opens the next); swearing to two Patrons at the first blue; Temptations with visible Wrath odds; Wrath; renouncing at a Rat Altar; no pairings. It also covers the Bone Wyrm (Sacrifice replaces the Movement ability), the Pale Rider, and the Rat King as a god.
- `docs/adr/0017-the-town-answers-strength.md`: a staircase of Tiers set by the clock and by the Colony's Adults (at most one Tier ahead); break lines by Tier; losses counted per Band; rout; Standards.
- `docs/plan/05-sworn-abominations.md`: the binding build spec. It has the catalogue table (every god's 2/2/2/1 Perks), the rules, the town numbers, the lanes and the acceptance cases. Values marked **default** are proposals to tune.
- `GLOSSARY.md` on `gods` holds the terms (Ring, Patron, Swear, Manifest, Temptation, Wrath, Renounce, Tier, Standard, Rout, Sacrifice, Bone Wyrm, Pale Rider).

## Branches and worktrees

| Worktree | Branch | State |
|---|---|---|
| `C:\Users\Home\Documents\plaag\.claude\worktrees\gods` | `gods` | Base of this build, from Codex's 1796dff5 |
| `C:\Users\Home\Documents\plaag\.claude\worktrees\gods-rings` | `gods-rings` | Lane 1, **Astra running** |
| `C:\Users\Home\Documents\plaag\.claude\worktrees\gods-town` | `gods-town` | Lane 2, **Astra running** |

Commits on `gods` after 1796dff5:

- e49e31f2: ADRs 0016 and 0017 and the glossary (cherry-picked from `horde` c55b2750; ADR 0015 marked superseded).
- 694c5082: plan 05.
- 6e6949e8: `RING_PAPER` in `picker_emblems.gd`, the five Ring card colours (Opus).
- c10a7ca7: the Standard, `standard_meshes.gd` and `standard_figures.gd` (Opus; drawn, not yet carried by any Band).
- The last commit: this handoff, the lane briefs and the preview tools in `docs/work/gods/`, and the Bone Wyrm's parked first cut.

Both lanes branched from 6e6949e8, so they do not contain c10a7ca7 or later. Merge `gods` into a lane, or the lane into `gods`, as usual; there are no overlapping files.

Each worktree has `.godot` copied from the Codex worktree (same base commit), so no import is needed. The quick suite passed on `gods` at the start.

## The two running lanes

Their briefs are in `docs/work/gods/brief_rings.md` and `brief_town.md` (also in the lanes' own prompts).

- **Rings** (job `task-mxlx8ug7-4mqxos`, Codex session `01a26fbe-1708-7b13-b4e8-c1c12a103ac6`) covers:
  - the catalogue and Ring fields;
  - deleting the 55 Combination Perks;
  - opening Rings by holding, with prerequisites that come along;
  - Perk levels capped at 5;
  - the end of rarity in the dealer;
  - all kept gods in every Run (Bone Wyrm and Pale Rider held out until their lane);
  - the dealer's lean;
  - swearing, Temptations with shown odds, and Wrath rolled and recorded only;
  - manifesting as a list (up to three forms);
  - the Rat King gating the Giants, with its legendary knotting them;
  - the picker's words.
- **Town** (job `task-mxlx8uts-7zdlyz`, Codex session `01a26fbe-1922-7e32-9432-f85227cc7e04`) covers:
  - each Band's Tier and break line in the ladders;
  - the Colony's weight by Breed;
  - the staircase;
  - each Band's own break line replacing `BREAK_ADULTS`;
  - losses per Band replacing the shared `BLOWS` budget;
  - rout;
  - each Band exposing `tier`, `break_line` and `breakable` for the Standard;
  - a debug readout.

Both were told **not to commit**: their work stays uncommitted in their worktree. Each ends with a handover (`docs/handoffs/gods-rings.md` and `docs/handoffs/gods-town.md`) and a list of rendered stills. If the sandbox blocks the test runner's lock files in `%TEMP%\plaag-godot-test-slots`, they stop launching Godot and list the commands for the overseer to run.

Check them (Git Bash):

```sh
B=$(ls -d /c/Users/Home/AppData/Local/OpenAI/Codex/bin/*/ | while read d; do [ -f "$d/codex.exe" ] && echo "$d"; done | head -1)
export PATH="$B:$PATH"
C=/c/Users/Home/.claude/plugins/marketplaces/openai-codex/plugins/codex/scripts/codex-companion.mjs
node "$C" status --cwd "C:/Users/Home/Documents/plaag/.claude/worktrees/gods-rings"
node "$C" result --cwd "C:/Users/Home/Documents/plaag/.claude/worktrees/gods-rings"
```

You can also resume a lane's session directly with `codex resume <session id>`, or read its log under `~/.claude/plugins/data/codex-openai-codex/state/gods-<lane>-*/jobs/`.

## Launching Astra

- The `codex` on PATH (0.171) rejects `gpt-6.3-astra`. The desktop app's CLI (0.177.4, under `AppData/Local/OpenAI/Codex/bin/<hash>/codex.exe`) accepts it.
- From Codex itself, start a lane however Codex starts a sub-agent or a new task, with model `gpt-6.3-astra` and effort `xhigh`, in the lane's worktree.
- Through the Claude companion: `node "$C" task --background --write --fresh --model gpt-6.3-astra --effort xhigh --cwd <worktree> --prompt-file <brief>`, with the newer CLI first on PATH.
- A companion broker started with the old CLI keeps failing. Stop that broker's pid and delete its `broker.json` under `~/.claude/plugins/data/codex-openai-codex/state/<workspace>/`.

## How each feature is reviewed and merged

1. Read the lane's handover and its whole diff (`git -C <lane> status`, `git -C <lane> diff`). Check it against plan 05 and the ADRs, especially every decision the lane made where the plan was silent.
2. Run the quick suite in the lane (`./tests/run_tests.ps1 -LockWaitSeconds 600`), plus the endless checks the change affects (`docs/testing.md`), one Godot job at a time.
3. Look and feel: open the lane's stills. Hold them against the reject list in `.claude/skills/woodcut-art/review.md` and judge readability (cards, oath and Temptation words, Band behaviour). Anything that needs drawing goes on the Art list for Opus, not into the lane.
4. Commit in the lane (`git -C <lane> add -A && git -C <lane> commit`), then merge into `gods` from the `gods` worktree. Use one commit per feature with a plain message, ending with the lane model's co-author line if your tooling adds one.
5. Remove a lane's worktree once it is merged (`git worktree remove`), and delete its branch.

## Where it stands (2026-12-13, evening)

Everything planned is built and merged on `gods` (8c4a0b32): the Rings, the Town, Mend, Wrath, the Beasts (Bone Wyrm and Pale Rider), the Colony lane and the Bosses lane, with the beta feedback (`docs/work/gods/feedback_beta.md`) in all of them. Opus cut the art each lane asked for. The final review ran (`gods-review.md`): ten of its eleven findings were fixed, and every route passes on the result, the late street included (87.6 FPS at 1080p, unchanged). All lane worktrees and branches are removed; only `gods` remains, and its own `playgame.bat` launches this build.

What is still open, none of it blocking the user's playtest:

- **Art to judge in play, Opus only**: a dedicated four-edge hit flash (the wound rim stands in); the men-at-arms' knockdown if it does not read in motion; the Rat King's saw motion; the Archangel's own card head (the skull stands in, older than this build); Split Litter's own emblem; a jaw-entry beat for Sacrifice in the street if unclear; the gnaw if it reads weak.
- **Unmeasured**: the Rider and jaw's per-step search and the Wyrm's Sacrifice runners (finding 12) on a populated late street.
- **No check yet**: Walk on with a pending Trophy; the Maw King's Bite during his Wrath.

## Opus's art preview tools

These run without a rendered slot.

- `docs/work/gods/tools/dump.sh <project> <out.json>` runs a headless Godot with an isolated APPDATA and dumps the Standard's drawings. `dumpx.sh <project> <out.json> dump_wyrm.gd` dumps the Wyrm's.
- The `.gd` dump scripts must sit outside `res://` (the scratchpad), or be passed as absolute paths. `docs/` carries a `.gdignore`.
- `print.py <json> <out.png> [px_per_m] [yaw]` prints them from the game's 62° camera, leaned back 0.40, rims first. For the Wyrm, which lies flat, set `LEAN` to 0 and give it its own key list.
- The Standard's print is `docs/work/gods/standard_sheet.png`:
  - Rows are 1 to 4 tails (Tiers 3 to 6).
  - Columns are whole (two flutter drawings) and torn (two drawings).
  - The left half is at 60 px/m; the right half at 15 px/m (the 70 m view), enlarged.
