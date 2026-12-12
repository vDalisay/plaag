---
type: handoff
title: Reading the fight and hunting a build
description: What changed in Plaag, where to see it, the two draft strategies, and what the live checks establish.
---

# Reading the fight and hunting a build

12 December 2026 · [New boss attacks](volleys.md) · [Final title art](../../../ui/menus/title-oak.md) · [Woodcut and combat follow-up](woodcut-playtest.md) · [Window and fight captures](woodcut/window.html) · `codex/plaag-clarity` · based on `2d4aad08`

[December playtest fixes and Windows preview](playtest.md) · [Earlier late-game timing and HUD](performance.md) · [Nest and Perk cards](nest-cards.md) · [Review board](progress.md) · [Two Town routes](routes.md) · [Owner decisions](../../../../plan/03-clarity-and-discovery.md) · [Area detours](discoveries.md) · [Abbey](abbey.md) · [Boss gallery and art review](../announce_reset/roster/README.md) · [Reproduction commands](../../../../testing.md)

## A decision to try in the Town

Start with Gnaw and find a Frenzy Landmark. In the example below, Swift Paws is the way out if the Colony is thin. Paying 12 Adults buys two stacks of Surge Shockwave, finishes Drumbeat and leaves 64 fighting Adults. The red rays stay behind the card, clear of the header and tier. Try the same detour with Bloaters and aim Surge before stepping onto the prize.

![A free speed increase beside an offered double stack that wakes Drumbeat](playtest1/landmark_premium.jpg)

- Ordinary Blight hands remain free. The hidden Lean, family sites, started recipes, the Nest's Lock and a rare chance of a Legendary provide different ways to pursue a build. A Chest uses its own random stream. Its Perks still count towards recipes.
- A [Chest](playtest1/chest_free.jpg) offers one free prize. A pair means **both** cards. A double stack shows both marks. The one blind redraw charges the highest displayed tier. The second prize is binding. A [Rib Cage reroll](playtest1/rib_reroll.jpg) of a normal hand uses the Common Adult price and a reroll. The weapon bonus remains. The Chest does not charge a second fee.
- At a Rat Altar select a held stack, compare family trades, go back or leave. The account of gains used by Walk on loses exactly that stack. Porcelain Teeth rules out pure health purchases. Giving up an earlier health upgrade cannot undo its one-health limit.
- At the Gallows the count shows the earned tier and the next goal. A Cursed hand gets a safe alternative from the earned tier if possible, then a lower tier, then three Bones.
- Closest Adult followers pay first, including the last one if needed. The Lead Rat and Pups are excluded. The balance shown is the number left immediately after payment, before any new arrivals. Each paid death resolves at its own position.

## Can I steer the Run?

The draft probe paired the same 80 seeds, with the recorded Blight cadence and a schedule of Landmarks, Trophies and Altar opportunities. It used the real hand and trade pools. The bot that followed the offers reached 11 different forms. The bot pursuing a chosen form never locked in the wrong form. The last two columns measure the time to the first Abomination, among successful drafts.

| Strategy | By 7 minutes | By the end of the draft | Median | 90th percentile |
|---|---:|---:|---:|---:|
| Follow offers | 80/80 | 80/80 | 189 s | 225 s |
| Pursue a chosen form | 75/80 | 78/80 | 225 s | 405 s |

For a chosen form, a favoured family took 189 s at the median. An unfavoured family took 297 s. That 108 s gap gives the player a reason to hunt. Treat 78 successes as an estimate for a player who can reach and afford the trades. This probe assumes travel and payment, skips Chests, signature rewards and premium Landmark purchases, and stops when the form wakes. It cannot measure survival, fun or the effectiveness of the finished build.

For human tuning, repeat one seed with and without a family detour. Record the first hand that changes the plan, travel time, Adults left, first Evolution, and whether the price causes a retreat. On the second seed pursue the same family against its Lean. If both routes look identical by the first Church visit, reduce repeated recipe help before raising prices. If taking the free card feels automatic, try fewer lost Adults before giving premium offers more power.

## Reading a crowded fight

![Both edges of the Piper’s lane remain visible through the Colony](playtest1/piper_0026_note.jpg)

The Piper plants his feet and aims before the note can take followers. Capture opens at 0.99 seconds in a 1.65-second note. The warning shares its shape with the hit check. In the pictured frame 213 rats are counted over the Lead Rat. Ordinary reinforcements look for an escape direction and can wait once for 0.6 seconds in a closed position. Timed pressure and the Cordon keep their schedule.

Around the Lead Rat, the projected 0.8 seconds of travel and up to eight nearby danger regions, friendly ink thins after its first impression. Outer edges stay visible. Repeated nearby flecks, fire and smoke shrink and expire sooner. No damage values or attack radii depend on this drawing rule. A nearby signature quest can borrow a spare slot. [Before and after](routes.md#finding-an-exit-in-a-busy-street) shows the guardian and the Granary in a crowded Town. The first 1080p street probe at 45 m measured 59.64 and 46.09 fps. After the review, [four further laps](street.md) averaged 95.21, 106.09, 91.80 and 63.21 fps. **Sustained 90 fps remains open.** Population, traffic and background load varied.

## Boss review

[Ten Exterminator arrivals](../announce_reset/roster/playtest1/bosses/arrivals.jpg) · [Gameplay distances](../announce_reset/roster/playtest1/bosses/street.jpg) · [Church poses](../announce_reset/roster/playtest1/bosses/church.jpg)

The Fumigator remains the reference. Five borrowed figures now have independent meshes. The Knotter's prop follows his own hand. The Doctor, Gatewarden, Forsworn and Journeymen received a recognition review. The [art report](../announce_reset/roster/README.md) records where black coverage and colour share still differ from the woodcut targets. The owner allowed Astra art for this pass.

All five end introductions played to completion in a rendered Round and released the pause. The illustrated sign, portrait and HUD stamp now refer to the same foe. The game retains the end encounter's own key while playing its portrait.

| Town | Harbour | Plague Pits | Countryside | Abbey |
|---|---|---|---|---|
| [Reliquary](playtest1/reliquary_end-2600.jpg) | [Bell](playtest1/bell_end-2600.jpg) | [Inquisitor](playtest1/inquisitor_end-2600.jpg) | [Cherub](playtest1/cherub_end-2600.jpg) | [Archangel](playtest1/archangel-2600.jpg) |

![The mask separates during the Archangel’s arrival](playtest1/archangel-2600.jpg)

## The 18 interrupted requests

I compared the prior session's list with the main checkout and brought the partial work into this separate branch. The item numbers follow the [original list](../../../../plan/03-clarity-and-discovery.md#reconcile-the-interrupted-claude-work). These observations separate the implementation from the remaining judgement calls.

| Items | Change and evidence |
|---|---|
| 1–2 | The Nest's prompt is a button centred over the right half. Hover focused the intended chamber, a click bought one rank and Play regained focus. |
| 3 | The earlier 129-frame sample missed the reported flicker and bypassed Play. [The follow-up](playtest.md) measures the still seal on the real Play route. |
| 4–5, 12–13 | Right stick alone sends the Colony. RT also works. RB keeps Movement. A simulated pad walked 2.95 m in the Shire and 6.17 m in the Run. The circle glided 2.1 m in a quarter second, reached 5.6 m and came home on release. Maximum reach scales with 43% of the shorter visible ground dimension. |
| 6, 14 | A darker outline marks the Lead Rat under cover. The Colony count uses a red rim. Compare the gate's `behind_wall.png` with the Piper frame. |
| 7–8, 10 | The Gatewarden leapt after the wait outside his reach. On defeat, feeding reached full intensity and the lesson displayed Maximum Gorge. The blood trail continued through the open gate. See `gorge_warden.png` and `blood_path.png`. |
| 9, 16 | Bosses use world collisions. Native swarm movement resolves smaller steps and slides along walls. Rebuilt both Windows GDExtension libraries. The gate, Piper, Surge and Harbour flows ran with real followers. These samples cannot rule out every tight-corner case. |
| 11 | The tutorial folk and Bite tuning ran through all eight lessons. In the pad run the Lead Rat dealt 20.7 per Bite, an Adult 5.7. A Ratter took the equivalent of 4.6 Lead Rat Bites. |
| 15, 17–18 | Restored the scroll ends and corner clearance, enlarged Area cards entering on the left and put the desk props in the manuscript palette. Viewed the 1280 × 720 Shire and gnawed into the fifth Area. |

## Run record

Godot 4.6.3, isolated saves, dummy audio, seed 43 for gameplay unless stated. All recorded routes exited with code 0. Run IDs are folders below `builds/test-runs/`. Durations are approximate wall seconds between log creation and the last log entry. The runner's slot wait is excluded. More reproduction details and local captures are in the linked handoffs.

| Route | Result | Seconds | Run ID |
|---|---|---:|---|
| Quick after review | 138 passed | 1 | `20261212-015618-32684-de7fda7a` |
| Endless after review | 297 passed | 38 | `20261212-015701-29040-a7760897` |
| Nest prompt | Hover, buy and return focus | 24 | `20261212-013026-35956-584516a3` |
| Walk on, Countryside to Abbey | 52 passed, clean shutdown | 21 | `20261212-013036-29484-8e801b6c` |
| First Night, from the hen | 61 passed | 18 | `20261212-012914-10908-732ab085` |
| First Night, gate film | 26 passed | 121 | `20261212-012115-14112-ae879af8` |
| Shire, Abbey reveal and return | Passed | 11 | `20261212-012701-34804-f86c7ada` |
| Simulated pad through menus and a Run | Passed | 40 | `20261212-005341-35876-7e0dfe61` |
| Loading frames | Passed | 35 | `20261212-005541-22588-9d7093a5` |
| Four recurring site types, posed | Reviewed | 29 | `20261212-010911-35296-38b24a9f` |
| Recurring sites, transactions | 41 passed, including 49 Gallows kills in 30 s | 30 | `20261212-012915-32588-87c6a4d0` |
| Priced hands | 14 passed. Spent 66 Bloaters for 66 bursts, 24 Adults for a blind pair and 12 for Drumbeat. Rib Cage charged 12 and preserved eight health. | 26 | `20261212-012757-34184-ea56ad52` |
| Draft strategies | 80 seeds each | 26 | `20261212-011937-26476-08d98cea` |
| Piper, crowded | Lane and curtsy | 34 | `20261212-010356-10328-c17738ff` |
| Executioner with multiple Evolutions | Inspected `builds/shots/clarity_007.00.jpg` and `clarity_015.00.jpg` | 42 | `20261212-005020-1828-acc9f98d` |
| Five end introductions | All resumed in 3.18–3.28 s | 41 | `20261212-010515-25896-1902d7cb` |
| Street laps | 4 passed | 43 | `20261212-011410-1124-df0a4894` |

The main checkout still contains the original partial edits. This branch includes them. Verbose reruns showed the enemy formations releasing their Bands on dismissal and scene exit. Pending fall, homeward and lesson callbacks no longer held timers open when changing scenes. The final Endless, Shire and Countryside exits had no ObjectDB warning.

The [five detours](discoveries.md) passed 99 rendered checks and 101 in the final headless rerun using staged travel and combat. The [Abbey](abbey.md) played from the Shire and after the Cherub. The real-time fights and scripted routes cover only parts of the campaign. There was no physical gamepad, uninterrupted human playthrough or sound review.
