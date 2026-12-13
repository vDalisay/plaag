# Bosses • Endless • 13 December 2026

Branch **gods-bosses**, uncommitted for Opus. Scope is B1–B5 and B7 in the Gods beta decisions. The builds and runner logs below live in this worktree only.

## Implementation and decisions

Paths below are relative to scripts/modes/endless unless shown otherwise.

- **Arrivals.** arrivals.gd owns the queue and the 60 Run seconds between successful arrivals. Equal deadlines follow registration order. scripts/game/spawner.gd keeps the periodic clock anchored to its old slots. church/schedule.gd holds the hours and reserves the final warning, church/hanged_tree.gd waits to spend the signet until the player is still under the tree and the street is free. Leaving cancels that request. vigilance_director.gd stops new income during combat, including the chest. Already lent Band credits are still returned. A paid rider keeps its place and uses a fresh Band when the delay ends. rites.gd also gates the old-clock promotions. An Anointed counts as an Elite.
- The fight predicate stays the Round's existing one. Living full hunters, Wrath, Church encounters and seals block arrivals. An Elite or Journeyman starts the minute but does not itself lock the street until death. Explicit developer spawns remain available for staging. Area-specific clocks start again on Walk on. The last arrival time follows the Run.
- An Elite waits if the street is full. If the street has room but no available Perk fits, the director returns the fare and releases that place in line. The old clock releases its request on failed promotion and uses its existing two-second retry.
- **Shared file.** In round.gd the original line numbers are 51 (director field beside escort_at), 900–905 (escort dispatch in _process), 1254 and 1268 (Wrath eligibility and arrival in _try_wrath), 1306 (cancel just the first queued Wrath on renunciation), 1412 and 1486 (snapshot and restore the arrival time, intro flags and wounds). The existing 12 s escort and 20 s Wrath deadlines are retained.
- **Introductions.** announce/announcer.gd remembers each print for the Run. Street and sealed Church versions share a print. The existing setting still suppresses full pages. Kinds without a cut page retain their card. plates.gd records the selected head even headlessly. church/schedule.gd uses the skull card for the Archangel fallback since its old fallback was another full page.
- **Defence.** defence.gd extracts the Net-Caster search. It counts neighbours within 2.6 m in a sample of 24 outdoor Adults. After four seconds away, at least two together within the lesser of attack reach and 6 m can draw the blow. It samples at most once per 0.15 s while out of reach. The next warning uses that aim. The Lead Rat returning resets the clock immediately. Existing tracking phases, fixed patterns, paths, summons, safety checks and damage recipients still belong to each attack.
- bosses/hunt.gd provides the clock, approach and shared aim including Wrath. bosses/barrage.gd uses it for the initial aim and new snapshots. bosses/{executioner,catcher,piper,net_caster,quarantine_master,gravedigger_captain,bone_burner,field_burner,fumigator,mother_of_cats,rat_knotter}.gd and doctor.gd use it at the relevant decisions. Reach uses the attack commitment range, with the actual arc reach for melee hunters. elites.gd uses each current attack's range, including the Anointed's alternating moves.
- church/encounter.gd owns the Church clock. church/{bell,reliquary,inquisitor}.gd use their existing street engagement distances. For arena attacks which can reach the whole seal, I chose the Inquisitor's 13.5 m engagement distance. church/{sealed_fight,archangel,reliquary_sealed,inquisitor_sealed,cherub_sealed,forsworn_sealed}.gd use this for aimed blows. Bell gap placement shares the angle in sealed_fight.gd. Safe gaps and arena-wide patterns remain.
- **Wounds.** lead_rat.gd handles effects after the existing hit checks, damage scaling and padding. Six half-second ticks pay 40% of the scaled wound for both Executioner and Butcher. A new qualifying hit replaces the remaining ticks and rate. They bypass and never grant hit protection. Burrow and Rooftop avoid ticks as well as hits. Revival clears the lethal bleed. Stuns do not extend one another. Control resumes after at most 0.8 s with three seconds of stun immunity. The Run snapshot retains both timers, tick count, interval remainder and damage. The game has no separate save of a live street to disk.
- scripts/game/impact.gd passes the attack cause from the Executioner and Rat-catcher. The Executioner's axe lane, cave-in and net already reported distinct causes. Knockback distances are 5 m for the dash, 3 m for rage and 2.5 m for a pounce before collision. bosses/feral_cat.gd keeps the cat's solo hit and knocks a Lead Rat at a follower landing aside too. The Quarantine Master stuns inside the warned rectangle plus the chain half-width on closure without new damage. He still moves unsafe walls away from the Lead Rat. The Knight's wall also respects untouchability.
- **Trophies.** rites.gd handles one dropped Trophy at a time. lead_rat.gd holds the existing feeding sequence, violent bite with GORGE stop and the gnawed bone effect. There is no corpse payment or free immunity. After 0.8 s of game time the existing grant resolves the Perk, choice or fallback. Church defeat grants remain immediate.
- **Marks.** church/printed_mark.gd implements the existing warning lifecycle using DangerZones, without opening a light or allocating Church artwork. scripts/components/danger_zone.gd and scripts/vfx/vfx_areas.gd keep this printed geometry separate from the Colony's small steering samples. Straight lanes use LANE and the pyre uses TELEGRAPH. The street chain print begins at 0.6 m with 0.85 m half-width, matching the unchanged hit test. Street and sealed Inquisitors use them for crosses, chains and pyres, including the great cross and lattice. Trenches, safe gaps, unrelated lights and all hit predicates remain. own_mark now tests the value. The former presence test would hide every plain Church zone even when false. I found no pre-change caller passing plain=true, so no additional live attack was silently missing on that account.
- **Checks and language.** check_flow.gd and tests/rites_flow.gd use the real Round and preserve the original grant and choice assertions. check_areas.gd checks the intro and arrival time across Walk on and advances Run time along with staged Church hours. GLOSSARY.md updates the Lead Rat, Wrath, Trophy and Church entries.

## Evidence

### Seed 43, Town through 900 s

Use the timeline run for spacing. The broad regression suite deliberately changes clocks, resets the admission state and loads other Rounds between checks. The comparison uses the real fixed-step Round with a stationary invulnerable Lead Rat, Maw manifested from the start for escorts, no level hands, Movement already offered and no new site reservations. Each still-live arrival was retired at 36 s to let the next clock run. Some died sooner. This isolates scheduling under a specific build and fight length. It is not a human-paced playthrough. The observer sampled the physics frame at the 900 s boundary, allowing the last fractional frame. The old run recorded 34 arrivals including five during a fight and two pairs only 0.600 s apart.

The new run recorded **14 arrivals, minimum gap 60.000 s, zero during a fight**. Each row is the next arrival in its own run. Times are Run seconds, rounded to milliseconds. The old column marks overlaps with an asterisk. The observer checked the unrounded intervals and whether a previous full boss was still alive.

| Old time | Old arrival | New time | New arrival | New gap (s) |
|---:|---|---:|---|---:|
| 82.825 | elite Sexton | 82.792 | elite Sexton |  |
| 131.092 | elite Midwife | 145.192 | elite Midwife | 62.400 |
| 171.658 | elite Torchbearer | 206.758 | elite Torchbearer | 61.567 |
| 215.492 | elite Houndmaster | 266.758 | Exterminator Executioner | 60.000 |
| 239.992 | Exterminator Executioner | 327.272 | elite Houndmaster | 60.513 |
| 252.058 | escort Doctor \* | 387.272 | escort Doctor | 60.000 |
| 289.952 | elite Miller | 447.318 | elite Miller | 60.047 |
| 327.152 | elite Leper | 507.318 | Reliquary | 60.000 |
| 363.185 | elite Knight | 567.352 | Exterminator Piper | 60.033 |
| 398.052 | elite Butcher | 627.398 | elite Leper | 60.047 |
| 432.452 | elite Midwife | 687.432 | Inquisitor | 60.033 |
| 450.018 | Reliquary | 747.465 | escort Rat-catcher | 60.033 |
| 480.018 | Exterminator Piper \* | 807.478 | journeyman Rat-catcher | 60.013 |
| 492.018 | escort Rat-catcher \* | 867.512 | Bell | 60.033 |
| 528.332 | elite Miller |  |  |  |
| 549.345 | journeyman Rat-catcher |  |  |  |
| 559.378 | elite Butcher |  |  |  |
| 570.012 | Inquisitor |  |  |  |
| 606.412 | elite Knight |  |  |  |
| 635.912 | elite Sexton |  |  |  |
| 636.512 | journeyman Doctor |  |  |  |
| 664.145 | elite Houndmaster |  |  |  |
| 690.012 | Bell |  |  |  |
| 720.012 | Exterminator Executioner \* |  |  |  |
| 732.045 | escort Piper \* |  |  |  |
| 768.658 | anointed Leper |  |  |  |
| 769.258 | journeyman Piper |  |  |  |
| 795.372 | anointed Butcher |  |  |  |
| 820.505 | elite Midwife |  |  |  |
| 836.038 | journeyman Rat-catcher |  |  |  |
| 845.738 | elite Torchbearer |  |  |  |
| 871.072 | anointed Leper |  |  |  |
| 896.272 | elite Houndmaster |  |  |  |
| 900.005 | Sealed Reliquary |  |  |  |

At the cutoff, the next Exterminator (720.0), an Anointed (809.845) and the Church warning (894.012) were still queued, in that order. The sealed Reliquary can therefore land after the nominal 15-minute hour in a busy Town. The old times are first observation on a physics frame. The new times use admission stamps, which can differ from observation by a frame.

### Combat and presentation

I staged live actors on a Town Square at (42, 0, 14) on seed 43. The driver controlled the spacing, suppressed new offers and restored health and immunity between blows. For individual hit tests it advanced the actual attacks to resolution, including the barrage dash, trench, closing pen, net landing, cat landing and Elite strikes. The approach and warning timing of all nine attacks has not been playtested by hand.

| Action | Observed on the Lead Rat |
|---|---|
| Executioner arc at 3 m | 4 to 3 health, six ticks, 0.4 more lost by 3 s. A net during protection applied neither damage nor stun. |
| Executioner axe dash across the Lead Rat | 1.35 damage and 5 m knockback |
| Captain collapses an open trench | 1.5 damage and 0.6 s stun |
| Master closes the marked pen over the Lead Rat | 0.6 s stun, no damage |
| Net lands directly | 1 damage and 0.8 s stun. Held move, Surge and Burrow for 25 ticks. No movement or activation. A second stun at tick 55 was rejected. |
| Rat-catcher, taunt into rage sweep | 1 damage and 3 m knockback |
| Mother's cat, pounce on solo Lead Rat | 1 damage and 2.5 m knockback |
| Knight arc | 1 damage and 0.5 s stun |
| Butcher charge | 1 damage and six bleed ticks |

The headless pass also refreshed a half-spent Butcher bleed with a 0.5 arc and recovered six ticks totalling 0.2 plus a 0.6 s stun from the Run snapshot. I set the real Movement state to Burrow and Rooftop in turn. Neither allowed an axe hit, net, knockback or pending bleed tick. Knockback figures are the distance implied by the measured initial velocity and existing quarter-second deceleration. Walls can shorten the travel.

I presented two Pipers with announcements enabled in the rendered Round. The first opened the full page. After I dismissed it the second showed the Piper head and title on the right, with no full page. In the headless Round the normal suppression showed a card both times.

I filled the Knight's Infection and killed a Piper, then moved the Lead Rat to 0.6 m from each fallen Trophy. The Knight wore Reach. I set the Piper's Perk to Gnaw to exercise a direct grant. At 24 physics ticks each was in the gnaw state with feeding active, unchanged stacks and no card. By tick 70 each had given one stack and shown a Perk card. The ordinary flow also exercises the existing oath or direct-grant path for its rolled Trophy. The Wrath check collected the live drops.

The Executioner stood still with the Lead Rat 9 m east. I placed 15 Adults together about 3 m from him and three opposite them, then held the followers in place. His normal walk decision was due after 4.12 s. At tick 235 there was no defence target. At 4.217 s the arc covered the large knot. After impact only three remained. Moving the Lead Rat back to 3 m reset the clock. The camera test also exercised the street Inquisitor's cross, aimed chain and attached pyre at the exact orthographic sizes below.

### Commands and results

I ran `./tests/run_tests.ps1 -LockWaitSeconds 600` from this worktree only. For the game routes I added `-Check endless -Arguments @('--endless-check','--seed=43', ...)` with the extra arguments in the table as separate strings. All the captures added `-Rendered -FixedFps` on the runner's private desktop. No visible launch, shared save, live player settings or other checkout. Elapsed times in the runner summaries include waits for both exclusive slots.

The local wrapper `./builds/gods-bosses/run.ps1` writes the permitted temporary certificate override using pip's installed certifi bundle, invokes that same runner, then removes the override in a finally block. Use `-route quick` for the default suite, or `-flags '--rites-check --wrath-check'` for example. It supplies the common Endless arguments and accepts `-draw` for the rendered options. The two temporary capture routes are preserved in this worktree's `builds/gods-bosses/probes.patch`. They add only two check_flow dispatches and two drivers in tests. I removed them from the review diff and verified the patch with `git apply --check builds/gods-bosses/probes.patch`. The last column identifies the suffix of the matching local folder in `builds/test-runs`.

| Route or extra arguments | Result | Log suffix |
|---|---|---|
| Before gameplay changes, --boss-timeline | 900 s recorded | 8552c154 |
| Default quick suite | 138 passed | 15a2e620 |
| --rites-check --wrath-check | 58 passed | 8403c638 |
| --rites-check --trade-check | 14 passed | 3aef5057 |
| --rites-check --quest-tour | 41 passed | 7b63d52c |
| --town-check | 14 passed | 890d0658 |
| --church-check | 6 passed | b8873a1e |
| --boss-review --film-check, rendered | 23 passed, 15 frames | 0424875d |
| --boss-timeline | 14 checked arrivals, 0 failures | b681db06 |
| --boss-review, headless | 26 passed | 2be5334b |
| --areas-check, Town through Walk on into Harbour | 53 passed | 415ef713 |
| --areas-check --area=abbey | 13 passed | f92f9d81 |
| --areas-check --area=countryside, including the Forsworn | 53 passed | 33cf76f8 |
| --boss-review --boss-close --film-check, rendered | 4 checks passed, two frames saved, runner exit -1 on shutdown | c31a0c2c |
| --endless-check --seed=43, no additional flags | 348 passed | 24205104 |
| --areas-check --area=pits | 21 passed | 9b3d4bda |
| Default quick suite after removing recording hooks | 138 passed | e3b6e5e6 |
| Default quick suite after the final import | 138 passed | 2d199ce8 |

All three `-Check import` invocations populated the cache but reported a Windows root certificate store error. The last pass (79a868a9) generated the .gd.uid companions for arrivals, defence and church/printed_mark. It also regenerated a missing rider_meshes.gd.uid from cache, which I removed from this lane. The editor ignored the project certificate override. The game routes accepted the override. I corrected a typed array and a type inference error in the disposable baseline observer before taking the old timings. The first main Endless attempt timed out waiting for both slots before launch. The first rendered pass exited cleanly. The close-up retake, staged before the feeding vignette, printed all four results and saved both frames but stopped making progress after quit. I stopped only that isolated engine after more than two minutes of stalled shutdown. I did not establish the cause. The override is gone, all 16 JPEGs decoded at 1920 x 1080 and `git diff --check` passed.

### Rendered stills for Opus

These are 1920 × 1080 frames from Endless. The close 13 m shots show the print at playing size. The wider 34 m shots show how much street it covers.

| Subject | Paths |
|---|---|
| Cross | `builds/gods-bosses/cross_13.jpg`, `builds/gods-bosses/cross_34.jpg` |
| Chain | `builds/gods-bosses/chain_13.jpg`, `builds/gods-bosses/chain_34.jpg` |
| Pyre | `builds/gods-bosses/pyre_13.jpg`, `builds/gods-bosses/pyre_34.jpg` |
| Stun and bleed in progress | `builds/gods-bosses/stunned.jpg`, `builds/gods-bosses/bleeding.jpg` |
| Knight | `builds/gods-bosses/gnaw_Knight.jpg`, `builds/gods-bosses/perk_Knight.jpg` |
| Piper | `builds/gods-bosses/gnaw_Piper.jpg`, `builds/gods-bosses/perk_Piper.jpg` |
| First and second Piper | `builds/gods-bosses/intro_page.jpg`, `builds/gods-bosses/intro_card.jpg` |
| Executioner | `builds/gods-bosses/defence.jpg`, `builds/gods-bosses/strike.jpg` |

### Remaining review

Opus still owns the visual review, physical control feel, audio, commit and merge. I made no art, did not change the Inquisitor's figure or BIG, and left the barrage pose selection and the Beasts files alone.

## Art needed

- **Dazed Lead Rat.** Today the existing hit reaction settles to idle. For a 0.5–0.8 s stun, cut a buckling pose, two alternating dazed holds and a recovery at the Lead Rat's current adult size (1.26 figure scale before growth). Keep the crown readable at 13 m and 34 m.
- **Bleeding.** Today the first wound has its normal feedback and later ticks update health. A short set of falling drops, about 0.15–0.25 m each at starting size, could follow the flank at each of the six half-second ticks. The stills show the live states without dedicated status drawings.
- **Gnaw, if needed.** Check the existing SNAP, CROUCH and GAPE cycle and the bone flecks from the violent bite and gnawed effects against both corpses. If the bite is hard to read, use low brace, teeth on prize and pull-back drawings on the same adult board and scale. The feeding vignette is visible in the Trophy frames.
- **Fallback heads.** The Archangel uses the existing skull on its right-hand card, as Wrath already does. If individual replacements are wanted, cut to the existing announcement head slot (226 px at 720p).

