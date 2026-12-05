# Journeymen: the four apprentices

Opus art lane, branch `journeymen` (from `horde` at 3dc3a6a), 2026-12-05.

From Vigilance 8 the Vigilance director sends a Journeyman: an Exterminator of any kind from the roster, with meta `journeyman`, no Ward, titled "Journeyman of the ...", and his figure and crown drawn at 0.8 (`vigilance_director.gd`). Until now he was his master's drawings at 0.8, a stand-in (director HANDOVER, "Art needed" item 3). The roster can send four kinds, Rat-catcher, Plague Doctor, Executioner and Piper (`bosses/roster.gd`), and each now has his own apprentice. Only the figure changed. Behaviour, numbers, telegraphs, hitboxes and the director are untouched. The 0.8 scale and the crown are still the director's.

## How he is drawn

- `figure.setup(kind, journeyman)` takes `hunt.gd`'s `has_meta("journeyman")` and sets `figure.drawn` to `"<kind>_journeyman"` when the foundry has that kind. Every drawing, ink, rim, pigment and lift is then looked up by `drawn`. `kind` is still the master's, so whatever reads `kind` behaves as before.
- Each apprentice has his own `<kind>_journeyman_meshes.gd` with the same contract as his master's file: `POSES`, `AIMED`, `SHOWN`, `RIM`, `drawing(action, t, since, clock, stride)` and `cut(name, quarter)`. His `drawing()` answers every action his master's behaviour asks for, on the master's beats, with the master's phase thresholds where a blow lands, so a stroke shows on the frame the hit is dealt.
- `scale_by` stays 0.8 and multiplies his drawings as it did the stand-in (`figure.scale_by == 0.8` still holds in `--director-film`).
- The foundry cuts every master's drawing first and the apprentices' after (`_cut_all`, two passes), because nobody meets a Journeyman before Vigilance 8. His `walk1` is still cut at once when he is set up.

## The four looks

Each is smaller, plainer and has fewer marks than his master. Each keeps the one prop that names the trade at 13 m, and loses the master's signature: the brim, the beak, the hill of a back, the long pipe. The rule under all four: the master has the thing, the boy has the start of it.

**The Rat-catcher's Journeyman** (`catcher_journeyman_meshes.gd`, 20 drawings, at most 1742 triangles; the master's most is 4557)
- A lad in his master's cast-off boots. His cap is one rat, with no brim over his face, and there is no cage on his back yet.
- A short pole on his right shoulder with a single rat hung from the end of it. It swings when he walks and flies off the pole when he is beaten.
- One small dog on a cord, held low in his left fist.
- Why: the master reads by the brim, the cage and two leashes. The boy keeps the trade (pole, rat, dog) and loses all three.
- Poses: walk0-3; call0/1 (whistle); bait/bait1; show0/1 (entrance, taunt); warn0-2 (the rage warning, the pole wound back high behind him); strike/strike1 (the pole swung down ahead, the rat flung off its end); flinch; fall0-3 (beaten, the rat flung off the pole).

**The Plague Doctor's Journeyman** (`doctor_journeyman_meshes.gd`, 22 drawings, at most 1992; master 3020)
- A coat to the knee, not yet to the ground, so he walks on his own two legs where his master glides. A short hood.
- A leather half-mask with no beak in it yet.
- A short cane for a staff, and his vials in a satchel slung across his chest.
- Why: the beak is the master's mark. Without it he is the apprentice at once, and the cane and vials keep the trade.
- Poses: walk0-3; hunch and fume0/1 (vapour); vial, aloft, cast, cast1 (the flask: the warning is the vial held aloft, the blow is the throw); draw and lance/lance1 (bleed); bow0-2; flinch; fall0-3 (the cane dropped).

**The Executioner's Journeyman** (`executioner_journeyman_meshes.gd`, 23 poses, 38 drawings with quarter cuts, at most 2044; master 45 drawings, 2885)
- The headsman's boy. He is hooded as his master is but not yet bowed into a hill.
- The block rides on his left shoulder. It is cut end-on with a notch, ink rings in the grain and a fleck of red in the notch.
- A short axe in his right hand, its edge in the enemy's ink.
- A short narrow apron nothing has soaked into yet: one fold, a ragged hem, and one gem of enemy ink.
- When he is beaten he goes down on his own block.
- Why: the master is mass and a huge axe. The boy carries the tool of the trade the master no longer needs to carry, so the block reads as "apprentice" and "executioner" at once.
- Poses: walk0-3; show, rest0/1, point (entrance, taunt); gather, raise, hold (the arc warning); hit, past, stuck0, stuck1 (the chop and the axe stuck); crouch, leap, chop (the block slam: he jumps and lands the block); flinch; fall0 (thrown, the block in the air), fall1 (on his knees at the block), fall2 and fall3 (bowed, then laid over it).
- As in his master's file, hit, past, stuck0, stuck1 and chop are cut again for each quarter, so the flat of the axe faces the page.

**The Piper's Journeyman** (`piper_journeyman_meshes.gd`, 21 poses, 30 drawings with quarter cuts, at most 1769; master 36 drawings, 3223)
- A boy in a black cloak too big for him, patched in his master's colours: bone patches and one in the enemy's ink.
- His master's motley is halved: one pale leg with a garter in the enemy's ink.
- A tin whistle where his master plays the long pipe. It is a bone tube with three holes and an end ring in the enemy's ink.
- A soft cap with a quill stub in it, for the feather he has not got.
- One rat came along with him. It clings to his hem and sits beside him when he is beaten.
- Why: the master is the tall hat, the feather and the long pipe. The boy has the whistle and the stub of a feather, and skips where his master dances.
- Poses: walk0-3; toot, skip0/1 (entrance, rage, ward); play0 (the note warning, the whistle up); play1-3 (playing, cut again for each quarter like the master's); bow0-2 (curtsy); mock0/1 (taunt, a thumb to his nose); flinch; fall0 (the whistle thrown), fall1 (sat down), fall2 and fall3 (face down).

## Decisions

- **One key per apprentice.** `"<kind>_journeyman"` in `Foundry.KINDS`, with its own inks and rim width. No master file or drawing was changed.
- **Fewer drawings than the master.** Every master action is mapped, often to fewer poses. The timing is the master's: the same phases for warning and blow, and the same holds.
- **Ward and exhausted are mapped anyway.** A Journeyman has no Ward, so these are unreachable today, but they cost nothing and keep `drawing()` complete if the director changes.
- **The dogs.** `catcher.gd` still gives the Journeyman two hounds, because that is behaviour. Only the look changed:
  - the second leash is hidden for a Journeyman;
  - the cord is anchored at his fist, 1.0 m (2.1 m for the master);
  - the hound blocks are drawn at the master figure's `scale_by`: 0.8 for a Journeyman's dogs, 1.0 for the master's, as before.

  So "one small dog on a cord" holds, with a second small dog running loose at heel.
- **No lesser head on the gauge.** The boss gauge (`hud.gd`) and the off-screen arrow (`world_overlay.gd`) stamp the master's head from `boss.dress_kind()`. That value is also used by `round.gd` and `plates.gd`, so it cannot change. The heads are hand-cut SVG path layers at 40x36 in `scripts/ui/woodcut.gd`. A lesser head would need four new stamps, a new hunt method, and routing through the HUD, the arrow and the neck table in `hud_marks`. That is not cheap, so it is listed below under weak spots and art to draw.
- **The film.** It is a new `--journeymen-film` on the Endless probe (`journeymen_film.gd`). `--director-film` is unchanged.
- **The frames are all kept.** All 96 (84 MB) are kept, as the brief asks: 24 per size, before and after.
- **No .uid files.** Godot wrote none for the five new scripts in these test runs, so there is nothing to commit or delete. The editor will make them on its next import; commit them then, as the water lane did.

## Files touched

New:
- `scripts/modes/endless/bosses/catcher_journeyman_meshes.gd`
- `scripts/modes/endless/bosses/doctor_journeyman_meshes.gd`
- `scripts/modes/endless/bosses/executioner_journeyman_meshes.gd`
- `scripts/modes/endless/bosses/piper_journeyman_meshes.gd`
- `scripts/modes/endless/journeymen_film.gd`: the film and the frame cost.
- `docs/work/modes/endless/journeymen/`: this note and `films/`.

Changed:
- `bosses/foundry.gd`: the four keys; masters cut before apprentices.
- `bosses/figure.gd`: `drawn`, and `setup(id, journeyman)`.
- `bosses/hunt.gd`: passes `has_meta("journeyman")` to the figure.
- `bosses/catcher.gd`: the leash, drawn only (one cord, at the fist).
- `bosses/hound.gd`: the dog's block drawn at the master's `scale_by`.
- `probe.gd`: the `--journeymen-film` flag.

## Frame cost

The film measures medians over 3 s in a live street at 13 m, with the Lead Rat's horde: wall-clock frame, the GPU's measured render time and total primitives. It measures the street bare, then again with the Journeyman standing on screen. Before is the stand-in (the master's drawings at 0.8), after is the apprentice. Wall-clock is noisy to a few tenths of a ms between runs; GPU time and primitives are steadier.

1920x1080 (RTX 3070, hidden desktop):

| Kind | Wall ms with J, before → after | GPU ms with J, before → after | Primitives with J, before → after |
|---|---|---|---|
| Rat-catcher | 2.12 → 2.03 | 1.109 → 1.063 | 321,131 → 279,704 |
| Plague Doctor | 2.22 → 2.27 | 1.140 → 1.140 | 292,505 → 278,931 |
| Executioner | 2.23 → 2.03 | 1.168 → 1.172 | 281,784 → 287,554 |
| Piper | 2.38 → 2.33 | 1.167 → 1.122 | 335,766 → 334,503 |

The same street bare, after, at 1080: wall 1.63, 1.77, 1.85 and 2.03 ms; GPU 1.049, 1.015, 1.050 and 1.099 ms. Before, bare: wall 1.66, 1.82, 1.93 and 2.06 ms; GPU 1.091, 1.022, 1.045 and 1.068 ms.

3440x1440, with the J on screen, before → after:

| Kind | Wall ms | GPU ms |
|---|---|---|
| Rat-catcher | 2.99 → 2.72 | 2.304 → 2.140 |
| Plague Doctor | 3.02 → 3.16 | 2.303 → 2.291 |
| Executioner | 2.99 → 3.15 | 2.448 → 2.401 |
| Piper | 3.49 → 3.21 | 2.292 → 2.252 |

Cutting, on the worker thread, headless:

| Apprentice | Drawings | Total ms | Worst ms | Most triangles |
|---|---|---|---|---|
| Rat-catcher | 20 | 110 | 13 | 1742 |
| Plague Doctor | 22 | 124 | 7 | 1992 |
| Executioner | 38 | 208 | 6 | 2044 |
| Piper | 30 | 161 | 7 | 1769 |

The new drawings add about 0.6 s of worker time after the masters, and 110 meshes to memory.

The apprentices cost the same as the stand-in or a little less. The largest drawing of each has 38-71 % of the triangles of his master's largest.

## Checks

- `--endless-check` headless: seed 43 `ENDLESS_FLOW checks=45 failed=0`; seed 57 the same.
- Quick suite: `CHECKS_QUICK checks=18 failures=0`.
- `--director-film`, headless and rendered at 1920x1080: `DIRECTOR_FILM ok=true`, with `journeyman_drawn_at_0.8` and every other Journeyman check. The rendered frames show the Rat-catcher's apprentice with his dog on its cord and the pole and rat.
- `--journeymen-film`:
  - Rendered at 1920x1080 and at 3440x1440: `JOURNEYMEN_FILM ok=true`, and every kind reports `<kind>_drawn_as:<kind>_journeyman`.
  - Headless: ok=true, every drawing cut.

Commands, from the worktree root:

```
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-check','--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-check','--seed=57')
./tests/run_tests.ps1 -TimeoutSeconds 600 -LockWaitSeconds 600
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-probe','--director-film','--seed=43')
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-probe','--director-film','--seed=43')
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 500 -LockWaitSeconds 600 -Arguments @('--endless-probe','--journeymen-film','--seed=43')
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 3440x1440 -TimeoutSeconds 500 -LockWaitSeconds 600 -Arguments @('--endless-probe','--journeymen-film','--seed=43')
```

## Films

`films/`, each frame named `<before|after>_<size>_jm_<kind>_<tag>.jpg`:
- `gallery`: every drawing of the apprentice, with his master on the left for scale.
- `pair13`: the master and three of the apprentice's drawings, close at 13 m.
- `street_in`, `street_warn`, `street_strike`, `street_fall`: the apprentice sent in beside the Lead Rat at 13 m, coming in, warning, striking and beaten.

The most telling:
- `after_1920x1080_jm_executioner_gallery.jpg`: every drawing with the master beside them.
- `after_1920x1080_jm_catcher_pair13.jpg`
- `after_1920x1080_jm_piper_pair13.jpg`
- `after_3440x1440_jm_executioner_pair13.jpg`

## Weak spots

- **The gauge and the arrow still show the master's head** for a Journeyman (see Decisions).
- **His blow is often under its own mark.** He is smaller than the old 0.8 master, so at the blow the rage sweep (catcher) or the area hatch (doctor) covers most of him in the street frames. Warning and beaten read; the strike frame mostly shows the mark.
- **Film staging.**
  - Each kind's Trophy plate stays in the street after his fall, over the later kinds' frames.
  - The piper apprentice walks to the top edge of the view in the street frames, so his strike is half off screen and his fall is under his Trophy plate at 3440.
  - These are the film's, not the game's, but they make the street frames busier than play.
- **The block's notch is weak at 13 m.** It reads as a dark lump on his shoulder more than as a block. The end face is grey wood, so the rings live only up close.
- **The second terrier.** It still exists (behaviour) and runs loose. Both dogs are drawn at 0.8; the brief's single dog would need a behaviour change in `catcher.gd`.
- **The cord's anchor** is a fixed point 1.0 m above his feet, not his drawn fist, so it may sit off the hand in poses where the left hand moves.
- **The master in the doctor gallery** stands in a crumpled pose for scale. It is the master's own drawing, not a fault of the apprentice's.
- **Ward and exhausted** are drawn but unreachable today.
- **Wall-clock numbers** move by tenths of a ms between runs; read the GPU time and primitives first.

## Art still to draw

- **Four lesser heads for the boss gauge and the off-screen arrow.** Each is a 40x36 stamp in `scripts/ui/woodcut.gd` style, keyed `"<kind>_journeyman"`, read through a new hunt method (`dress_kind()` must stay the master's):
  - Rat-catcher's boy: a rat-skin cap, no brim, the rat's tail down one cheek.
  - Doctor's boy: a short hood and a beakless half-mask, two eye holes.
  - Executioner's boy: a hood with the block's corner over one shoulder.
  - Piper's boy: a soft cap with an upright quill stub, the whistle at the mouth.

  Then route them through `hud.gd` (the gauge), `world_overlay.gd` (the arrow) and the neck table in `hud_marks`.
