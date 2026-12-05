# NEST STATS handover: the Nest becomes stat boosts with steep prices

Branch `nest-stats` (cut from `horde` at 517e419). Code lane: no art was made or changed. The Nest keeps its picture, and each boost borrows an old chamber's icon until Opus draws its own (see Art needed).

The user asked for two things. Make the Nest "way, way more expensive like current number x 1000". Make it hold "generic improvement" skills in the survivors style. So the Nest now holds 18 stat boosts and nothing else. Weapons, Abominations, the held-back Perks (LOCKS), The Gift, the Ways and the starting adults are gone. Everything they gated is open from the start of every Run.

## The boosts

Every value comes from `Nest.boost(id)`, which is the rank times STEP. That makes it exactly 0 at rank 0, so every factor is exactly 1.0 and every addition exactly 0. Two boosts draw from the RNG, and only once they are bought: Luck rolls `draft_dice` only when luck > 0, and Duration's `randf()` runs only when lasting > 1. An empty Nest therefore changes nothing in a Run.

The data lives in `scripts/modes/endless/nest_upgrades.gd`: UPGRADES (chamber, name, line, number per rank), STEP, RECOVERY, PRICE and PARENTS.

| Boost | Chamber | Ranks | Per rank | Hooks (file:line) |
|---|---|---|---|---|
| Might | Brood (root) | 5 | +5% damage and Infection | effects.gd:44 sets the factor. It scales the Bite chunk at :132 (the Colony's Bites and the Lead Rat's swipe share it), area powers at :163, and the pulses at :200 (tally), :236 (corpse), :271 (milk), :284 (wave), :315 (black) and :318 (wisp). Also street_arms.gd:172 (`scale_damage`, all street weapons) and game/lead_rat.gd:384 (Miasma) |
| Area | Brood | 2 | +6% | effects.gd:45; street_arms.gd:151 (`reach()`); game/lead_rat.gd:372 and :398 (Miasma radius and its mark) |
| Duration | Brood | 2 | +12% | effects.gd:47 and :164 (lingering areas live longer, with a stochastic round); sickness.gd:97 (burn); pox.gd:401 (veins) |
| Cooldown | Brood | 2 | -4% | effects.gd:46; street_arms.gd:155 (`haste()`); effects.gd:281 (the Surge Shockwave); movement.gd:230 (the Movement ability) |
| Amount | Brood | 1 | +1 of each counted weapon | effects.gd:48 and street_arms.gd:158 (`more()`). Used by lash :444, procession :460, mortar and runner :551/:556, murder.gd:487 (volley), well.gd:35, press.gd:70, and sickness.gd:136 (carts) and :255 (quarantines) |
| Max Health | Throne (root) | 3 | +1 whole wound | effects.gd:59, through the existing `lead_health` effect, which raises both max and current |
| Move Speed | Throne | 2 | +5% | effects.gd:60 |
| Armour | Throne | 3 | -10% of every blow | effects.gd:61; modes/endless/lead_rat.gd:141 |
| Recovery | Throne | 3 | one whole wound every 90 / 70 / 50 s | effects.gd:49 and :306-310. The clock runs only while wounded and alive, and resets at full health |
| Magnet | Larder (root) | 2 | +25% | round.gd:184 sets `motes.magnet`; blight_motes.gd:56, :213 (LEAD_PULL_RADIUS) and :270 (RAT_PICKUP_RADIUS); round.gd:743-747 (Scrap pickup radius) |
| Growth | Larder | 5 | +3% Blight | round.gd:322-323 `blight_gain()`, used at :316 and by murder.gd:909 |
| Greed | Larder | 5 | +10% Bones | round.gd:836 (the Bones at the results) |
| Reroll | Bone Heap (root) | 3 | +1 | round.gd:159 (on top of the 2 every Run has) |
| Banish | Bone Heap | 3 | +1 banish a Run | round.gd:161, :563 and :572 `_banish()`; picker.gd:13, :108, :405 `_ask_banish()`, :445 `_burn()`, :928 and :1149 (key B) |
| Skip | Bone Heap | 3 | +1 | round.gd:160 (on top of the 2) |
| Luck | Bone Heap | 3 | 10% chance | round.gd:548-556: a rare, uncursed Perk takes a Blight hand's last free place |
| Curse | Ossuary (root) | 5 | +10% everything | round.gd:179 sets `crowd.curse`. crowd.gd:258 (Crowd wanted ×), :334 and :526 (each band's Infection gain ÷, so the town is harder), round.gd:323 (+Blight) and :836 (+Bones) |
| Revival | Ossuary | 1 | rise once at max(1, ceil(max/2)) wounds | round.gd:162-163; modes/endless/lead_rat.gd:156 and :164-172 `_rise()` (2.5 s untouchable, hitstop, shake, the endless_wave mark); round.gd:732 `_risen()` routs the Crowd for 12 s |

Each chamber shows its one-line description, then the number line for the next rank (the last rank's number when full). The line is drawn in BONE colour under the description (scripts/ui/nest/nest.gd `_draw_words`).

### Decisions (taken without asking, per the lane rules)

- **Revival sits in the Ossuary under Curse, not in the Throne.** That gives the Ossuary two chambers and spreads the five unused old clearings one per branch instead of piling them up.
- **Armour is a share of each blow, not whole wounds.** Blows were already fractional before this lane: Vigilance pressure multiplies them by 1 + 0.65p. Whole numbers are kept where Plaag counts in wounds: Max Health adds whole wounds, Recovery heals a whole wound, and Revival rounds up.
- **Luck is a rare card.** The old `offer_weight` luck term went with the old Luck. Now, with chance 0.1 × rank, a rare uncursed Perk not already in the hand takes the hand's last free place. It never happens on the opening hand, on an early bundle, on a rare hand, or on a reserved (lean) slot. **FINDS lane:** read `Nest.boost("luck")` (0.0 to 0.3) for your Finds when merging.
- **Banish deals the hand again for free.** It costs no reroll. It works only on ordinary Perk hands: rite hands and the Movement hand set `picker.burns = 0`. Burnt Perks go into the round's `burnt` set, the one the Plague Bonfire uses. In the picker, Banish sits between Reroll and Skip (Skip stays last). It arms with a click, B, or the pad's lower row, and the next leaf chosen burns in red. Escape or pause disarms it.
- **The Ways are gone.** The Movement hand is always 3 cards at 90 s, which is what horde does at rank 0.
- **Magnet also widens Scrap pickup**, the other pickup radius in the street.
- **Curse multiplies the Crowd wanted and divides band gain** (more of them, each harder to infect). It also adds its share to Bones and Blight, alongside Greed and Growth.
- **Cooldown also covers the Movement ability and the Surge Shockwave**, as the brief asked ("Movement abilities and Surge-linked abilities").
- **Old ranks that map are kept free**, even though they are now worth far more (old health 3 cost 470 Bones; Max Health 3 now costs 186,200). The brief asked for the mapping.

## Prices

There is one curve, in `PRICE` (nest_upgrades.gd:46). A rank r (0 is the first) costs `base × growth^r`, rounded to two significant figures (`price()`, :107). The root first ranks are 160 (Might, Magnet), 200 (Max Health), 400 (Reroll) and 1,600 (Curse). That is about 20× the old roots (8 to 80).

| Boost | Base, growth | Ranks | Total |
|---|---|---|---|
| Max Health | 200, ×30 | 200 / 6,000 / 180,000 | 186,200 |
| Move Speed | 6,000, ×25 | 6,000 / 150,000 | 156,000 |
| Armour | 8,000, ×20 | 8,000 / 160,000 / 3,200,000 | 3,368,000 |
| Recovery | 12,000, ×15 | 12,000 / 180,000 / 2,700,000 | 2,892,000 |
| Might | 160, ×15 | 160 / 2,400 / 36,000 / 540,000 / 8,100,000 | 8,678,560 |
| Area | 20,000, ×25 | 20,000 / 500,000 | 520,000 |
| Duration | 15,000, ×25 | 15,000 / 380,000 | 395,000 |
| Cooldown | 40,000, ×25 | 40,000 / 1,000,000 | 1,040,000 |
| Amount | 4,000,000 | 4,000,000 | 4,000,000 |
| Magnet | 160, ×40 | 160 / 6,400 | 6,560 |
| Growth | 2,000, ×8 | 2,000 / 16,000 / 130,000 / 1,000,000 / 8,200,000 | 9,348,000 |
| Greed | 1,500, ×8 | 1,500 / 12,000 / 96,000 / 770,000 / 6,100,000 | 6,979,500 |
| Reroll | 400, ×25 | 400 / 10,000 / 250,000 | 260,400 |
| Banish | 5,000, ×20 | 5,000 / 100,000 / 2,000,000 | 2,105,000 |
| Skip | 3,000, ×20 | 3,000 / 60,000 / 1,200,000 | 1,263,000 |
| Luck | 8,000, ×20 | 8,000 / 160,000 / 3,200,000 | 3,368,000 |
| Curse | 1,600, ×8 | 1,600 / 13,000 / 100,000 / 820,000 / 6,600,000 | 7,534,600 |
| Revival | 5,000,000 | 5,000,000 | 5,000,000 |

- **Old Nest:** 55,123 Bones over 62 ranks, about 4.4 ten-minute Runs at 12,500 Bones.
- **New Nest:** 57,100,820 Bones over 53 ranks. That is about **1,036×** the old total, or about **4,568 ten-minute Runs**. Full Greed and Curse together double a Run's Bones, which brings the last stretch down to roughly half that.
- The `--nest-film` run prints the totals from GDScript, matching the table: `NEST_PRICES total=57100820 ranks=53 roots max_health=200 might=160 magnet=160 reroll=400 curse=1600`.

## The tree

The positions are the old chambers' (scripts/ui/nest/nest_cuts.gd NODES and PATHS, renamed by hand), so the dug tunnels still run where they did. Each chamber has one cheap root.

- **Larder:** Magnet (root) → Growth, Greed
- **Brood:** Might (root) → Area → Cooldown → Amount; Might → Duration
- **Throne:** Max Health (root) → Move Speed; Max Health → Armour → Recovery
- **Bone Heap:** Reroll (root) → Banish → Luck; Reroll → Skip
- **Ossuary:** Curse (root) → Revival

Five old clearings are no longer used: hide, move, bones, forms and gift. No chamber or tunnel is drawn there and the ground shows no hole, but `nest2.py` still writes the old ids. The pan film confirms the layout against ZOOM.md's bounds: every branch can be reached by drag, keys, wheel and stick; the Ossuary comes into view on focus; a chamber behind the words column (duration) is clipped from clicks; and a click buys under the panned transform.

## Saves

`Nest.migrate()` (nest_upgrades.gd:190) runs once per save, from the Nest's `_ready` and the round's `_enter_tree`, and stops at once when `mode_progress["nest_stats"]` is set.

1. Every old id in OLD_PRICES is read and erased. These include `growth`, `reroll`, `banish` and `luck`, which share names with new ids but meant other things or had other prices.
2. The ids in OLD_TO_NEW keep their ranks under the new id, capped at the new top: health→max_health, speed→move_speed, blight→growth, bones→greed, reroll, banish, luck, reach→magnet.
3. Every other old rank, including mapped ranks above the new top (reach 3 against Magnet's 2), is paid back once at its old price into `Run.bones`.
4. The save is marked `nest_stats = 1` and saved.

`archangels_beaten` and `last_won_run` are untouched. The check tests the save `{"health":2,"speed":3,"growth":1,"weapons":3}`. It becomes max_health 2 and move_speed 2, with 7,480 paid back (speed's third rank 450, old growth 30, the three weapons ranks 400 + 1,600 + 5,000). A second migrate pays nothing more.

## Probes and checks

- `--nest=full` gives every rank. `--nest=id:rank,id:rank` gives those ranks, using the new ids. With no flag, nothing is forced: an empty save at rank 0, every gate open.
- `--nest-acts` (with `--endless-probe`) prints one NEST_ACTS line of what each boost changed in the live Run.

Run these:

```powershell
./tests/run_tests.ps1 -LockWaitSeconds 600
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-check','--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-check','--seed=57')
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 300 -LockWaitSeconds 600 -Arguments @('--endless-probe','--nest-film','--seed=43')
./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 300 -LockWaitSeconds 600 -Arguments @('--endless-probe','--nest-pan-film','--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-probe','--nest-acts','--seed=43')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-probe','--nest-acts','--seed=43','--nest=full')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-probe','--dodge','--seed=43','--limit=600','--nest=full')
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 900 -LockWaitSeconds 600 -Arguments @('--endless-probe','--dodge','--seed=43','--limit=600')
```

### Results on this branch

- **Quick suite:** CHECKS_QUICK checks=18 failures=0.
- **`--endless-check`:** seed 43 gives ENDLESS_FLOW checks=45 failed=0, and seed 57 gives checks=45 failed=0. The Nest checks are "Old Nest turned into boosts", "Old Nest paid back once", "Buy rank", "Reload rank", "Play with permanent rank and fresh Perks" (max health START_HEALTH + 1), and two new ones: "Revival raises the Lead Rat once" and "Banish burns an offered Perk and deals again".
- **`--nest-film`:** NEST_FILM ok=true, every NEST line ok. I looked at the frames:
  - the empty Nest at 300 Bones opens on Might (160);
  - Revival shows "Opens with Curse";
  - Growth is bought to rank 2 for 16,000;
  - Revival at 5,000,000 is refused in red;
  - Luck stays shut until Banish is bought, then digs open;
  - the full Nest shows every tally red;
  - the number line reads right throughout, for example "+6% Blight" and "A wound every 50 s".
- **`--nest-pan-film`:** NEST_PAN_FILM ok=true, every line ok.
- **NEST_ACTS, empty:** every factor 1.0 and every addition 0. max health 4, speed 6.0, rerolls 2, skips 2, banishes 0, revivals 0, recovery 0, magnet 1, curse 1, blight_gain 1. These match horde's START_HEALTH and its 2 rerolls and 2 skips.
- **NEST_ACTS, full:** max health 7, speed 6.6, armour 0.3, revivals 1, recovery 50 s, might 1.25, area 1.12, cooldown 0.92, duration 1.24, amount 1, Miasma 1.25 / 1.12, magnet 1.5, curse 1.5, blight_gain 1.65, luck 0.3, greed 0.5, rerolls 5, skips 5, banishes 3, Movement hand at 90 s with 3 cards.

**Bot runs, full Nest against empty** (`--endless-probe --dodge --limit=600`, seconds survived and kills):

| Seed | `--nest=full` | empty |
|---|---|---|
| 43 | died 190 s, 40 kills | died 84 s, 14 kills |
| 44 | **lived 600 s**, 15,636 kills | died 475 s, 5,939 kills |
| 45 | **lived 600 s**, 12,716 kills | died 29 s, 5 kills |
| 46 | died 542 s, 11,351 kills | **lived 600 s**, 14,026 kills |
| mean | 483 s, 9,936 kills, 2 of 4 lived | 297 s, 4,996 kills, 1 of 4 lived |

The full Nest is stronger on three seeds of four and on average: about 1.6× the time and 2× the kills. Seed 46 goes the other way, which is the bot's noise. This full Nest is much weaker than the old full Nest. Old seed 43 at limit 600 lived 600 s with 14,437 kills, because the old Nest's Ossuary handed out weapons, forms and a Rare hand. The new boosts are percentages on what a Run finds.

**Empty Nest at limit 900** against horde with every gate open (`--nest=unlock:3,weapons:3,forms:3` on horde):

| Seed | this branch, empty | horde, gates open |
|---|---|---|
| 43 | died 87 s, 11 kills (a rerun: died 14 s, 2 kills) | died 95 s, 10 kills |
| 44 | died 446 s, 4,243 kills | died 26 s, 4 kills |
| 45 | died 375 s, 618 kills | died 347 s, 2,526 kills |

These sit inside the bot's noise. Some long runs report FAIL only because of horde's `material` error (see Weak spots).

## Weak spots

- **The bot is noisy.** The same code on seed 43 died at 87 s and then at 14 s, so one run proves little. Rank-0 neutrality rests on construction and on the NEST_ACTS reading, not on matching runs.
- **A horde error fails long runs.** `ERROR: Parameter "material" is null` (material_get_instance_shader_parameters, dummy renderer) marks some long headless runs FAIL. It happens on `horde` too (baseline seed 45) and is not from this lane.
- **The ground still has the old cut.** nest2.py writes the old ids, five old clearings stand unused, and the Larder's tunnel passes through Might's clearing. The geometry is the old one, but it now joins two different branches. A re-cut for 18 chambers would fix all three.
- **Prices show as raw digits** ("5000000"). Thousands separators or a short form ("5M") would read better at these sizes.
- **meta.gd is untouched.** That is the old Bones screen, used only when config.tres names no nest_scene. It still names the old LOCKS and would write dead ids.
- **Luck is small,** and the FINDS lane's Finds should also read it.
- **Not every boost has a check.** Luck, Curse, Recovery, Duration and Amount are proven by NEST_ACTS readings, not by dedicated checks.

## Art needed (for Opus; not drawn here)

**Done in the NEST ART lane (branch `nest-art`, ART.md):** all 18 icons are cut in `src/icons.py`, and the ground is re-cut for the 18 chambers. The stand-ins below are gone.

These are 18 Nest icons, one per boost. Each sits in the chamber's 120-unit icon box, in the Nest's icon language: a woodcut in bone on black, with red only for blood, heat or the one thing that changed.

| Boost | Stand-in now | What to draw |
|---|---|---|
| Might | i_bite | A rat's jaw from the front, incisors long and bloodied at the tips |
| Area | i_quiet | Plague rings spreading from a single rat in widening cut circles |
| Duration | i_stores | A tallow stub burning long, its flame tall and its wax pooled |
| Cooldown | i_move | A bone hourglass, the sand nearly through |
| Amount | i_litter | Two rats side by side where one stood, the second cut in red outline |
| Max Health | i_health | A ribcage with one extra rib cut in red |
| Armour | i_hide | Overlapping bone plates like scales, a blow glancing off |
| Recovery | i_feed | A wound closing: a scab drawn shut with stitches |
| Move Speed | i_speed | A rat at full run, low and long, speed lines behind |
| Magnet | i_reach | A rat's snout drawing motes in along curving lines |
| Growth | i_blight | A Blight blister swelling, rings of red around it |
| Greed | i_bones | A hoard of bones heaped high, one gleaming |
| Reroll | i_reroll | A Perk leaf torn and turned over |
| Banish | i_banish | A Perk leaf burning from one corner, red flame |
| Skip | i_drop | A rat stepping over a fallen leaf |
| Luck | i_luck | A knucklebone mid-tumble, one face marked red |
| Curse | i_unlock | A crowned skull over a thick crowd of heads |
| Revival | i_start | A rat clawing up out of a grave mound, the earth breaking |

The Nest ground (nest2.py) also needs a re-cut for the 18 chambers and their new ids: Larder 3, Brood 5, Throne 4, Bone Heap 4, Ossuary 2. The five unused clearings should go, and the Larder's tunnel should no longer cross Might's clearing.
