# Contrast and pressure

Plan of 2026-12-06. The user studied two games:
- **20 Minutes Till Dawn**, for contrast with a limited palette: enemies mostly grey, white and black; red for the UI, boss details and encirclements; bosses with distinct shapes.
- **Be My Horde**, for pressure and growth: an enrage meter, a swarm that visibly changes, gradual enemy turnover, timed squads and encirclements, a long patterned end boss with a big bar, convenience upgrades, new-type announcements, and several areas.

The decisions below were settled with the user in one grilling session. The words are in GLOSSARY.md: **Rage**, **Breed**, **Area**, **Hue and Cry**, **Cordon**.

## Decisions

### Look
1. **Value ladder.** Done (docs/adr/0008). Eleven looks were filmed (docs/work/look/LOOK.md). The user chose lantern, now the default, with `--look=today` kept as a flag. Step 1 (the look, items 1-5) is done on the `look` branch; what still needs drawing is listed in LOOK.md under "Art needed".
2. **Red is the player's** (ADR 0005 stands). Red is kept on the HUD, the Colony's bites, blood, mouths and eyes, the Lead Rat's line and our Surge ring. It leaves the props (stalls, awnings, roofs, torch flames).
3. **Danger is the enemy's ink**, playing the part red plays in 20 Minutes Till Dawn: boss details, telegraphs, Cordon lines, elite outlines and boss bars. Ordinary townsfolk are grey, white and black, with no teal cloth.
4. **Bosses keep distinct silhouettes** with enemy-ink details. Review them in the look pass.

### Bosses
5. **The big boss bar** sits at the top, under the Blight tail. It shows the boss's name and drains, like Dark Souls: it empties as Infection rises. Each Ward is a layer, and when one empties the next shows beneath.
   - Every Exterminator, Church foe and Area end boss gets it.
6. **The end boss fight is sealed.** When the end boss lands (the Archangel, for the town), its square seals, and the Crowd and the clock stop.
   - It lasts 3 to 4 minutes over 3 or 4 layered phases.
   - Each phase has telegraphed attack patterns that make the player move, then a lull where the boss withdraws, so the Colony can rebuild.
   - Settled for the Archangel (2026-12-06):
     - **The seal:** its feathers drive into the street in a ring round the square, in the enemy ink. The lantern's pool narrows to the ring.
     - **The phases:** its three phases stand: I, the sword sweeps and the feathers; II, the burning wheel and the judgement that whitens the page; III, the halo breaks and it does all of that faster. A fourth follows, **the Last Light**: it rises above the page, its eyes sweep beams the swarm must keep out of, and it calls the Church's dead back. Then it falls for good.
     - **The lulls:** it rises out of reach for about 10 s while pilgrims and penitents flee across the ring. They are food to rebuild the Colony and fill Rage.
     - **The start:** it comes on the clock at 15:00, announced like a Hue and Cry.
     - **Its patterns are its eyes and feathers** (2026-12-07). Closed eyes are cut into the street and open after a delay to burn what stands on them, scattered round the Lead Rat, opening in lines, or a field with one closed lane. Feathers fly in fans off the screen, are driven in a cross whose arms run off every edge, and are called back, cutting on the way. The sword, wheel, judgement and halo are made of the same where they can be.

### Pressure
7. **Turnover (updated by ADR 0017).** Each new hostile kind is announced by a **Hue and Cry** of it charging the Lead Rat, with its toast. The Colony's weight can call one Tier early. Older kinds still thin out over a minute on their original schedule, so an early Tier can overlap the usual three. The kill rate still sets the size of the Crowd. Each Band spends its own blows according to its Tier and the followers in contact with it.
8. **Timed events.**
   - A **Hue and Cry** comes about every 90 s, often of the newest kind.
   - A **Cordon** comes about every 3 min: the Watch or a torch mob rings the Lead Rat and closes in, its line in the enemy ink, until the Colony bites through.
   - Both scale with Vigilance.
9. **Area length.** An Area lasts about 15 minutes before its end boss (the Archangel is at about 12 today). The Church's hours stretch to match.

### The Colony
10. **Rage** has its own key and its own meter. It fills from kills and Bites. With at least a third, the player enrages the Colony: until the meter burns out, every Adult Bites harder and runs faster, the Colony's eyes and cuts print red, and it has its own sound. Surge stays free, so nothing that hangs on it changes.
11. **Breeds come from Perks.** Each Breed's share of births grows with its stacks, so the swarm visibly changes with the build. The first four:
    - **Bloaters**: burst when they die, hurting the people round them.
    - **Plague-bearers**: their Bites leave a cloud of Infection.
    - **Sewer Brutes**: big and slow; they take several blows and knock people down.
    - **Runners**: fast; they dart ahead and drag people down.
    - Settled 2026-12-07:
      - **Archetypes:** Bloaters are Carrion, Plague-bearers Contagion, Sewer Brutes Glutton and Runners Frenzy, so every build path has a Breed.
      - **Share:** each stack takes 15% of births, with no floor, up to 7 stacks: one Breed can take every birth. Breeds taken together share births in proportion.
      - **Evolutions:** each Breed's Perk, fully stacked, awakens an Evolution with a partner from its Archetype:
        - **The Swollen Dead** (Bloaters with Rain of Bodies): a Bloater's burst throws the dead it kills, and each body bursts again where it lands, so one pop can run down a street as a chain.
        - **Black Fog** (Plague-bearers with Miasma): their clouds join into one fog that follows the swarm, and anyone inside it sickens. It must not hide the street. It is drawn as sparse diagonal hatching in the ink, like a woodcut's shading, with a soft cut edge. It thins to nothing round the Lead Rat and the swarm, so the fog reads at the edges of the pool.
        - **Sewer Kings** (Sewer Brutes with Royal Table): Brutes Feed on bodies and grow with each one, up to great rats that knock whole bands flat.
        - **Black Lightning** (Runners with Red Heels): every few kills the Runners leap as one, in a zigzag bolt from person to person across the whole screen, with dozens of light bites in a second. The faster the Lead Rat runs, the more often it fires and the farther it reaches. The Runner build is low damage and high speed.
        - None of them pairs into an Abomination until they have been played.
      - **Names:** each Perk is called by its Breed's own name, so the card teaches the Breed.
      - **Look:** each Breed has its own silhouette, plus a small cut mark (a bone notch, a sore) so it reads in a packed swarm. Same inks as the plain rats; red stays the player's.
12. **Nest conveniences**, with cheap first ranks:
    - **Build odds**: a fourth card in each hand, a lock to keep one card into the next hand, and a starting lean toward a chosen Archetype.
    - **Rage**: start with some, fill it faster, burn it slower.
    - **Head start**: more rats at the start and a quicker first hand.
    - **Fewer chores**: Feed without stopping, Rage that can fire itself when full, and Bones and Finds that fly to the Lead Rat.

### Areas
13. **The Areas run on a fixed road:** the town, then the Harbour, the Plague Pits, the Countryside and the Abbey. Beating an Area's end boss offers "End here" or "Walk on" to the next. Each Area has its own ground, buildings, townsfolk and end boss, and is harder than the last.
14. **One end boss per Area; the Archangel ends the road** (settled 2026-12-07, after Risk of Rain 1's final boss). The Abbey moved to the end of the road for it. The town gets an end boss of its own, chosen with the Areas step.
    - **The end bosses are the Church's.** The Reliquary, the Inquisitor and the Bell of Saint Roch become three of the four Areas' end bosses, each rebuilt as a sealed fight in phases like the Archangel's. The fourth is new: an angel of one of the orders of angels. All of them are designed now, not when their Area's turn comes.
    - **The roster** (settled 2026-12-07):

      | Area | End boss | Wards | Fight |
      |------|----------|-------|-------|
      | Town | the Reliquary, carried through its streets | 2 | about 2 min |
      | Harbour | the Bell of Saint Roch, its rings running out over the water | 2 | about 2.5 min |
      | Plague Pits | the Inquisitor among the pyres | 3 | about 3 min |
      | Countryside | the **Cherub**, guarding the road to the Abbey | 3 | about 3 min |
      | Abbey | the Archangel | 4 and the Last Light | 3 to 4 min |

    - **The Cherub** is the new one: four faces on one neck (a man, a lion, an ox, an eagle), four wings and a flaming sword that turns every way, as at Eden's gate. Each face that turns to the swarm brings its own pattern. It shares nothing with the Archangel's six wings, wheel of eyes and sword sweeps.
    - **Each end boss seals its square with its own kit**, in the enemy ink: the Reliquary's escort and candles, the Inquisitor's stakes, the Bell's penitents chained hand to hand, the Cherub's ring of flame. The Archangel keeps its feathers.
    - **Every pattern is made of the boss itself** (the user, 2026-12-07): its body and its kit, never a plain shape of light. The Archangel opens eyes in the street that burn after a delay and throws and drives its feathers; the Reliquary burns with its relic and candles; the Bell rings; the Inquisitor burns crosses and throws chains; the Cherub's faces each bring their own.
    - **The Colony shields its Lead Rat** (settled 2026-12-07, after the Archangel's bot runs showed a 60-rat Colony beating it). In an end boss's fight, a blow that catches the Lead Rat is taken first by the rats packed round him. A big swarm is armour; a small one leaves him bare.
    - **Every end boss fights like the Archangel:** each Ward sets a task while its patterns make the swarm move; when the task is done it stands exhausted and can be bitten; then a lull of about 10 s sends its own flock fleeing across the ring as food. Earlier bosses' patterns reach the edge of their seal; only the Archangel's run off the screen.
15. **The end bosses' fights** (settled 2026-12-07). Numbers are tuned by bot runs when each is built.
    - **The Reliquary** (town, 2 Wards).
      - Ward I, *the Procession:* it is carried round the ring; it stops, its doors open and three arms of light turn out to the seal. Task: bite the four bearers, and it falls on its side.
      - Lull: the pilgrims who walk behind relics flee across.
      - Ward II, *the Relic bared:* set down, the saint's bones rise and burn; five arms turn one way, then the other. Task: snuff the candles the escort holds in the ring. Each one out narrows the arms; with the last, the shrine goes dark and falls.
    - **The Bell of Saint Roch** (Harbour, 2 Wards).
      - Ward I, *the Toll:* today's ring with gaps, shown before it is rung, now running out to the seal. The ringer hangs on the rope after each toll: bite him. Task: the team climbs up one by one; when none is left the Ward ends.
      - Lull: penitents flee across.
      - Ward II, *rung backward:* the bell cracks, and rings now also close in from the seal while others run out; their gaps are in different places, so the swarm moves from gap to gap. Task: the penitents of the seal take the rope one by one; bite each down at the cart.
    - **The Inquisitor** (Plague Pits, 3 Wards).
      - Ward I, *the Crosses:* burning crosses whose arms reach the seal, and the chain that drags the Lead Rat to his pyre. Task: outrun the chain or bite its links, and he kneels.
      - Lulls: the condemned break from the stakes and flee.
      - Ward II, *the Pits:* fire runs along the trenches across the square, and he throws two chains at once. Task: break both.
      - Ward III, *the Auto-da-fé:* the stakes of the seal light and the ring steps inward; crosses fall in a lattice, gaps shown first; the chains come quicker. At the last kneel he burns on his own pyre.
    - **The Cherub** (Countryside, 3 Wards). A face lowers after its pattern: the swarm bites out its eyes, and a face put out never turns again.
      - Ward I, *the Ox:* furrows of light ploughed straight across the field, with gaps between. Task: put out the Ox.
      - Lulls: pilgrims on the road to the Abbey flee across.
      - Ward II, *the Lion and the Eagle:* the Lion roars a cone that drives the swarm back; the Eagle rises, and its shadow marks where it will stoop. Task: put out both.
      - Ward III, *the Man and the sword:* the flaming sword turns every way, out to the ring of flame; the Man names the Lead Rat, and a mark follows it, then strikes. Task: put out the last face, and it falls.
    - **The Archangel** (Abbey): Decision 6.
    - **When they are built:** each with its Area in step 8. Until then the town keeps today's open-street Church foes and the Archangel at 15:00 (Decision 14).
    - **Exterminators are Area-bound mid bosses:** one or two walk in per Area, each Area with its own, instead of all four rotating every 4 minutes. The Piper and the others stay as they are, fought in the open street before the end boss.
    - **Bosses grow stronger down the road** by patterns and Wards: later bosses carry more Wards (more layers on the boss bar) and more, faster and wider patterns, and their numbers rise too.
    - **Until the Areas step lands,** the town keeps today's bosses and the Archangel at 15:00, so the sealed fight built in step 5 carries over to the Abbey.
    - **The Harbour** (settled 2026-12-08):
      - The town keeps all four of today's Exterminators. The Harbour gets two new ones of its own: the **Quarantine Master**, who hangs yellow flags, chains off the quays into pens that cut the swarm apart and has moored boats with rats aboard set alight; and the **Net-Caster**, who casts weighted nets over patches of the swarm and hauls them to the water to drown, until the swarm bites through the net.
      - Its townsfolk are Dockers (the common kind), Sailors with boathooks (the tough kind, fighting back in knots), Fishwives (they flee and fling fish guts that pull part of the swarm off course) and the Harbour Watch (lantern-and-pike guards: its Cordon and Hue and Cry).
      - Open water blocks the swarm. It runs along quays, gangplanks and moored boats. The Living Tide and the Drowned God still use the water.
    - **The Plague Pits** (settled 2026-12-08):
      - Townsfolk: Corpse-bearers (the common kind; they carry the dead to the pits and drop them when the swarm comes, leaving food), Gravediggers (the tough kind; spades and mattocks, they bury rats under thrown earth), Flagellants (processions whose whips drive rats back and whose frenzy spreads) and the Pit Watch (torch-bearers who keep the pyres: the Pits' Cordon and Hue and Cry, closing rings of fire).
      - Three Exterminators: the **Fumigator** (smoking pots of sulphur and herbs; the smoke drifts with the wind and chokes rats inside it), the **Gravedigger Captain** (digs trenches that cut the ground, then caves the earth in on rats caught in them) and the **Bone-Burner** (keeps a pyre of the dead and hurls burning bones in arcs that land as ringed fires).
    - **The Countryside** (settled 2026-12-08):
      - Townsfolk: Peasants (the common kind; pitchforks and flails, they run in a crowd and stand when many), Reapers (the tough kind; scythes sweep wide arcs), Shepherds and their dogs (the dogs harry the swarm's edge and drive stragglers off) and Pilgrims (on the road to the Abbey; they flee and are food).
      - Three Exterminators: the **Field-Burner** (sets the stubble alight in lines of fire that spread downwind and close round the swarm), the **Mother of Cats** (a crone whose skirts pour out a tide of feral cats that hunt the swarm's edges; she grows fatter with every rat they bring her) and the **Rat-Knotter** (knots the tails of the rats he catches into a living knot and swings it as a flail; every rat he catches joins the knot and it grows).
    - **The Abbey** (settled 2026-12-08): townsfolk are Monks with censers (the common kind; their smoke pushes the swarm aside), Lay brothers (the tough kind; staves and cudgels), Nuns at prayer (they flee to the chapels and are food; some ring bells that call the guard) and the Abbey Guard (men-at-arms: its Cordon and Hue and Cry). No Exterminators walk there: the Church's foes and the Archangel are the hunt.
    - **The road is built whole** (the user, 2026-12-08): Walk on never skips ahead to the Abbey. The Plague Pits and the Countryside are built next. Until the next Area exists, an Area's end boss offers only End here.
    - **The Archangel ends the road built so far** (the user, 2026-12-08): until the Abbey is built, beating the Countryside's Cherub offers Walk on, and Walk on brings the Archangel at once on the Countryside's own streets. Beating it wins the run. Every Area's end boss keeps its 15:00.
16. **The Forsworn, an optional boss** (settled 2026-12-08). The **Hanged King**'s champion, who took the Church's oath and stood by while the daughter's land burned. The broken oath rots him and the Starstone's dream fills what is left: about 9 m tall, his plate split open from within, a vast eye where his face should be, a halo of hooks and a greatsword that drags. The crows know him.
    - **Finding him:** any named Elite in any Area has a small chance to drop the **King's signet**, carried across Walk on. One field of the Countryside holds the Hanged King's tree, with crows on it. With the signet, walking the Lead Rat under the tree seals an arena round it, the tree in its middle. Without the signet the tree is only a tree.
    - **The hardest fight in the game**, harder than the Archangel: a good Colony should only just win, and a thin one dies. Optional: no one has to go under the tree.
    - **Three Wards**, under the end-boss rules (Decision 14), every pattern made of him and his kit:
      - Ward I, *the Oath:* his dragged greatsword cuts burning lines, and he plants it as a cross. Task: bite out the three oath seals on his plate.
      - Ward II, *the Rope:* the tree's ropes snare and hoist rats while the crows dive on him. Task: bite through the ropes that bind him to the tree.
      - Ward III, *the Split:* his plate opens, the vast eye in his helm looks down the arena and what is inside reaches across it. Task: blind the eye.
    - **What he gives:** the **Champion's Sword**, a rare Perk offered only by him: Surge becomes a greatsword cut dragged down the street the Lead Rat faces, burning a line through the Crowd. The first time he falls, the **Telling** earns a beat: the champion standing by as the land burns.
    - When he falls the arena opens and the Countryside goes on; its clock was stopped while he fought.
    - **The Archangel's attacks** reach the whole screen and beyond, like a cross whose arms run off every edge. They are overpowered but fair: each is telegraphed in the enemy ink and leaves a dodge a moving swarm can find. Every phase escalates.

## Order and lanes
The order is readability first. Every step is filmed and checked before it merges into horde.
- Opus plans, reviews and draws, and implements when needed.
- Up to two Neon lanes implement code with existing art, and list the art they need.

| # | Step | Lane | Notes |
|---|------|------|-------|
| 1 | Chosen look made default; danger-ink pass; boss silhouette review | Opus | Waits for the user's pick from the `look` renders. Write ADR 0008 (value ladder: ordinary enemies grey, danger in the enemy ink) with it. |
| 2 | Big boss bar, drained and layered by Ward, for every boss | Neon (`bossbar`) | Stand-in drawing from today's HUD gauge; Opus recuts it in the chosen look. |
| 3 | Turnover ladder, Hue and Cry, Cordon | Neon (`pressure`) | Built over today's kinds. Art needed: the stronger baseline kinds the ladder wants later. |
| 4 | Rage | Neon, then Opus | Neon: the meter, key, fill, burn and effect on Adults. Opus: the meter's drawing, the red period, the sound. |
| 5 | The sealed Archangel fight; 15-minute Area; Church hours stretched | Opus designs and draws, Neon implements | Done (2026-12-07): `clock` (Neon) and `angel` (Opus) merged. Handover: docs/work/modes/endless/church/ARCHANGEL_SEALED.md, with what is weak. |
| 6 | Breeds | Opus draws, Neon or Opus codes | Part one done (2026-12-07): the per-rat Breed in the native Colony (ADR 0009), four Perks, their cuts, numbers tuned by bot runs (reeds merged; docs/work/modes/endless/breeds/HANDOVER.md). Part two: the four Evolutions (Decision 11), lane `evolutions`. |
| 7 | Nest conveniences | Neon, Opus icons | Done (2026-12-07): `conveniences` (Neon) merged, eleven upgrades on stand-in icons (docs/work/modes/endless/nest2/CONVENIENCES.md). Opus still draws their icons, the picker's Lock mark and the Nest ground's re-cut. |
| 8 | Areas, the Harbour first | Opus, with Neon for Walk-on flow | The road landed (2026-12-08, `areas`; docs/work/modes/endless/areas/HANDOVER.md). The town ends with its sealed Reliquary and walks on to the Harbour; the Harbour's Bell offers only End here until the Plague Pits exist; the Archangel waits at the end of the road (`--area=abbey`). The Harbour's townsfolk landed (2026-12-08, `dockers`; docs/work/modes/endless/harbour_folk/HANDOVER.md), and so did the Plague Pits' townsfolk, with the Pits on the road behind the Harbour at `--area=pits` (2026-12-08, `pitsfolk`; docs/work/modes/endless/pits_folk/HANDOVER.md). The Pits' ladder runs Gravediggers, the Pit Watch, Mattock-men, Pyre-keepers and Pit Wardens. The Pits' three Exterminators followed: the Fumigator, the Gravedigger Captain and the Bone-Burner (2026-12-08, `pitshunt`; docs/work/modes/endless/pits_hunt/HANDOVER.md). So did the Countryside's townsfolk, with the Countryside on the road at `--area=countryside` (2026-12-08, `fieldfolk`; docs/work/modes/endless/field_folk/HANDOVER.md). Its ladder runs the Pitchfork levy, Reapers, Flail-men, Harvest reapers and the Shire muster. All of them wear stand-in figures until drawn. The Harbour's streets and water landed too: quays, gangplanks, moored boats and open water that blocks the swarm (2026-12-08, `harbour`; docs/work/modes/endless/harbour/HANDOVER.md). The Harbour's two Exterminators followed: the Quarantine Master and the Net-Caster (2026-12-08, `harbourhunt`; docs/work/modes/endless/harbour_hunt/HANDOVER.md). So did the Countryside's three: the Field-Burner, the Mother of Cats and the Rat-Knotter (2026-12-08, `fieldhunt`; docs/work/modes/endless/field_hunt/HANDOVER.md). All of them wear stand-ins until Opus draws them. The Plague Pits' own streets landed: rows of open pits crossed by planks and banks, pyres, graves, charnel rows and the Pits' square with trenches across it (2026-12-08, `pitstreets`; docs/work/modes/endless/pits/HANDOVER.md). The sealed Inquisitor landed as the Pits' end boss, and the Harbour now walks on to the Pits (2026-12-08, `inquisitor`; docs/work/modes/endless/church/INQUISITOR_END.md); his fire runs along trenches he lays himself, since the Pits' own never cross his seal. The Countryside's own streets landed: hedged fields, a road to the Abbey with its ruts, village greens where a Square can open, the mill, the sheepfold, the orchard and the shrine, and every hedge solid to the swarm (2026-12-08, `fieldstreets`; docs/work/modes/endless/countryside/HANDOVER.md). The sealed Cherub landed as the Countryside's end boss, and the Pits now walk on to the Countryside (2026-12-08, `cherub`; docs/work/modes/endless/church/CHERUB_END.md); its four faces, Wards of the Ox, the Lion and the Eagle, and the Man and the sword fight as planned. Its figure was recut to read in play (2026-12-08, `cherub`; CHERUB_END.md section 9): the lowered Ox, Lion and Eagle read, but the lowered Man is still buried under the rats biting him (the HUD is not what hides him; a crown stepped aside did not help). The road stops at the Countryside until the user says to go on to the Abbey; the Archangel ends it there (the Cherub's Walk on brings it). The Harbour's two Exterminators were drawn (2026-12-08, `harbourart`; harbour_hunt/HANDOVER.md, "Art"). The Harbour's two Exterminators were recut twice to read by their characteristics, after the user found the first cut had none (2026-12-08, `harbourcut`; harbour_hunt/HANDOVER.md, "Recut" and "Second pass"). Past the Cherub, Walk on brings the Archangel onto the Countryside's own streets (2026-12-08; church/films/road_end). The Forsworn landed under the Hanged King's tree, with the King's signet and the Champion's Sword, and an art pass so his eye, rift, hook crown and dragged blade read (2026-12-08, `forsworn`; docs/work/modes/endless/church/FORSWORN.md, with what is weak). Opus code lanes (Neon's quota is out until about 2026-12-12) are steadying the flaky checks (`steady`) and sinking the Harbour's burnt boats and giving every Area's Exterminators an announce page (`hull`). Next, one Opus art lane at a time: the Pits' and the Countryside's Exterminators, then every Area's townsfolk, then the buildings (the Countryside's cottage, barn, mill house and dovecote), and the lowered Man. Walk on reaches each Area once its streets and end boss exist. The sealed Reliquary and Bell still need their art (feel-and-telling.md, art debt). |

## Still open (grill when the step comes)
- Settled: the look is lantern (step 1, ADR 0008); Rage is on Q and the left shoulder (step 4); the Archangel's fight is in Decision 6 (step 5); every end boss's fight is in Decisions 14 and 15.
- The Breeds' numbers: first tuned by single bot runs (docs/work/modes/endless/breeds/HANDOVER.md). Their Archetypes, names, share, look and Evolutions are settled in Decision 11.
- The Archangel's balance, after the Breeds land: every Colony is ground to a handful of rats by phase IV, so even a good one loses its shield at the end (docs/work/modes/endless/church/SHIELD.md).
- Each Area's townsfolk and Exterminators (step 8). The end bosses are settled in Decision 15.
