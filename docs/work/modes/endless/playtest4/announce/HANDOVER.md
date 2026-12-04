# Boss announcements: handover

Branch `playtest4-announce`, on `playtest4-art-bosses` (7f8b810) and `playtest4-art-church` (c7eafdf), both merged at the end.

## What there is

Eight full-page announcements in `scripts/modes/endless/announce/`, one file a boss. `announcer.gd` queues and plays them, `cutter.gd` is the knife, `film.gd` the opt-in film.

| Boss | Comes | Tells | Leaves |
|---|---|---|---|
| Rat-catcher | the jaws of his trap shut over the street | five lanterns, a rat under each, go out; he leans in with the last; the trap snaps | torn apart along the teeth |
| Plague Doctor | his cape closes from both sides | the sun in it dwindles to the windows in his glasses, which go out; a drop falls from the beak | the cape opens |
| Executioner | the block falls | the axe goes up, one inverted drawing, and the page is in two, the name with it | the halves fall apart |
| Piper | five staves slide in from alternate sides | rats dance on a bright field, then every head turns | the staves slide off again |
| Reliquary | black earth with bones standing in it rises | ribs shut, light, fingers, open: the saint's jaw drops and a hand comes out | nine petals fold back |
| Inquisitor | a portcullis | a burning cross falls, four chains go taut, he stands up in front of it, eyes last | chains yank the quarters out |
| Bell of Saint Roch | the page grows out of a point, in rings | tolls far, tolls near in white, then the mouth faces you and the clapper breaks the page | twelve shards tumble |
| Archangel | two lids shut over the street | six wings unfold pair by pair, sixteen eyes open, slowly then fast, the great one last; it weeps green | the page opens as an eye does |

Every drawing is triangles in page units, cut by a thread at 12 a second ahead of the clock and shown through one multisampled transparent viewport at the window's own pixels. The name is the picker's cut lettering. Inks are black, white and the player's own enemy ink, asked for as the plate is cut.

## Rules

- A hunter's plate comes when it is in view (`presented`); a Church boss's when it is in sight, or after 6 s.
- It waits for a hand, an Awakening (playing or due), a rite being paid, a Church page, a pause. An Awakening due while it plays waits for it. While it plays no hand, Church page or Awakening opens.
- The tree is paused. Any key, mouse button or pad button ends it after 0.35 s: the drawing on the page is torn where it stands. After it the Lead Rat cannot be hurt for 0.6 s.
- "Skip next time" in the upper right corner: X, pad Y or the mouse. It sets `Settings.boss_announcements` (saved; on by default), which is also the row "Boss announcements". Off, the old cards play as before: the slab at the edge, the Church's block, and the Archangel's own whole plate, which was its card.
- Reduced motion: one print for 2.4 s and then a cut.
- Headless and `--endless-check` never see one. Boss health, schedules and the Archangel's Judgement mapping are untouched.

## Checks

RESULTS

## Visual rounds

`src/preview.py` runs the same plate files without the engine (`python -B preview.py <kind> <times|strip|still> <width> out.png <scale>`). Rounds looked at, by review.md:

1. Outlined figures on black (Executioner, Rat-catcher): too much line. Redrawn as black masses against large cut light with no rim.
2. Cuts read as leaves, the Doctor's goggles and the Rat-catcher's mouth as a cartoon: cuts longer, mouth and pupils gone, the trap's blow drawn as wedges.
3. Dancing rats were outlined mice; the Reliquary a log cabin with a toy skull; the Inquisitor's flames grass and his hood an onion; the clapper a skull badge. All redrawn.
4. In the engine: the mark collided with long names (moved to the upper corner), the eye's tear was a cross (fourteen slats), stray green splinters on the Executioner's name. The Doctor given what is left of the day behind him; the Archangel's halo, which broke up behind her wings, taken out.

## Weak spots

- The Doctor still has more white line in him than mass, and the Executioner's struck drawing is crowded on the right, where hood, arm and hands overlap.
- Two drawings (the Archangel's folded wings, the Piper's nearest rats) are close to lace at 720p.
- The Archangel's plate shows her great eye, not the hooded face she now has in the street; only the weeping is shared.
- The Reliquary's wide page (21:9) leaves the outer thirds to bones and rays.
- No sound was made for any of them.

Art needed: none.
