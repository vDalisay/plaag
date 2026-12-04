# Menus lane: handover (playtest 4)

Branch `playtest4-menus`. Opus drew all of it, cut with the picker's kit. The generator is `src/menus.py` (it writes `scripts/ui/menus/menu_cuts.gd`) and the PIL previews are in `src/look.py`.

## Against each decision

**Endless is the only mode on the title.** `scripts/ui/title.gd` was rewritten. It calls `Run.select_mode("endless")`, and Play starts the Endless round. Candle and Prospect are still in the code (`Run.select_mode` still knows all three); the title just no longer offers them. Forwarding of debug flags still works.

**The title.** On a black page, a hill of carved rats climbs at 12 drawings a second, with a slow heave rolling through it:
- 2600 rats, or 1300 when effects are reduced.
- Four gallop drawings, plus some rats rearing.
- The surface rats are rim-lit; the inside of the hill is near-black.

Red eyes open and close in the dark. Behind the hill:
- A bone moon with a rat's skull cut in it, its rays cut by knife.
- The city's roofs and a cathedral spire.
- Two belfries black on the moon, each with a bell swinging.

The crowned Lead Rat sits on the top. He has a bone rim, a red eye and the yellow crown. He breathes, and his head lowers toward the chosen word.

The words are plain Georgia on the left: Plaag, then Play, The Nest, Settings, Quit. The chosen word is bone, the others grey. A small red claw cut (one stroke, then three) marks the chosen word.

**The pile turns and looks.**
- Each change of focus sends a ripple out from the menu, one step of delay for every 95 units of distance.
- Surface rats turn toward the words as lit peering, snarling or glaring heads with red eyes, and hold for 1 to 3.5 s.
- Rats inside the hill open red eyes instead.
- The three great rats in front light up.
- The Lead Rat hisses, opening his mouth for two drawings.

**Play: the wave.**
- The Lead Rat rears, mouth open, and every eye in the pile opens.
- In six drawings (0.5 s) the pile grows from the bottom right, tilts and leans over the menu until the screen is all ink.
- The run comes in behind it. `Transition.go(path, covered, colour)` skips its own cover and only plays the reveal, starting from the same ink.

**The Nest.** This is the one hook, `open_nest()` in `scripts/ui/title.gd`. It opens `res://scenes/nest.tscn` when that scene exists. Otherwise it opens `res://scenes/modes/endless/meta.tscn`, the between-runs Perk screen.

**The ESC menu (Endless).** The file is `scripts/ui/menus/gnaw_menu.gd`.
- Opening: the street freezes. In six drawings (0.5 s), five carved heads gnaw it away from the left until a black half remains, at least 660 units wide.
- The edge is a row of uneven bites with a torn bone lip. The heads keep chewing at the edge, worrying at it at 12 a second and spitting scraps back into the dark.
- Entries on the black: Resume, Settings, End the run, Quit.
- Beside them: the Death Toll, the Chain (the longest this run) and the time.
- Below: every Perk held, as its own woodcut leaf, printed on the worker pool. The leaves shrink when there are too many to fit.
- The hidden lean is never read or shown.
- End the run and Quit ask for a second press: the word turns red and gets a "?". End the run calls the Lead Rat's `_die()`, so the run ends as it always does (results, then the Bones). Quit goes to the title, and the run is lost, as before.
- Resume pushes the half back in four drawings (0.33 s), and then the street runs again.

**Look rules.**
- The over-the-top part is all in the pictures. The type is plain Georgia.
- No glows, blur, gradients, drop shadows, boxes or taglines.
- The only words are the entry names and three small labels.

**Behaviour.**
- Everything that moves steps at 12 fps.
- Reduced motion:
  - All drawings hold.
  - Looks and eyes change at once, with no ripple.
  - Play is a 0.3 s fade to ink.
  - The ESC half is there at once, and Resume removes it at once.
- Effects reduced: half the rats and no idle eyes.
- Keys, pad and mouse:
  - Each menu is a column of invisible Buttons with explicit up and down neighbours, working with `ui_*` actions and the pad.
  - Hovering moves the focus; a click chooses.
  - On the title, cancel moves the focus to Quit.
  - On the ESC menu, `pause` or cancel backs out one level: settings, then an armed word, then the menu itself.
- No animation holds input more than 0.5 s. The title's words take input from its first frame. The ESC entries take focus at once. The wave is 0.5 s and the push-back 0.33 s.
- `playgame.bat` still launches `title.tscn` as the main scene.

## Numbers

All runs were rendered on the hidden desktop through `tests/run_tests.ps1`.

| | 1280x720 | 1920x1080 | 3440x1440 |
|---|---|---|---|
| Title frame, average / p95 (ms) | 5.99 / 6.18 | 5.99 / 6.41 | 6.00 / 6.13 |
| Heap drawing, 2600 rats, p50 / worst (ms, once per 12 fps drawing) | 3.48 / 4.25 | 3.48 / 3.69 | 3.48 / 3.63 |
| Title art printed on the pool (ms) | 76 | 133 | 258 |
| ESC open, measured with the film's pauses (ms) | 499 | 489 | 566 |

- The frame times are the cap of the hidden desktop, not the cost of the title.
- The heap is one atlas, so one batch. In reduced motion the heap drawing is 2.7 ms.
- The wave is six drawings, 0.50 s.
- `--endless-check --seed=43` passes.

## Films

`--endless-probe --menu-film=title|esc[,reduced]` (hook in `scripts/modes/endless/probe.gd`, film in `scripts/ui/menus/menu_film.gd`). The ESC film poses a run (eleven Perks granted, Death Toll 1349, Chain 23, 12:34) so the half has something to show. The finals are here:

- `sheet_title_play_wave_1920x1080.jpg`
- `sheet_title_rest_and_focus_1920x1080.jpg`
- `sheet_esc_open_rest_resume_1920x1080.jpg`
- Single frames at 1280x720, 1920x1080 and 3440x1440, plus reduced motion (`r_*`).

## Hooks in other files

- `scripts/ui/hud.gd`: `_pause` is untyped. In Endless the HUD builds `menus/gnaw_menu.gd` instead of `PauseMenu`. That is 3 lines.
- `scripts/modes/endless/probe.gd`: the `--menu-film=` hook (8 lines). It starts the film once, on `/root`.
- `scripts/ui/transition.gd`: `go(path, covered := false, colour := UiKit.INK)`. Existing calls are unchanged.

## Not done

- Settings opens the existing parchment settings card, on the title and on the ESC half alike. There is no dark settings card yet.
- The Nest falls back to the Bones screen. That screen has only Play, with no way back to the title, until the Nest lane builds its scene.
- The films drive focus by code. Pad and mouse input were not filmed, and the film does not hover over the words.
- The ESC Quit pays no Bones, which is the same as the old pause.
- The effects-reduced title (1300 rats) was not filmed.

## Art needed

None for this lane. For later:
- A dark settings card to sit on the black.
- The Nest scene.
