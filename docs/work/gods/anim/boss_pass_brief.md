# Brief: the boss animation pass (one area at a time: Opus designs and draws, Astra builds)

The owner's words (2026-12-15), after the Executioner's redraw: take what it taught, cross it with how impactful game and cartoon animation is done, and improve every animation of every other boss. That cross is written: **"A boss's attack" in `docs/guidance/woodcut-animation.md`**. It is this pass's rule.

Each area has two lanes, and the prompt that started you says which one you are and which area. The area's section is at the end of this brief.

- **The Opus lane designs and draws.**
  - It writes the area's pass sheet, which says what each action lacks.
  - It designs the new attacks.
  - It writes the **behaviour spec** the Astra lane builds from.
  - It cuts every pose and drawing (`*_meshes.gd` and the drawing choice in `drawing()`).
- **The Astra lane builds the code** to the spec (AGENTS.md: only Opus draws):
  - the playground support;
  - timing;
  - marks and effects, from existing art;
  - the new attacks' behaviour;
  - checks.

  Where a drawing is missing it uses existing poses and lists what is to be drawn.
- **Opus (the orchestrator) reviews and merges** each lane. When the Astra lane's behaviour is in, the Opus lane draws the new attacks' poses on top.

## Agreed with the owner

- **Who:** every Exterminator and his Journeyman; the eight Elites and the Anointed; the Church bosses; the Gatewarden; Wrath. The Executioner and his Journeyman are done: they are the reference, and you leave them alone.
- **Order:** as the player meets them, one area per lane.
- **What may change:**
  - the drawings, their timing, the effects and prints;
  - how and when marks appear (for example, marked in strike order, or two moves joined into one).
- **What may not change in an old attack:** damage and reach. **No warning may get shorter.** Measure every telegraph's length before and after, and list both in your handover.
- **New attacks are welcome, as many as the boss's character wants.** They come from his trade, as the Executioner's did from his: the giant axe, the block, the dragged blade. No approval is needed.
  - Damage stays within his own attacks' range.
  - A new attack's warning is at least as long as his shortest warning for that damage.
  - New attacks are the master's only; Journeymen keep their own set, redrawn.
- **Exaggerate to the reach.** What strikes is drawn as big as its marks reach, comically overblown where need be, as the Ward axe was. Thrown things (bottles, nets, posts) fly oversized.
- **Impact.** Every heavy blow jolts and shakes the view, by distance, hit or miss. The short freeze (hitstop) comes only when a blow hits the Lead Rat.
- **No sound in this pass.**
- **Five thin Exterminators get full drawings of their own:** the Gravedigger Captain, Bone Burner, Field Burner, Mother of Cats and Rat Knotter (today a shared `work_clothes.gd` figure of three numbers a pose). Each gets its own posed body, its own wind-ups, hits and recoveries, and its own entrance, rage, taunt and death, cut as the Executioner is.
- **All of a boss's animations, not only attacks:**
  - the walk (bob, a lean that changes, feet that land);
  - the idle hold and its boil;
  - entrance, taunt and rage;
  - being bitten or stunned;
  - the Ward's cast and the barrage;
  - exhaustion;
  - death.
- **The owner sees one before-and-after film at the end of the whole pass.** You make its material, below. Do not send films to the owner.

## Read first, in this order

1. `AGENTS.md`.
2. The woodcut-art skill (`.claude/skills/woodcut-art/`), all of it: `SKILL.md`, `figures.md`, `examples.md`, `effects.md` and `review.md`.
3. `docs/guidance/woodcut-animation.md`, above all "A boss's attack".
4. The Godot tooling guidance and the Gameplay verification policy in `docs/guidance/`.
5. `docs/testing.md`, especially "Playground".
6. The Executioner, your model:
   - `scripts/modes/endless/bosses/executioner_meshes.gd` (poses as data, AIMED quarter cuts, giant poses, `drawing()`);
   - `barrage.gd`, `ward_cast.gd`, `charge_lane.gd`, `hunt.gd` and `figure.gd`.

   Commits `73362474`, `eb7a635d`, `5ff11a51` and `6a5d51b2` show what each round changed and why. Stills of his before and after are in `builds/anim/` (`executioner_before_after.mp4`); pull frames with ffmpeg to look at them.
7. GLOSSARY.md for every word you use in names and comments.

## The Opus lane's steps

1. Read what is listed below, then look at each boss of the area in the playground as he is (rendered `--frames` films and contact sheets, as in step 2 below).
2. Write the area's lane notes, `docs/work/gods/anim/<area>.md`:
   - **The pass sheet:** for every action of every boss, what "A pass on one attack" asks, and what it lacks today.
   - **New attacks:** each with its idea in one sentence (with a verb, as `figures.md` asks); its tell, strike and recovery; its marks; its damage and warning, within the rules above; and the poses it needs.
   - **The behaviour spec for the Astra lane:** exactly what code to build, file by file where you can. This covers the playground moves, timing changes, mark changes, the new attacks and the checks. Name the pose keys the code should ask `drawing()` for, even where you have not cut them yet.
3. Draw everything that needs no new behaviour: the existing actions redrawn to the lessons, and new returns, overshoots, boils, walks and deaths. Commit per boss.
4. When the orchestrator tells you the Astra lane's behaviour is merged, cut the new attacks' poses and finish the timing by eye.
5. Film the after (step 5 below), look at it as the owner would (step 6), check (step 7) and hand over (step 9).

The before film can be made at the end from the old code with the playground commits replayed. Film it yourself only if the playground already reaches the move.

## The steps, per boss (for both lanes; each does its share)

1. **Make him filmable.** Extend the dev playground (`scripts/modes/endless/playground.gd` and the hunter's script) so `--playground=<kind>` spawns him and `--playground-moves=` can force each of his moves by name.
   - Some kinds need more: Elites, the Anointed, Church bosses, the Gatewarden and Wrath are not in `roster.gd`. Add a dev-only path for them in the playground that uses the real game code.
   - Document the new kinds and moves in `docs/testing.md` "Playground".
   - **Commit this alone, before any drawing changes**, so it can be replayed on the old code.
2. **Film the before.** Use a rendered `-FixedFps -Resolution 1280x720` playground run on the runner's hidden desktop (`--frames=<n>`), with every move once in a fixed order, then a walk, a bite or stun, and his death if the playground can bring it on.
   - Keep the frames' `PLAYGROUND move=` lines (from `endless/godot.log`) beside them.
   - Make `builds/anim/pass/<kind>_before.mp4` with ffmpeg at the frames' rate, and note the start frame of each move.
3. **Write the pass sheet** in your lane notes (`docs/work/gods/anim/<area>.md`): for each attack, the answers that "A pass on one attack" asks, and for each other action what it lacks. Do this before you draw.
4. **Redraw.** Follow the woodcut-art skill and the lessons; cut in his `*_meshes.gd` and adjust timing and marks in his script.
   - Keep the Foundry's background cutting. Drawings shown in the first ~15 s may be stale, so film his moves after that.
   - Keep the triangle budget (boss 6000) and a first frame under 20 ms.
   - Keep headless runs safe.
5. **Film the after** in the same order and settings as the before: `builds/anim/pass/<kind>_after.mp4`, with its move frames.
6. **Look at it as the owner would.** Make contact sheets of every move, 12 drawings a second, before beside after, and judge them by `review.md` and the lessons. Redraw what fails. Crop figures at full size before accepting.
7. **Check.** Run:
   - the quick suite;
   - `--endless-check --seed=43`;
   - `--endless-check --boss-review` where it covers your bosses;
   - a headless playground run of every forced move for every boss you touched;
   - any check that names your bosses (search `tests/` and `docs/testing.md`).

   Add the smallest checks that hold what you built: for example, a telegraph is no shorter than before, or a move that should be one action is one.
8. **Commit** on your lane branch. Use one commit per boss after the playground commit, or a few per boss. End every commit message with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Never push, never switch branches, no bare `git stash`.
9. **Hand over** in your lane notes:
   - commits;
   - per boss, what changed in each action;
   - telegraph lengths before and after;
   - checks and their result lines;
   - film paths with move frames;
   - what you could not finish or verify;
   - anything that needs the owner's eye.

## Rules that bind you

- Work only in your worktree (named in your prompt). Start every shell command with `cd "<your worktree>" &&`, because the shell's folder drifts. Never touch:
  - `C:/Users/Home/Documents/plaag` itself;
  - `C:/Users/Home/.codex/worktrees/plaag-clarity`;
  - any other worktree.
- Godot only through `pwsh -NoProfile -Command "./tests/run_tests.ps1 ..."` with `-LockWaitSeconds` at most 600.
  - Never `-Visible` and never exclusive fullscreen.
  - Never the godot-mcp tools that run, launch or import.
  - One Godot job at a time from you; rendered runs take the machine alone.
  - A fresh worktree needs `./tests/run_tests.ps1 -Check import` once, unless its `.godot` was copied from an imported checkout of the same commit (yours was).
- No new colours. Red belongs to the player and the plague. The enemy's danger ink (`EnemyInk`) goes on the striking edge and one badge.
  - No alpha fades, blur or glow.
  - Lines are near black or near cream.
  - No clean geometry, no cut-gem facets and no comb-like banks; vary stroke length 1:3 and spacing 1:2.
- Do not change the Executioner, the Lead Rat, the bars or Damage numbers over heads (`world_overlay.gd`, another lane), or the Lead Rat's Swipe (another lane). A performance lane may also be working; keep to your area's files.
- Stop only processes you started.

## Areas, in meeting order

Facts below come from a survey of 2026-12-15 (pose counts are keys in the POSES dict). Confirm them in the code.

### Town: the Rat-catcher, the Plague Doctor, the Piper, and their Journeymen

- **Rat-catcher** (`catcher_meshes.gd`, 26 poses)
  - Barrage: a trap-jaw row, drawn as rage then taunt.
  - Ward: "Gnaw bait".
  - Other actions: whistle, bait, taunt and rage.
  - Rage goes gather → hold/hold1 boil → slam → slam1, then cuts straight to the walk with no return.
  - Whistle and bait are two-pose boils.
- **Plague Doctor** (`doctor_meshes.gd`, 26 poses)
  - Barrage: four tracked bottles, drawn as flask then bow.
  - Ward: "Strike patients".
  - Other actions: flask, vapour, bleed and bow.
  - Flask is complete. Bleed is a draw, then a lancet flicker with no hit and no return. Vapour has no hit drawing.
- **Piper** (`piper_meshes.gd`, 27 poses)
  - Barrage: a three-note chord, drawn as note then curtsy.
  - Ward: "Silent lanes" (`ward_cast.gd`).
  - note0 is only 16 % anticipation, then note1-3 step through, with no hold and no overshoot. The curtsy serves as the recovery.
- **Journeymen** (`*_journeyman_meshes.gd`; the catcher has 20 poses, the doctor 22, the piper 21)
  - They use their master's actions. `kind:journeyman` works in the playground.
  - A forced barrage or Ward ends in "exhausted", which is a single static pose.

### Elites and the Anointed

- `scripts/modes/endless/elites/`: the Butcher, Cerberus the Houndmaster, the Knight, the Leper, the Midwife, the Miller, the Sexton and the Torchbearer, about 19-23 poses each, built on gather/hold/strike/past.
- The Anointed (`anoint.gd`) has two Elites' attacks in one.
- Not spawnable in the playground yet.

### Harbour: the Quarantine Master and the Net Caster

- **Quarantine Master**: posts.
  - mark_pen goes gather → raise boil → thump, with no overshoot.
  - mark_boat goes brand/aloft/hurl/after, with no return.
- **Net Caster**: net weights.
  - cast_mark is good.
  - The barrage pose cast_throw is one static drawing.

### Plague Pits: the Fumigator, the Gravedigger Captain and the Bone Burner

- **Fumigator** (23 poses)
  - It has no barrage (no TURNS entry); forcing one would fail, so make the playground refuse it cleanly.
  - Ward: "Pots".
  - Flask is complete; vapour is a boil with no hit.
- **Gravedigger Captain** (thin five): draw → shoulder, held. The hit shows only as the first drawing of the recovery, with no overshoot.
- **Bone Burner** (thin five): the most complete of the thin five (rake/lift/cock → hurl/follow → stoop/rake).

### Countryside: the Field Burner, the Mother of Cats and the Rat Knotter (all of the thin five)

- **Field Burner**: two drawings a beat.
- **Mother of Cats**: a short recovery collapses to one static bow.
- **Rat Knotter**: in snatch, cast is held for 74 % of the move, then one snap.

### Church: the Inquisitor, the Bell of Saint Roch, the Reliquary, the Cherub, the Archangel and the Forsworn

- They are drawn by their own system in `scripts/modes/endless/church/`, and the playground cannot spawn them yet.
- **Inquisitor**: inq_cast/raise/strike/pull/stagger.
- **Bell**: ringer ring0-3.
- **Reliquary**: its bearers.
- **Cherub** (`cherub_meshes.gd`): plough, roar, rise, stoop and name; stoop is a single drawing.
- **Archangel** (`seraph.gd`, 14 poses): wheel and judgement casts.
- **Forsworn** (`forsworn_meshes.gd`): drag, cut, plant, split, gaze and reach, mostly single drawings.

### The Gatewarden (the First Night's boss)

- `first_night/gatewarden.gd`, 43 poses, already close to the model.
- Only "dash" is a single drawing.
- He has chop/delayed→stuck, sweep→swept, thrust→lunged, lantern, dash→smashed, roar, leap/drop/landed and spent.
- Not in the roster. `--first-night=7` reaches him; the playground may spawn him through a dev path.

### Wrath

- A sworn god turned hostile, in `wrath.gd`. Its forms are the great_crow, tide, great_bubo, danse, maw, drowned, rat_wheel, rat_king, wyrm and rider.
- It is drawn with the Abominations' own drawings in `show_form()`. **Improving them improves the player's Abominations too**, which the owner wants. Check those in their own film (the Abomination checks in `docs/testing.md`).
- Moves: warn → rush charge lane for most forms; pounce (maw), burst (great_bubo), limb slam (drowned).
- The wyrm goes gather/gape/roar, the rider rear/ride, and the rat_wheel only spins.
- Not spawnable in the playground yet.
