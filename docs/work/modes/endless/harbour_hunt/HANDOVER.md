# Handover: the Harbour's Exterminators

Branch `harbourhunt` (worktree `C:\Users\Home\Documents\plaag-harbourhunt`, cut from `horde` after the Harbour's streets landed).
A Neon code lane built the Quarantine Master and the Net-Caster, their check and their film. Neon's quota ran out before it wrote this handover. Opus (the director) then reviewed the work, ran it, fixed the film, merged `horde` in, and wrote this.

No art was made. Both wear stand-in figures and stand-in tokens.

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