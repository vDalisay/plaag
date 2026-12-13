# Colony · 13 December 2026

Uncommitted on `gods-colony` at `e09d2efe`. Opus has the look and play review. I used the drawings already in this worktree. The Bosses handover was absent here.

## What changed

Script names are relative to `scripts/modes/endless/` unless written in full.

| Files | Change |
| --- | --- |
| `colony.gd`, `sources.gd`, `round.gd` | Derive the cap on inventory changes and before an immediate litter. Bound starts, births, Walk on and returns. Preserve Movement and Pounce clocks and defer the Movement offer during replacement. |
| `bosses/feral_cat.gd`, `bosses/rat_knotter.gd` | One line each in the Bosses area. The two rescue paths added rats directly to the sim. Both now ask the Colony for a place. |
| `scripts/ui/hud.gd`, `scripts/ui/hud_marks.gd`, `chain_marks.gd` | Count followers, including Pups and excluding the Lead Rat. Pop the cap separately. Keep the optional crown count abbreviated. Carry the second skill slot and the wound feedback. |
| `bone_wyrm.gd`, `glutton.gd`, `movement.gd`, `scripts/ui/hud_skill_slot.gd` | Every Adult held strengthens hellfire. Pointed Pounce, automatic moves, tap and hold, independent marks and recovery. |
| `data/endless/perks/pounce.tres`, `data/endless/perks/bellow.tres`, `picker.gd`, `picker_emblems.gd`, `sources.gd` | Card copy, oath and paired input prompts. |
| `glutton.gd`, `crowd_minds.gd`, `scripts/game/townsperson.gd` | Bellow and wake drop the street in place. Suppress forced movement during REEL and let residents fall and recover. |
| `giants.gd` | One two-second turn. Wrath already uses `giants.SPIN`. |
| `scripts/game/lead_rat.gd`, `lead_figure.gd`, `scripts/ui/wound_rim.gd` | Damage-scaled shake, a red drawing and a shorter rim. Shared Lead Rat edits are confined to `hit` and `_glide_pad_circle`. Endless `lead_rat.gd` is untouched. |
| `scripts/ui/settings.gd`, `scripts/ui/settings_panel.gd` | Saved Cursor speed under Controls, 50–200% in steps of 5%, default 100%. Glide only. Reach and deadzone stay the same. Row spacing is 38 page units. |
| `probe.gd`, `check_flow.gd`, `check_areas.gd`, `tests/rites_flow.gd`, `tests/town_flow.gd` | Grant the probe kit before stocking, cap its refill and count followers. Exercise the gorge setting, Walk on, the new Colony route and the full Town line. |
| `GLOSSARY.md`, `docs/adr/0018-the-colony-has-a-cap.md`, `docs/handoffs/gods-colony.md` | Domain terms, decision and evidence. |

## Rules and choices

- The two raises stack. A birth god gives 80 per green or legendary level and 100 per blue or purple level. Other gods, including the Maw King and Bone Wyrm, get only the universal 20 per blue or purple level. Ring zero contributes nothing. Clamp to 1,400. The Tide's legendary sets that limit directly.
- A falling cap removes Pups first, then Adults in native ID order. Settle pending events first. Removals have no death payout, Pyre or Sacrifice. Waking restores empty places. A rescue or Walk on takes an available place without feeding Giants. Rejection precedes litter consumption and Giant mass. Existing 60-Pup burst and 14/s refill remain. Only admitted births above 320 feed Giants with a waking Rat King Perk, above 200 with The Giants' Table. Knotted Tails still doubles their mass gain.
- The Maw King already pays every swallowed Pup (weight 1) and Adult (2). Let `s` be the new total. Bulk is `1 + 2.7s/(s+26)` plus `0.6 + 0.3 × stage` when manifest. Beyond the flat 15, the Bite gains `2.8√s + 4 × (bulk−1)`. Each meal adds `0.65 × weight/(1+0.04s)` health and maximum health, with 0.5 extra healing per Second Stomach level, except under Porcelain Teeth. Existing Manifest stages still advance at 35, 140, 400, 900 and 1,800 kills. The Wyrm's hellfire now deals `12 × Might × (1 + held × (0.005 + 0.01 × Charnel Hoard level))`. This gives every Adult value before the first stage at 40. Legs and wings still come at 120 and 300.
- Solo actions fire on press. Paired actions choose Pounce on release before 0.4 s or attempt Sacrifice once at 0.4 s. A refused hold never falls through to Pounce. Sacrifice retains 6 m, 5 s on success. Pounce takes priority over an automatic move. Use the pointed spot, falling back to motion then facing at full reach. Same 2 m minimum, `5 + 0.4 × bulk` maximum (7.5 base evolved), air drawings 5–7 and strike 8. Keep the gorge option. Recovery is 3 s times the existing Practice factor (−15% per level of the underlying move) and Nest cooldown factor. The old move keeps ticking underneath. The HUD uses two existing slots, centres 106 units either side when paired.
- Bellow and wake drop the street in place. (Opus at merge: they still bite, the bellow at `0.55 + 0.25 × stacks` power and the wake at 2.0, but only the ranks they knock down; Knights and above are untouched. C6 took away the fling, not the blow. Someone the bite kills does not fall: they die.) The lane had removed their damaging sweeps and echoes because they could hit protected ranks. Radii stay `1.25 × (3 + 1.9 × bulk) × reach` and 18 m. No 20-person limit. Grounded, free Band members start in the landed part of REEL for 1.5 s, with no velocity. Residents use the existing 0.25 s fall as a temporary action. Held, perched, indoor and door-crossing people stay in their own states. Other Maw blows keep their old throws.
- Spin 2 s + rest 2.88 s = 4.88 s. The four teeth already multiply power by the period, so each gains 35.56% at equal mass and haste. Surge still speeds the whole clock by 1.2.

## Why hits were easy to miss

An accepted Endless hit reaches the shared `hit` and emits `hurt`. The HUD's health crack and rim did fire. A directed hit printed on just the attacker's edge for five drawings at 12/s (0.417 s), with the longest claw reaching 40% of view height. Only an unknown origin nicked all four edges. The 250 ms figure overlay began in bone and stepped through two reds on the ordinary body, hidden by the Maw King. The HUD requested the same 0.45 shake for any loss. At full settings, before decay at 9/s, this gives about 0.25 m at 13 m of view and 0.72 m at 70 m, roughly 21 and 11 pixels at 1080p. The HUD's ordinary hitstop request is ignored by GameFeel. The shared wound stop already works. `world_overlay.flash_hit()` uses soft gradients and stays unused.

Now a hit uses the existing four-edge cut for five drawings at 20/s, retains the directional health crack and prints the existing red overlay immediately for one drawing (83 ms), including over the Maw body. Shake is `min(0.8, 0.45 × √HP lost)` before camera scaling. Screen shake at zero suppresses the three cues. Reduce motion removes the jolt and body flash, leaving the existing thin stationary rim for 0.15 s at nonzero shake. Reduced effects also selects that thin rim.

## In the real Round

Seed 43, Town square, spawner, Vigil and Church schedule suspended, god mode except for the hit. I granted the Perks and staged the people. The input went through `endless_movement`. The long observation and film controls were temporary. The shorter permanent route keeps the gameplay assertions.

- Started on Scurry at 0 / 100. Took Pounce and pointed 4 m right. The first press landed 4.00 m away. A second press during recovery did nothing. A press at the three-second tick started leap two, with the timer going from 1/60 s remaining to 3 s. The next automatic attack was a bellow.
- Placed three ratters, three men-at-arms, a Knight and a resident nearby. The Hourglass held the staging still. All six Band members entered REEL at their original coordinates, velocity zero, with 1.5 s left. The resident also had 1.5 s. The Knight stayed at POST with zero Infection. Released the Hourglass and delayed the next roar. All seven had 0.30 s left at 1.20 s and were out of knockdown by 1.65 s.
- Swore to the Wyrm. A four-tick tap Pounced. A hold during its cooldown gave the Wyrm one Adult. Observed 2.53 s and 4.95 s left and both captions. Requested 160 Adults with only two non-birth blue levels. Sim and HUD stopped at 140 / 140. Renouncing both returned Scurry and 100 / 100.
- Three Rat King's Crown levels and 240 immediate Adults filled 340 / 340. Thirty attempted Pups and Heel Bones paid no extra Bones or mass. Giants gained exactly 20 from births 321–340. Sleeping Rat King cut to 100. Waking returned 340 places with 100 occupied. Royal Guard, The Giants' Table and Manifest brought the cap to 620.
- With no Surge the saw reached 2.99 radians at 0.967 s. The active phase ended at 2.00 s after tooth index 3. The next turn was sampled at 4.90 s on the process clock. Granted the Tide path and requested 1,450 Adults. HUD reached 1,400 / 1,400 (1,399 Adults and one Pup headless, 1,400 Adults rendered). The area route separately checked the rebuilt cap from Town to Harbour.
- A guard hit of 2 took health from 4 to 2. Rendered at 13 m, the rim was 0.02 s in, the red overlay active and shake 0.347 m. With a synthetic right stick, saving and reloading 50%, 100%, 200% moved the cursor 0.0975, 0.195, 0.390 m in one 60 Hz tick. Reach stayed 5.59 m.
- Town retained both 26-Adult rout cases. Two Needle Teeth levels gave room for the 200-Adult line, meals and Breed sample. Added a 200-Adult assertion and 0.6 s of stationary Surge before the advance. Local weight reached 114 against the original 80 threshold, breaking one line. The Colony then killed 10 ratters and 7 mob and had 20 births.

## Runner evidence

Godot 4.6.3, isolated runs, one job at a time. Temporary `override.cfg` pointed `network/tls/certificate_bundle_override` at pip's installed certifi bundle, removed in `finally`. Run IDs are under `builds/test-runs/`. Timings include slot waits. I used `./tests/run_tests.ps1 -LockWaitSeconds 600` for quick. The base headless command was `./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 320 -Arguments ('--endless-check --seed=43' -split ' ')`. The following switches extend the argument string.

| Route | Result | Run ID |
| --- | --- | --- |
| Import, `-Check import` | Failed the Windows root certificate store check in 104.41 s. The asset scan and reimport finished. | `20261213-160702-14464-c4d0d784` |
| Quick | 138/138 in 1.28 s | `20261213-163149-13460-32cb221b` |
| Base Endless | 347/347 in 40.81 s | `20261213-163151-13460-ee6d7676` |
| `--rites-check --colony-check` | 13/13 in 34.39 s | `20261213-163115-13460-5dadc60b` |
| `--rites-check --wrath-check` | 72/72 in 24.48 s | `20261213-162341-34212-073c4394` |
| `--rites-check --trade-check` | 14/14 in 12.17 s | `20261213-163232-13460-5d30a719` |
| `--rites-check --quest-tour` | 41/41 in 40.30 s | `20261213-162620-34212-47ce0278` |
| `--town-check` | 15/15 in 50.11 s | `20261213-162803-36404-af1e844b` |
| `--surge-check` | 4/4 in 11.87 s | `20261213-162701-34212-0f2d1e64` |
| `--rites-check --beasts-check` | 3/3 in 11.62 s | `20261213-163244-13460-46fc5825` |
| `--areas-check` | 53/53 in 12.53 s | `20261213-162724-34212-f3be72e1` |
| Extended `--rites-check --colony-check` before trimming | 14/14 in 13.39 s | `20261213-162853-36404-ba0d2b20` |
| Same with `--film-check` and runner `-Rendered -FixedFps -Resolution 1920x1080 -TimeoutSeconds 410` | 14/14 in 38.51 s | `20261213-162907-36404-6702afba` |

Earlier Town attempts exposed a check script type error and a full line advancing before the Adults had gathered. The first film sampled the HUD too soon and exposed clipped paired captions. I fixed the type, staged the rally, waited for the HUD refresh and widened each caption to 200 units. `git diff --check` passed.

### Late street

```powershell
./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 310 -Rendered -Resolution 1920x1080 -Arguments ('--endless-probe --god --seed=43 --repeatable --perf-crowd=400 --perf-adults=220 --church-rats=220 --grant=milk,milk --full-crowd --crowd-gates --fixed-kit --street-only --start-at=600 --measure-from=608 --profile-from=608 --profile-1080 --limit=628' -split ' ')
```

Run `20261213-162945-36404-234e977c` passed in 50.10 s. RTX 3070, Forward+, uncapped, hidden 1920×1080. The log confirmed 220 Adults at setup with 300 places after the two Needle Teeth levels. The refill targets 220 followers and natural births and losses continue. Between 608 and 628 s, 1,644 qualifying frames averaged **87.08 FPS**. Frame p95 was 18.96 ms, render CPU 2.79 ms and GPU 3.03 ms at p95. Crowd mean 442.16, peak 451. This is a staged street measurement.

## Stills for Opus

Original 1920×1080 runner captures copied without editing.

- `builds/gods-colony/hud_13.jpg` — 0 / 100 at 13 m
- `builds/gods-colony/hud_70.jpg` — 140 / 140 at 70 m
- `builds/gods-colony/pounce.jpg` — airborne drawing 6 from Movement
- `builds/gods-colony/paired.jpg` — tap and hold captions and independent 3 and 5 counters
- `builds/gods-colony/bellow.jpg` — ratters left, men-at-arms right, resident below, Knight standing
- `builds/gods-colony/saw.jpg` — 0.967 s into the turn
- `builds/gods-colony/hit.jpg` — four-edge cut and red Lead Rat

## Open at merge

- Neither Lead Rat script has stun here. When Bosses lands, gate Pounce and Sacrifice while stunned and cancel any pending hold.
- Physical controller feel, natural drafting, audio and final art and motion review remain with Opus. These runs used scripted actions, granted Perks and the runner's dummy audio. No commit.

## Art needed

- **Hit edges.** Review a dedicated four-edge flash at full viewport, five drawings in 0.25 s with one thin reduced pose. The still uses the existing wound rim's all-edge cut, up to 10% of view height. No gradient.
- **Movement marks.** Pounce borrows Pack Leap and Sacrifice still falls back to Scurry. For distinct marks, cut a lunging Maw King and an Adult entering the Wyrm's jaws, each 60×46 in the existing 84×70 block.
- **Knockdown.** The ratters and resident read as prone. The armoured row and standard blend together. If unclear in motion, cut the man-at-arms flat, shield and standard down, then rising over the final 0.25 s of 1.5 s, at existing townsman scale (roughly 2 m). Current Band frames are landed REEL and its recovery, with the leaned pose under reduced motion.
- **Saw.** The round arrangement reads in the still. Opus to judge the cutting motion. If needed, use eight heads with crouch, gape, snap and hold over four tooth beats per 2 s. At mass 20 the size is 3.66, each rat about 2.71 before its build multiplier, on a 6.36 m radius.
- **Count.** Existing numerals and slash carry both views. No additional type needed.
