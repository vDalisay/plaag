# The Inquisitor, sealed: the Plague Pits' end boss

Handover for the `inquisitor` lane (Decisions 14 and 15 of `docs/plan/contrast-and-pressure.md`, "The Inquisitor"). Opus built it on the shared base `scripts/modes/endless/church/sealed_fight.gd`, as the Reliquary and the Bell were, and made him the Pits' end boss in `areas.gd`.

## 1. What was built

`scripts/modes/endless/church/inquisitor_sealed.gd`: three Wards, two lulls, about two and a half to three minutes against a good Colony. He uses only the art that is already cut: the open-street Inquisitor's figure and poses (`inq_*`), his `staff` and the Church's `pole`, `link`, `fall_cone`, the Church's light patches, `InkEffects` flames, and the Crowd's `pilgrims` band.

### The seal: his stakes
- He enters for `ENTER_TIME` 2 s, then seals his square like the other sealed bosses (`RING_MIN`..`RING_MAX` of the base; 17 m on the town's square).
- `STAKES` 24 execution stakes (`staff` at `STAKE_SIZE` 0.95) ring the seal in the enemy ink. They are driven in from the Lead Rat's side round to the far side.
- The condemned (`tired_cowl` / `kneel` figures) are bound to some of them: `BOUND` 8 in Ward I, 6 in Ward II, none in Ward III.
- His pyre stands at the middle of the seal: faggots of `pole` bars and a `staff` stake, `PYRE_R` 3.1 m.
- The big boss bar has three layers, split at 33 % and 66 % (`ward.gd` `INQUISITOR_END_*`: pace 1.25, resistance 2.4). Its emblem and title are the Inquisitor's.
- The Colony shields the Lead Rat from his light and from his fire, through `church/shield.gd`, as in the base.

### The chain (every Ward)
- He throws his chain at the Lead Rat. Its lane is marked in the enemy ink from his hand and follows the Lead Rat while it flies: `CHAIN_WARN` 1.45 / 1.3 / 1.0 s by Ward.
- Once hooked, he hauls hand over hand toward his pyre: `DRAG` 3.8 / 4.1 / 4.5 m/s for `PULL` 0.48 s of every `GRIP` 0.75 s. While a chain is near the pyre, the pyre is marked.
- The chain holds three links, each a Soul in `raid_quarry`. A link climbs at most `LINK_CAP` 40 %/s, half of that at a bite rate of `LINK_HALF` 12, so a thin Colony bites more slowly.
- The chain breaks in either of two ways, and both count:
  - **Outrun:** the Lead Rat gets `STRETCH` 4.2 / 4.6 / 5.0 m past the chain's shortest length.
  - **Bitten:** any one link is bitten through.
- When it breaks, he kneels (`KNEEL_TIME` 2.2 s, or 1.1 s while another chain still holds).
- If the Lead Rat is hauled within `PYRE_REACH` 1.9 m of the pyre, or the haul lasts `HAUL_MOST` 9 s, the pyre takes:
  - The Lead Rat takes the pyre's wound, shielded.
  - The flare throws the swarm off the faggots (`PYRE_FLING` 3.5 m).
  - Whatever walks back in burns by dwell.

### Ward I, the Crosses (layer 1, 0 to 33 %)
- **Patterns:** every `CROSS_EVERY` 4.6 s he plants two crosses (his `staff`, `CROSS_HALF` 1.2 m arms of light). They are warned in the enemy ink for `CROSS_WARN` 1.9 s, then burn for 1.1 s.
  - Their four arms run out to the stakes and stop at the seal.
  - The first cross falls where the Lead Rat is going; the second is turned 45° among the Colony.
  - His chain comes on top of the crosses.
- **Task:** break `WARD1_CHAINS` 3 chains, each worth `WARD1_SHARE` 7 % of the bar.
- **Then:** he stands exhausted (`EXHAUSTED_TIME` 14 s) to be bitten to 33 %.
- **If the swarm hangs back past that:** after the base's shrug he stays open. Every `IDLE_GAP` 5 s he plants a single cross at his own feet, its arms turned 45° off the Lead Rat's way to him. Whoever bites him pays, and the way in stays open. Ward II does the same; its trench fires would keep the swarm off him.

### Lulls (~10 s)
- The base's lull: the condemned break from the stakes and flee across the ring as food. Two bands of 16 (`pilgrims`); the bar reads "Condemned n/32".

### Ward II, the Pits (layer 2, 33 to 66 %)
- **Trenches:** read from `game.pits_trenches()` and clipped to the seal (`TRENCH_LEAST` 6 m inside it).
  - If the method is missing, or fewer than two trenches cross the seal, he lays three straight trench lines of his own across it. These are two parallel chords at ±0.42 r and one across them at 0.6 r.
  - Every trench is marked in the enemy ink for the whole Ward.
- **Patterns:** every `TRENCH_EVERY` 6.4 s, fire runs along two trenches from his end.
  - The fire is warned for `TRENCH_WARN` 1.9 s, runs at `FIRE_RUN` 9 m/s, and each stretch burns `FIRE_HOLD` 2.2 s.
  - It wounds by dwell: one whole wound (`ColonySim.damage_rat`) for every `FIRE_WOUND_EVERY` 0.4 s a rat stays in it.
- **Two chains:** he throws two chains at once, one at the Lead Rat and one into the densest knot of the Colony (`KNOT_R` 2.6 m, at most 16 rats, never round the Lead Rat).
  - The knot is lured and dragged to the pyre at `KNOT_DRAG` 2.5 m/s and burns there for `KNOT_BURN` 1.4 s.
- **Task:** break `WARD2_BREAKS` 5 chains, at `WARD2_SHARE` 4.6 % each. Then he stands exhausted to 66 %.

### Ward III, the Auto-da-fe (layer 3, 66 to 100 %)
- **The ring steps inward:** the stakes of the seal light, and every `STEP_EVERY` 8.5 s the ring steps inward, `RING_STEPS` 3 times, down to `RING_STEP_TO` 0.62 of the seal it began with.
  - The burning band between the old and the new edge is warned for `STEP_WARN` 2.1 s, then burns by dwell for 1.3 s.
- **The lattice:** every `LATTICE_EVERY` 6.8 s, crosses fall in a lattice across the seal (`LATTICE_SPACE` 6.6 m, arms 3.3 m, half-width 1.2 m).
  - Its `LATTICE_GAPS` 4 gaps are shown first, as enemy-ink rings, for `LATTICE_GAP_SHOW` 0.8 s.
  - Then the crosses are drawn and warned for 1.7 s, and the lattice burns for 1.0 s.
  - One gap is always within the Lead Rat's reach.
- **The chains come quicker:** `CHAIN_GAP` 4.2 s, against 5.5 and 6.0 s in Wards I and II.
- **Task:** break `WARD3_BREAKS` 4 chains. Each takes an equal share of what is left of the bar.
- **The end:** at the fourth and last kneel he goes down onto his own pyre. It flares, throws the swarm back and burns him (`DYING` 5.4 s). The seal falls and the clock runs again, then `church.won("inquisitor_end")` offers the Pits' page.

### Damage
- Bare wound shares of the Lead Rat's max health, before the Colony's shield (`WOUND`): cross 0.48, lattice 0.50, trench 0.36, ring band 0.40, pyre 0.38.
- Church-light ceilings per blow (`CEILING`): cross 5.5 %, lattice 7 %, chain lane 4 % of the Colony.
- The crosses, the lattice and the chain's lane are Church light, as in the other sealed fights. The trenches, the ring band and the pyre are fire, and fire wounds by dwell.

### Dev bot and probe
- `--church-bot` uses the base bot with his own goals:
  - it runs off his chain when there is room, and bites its nearest link when there is not;
  - it goes for the Colony's knot chain;
  - it bites him exhausted and eats in the lull;
  - otherwise it stands 8 m or more from the pyre.
- It walks straight to its goal while no blow reaches the way, and detours round walls (`_clear_way`).
- `--church-trace` prints an `INQ_TRACE` line every 2 s.
- `ENDLESS_SAMPLE["inquisitor_end"]` (only where he was fought) adds his `rec` to the base's:
  - `chains_thrown`, `chains_hooked`, `chains_broken`, `chains_outrun`, `chains_bitten`, `bite_secs`, `chains_burned`, `knots`, `pyre_burns`;
  - `trenches_given`, `trenches_laid`, `trench_runs`, `ring_steps`, `lattices`;
  - `fire_wounds`, `fire_kills`, `lead_by`.

### Hooks in other files
| File | Hook |
|---|---|
| `scripts/modes/endless/areas.gd` | The Pits entry's `end_boss` and `end_boss_title` lines only (`inquisitor_end`, "The Inquisitor"). The stale comment above them ("Stand-in: the Inquisitor replaces this when built.") and the header comment were left for the streets lane, which owns the rest of that entry. |
| `scripts/modes/endless/church/schedule.gd` | `KINDS`, `holds_page()`, the going clock, `_held()` exemption, the `inquisitor` stamp, title and plate, and the won title. |
| `scripts/modes/endless/bosses/ward.gd` | `INQUISITOR_END_THRESHOLDS` [33, 66], `INQUISITOR_END_PACE` 1.25, `INQUISITOR_END_RESISTANCE` 2.4, `SEALED_ENDS`, and the bar emblem. |
| `scripts/modes/endless/bosses/boss_titles.gd` | `"inquisitor_end": "The Inquisitor"`. |
| `scripts/modes/endless/church/works.gd` | `SLOTS`: `pole` 8 to 48 and `staff` 80, for the stakes, crosses, lattice and pyre. |
| `scripts/modes/endless/probe.gd` | `sealed_end_probe` includes `inquisitor_end`, and `sample["inquisitor_end"]` appears only where he was fought. |
| `scripts/modes/endless/check_flow.gd` | `check_inquisitor_end()` after `check_bell_end()`. |
| `scripts/modes/endless/check_areas.gd` | Expects `pits=inquisitor_end`. |

Unchanged: `inquisitor.gd`, `great_blow.gd`, the Reliquary, the Bell, the Archangel and `sealed_fight.gd`.

The town and the Harbour never spawn `inquisitor_end`. Every new line in these files is behind that kind, or adds a meta key that is set only where he was fought. No dice are drawn and no tables change on the town's or the Harbour's path, so both stay bit-for-bit on seeds 43 and 57. The flow checks that drive the town ran unchanged.

## 2. Bot runs

Each run used `--endless-probe --seed=N --area=pits --church=inquisitor_end --church-start=N --church-bot --limit=400`, at the Pits' step and on the town's stand-in square. "Taken" counts every rat he killed, including those the Colony later made back by eating the condemned.

**Final tuning (commit a89dac70):**

| Colony | Seed 43 | Seed 57 | Seed 71 |
|---|---|---|---|
| 250 rats | won, 158 s; 58 rats left, 266 taken; 4 Lead Rat hits, 3.3 wounds through | won, 173 s; 85 left, 283 taken; 3 hits, 1.0 through | won, 149 s; 86 left, 256 taken; 1 hit |
| 60 rats | lost in Ward II at 73 s; 72 taken | lost in Ward II at 80 s; 56 taken | lost in Ward II at 87 s; 53 taken |

- The good Colony wins in 2:29 to 2:53 and loses most of its seal-time numbers on the way. Crosses take about 100 to 120 rats, the chain lanes 60 to 90, and fire 40 to 90 by dwell.
- A thin Colony dies in Ward II, where the trench fire, the pyre and the knot chain meet a weak shield.
- Against the Bell, this is three Wards instead of two:
  - The good Colony's fight runs a little longer: the Bell's ran 135 to 172 s.
  - The good Colony ends with more rats: the Bell left it 11 to 35.
  - The thin Colony loses all three, where the Bell's lost two.

**How the tuning went.** The bot runs are not deterministic; seed 43's square was the least steady throughout. In order:
1. With links that any bite rate saturated, a thin Colony won all three and was never hit.
2. A half-rate of 40 on the links made even 250 rats lose in Ward I. Seven pyre hauls went unbitten, and one flare of the pyre burned 78 rats packed round the Lead Rat.
3. Fixes:
   - the half-rate went to 12 and the cap to 40;
   - the pyre now flares the swarm off;
   - the haul pulls for 0.48 s of each 0.75 s grip;
   - the wound shares were moved toward the Bell's.
4. Two stalls (400 s) were the bot unable to reach him while he was exhausted. His idle trench fire kept the way burning; that is fixed by the idle cross at his own feet.
5. Wards II and III were lengthened to five and four chains, which brought the good Colony from about 2:20 to about 2:40.

## 3. Checks

`check_inquisitor_end()` in `scripts/modes/endless/check_flow.gd` runs after `check_bell_end()` and adds 21 checks, which takes the flow from 253 to 274. It fights him at the Pits' step on the town's square. The Lead Rat is held where a check needs it, and the Lead Rat is put back where it stood before the fight when the check ends. The 21 checks:
1. He comes.
2. His stakes seal the square, the clock stops, and the bar has three layers.
3. The seal holds the Lead Rat in.
4. A packed Colony shields the Lead Rat from his fire.
5. A bare Lead Rat takes his light's wound.
6. The crosses' arms reach the seal and stop there.
7. His chain catches the Lead Rat and drags it toward the pyre.
8. Biting through a link breaks the chain, and he kneels.
9. Outrunning the chain breaks it, and Ward I's task leaves him exhausted.
10. Ward I empties, and in its lull the condemned flee across the ring.
11. Ward II lays its trenches.
12. With no trenches across the seal, he lays his own, in the enemy ink.
13. He takes the square's own trenches from `pits_trenches()` where they cross the seal.
14. Fire runs along a trench and wounds by dwell, in whole wounds.
15. In Ward II he throws two chains at once and drags a knot of the Colony to his pyre.
16. Breaking his chains leaves him exhausted in Ward II.
17. Ward II empties through its lull into Ward III.
18. In Ward III the stakes light and the ring steps inward.
19. The lattice's gaps are shown first, and a rat in a gap is spared.
20. The last kneel comes.
21. He burns on his own pyre and the Area is won.

Each run is judged by its own check lines.

| Run | Result |
|---|---|
| `--endless-check --seed=43` | 274 checks, run three times. Run 1: 1 failed, check 7 (the Lead Rat went 10.8 m to 11.9 m from the pyre). A cross's shove carried it outward while the chain flew. Fixed in the check: it holds his crosses off for 8 s while it tests the chain. Run 2: 3 failed, none of them his (see below). Run 3: 3 failed, all Cordon, a known flake. No Inquisitor check failed after the fix. |
| `--endless-check --seed=57` | 274 checks, run twice: 0 failed, then 1 failed (Rage, a known flake). |
| quick suite (`run_tests.ps1`) | 138 checks, 0 failures, run twice. |
| `--endless-check --areas-check --seed=43` | 49 checks, 0 failed, run twice. Expects `pits=inquisitor_end`. |
| `--endless-check --area=pits --pits-folk-check --seed=43` | 14 checks, 0 failed, run twice. |
| `--endless-check --area=pits --pits-hunt-check --seed=43` | 30 checks, 0 failed, run twice. |

**Run 2 on seed 43** failed three great-blow checks of the open-street bosses:
- The great-blow dodge for the Reliquary and the Bell failed; this is a known flake.
- **"Great blow (inquisitor): rats on shape seared up to cap and no further"** failed with killed = seared + 1.
  - Before this lane put the Lead Rat back where it stood, this check failed 3 times out of 3. The street Inquisitor's acolytes stood by the test rats and killed one.
  - After that fix, it failed 1 time in 5 flow runs.
  - The same failure, killed = seared + 1, shows on the main checkout's own flow at 253 checks, without this lane (run `20261208-090526-3476`). So it is older than this lane, but it wants watching after the merge.

The town and the Harbour: see the end of section 1. Every new line is behind the `inquisitor_end` kind or a meta key set only where he was fought.

## 4. Films

`docs/work/modes/endless/church/films/inquisitor_end/` holds 31 frames at 3440x1440 and `sheet.jpg`, a contact sheet of all of them. They were rendered on the hidden desktop with:

`tests/run_tests.ps1 -Check endless -Rendered -Resolution 3440x1440 -Arguments @('--endless-probe','--seed=57','--area=pits','--church=inquisitor_end','--church-start=250','--church-bot','--church-film','--limit=400')`

The bot won with 250 rats:
- The fight ran 173.7 s, with 82 rats left of 251 and 260 taken. The Lead Rat was hit 4 times: by a cross, the pyre and two trench fires.
- The Wards ran 2.1-52.1 s, 62.2-125.2 s and 135.2-175.8 s.
- He threw 16 chains and hooked with 14. The Colony bit through 7 (24.9 s of biting in all) and outran 5, and the pyre burned 1.
- There was one pyre burn, one knot dragged, 8 trench runs, 2 lattices and 3 ring steps.

| Frame | Shows |
|---|---|
| `inquisitor-plate.jpg`, `inquisitor_end-enter.jpg` | His plate and the Pits' title as he comes. |
| `inquisitor_end-w1-chain-warn.jpg`, `-w1-haul.jpg`, `-w1-kneel.jpg` | Ward I: the chain's lane in the enemy ink; the hooked haul toward the pyre; his kneel after a break. |
| `inquisitor_end-w1-cross-warn.jpg`, `-w1-cross.jpg` | Ward I's crosses: warned, then burning out to the stakes. |
| `inquisitor_end-w1-pyre.jpg` | The pyre takes the hauled Lead Rat, with his crosses still standing over it. |
| `inquisitor_end-w1-exhausted.jpg`, `-w1-idle.jpg` | Ward I exhausted, and the moment after it. |
| `inquisitor_end-lull1.jpg`, `-lull2.jpg` | The lulls: "Condemned n/32". |
| `inquisitor_end-w2-trench-warn.jpg`, `-w2-trench-fire.jpg` | Ward II's three trenches (his own, on the town's square), warned and burning. |
| `inquisitor_end-w2-two-chains.jpg`, `-w2-haul.jpg` | Two chains: one on the Lead Rat, which is biting a link (+11 %), and the knot ring by the pyre. |
| `inquisitor_end-w2-kneel.jpg`, `-w2-exhausted.jpg`, `-w2-idle.jpg` | Ward II's kneel and exhaustion. |
| `inquisitor_end-w3-ring-warn.jpg`, `-w3-ring-step.jpg` | Ward III: the lit stakes, the band warned, then burning as the ring steps in. |
| `inquisitor_end-w3-lattice-gaps.jpg`, `-w3-lattice-warn.jpg`, `-w3-lattice.jpg` | The lattice: four gap rings first, then the crosses warned, then burning, with the Lead Rat in a gap. |
| `inquisitor_end-w3-chain-warn.jpg`, `-w3-haul.jpg`, `-w3-kneel.jpg`, `-w3-idle.jpg` | Ward III's quicker chains and its kneel. |
| `inquisitor_sealed-fall-0.50.jpg`, `-fall-1.45.jpg`, `-fall-2.70.jpg` | He burns on his own pyre; the flare throws the swarm back. |

**What the frames show (Opus looked at them at full size):**
- Every attack is in the enemy ink before it lands:
  - the cross arms, as lanes running from the cross's foot to the seal;
  - the trenches, as lanes with crossbars;
  - the chain's lane while it flies;
  - the lattice's gap rings, then its crosses' outlines;
  - the band of the stepping ring.
- Live ground is the Church's white light patch with an ink rim, as in the Reliquary's and the Bell's fights.
- **Busy:** in Ward I, two or three crosses up at once make a star of four to six lanes round the Lead Rat (`w1-cross-warn`, `w1-pyre`). It reads as "leave the middle", but single crosses are hard to tell apart there. Crosses thrown before a kneel still land during it (`w1-kneel`), over the bite window.
- **Weak:**
  - The trench fire is a white patch with black crossbars. It reads as live ground, not as fire.
  - The pyre stand-in, six `pole` bars, reads as a black rack, not a pyre.
  - The lull's condemned are few on screen when the frame is taken.
  These want the art in section 6.
- **Not this fight:** the red teeth at the screen's edge in `w2-trench-warn` and the fall frames are the Colony's own gorging HUD.

## 5. Wants a playtest

- **The chain.**
  - Is outrunning it, or biting a link, clear to a player who has not read this? Its lane is marked while it flies, but once it holds, nothing but the links and his hauling pose says "bite here".
  - Can a big, slow swarm get free of it? The bot's big Colony was hauled onto the pyre one to four times a fight.
  - Link bite time was 3.3 to 4.4 s with 250 rats and 4.1 to 5.7 s with 60.
- **Ward I's crosses.** With two or three up at once they make a star of lanes round the Lead Rat, and those already thrown still land while he kneels. Is the kneel still a clear bite window, or should a break clear his pending crosses?
- **The knot chain in Ward II.** He drags up to 16 rats to the pyre. Is that read as a second chain to break, or only as losses?
- **The trench fire.**
  - On the town's stand-in square, he lays his own three trenches; the Pits' own come from `pits_trenches()` once the streets lane lands. Check that the fire still reads, and still leaves room, on the real trenches.
  - The fire wounds by dwell; it is not light.
- **The lattice.** The cells between its crosses (about 4 m across) are safe as well as the gaps. The gaps shown first are the obvious refuge, but not the only one. Decide whether it should leave only the gaps, which would need denser crosses.
- **His stepping ring.** It takes the outer third of the seal in Ward III. Is the burning band readable as "come in"?
- **Thin Colonies.** A 60-rat Colony lost all three bot runs in Ward II. Check that this is "real danger" and not a wall for a human.
- **The Pits' townsfolk inside the seal.** Their kicks killed a thin Colony's Lead Rat once ("kick").
- **The bot.**
  - It walks in straight lines, with a detour round walls.
  - Exhausted bosses on seed 43's square sometimes sat where it could not get in for a while.
  - The bot is not a player.
- **`areas.gd`.** The comment above the Pits' end boss still says "Stand-in: the Inquisitor replaces this when built", and the header comment still names the Bell as the Pits' stand-in. The brief let this lane touch only the two lines. The streets lane or the merge should drop them.

## 6. Art needed

Nothing was drawn here. Every piece of the fight is made of the open-street Inquisitor's cut figure and kit and the Church's existing meshes. The stand-ins, and what a later art lane should cut in their place:

### Scale
- He is drawn at `BIG` 2.35, like the street Inquisitor: about 6.4 m to the hood's tip.
- People are at `SIZE` 1.35: about 3.7 m to the tip of a cone hood.
- The pyre is `PYRE_R` 3.1 m.

### 1. His poses in the sealed fight (at `BIG` 2.35)
- **`inq_haul0`, `inq_haul1`.** He hauls the chain hand over hand toward his pyre: leaning back 30-40°, one fist at his chest and one reaching, the chain running out of both. The stand-in is `inq_pull0/1`.
- **`inq_kneel0`, `inq_kneel1`.** On one knee after a chain breaks, the broken chain end in his fist and his head down under the hood. This is the bite window, so it must read at 34-55 m of view. The stand-in is `inq_stagger0..2`.
- **`inq_plant0`, `inq_plant1`.** He drives a cross staff into the stones with both hands, which shows where a cross will stand. The stand-in is `inq_raise0/1` and `inq_strike`.
- **`inq_burn0`, `inq_burn1`, `inq_burn2`.** On his knees on his own pyre:
  - he burns;
  - he folds over the stake;
  - he is a black heap in the faggots.
  The stand-in is `inq_stagger1/2`, then a `fall_cone` lying across the pyre with his `staff`.

### 2. The execution stakes of the seal
- 24 of them, at `ring_r` + 0.55 m: rough-hewn stakes about 2.6 m tall, with an iron band and a hanging rope end. The band carries the enemy-ink trim.
- **A lit variant for Ward III:** a black-rimmed red flame with a bone heart on the top of each stake. The ring band's fire now shows only as `InkEffects` flames at its edge.
- The stand-in is the `staff` at `STAKE_SIZE` 0.95.

### 3. The condemned
- **Bound to the stakes, at `SIZE` 1.35:** a sanbenito tunic and a tall paper coroza, hands bound behind the stake.
  - Two poses: `condemned_slump` and `condemned_strain`.
  - Up to 8 at once in Ward I and 6 in Ward II.
  - The stand-in is `tired_cowl` / `kneel` with a `rope` bar.
- **Fleeing in the lulls:** the same figure running with the cut rope trailing from its wrists, in a 4-frame run.
  - About 32 at once, as Crowd figures like the Bell's `flagellants`.
  - The stand-in is the Crowd's `pilgrims` band.

### 4. His pyre
- A heap of faggots about 2.6 m across and 0.9 m high, with a 3 m stake and a loop of chain round it, at the middle of the seal.
- **A lit variant:** flames the height of a man, red with a bone heart and a black rim.
- The stand-in is six `pole` bars and a `staff`, with `InkEffects` flames.

### 5. Crosses and the lattice
- **A planted cross post:** about 4 m, burning at the crossing. Its arms of light run out from its foot. Ward I's crosses are drawn at 1.7; the lattice's at 1.05.
- The stand-in is the `staff`, which drops in for the last 0.45 s of the warning.

### 6. The trenches
- **A trench mark:** a dug ditch edge cut in the enemy ink, 2.2-2.8 m wide, for the whole of Ward II. The stand-in is a Church `LANE` light patch held at warn 0.16.
- **Trench fire:** a strip of fire tongues running along the ditch at 9 m/s. The stand-in is `pole` crossbars every 2.4 m along the burning stretch, with `InkEffects` flames at its head.

### 7. The chain's end
- **An iron collar round the Lead Rat's neck**, about 0.6 m across.
- **A hooked ring round a knot of the Colony**, about 2.4 m across.
- The stand-in is a ring of six `link` meshes in both cases.


## Opus review (2026-12-08)

Merged horde (the Pits' own streets) into this branch and fought him again in the Pits (`--area=pits`, bot, seeds 43 and 57).

| Colony | Seed 43 | Seed 57 |
|---|---|---|
| 250 rats | won in 157 s, 211 left, 307 taken | won in 194 s, 56 left, 268 taken |
| 60 rats | lost (4 Lead Rat hits: trench 2, cross 1, lattice 1) | **won** in 177 s, 34 left, 93 taken |

- **The Pits' trenches never reach his seal.** All four fights used his own three trenches (`trenches_given 0`). The trenches the streets lane cut are short (about 9 m), they lie only in the pits' square street, and they sit on one side of it. His seal lands on the Exterminators' Square, which is cleared ground where four streets meet. So his own trenches are the Pits' trenches in practice, and that is how it stays: the fallback is the fight. The art lane should cut them as trenches in the Pits' earth (his "trench-edge mark"), not as bare ink lanes.
- **A thin Colony won once, in the Pits.** It lost half its rats doing it. On the town square every 60-rat fight was lost. Watch this at playtest before tuning him again: whether a thin Colony is in danger or walled off is the question for the playtest.
- **Walk on.** The Harbour's Bell now offers Walk on to the Pits (`areas.gd`, the Harbour's `next`). The Pits end the road until the Countryside's streets and the Cherub exist.
- **Checks fixed here.**
  - The Pits areas check now brings the Inquisitor, not the Bell, and checks that his stakes stand on the earth.
  - The chain drag check now watches the nearest the Lead Rat comes to the pyre over two grips. Before, it read a single 0.6 s sample, which caught a pause between hauls on seed 43.
- **Art (later, Opus).**
  - The trench fire reads as live ground; the pyre as a black rack; the Ward I crosses as a busy star.
  - The list in section 6 stands.