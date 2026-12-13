# Second beta playtest — plan review

**I would settle the clock, the Wyrm's progression and the Rider's charge before starting the two lanes.** The direction of the feedback is clear. Those three systems still have decisions that could produce substantially different games depending on what the builder assumes.

I also found a gap in the build assignments. Several of the additions after the grill have no explicit implementation owner.

I reviewed `gods` at `03e9eefc`, including the previous playtest decisions, ADRs, production scripts, Perk resources, existing checks and relevant handoffs. This is a read-only review. I changed no files, ran no tests and did not launch Godot.

## 1. Questions for the user

In order of importance. **Bold answers are my recommendations.**

### 1. What wins when the clock and the 60-second gap disagree?

- **A. Keep the 60-second gap. Scheduled bosses take priority, and ordinary Elites use available slots. Missed Elites expire.**
- B. Keep every scheduled Elite and let bosses arrive late.
- C. Let ordinary Elites share the street with bosses, retaining the gap between full bosses.

The proposed timetable cannot currently be delivered.

| Arrival | Time | Since previous arrival |
|---|---:|---:|
| First Elite | 1:20 | — |
| Second Elite | 2:20 | 60 s |
| Executioner or another Exterminator | 3:20 | 60 s |
| Elite | 4:20 | 60 s |
| Church | 5:00 | **40 s** |

There is a deeper problem. After 3:20 the alternating Exterminator and Church appointments are **100 seconds apart**. Fitting an Elite between them requires 120 seconds.

A therefore needs an explicit concession. Either some appointments move, or ordinary Elites become scarce after 3:20. I would make the boss timetable the primary rhythm and author the actual Elite slots alongside it.

### 2. How does the clock work outside the Town?

- **A. Restart the timetable on entering each Area, with local equivalents of the Bands and bosses. Keep the Abbey's Church-only structure.**
- B. Apply the new timetable to the Town alone for this playtest.
- C. Keep one continuous escalating timetable across the entire Run.

A preserves Walk on, the Shire's later starts and the identity of each Area. It also lets a fresh Harbour start have an intelligible opening.

I would explicitly complete the ordinary Area timetable with the Bell at 11:40, fourth Exterminator at 13:20 and the Area's sealed End boss at 15:00. That follows the proposed sequence and preserves the existing road through the game.

### 3. What happens to threats that currently depend on the build?

- **A. Remove the extra hunter for manifesting. Keep Wrath and the Forsworn as consequences of deliberate player choices. Let Curse and Pied Piper change numbers and toughness without advancing appointments.**
- B. Put all of them on the fixed timetable, including additional hunters.
- C. Keep the existing exceptions to pure time.

The first option gives the player a clock they can learn without making Temptation safe or turning purchased Curse into free rewards.

Wrath also needs a guaranteed opportunity to arrive. Otherwise a crowded schedule could make the displayed risk practically meaningless.

### 4. What do harmless townsfolk actually do?

- **A. Ratters and the mob still approach, but cannot attack, pin the Lead Rat, form a fighting line or Rout Adults. Residents flee.**
- B. Everyone harmless flees.
- C. Ratters and the mob still surround and physically obstruct the Lead Rat.

A keeps the satisfying early food supply without turning the opening into a chase after scattered victims. C can still kill the player indirectly by trapping them under an Elite's attack.

I would read “only lone guards” as applying to ordinary townsfolk. The two early Elites and dangerous Prey clearly have their own attacks. Landmark and Chest keepers need the same classification.

### 5. Which victims count towards the Egg's 500?

- **A. Every enemy actually killed by the Colony, including Prey, Elites and bosses. Exclude enemy friendly fire and despawning.**
- B. Only people killed by the Colony.
- C. Every addition to the Death Toll, regardless of cause.

A best matches W1. It also makes an early Egg start progressing immediately.

This matters technically. The Death Toll excludes Prey and Exterminators, while a Trebuchet can kill townsfolk and increase the Toll. Neither existing counter answers W1 exactly.

### 6. What happens when the Egg or Wyrm is given up?

- **A. Losing the unhatched Egg loses its progress. Once hatched, it stays hatched for that Run, and already sacrificed Adults remain held.**
- B. Every loss of the Wyrm requires another 500 kills, with held Adults retained.
- C. The Egg cannot be traded away before hatching.

A fits the existing decision that the Wyrm keeps its Adults even after Renounce. It avoids making a player incubate a second Egg for a Wyrm already holding 300 Adults.

Banish must still be respected. Banishing the sole Egg should deliberately close that god for the Run, with a warning.

### 7. Can a Wyrm fly without wings?

- **A. Flight requires both 300 held Adults and the legendary. The legendary immediately grants aimed hellfire, even before flight.**
- B. The legendary grants immediate flight and wings at any size.
- C. Withhold the legendary until 300 Adults are held.

A makes feeding meaningful throughout the build while keeping a legendary pick immediately valuable. C could make the legendary unreachable for an unsworn Wyrm, which cannot use Sacrifice.

### 8. Which Adult does Sacrifice take, and how dangerous is holding it?

- **A. One nearby Adult within the existing 6 m, nearest first. Holding accelerates to a bounded rate and can empty the Colony.**
- B. Take any Adult in the Colony, regardless of distance.
- C. Take nearby Adults but always preserve the last one.

I favour A, with a starting tuning of two Adults a second climbing to ten. Stop when there is nobody eligible and require a fresh press before feeding resumes.

At ten a second, 300 held represents at least half a minute of sustained sacrifice. Without a ceiling, a brief controller hold could erase a whole build.

### 9. How does the player get to spend a full scythe before the Rider does?

- **A. Give a full scythe a short moment of readiness, around 0.4 seconds, before the automatic strike. A new Surge wins during that moment.**
- B. Strike immediately whenever a nearby enemy exists.
- C. Reserve the charge whenever the player is aiming a Surge.

B makes the advertised ride almost impossible to command on a crowded street. A gives the player a readable choice.

I would restrict the automatic strike to enemies within a short distance of the Lead Rat, preserve a full charge when nobody is close, and begin with the existing three-second recovery.

### 10. What does the Rider's legendary do now?

- **A. Keep the scythe rule, halve its recovery, retain the double-speed ride and the Hellmouth's whole-line swallow.**
- B. Keep the existing legendary exception of a ride on every Surge.
- C. Give him two stored strikes.

A preserves the new language of the scythe and still gives a large, immediately felt improvement. The ordinary Hellmouth should continue requiring And Hell Followed, with its existing Pup conversion applying to both automatic strikes and rides.

### 11. Does Cerberus replace the Houndmaster's summons?

- **A. Replace the dog summons with the fan of bites and the three fireballs.**
- B. Keep the summons as a third attack.
- C. Keep summons only when Anointed.

The current three-headed creature is the Houndmaster. Its actual attack summons dogs. Adding both new attacks on top risks making one of the first two Elites considerably more dangerous than the others.

### 12. What does Try again mean after walking through several Areas?

- **A. Start a fresh Run in the Area where the Lead Rat died.**
- B. Restart in the Area where this Run originally began.

A is how I read “the same Area.” A player who spent twenty minutes reaching the Pits should be able to practise the Pits immediately, with their Nest upgrades and a fresh Colony.

---

## 2. Clashes and how I would reconcile them

### Critical — The clock has considerably more owners than the plan names

> **T1:** “The Colony's strength changes nothing about what comes or when.”

> **ADR 0017:** “The Colony's Adults call the next Tier in early” and “The kill rate still sets how many people come.”

T1 and T4 supersede both rules. Removing the early Tier calculation alone leaves the game responding to strength.

| Existing behaviour | Where |
|---|---|
| Adult weight calls a Tier early | `pressure.gd:165–183` |
| Kill rate increases the desired Crowd | `crowd.gd:565–580` |
| Kill rate shortens the next Band delay | `crowd.gd:630` |
| A manifested form schedules another hunter | `round.gd:1707–1710` |
| Manifesting makes reinforcements faster and harder | `round.gd:1823–1826` |
| Curse and Pilgrimage accelerate Vigilance | `vigilance_director.gd:185–193` |
| Pilgrimage additionally shortens Church hours | `church/schedule.gd:215–219` |
| Exterminators have an independent 240-second period | `data/endless/config.tres:11` |
| Elites must be affordable and find a Band | `vigilance_director.gd:278–389` |

**Reconcile:** One Area-time schedule owns eligibility and appointments. Keep strength for deciding the outcome of combat, including break lines and Routs. Keep population limits and refuse impossible placements, but prevent those limits creating an accumulating debt of overdue enemies.

The `Crowd`, `Tier`, `Vigilance` and `Band` glossary entries need corresponding amendments.

### Critical — The current arrival queue can destroy the intended pacing

> **T1:** “Elites every 60 s from here.”

> **First playtest B1:** “No two boss-class arrivals … within 60 s of each other, and none while a boss fight is on.”

`arrivals.gd:14–29` admits the oldest waiting ticket. It remembers successful arrivals, with no expiry for an overdue appointment.

The previous handoff already records an Exterminator due at 720 seconds still waiting at the 900-second cutoff, ahead of the End boss warning. See `docs/handoffs/gods-bosses.md:68`.

Adding more appointments to that queue would recreate precisely the pile-up the first playtest tried to remove.

**Reconcile:** Treat ordinary Elites as replaceable appointments, preserve important encounters, and define the priority of pending Wrath, the Forsworn and End bosses. Specify whether the clock records spawning or first appearance on screen. I recommend spawning, with separately controlled entrance distance.

### Critical — Harmless is more than a zero attack budget

> **T2:** “Ratters, the mob and residents never strike the Lead Rat or the rats.”

> **GLOSSARY, Band:** “A Torch Mob or the Watch hunts the Lead Rat and strikes at it.”

There are at least five independent paths to harm.

- Follower swings spend the Band's budget in `crowd.gd:1825`.
- Lead Rat strikes use separate limits in `crowd.gd:1844–1889`.
- Contact jabs bypass that budget in `crowd.gd:1689–1715`.
- A healthy townsperson can kick through `prey.gd:1174–1248`.
- Individual residents have their own weapon and contact components in `scripts/game/townsperson.gd:267–308,386–390`.

A passive person can also take up arms through `crowd_minds.gd:368–402`. Hostile bodies obstruct the Lead Rat independently of attacks at `crowd.gd:1726–1757`.

**Reconcile:** Give everyone an explicit combat permission based on their actual role and origin. Consult it before beginning and resolving attacks. Distinguish a lone guard from the Watch, even when they share a townsfolk definition.

The current Watch has a minimum Band of ten. A one- or two-person patrol needs its own spawning rule.

### High — The opening table will not actually start at 0:00

> **T1:** “0:00 ratters, mob, residents.”

> **Current Crowd:** `if room < 6 or minute < 0.3` — `crowd.gd:599`.

`_minute()` subtracts the first minute. The ordinary Band director therefore waits until approximately 1:18 at normal pace. The director's purse also starts empty, and `pressure.gd:94–102` marks already-due Tiers as announced.

**Reconcile:** Explicitly populate the opening street. Admit ratters and the mob immediately without requiring their usual purchase and announcement cycle. Otherwise the first Elite can arrive almost alongside the first ordinary Band.

Also settle what happens to early Cordons. The existing Town fallback specifically chooses a mob before the Watch appears (`pressure.gd:423–425`).

### High — Halving Band attacks will not halve losses

> **T3:** “Each Band keeps its own attack budget … roughly halved.”

> **ADR 0017:** “How many rats a Band kills depends on its Tier and on how many rats are on it.”

`Band.refill()` controls swings, while telegraphed strikes can kill followers separately. Routs are another independent source of losses.

The Fire Watch is also explicitly unranked in `data/endless/pressure_ladder.tres`, so it has a break line but currently cannot cause a Rout. The Harbour Watch is ranked at Tier 2 and likewise falls below the Rout threshold.

**Reconcile:** Halve the existing follower blow rates and preserve the other established distinctions. Measure actual losses per encounter before promising the player half as many deaths. Keep Routs restricted to the existing eligible armed ranks unless that rule is deliberately changed.

### Critical — The Egg breaks the dealer's fundamental assumption

> **W3:** “Nothing of the Wyrm's past the egg is offered until it hatches.”

> **ADR 0016:** “Holding either Perk of a Ring opens the next.”

> **Plan 05:** “Taking it grants the prerequisite at level 1 too … No ring can be a dead end.”

The first beta review deliberately made Fire another source of the Wyrm. `fire.tres` currently grants both `fire` and `wyrm`. `sources.gd:145–169` allows one Perk to stand in for another and supplies missing prerequisites automatically.

Deleting the extra effect from Fire is insufficient. A blue card could still bring an unearned Wyrm through the prerequisite mechanism.

**Reconcile:** Make incubation an explicit exception to the Ring rule, enforced centrally in `sources.accepts()` and respected by inventory previews. Keep Fire independently useful during incubation. Hatching transforms the existing Egg into level one without another hand, another oath, another Temptation roll or an extra level of Lean.

Check every acquisition path, especially:

- Double-stack Chests and premium Landmark offers, which simulate prospective ownership through `sources.put()`.
- Rat Altar trades, Banish and Plague Bonfires.
- Trophies selected before hatching or before another hand changes eligibility.
- Locked cards and guaranteed legendary offers.

`round.gd:1215–1235` applies grants without running the complete `open_perk()` test again. That boundary deserves particular attention.

### High — Hatching is not swearing

> **W3:** “Until it hatches the Lead Rat keeps its Movement ability.”

> **ADR 0016:** “Swearing to it replaces the Lead Rat's Movement ability with Sacrifice.”

Keep the existing oath rule. Picking the Egg, reaching 500 and taking further green levels must all leave Movement alone. The replacement happens only when actually swearing.

This also means a Wyrm obtained as a third god through Temptations cannot receive manual Sacrifice. It can still gain Adults through The Pyre. That is a meaningful consequence worth telling the player before the pick.

Update the existing wording in `sources.gd:205–209`, which currently promises every Adult within 6 m every five seconds.

### High — The Rider's charge conflicts with both Surge and his legendary

> **R2:** “Surge with an empty scythe does nothing for him.”

> **`manifest_rider.tres`:** “Death rides on every Surge, twice as fast.”

> **GLOSSARY, Surge:** “For as long as the player holds the Surge input.”

The Rider currently reads the beginning of a Surge at `effects.gd:414`, while the Wyrm reads a held Surge continuously. The legendary Rider can immediately restart a ride and clear his hit tracking (`pale_rider.gd:65–84`).

**Reconcile:** Spend one charge on one new player-initiated Surge. Holding Surge should neither repeatedly dispatch him nor store an unexpected ride for later. Finish the outward pass and return before accepting another.

The Rat Bell is particularly important. It forces the Colony to Surge for eight seconds without the Lead Rat's input. Preserve the distinction so a pickup cannot spend the scythe.

### High — The Egg and Rider need genuine kill attribution

> **W1:** “500 kills by the Colony.”

> **GLOSSARY, Death Toll:** “Everyone killed since the start of an Endless run.”

`effects.gd:208–217` responds to changes in the general Death Toll. `round.gd:2006–2007` has another count that adds Prey. Neither records responsibility.

The enemy Trebuchet directly infects and kills its own townsfolk at `siege_engine.gd:463–471`. The Rider already takes special care to prevent swallowed victims also becoming meals (`pale_rider.gd:144–154`).

**Reconcile:** Record the source of a lethal Infection once. Count delayed Perk damage, Embers and indirect Colony effects consistently. The Egg and Hellmouth should observe the same death without awarding it twice.

### High — The new death journey changes an accepted navigation rule

> **D2:** “Death page → results … → the Nest … Try again … or The Shire.”

> **ADR 0011:** “After a run the player lands on the Shire in front of the threshold they left from.”

> **GLOSSARY, First Night:** “It is not a Run … comes back at the start of the lesson it died in.”

The exception should apply to an ordinary Run ending in death. Keep the existing First Night route and the victory routes.

`results_panel.gd:231–270` currently records Bests when Results opens but pays the wallet when Continue is pressed. `Run.finish_round()` also increments the Run count and changes the next seed.

**Reconcile:** Both Results buttons must settle the Run exactly once. Carry only the retry destination into the Nest. Use `Run.start_in(area_id)` for a fresh attempt, preserving the existing `night_return` priority in `nest.gd:403–419`.

The Shire's pending reveals and ravages must survive consecutive retries.

### High — Slain by cannot reliably be built from today's cause string

> **D1:** “By name … from the last blow's cause.”

> **Current causes:** `"impact"`, `"elite"`, `"armed jab"`, `"arrow"`, `"Church light"`.

Those describe attacks, often without identifying the attacker. Worse, `lead_rat.gd:158–172` applies bleeding directly to health, and the saved wound contains damage and timing but no attacker.

A player could be cut by the Executioner, hit by somebody else, then die from the Executioner's bleeding. The last direct blow would identify the wrong killer.

**Reconcile:** Capture attacker identity, attack kind and the player-facing name when the damage is inflicted. Store the bleeding wound's owner separately. Keep the identity after the attacker has died or left the street. Finalise the cause only when Revival has failed.

Include cursed Perks, environmental hazards, Prey, Wrath and Journeymen. A death from the player's own Siege of Caffa should say so.

### Medium — P5 and G1 touch three distinct feeding systems

> **P5:** “No rats come to eat the corpse.”

> **G1:** “The ring goes; each kill keeps its blood spill and small shake.”

The relevant systems are separate.

- `death_plate.gd:131` has explicit gnawing, fighting and stone-taking stages.
- `results_panel.gd:404–426` independently puts feeding rats around the remains.
- `gnaws.gd:17–24` distinguishes `LEAST` for ordinary kills from `LESSER` for Elites and Journeymen.

Remove both decorative sizes of corpse ring. Preserve actual Feed, Trophy gnawing, the Lead Rat's gorge and the Colony physically piling onto a stunned boss during a Ward.

The blood and shake currently happen when the decorative pile lands (`gnaws.gd:195–210`). They need to survive removal of the pile itself.

### Medium — Caffa already has much of its proposed gameplay

> **C1:** “Each body also splashes Infection.”

> **`cows.gd:90–91`:** Existing sweeps already apply `4000.0` and `320.0 * arms.scale_damage()`.

A further Infection application could simply hit dead victims twice. I would use the existing central impact and make the surrounding sweep the explicit plague splash. Preserve the curse's self-damage, its six meals and its existing identity in saved inventories.

There is also a glossary exception to record.

> **GLOSSARY, Shroud:** “Nothing in one stands, rings or is hurled for the Colony.”

Caffa deliberately changes this rule.

Of the nine resources marked cursed, **three are parked** — Cradle of Lead, Hollow Fangs and Rotten Milk. C2 can review all nine without inadvertently returning those three to hands.

---

## 3. Suggestions to make the feedback land

| Priority | Suggestion | Cost |
|---|---|---|
| 1 | **Show the Area clock.** A compact `03:12` gives the player something to learn. Keep total Run time for Results and the Year for the bell. | Small |
| 2 | **Give the first boss a clear change of pace.** Let the opening teach feeding, a lone guard teach dodging, and the two Elites teach marked attacks. At the Watch's first arrival, explicitly announce that armed Bands now fight back. | Small |
| 3 | **Make incubation a visible investment.** Show `317 / 500`, celebrate hatching immediately and tell the player that the next blue pick unlocks Sacrifice. Show held Adults and the next growth threshold afterwards. | Small–medium |
| 4 | **Measure when 500 kills actually happens.** Record Egg acquisition, hatch time and first flight in ordinary play. A threshold of 500 could arrive in the opening for a strong build or never arrive for a weak one, especially after removing kill-rate population growth. | Small |
| 5 | **Make the Rider protect the Lead Rat.** Choose the nearest living threat to the Lead Rat within a short radius, prioritising somebody already winding up a blow when distances are comparable. Avoid wasting the charge on distant passive food. | Medium |
| 6 | **Let the player feel the legendary immediately.** Combine the four-second choice and Manifest sequence into one event. Resume with the existing awakening protection and immediate demonstration of the new ability. | Medium |
| 7 | **Make the numerical card line authoritative.** Derive subsequent levels from actual values. Keep oath consequences, Adult costs, prerequisites, curse drawbacks and Wrath odds separate and always visible. | Medium–large |
| 8 | **Give Sacrifice an obvious stopping point.** Briefly acknowledge each new stage during continuous feeding. The player should know they have reached 40, 120 or 300 without having to release the input and inspect a menu. | Small |
| 9 | **Keep each Executioner attack independently avoidable.** Lock the dash line, accelerate along it, then give the finishing arc its own warning and recovery. Let someone who dodged the dash have time to dodge the slash. | Medium |
| 10 | **Make the first retry effortless.** Default focus goes to the Nest on Results. From the post-death Nest, default the exit towards Try again, with the destination Area named. | Small |

### A couple of particularly cheap wins

**P2 already has a rarity mapping.** `perk_def.gd:7–16` maps grey and green to common, blue to uncommon, purple to rare and Ring 4 to legendary. Use that mapping instead of introducing a second rarity system.

**P4 is already half implemented.** The top-left HUD reads the follower count and cap in `hud.gd:203–210`. Remove the denominator from `chain_marks.gd:180–181` and preserve the existing overhead-count setting. Keep the numerator consistent in both locations.

**T10's standing arrows already exist.** `volleys.gd:14,65–92,187–215` retains them for 3.5 seconds, with a forty-patch limit. Investigate why that behaviour did not register during play before building a second implementation.

---

## 4. Implementation and regression risks

### 1. Walk on and restoring a Run

**Highest risk.** The existing snapshot replays `perk_order` before restoring the companions' private state (`round.gd:1604–1624`).

A naive Egg implementation can therefore hatch immediately, restart at zero, restore duplicate Wyrms or grant a free level during replay.

Preserve:

- Egg ownership, progress and hatch state.
- Wyrm levels, held Adults and breath recovery.
- Rider charge and partial Hellmouth conversion.
- The underlying Movement choice and Pounce recovery.
- Bleeding's actual killer.
- Pending Trophy choices, Wrath deadlines, last arrival and remembered introductions.

Reset street-specific state, including Wyrm trail positions, temporary blockers, active rides and held input.

The lasting save in `scripts/game/run.gd:453–478` contains progression. Walk on uses an in-memory snapshot. Keep those responsibilities separate. A fresh Try again must never consume the previous Run's snapshot.

### 2. The two lanes currently overlap, and some work is unassigned

`feedback_beta2.md:63–67` predates the full consequences of the additions.

| Work | Assignment I would make |
|---|---|
| Clock, Town, arrival arbitration, T5, T9 | Clock |
| Houndmaster/Cerberus behaviour | Beasts 2, coordinated with Clock over `elites.gd` |
| W8–W9 growth and trail behaviour | Beasts 2, explicitly |
| W5 Embers behaviour and Caffa splash | Beasts 2 |
| D1 damage attribution | Dedicated integration pass across both lanes |
| D2 Results, Nest and retry | Clock or a subsequent flow pass |
| G1 removal of decorative gnaws | Subsequent flow pass |
| P1–P3 picker timing, manifestation and text | One agreed picker contract before either lane changes it |

The major shared files are `elites.gd`, `round.gd`, `picker.gd` and the damage entry points. I would settle ownership before branching.

### 3. Existing checks that will fail or give misleading confidence

| Check | What changes |
|---|---|
| `tests/town_flow.gd:25–41,89–95` | Explicitly expects strength to bring Tiers early. Reverse this expectation. Preserve the break, Rout and Breed-weight checks. |
| `tests/rites_flow.gd:886–905` | Asserts that Fire alone brings the Wyrm, bypasses a burned Skull, and that one Sacrifice takes forty Adults with a five-second recovery. |
| `tests/rites_flow.gd:906–931` | Rider assumes the previous rest timer. Preserve the controller aiming and bystander checks with a charged scythe. |
| `tests/rites_flow.gd:986–1008` | Assumes immediate Wyrm access and a five-second Sacrifice cooldown alongside Pounce. |
| `tests/rites_flow.gd:101–165` | The Wrath tour constructs each god's complete build. Its Wyrm setup will need a legitimately hatched state. |
| `tests/boss_timeline.gd:10–58` | Forces a manifested Maw, kills encounters after 36 seconds and checks spacing plus eight arrivals in fifteen minutes. It cannot prove the proposed timetable. |
| `check_flow.gd:2926–3113` | Requires decorative corpse piles, rat counts and tug timing. Preserve the actual boss pile and bounded shake checks. |
| `check_flow.gd:4545–4589` | Requires the pack eating the Lead Rat, fighting for the stone and Continue leading to the Shire. |
| `check_areas.gd:111–207,980–1010` | Assumes existing Church hours, Vigilance manipulation, the 15-minute End boss and Walk on reset. |

Keep the existing payment, ownership, wallet, Bests, input swallowing and save integrity checks. Particularly preserve the distinction between spending Adults at a site and giving them to the Wyrm. They intentionally have different effects.

### 4. Controller and input handling

`movement.gd:146–169` currently commits a paired hold once and clears it. Continuous Sacrifice needs a different input state.

The dangerous cases are:

- Releasing after a hold accidentally Pounces.
- A failed Pounce turns into a Sacrifice.
- Holding through a picker, stun, Trophy gnaw, Wrath or Area transition starts feeding again.
- An empty Colony begins consuming newly matured Adults because the button is still down.
- The press that accelerates a legendary also selects the next banked hand.

The Rider already has a fix for reading the intended stick position immediately through `surge_goal()` in `scripts/game/lead_rat.gd:586–592`. Preserve it. The gliding cursor can still be on top of the Lead Rat when the player starts a Surge.

There is another existing interaction worth catching. The Rat Bell forces Surge for eight seconds, while Rout recall checks `colony.surging`. Releasing the button during the Bell can therefore fail to recall scattered Adults. See `scripts/game/colony.gd:1187–1199` and `crowd.gd:1632–1654`.

### 5. Late-street performance and navigation

The previous review measured **87.56 FPS with 400 people and 220 Adults**, with a frame p95 of 19.49 ms. Its handoff explicitly says that street had neither the Rider nor the Wyrm (`docs/handoffs/gods-review.md:52`).

The new risks are concentrated in four places.

- **Rider targeting:** Reuse the spatial query in `street_arms.gd`. Avoid scanning every person each frame to find somebody he cannot strike yet.
- **Continuous Sacrifice:** `colony.gd:51–64` currently walks the entire rat list. Repeating that operation for every individual Adult is expensive at the 1,400-follower cap.
- **Wyrm motion:** Keep a bounded, distance-sampled trail. Reset it on large relocations. The head's actual orientation must agree with the hellfire hit area, including Brimstone and aimed Surge breaths.
- **Trebuchet stones:** Dynamic blockers clone and refresh navigation in `scripts/game/colony.gd:245–280`. Batch changes on landing and expiry. Reuse the Gravedigger Captain's pocket prevention so a stone cannot imprison the player against a wall or seal a required route.

The current boulder is only a nine-second entry in a sixteen-item wreck list (`siege_engine.gd:441–459`). Its collision lifetime must be independent of that list. Removing an old decorative wreck must never leave an invisible wall.

### 6. Presentation timing can change gameplay

The picker currently resumes the street before emitting the final choices (`picker.gd:663–682`). Manifest then starts another sequence in `round.gd:1328–1361`. Two legendaries can come from the same hand.

Treat the four seconds as one total sequence. P1 should double only the remaining sequence, once. Preserve reduced motion and grant each Perk exactly once. Avoid letting the street advance between a choice and its manifestation.

For T9, `announce/announcer.gd:95–110` records a boss as seen when the intro is requested. That happens before it has played. The HUD needs a separate per-actor condition for first visibility and intro completion, including disabled announcements and repeated Church prints. Once admitted, I would leave the bar visible for the fight.

For P6, `loading.gd:374–382` uses fixed runner phases and fixed angular positions. The loading screen already pumps frames during construction. Make the motion use that same clock, preserve reduced motion and check the final rendered aspect ratio at 1280×800.

---

## 5. What I would require from the next playtest

Following the project's minimal-test policy, I would concentrate the final acceptance on five real-game experiences.

1. **Two Town openings with very different builds.** A small Colony and an aggressively growing Colony encounter the same scheduled threats. Neither takes an unexplained civilian hit.
2. **A deliberately slow boss fight.** Survive well past the next appointment. Confirm the game recovers without a procession of overdue Elites and without losing the End boss.
3. **An Egg taken naturally.** Walk on before it hatches, hatch it, swear, feed it through a growth threshold, provoke Wrath and recover it. Repeat with Pounce on a controller.
4. **A crowded Rider Run.** Demonstrate automatic protection, a deliberately commanded ride, an empty scythe, correct Hellmouth births and the legendary improvement.
5. **A death after Walk on.** Die from delayed bleeding, verify the killer, enter the Nest, spend Bones and retry the correct Area. Confirm a fresh Colony, one payment and the eventual Shire reveal. Separately preserve the First Night lesson return.

**My strongest recommendation is to resolve the timetable first.** The Egg changes how the player builds, and the Rider changes how they fight. The clock determines whether they have enough breathing room to enjoy either of them. The current proposed numbers would otherwise force the builder to quietly choose which promises to break.
