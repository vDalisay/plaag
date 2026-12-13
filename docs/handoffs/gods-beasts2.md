# Beasts 2 · 14 December 2026

Uncommitted on gods-beasts2. Paths below are relative to scripts/modes/endless unless otherwise marked. No picker.gd, HUD, Elites, arrival or death-flow edits. The shared lead_rat.gd edits only cancel an interrupted press. In round.gd the changes concern grants, Wrath and Walk on. The checks in check_areas.gd and check_flow.gd touch the Walk on setup and the inventory preview respectively.

## File map and choices

- sources.gd, round.gd, forsaking.gd. One Run-local copy of the wyrm card. The Egg occupies one inventory slot, shows progress in its title on the pause Perk page, has no effect or second level and gates the entire source, including Fire. Hatching changes that card in place and applies one effect. The count 500 means hatched. Restore sets it before replay. The existing stacks, perk_order, movement choice and recovery fields continue to do their jobs. Banish of the entry closes further offers. Trading the last card or Renouncing resets incubation. As before, a final companion level needed by an oath or dependent cannot be traded separately.
- Wrath costs the Wyrm its extra levels. The oath and other owned cards survive. The beaten body waits in the existing absent-form store until the new Egg hatches. There is no eligible Trophy during incubation so the existing three-Bones fallback pays. The incubation gate also closes Wyrm offers during its fight. Held Adults remain with the Run.
- scripts/components/infection_component.gd, crowd_infection.gd, street_arms.gd, street_houses.gd, crowd_doors.gd, siege_engine.gd, bosses/squares.gd, church/bell.gd, doctor.gd. Attribute lethal Infection before death callbacks or pool reuse. A capped meter remembers its last contributing source. The town's falling houses, hidden occupants, bell, Doctor's patient and direct trebuchet blows are town harm. Death Toll is unchanged. The Hellmouth claims its dead before the Crowd makes meals.
- movement.gd, lead_rat.gd, colony.gd, bone_wyrm.gd. The native nearest-of-Breed lookup returns at most five candidates in total, excluding Pups and rats the sim considers unavailable (raiding or knocked back). Immediate first Adult, then +2 Adults/s each second to 10. Paired input waits 0.4 s before the first. Empty reach and loss of control cancel the press. Thresholds use the existing toast.
- bone_wyrm.gd, beast_figures.gd. Pivot at the head, +Z forward. Turn at 5 rad/s, follow at up to 11 m/s, reseed beyond 30 m. Eighty samples 0.25 m apart. trail_at takes world metres and includes flight lift. Each stage scales placement and the muzzle offset, preserving gameplay reach. The legendary permits aimed breath even before flight. Reuse the Exterminator stencil shaders on all material passes.
- pale_rider.gd, street_arms.gd. Starts full. Refill starts at spend and continues through a ride. Guard circles at 3 m and checks the street cells when loaded. A telegraphed blow takes priority, then distance. Guard strikes one target. A press held across Walk on must be released. The existing player Surge edge precedes the guard check and uses surge_goal(). No queued rides. The jaw follows 4.5 m behind. Ride speed 18 or 36 m/s. Legendary keeps the existing protected-target rules. Walk on keeps fractional load and jaw credit, drops the active ride.
- prey.gd. Each Rooster counts only hens from his own flock. Leaving does not count. Halving Infection gain with the same percentage lost doubles both maximum and remaining Health. Double movement and spring speed and spur damage.
- bosses/charge_lane.gd, bosses/barrage.gd, bosses/hunt.gd. The existing locked 1.65 s tell, 0.68 s dash with progress raised to 2.5, then a separate 0.85 s warning facing back down the lane. Slash reaches 5.3 m through about 170 degrees. The slash uses the ordinary axe arc bleed and has the existing 1.65 s recovery.
- volleys.gd. The standing timer was already 3.5 s. A shaft could align almost along the view and shrank on impact. Keep the existing arrow at flight size, cant its tail across the page, bury the tip. Only one enemy arrow flight path was found in the checkout.
- siege_engine.gd. Existing boulder and crack mark. A 1.7 m square blocker on layer 1 and the Colony nav grid, separate from wrecks. Batch landings and expiry per physics tick. Keep a free collar, try nearby points within the impact if necessary and run the trench pocket test. Unsafe landings keep the visible stone without a wall. Stones belong only to this street.
- cows.gd. Retain the cow id, two existing sweeps, shadow, crater, six meals and self-damage. Cause now “the Siege of Caffa”.
- tests/rites_flow.gd, tests/boss_review.gd, check_flow.gd, check_areas.gd. Real-state checks and captures. The short cases accelerate incubation. The Town demonstration uses a locked first hand, supplied Adults and replenished Bands.

## Text and references for Opus

Under data/endless/perks, changed wyrm (Egg, with the hatched version in sources.gd), fire (restored), rider, manifest_rider, manifest_wyrm and cow. abominations.gd mirrors the two Manifest lines. picker_emblems.gd has short descriptions for the Egg, Rider and Caffa. sources.gd updates the oath warning. Embers' existing text promises three seconds of burning ground, another share per level. Each strip now expires three seconds after it is placed. Pulses every 0.35 s share a hit set across a single breath's overlapping strips. Each pulse does the gout's damage times Embers level. Caffa's replacement body awaits art.

ADR 0016 and plan 05 still give immediate access through either green card, the Skull, mass Sacrifice and unconditional legendary flight. Plan 05 also promises a ride every Surge. GLOSSARY entries needing revision include Bone Wyrm (Egg and wing gate), Pale Rider (guard and shared load), Siege Cow (replace with The Siege of Caffa), Ring, Sacrifice, Pounce (separate recovery), Wrath and Trophy (return and reward), Shroud (Caffa and the skeletal exception). Surge, Swear, Movement ability, Adult, Pup and Death Toll retain their meanings. Trebuchet and Executioner could document the new blockers and slash. The first review's Fire workaround is superseded. No separate single-shot enemy arrow producer was found to exercise. No physical pad was connected, so the pad check used the gamepad device setting and aim actions. ADR 0004's Shroud rule needs the Caffa exception alongside the Wyrm exception already documented in 0016.

## Art needed

Requested measurements are placement targets for Opus. No new art in this lane.

- Egg in a 100 × 100 Perk emblem. For a street hatch beside the Lead Rat, a roughly 0.8 m egg with a bone skull, whole, cracking, split and head emerging. Preserve readable progress.
- Wyrm at 0.30, 0.50, 0.75, 1.10 times the current figure. Spine lengths 2.10, 3.50, 5.25, 7.70 m. Split at the skull pivot. At unit scale allow a 1.4 m muzzle, 17 vertebral pieces of 0.41 m with taper, ribs on the trunk, shoulder and hip pairs with low stepping legs, folded and extended wings and tapering tail. Scale offsets with the stage. Keep crawl0–3, gather, gape, roar, fly0–3. Each pivot samples trail_at. Show the tail following the turn, feet planted and flight only when winged and manifest.
- Gorge on one normal Adult at a time, run in, open jaw, gulp and settle within 0.62 s, reaching a 4 m lift in flight. Embers needs a readable 3 s strip, 6–10 m long, 2.4 m wide or 4.8 m with Brimstone. Gout gather, start, sustain, die out, including the dive to ground.
- Rider at existing 1.3 placement beside the Lead Rat. Separate the blade, about 2 m, red from heel to tip with load_fraction from 0 to 1. Read ready, guard strike and empty on walk0–3, ride0–3 and rear. A distinct strike pose should reach the target 1.2 m away.
- Enraged Rooster at current size, about 1 m by the hens. Idle, bristle, run, startle, spring with both spurs and recover. Show the transition on the last hen.
- Executioner steps back, leans into the start, accelerates, plants, turns, winds up, slashes and recovers. Dash strip 3.3 m across. Separate 5.3 m arc and matching cut. Foot grit and stopping particles must leave both warnings clear.
- Existing arrow is 2.3 m long with about 10% buried. Cut a distinct planted pose and fletching readable against the street and fallen rats. Boulder about 1.7 m across in the 3.3 m radius impact, falling, embedded and crumbling at 10 s. Show when passable.
- Caffa needs the closed shrouded body, about 2.2 m long beside a person, spinning in flight, impact, bounce and lying as a meal. Preserve the 2.3 m self-hit warning and 4.6 m base splash. Replace the cow emblem in its 100 × 100 window.

## Verification

Godot 4.6.3, isolated runner and one job at a time. No performance measurements. From this worktree only, run the following in PowerShell with no pre-existing override.cfg. For quick, use just the first runner command. Pick one route per invocation of the Endless command. Rendered runs added -Rendered -FixedFps -Resolution 1920x1080 to the runner and --film-check to the route.

```powershell
$ca = python -c "from pip._vendor import certifi;print(certifi.where().replace(chr(92),'/'))"
if (Test-Path override.cfg) { throw 'Existing override' }
try {
    Set-Content override.cfg @('[network]',('tls/certificate_bundle_override="'+$ca+'"'))
    ./tests/run_tests.ps1 -LockWaitSeconds 600
    $route = '--endless-check --seed=43 --rites-check --beasts-town'
    ./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 320 -Arguments ($route -split ' ')
} finally {
    Remove-Item -LiteralPath override.cfg
}
```

The output directory timestamps use UTC, still 13 December while local review was on the 14th. All suffixes below extend --endless-check --seed=43. Logs are builds/test-runs/<run>/endless/godot.log or run_checks/godot.log. Runner durations in seconds include waiting for the other lane. A pass means a clean runner result.

| Suffix | Checks passed | Runner s | Run |
| --- | ---: | ---: | --- |
| quick | 138 | 14.41 | 20261213-233633-31216-9e061729 |
| none | 360 | 55.58 | 20261213-232758-35944-4dfd759e |
| --rites-check --wrath-check | 72 | 58.31 | 20261213-233111-35720-57ab7a89 |
| --rites-check --colony-check | 13 | 79.76 | 20261213-233210-27356-94052704 |
| --rites-check --beasts-check | 17 | 47.40 | 20261213-233749-43972-4391b8f5 |
| --surge-check | 4 | 12.09 | 20261213-232651-42856-d0bb75b9 |
| --boss-review | 28 | 56.33 | 20261213-233838-30444-f957d46d |
| --rites-check --beasts-town | 2 | 113.42 | 20261213-233332-30140-233f2836 |
| --rites-check --beasts-check rendered | 17 | 64.23 | 20261213-233527-296-8200dfc8 |
| --boss-review rendered | 25 | 52.63 | 20261213-233654-43264-542cd232 |

The last film pass used the full landing and a wider view for the slash. It passed 17 checks in 46.73 s (61358e13) and 25 in 46.13 s (95b55cb5). The same Beasts route passed headless, 17 checks in 44.84 s (20261213-234134-40936-5bc59025). Final quick passed 138 checks in 130.63 s (20261213-234221-2448-7864fb6b). Final Endless passed 360 in 97.21 s (20261213-234432-9004-f4cafcb2). git diff --check was clean and override.cfg was gone.

### Final stills

Viewed the five 1920 × 1080 frames from the private desktop. These are behaviour references with the present figures. The Wyrm is still a single rigid cut at the trail head. The guard strike uses the rear and swipe. The crater uses the existing crack.

- builds/test-runs/20261213-233959-26316-61358e13/endless/hatchling.jpg
- builds/test-runs/20261213-233959-26316-61358e13/endless/wyrm_turn.jpg
- builds/test-runs/20261213-233959-26316-61358e13/endless/rider_guard.jpg
- builds/test-runs/20261213-233959-26316-61358e13/endless/stone.jpg
- builds/test-runs/20261213-234047-42476-95b55cb5/endless/executioner_slash.jpg

### Observations

In the Town, the real picker dealt a locked Egg on Blight 1. The check supplied the Rider and 90 Adults, invulnerability, a Square and up to 36 market folk a second, up to 320 present. It suppressed ordinary hands, hunters and Church arrivals and requested a one-second Surge every seven seconds. No forced Egg progress on this route. Time from setup in game seconds.

| Time | 0 | 10 | 20 | 30 | 40 | 50 | 60 | 70 | 80 | 90 | 97.60 | 100 | 103.20 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Egg | 0 | 15 | 28 | 52 | 87 | 147 | 221 | 290 | 369 | 445 | 500 | 500 | 500 |
| Held | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 11 | 40 |

Hatch at 97.60 s, level 1. Granted Embers, held Movement and got ribs at 103.20 s. First minute, 18 strikes and 3 rides. This is a staged crowd demonstration. The short Beasts case exercises both sides of 499, same-flock enrage, the payment boundary, one tap, a sustained hold, level 5, ground damage, losing and trading an Egg, both input devices, jaw, Bell and temporary nav. The Wrath tour accelerates each death, then rehatches the Wyrm. The full route takes an incubating Egg through Town to Harbour. Physical controller feel, every source of Perks played manually, and an uninterrupted cross-Area Run with all the above together remain for review.

### Earlier runs

The first quick pass 8f0afef7 had 138 good assertions but the runner rejected Windows certificate-store access. The temporary pip certifi override used by the earlier Beasts lane made df4d4ffe green and was removed in finally after each invocation. The other early failures were 47c8f57a (preview assumed no incubation), 3c45225f (asked for a wall before a fresh square's nav was ready), 2fbc95e4 (Vector3 supplied to a Vector2 Band slot), 9215ac87 (one minute ended before hatch), 5a2958c7 (test helper forced a second hatch in successive kits) and 3acecbdd (helper left a meal under the Lead Rat, interrupting Pounce). Corrected and rerun. Earlier green 9542c76f and aaee3f49 predate the two burn and jaw assertions. bf6128f6 exercised the earlier dash setup. b8b0f3be retried feeding every other tick, so the sustained hold above supersedes its growth time. Earlier films aaee3f49 and a09bf766 caught a roof still clearing and the boss figure frozen off camera.
