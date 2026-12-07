# Death and Results: handover

Lane `death` (Opus, drawn and coded), cut from `horde` and merged with it again on
2026-12-07 (the cached street figures, the loading screen's settling). Decisions 13 and 14
of docs/plan/feel-and-telling.md.

## What changed

**The death** (`scripts/modes/endless/death_plate.gd`, drawn anew; `plates.gd` runs it).
At twelve drawings a second from the blow, after the Maw King's 1.25 s collapse when he
is worn:

| Drawings | What happens |
|---|---|
| 0-1 | The blow, as before: black with the burst and a hitstop, then inverted. |
| 2-7 | The crown is knocked off the head and thrown at us, turning over once and growing to half the page; the street drains to black and bone (2-5). |
| 8 | It lands (jolt, chips, the floor of bone). The landing knocks the red stone out with a star of bone; from here the setting is an empty ink hollow with a chip at its lip. |
| 8-16 | The stone arcs once round, lands by the crown with its star and hops; the crown bounces, falls again and rocks still. |
| 14-24 | The scurry pours in from the left: a band of black longer than the page is wide, 12 % of the width a drawing. Leaders run on the street ahead of it, dark rats and red eyes inside it, the last ones in bone at its tail. The biggest rat, at the front, takes the stone in its jaws exactly where it lies (about drawing 19) and runs it off the right. |
| 24 | The street is covered. The Results open under the black. |
| 26-35 | The tail runs off the right, the Results are behind it, and they start counting at 3.0 s. |

Reduced motion: no blow, no shake and no scurry. The crown drops off the head to the floor
in 5 drawings and lies there, and the Results cut in at 1.1 s.

The run is over when the Lead Rat dies. While the death runs, `plates.gd` takes every input
event (`_input`, handled), so a key cannot skip it. The boss, landmark and chain plates are
cleared. An Awakening deferred in the frame the rat dies no longer comes up over the death
(`round.gd` `_awaken_plate` checks `has_ended()` inside the deferred call). The tree stays
paused, so picks, the Church page and announcements were already blocked by their own
`has_ended` or pause checks, and the check confirms it. The scurry is drawn on a `Scurry`
child of the plates at z 70, above the Results (z 60). The death now also runs headless,
with nothing drawn, so the checks wait on it the way the game does. It records the stages
it reaches (`plates.death_stages()`). The HUD awaits `plates.covered()`, opens the Results
`wiped` (held, no fade), then awaits `plates.done()` and calls `release()`. A win (the
Church's "End here") opens them with the old fade.

**The art** (`docs/work/menus/death/src/death.py` → `scripts/ui/menus/death_cuts.gd`, printed
through `MenuArt` with a new `death_` prefix):
- `death_run{kin}_{k}`: the loading ring's lean runner in its four gallop drawings and two
  kin, laid straight. They are cut, not outlined: a black mass, with the light lifted inside
  it as ribs, spine knobs, shoulder blade, haunch crest, sinews and a broken lit edge along the
  back. No rim runs round the outside, so on the street a runner reads as a black shape and
  inside the black only its cuts show.
- `death_carry{k}`: kin 0 with its jaws shut on the stone.
- `death_stone`, `death_stone_lit`: the loose stone at the carrier's size, plain and struck
  with its star.
- `death_mark_colony`: the HUD's Colony rat turned onto the black page, bone with a red eye.
- `death_crown.gd`: a shorter throw (2 drawings on the head, 6 in the air, one turn, a peak of
  0.5 of the page, landing at 0.34). A drawing marks its setting `empty` and reports where the
  stone sits (`stone`).

**The Results** (`scripts/ui/results_panel.gd`, rewritten). A black page with four rows, each
a cut mark and a number in the woodcut's plain bone digits:
- time: `mark_glass`
- Death Toll: `mark_toll`
- Colony at its height: `death_mark_colony`, showing `peak_colony`, the most adults and pups
  the director counted on any frame of the run
- Bones banked: the Nest's `i_bonemark`, showing `result.bones` after greed and curse,
  which is the figure `Run.finish_round` banks

The rows count up one after another, 0.5 s each and slowing into the number. Each settles
with a punch and a small knock (a cut sound, -16 dB, lower in pitch for a best). A row that
beats its kept best gets the red stone struck beside it with its star, plus the grey word
"best". A win shows the run's name above the rows; a death shows no title. Continue is
centred with the red claw: the first press skips the tally, the next banks the run and opens
the Nest as before. The dev line "R restarts the Run" is unchanged. The marks are printed as
soon as the page has a size, so they are ready for the cut-in.

**Bests** (`scripts/game/run.gd`): `Run.bests` {time (whole seconds), toll, colony, bones} is
saved as `[run] bests`, apart from `mode_progress`, whose keys the Nest reads as ranks.
`record_bests(values)` keeps the higher value and returns the keys whose kept best was beaten.
The first value kept for a key is stored quietly, so a first run, or a save from before this
change, marks nothing. The Results call it when they open. GLOSSARY: new term **Best**; the
**Run** entry says Bests last between Runs. The code uses `toll`, not "kills", as the glossary
asks. `docs/guidance/woodcut-animation.md` has a new "Lead Rat dies" row.

## Frames to look at first (docs/work/menus/death/films/)
1. `sheet_3440.jpg`: the whole death at 3440x1440, one drawing a frame, then the Results
   counting.
2. `3440/death_019_stone_taken_3440x1440.jpg`: the scurry's front over the street, and the
   carrier taking the stone where it lay.
3. `3440/death_008_crown_lands_stone_out_3440x1440.jpg` and `death_011_stone_arc_...`: the
   landing, the empty setting, the stone in the air.
4. `3440/death_028_results_wiped_in_3440x1440.jpg`: the tail running off the Results.
5. `3440/death_082_results_3440x1440.jpg` and `1920/death_130_results_1920x1080.jpg`: the
   page at rest, with two bests marked.
6. `sheet_reduced.jpg` (the reduced death and the cut-in) and `sheet_maw.jpg` (the Maw King's
   collapse first).

Film them again with
`./tests/run_tests.ps1 -Check endless -Rendered -Resolution 3440x1440 -Arguments @('--endless-probe','--death-film','--seed=43')`
(`--death-film=maw` wears the Glutton; add `--reduce-motion` for the reduced death). The
film runs the Lead Rat on the bot for 8 s with a Colony of about 50, sets bests that the time
and the Colony beat, kills the rat, and prints `DEATH_FILM ok=... stages=... values=... beaten=...`.

## Checks
The Endless flow's Results check (`check_flow.gd`) now checks:
- the death's stages in order up to `covered` when the Results open, with the Results held
  and not counting;
- an Enter pushed during the reveal does nothing;
- the death ends `clear` and nothing moved during it: the street stayed paused, and no pick,
  Church page, Awakening, arrival or ESC menu came up;
- the Results count once the scurry has gone;
- the four values equal the run's own;
- the time and Colony bests are beaten and marked, the Death Toll and Bones bests are left
  alone;
- a lower score changes nothing;
- a first run records its numbers quietly;
- the bests survive a save reload.

Results at the last commit:
- Endless check, seed 43: 189 checks, 0 failed (the runner says FAIL only for the known
  `Parameter "material" is null` noise, 6 of them).
- Endless check, seed 57: 189 checks, 0 failed (3 of the same noise). An earlier run had one unrelated failure,
  "Evolutions: Black Lightning leaps…"; it passed on the rerun.
- Quick suite (`run_checks`): PASS.
- Import: PASS.

## What is weak
- **Cutting cost.** On a worker when the street starts, the plate now prints the scurry's 12
  runner drawings, two stones and the eyes as well as the crown. That takes 2.0 s of worker
  time and 27 MB of textures at 1080, and 2.7 s and 46 MB at 1440 (`cut_ms`, `cut_mb` in the
  film line). It runs alongside the street's own threaded build.
- **The stone is small** next to the crown at rest (about a twentieth of the page high). It is
  printed at the carrier's mouth size so the snatch matches. It reads in the frames but does
  not stand out.
- **The carrier is softened slightly before the snatch.** Until it takes the stone it uses the
  common run drawings, printed at 0.34 of the page and drawn at 0.38.
- **The knock is unheard.** Every test run uses the dummy audio driver, so its volume and
  pitch are guesses.
- **The Results no longer show** Pestilence earned, the wallet, the Perks held, the houses
  fallen or the other old rows; the brief asked for four. `round.gd` `configure_results`
  still fills `info.rows`, and `_fill_perk_summary` still looks for Labels. Neither is read
  any more (the second was already dead, since the page has been drawn and not built from
  Labels).
- **The scurry has a fixed lay** (seeded): the same rats run in the same places every death.
- **Nothing is left undrawn**: every mark and drawing in this lane is cut. The word "best" is
  the page's plain type.
