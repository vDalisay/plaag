---
type: handoff
title: Reading the Nest and Perk hands
description: What changed in chamber art, rank cues, Perk focus and costs, with the 12 December 2026 rendered checks.
---

# Reading the Nest and Perk hands

[The old Nest](../palette/films/nest_1080_after.jpg) · [Partial and full Nest](playtest1/nest-cards/nest.jpg) · [First visit](playtest1/nest-cards/lesson.jpg) · [Four purchase drawings](playtest1/nest-cards/dig.jpg)

The 28 chambers sharing stand-in images now carry individual compositions. Eleven use the engraving of the move, Breed or Perk they open. Look for the key in Lock, three leaves in Wide Hand, the skull on the Ossuary Clock and the tilted balance in Starting Lean. The enlarged margin proof borrows the chamber print. The existing worker batch prepares those prints and the torn bone ground. Buying a rank strikes the proof once over four drawings. Reduced motion holds it still.

The [three states at native scale](playtest1/nest-cards/states.jpg) are locked Revival, full Recovery and Max Health with 140,000 Bones missing. The last cost is 180,000 with 40,000 in hand. A new light chip points to the focused chamber. The chamber name, next effect and rank stay in the margin. With no chamber focused the page shows total ranks dug out. The first-visit line and Dig button now sit 45 units from the bottom of the warren so the pointer can reach the lower branches.

## Perks

[Starting emblems before and after](playtest1/nest-cards/scale.jpg) · [Three and four choices](playtest1/nest-cards/cards.jpg) · [Payment at 720p](playtest1/nest-cards/payment.jpg)

Gnaw has a chipped longer incisor, Rend has four wounds through a single piece of hide and the Lead Rat Heart has a forked vein. The rarity and Cursed tag now print on the leaf as it lifts. Paired bone and red marks follow focus even with motion off. Evolution keeps its own banner. The explanatory lines wrap when dealt, and the focus marks reuse their points.

I filled the largest exterior contour of each new 1080p emblem, excluding its frame. Approximate black / bone / red shares were 52 / 33 / 11% for Gnaw, 52 / 22 / 19% for Rend and 81 / 7 / 7% for the heart. These depart from the general 60–80% black and 1–5% colour targets. The two pale incisors and the cuts through the hide carry meaning at leaf scale. The smallest cuts in the heart and the partner prints rely on the larger view.

## Rendered checks

All checks used the isolated runner on seed 43. The earlier palette pictures predate the current progression and camera. They are visual references, not matched play states.

| Run under `builds/test-runs` | What it showed |
|---|---|
| `20261212-055303-33836-8e0943d7` | 1080p `--nest-film` passed. Keyboard routes from all upgrades, four mouse hovers, immediate purchase focus, rank, debit, refusal and Play to the Shire. The film measured 0.27 ms median Nest draw work in its rest sample. |
| `20261212-055450-23252-aff9fcae` | 720p `--nest-film=lesson` passed. Hover kept Might focused. Dig spent 160 of 400 Bones and moved Might to rank 1, then Play took focus. |
| `20261212-062642-4788-08896077` | After the focus fix the standard first visit still bought Might and handed focus to Play. |
| `20261212-062717-25692-75a3bcef` | The packaged `--nest-film=lesson-reduced` kept the pointer over Dig, changed keyboard focus from Might to Max Health, then clicked. Only Max Health advanced. Play took focus. |
| `20261212-055135-33552-82d45b3d` | 1080p `--grant=birth,maturing` and staged `--film-hand` choices. The first pick was Gnaw. The second hand offered Firstborn, Porcelain Teeth, Knotted Tails and The Reckoning. The last hand included Rib Cage. |
| `20261212-055422-9292-6db4f621` | 720p `--endless-check --rites-check --trade-check --film-check` passed all 14 checks. The paid choice showed two stacks, 12 Adults and 64 remaining. Its purchase completed Drumbeat. |

The initial Nest film mixed a first-visit Dig prompt into the repeat-visit purchase and hover cases and expected Play to open the Round directly. The repeat film now sets `Run.nest_taught` in its disposable save and checks `Run.SHIRE_SCENE` per ADR 0011. Its exit pictures are named `nest_60_shire` and `nest_61_shire_later`. The separate lesson film sets the flag false. The refusal check covers a locked or too-dear Revival. In this capture Revival was locked.

The final [720p payment](playtest1/nest-cards/payment.jpg) has 40 units of clearance on each side of the price. All 14 trade checks passed again in `20261212-060002-2528-1cffaade`. The [three-pick hand](playtest1/nest-cards/banked.jpg) and [Gallows with no safe cards left](playtest1/nest-cards/gallows.jpg) passed in the extended run `20261212-061150-11812-83535d10`. A Cursed shortfall gets a dark band against red. The focus points now live outside the drawing call. No physical gamepad was attached.
