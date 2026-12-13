# Wrath · 13 December 2026

Uncommitted in `gods-wrath` at `5308dc3b`. Opus has the look and play review. No new or recoloured art. Neither `crowd.gd` nor `harbour_folk.gd` changed.

## What changed

Files below are in `scripts/modes/endless/` unless a different path is given.

| File | Change |
| --- | --- |
| `round.gd` | Adds a deadline at the existing Wrath roll. Admits the first free Patron, announces it, handles death and Renounce, carries deadlines, sleep and absent growth in the Run snapshot. |
| `bosses/wrath.gd`, `scenes/modes/endless/bosses/wrath.tscn` | One Exterminator body, one marked attack per form, with the existing figures. |
| `bosses/charge_lane.gd`, `bosses/hunt.gd` | Share the Executioner's lane, including the moving front and the enlarged Lead Rat's near edge. The mark can persist into the rush. |
| `plates.gd` | Reports an outstanding arrival including queued announcements. |
| `sources.gd`, `forsaking.gd`, `effects.gd` | Hold the levels and open Rings through sleep. Reverse and restore the contributions where Perks feed the effect totals, stats, Breed shares and upgrades. Share the Altar's withdrawal with a whole oath. Pick the Trophy in Ring order. |
| `street_arms.gd`, `great_crow.gd`, `living_tide.gd` | Take a form out of the friendly tick, cancel its outstanding attacks, preserve growth and Manifest order, reuse the prepared Crow and Tide figures. |
| `glutton.gd`, `king.gd` | Unseat the Maw King from the Lead Rat. Let the same figure stand on the enemy without taking over the Lead Rat. |
| `drowned_god.gd`, `grabs.gd`, `sickness.gd`, `great_bubo.gd`, `pox.gd` | Release held people, limbs, houses and sores. A hostile Bubo never plants an allied heart. |
| `rites.gd`, `site_offers.gd` | Share the falling boss Trophy and pickup. Keep Altar trades, add one preview and confirmation per Patron and consume the Altar once. |
| `picker.gd`, `picker_emblems.gd`, `scripts/ui/menus/gnaw_menu.gd` | Use existing grey paper for sleeping cards and name sleep on the tab, in held Perk detail and in notes. Use the existing signature emblem for each oath. |
| `tests/rites_flow.gd`, `check_flow.gd` | One optional seeded street transaction repeated for each form. Keep unrelated staged fights separate from forced Temptations. |
| `GLOSSARY.md` | Clarify Manifest, Wrath and Renounce. |

## Decisions for review

- Twenty Run seconds from the roll, in oath order for simultaneous turns. The roll says “The … is in Wrath”. The arrival says “The … turns on you” on the toast and the Exterminator plate. Use its skull fallback until there is a cut for each Patron. Look for an open approach 8 m to the left first, then around the Lead Rat. First Night, a Landmark fighting its keepers, active bosses and arrival plates take priority. Journeymen give way.
- Use the next hunt's resistance in `bosses/ward.gd`. That owner counts hunts, Pilgrimages and Area health. Wounds use the Executioner's 1.35 and the Lead Rat's Vigilance and Area scaling. There is no separate per-minute multiplier in those owners. Divide the Infection rate cap by `WRATH_MULT` (1.25) and multiply the wound by the same constant. A marked core kills Followers as on the Executioner. Use the entrance protection and exposed recovery, without a second Ward puzzle or changing the hunt roster.
- Keep levels, prerequisites and growth while the form is away. Restart its attack cycle on return. No repeat births or other instant awards on waking. The Run snapshot carries the original deadlines. Restore a live boss at the front of the queue, still asleep and due immediately, with fresh Infection and position once the street allows it.
- Choose at death, in catalogue order within the lowest open Ring with an unheld Perk. Otherwise take a legal held level. A fully capped or subsequently invalid reward uses the usual three Bones. The Great Crow's fork still needs a choice.
- Renounce uses the Altar visit and burns every held level. No additional Adult purchase, Banish or curse. Clearing Wrath this way pays no Trophy. An old Temptation remains a Temptation. The next eligible blue Perk swears a new oath. The freed Patron can be sworn again from scratch.

## Seed 43 in the game

Use the runner's `endless` route with `--endless-check --seed=43 --rites-check --wrath-check`. This is a staged Round with the ordinary physics, Infection, picker, Altar, controllers and Trophy collection. Stop the spawner, Vigilance encounters and Crowd movement to isolate the hit. In a Square grant a path through the first Patron's Rings and two Rings of the next. Select a draft dice state that turns just the first on the next Temptation. This uses the real chance and grant code. The kits and roll are setup.

Observe the first twenty seconds headless. Skip 19.5 seconds of the repeated waits and the rendered waits. At the roll the manifested form and signature still work. At arrival the form disappears from the friendly list and its signature contribution becomes zero. Check the mark contains the stationary Lead Rat, take the blow, then set Infection to 99.6 and finish with a Bite. Check the Perks and friendly form return and walk over the falling Trophy. Every form hit, woke and paid its own Perk. The 1280 × 720 Square run `20261213-152448-27580-93287953` showed a 1.6875 wound for each. This proves the hit and finishing transaction, not the time to win a full fight.

| Patron | Existing attack and figure reused | Temptation → collected Trophy (Perk IDs) |
| --- | --- | --- |
| Rat Wheel | Titan's loose wheel, rolling at the street weapon's 13 m/s | `pox` → `teeth` |
| Great Crow | Great Crow's flare, drop share, dive duration and pull-up | `pounce` → `carrion` |
| Great Bubo | Great Bubo's swelling heart and five-times-size burst | `press` → `plague_bearers` |
| Maw King | Glutton's King and Pounce drawings, flight and strike frame | `deep` → `belly` |
| Living Tide | Living Tide's crest gathering and breaking across one lane | `march` → `wave` |
| Drowned God | The eye and one Great Limb's rise, rear, hang, fall and recovery | `crown` → `miasma` |
| Black Mother | Titan's Mother and three Dark Young running ahead of her | `lash` → `milk` |
| Rat King | Giants' tied King and charge using the spin duration | `crow_call` → `sewer_brutes` |

After the first Trophy hold the door action at a reserved Rat Altar. Preview and confirm Renounce for the Rat Wheel. All its levels and its Manifest left. The Great Crow stayed. The Great Bubo's next blue Perk filled the open place. Subsequent iterations use the same Renounce command directly. The sleeping card still uses a staged Blight hand, to compare Tail Flail with a waking card of the same Ring.

**Walk on** passed 4/4 in `20261213-151945-14004-36960a91` using a temporary `--rites-check --wrath-carry` branch, since removed. Grant both manifested forms, two Miasma levels and a roll turning both Patrons on Weeping Sores. Advance 20.1 seconds. Walk on through the Church's actual scene change. Town and Harbour had the Drowned God asleep, the Rat Wheel still manifested, both deadlines 21.025 and just the Drowned God against the Lead Rat. Renounce the living Drowned God in the Harbour. No Trophy, the Rat Wheel turned and Dirty Lancet swore the Great Bubo. Finish the Rat Wheel with a Bite. Walk on again. The Pits had no Wrath, no Miasma or Drowned God, Tail Flail working and the Rat Wheel back with the Great Bubo sworn. The snapshot is the existing Run carry mechanism.

**Repeat turn and held level** passed 5/5 in `20261213-153040-26972-4a95e9f4` using temporary `--rites-check --wrath-repeat` setup, since removed. Swear the Rat Wheel and Great Crow, fill the Rat Wheel's first three Rings, turn it on Weeping Sores before it has manifested and take its legendary during the fight. It first manifested on death. Walk over the Trophy and roll Wrath again with the same Patron still sworn. The two pickups raised Tail Flail from one to two to three.

## What to run

All launches used Godot 4.6.3 through `./tests/run_tests.ps1 -LockWaitSeconds 600`, one at a time. The runtime override below was temporary and the runner's error checks stayed enabled. Each run has its own `builds/test-runs/<id>/`. The table gives the arguments after the shared command. The first two arguments in every Endless array were `'--endless-check','--seed=43'`.

```powershell
$bundle = (python -c "from pip._vendor import certifi;print(certifi.where())").Replace('\','/')
if (Test-Path -LiteralPath 'override.cfg') { throw 'Existing override file' }
try {
    Set-Content -LiteralPath 'override.cfg' -Encoding utf8NoBOM -Value @('[network]',('tls/certificate_bundle_override="' + $bundle + '"'))
    ./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 190 -Arguments @('--endless-check','--seed=43','--rites-check','--wrath-check')
} finally {
    Remove-Item -LiteralPath 'override.cfg'
}
```

| Runner arguments | Result | Run |
| --- | --- | --- |
| No further arguments | Quick 138/138, 1.26 s | `20261213-153134-12728-127d7695` |
| `-Check endless -TimeoutSeconds 190` plus `--rites-check --wrath-check` | 58/58, 17.47 s. Rat Wheel 20.03 s, others 20.07 s, loss 1.6875 each | `20261213-153136-35956-cc13012f` |
| `-Check endless -TimeoutSeconds 510 -Rendered -FixedFps -Resolution 1280x720` plus `--rites-check --wrath-check --film-check` | 57/57, 67.92 s. Earlier Crow and Bubo warning frames on the second pass with an extra oath check, 58/58, 99.42 s | `20261213-152448-27580-93287953`, `20261213-152852-36556-25848a4b` |
| `-Check endless -TimeoutSeconds 210` plus `--rites-check --wrath-carry` | 4/4, 39.19 s, temporary setup above | `20261213-151945-14004-36960a91` |
| `-Check endless -TimeoutSeconds 200` plus `--rites-check --wrath-repeat` | 5/5, 11.81 s, temporary setup above | `20261213-153040-26972-4a95e9f4` |
| `-Check import -TimeoutSeconds 360` | Exit 1, 12.36 s. The editor scan generated `bosses/wrath.gd.uid` but the editor logged “Failed to read the root certificate store” despite the runtime override. Removed the two unrelated generated sidecars. | `20261213-153053-36280-7f039ff6` |
| `-Check endless -TimeoutSeconds 180` plus `--rites-check --trade-check` | 14/14, 11.24 s | `20261213-153154-28668-df765751` |
| `-Check endless -TimeoutSeconds 310` plus `--rites-check --quest-tour` | 41/41, 33.70 s | `20261213-153206-35660-6673069e` |
| `-Check endless -TimeoutSeconds 310` with just the shared seed arguments | Exit 1, 334/336, 40.28 s. Starting code also 334/336, 42.66 s | Final `20261213-153241-23560-1fa062a9`, baseline `20261213-151726-33920-18db6502` |

**Standard route and Mend.** I ran the starting tracked files in place at `5308dc3b`, saving and restoring my edits byte for byte. Both the baseline and final logs report exactly the same two failures. The stunned boss draws 15 rats against a lesser pile of 16, and the Sailors register zero hooks. Mend owns those failures. No assertions were relaxed.

In the first integration run the Elite and Journeyman instead got zero rats. The forced Perks had queued the Black Mother at 44.45 s and Rat Wheel at 44.54 s. The Black Mother found the street free at 176.54 s, just before Gnaws. A live boss bars both spawns. The existing fight setup moves scheduled hunts 120 seconds into the future. I applied the same interval from the current clock to those already queued Patrons in `check_flow.gd`. The two shorter piles passed again. Temporary tracing removed. See `20261213-151843-30756-660de3c1` and `20261213-152605-35948-81695c4d`. An early trade run also flagged an inferred jump type in the Maw King. The explicit float fixed it.

**Limits.** All eight forms were exercised. Opus still needs to judge a full fight, dodging, late Colony cost and readability at the two requested view limits. I did not play a full human-paced Run, separately stage every exclusion or test a fully capped catalogue. The Walk on probe used the Run snapshot through two scene changes. No separate disk-resume format was introduced. `git diff --check` passed. No override or temporary probe remains.

## Stills for Opus

These are the runner's unedited 1280 × 720 frames at a 24 m minimum view. The Crow and Bubo are from the second Square pass. The other eight are from the first Square pass. I chose the earlier warning for the Crow and Bubo so less hatching covers their bodies.

- `builds/gods-wrath/wrath_rat_wheel.jpg`
- `builds/gods-wrath/wrath_great_crow.jpg`
- `builds/gods-wrath/wrath_great_bubo.jpg`
- `builds/gods-wrath/wrath_maw.jpg`
- `builds/gods-wrath/wrath_tide.jpg`
- `builds/gods-wrath/wrath_drowned.jpg`
- `builds/gods-wrath/wrath_danse.jpg`
- `builds/gods-wrath/wrath_rat_king.jpg`
- `builds/gods-wrath/renounce.jpg`
- `builds/gods-wrath/sleeping.jpg`

## Art needed

Opus owns these cuts. All eight still use their sworn figures. In the stills the announcement, boss bar and mark carry most of the distinction. Check the hostile silhouette after the plate leaves, over a dense Colony, with the player's enemy ink. Dimensions below describe the current marked attack, not a request to change its reach.

| Form | At 13 m | At 70 m |
| --- | --- | --- |
| Rat Wheel | Turn the biting heads and axle against the Lead Rat as it winds up. 4.9 m lane. | An unmistakable hostile hub and leading edge on the lone wheel. |
| Great Crow | Distinguish the reared wings, folded stoop and pull-up from Carrion Call. 6 m lane. | Keep one hostile wingspan legible against its three shadows and the flock. |
| Great Bubo | Show the sore drawing in and splitting under the warning, about 4.1 m radius. | Separate the travelling heart from friendly sores and the hatched circle. |
| Maw King | Give the crouch, airborne body and landing jaws an enemy face. 2.65 m landing radius. | Read the giant's hostile head separately from the crowned Lead Rat, even during overlap. |
| Living Tide | Mark the attacking lip as it gathers, breaks and passes. 7 m front. | One hostile crest must survive the hatching and the swarm behind it. |
| Drowned God | Distinguish the eye, raised limb and slam tip from allied tentacles. 3.3 m lane. | A hostile root and a clear tip still visible when the limb flattens. |
| Black Mother | Mark both the Mother and the three Young as they leave her. 5.3 m lane. | The moving Young must read as the hostile front while their mother stays behind. |
| Rat King | Carry enemy ink through the knot and the outward heads as they charge. 11.6 m lane. | Preserve the hostile knot at the hub even when heads cross the warning or crowd. |

The two circle marks and six lane marks already exist. No missing telegraph shape. Review the hatched overlap on the Crow, Bubo and King. The arrival plate currently uses the existing skull. The grey “Asleep” tab reads at 720p. Check the held Perk at HUD size and cut a sleep mark if the grey and wording disappear there. Renounce currently borrows the Patron's signature emblem. It needs a distinct broken-oath emblem in the same card space, including the confirmation and burn.
