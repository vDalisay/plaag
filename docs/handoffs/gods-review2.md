# Final review of the second beta round (`gods`)

An Astra reviewer (gpt-6.3-astra, xhigh) read `f6160460..2324a429` read-only against `docs/work/gods/feedback_beta2.md`, ADR 0016-0018 and plan 05, and the records commit `13afc2e2` after it. It ran nothing, so every finding came from reading. Opus checked each one in the code and fixed what held; the fixes were run here.

## Findings and what became of them

| # | Finding | Held? | Change |
|---|---|---|---|
| 1 | The Hellmouth's claim of a house resident read `victim.infection`; a Townsperson keeps it as `_infection`, so the claim stopped with a script error before it counted the death or took the corpse away. | Yes | `pale_rider.gd claim()` reaches the Infection by its node, as `_cut` does. |
| 2 | A Landmark's, Bonfire's or Gallows's keepers had leave to fight from their first minute, so a company of them could strike before the first boss. | No | Tried and reverted. T2 is about the ordinary town; a rite's keepers are an encounter the player walks into, as an Elite is, and an Elite also strikes before the first boss. Without leave the keepers flee the swarm like townsfolk, so an early Landmark failed with "Keepers scattered" and the Gallows counted 2 kills (the quest tour caught both). `crowd.gd` says why at the rule. |
| 3 | Banishing an offered Wyrm level after the hatch burnt the Wyrm: it stayed hatched, its cards closed for the Run, and no Egg came back. | Yes | `round.gd forgo()`: a Banished hatched Wyrm is lost as a trade loses it, back to an Egg at 0 of 500 that may be offered again; its held rats stay held (W1). Every other card still burns. New check in the Beasts route. |
| 4 | After the Wyrm's Wrath was beaten the oath stayed, so Movement still called Sacrifice on a Wyrm that was an Egg again: Movement did nothing for 500 kills. | Yes | `movement.gd sworn()`: Sacrifice stands in for Movement only while a sworn Wyrm is hatched (W3). New check in the Beasts route. |
| 5 | A second bleeding blow while a bleed ran gave the bleed to the second attacker, and the review route asserted that. | Yes | `lead_rat.gd`: a running bleed keeps whoever opened it (D1); the new blow still refreshes its ticks and damage. `tests/boss_review.gd` now asserts the Butcher. |
| 6 | A walker sent back to the pool kept its leave to fight, so a kick begun before a rite ended could land after. | Yes | `crowd.gd _send_off()` clears `may_fight`; it is set afresh when the walker is placed again. |
| 7 | A Surge held through a stun or a gnaw bought a second ride without a new press. | Yes | `pale_rider.gd tick()`: a stun or a gnaw makes the Rider wait for the Surge to be let go (R2). |
| 8 | The Knight and the Midwife stopped inside their reach even with a wall between them and the Lead Rat, and could not strike or walk round. | Yes | `elites.gd walk()`: they stop only when they see the Lead Rat; otherwise they keep walking round (T5). |
| 9 | The Rider struck any winding attacker in guard reach ahead of the nearest enemy. | Yes | `pale_rider.gd _guard()`: the enemy nearest the Lead Rat, whatever it is doing (R1). |
| 10 | One press sped the picker but not the legendary's awakening after it, and a press was worth only 1.5x at 30 FPS. | Yes | `awakening.play()` takes the picker's haste; `picker.gd` caps a long frame before it applies the haste (P1, P2). |
| 11 | Only Blight hands chose by rarity; a Landmark's or a Chest's rare card closed in 0.26 s. | Yes, in part | `picker.gd`: every hand's chosen card goes by its rarity (P2). The two-card Chest still paces by the card clicked; not changed. |
| 12 | A rite's keepers were named "a Chest guardian" in Slain by. | Yes | `slayer.gd`: "a keeper of the rite". `plates.gd` no longer gives keepers the soldier's head (a Chest's guardian is a recruited guard and keeps it). |
| 13 | Walk on restored two pending Trophies of one kind as one. | Yes | `round.gd` restores pending Trophies by count. |
| 14 | Caffa, a pig, a rooster, the Wild Hunt and the Blazing Star have no head in Slain by. | In part | `results_panel.gd`: Caffa shows the trebuchet's stamp. The others print their name alone; heads for them are art still to cut. |
| 15 | A later level's text repeated the second level's ("Every 6.4 s, then every 5 s." at level 3); Heart and Iron Pelt said "The same again." | Yes | `picker.gd _next_level()` says only the level offered; `heart.tres` and `skin.tres` say their numbers (P3). |

The reviewer's test gaps stay as it listed them, apart from the two new Beasts checks and the bleed's opener.

## Checks

Every route on the fixed build, headless, Godot 4.6.3, two at a time at most, seed 43:

| Route | Result |
|---|---|
| quick | PASS |
| `--endless-check` | 357 / 357 |
| `--rites-check --wrath-check` | 72 / 72 |
| `--rites-check --colony-check` | 13 / 13 |
| `--rites-check --beasts-check` | 19 / 19 (two new: Banish returns the hatched Wyrm to an Egg; a sworn Egg gives back Movement) |
| `--rites-check --trade-check` | 14 / 14 |
| `--rites-check --quest-tour` | 41 / 41 |
| `--boss-review` | 28 / 28 (the bleed keeps the Butcher who opened it) |
| `--clock-review` | 8 / 8 |
| `--boss-timeline` | 14 / 14, 13 arrivals by 900 s, harmless_hits=0 |
| `--church-check` | 6 / 6 |
| `--town-check` | 26 / 26 |
| `--areas-check` | 55 / 55 |
| `--surge-check` | 4 / 4 |
| `--harbour-folk-check --area=harbour` | 14 / 14 |
| `--harbour-hunt-check --area=harbour` | 35 / 35 |

Before the fixes, rendered at 1920×1080: `--boss-review --film-check` 25 / 25 three times (the dash's furrow), `--clock-review --film-check` 12 / 12 (Slain by with the Knight's, Cerberus's and the Watch's heads).

Late street, alone on the machine, on `13afc2e2` before these fixes (run `20261214-012604-26632-cbbf1c21`), the same probe as the first review: **150.35 FPS**, frame p95 12.69 ms, render CPU p95 1.77 ms, GPU p95 2.19 ms, crowd work p95 5.5 ms (first review: 87.56 FPS, p95 19.49 ms). The fixes add no work per frame to that street: the Rider's guard got simpler, and a blocked Elite walks instead of standing.

## For the user

- The settled clock table (T1) gives Journeymen and Anointed no minute, so they no longer come in an ordinary Run. Keep it so?
- Rib Cage → The Flagellants, the C2 proposal in `docs/work/gods/curse_review.md`, waits for a yes.
- The Elites' and the Watch's heads in Slain by are Opus's own cut, below the density of the boss heads traced from the supplied portraits. Drawings to trace would lift them.
- Still to cut: heads for a pig, the rooster, the Wild Hunt and the Blazing Star in Slain by; the dash's thrown particles beyond the furrow; the flying Wyrm's great wings.
- The records leave three small things: feel-and-telling decision 14 does not name Slain by or its buttons; ADR 0017's title still says the town answers strength, though its staircase is gone; the Houndmaster's street toast says "The Houndmaster" while Slain by says Cerberus.
