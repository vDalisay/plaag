# Handover: the Harbour's Exterminators

Branch `harbourhunt` (worktree `C:\Users\Home\Documents\plaag-harbourhunt`, cut from `horde` after the Harbour's streets landed).
A Neon code lane built the Quarantine Master and the Net-Caster, their check and their film. Neon's quota ran out before it wrote this handover. Opus (the director) then reviewed the work, ran it, fixed the film, merged `horde` in, and wrote this.

No art was made in that lane: both wore stand-in figures and stand-in tokens. Opus has since cut their own; see "Art (Opus, 2026-12-08)". The user found that cut did not read, so the two figures were cut again; see "Recut (Opus, 2026-12-08)" at the end.

## What a player meets

The Harbour's Exterminators are now only these two (`areas.gd` ROAD, the Harbour's `exterminators`). The town, the Plague Pits and the Countryside keep theirs, and no Journeymen come for the Harbour's two.

### The Quarantine Master (`bosses/quarantine_master.gd`, stand-in: the Plague Doctor)

**Pens.** He chains off a stretch of quay into a pen round a trailing knot of the swarm.
- The pen is three chain walls standing on a quay lip, with the open water as its fourth side. He uses four walls when the lip is broken by a gangplank, or on dry stone away from the quays.
- The telegraph comes first (1.35 s; 1.05 s in a Ward): flags rise at the corners while the chain lanes fill in the enemy ink. Then the chain snaps shut.
- A shut pen is a NavField dynamic blocker plus a physics wall, so the rats inside cannot rejoin.
- Biting either post down opens the pen. Otherwise it opens after 10.5 s. No more than two pens stand outside a Ward.
- **Safety:** a pen is refused if the Lead Rat stands within 1.45 m of it or within 1.6 m of a chain, or if it would seal him in a pocket (`would_seal_pocket`, with the Gravedigger Captain's thresholds). The check runs once when the pen is marked and again as it closes.

**Burning boats.** A moored boat with rats on its deck (`game.boats()` with a `deck`) is chosen first.
- He marks the deck (1.35 s) and throws a firebrand in an arc, and the deck burns for 7.5 s.
- A rat on the deck takes one whole wound for every 0.65 s it stays, so rats that run off survive.
- The Lead Rat takes a hit for every 0.85 s he stays, after a 0.65 s grace.

**Wards.**
- Ward I: two pens with one post each. Ward II: three posts, and he fires a boat every 4.5 s.
- Biting every Ward post down ends the Ward.
- Wards: 2 steps on the boss bar, caption "Posts".

### The Net-Caster (`bosses/net_caster.gd`, stand-in: the Rat-catcher)

He keeps to the quays and casts at the densest knot of the swarm within 14 m.
- **The mark** (1.15 s; 1.0 s in a Ward): the landing patch (2.6 m), plus a haul lane to the nearest open-water edge (`game.water_edge(p)`). If a gangplank or deck is in the way, the lane slides along the quay to clear it.
- **The catch.** The net takes up to 16 Adults and 4 Pups under it. If the Lead Rat is under it he takes a hit, but he is never caught. A net that catches nothing is gone at once, so a moving swarm dodges it.
- **The haul.** The net drags its rats at 2.85 m/s (3.25 m/s in Ward II) to the quay's edge. It then pulls them out to `edge.at + out * 1.5` at 2.5 m/s, and they drown. Death bursts land in the water; no corpse is left.
- **Freeing the rats.**
  - **Biting the net:** the net is a quarry with its own health, and it stays on the stone at the lip even while it is being pulled out, so free rats can bite it to the last.
  - **Biting the Caster:** 2.5 bite-chunks on him also frees every net he has out, outside a Ward.
  - Freed rats are set back on dry stone (`NavField.resolve_xy`).
- **Wards.**
  - Ward I: one net at a time, two to bite through. Ward II: two nets at a time, three to bite through.
  - Biting through the Ward's nets ends the Ward.
  - Wards: 2 steps on the boss bar, caption "Nets".

Both have a Ward pace of 1.80 (Quarantine Master) and 1.90 (Net-Caster), and drop their Trophies at 100% Infection like the others.

## Files

- `scripts/modes/endless/bosses/quarantine_master.gd`, `net_caster.gd` (new), and their scenes under `scenes/modes/endless/bosses/`.
- **Shared tables, appended only:**
  - `roster.gd`: `SCENES`, `NAMES` and `key()`;
  - `figure.gd`: `STAND_IN`, `SCALE`, `SIZE` and `FAR`;
  - `ward.gd`: `STEPS`, the caption and the pace;
  - `boss_titles.gd`.
- `areas.gd`: the Harbour's `exterminators` line only.
- `check_harbour_hunt.gd` (new), wired in `check_flow.gd`. `check_pits_hunt.gd` no longer expects the Harbour to have the town's four, and `check_field_hunt.gd` now expects the Harbour's two.
- `harbour_hunt_film.gd` (new), wired in `probe.gd`.

## Checks (run on this branch after merging horde in)

| Command | Result |
|---|---|
| `--endless-check --area=harbour --harbour-hunt-check --seed=43` | `ENDLESS_HARBOUR_HUNT checks=28 failed=0` |
| `--endless-check --area=harbour --harbour-folk-check --seed=43` | 14/14 |
| `--endless-check --area=countryside --field-hunt-check --seed=43` | 32/32 |
| `--endless-check --area=pits --pits-hunt-check --seed=43` | 30/30 |
| `--endless-check --area=countryside --field-folk-check --seed=43` | 15/15 |
| `--endless-check --areas-check --seed=43` | 49/49 |

The town on seeds 43 and 57 and the quick suite run on horde after the merge.

## Film

`--endless-probe --area=harbour --harbour-hunt-film --seed=43`, rendered at 3440x1440 on the hidden desktop: `HARBOUR_HUNT_FILM ok=true`. The 9 frames are in `films/`:
- the pen mark, the shut pen;
- the boat mark, the burning boat;
- the Ward posts;
- the net mark, the haul, the drowning;
- the Ward nets.

Opus fixed one shot. The film's rats ran back to the Lead Rat before the net fell, so the net caught nothing and retired. The film now holds them under the mark until it lands, as the check does.

## Wants a playtest

- How often a pen really splits the swarm in a live street. The swarm streams after the Lead Rat, and a pen is refused near him.
- Whether a 10.5 s pen feels long, and whether biting a post down reads.
- Whether a moving swarm can always dodge the nets at 1.15 s, and whether 16 rats a net is too many.
- Boats are few on some streets (`net_lofts`, `harbour_square`). There the Quarantine Master only pens.

## Art needed (Opus)

Sizes are in metres at the game's scale. The figures are cut by `foundry.gd` from `*_meshes.gd`, with portraits (`portraits.gd`, `plates.gd`) and boss-bar stamps (`woodcut.gd`).

1. **The Quarantine Master** (stand-in: the Plague Doctor; `SCALE` 0.060, about 5 m to the crown).
   - A harbour official in a long coat, with a staff of office topped by a yellow quarantine flag and a ring of keys and chain.
   - Poses: `walk1`-`walk4`, `walk_in`, `entrance`; `mark_pen` (staff raised, flag unfurling); `mark_boat` (throwing a firebrand); `recover` (stooped, exposed); `ward`; `exhausted`; `flinch`; `death`.
   - A portrait and a stamp.
2. **The Net-Caster** (stand-in: the Rat-catcher; `SCALE` 0.050 x `SIZE` 1.12, about 4.6 m).
   - A fisherman in oilskins, with a weighted cast-net over one shoulder and a haul rope wound about his arm.
   - Poses: `walk1`-`walk4`, `walk_in`, `entrance`; `cast_mark` (net gathered, measuring the throw); `cast_throw` (the net spinning out); `haul` (leaning back on the rope); `recover`; `ward`; `exhausted`; `flinch`; `death`.
   - A portrait and a stamp.
3. **Props and marks** (all in the enemy ink where they warn):
   - **The flags:** yellow quarantine flags on poles, about 1.6 m tall, at the pen's corners.
   - **The post:** a mooring post with a padlocked chain, about 1.2 m, that can be bitten down and topples.
   - **The chain:** heavy links hanging between the posts, about 0.85 m wide, in place of the band.
   - **The burning boat:** fire on a deck and a hull going down (also listed in the Harbour's streets handover).
   - **The net:** a weighted cast-net about 2.6 m across, with a lead-weighted rim, and with the caught rats showing as a bundle in it. Today the token hides them.
   - **The haul rope and the drag marks** on the stone.

## Opus review (2026-12-08)

- **Safety and wounds.** Both bosses keep their attacks to the rules:
  - every attack is marked in the enemy ink first;
  - burning decks wound by dwell (whole wounds);
  - no pen can seal the Lead Rat in;
  - his town-four behaviour in `hunt.gd` is untouched.
- **Rat counts.** Drowned rats are killed where they drown and die as ordinary deaths, so the Colony's losses count them.
- **Pens on the way in.** A pen also stands as a physics wall on layer 1. Townsfolk cannot walk through it, and the Watch's Cordon may form round it. Worth a look in playtest.
- **The stand-ins.** Today's tokens: a lantern for each flag, a block for each post, a trap for the net, a band for the chain. At 3440 they read as stand-ins.
- The deck fire is a Light lane burning white, which reads as a lit plank rather than fire. It waits on the art.

## Art (Opus, 2026-12-08)

Branch `harbourart` (worktree `C:\Users\Home\Documents\plaag-harbourart`). Both Exterminators now wear their own woodcut, and every stand-in token is replaced. Behaviour, timings, radii and the checks' counts are unchanged.

This section records that first cut. Its figures, heads, stamps and thrown net have since been recut (see "Recut" below). What it says of the props, the hooks and the hull still stands.

### The figures

**The Quarantine Master** (`bosses/quarantine_master_meshes.gd`, 26 poses).
- A big official, chest and belly first, in a long coat and a three-cornered hat over a periwig.
- The harbour's chain is across his chest, with its padlock (in the enemy's ink) as his badge, and keys at his hip.
- His staff of office is taller than he is. At its head the yellow quarantine flag flies above his hat.
- His face is in the dark: two eyes, a jowl and a shouting jaw.

| Action | Poses |
|---|---|
| walk | `walk0`-`walk3` |
| entrance | `halt`, `proclaim0`, `proclaim1` |
| `mark_pen` | `gather`, `raise0`, `raise1`, `thump` (the staff gathered, raised over the crowd, driven down) |
| `mark_boat` | `brand`, `aloft`, `hurl`, `after` (a brand lit, held back, thrown) |
| recover | `stoop0`, `stoop1` (winded on the staff) |
| ward | `ward0`, `ward1` |
| exhausted | `spent0`, `spent1` (sat on the stone, the staff down) |
| flinch | `flinch` |
| death | `fall0`-`fall3`; in `fall3` his flag is off the staff and laid over him |

**The Net-Caster** (`bosses/net_caster_meshes.gd`, 28 poses).
- A hunched, bearded fisherman in oilskins under a sou'wester with a flared back flap.
- The cast-net is heaped over one shoulder, with its leads in the enemy's ink, and the haul rope is coiled on his arm.

| Action | Poses |
|---|---|
| walk | `walk0`-`walk3` |
| entrance | `glare0`, `glare1`, `shake0`, `shake1` (the net shaken out between his fists) |
| `cast_mark` | `measure0`, `measure1` (the net gathered) |
| `cast_throw` | `throw0`, `throw1`, `payout`, `snap` |
| `haul` | `haul0`-`haul2` (leaning back on the rope) |
| recover | `blown0`, `blown1` |
| ward | `ward0`, `ward1` |
| exhausted | `spent0`, `spent1` (on his knees by the heap) |
| flinch | `flinch` |
| death | `fall0`-`fall3` |

**Portraits and stamps.**
- The heads `quarantine_master` and `net_caster` are in `portraits.gd` and added to `plates.gd` HEADS.
- The boss bar's stamps are in `woodcut.gd` STAMPS, derived from the heads at 0.42.

### The props and marks (`bosses/token_meshes.gd`, placed with `Marks.token`)

- **Flags** (`flag_limp`, `flag`).
  - A black pole 1.62 m tall with an iron knob, standing in a heap of stones.
  - The yellow cloth hangs while the pen is marked and flies from 45% of the mark on.
  - One stands at each corner, 0.55 m outside the post.
- **Posts** (`post`, `post_tip`, `post_down`).
  - A sawn timber pile 1.24 m tall with an iron band and pale end grain sawn aslant.
  - Eight heavy links are wound round it, with a padlock in the enemy's ink.
  - Bitten down, it tips (0.16 s), then lies with its stump gnawed through, the chain slack and the lock sprung (2.4 s), then is gone.
- **Chain** (`link`, `link_edge`, `link_ward`, `link_ward_edge`): links 0.85 x 0.44 m, alternately face-on and edge-on. They hang along each chain wall in a sag (0.30 m at the middle, 0.92 m at the posts), inset from the corners so the posts show. They replace the band.
- **Firebrand** (`brand`): the brand in flight, shown from 35% of the boat mark.
- **Deck fire** (`fire0`-`fire2`).
  - Red tongues with a bone heart over charred black planks, four to a deck: one tall flame and three lower.
  - They boil through the three frames at 8 a second.
  - The deck's lane now warns in the enemy's ink (`burn()` became `warn(1.0)`) instead of burning white.
- **The net** (`net_fly`, `net_open`, `net_full`).
  - Black, 2.6 m across, with diamond cords cut across it and lead weights round its rim in the enemy's ink, one of them lost.
  - It opens as it flies, from 0.45 to the size it lies at: 1.0, or 1.15 in a Ward.
  - With rats in it, it is drawn up into a lumpy sack, with cords, two rat heads out through the mesh and a tail beneath.
- **The haul**: the rope is now black ink (`191512`) instead of grey. `drag` leaves four scores on the stone every 1.1 m behind a hauled net, gone after 3.2 s.

### How they are hooked in

The changes are the smallest that would show the art; no timing, radius or count moved.

- `quarantine_master.gd`:
  - The flags are placed when a pen is marked and redrawn flying at 45%.
  - `_hang_chain` replaces the chain bands.
  - `_topple_post` runs when a post is bitten down.
  - The brand token is shown during the boat mark.
  - Fire tokens are placed on a burning deck, boiled in `_step_burning_boats` and freed with the deck.
- `net_caster.gd`:
  - The flight token scales to the landed net.
  - `_land_net` places `net_full` or `net_open`, and the cord bands are gone.
  - `_drag_marks` runs while hauling.
- `figure.gd`: the two STAND_IN lines are gone. SCALE, SIZE and FAR are unchanged; nothing needed them changed.
- `knife.gd` and `foundry.gd`: the flag's cloth is a fourth block, `flag` (FLAG `c8b03a`, a sick yellow, not the crown's). It is printed with `print_from` 0 so the page keeps its yellow. Only the Master's figure and the flag tokens fill it.
- `check_harbour_hunt.gd`: the two spawn checks ask for the figures' own `art_kind()` instead of the stand-ins'. It is still 28 checks.
- The Countryside's stand-ins (doctor, executioner, catcher) are untouched.

### Where it differs from the ask

- **Post height.** Posts are placed at 1.35 (1.5 in a Ward), so they stand about 1.7 m (1.9 m). At 1.2 m the links hid them, and the swarm could not see what to bite.
- **The hull going down is not cut.** The Harbour's boats are baked scenery; a hull that sinks needs a boat that is a mesh of its own (see below).

### Crops (`films/art/`, full size)

Before is the stand-in (Plague Doctor, Rat-catcher, lanterns, blocks, band, trap, white lane); after is the new cut. The figures come from the boss gallery (`--boss-gallery=quarantine_master,net_caster`, tag `after4`; the stand-ins from tag `before`). The props come from the film (`--harbour-hunt-film --seed=43` at 3440x1440): before is run `20261208-155038`, after is run `20261208-165943`.

- **Quarantine Master.**
  - After: `qm_after_walk0`, `qm_after_proclaim1`, `qm_after_raise1`, `qm_after_brand`, `qm_after_hurl`, `qm_after_stoop0`, `qm_after_spent0`, `qm_after_fall3`, `qm_after_view13`.
  - Before: `qm_before_walk0_doctor`, `qm_before_wide_doctor`, `qm_before_throw_doctor`, `qm_before_spent0_doctor`, `qm_before_fall3_doctor`, `qm_before_view13_doctor`.
- **Net-Caster.**
  - After: `nc_after_walk0`, `nc_after_shake0`, `nc_after_measure0`, `nc_after_throw1`, `nc_after_haul1`, `nc_after_spent0`, `nc_after_fall3`, `nc_after_view13`.
  - Before: `nc_before_walk0_catcher`, `nc_before_hold_catcher`, `nc_before_slam_catcher`, `nc_before_spent0_catcher`, `nc_before_fall3_catcher`, `nc_before_view13_catcher`.
- **Props and marks**, each as `film_before_*` and `film_after_*`: `flags_raised_pen_mark`, `pen_shut_posts_chain_flags`, `pen_chain_posts`, `ward_posts_chain`, `deck_fire`, `net_cast_mark`, `net_haul_bundle_rope`, `net_drown_drag_marks`, `ward_nets`.
- **Stamps** on the boss bar, four times over: `stamp_before_qm_x4`, `stamp_after_qm_x4`, `stamp_before_nc_x4`, `stamp_after_nc_x4`.
- **Portraits**: `portraits_before_doctor_catcher.png`, `portraits_after_qm_nc.png`.
  - These are previews of `portraits.gd`'s layers at plate, HUD and stamp sizes. No probe films the head plate a Harbour Exterminator prints on arrival.

### Checks (on this branch, after the last cut)

| Command | Result |
|---|---|
| `--endless-check --area=harbour --harbour-hunt-check --seed=43` | `ENDLESS_HARBOUR_HUNT checks=28 failed=0` |
| `--endless-check --area=harbour --harbour-folk-check --seed=43` | `ENDLESS_HARBOUR_FOLK checks=14 failed=0` |
| `--endless-check --areas-check --seed=43` | `ENDLESS_AREAS checks=49 failed=0` |
| `--endless-check --seed=43` | `ENDLESS_FLOW checks=292 failed=0` (see below) |
| quick suite (`-Check run_checks`) | `CHECKS_QUICK checks=138 failures=0` |
| `--endless-probe --area=harbour --harbour-hunt-film --seed=43` (3440x1440) | `HARBOUR_HUNT_FILM ok=true` |

The runner marked the seed-43 town run FAIL for "2 resources still in use at exit". An `ENDLESS_FLOW` run on main showed the same at 06:45 today, before this work (`20261208-064546`). Its one rerun counted 292 with one failure, Gnaws' "an Elite gets the shorter pile", which is a known flake. That rerun also logged six `Parameter "material" is null` lines after the town Rat-catcher arrived; 26 runs on main logged that line before this work.

### What reads weakest

- **The Net-Caster from above.** At 34 m and wider:
  - the net heaped on his shoulder reads partly as a cape or a hump;
  - the sou'wester reads as a round cap;
  - he is a black hump with a beard; the net and its leads tell him, not his outline.
- **The Quarantine Master is upright and stiff.** That is wanted (the one man sure of himself), but his walk is static beside the hunched Exterminators. From straight ahead the tricorn reads as a bicorne.
- **His flag in a three-quarter turn.** With the staff toward the camera, the flag still lies across his hat brim. It no longer crosses his eyes.
- **His staff** keeps the figure's bone rim on both sides. At 3440 it shows as a thin pale outline against the black coat.
- **The deck fire** reads as fire, and it has one tall flame now. From far off its pointed tongues still look a little like a row of spikes.
- **Ward links** look like the ordinary links close to; they change ink only far off. The Ward is told by the bar's caption and the flags.
- **The drag marks** are four straight scores; they read as scratches more than as a drag.
- **Post height.** The posts stand above the 1.2 m asked (see above).

### Still to draw

- **A hull going down.**
  - The moored boat (about 4 x 1.6 m) burnt out: it lists with its stern under, the deck's planks are charred and broken, and a ring of water closes over it.
  - Two frames, `list` and `gone`, follow the burn's end where the burning deck was.
  - It needs the boat to be a mesh of its own, not baked into the street.
- **An announce page** (`announce` PLATES) for each Harbour Exterminator. Today their arrival prints only the head plate.

## Recut (Opus, 2026-12-08)

Branch `harbourcut` (worktree `C:\Users\Home\Documents\plaag-harbourcut`, cut from `horde` at `c0897f77`). The user's word on the first cut: "No it doesnt read well. No clear characteristics in the art. Improve it". Both figures were cut again from the start, so that what tells each one sits in his outline and in a few big pale masses that live through the game's camera. Before, those cues were thin rims and detail cut inside black.

It is art only. Pose names, actions, AIMED and SHOWN keep their roles, and SCALE, SIZE, FAR and all behaviour are unchanged. No check was touched.

### What changed

**The Quarantine Master** (`quarantine_master_meshes.gd`, the same 26 poses). He is a pompous official, upright with his chest out.
- **Walk.** He struts with one fist on his hip and his knees thrown up.
- **Hat.** A black tricorn as wide as his shoulders. Each of its three points is edged in a thick bone band, so they show from above.
- **Wig and face.** Under the hat is a powdered periwig whose big curls frame a pale face: lids, nose and a set mouth.
- **At his throat and belly.** White bands at his throat. A heavy pale chain of office sags to his belly, with the harbour's big padlock on it in the enemy's teal.
- **Keys and stockings.** A ring of gaoler's keys and white stockings.
- **Staff.** His staff of office is 6.5 m (`STAFF`) and carries the yellow flag above his hat. It is held at his side and a little behind him, so the flag flies clear of his face.
- **Proclaiming.** In `proclaim0` and `proclaim1` he reads a pale order unrolled from his left fist.

**The Net-Caster** (`net_caster_meshes.gd`, the same 28 poses). He is a hunched, heavy fisherman in black oilskins, legs set wide in thigh boots.
- **Hat.** A wide sou'wester with a pale edge all round its brim and a long back flap that runs down his back.
- **Beard.** A big pale bushy beard spills over his chest.
- **The net.** A big pale rope grid in diamonds, with the teal leads on its hem. It is never on his back:
  - in the walk, the glare, `flinch` and `fall0` it swings from his left fist;
  - in `shake0`, `shake1`, `ward0` and `ward1` it is held out spread before him by its top;
  - in `measure0` and `measure1` it is swung back from his right fist to cast;
  - in the blown, spent and later fall poses it is dropped in a heap.
- **Haul rope.** It is coiled on his right arm, and runs out of his fist in the throw and the haul.

**Both figures.** A figure's script may set `FLAT_PALE`, and both do. The hook is four lines in `foundry.gd`: a figure with `FLAT_PALE` sets its pale ink's `flat_tones`. Under the lantern, outside its pool, a shaded bone sank to black and took his likeness with it; now his pale masses print flat. No other figure sets it.

**Heads and stamps.** `portraits.gd` HEADS and `woodcut.gd` STAMPS have new `quarantine_master` and `net_caster` drawings, made to match the figures.
- **The Master:** a tricorn with thick lace bands, three curls a side, a pale face, stock and bands, the chain links and a teal padlock with its keyhole.
- **The Caster:** a sou'wester with a wet pale edge, glinting eyes, the big beard, rope coils, the net's lattice over his shoulders, its hem rope and teal leads.

**The thrown net** (`token_meshes.gd`). `net_fly` and `net_open` used to be black with seven thin cords. They now carry the same pale diamond lattice as the net he walks with (eight cords each way) and a pale rope round the rim. `net_full` gets four more cord gouges. The flags, posts, chain, brand, deck fire and drag marks are untouched.

### Commits

- `ca357c30`: the Quarantine Master, and the `FLAT_PALE` hook.
- `512d630e`: the Net-Caster.
- `10a6eedd`: the heads and stamps.
- `7b1cdfd5`: the thrown net.
- `1139e0ea`: the staff at the Master's side; the sou'wester reads as a hat from behind.
- `2b272a6a`: the crops.

### Crops (`films/art/recut_*`, 3440x1440, seed 43)

The figures come from the boss gallery (`--boss-gallery=quarantine_master,net_caster`, rendered, run `20261208-175408`). The hunt film is run `20261208-175431` after the recut and run `20261208-175632` before it; for the before, the six files were checked out at `c0897f77`.

| Crop | What it shows |
|---|---|
| `recut_qm_view13_3440x1440.jpg`, `recut_nc_view13_3440x1440.jpg` | The gameplay camera's view, whole. |
| `recut_qm_far_34_55_70.jpg`, `recut_nc_far_34_55_70.jpg` | The far zooms, stacked. |
| `recut_qm_poses_1`-`3.jpg`, `recut_nc_poses_1`-`3.jpg` | Every pose at full size, in POSES order, ten to a sheet, cut from the gallery's sheets at native pixels. |
| `recut_silhouettes.png` | Four poses each of the Master, the Caster, the Rat-catcher, the Plague Doctor, the Executioner and the Piper, filled flat black, each at his own SIZE. Left: at 60 px a metre. Right: at 26 px a metre, about the far view's size. |
| `recut_light_masses.png` | The same figures with only their pale, teal, red and yellow masses lit, the rest black. |
| `recut_qm_before_after.jpg`, `recut_nc_before_after.jpg` | Before against after: the gameplay camera, far at 55 m, two frames from the hunt film, the cut (paper, lantern dark, flat black), and the head and stamps. |
| `recut_portraits_qm_nc.png` | The new heads at plate, HUD and stamp sizes. |

### Checks (on `harbourcut`, after the last cut)

| Command | Result |
|---|---|
| `--endless-check --area=harbour --harbour-hunt-check --seed=43` | `ENDLESS_HARBOUR_HUNT checks=28 failed=0` (`20261208-175504`) |
| `--endless-check --area=harbour --harbour-folk-check --seed=43` | `ENDLESS_HARBOUR_FOLK checks=14 failed=0` (`20261208-175514`) |
| `-Check import` | PASS (`20261208-175523`) |
| `--endless-probe --area=harbour --harbour-hunt-film --seed=43` (3440x1440) | `HARBOUR_HUNT_FILM ok=true`, all 10 lines ok (`20261208-175431`) |
| boss gallery, both kinds (3440x1440) | PASS, with no script errors (`20261208-175408`) |

### How they read now

- **In flat black.**
  - **The Master** is the only tall, narrow Exterminator with a pole and a flag above him and the three points of a hat. He is told from everyone at every size.
  - **The Caster** is low and wide, with a round brim. Walking, his net makes a big lump at his side. Spread, it shows a lattice even in silhouette. He can still be taken for the Executioner's bulk when he is neither carrying nor spreading the net.
- **In light masses.**
  - **The Master:** a yellow flag at the top; a pale face and curls under a pale-edged hat; white bands; the chain's arc to a teal lock. None of the others has this pattern.
  - **The Caster:** a striped pale beard under a pale ring of brim, and a pale lattice with a row of teal leads.
- **In the game.**
  - At 3440 and in the lit pool both read at once.
  - From 34 to 55 m the flag and the staff tell the Master. The ring, the beard and the net tell the Caster.
  - At 70 m:
    - the Master is still a staff and a flag over a pale face;
    - the Caster is still a pale brim ring, a beard and a net at his side.

### What reads weakest, honestly

- **The Master turned three-quarters** (yaw near +0.7, the far side of the turn):
  - his head is small and less clear, and the staff passes close to his cheek;
  - the flag stays above the hat.
- **The Master in lantern's dark.**
  - Out of the pool his pale prints grey and flat. The face, wig and bands hold up, but the chain thins to a faint line.
  - The grey of his pale is close to the grey of the hatched quay.
- **His strut.** The thrown-up knee barely shows under the skirts of his coat from the game's camera. The walk reads as upright and proud more than as strutting.
- **The Caster from behind.** In the haul (aimed, so he turns his back) he is a black back under a hat ring with a rope. Only the brim, the flap and the rope tell him there; the beard and net are hidden.
- **His net in flat black.** Carried, it is a solid lump. It reads as a net by its pale cords and teal leads, not by its outline.
- **His cast.** Once the net has left him, in `throw0`, `throw1` and `payout`, he is the hat, the beard and a rope out of his fist. The thrown net token carries the moment, not the figure.

### Still to draw

- Everything listed under "Still to draw" above is still to draw: the hull going down, and the announce pages.
- **The props.**
  - The deck fire's tongues still read a little as spikes far off.
  - The drag marks are four straight scores.
  - Both were optional here and were not touched.
- **A clearer three-quarter head for the Master.** The hat brim could be tilted up on the far side, with the curls widened, so his face keeps its pale mass when he turns away.
- **A pale mark for the Caster's back.** For example the net's cork line or a pale sou'wester flap across his shoulders, so the haul from behind is his alone.

## Second pass (Opus, 2026-12-08)

The director's word on the recut, merged as `539ec77b`: the Master now reads; the Net-Caster still reads by his pale marks alone. In flat black he was a low, wide blob, and from behind, in the haul, he was plain. This pass gives him one feature of his own outline, and gives the Master the clearer three-quarter head proposed above. `horde` was merged in first (a fast-forward to `539ec77b`, which holds `9a5561d1`).

It is art only. Pose names, actions, AIMED, SHOWN, SCALE, SIZE, FAR and all behaviour are unchanged. No check was touched. The deck fire, the drag marks, the hull and the announce pages were left out, as asked.

### What changed

**The Net-Caster's cork line** (`net_caster_meshes.gd`, `_corks`).
- **What it is.** A heavy rope coiled twice into a hoop, threaded with six big pale corks, each a little different, one split. It hangs from his left shoulder beside the hat and clear of it.
- **How it reads.**
  - In flat black it is a ring with a hole, standing out of his outline by the hat. No other Exterminator has one: the Master has a pole and flag, the Executioner an axe head, and the Rat-catcher a box.
  - In light masses it is a beaded ring of pale corks.
- **Why not a creel or a lobster pot.** A box on his back would be the Rat-catcher's cage again, and the sou'wester's flap covers most of his back from behind.
- **Where it sits.** On the hide's shoulder ring (`h.at(3.6, PI, 0.42)`), moved 1.20 m out to his left and 0.30 m down, tilted -30 degrees.
- **Per-pose keys.** Two new keys, documented in the POSES comment, move it:
  - `corks` moves the coil by (out to his left, up, back);
  - `slant` sets its tilt.
- **In the haul.** `haul0`, `haul1` and `haul2` swing it further out and back (`corks` (1.15, -0.30, 0.25), `slant` -38). Seen from behind, it hangs at his left side as a whole ring of corks instead of hiding under the brim.
- **Fallen.** In `fall` it has slid off and lies in its hoop on the stone by his right hip, clear of the net heap.
- **Head and stamp.** The `net_caster` head in `portraits.gd` has the coil behind him, at his left: two dark rope bands and three big pale corks. The stamp in `woodcut.gd` is derived from it. Five small corks read as a cog, so there are three.

**The Master's three-quarter head** (`quarantine_master_meshes.gd`).
- **Curls.** The wig's curls are bigger, lower and set further out (radius 0.19 to 0.23, was 0.165 to 0.20). From the far side they still frame his face.
- **Powder.** The powder on the skull is wider (0.62 + 0.62 sin, ten columns, was 0.55 + 0.52 sin, eight).
- **Hat.**
  - `COCKED[0]` is 0.30 (was 0.17), and the hat is rolled -10 degrees on its fore-and-aft axis. It sits down over his left brow and lifts its far brim off his right.
  - It is also turned 0.06 rad about the vertical, so the lifted corner stands off the face.
- **Staff.** It stands 0.16 m further out to his right in every pose that holds it at his side: the walk, `halt`, `proclaim0` and `proclaim1`, `brand`, `aloft`, `hurl`, `after`, `ward0` and `ward1`. It no longer crosses his cheek when he turns.

### Commits

- `986ece26`: the cork line, the coil on the Caster's head and stamp, and the Master's three-quarter head.
- The crops and this section, in the commits that follow it.

### Crops (`films/art/recut2_*`, beside the `recut_*` ones, 3440x1440, seed 43)

The figures come from the boss gallery (rendered, run `20261208-182226`, shots `cut3_*`). The before is the first recut's gallery (`final_*`, run `20261208-175408`). The hunt film is run `20261208-182248` after this pass and run `20261208-175431` before it.

| Crop | What it shows |
|---|---|
| `recut2_qm_view13_3440x1440.jpg`, `recut2_nc_view13_3440x1440.jpg` | The gameplay camera's view, whole. |
| `recut2_qm_far_55.jpg`, `recut2_nc_far_55.jpg` | 55 m at native pixels: the first recut above, this pass below. |
| `recut2_nc_haul_from_behind.jpg` | The haul from behind. Top: the hunt film's frame 06, first recut against now. Bottom: the gallery's 55 m view of the haul from behind, doubled. |
| `recut2_qm_three_quarter_head.jpg` | The Master turned 0.7 on the gameplay camera, first recut against now, at native pixels. |
| `recut2_nc_poses_1`-`3.jpg` | Every Net-Caster pose at full size, each with the cork line. |
| `recut2_silhouettes.png` | Flat black, beside the Rat-catcher, Doctor, Executioner and Piper, as in `recut_silhouettes.png`. The Master: `walk0`, `walk0` turned, `proclaim1`, `raise0`. The Caster: `walk0`, `shake0` turned, `measure0`, `haul0` from behind. |
| `recut2_light_masses.png` | The same cells with only their pale, teal, red and yellow masses lit. |
| `recut2_portraits_qm_nc.png` | The heads at plate, HUD and stamp sizes. |

### Checks (on `harbourcut`, on the committed code)

| Command | Result |
|---|---|
| `--endless-check --area=harbour --harbour-hunt-check --seed=43` | `ENDLESS_HARBOUR_HUNT checks=28 failed=0` (`20261208-182857`) |
| `--endless-check --area=harbour --harbour-folk-check --seed=43` | `ENDLESS_HARBOUR_FOLK checks=14 failed=0` (`20261208-182906`) |
| `-Check import` | PASS (`20261208-182853`) |
| `--endless-probe --area=harbour --harbour-hunt-film --seed=43` (3440x1440) | `HARBOUR_HUNT_FILM ok=true` (`20261208-182248`) |
| boss gallery, both kinds (3440x1440) | PASS, with no script errors (`20261208-182226`) |

### How they read now

**The Net-Caster.**
- **In flat black.** The ring by his hat is his alone at both sizes in the silhouette sheet. Walking, measuring and turned he is a low blob with a hooped handle at his shoulder; from behind in the haul the ring hangs at his left side.
- **At the gameplay camera and at 55 m.** The pale ring of corks shows at once beside the brim.
- **From behind, in the haul.** He was a plain black back. Now a pale ring of corks hangs at his left, in the film and at 55 m.

**The Master turned away.** At yaw 0.7 the curls frame both sides of his face, and the staff stands clear of his cheek. The pale mass of his face is larger than in the first recut.

### What reads weakest, honestly

- **The Caster from the front, in flat black.** A ring over one shoulder of a low, wide blob can read as the handle of a bag or a kettle. It is his own, but it is not yet a fisherman's shape.
- **The Caster's ring at small size.** At the smallest silhouette size it sits near the Plague Doctor's crook. The Doctor's loop is on a long stick and the Caster's is on his shoulder, so they part, but not by much.
- **The Caster in lantern's dark.** The corks print grey and can look like blocks or chunky chain links rather than cork.
- **The Caster in `flinch` and `fall0`.** The coil swings mostly behind him and is largely hidden.
- **The Master's hat turned away.** It still shows as a tall dark wall in the turned view. The gain on his face is moderate, not dramatic.
- **The Master in lantern's dark.** As before, everything of his prints grey.

### Still to draw

- **Left out of this pass:**
  - the deck fire;
  - the drag marks;
  - the hull going down;
  - the announce pages.
- **The cork coil as a fisherman's shape.** If the coil should read less like a bag handle, it could be hung lower and flatter, as a looped float line over the shoulder.
- **The Master's hat from behind.** A pale underside on the far brim would break the dark wall of the hat when he turns.

## Art: the Harbour pages (Opus, 2026-12-09)

The two arrival pages that were still stand-ins are now drawn:
- `announce/quarantine_master.gd`;
- `announce/net_caster.gd`.

Each keeps `bone_burner.gd`'s contract and beats unchanged: rise 0.42, catch 0.92, draw 2.17, hurl 2.33, strike 2.5, tear 2.84, end 3.2. The heads and stamps in `portraits.gd` were not redrawn. Branch `pages`, commit `d1de9f7a` plus the follow-up.

### What each page shows, and his act

**The Quarantine Master.**
- **Entry.** His flag comes down over the street as a black curtain, its folds rising in bone. The light of his proclamation breaks out behind it as rays from behind the hat. These rays are the page's only ground.
- **The bust.** He rises chest first:
  - a great tricorn, its brim laced in bone, over three periwig rolls a side;
  - a dark face looking down its nose, with level lids, a nose ridge and a set mouth, closed by a lit jowl and a thinner far cheek;
  - the bands at his throat and the chain of office.
- **The hand.** His fist, at the end of a lace-cuffed arm, holds up the harbour's padlock, open. The lock is the one teal thing on the page.
- **His act.** At 2.17 he draws back, and at 2.33 he throws. The lock flies, and at 2.5 it claps shut on the page at (440, 250), right of his face and well off it. The blow is a bone frame with the black lock in the middle. The page then cracks out from the lock like a pane, 17 plates. The lock drops through the hole and the shards fall after it.

**The Net-Caster.**
- **Entry.** The sea comes up over the street, black with a bone foam edge. The street shows above it until 0.25 s. Then it breaks at the page's corners: a big curling wave at his near side and a smaller, lower one at his far side. These waves are the page's only ground.
- **The bust.** He rises shoulders first, in a low oilskin smock:
  - a sou'wester, long down his neck and dipped in front, its brim lit along the edge;
  - two glints of eye in the shadow, a lit nose ridge;
  - the great bone beard. A moustache line parts the beard, a few long grooves run down it, and it ends in ragged locks.
  - a coil of line hung from his near shoulder, with a frayed tail.
- **The hand.** He holds up his net, gathered in his fist and hanging in front of him. It is a black bag of diamond mesh, and its leads are the one teal thing on the page.
- **His act.** At 2.17 he swings it back, and at 2.33 he casts. It flies open, flat at first and then round. At 2.5 it lands at (470, 290), right of him and off his face. The blow is a bone frame with the black net and rays.
- **The tear.** The net lies on the page, and the hand-line runs back to his fist. The page tears along the mesh (88 pieces): the meshes are hauled into his hand, smallest last. The rest of the page falls after them.

**Same man.** Each bust is the man of his street figure and HUD head.
- **The Master.** He has the same tricorn, rolls, bands and chain. On the page the street figure's staff is swapped for the lock, because the lock is his act.
- **The Caster.** He has the same sou'wester with its long back flap, the same beard, and something hung at the shoulder.
- **One difference: the Caster's coil.** In the HUD head and on the street it is a ring of corks by his far cheek. On the page it is a coil of line on his near shoulder. At page size a cork ring read as a broken bracelet. Redraw the head only if the user wants the two to match exactly.

### Crops (`films/art/`, 3440x1440, seed 43, run `20261209-013907`)

| File | What |
|---|---|
| `quarantine_master_page_still_1900_3440x1440.jpg`, `net_caster_page_still_1900_3440x1440.jpg` | The still. |
| `*_page_strike_blow_2500_*`, `*_strike_cracks_2600/2750_*`, `*_strike_net_2600/2750_*` | The blow frame, then the strike lying on the page. |
| `*_page_tear_through_2920_*`, `*_page_tear_thrown_3000_*` | The tear going through, and thrown. |
| `quarantine_master_page_film_sheet.jpg`, `net_caster_page_film_sheet.jpg` | Twelve moments, 0.1 s to 3.0 s. |
| `quarantine_master_page_before_after.jpg`, `net_caster_page_before_after.jpg` | The stand-in beside the page, the still and the face at full size. The stand-in frames are from run `20261209-005212`. |
| `harbour_pages_beside_doctor_bone_burner.jpg` | Both pages beside the Doctor's and the Bone-Burner's at 0.5, 1.9, 2.4, 2.5, 2.75 and 3.0 s. |

At 16:9 (2560x1440, run `20261209-013200`), both names stay clear. The waves shrink to fit, the net and the lock land inside the page, and the film is ok.

### Ink of the still (1.9 s, 3440x1440)

| Page | Bone | Teal | Black |
|---|---|---|---|
| Plague Doctor | 13.5% | 0.66% | 81.3% |
| Bone-Burner | 11.8% | 0.94% | 83.9% |
| **Quarantine Master** | **12.7%** | **0.46%** (the lock) | 83.7% |
| **Net-Caster** | **12.5%** | **0.22%** (the leads) | 84.9% |
| QM stand-in | 6.6% | 12.3% | 79.9% |
| NC stand-in | 6.6% | 12.5% | 79.8% |

### Cost (`--announce-film=cut`, run `20261209-013907`)

| Page | Worst drawing, half 640 / 860 | Triangles | Tear pieces | Worst play frame |
|---|---|---|---|---|
| Plague Doctor | 9.9 / 8.2 ms | 8300 | 2 | 60.6 ms |
| Bone-Burner | 6.7 / 9.9 ms | 8108 / 8600 | 9 | 48.9 ms |
| **Quarantine Master** | **2.6 / 2.4 ms** | **3235** | 17 | 49–61 ms |
| **Net-Caster** | **2.6 / 2.6 ms** | **5048** | 88 | 49–56 ms |

Both pages cost well under the Doctor's. The worst play frame swings 49–64 ms from run to run for every page, the Doctor's included. That frame is the screen capture at the tear, not the drawing.

### Checks (on `pages`, after the last cut; horde had not moved from `66ae5e77`)

| Command | Result |
|---|---|
| `-Check import` | PASS (`20261209-014013`) |
| `--endless-check --area=harbour --harbour-hunt-check --seed=43` | `ENDLESS_HARBOUR_HUNT checks=35 failed=0` (`20261209-014021`) |
| quick suite | `CHECKS_QUICK checks=138 failures=0` (`20261209-014037`) |
| rendered film of both pages, 3440x1440 | `ANNOUNCE_FILM ok=true`, no script errors (`20261209-014043`) |

### What reads weakest, honestly

- **The Master's face.** It is a dark face drawn only with slivers: lids, nose, mouth and two cheek lines. It reads as a stern face under the hat, but it is quieter than the Bone-Burner's grille, which is one strong idea. The two cheek lines with the mouth between them make a bowl.
- **The Master's bands.** The two bone tabs at his throat, under the chain, can be taken for buck teeth when the sheet is small.
- **The Master's ground.** His rays are the Bone-Burner's device of light behind the head. Side by side, the two pages share a ground; only the flag entry is his alone.
- **The Caster's face.** It is nearly all beard. His look comes only from two eye glints and the moustache line. Without the sou'wester the bone beard could read as any old man, a wizard or a Father Christmas. The sou'wester's crown is a plain black dome.
- **The Caster's coil.** At small size the three loops of line can still read as bangles.
- **The Caster's tear at 3.0 s.** The hauled hole reads as a burst star with the net in it, more than as meshes pulled in. The haul shows best in motion.

### Still to draw

- If the head and the page should match exactly, the Caster's HUD head could carry the coil of line in place of the cork ring.
- From before: the deck fire, the drag marks and the hull going down.

### Second pass (Opus, 2026-12-09, after the director's review)

**The Quarantine Master.**
- His bands are now falling bands. Each tab is about 2.6 times as long as it is wide, with a split between the two.
- They hang from below the collar, well clear of the mouth, and run down his chest over the chain and past it.
- The chain's sag is lifted a little so more of the tabs shows below it.
- The bottom of the tabs keeps 30 units clear of the name, at 21:9 and at 16:9.

**The Net-Caster.**
- **The coil is gone.** It read as bangles on a wrist, and a sling across the chest would have run under the beard into the name. His near shoulder now carries the sou'wester's back brim and two lit folds.
- **The sleeve.** His raised arm now comes out of the smock at the far shoulder. It is lit down its inner side to a turned-back bone cuff under the fist, with a crease at the elbow. The net hangs from the front of the fist, clear of the cuff.
- **The fist after the throw.** It now stays raised, holding the hand-line, above and to the left of the net rather than inside it. The flying net's streaks now point back up the way it came.
- **The landing.** The net lands at (500, 300) at 21:9 and at (460, 300) at 16:9, to give the fist room.
- **The waves are water.** At each corner a big wave and a small one breaking in front of it:
  - a broad crest lit up to 42 units, curling in at the lip;
  - a row of spray notches breaking off the crest, with drops flung beyond;
  - three inner lines following the curl;
  - the face lit in two strokes.
  A low swell line runs across the foot of the page at about y 558 and passes behind him, tying the corners together. It stays outside the name.
- **The sou'wester.** It now has a long back brim flaring out and down over his neck and near shoulder, much longer than the short dipped front brim. The brim's outline is concave and lit thick, with a hem and a row of stitching. The hat names him without the beard.

**Ink of the still at 1.9 s:**

| Page | Bone | Teal | Black |
|---|---|---|---|
| Quarantine Master | 12.8% | 0.46% | 83.6% |
| Net-Caster | 14.5% | 0.22% | 82.9% |

**Cost** (worst drawing at half 640 / 860, triangles, tear pieces):

| Page | Worst drawing | Triangles | Tear pieces |
|---|---|---|---|
| Quarantine Master | 3.2 / 2.6 ms | 3203 | 17 |
| Net-Caster | 3.9 / 3.7 ms | 5604 | 88 |

**Films and checks:**
- The sheets in `films/art/` are remade from run `20261209-015851`: stills, strikes, tears, film sheets, both before/afters and the four-page sheet.
- The 16:9 run is `20261209-015758`.
- Checks:

| Check | Result | Run |
|---|---|---|
| `-Check import` | PASS | `20261209-020003` |
| Harbour hunt check | `ENDLESS_HARBOUR_HUNT checks=35 failed=0` | `20261209-020007` |
| Quick suite | `CHECKS_QUICK checks=138 failures=0` | `20261209-020018` |
| Rendered film of both pages | `ANNOUNCE_FILM ok=true`, no script errors | `20261209-015851` |

**What reads weakest now:**
- **The Caster's waves.** Their crests curl into a thick hook ending in a knob. They read as Hokusai water, but they are stylised. At 16:9 they shrink to half and sit low in the corners.
- **The Caster's back brim.** With the brim's lit inner edge and the stitching beside it, the flare is three long parallel lines on the near side. It can read as a cape over the shoulder as much as a brim.
- **The Caster's fist after the throw.** At 16:9 it sits close to the net's rim.
- **The Master's bands.** They now read as bands, but they are short of the chest's foot, because the name sits there.
