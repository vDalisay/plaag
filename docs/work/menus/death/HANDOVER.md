# Death and Results: handover

Lane `dread` (Opus, drawn and coded), cut from `horde` on 2026-12-08. It pushes the `death`
lane's end screen (decisions 13 and 14 of docs/plan/feel-and-telling.md) further: the user
asked for it "a bit more horrifying and over the top". Everything the `death` lane kept
still holds: the crown falls, the stone pops out, the scurry crosses left to right and
carries the stone off, then wipes in the Results. The Results count time, Death Toll,
Colony at its height and Bones, with bests. Nothing moves in the run while the death plays,
and the ways out to the Nest and the title are unchanged.

## What changed

**The death** (`scripts/modes/endless/death_plate.gd`, rewritten; `plates.gd` runs it). Drawn
at twelve drawings a second from the blow, after the Maw King's 1.25 s collapse when he is
worn:

| Drawings | What happens |
|---|---|
| 0 | The one hard frame. The page is struck black and the Lead Rat is torn open in the middle of it, grown large (`death_torn`). His blood is thrown across the page in five great flat red cuts (`death_spat0-2`), laid under him so his body still reads. The world is held hard: a 0.36 s hitstop and a shake. |
| 1-3 | The street comes back under the blood. The torn body is flung up and turns, and the crown is knocked off his head and thrown at us (`death_crown.gd`). The street drains to a print. |
| 4 | He comes down on his back with a jolt (`death_body0/1`). He kicks at 5, 7, 9 and 12. |
| 8 | The crown lands to the left of him with the jolt, the chips and the floor of bone. The landing knocks the stone out; it arcs and hops. |
| 10- | The scurry. A loose pack of 20 rats of three kin and many sizes runs in from the left ahead of the black band (46 rats inside it, 12 in bone at its tail). It moves 11 % of the width a drawing. Two huge rats run past near the glass (from 12 and 15), and from 17 one great maw (`death_maw0-2`) runs across the screen, near the camera, jaws wide, with teeth and red mouth. |
| about 16 | The front reaches the body. The pack runs over it, and the body is shown picked open (`death_gnawed`). Two rats stay on it, feeding (`death_feed{kin}_{k}`). |
| about 17-21 | Three rats rear up over the stone and fight for it, forepaws out and jaws open (`death_rear0-2`), for four drawings. Then the carrier gets it away in its teeth (`death_carry0-3`) and runs it off the right. |
| 25 | The street is covered and the Results open under the black (`covered()`). The black fills with 84 pairs of eyes that open between 17 and 27 (`death_eyes0-2`). |
| 26-39 | The tail runs off the right, the Results are behind it, and they start counting at 3.3 s. |

**Skip.** Any key, button or click from 1 s after the blow skips straight to the Results
(`death_plate.skip()`, stage `skipped`, then `covered` and `clear`). `plates.gd` still takes
every input event while the death runs. A press in the first second does nothing. The key
that skipped is swallowed until it is released (`_skip_held`), so it cannot also skip the
tally.

**Reduced motion.** Only holds: no hitstop, no shake, no scurry. The blow (the torn body in
its blood on black) is held for 6 drawings. Then come the picked body in the dirt with the
crown lying by it, and the Results cut in at about 1.2 s.

**The art** (`docs/work/menus/death/src/death.py` → `scripts/ui/menus/death_cuts.gd`, about
1.2 MB, printed through `MenuArt` with the `death_` prefix). Every figure is cut the way
the cards are: a black mass with the light lifted inside it, red only for blood, eyes,
mouths and the stone. Every figure was cropped and checked at full 3440x1440.
- `death_run{kin}_{k}`: three kin of runner in four gallop drawings each. Their legs are
  joined and their paws planted on the ground line, and the lit edges are chosen by the
  bone's normal (`limb_light`).
- `death_carry0-3`: kin 0 with the stone in its jaws.
- `death_maw0-2`: a runner of the biggest kin in three gapes, wide open, showing teeth,
  gums and a tongue.
- `death_feed{0,1}_{0-3}`: a rat standing with its head down, tearing, in four drawings and
  two kin.
- `death_rear0-2`: rats reared up, forepaws out, jaws open.
- `death_torn`: the Lead Rat torn across the middle, the wound a lumpy tear with ribs showing.
- `death_body0/1`: on his back, kicking. `death_gnawed`: picked open. `death_bones`: the
  skeleton, with the ribs as C-curves, the spine, the pelvis, the leg bones and the skull.
- `death_spat0-2`: flat spatters, each a lump drawn out along its throw, with tongues and
  loose drops.
- `death_eyes0-2`: a furred brow with two red almond eyes, at three openings.
- `death_stone`, `death_stone_lit`, `death_mark_colony`: as before.

**The Results** (`scripts/ui/results_panel.gd`, rewritten). On the left is the aftermath,
cut large on the black: the skeleton in the dirt, the crown fallen by it (cut through
`Crown.floor_cut` on a worker) and two of the horde still feeding at 12 drawings a second
(held in reduced motion). On the right are the four rows, centred in that half. Their marks
are sized with the plate (84, 80, 136 and 110 units of 720), and the numbers use the plain
bone digits. Each number lands like a bite: the row jolts and a red spatter is cut behind
the number, with the knock. A row that beats its best is clawed across with three red
gouges (`MenuArt.gash`), and the one word "best" is set in bone. There are no boxes, glows
or gradients, and no grey dimming. Continue and the bests (`Run.record_bests`) are unchanged.

## Frames to look at first (docs/work/menus/death/films/)
1. `before_after.jpg`: four moments, the old death above and the new below: the blow, the
   scurry over him, covered, the Results.
2. `3440/death_000_blow_3440x1440.jpg`: the hard frame, the torn body in its blood.
3. `3440/death_017_pack_tears_into_him_3440x1440.jpg` and
   `death_019_fight_for_the_stone_3440x1440.jpg`: the pack over the body, the feeders, and the
   three reared over the stone.
4. `3440/death_022_maw_passes_3440x1440.jpg`: the maw across the screen.
5. `3440/death_027_covered_eyes_3440x1440.jpg`: the cover full of eyes.
6. `3440/death_074_results_3440x1440.jpg` and `1920/death_117_results_1920x1080.jpg`: the
   aftermath plate and the rows at rest, with two bests clawed.
7. `sheet_3440.jpg`, `sheet_1920.jpg`, `sheet_reduced.jpg` and `sheet_maw.jpg`: the whole
   death, one drawing a frame, then the Results counting. The other frames in `3440/` are
   `002_torn_flung`, `004_down_on_his_back`, `008_crown_lands_stone_out`, `014_pack_pours_in`
   and `033_results_wiped_in`.

Film them again with
`./tests/run_tests.ps1 -Check endless -Rendered -Resolution 3440x1440 -Arguments @('--endless-probe','--death-film','--seed=43')`.
`--death-film=maw` wears the Glutton, and `--reduce-motion` films the reduced death. The film
steps the plate one drawing a frame and prints `DEATH_FILM ok=... stages=... results_from=...
scurry_gone=... cut_ms=... cut_mb=...`. It writes `death_NNN.jpg` and `death_sheet.jpg` into
its run folder.

## Checks
The Endless flow's Results check (`check_flow.gd`) now checks:
- the stages in order up to `covered` when the Results open (`blow`, `torn`,
  `crown_landed`, `stone_out`, `scurry`, `gnawed`, `fight`, `stone_taken`, `covered`), with
  the Results held and not counting;
- that an Enter pushed in the first second does nothing;
- that a second Enter skips the death to the Results (`skipped`, then `clear`, within
  0.25 s), with the world held: no hand, Church page or Awakening;
- that the Results then count, and the key that skipped reached nothing on them;
- the values, the bests and the save, as before.

Results at the last commit:
- Endless check, seed 43: 196 checks, 0 failed. The runner says FAIL only for the known
  `Parameter "material" is null` noise.
- Endless check, seed 57: 196 checks, 0 failed. The first run had one unrelated failure
  (Gnaws: "a stunned boss still gets the full pile"); it passed on the rerun.
- Quick suite: PASS, 136 checks, 0 failures.
- Films: `DEATH_FILM ok=true` at 3440 (results from 26, scurry gone by 40), 1920, reduced
  (results from 15) and maw.

## What is weak
- **Cutting cost.** The plate prints its pieces on a worker when the street starts. That
  takes about 4.2 s of worker time and 119 MB of textures at 3440x1440, and 2.6 s and 70 MB at
  1920x1080 (`cut_ms`, `cut_mb`). The maw and the two huge rats, printed near page height,
  are the first place to look for savings (not measured piece by piece).
- **The feeders read thin.** Their legs are slim and outline-like on black, and on the
  Results the right-hand feeder is mostly hidden behind the ribs.
- **The fighters read only at full size.** In the melee they are clear at 3440 but blur
  into the pack on the contact sheets.
- **The eyes repeat.** Eighty-four similar pairs can read as lace rather than as a crowd.
  The brow reads as a domino mask on paper (it is fine on black).
- **The Results crown lies upright**, not tipped.
- **Feeder and fighter anatomy** is sound and joined, but not as densely cut as the cards.
- **The maw film shows the hard frame twice**, because the film steps on after the collapse.
  In real time it is one drawing.
- **The horde branch's HUD gnaw ring** (the teeth ring) shows over the street in some
  frames. It is not from this lane, and this lane leaves it alone.
- **The knock is unheard.** Every test run uses the dummy audio driver.
- **The scurry has a fixed lay** (seeded), as before.
