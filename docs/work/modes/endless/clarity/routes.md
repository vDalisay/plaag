---
type: handoff
title: Pursuing Drumbeat on two Town streets
description: Live choices, costs and travel during paired Town detours and an isolated payment stress check.
---

# Pursuing Drumbeat on two Town streets

12 December 2026 · [Review board](progress.md) · [Clarity and discovery](README.md)

**When is the detour worth it?** On seed 43 the next two free hands would have finished Drumbeat anyway. On seed 1 the second half never appeared in those hands. A player who found the Frenzy Landmark could buy certainty on either street. A player who waited kept the Adults and Swift Paws. In both paid routes the Landmark alone finished the recipe. A second stop at the Altar was optional.

## What appeared after the fork

Each row starts with Gnaw and Swift Paws. Bold names are the actual picks. The free route went straight to two free Blight hands. The detour visited a Frenzy Landmark and a Frenzy Rat Altar before opening a guarded Chest.

| Town seed and route | Blight 3 | Blight 4 | Drumbeat |
|---|---|---|---|
| 43 · Free | **Surge Shockwave**, Drawn Sinew, Bad Supper | Contagion, Bloaters, **Surge Shockwave** | Blight 4 |
| 43 · Detour | **Tail Flail**, Gorge, Cleanse Breaker | **The Press**, Carrion Tide, Second Helping | Landmark |
| 1 · Free | **Surge Shockwave**, Dark Young, Deep Blight | **Blight Litter**, Black Wings, Weeping Sores | Still one stack short |
| 1 · Detour | Thick Hide, Quarantine, **Forked Teeth** | **The Press**, Black Wings, Thick Hide | Landmark |

The two detours started with the same four-Adult purchase of two Surge Shockwave stacks. The Rat Altar then took Swift Paws and the price of one replacement. Each Chest gave its first free prize. The pair on seed 43 went into the Colony together.

| Seed | Altar | Chest | Total paid | Frenzy weight at start → Landmark → Altar → Chest |
|---|---|---|---|---|
| 43 | Drawn Sinew · 8 | Long Teeth + Forked Teeth | 12 Adults | 1.73 → 2.24 → 2.51 → 2.51 |
| 1 | Surge Reach · 4 | Dead Carts | 8 Adults | 0.54 → 0.70 → 0.79 → 0.79 |

Seed 1 stayed below the neutral family weight of 1 after both stops. A weak Lean can still deliver a desired pick. The Chest changed the available combinations without pulling the family weight. The two routes consumed different rolls and held different stacks. These examples cannot isolate how much of the difference in later hands came from the Lean.

## How long the approaches took

| Seed | Landmark | Altar | Chest | Total on foot and in combat |
|---|---|---|---|---|
| 43 | 10.8 m · 3.5 s | 7.1 m · 1.7 s | 8.5 m · 5.3 s | 26.4 m · 10.5 s |
| 1 | 11.9 m · 3.3 s | 8.1 m · 1.7 s | 11.1 m · 5.4 s | 31.1 m · 10.4 s |

These are local approach times. A temporary driver used the live Town Round with 180 extra Adults, ordinary arrivals and Church hours disabled, invulnerability and a stronger Bite during the detour. The Area clock started at 132 s. Each site was staged with the Lead Rat about 10 m away. The driver steered, sent the swarm, fought the keepers and guardian, held the Altar interaction and claimed real offers. It requested hands 3 and 4 explicitly and took the first safe Frenzy choice when available. Starting positions, family assignments, Adults and site access were supplied. Search, travel between sites and time choosing cards are excluded.

The next useful playtest is whether a player with one Surge Shockwave stack would walk past a visible Chest for a distant Frenzy Landmark. Record how many Adults survive the trip and whether a free hand completes Drumbeat on the way. These two examples do not justify making Chests more common.

| Seed | Free run | Detour run |
|---|---|---|
| 43 | `20261212-013937-9352-c4add699` | `20261212-014020-33524-8ef53140` |
| 1 | `20261212-014103-28500-2bb428e4` | `20261212-014036-13960-449209b8` |

## A real price at the tenth bell

The same Rare double stack of Plague Tide appeared alongside a free Swift Paws in a staged 720p Town Round. A deliberately narrow pool held the cards constant. With 40 Adults, 38 would leave two. With [37 Adults](playtest1/rare_37.jpg), the picker said one short, ignored a selection of Plague Tide and let the player choose Swift Paws. With [38 Adults](playtest1/rare_38.jpg), it said zero left. Taking Plague Tide granted two stacks and left the only Pup and Lead Rat alive. The HUD counts the Lead Rat as an Adult. The payment excludes the Lead Rat and every Pup. The footer now gives the spendable count. The earlier red lettering on black was hard to read. The new shortfall prints bone letters over the red.

A separate headless Town run repeated the purchase. With zero fighting followers the Lead Rat swiped a staged market villager five times and began feeding while the Adult count was still zero. One Pup was born and the two Pups matured into two Adults. The driver held the Lead Rat beside the villager and then over the body. Run `20261212-015613-2736-050758bc` shows recovery is possible in that state, with normal arrivals disabled.

In the same Round as the pictured offers, with Miasma and six stacks of Plague-bearers already held, [the Chest previewed Black Fog](playtest1/fog_last.jpg). Claiming the seventh stack woke it immediately. With Swift Paws made available, the next Chest replaced the capped stack. With no safe Perks left, the last Chest gave three Bones. The narrow pool makes this an eligibility check. It says nothing about the frequency of this prize. The final captured run was `20261212-015415-4496-736e0406`.

## Sixty-six deaths during the Piper’s warning

In `20261212-014202-37008-117c3f61`, a temporary driver assigned the closest 66 Adults the Bloater breed and called the live payment at the Lead Rat during the first note. It put the payment and a warning on the same frame at a 33 m view. No Landmark or Chest was opened. The Adult count fell from 271 to 205 instantly. The queue finished all 66 bursts in 0.63 s. The Lead Rat’s body briefly blended into debris while its crown and count, both warning edges and the northern bridge exit stayed visible. No burst hit an enemy in this run.

[After 49 bursts](playtest1/paid_04.jpg) · [After all 66](playtest1/paid_06.jpg) · [Piper review](../announce_reset/roster/README.md#what-the-piper-takes)

## Walking on after a trade

The scripted Town transition removed Swift Paws through the Altar’s sacrifice code, finished Black Fog by granting its ingredients and immediately pressed Walk on. That order exposed a timing issue. The last Evolution queued a camera effect that tried to use the old scene after it had closed. The callback now stops when its Round has left the tree.

Harbour retained Black Fog once, kept Swift Paws out of the inventory and quoted the base Rare price of eight. Both Abbey entrances had that same price. Runs `20261212-014759-9324-8c32b9cb` (Town, 51 checks), `20261212-015242-36388-9cd19ae7` (Countryside, 53) and `20261212-015341-22552-ffcdc918` (fresh Abbey, 13) ended with clean error logs. The Altar preview, cancellation and actual charge were exercised in the [recurring sites route](README.md) separately.

## Finding an exit in a busy street

| Encounter | First pass | After review |
|---|---|---|
| Town Watch | [The edge of the sweep blends into the friendly rings.](playtest1/guardian_before.jpg) | [The whole wedge uses the chosen enemy ink as soon as the warning starts.](playtest1/guardian_after.jpg) |
| The Granary | [Roof hatching breaks up the instruction.](playtest1/granary_before.jpg) | [The strip keeps the action, door count and timer together.](playtest1/granary_after.jpg) |

The after sequence used the same staged approach at 720p with 200 extra Adults, a real Chest fight, retreat and return. The driver steered left and right while sending Surge at the doors. It fired repeated wave, rupture and seep visuals through the live effects pool near the guardian and the objective. This adds visual pressure only. The exits, Lead Rat's crown, grain targets and quest text stayed visible. The doors themselves were partially obscured at the busiest moments. A quest marker now borrows a spare effect-fading slot within 26 m. All eight slots remain available to hostile warnings when needed.

Both `20261212-014829-35520-f751e24c` and `20261212-015208-35220-537689e6` passed 20 checks including returning to the same guard, returning for a prize and collecting it once.
