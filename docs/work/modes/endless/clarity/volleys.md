---
type: handoff
title: Reading the hunter attacks
description: Escape routes and timing for the hunter and Church patterns, with captures from the running game.
---

# Reading the hunter attacks

[Title screen and poses](../../../ui/menus/title-oak.md) · [Fumigator cloud and street changes](woodcut-playtest.md) · [Earlier playtest changes](playtest.md)

A hunter shows its usual move first. On the second opportunity it can use a special, with three regular turns between later specials. A normal attack can still go ahead when the Executioner cannot find a clear route. A Ward, loss of the target or defeat cancels pending marks. The Hourglass freezes the sequence. A hunter that completes a special is exposed for 1.65 seconds. Journeymen keep the shorter fights.

The first hit that gets through or uses padding protects the Lead Rat from the rest of that special. Dodging the first wave leaves the later ones dangerous. Followers remain vulnerable on every beat.

| Hunter | What to watch for | How to escape |
|---|---|---|
| Executioner | [He steps back and marks a street](woodcut/street-warning.jpg) for 1.65 seconds, then [charges](woodcut/charge.jpg) in 0.68 seconds. Walls and the view limit the path. | Step sideways or cross behind him. The Colony steers toward the nearest side. |
| Plague Doctor | Four bottles land 0.46 seconds apart. Each position locks when its ring appears. | Keep moving and avoid doubling back through a fresh warning. |
| Piper | [Three notes](woodcut/notes.jpg) sweep across a fan in separate cones. | Stand between notes or follow one that just landed. |
| Rat-catcher | Five falling traps form a crescent. | Slip out through its open back. |
| Quarantine Master | A row of posts drops with one post missing. | Run through the gap or step clear of the row. |
| Net-Caster | Two pairs of weights land on opposing sides of the player. | Hold the middle or leave diagonally. |
| Gravedigger Captain | Six eruptions travel past the first marked position. | Cut across the line. |
| Bone-Burner | [Five falling embers](woodcut/fire-ring.jpg) surround an opening. A second blow takes the centre. | Wait in the opening, then leave after the first impacts. |
| Field-Burner | Two slanting fire lines have openings on opposite sides. | Move behind the first line before the second lands. |
| Mother of Cats | Two paw strikes cross the same spot on different diagonals. | Move off both diagonals or return through the first. |
| Rat-Knotter | A forward swing, then a backswing. | Move to a flank or cross into the side he just struck. |
| Fumigator | A large ring fills with smoke for 4.2 seconds. | Clear the rim and stay outside until it disperses. |

## Church encounters

The Reliquary lights the nearest candles in sequence. Snuffing one cancels its pending flare. The Bell sometimes repeats an outward toll through the same openings after two and four penitents. When two chains have broken and none are active, the Inquisitor can march three crosses across the Colony. The Cherub’s later lion pattern turns through four compass points, leaving diagonals open. Each of the Forsworn’s three late cuts takes a fresh aim and leaves a burning lane. The Archangel alternates strips in phase two and turns each volley by 60 degrees in the final tempest.

## Evidence and limits

In the isolated Windows game on seed 43, run `705ef99b` started the Executioner with 100 followers, then played the Doctor, Piper and Bone-Burner on the same street. All four reached recovery. Those frames show the warning geometry and timing with a stationary player. The player was invulnerable during filming.

The temporary controls in run `6c689005` selected attacks on the actual hunters and Church encounters. All 73 checks passed. They covered windups, kills and safe positions, Ward cancellation, the moving charge front, evading the first flask, a single landed wound per volley, and the six Church sequences ending cleanly. The Forsworn produced three cuts and three burning trails. The controls were removed before export. These are staged situations. Their frequency and difficulty over a complete campaign still need playtesting.

The [performance measurements](woodcut-playtest.md#performance-remains-open) predate the final attacks. The charge uses a native sweep through the followers and simultaneous circles share one pass. No sustained 120 fps result has been established.
