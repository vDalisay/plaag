# Lane "Play": a dev-only playground for one boss at a time (Plaag Endless)

You build behaviour on Plaag, a Godot 4.6.3 game whose one mode is Endless. Opus orchestrates, draws all art and reviews your work. **You draw nothing**: no new meshes, poses, marks or colours (`AGENTS.md`, "Only Opus draws").

Work only inside this worktree: `C:\Users\Home\Documents\plaag\.claude\worktrees\gods-play` (branch `gods-play`). Do not touch any other checkout or worktree; above all not `C:\Users\Home\.codex\worktrees\plaag-clarity`, the main checkout `C:\Users\Home\Documents\plaag`, or `gods` (Opus works there at the same time).

**Do not commit.** Leave your work uncommitted. Opus reviews the diff and commits it.

## The user's request (their words)

> When you're trying to showcase these demo videos you can just use a custom "playground" level that just for development only where you can simply only spawn in the enemies you need. e.g. this executioner so its a bit more clear and we wont get interrupted by other enemies or attacks.

Today Opus films a boss with the real Round: `--endless-probe --god --seed=9 --raid=executioner:typical:120 --raid-endurance --frames=1320`. Townsfolk, the Watch, other attacks and the clock's events get into every shot, and the boss's own moves come when they come: a 90 s film may never show his leap.

## Read first

1. `AGENTS.md`, `scripts/AGENTS.md`, `tests/AGENTS.md`.
2. `docs/guidance/godot-tooling.md`, `docs/guidance/gameplay-verification.md`, then `docs/testing.md`.
3. How a boss gets into the Round today:
   - `scripts/modes/endless/round.gd`: the Round. Look at `call_hunter()` and what else spawns on the clock: waves, townsfolk, the Watch, Elites, the Church, the Hourglass, Perk pickers and so on.
   - `scripts/modes/endless/probe.gd`: the `--endless-probe` driver, `--rats=`, `--god`, `--frames=`, `--frames-zoom=`.
   - `scripts/modes/endless/bosses/raid_probe.gd`: `--raid=` stages a boss's raid and steers the Lead Rat.
   - `scripts/modes/endless/bosses/hunt.gd`: the shared hunt loop (`advance()`, `_try_barrage()`, `turns_to_barrage`, `enter()`, `raid`).
   - `scripts/modes/endless/bosses/executioner.gd`: his moves. `advance()` runs three `arc` beats (`beat_count`), then the leap (`block`, then `land`). His barrage (`barrage.gd`, `charge_lane.gd`) is the dash.
   - `scripts/modes/endless/bosses/ward.gd`: the Ward. At an Infection threshold he is shielded and casts his rule (`_next_cast()`, `ward_cast.gd`). The Executioner's rule is the "Axe" sweep with one gap.

## What to make

1. **`--playground=<kind>[,<kind>...]`**, honoured only in a debug build (`OS.is_debug_build()`), never in an export, with no menu entry. It runs the Endless Round with:
   - a clear, open, flat ground. Pick open ground near the start of the first district, or clear a large open area; the Executioner's Ward reaches 28 m;
   - the Lead Rat and its Colony. `--rats=N` sets how many (default 80), kept topped up so a long film never runs dry;
   - only the named bosses: no townsfolk, Watch, Elites, Church, other Exterminators, Prey or Finds. No Hourglass, clock or district events, no Perk picker or level-up pause, no announcements but the boss's own. The clock is pinned;
   - each named boss spawned through the game's own path (so he behaves exactly as in a raid), about 12 m from the Lead Rat. Masters by default; `executioner:journeyman` gives a Journeyman.
   - `--playground-respawn` brings a fallen boss back after 3 s.
   - `--playground-no-intro` skips his entrance plate.
2. **The Lead Rat in the playground.** When a person launches it, they play it as usual. Under `--endless-probe` (films) it holds its ground by default, so the boss comes to it. `--playground-lead=circle` makes it walk a slow circle of about 5 m instead. `--god` still applies.
3. **`--playground-moves=<move>,<move>,...`** makes the first named boss perform these moves in this order, each as soon as he is free of the last, then fight normally. Between moves he walks to the Lead Rat as he would anyway.
   - Add one small hook on the hunt, `playground_move(name: String) -> bool`, that a hunter overrides.
   - The Executioner's moves:
     - `arc` is one of his arc beats;
     - `block` is the leap;
     - `dash` is his barrage;
     - `ward` opens his Ward now and runs his Axe rule exactly as in the game, threshold bypassed, ending in `exhausted` as usual.
   - `barrage` and `ward` work for every hunter through the hunt.
   - An unknown move is a `push_error` that lists the known ones.
4. **Print one line when each move starts:** `PLAYGROUND move=<name> boss=<kind> age=<seconds> frame=<frame index if filming>`. Films are cut from these lines.
5. **`playground.bat`** next to `playgame.bat`. `playground.bat executioner` starts the game windowed, straight into the playground; any further arguments are passed on. It uses the same Godot path as `playgame.bat`. Do not change `playgame.bat`.
6. **Docs.** Add a "Playground" section to `docs/testing.md` with the flags, one headless example and one filmed example.

## Limits

- With no `--playground` flag the game must be exactly as before. Every change sits behind the flag.
- Do not edit these files; Opus is redrawing them in `gods` now:
  - `executioner_meshes.gd`;
  - the drawing code in `figure.gd`;
  - `ward_cast.gd`;
  - anything under `scripts/vfx/` or `shaders/`.
- Keep edits to `hunt.gd`, `executioner.gd` and `ward.gd` to small hooks. Name each one in your handover.
- Prefer a new file for the playground, such as `scripts/modes/endless/playground.gd`, over spreading it through `round.gd`.

## Checks (all through `./tests/run_tests.ps1`, one invocation at a time)

Follow `docs/guidance/godot-tooling.md`: Godot 4.6.3 only, `-LockWaitSeconds` at most 600, never `-Visible`, never exclusive fullscreen, rendered runs on the hidden desktop. Never use the godot-mcp `run_project`, `launch_editor` or import tools.

1. Quick suite: `./tests/run_tests.ps1 -TimeoutSeconds 300 -LockWaitSeconds 600`.
2. `-Check endless -Arguments @('--endless-check','--seed=43')` and the same with `'--boss-review'`. Both must pass as before.
3. Headless playground: `--endless-probe --god --playground=executioner --playground-moves=arc,arc,arc,block,dash,ward` reaches every move, prints its `PLAYGROUND` lines, has no errors, and exits PASS.
4. One rendered film on the hidden desktop:
   - `-Rendered -FixedFps -Resolution 1280x720`, with `--endless-probe --god --playground=executioner --playground-moves=block,ward --frames=600`;
   - open three of its frames: one at the leap, one in the Ward and one in between;
   - confirm only the Executioner, the Lead Rat and its swarm are in them.

## Handover

Write `docs/handoffs/playground-astra.md`:
- the flags and what each does;
- every file you changed and why, with the hooks in shared files named;
- the exact commands you ran and their results (run ids);
- anything you could not do;
- under "Art needed", anything that should be drawn (it will not be you).
