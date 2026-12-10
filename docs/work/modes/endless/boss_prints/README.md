# Boss prints: what stands now, and a brief for a better print of each

The Plague Doctor was redone from the user's own drawing
(`docs/reference/woodcut/plague_doctor_by_the_user.webp`): one drawing gave the 3D
street figure, the HUD head and the stamp, and it reads far better than what was
cut before. This folder holds the same material for every other boss so that
another agent can make a print like that for each of them, one at a time.

## What is here

| File | What it shows |
|---|---|
| `<kind>_views.png` | The 3D street figure as it is cut now, in its walk: front, side (his left), back, then as the game's camera sees it (62 degrees down) in the walk and in one attack. Drawn by `.claude/skills/woodcut-art/preview.py` with the camera level for the first three. |
| `portrait_<kind>.jpg` | The card that announces him in the game, with his HUD head (`portraits.gd`), filmed by `--boss-bar-film`. |
| `portraits_all.jpg` | All eleven cards side by side. |

Five bosses have 3D figures of their own: the Rat-catcher, the Executioner, the
Piper, the Quarantine Master and the Net-Caster. So do the four Journeymen (the
master's apprentice, drawn at 0.8 of his size, late in a run). The other six (the
Bone-Burner, the Fumigator, the Gravedigger Captain, the Field-Burner, the Mother
of Cats, the Rat-Knotter) have only a head and a stamp. In the street they still
wear another boss's figure (`STAND_IN` in `figure.gd`), so their print is the
first drawing of them.

## The print to make, for every boss

Aim for one finished picture per boss of the kind the user drew for the Doctor:
a block print, not a sketch and not a painting.

- **Content.** One sheet with:
  - the figure full length from the front;
  - his left side;
  - his back;
  - a head-and-shoulders bust for the HUD.

  Everything in the same pose family and at the same scale, on a plain ground,
  nothing overlapping. A fifth figure in his signature attack if it fits.
- **Inks.** Four, flat, no gradients, no glow, no soft shadow, no texture laid
  over all of it:
  - black `#191512` for the mass;
  - bone `#f4e6c3` for every cut of light, never pure white;
  - the enemy teal `#1ab88f` for one or two things only: his weapon's edge, one
    badge, an eye;
  - red `#cc1c12` only for blood or a mouth, a spot or two.

  The Quarantine Master's flag is the one yellow in the game, and stays.
- **Cutting.** Big black masses with the light knifed out of them:
  - a few long slivers that follow one form, taper to nothing, are 3 to 8 times
    as long as wide, and are never in even rows;
  - one thin broken bone line round the outside, not an even sticker outline;
  - the black share of the figure 60 to 80 percent, bone 10 to 20.
- **Read.** It must read as a black silhouette at 40 px. One thing about him is
  huge and tells who he is (the Doctor's brim and hooked beak). The face stays in
  the dark: a hole, eyes or a glint, teeth. No cartoon eye, no smile, no nose and
  mouth drawn as lines. The figure bends 20 to 50 degrees off upright, with
  weight and a hem that meets the ground.
- **For the 3D model.** Every part has to be readable from above. The game looks
  down at 62 degrees, so the hat, the shoulders and whatever he carries are what
  is seen most. A side and a back are needed because he turns. Keep props no
  wider than about twice his shoulders.
- **The bar to clear.** The user's Doctor drawing, and the Perk cards and the
  Lead Rat portrait in the game. Rejected before: even outlines round every part,
  flat panels of colour, teal or red as the colour of a whole coat, symmetry
  about the middle, clean cartoon faces.
- **Hand back** a PNG of at least 2000 px on its long side, no lettering, no
  frame, plain background. The head is traced by
  `docs/work/modes/endless/announce_reset/doctor/src/trace_head.py` (the
  Doctor's), so its bust wants clear closed shapes in the four inks, not hatching.

Each brief below says who he is, what he must keep, and what is weak now.

---

## The Rat-catcher (`catcher`), the town

**Who:** a man lost under a heap of rat tails, stooped beneath a cage on his back
that is fuller than he is, nose to the ground like his dogs. He carries a long
pole with jaws at the end and walks with two dogs.

**Keep:**
- the cage on his back, bigger than his body, with rats' red eyes in it;
- the tails hanging off the brim of his hat like a fringe;
- the jaw-pole.

**Weak now:**
- The figure is a box (the cage) over a round shell, and from above the cage and
  the tail fringe make a pale ring that reads as a turtle.
- The bone is in even bars (the cage slats, the tails), not in cuts.
- The face is lost. The teal is spread over the boots, the pole and a slat.

**Ask for:**
- a man first, hunched hard;
- the cage as one black mass with only three or four bars of light;
- tails as a dense black fringe with a few bone slivers;
- teal only on the jaws of the pole;
- small red eyes in the cage.

## The Executioner (`executioner`), the town

**Who:** a headsman bowed under his own axe, his back rising over his hood like a
hill. When he strikes he throws all of that back after it.

**Keep:**
- the black pointed hood with two eye holes;
- the bone apron with one red stain;
- the huge axe with a teal edge;
- the hump.

**Weak now:**
- The best of the five as a silhouette. The axe head is cut into a few even
  wedges that read as a stencil.
- The back is striped with even bone bars and a row of teal drops.
- The HUD head is a plain pointed triangle with a jagged mouth, too simple beside
  the cards.

**Ask for:**
- a hump that truly rises over the hood;
- the axe head as one black mass with a long bone sliver and the teal edge alone;
- the back as black with two long cuts, not stripes;
- a head with the hood's folds, shoulders sunk to the ears, eyes in the dark.

## The Piper (`piper`), the town

**Who:** one long bent line from toe to the bell of his pipe, half black and half
bone like a harlequin, a feather longer than he is. He never has both feet on
the street; he dances.

**Keep:**
- the huge curved feather;
- the long pipe with its flared bell;
- the half-and-half suit;
- the dancing line.

**Weak now:**
- Thin and busy: diamonds, stripes on the hose and teal bands make him a toy.
- The bell is a big teal disc, the most visible thing about him.
- From above the feather and the pipe cross into a tangle.

**Ask for:**
- a strong S-curve of black from foot to feather;
- the bone half cut in long shapes, not diamonds;
- the feather bone with a black quill line;
- the bell black, with a teal rim only;
- one leg high.

## The Quarantine Master (`quarantine_master`), the Harbour

**Who:** the harbour's officer of health, a big man made bigger by his coat,
strutting chest first with his knees high. He has:
- a powdered face in a great periwig;
- white bands at his throat;
- a heavy chain of office with the harbour's padlock;
- gaoler's keys;
- a black tricorn as wide as his shoulders;
- a staff taller than he is with the yellow quarantine flag.

**Keep:**
- the tricorn, the wig curls, the padlock (teal), the flag (yellow);
- the strut.

**Weak now:**
- He reads well. The wig and face are a big pale patch that sits flat, and the
  coat is plain black with few cuts.
- He stands upright with no line of action.
- The HUD head is symmetric and stiff: the curls are even rows of circles.

**Ask for:**
- the chest thrown forward, the head back, one knee high;
- the wig as heavy curls of three sizes, with black between;
- long cuts down the coat's skirts;
- a bust turned three-quarters, the jaw jutting, the curls uneven.

## The Net-Caster (`net_caster`), the Harbour

**Who:** a fisherman hunched and heavy in black oilskins that shine wet, legs
wide in sea boots, rolling as a deck rolls. He has:
- a bushy beard over his chest;
- a great rope net with lead on its hem, swinging from his fist;
- a sou'wester whose flap runs down his back;
- a coil of haul rope on his arm;
- a ring of pale corks on his shoulder.

**Keep:**
- the beard;
- the net with its teal leads;
- the cork ring;
- the sou'wester.

**Weak now:**
- The cork ring is a chain of big pale blocks, the loudest thing on him from
  above.
- The net is an even bone grid over black.
- The beard is a pale comb. The oilskin shows no wet light.

**Ask for:**
- one or two long bent bone streaks on the oilskin for the wet;
- a beard of tapering bone slivers;
- the net as a black sag with a few bone cords, the knots and leads small;
- corks smaller and fewer;
- the rolling stance, legs wide.

## The Bone-Burner (`bone_burner`), the Pits (stand-in figure: the Rat-catcher)

**Who:** a figure behind a grated mask with a burning torch of teal fire, bones
in his hand.

**Keep:**
- the grated visor;
- the teal flame (fire is red elsewhere; for an enemy it is his ink);
- the bones.

**Ask for:**
- his whole figure, never drawn yet: a body that tells him from the Rat-catcher
  whose figure he borrows;
- a bellows or a bone basket on his back, a long apron scorched at the hem;
- the torch held high as his signature.

## The Fumigator (`fumigator`), the Pits (stand-in figure: the Plague Doctor)

**Who:** a gas-mask head with one round teal eye and a hose and canister.

**Keep:**
- the round single eye;
- the hose;
- the hooded mask.

**Ask for:**
- a full figure: a tank on his back and the hose to a nozzle in his fists, smoke
  as black curls with one bone cut;
- a different shape from the Doctor's (no brim, a tall hood), since he wears the
  Doctor's figure now.

## The Gravedigger Captain (`gravedigger_captain`), the Pits (stand-in figure: the Executioner)

**Who:** an old soldier in a helmet with a curled moustache and beard, a spade
with a teal blade on his shoulder.

**Keep:**
- the helmet, the moustache, the spade.

**Weak now:**
- The head is pale all over (white helmet, pale face) with little black, the
  weakest of the cards.

**Ask for:**
- a black helmet with a bone rim;
- the face in shadow, only the moustache cut in bone;
- a full figure: broad, a greatcoat, a lantern or a bell at the belt, the spade
  as his weapon.

## The Field-Burner (`field_burner`), the Countryside (stand-in figure: the Executioner)

**Who:** a farmer in a wide-brimmed hat with a torch of teal fire raised.

**Keep:**
- the brimmed hat and the raised torch.

**Ask for:**
- a full figure: a smock, a scythe or a pitchfork, a sack of straw;
- the torch as his signature;
- the brim as the huge shape;
- the body lean and stooped.

## The Mother of Cats (`mother_of_cats`), the Countryside (stand-in figure: the Plague Doctor)

**Who:** a hooded old woman with a cat on her shoulder whose teal eyes are the
only light.

**Keep:**
- the hood, the cat, the teal cat eyes.

**Weak now:**
- The head is a plain hooded profile with almost no cuts.

**Ask for:**
- a full figure: a shawl to the ground and a basket;
- cats about her hem and one on her shoulder, each a black shape with two teal
  eyes;
- bent with age, a stick;
- the hood's folds cut in long slivers.

## The Rat-Knotter (`rat_knotter`), the Countryside (stand-in figure: the Rat-catcher)

**Who:** a man in a cap holding up a knot of rats tied by their tails (a rat
king).

**Keep:**
- the raised knot of rats as his signature;
- the cap.

**Ask for:**
- a full figure: rope coiled over his shoulder, a pole with knotted rats hung
  from it;
- the knot big and readable (black bodies, bone tails, red eyes).

---

## The Journeymen (`*_journeyman`)

Each one is a lesser version of his master, drawn at 0.8 of his size and seen
late in a run. A print of each should share the master's signature in a smaller,
unfinished form, so they read as his apprentice. Their views are in
`<kind>_journeyman_views.png`.

- **The Rat-catcher's:** a lad in cast-off boots, a cap made of one rat, a short
  pole on his shoulder with a single rat hung from it, and one dog on a cord. No
  cage yet.
- **The Executioner's:** hooded like his master but not bowed. He carries the
  block on his shoulder and a short axe, and wears a clean apron.
- **The Piper's:** a boy in a black cloak too big for him, patched in bone and
  teal. He has a tin whistle and a quill stub in his cap for the feather he has
  not got.
- **The Doctor's:** a coat to the knee, a short hood, a leather half-mask with no
  beak yet, a short cane, and vials in a satchel.
