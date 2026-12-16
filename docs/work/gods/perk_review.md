# Perk re-review: overlaps and the Movement slot (2026-12-14)

The user asked: some Perks overlap, for example the percentage points of movement speed and the flat increase; and only three Movement abilities show, though there should be more.

Numbers come from `data/endless/perks/*.tres`, `scripts/modes/endless/effects.gd`, `lead_rat.gd`, `movement.gd`, `arsenal.gd` and `nest_upgrades.gd`, on `gods` at e50d4147.

## Owner decisions and implementation, 16 December 2026

- Deal three Movement abilities from four at the start. Burrow joins Scurry, Tail Swing and Pack Leap. The First Night still deals Scurry, Burrow and Pack Leap. The existing 250-Bone Nest rank becomes Quick Burrow and cuts base recovery from 8 to 7 seconds.
- Swift Paws gives 8% movement speed per level, up to five. Long Stride folds into it. Keep Heel Bones and the conditional speed cards.
- Drop Keen Nose and Rend. Fold Lead Rat Heart into Iron Pelt, which gives and heals 6 health per level up to five.
- Funeral Bell requires Bubo Rupture. With the Bell Foundry parked, the Bell joins the grey Colony Perks. It adds 30 Infection and 3 m to an active burst.
- Fold Plague Litters into Red Litter. The merged blue card of the Black Mother gives 2 Pups now and 3 more per Feed per level, up to three.
- Rib Cage becomes The Flagellants. See the curse review for the wording.

## Movement on 14 December, before the decision

There are six moves (`movement.gd` `MOVES`):

| Move | Open | Nest price |
|---|---|---|
| Scurry | from the start | |
| Tail Swing | from the start | |
| Pack Leap | from the start | |
| Burrow | Nest: "Burrow" (after Max Health) | 250 Bones |
| Rooftop Run | Nest: "Rooftop Run" (after Max Health) | 350 Bones |
| Swap | Nest: "Swap" (after Starting Rage) | 450 Bones |

How the hand is dealt:

- The hand deals **at most three** (`offer()`: `mini(3, bag.size())`), drawn at random from the open ones.
- The **First Night** always deals Scurry, Burrow and Pack Leap (`first_night.gd`), whatever the Nest has opened.
- After that, a Run deals from the open set: until a Nest unlock is bought, that is exactly Scurry, Tail Swing and Pack Leap, every Round.
- Pounce (Maw King) replaces the slot.

So a player who has not bought Burrow, Rooftop Run or Swap sees the same three every time. This was decided with the Arsenal (Decision 9) but does not read as a choice. The First Night showing Burrow, which then disappears, makes it worse.

## Overlapping Perks on 14 December

The Lead Rat's speed is `(6 m/s + flat) x (1 + Nest) x (1 + stride) x (1 + quiet) x (1 + burst)` (`effects.gd`, `lead_rat.gd`).

| Group | Perks | The overlap | Recommendation |
|---|---|---|---|
| **Speed** | Swift Paws (+0.45 m/s, x5, Colony); Long Stride (+8 %, x3, Colony); Heel Bones (+0.6 m/s and 2 Adults, x1); Ham Hocks (+1 m/s and a tail sweep, Maw King); Clear Street (+12 % after 2 s quiet, x3); Red Heels (+20 % for 1.5 s after a kill or Feed, x3); Nest Move Speed (+5 / +10 %) | At 6 m/s one Long Stride is +0.48 m/s and one Swift Paws +0.45 m/s: **the same card twice**, in two units. | **Merge** into one Colony card, "Swift Paws: move 8 % faster", up to 5. Keep Heel Bones (it adds Adults), Clear Street and Red Heels (they are conditions, not more of the same). |
| **Scrap reach** | Bone Magnet (+4 m, x5); Keen Nose (+1 m, no cap) | The same effect, a quarter of the size. | **Drop Keen Nose.** |
| **Bite damage** | Rend (+5, no cap, Colony); Grave Teeth (+20, no cap, Bell Foundry); Hollow Fangs (+35, 50 % more damage taken) | Rend is Grave Teeth at a quarter. Hollow Fangs is a trade and stays. | **Drop Rend**, or make it the Colony's version of Forked Teeth or Overbite. |
| **Lead Rat health** | Lead Rat Heart (+2, heal 2, no cap); Iron Pelt (+6, heal 6, x3); Second Stomach (+4 and heals on devouring, Maw King) | Heart is Iron Pelt at a third. | **Merge** into Iron Pelt and let it stack further, or make Heart a heal-only card. |
| **Death bursts** | Bubo Rupture (18 in 3 m, x2, Great Bubo); Funeral Bell (+30 and +3 m, no cap, Bell Foundry) | Both feed the same burst (`effects.gd` "burst"). Bell needs no Bubo, so either opens it. | **Make Funeral Bell need Bubo Rupture** (like Black Bile needs Miasma). |
| **Pups per Feed** | Red Litter (+3 per Feed, x3); Plague Litters (2 now, +1 per Feed, x2) | Both raise `extra_pups_per_feed`; Plague Litters is a weaker Red Litter with a one-off. | **Merge**, or make Plague Litters something other than per-Feed. |
| **Pups mature sooner** | Hungry Pups (-2 s, x5); Short Fuse (-3 s, 3 Pups, charging Pup, x1); First Supper (Feed to mature) | Short Fuse and First Supper add something; Hungry Pups is the plain one. | Keep. |
| **Street weapon damage** | Rib Cage (x2), Porcelain Teeth (x3), Pilgrim Teeth (+40 % a Landmark), Last of the Litter (+12 % a missing health), Bone Tithe (+1 % a Bone), Strength in Numbers (+5 % blow strength / 100 rats), Shoulder to Shoulder (2 % sooner / 100 rats) | Seven multipliers on one number, each with its own condition. They do not duplicate, but the family is large and hard to compare in a hand. | Keep for now. Revisit with Rib Cage (curse review C2). |
| **Bite reach** | Long Teeth (+0.35 m, x6); Drawn Sinew (+0.6 m and a wider Flail) | Sinew adds a second effect. | Keep. |
