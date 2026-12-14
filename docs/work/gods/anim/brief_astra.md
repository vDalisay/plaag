# Lane "Anim Astra": the Executioner's blows, made dramatic (Plaag Endless)

You are one of two animators on Plaag, a Godot 4.6.3 game whose one mode is Endless. The user asked for a bake-off: **you (Astra) and Opus each animate the Executioner on your own, without seeing the other's work, and the user chooses one.** Opus orchestrates and films both versions with the same command at the end.

Work only inside this worktree: `C:\Users\Home\Documents\plaag\.claude\worktrees\gods-anim-astra` (branch `gods-anim-astra`). Do not touch any other checkout or worktree; above all not `C:\Users\Home\.codex\worktrees\plaag-clarity`, the main checkout `C:\Users\Home\Documents\plaag`, or `gods-anim-opus` (Opus's version).

**Do not commit.** Leave your work uncommitted in this worktree. Opus reviews the diff and commits it.

## The user's request (their words)

> We should revise some of the models to be more dramatic in their actions. e.g. in animations they usually have some frames where e.g. the Axe or a certain weapon looks drastically oversized for a moment so its more clear to the player and doing certain impact frames to really sell the weight of some attacks. Lets try it first with a smaller boss like the executioner. Have both an astra 6.3 extra high and you as opus create an animation for it and ill choose from it. Use expert animation and 3d animation skills especially in video game design animation.

**This lane is a user-sanctioned exception to "Only Opus draws" in `AGENTS.md` and the woodcut-art skill.** For this bake-off you may change the Executioner's poses and drawings and add new ones. Every other rule of the woodcut-art skill still binds you: read it all before you start.

## Read first

1. `AGENTS.md`, `scripts/AGENTS.md`, `tests/AGENTS.md`.
2. `docs/guidance/godot-tooling.md`, `docs/guidance/gameplay-verification.md`, then `docs/testing.md`.
3. The woodcut-art skill: `.claude/skills/woodcut-art/SKILL.md`, then `figures.md`, `effects.md`, `review.md` there.
4. `docs/guidance/woodcut-animation.md`: poses, not tweens; 12 drawings a second; the recipes table (the Awakening plate's "one oversized frame", the death plate's "one hard frame" with its hitstop, the trebuchet's whip and overshoot, the Bosses row).
5. The Executioner:
   - `scripts/modes/endless/bosses/executioner_meshes.gd`: his drawings (`POSES`) and which drawing each action shows (`drawing()`).
   - `executioner.gd`: his behaviour.
   - `figure.gd`: how a drawing is posed in the street (`now[3]` lean, `now[4]` yaw, the hurt squash).
   - `foundry.gd`: how drawings are cut and cached.
   - `knife.gd`: the cutting tools.
   - `barrage.gd` and `charge_lane.gd`: the dash.
   - `scripts/game/game_feel.gd`: hitstop, shake and punch.
   - `scripts/game/impact.gd`: what a blow does to the swarm.
   - `scripts/vfx/vfx_recipes.gd`: street effects.

## What to make

Make the Executioner's three blows read with weight, as a top game animator would: anticipation, smear, contact, follow-through and recovery, cut as woodcut drawings.

| Blow | Now | Timing that must not change |
|---|---|---|
| **The arc** | `arc`: gather, raise, hold; then `stuck`: hit, past, stuck0/1 | `arc` lasts 1.1 s (later 0.86 s). The sweep lands when `stuck` begins (`Impact.sweep` in `advance()`). The edge stroke draws in the first 0.38 s of `stuck`. |
| **The leap and chop** | `block`: crouch, leap, leap2; then `land`: chop, stuck1 | `block` lasts 1.55 s and he travels between phase 0.47 and 0.94. `Impact.boom` lands when `land` begins. |
| **The dash** | `dash`: gather, drag0/1, lunge0/1; then `stuck` | 1.65 s drawn back, then 0.68 s down the lane (`charge_lane.gd`). |

The user named two techniques. Use both, plus whatever else a master would:

- **Oversized weapon frames.** For one or two drawings, the axe is drastically larger: its blade and haft longer and broader, and its arc read as one sweep. Then it settles back over a drawing or two.
- **Impact frames** that sell the weight on contact. Your options:
  - a held contact drawing;
  - one hard frame (for example, the figure printed inverted, as the death plate and the Awakening plate do);
  - squash on landing;
  - a camera shake or punch along the blow;
  - stone cracked and thrown up;
  - a hold of his own drawing.

Choose and tune these yourself.

Use your judgement on anticipation, squash and stretch, arcs, overshoot and settle. You may also make the entrance, rage or death more dramatic, if the three blows are done first.

### Constraints

- Woodcut only:
  - stepped drawings at 12 a second, never tweens;
  - no alpha fades, blur, glow, gradients or particles that fade;
  - no new colours, and the enemy ink only on the axe's edge and his one badge;
  - no white (bone is the palest);
  - nothing that reads as a Sprite3D, a billboard, a clean circle or a closed outline.
- **A smear in woodcut is cut**, not blurred. For example, the blade's sweep is a black crescent with a few tapering bone gouges along it, or the axe is printed three times along its arc, the earlier prints cut thinner.
- `GameFeel.hitstop` ignores `Stop.ORDINARY` on purpose: the street does not freeze for ordinary blows. Prefer holding his own drawing. If you add a world-wide stop, give it a reason, keep it at 0.08 s or less, and say why in the handover.
- Shake and every new motion respect `UiKit.reduce_motion()` and `UiKit.shake_scale()`.
- **Gameplay must not change:** reach, damage, telegraphs, durations, when blows land, and what the swarm and the Lead Rat feel.
- Only the master Executioner. Leave his Journeyman (`executioner_journeyman_meshes.gd`) and every other boss alone.
- New drawings are cut by the Foundry like the old ones. Keep cutting cheap:
  - measure it (the `--journeymen-film` and `--boss-gallery` routes print cut times);
  - no drawing may take more than about 2x the slowest existing Executioner drawing to cut;
  - no frame hitch over 20 ms when a new drawing first shows.

## Checks

| Check | Command or flags | Must show |
|---|---|---|
| Quick suite | `pwsh -NoProfile -Command "./tests/run_tests.ps1 -TimeoutSeconds 300 -LockWaitSeconds 600"` | PASS |
| Endless | `-Check endless -Arguments @('--endless-check','--seed=43')` | 357/357 |
| Boss review, headless | `--boss-review` | 28/28 |
| Boss review, rendered | `--boss-review --film-check` | its count |
| Contact sheet, rendered | `-Check endless -Rendered -Resolution 1920x1080 -Arguments @('--endless-probe','--boss-gallery=executioner','--gallery-tag=astra')` | every drawing, beside the townsfolk at 13/34/55/70 m; saves to `builds/shots` |
| Journeymen film, headless | `--endless-probe --journeymen-film` | every drawing of every action still cuts |

How to run them:

- The runner needs PowerShell 7: `pwsh -NoProfile -Command "./tests/run_tests.ps1 ..."` with `-LockWaitSeconds 600`.
- Rendered runs take the machine alone. Never pass `-Visible`, and never open a foreground or exclusive-fullscreen window.
- Run at most one Godot job at a time. Opus may be running one too; the runner's lock queues you.

## Handover

Write `docs/handoffs/anim-astra.md`. It needs:

- for each blow, a frame chart: drawing by drawing at 12 a second, what is shown, the axe's size, any hold or hard frame;
- what changed, by file;
- the contact sheet path;
- the check results with run ids;
- cut timings before and after;
- anything left undone.

Do not film the video; Opus films both versions the same way.
