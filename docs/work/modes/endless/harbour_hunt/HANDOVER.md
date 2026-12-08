# Handover: the Harbour's Exterminators

Branch `harbourhunt` (worktree `C:\Users\Home\Documents\plaag-harbourhunt`, cut from `horde` after the Harbour's streets landed).
A Neon code lane built the Quarantine Master and the Net-Caster, their check and their film. Neon's quota ran out before it wrote this handover. Opus (the director) then reviewed the work, ran it, fixed the film, merged `horde` in, and wrote this.

No art was made in that lane: both wore stand-in figures and stand-in tokens. Opus has since cut their own; see "Art (Opus, 2026-12-08)" at the end.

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