# Boss announcements: handover

Branch `playtest4-announce`, on `playtest4-art-bosses` (f94bc43) and `playtest4-art-church` (ff5e7a6), both merged at the end.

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

All on the hidden desktop through the runner, after the last merge unless said.

- `--endless-check`: PASS, 38 checks, 0 failed, as many as the base. It never shows an announcement.
- 1920x1080, all eight (`all-1920x1080.jpg`) and the flow (`flow.jpg`): 25 checks, all ok. On by default; behind an Awakening; an Awakening due waits for it; deaf at first; X, pad Y and the mouse tick it and it is stored; the next hunter and the next Church boss show only their cards; still off after loading, on again from Settings; a hand goes first; a real hunter sent by the spawner is announced and the street goes on.
- Played: 3.14-3.27 s each, worst frame 16.3-17.5 ms, first drawing 46-62 ms after arrival, at most 17.6k triangles.
- Before the last merge (the plates have not changed since): 3440x1440 (`all-3440x1440.jpg`), worst frame 17 ms but for one of 30 ms (Inquisitor, machine loaded by other lanes); 1280x720 (`all-1280x720.jpg`); reduced motion (`reduced-motion.jpg`), one print for 2.4 s and a cut.
- Cutting a whole plate costs its thread 56-502 ms, the worst single drawing 28 ms (Archangel).
- Not checked: a Church boss brought by the schedule in a whole night (the film calls `church.spawn`), and a real pad in the hand.

## Visual rounds

`src/preview.py` runs the same plate files without the engine (`python -B preview.py <kind> <times|strip|still> <width> out.png <scale>`). Rounds looked at, by review.md:

1. Outlined figures on black (Executioner, Rat-catcher): too much line. Redrawn as black masses against large cut light with no rim.
2. Cuts read as leaves, the Doctor's goggles and the Rat-catcher's mouth as a cartoon: cuts longer, mouth and pupils gone, the trap's blow drawn as wedges.
3. Dancing rats were outlined mice; the Reliquary a log cabin with a toy skull; the Inquisitor's flames grass and his hood an onion; the clapper a skull badge. All redrawn.
4. In the engine: the mark collided with long names (moved to the upper corner), the eye's tear was a cross (fourteen slats), stray green splinters on the Executioner's name. The Doctor given what is left of the day behind him; the Archangel's halo, which broke up behind her wings, taken out.

## Weak spots

- The Doctor still has more white line in him than mass, and the Executioner's struck drawing is crowded on the right, where hood, arm and hands overlap.
- Two drawings (the Archangel's folded wings, the Piper's nearest rats) are close to lace at 720p.
- The Archangel's plate shows her great eye, not the bare weeping face she now has in the street and on her card; the eyed white wings, the green and the tears are shared.
- The Reliquary's wide page (21:9) leaves the outer thirds to bones and rays.
- No sound was made for any of them.

Art needed: none.
