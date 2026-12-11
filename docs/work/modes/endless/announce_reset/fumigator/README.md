# The Fumigator, after the redesign (2026-12-11)

This is the first of the eleven bosses in the user's redesign pack. It is done on its own so the user can give feedback before the other ten are started. The sources are `docs/reference/woodcut/fumigator_portrait.webp` and `fumigator_sheet.webp`.

## What changed

| Part | File | How |
|---|---|---|
| The intro page | `scripts/modes/endless/announce/fumigator.gd`, `fumigator_print.gd` | The portrait is traced by `src/trace_fumigator.py` into cut layers: body, hand, the black of his fist, pot, vents, lid, lens and the clamp on his tank. Everything that moves is drawn again each drawing (see the rounds below). |
| The HUD head and stamp | `portraits.gd` HEADS, `woodcut.gd` STAMPS | `src/trace_head.py` traces the hood, lens, snout, hose and tank top. It leaves out the hand and the pot. The stamp is the head scaled down (ADR 0010). |
| The street figure | `scripts/modes/endless/bosses/fumigator_meshes.gd` (new), registered in `foundry.gd`; the Doctor stand-in is gone from `figure.gd` | He is cut in 3D to match the model sheet. A tall hood whose point folds back, sunk to the shoulders. One lens of the enemy's ink in a bone ring. A short canister snout with two bands and a cap with three holes. A hose runs from the snout through his left glove, over his shoulder, to an upright tank on his back with two bone straps. A long split coat with a belt and square buckle. Knee boots and bent knees. The lidded pot hangs from its handle in his right glove and smokes from the lid. From far off the pot turns to the enemy's ink. He has 23 drawings, up to about 4,000 triangles each (the budget is 6,000). |
| The pots he sets | `token_meshes.gd` "pot", `fumigator.gd` | The marks in the street are his own pot, no longer the Doctor's bottle. |

His drawings, by action:

- Walk: `walk0-3`.
- Entrance: `stand`, then `lift`/`lift1` (pot held up by his head, lens glints), then `bow0-2`.
- Pot throw (`mark_pot`): `swing`, `heave`, `throw`, `after`.
- `recover`: `bow0-2` (stooped, a fresh pot low).
- Ward: `ward0-1` (smoke banks round his boots).
- Exhausted: `spent0-1` (on one knee, the pot set by him).
- Hit: `flinch`.
- Death: `fall0-3`. The coat comes down round the tank, and the mask comes off last and lies looking up.

## Round 2: the user's notes on the first cut (2026-12-11)

The notes asked for green on the kettle and the tank, green for all the smoke he lets out, and an intro that moves as a drawing rather than the print pushed about.

- **Kettle:** a green ring at the lid seam and three green arched vents.
- **Tank:** a green stopper cap, a green gauge plate with ink level marks, and a green valve.
- **Smoke in the street:** green. This covers the pot's puffs, the Ward banks, and the drifting gas, which is a new "gas" token in `token_meshes.gd` that `fumigator.gd` drifts in place of the shared fume.
- **The intro page,** each drawing drawn again:
  - He rises in from below on a settling bounce.
  - His chest swells and empties with two breaths, and the hose swells along its length as he breathes.
  - The pot swings from his grip and its lid jumps three times. Its vents boil green.
  - He breathes out green from the snout's holes.
  - The heaps of smoke in the corners boil.
  - He draws the pot back and throws it at us. It turns over as it comes, streaming smoke, and bursts green over the page.

## Round 3: the smoke (2026-12-11)

The user saw the round 2 smoke as the S-shaped ribbons the chimneys once had, and asked for smoke that really billows and looks far better. It is now cut after the user's own billowing fires (`docs/reference/woodcut/shire_fires_by_the_user.png`), in green.

- **How a puff moves:** it is let go from where it rises. It climbs, drifts on the wind, swells, and boils as its bumps roll round it. In its last 0.4 s it breaks in two, and the two halves draw apart and dwindle.
- **The pot's column:** a puff every other drawing, each a little to the other side of the last, with a gout each time the lid jumps. It bends after the pot when he swings or lifts it.
- **His breath:** a puff a drawing from each snout hole in turn.
- **Lid spits:** a gout out from each end of the lid at each jump.
- **Corner heaps:** puffs well up out of the foot of the page and heap by the edges, kept off the name.
- **The throw and the burst:** billows stream back from the thrown pot, and the burst boils out billow on billow.
- **How a billow is cut:** an outline of five to seven bumps with a nick between each. The older billow lies over the younger, parted from the one under it by a crescent of black along its underside, as the light curls part the billows in the user's drawing. The greatest billows have an ink curl cut turning in over the top, or a sliver of bone lifted along it.
- **His fist** now has its black under its cuts, traced as `FIST`, so the smoke rising behind his hand stays behind it.
- **In the street:** the drifting gas, the Ward banks and the pot's puffs are cut the same way. Each puff is three billows, the greatest behind, with the crescents between them and a curl in the greatest.

## Round 4: grounded (2026-12-11)

The user approved the smoke, and asked that his body run off the bottom of the page with the name on top, so he no longer looks like a floating bust.

- **The bust:** the tracer now sets the bust's base line at 740, under the foot of the page (`GROUND_Y`), so his coat and the foot of the pot run off it. The base line stays hidden even at the top of his bounce.
- **The name:** it now comes in at the head of the page. Its first drawing is a little smaller than on the other pages, so it stays clear of the "Skip next time" box.
- **The corner heaps:** they no longer keep clear of a name at the foot of the page. They heap behind him.

## Checks (2026-12-11, seed 43, rounds 3 and 4)

- Intro film at 1920x1080, every drawing (round 4): PASS. First drawing 66 ms, 11,272 triangles, worst frame 17.6 ms. It plays 3.20 s.
- Intro film at 3440x1440 (round 4): PASS. First drawing 116 ms, worst frame 17.6 ms.
- The street checks below are from round 3. Round 4 touched only the intro page.
- Boss gallery (`--boss-gallery=fumigator --gallery-tag=fum4`, rendered): PASS. Every drawing cut and shown.
- Pits hunt film (`--area=pits --pits-hunt-film`, rendered): PASS. The pot mark, the smoke drift and the Ward II cloud all show.
- Pits hunt check (`--endless-check --area=pits --pits-hunt-check`): PASS, 30 checks, 0 failed.
- First round only: import PASS, card and bar film PASS. No new script file came after it, and the card and the bar were not changed.

## Stills

- `fumigator_intro_sheet.jpg`: the intro page at 0.75, 1.5, 1.58, 2.0, 2.33 and 2.75 s.
- `fumigator_smoke_drawings.jpg`: nine drawings in a row of the smoke rising off the pot, 1.58 s to 2.25 s.
- `fumigator_intro_3440.jpg`: the intro page at ultrawide.
- `film/new_fumigator_intro.mp4`: the intro, every drawing at 12 a second, picture only.
- `film/old_fumigator_intro.mp4`: his page before the redesign (the censer on chains), filmed from the last commit, for comparison.
- `film/old_bone_burner_intro.mp4`: the Bone-Burner's page as it stands, another boss in the old style.
- `fumigator_figure_sheet0-2.jpg`: every street drawing.
- `fumigator_street_smoke.jpg`: his drifting gas, and the Ward II cloud, in the street.
- `fumigator_figure_34m.jpg`: him in the street at the 34 m view (first round).
- `fumigator_card_and_stamp.jpg`: the boss card and the bar stamp (first round).
- `fumigator_hunt_ward_pots.jpg`: his pots and smoke in a Ward (first round, before the green).

## Open, for the user's eye

- At 2.4 s on the intro, the pot passes over his snout for one drawing as it leaves his hand.
- `fall0` and `flinch` throw both arms out wide. That is quick to read, but stiff.
- The bone cuts print grey in the close street view, as every hunter's do there. From 34 m out they print bone.
