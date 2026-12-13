# Final review of the sworn Abominations build (`gods`)

An Astra reviewer (gpt-6.3-astra, xhigh) read `1796dff5..bc45c5c2` read-only against ADR 0016-0018, plan 05 and `docs/work/gods/feedback_beta.md`; Opus checked each finding in the code and fixed what held. The reviewer's own runs stopped at class resolution (its fresh worktree had no import cache), so every finding came from reading; the fixes below were run here.

## Findings and what became of them

| # | Finding | Held? | Change |
|---|---|---|---|
| 1 | A Trophy waiting on its oath or Temptation question was lost on Walk on: `requests` was not in the Run snapshot. | Yes | `round.gd` saves queued `Trophy:` requests as `trophies` and restores them. The old Area's landmark requests still stay behind. |
| 2 | A stun or a gnaw in a Pounce's wind-up let the move run on: the blow landed where the Lead Rat stood and the leap came after. | Yes | `glutton.gd` drops a move that has not struck when the Lead Rat is stunned or gnawing (not once it is in the air). `lead_rat.gd` cannot net a Lead Rat mid-leap, as it cannot hit one. `rites.gd` starts no gnaw mid-leap. |
| 3 | On a pad the Pale Rider rode the Colony's heading, not the stick: the circle glides out from the Lead Rat and is still home at the first step. | Yes, and wider | `lead_rat.gd surge_goal()` and `colony.gd surge_goal()/surge_goal_heading()`: where the stick sends the circle. Used by everything that reads the aim once as Surge begins: the Rider's ride, the Great Crow's Surge dive and the Titan's hour stroke. The swarm still follows the gliding circle. New check: the Rider on a pad. |
| 4 | Knotting the Rat King cleared the Giants, so their weight (10 each) left the Town's sums. | Yes | `giants.gd weight_count()`: the King keeps the knotted count and adds one at each hatching mass he feeds past. `breeds.gd` and `crowd.gd` read it. New check in the Town route. |
| 5 | With an oath renounced, a second outsider legendary could take the empty Patron's place. | Yes | `sources.gd can_manifest`: at most one form from a god not sworn now, whatever the number of oaths. New check in the Wrath route. |
| 6 | What the Maw King swallowed kept biting during his Wrath and after a renounce. | Yes | `colony.gd configure_bite` counts `swallowed` only while the Maw is with the Colony. |
| 7 | Boss defence sampled the first 24 Adults; below 48 rats that is always the same 24, and a knot behind them was never seen. | Yes | `defence.gd knot_on`: a coarse density count of every outdoor rat around the boss, then recentred twice on a finer count (the crowd query's hash is the last step's and missed in the check). The review route now stages the knot behind thirty out-of-reach rats. |
| 8 | Saint Anthony's Fire did not bring the Bone Wyrm (ADR 0016: its first Perk brings it), and with the Skull banished both blue Wyrm Perks closed. | Yes | `fire.tres` also gives `wyrm` 1 a level: it brings the skull and feeds its hellfire as a level of the Skull (reach and wait; up to 7 levels with both). `sources.gd stands_in`: a held Perk of the same god that gives all a prerequisite gives stands in for it, so a blue Wyrm Perk is open with the Skull burnt and brings no Skull. New checks in the Beasts route. |
| 9 | A Trophy that asked first dropped no Perk card. | Yes | `site_offers.gd commit` drops the card once a Trophy is taken. |
| 10 | The bellow and wake still damage the people they knock down. | No | Opus's call at the Colony merge: C6 took away the fling, not the blow. They bite only the ranks they knock down; Knights and above are untouched. The Colony handover now says so. |
| 11 | Harbour sailors read every Adult on each hook try, and a miss tried again the next step. | Yes | `harbour_folk.gd`: the Adults' places are read once a physics step for all sailors, at most four lures are tried, and a miss waits 0.35 s. |
| 12 | Rider and jaw, the Wyrm's Sacrifice runners and the Standard bearer scan have no fixed bound per frame. | Measured | See the late-street measure below. |

Test gaps the review named and what was done: the timeline route now fails when fewer than 8 arrivals come in fifteen minutes; the Rider has a pad check; the defence check stages more than the old sample; Walk on with a pending Trophy and the Maw's Bite in Wrath have no check yet.

## A regression found while re-running

The Wrath tour failed after the Bosses merge: "Bone Wyrm falls, returns and drops its Trophy". The arrival director (B1) rightly spaces Wrath 60 s from any other arrival, and the tour, which provokes ten Wraths back to back, jumped the clock to that later time. Each jump aged the Run, vigilance raised the blows, and the ninth killed the Lead Rat. The tour now clears the gap before each provocation (the 60 s rule is the timeline route's), and passes 73 of 73.

## Checks

Every route on the fixed build, headless, Godot 4.6.3, two at a time at most, seed 43:

| Route | Result |
|---|---|
| quick | 138 / 138 |
| `--endless-check` | 359 / 359 |
| `--rites-check --wrath-check` | 73 / 73 |
| `--rites-check --colony-check` | 13 / 13 |
| `--rites-check --beasts-check` | 6 / 6 |
| `--boss-review` | 26 / 26 |
| `--church-check` | 6 / 6 |
| `--town-check` | 16 / 16 |
| `--areas-check` | 54 / 54 |
| `--rites-check --trade-check` | 14 / 14 |
| `--rites-check --quest-tour` | 41 / 41 |
| `--surge-check` | 4 / 4 |
| `--harbour-folk-check --area=harbour` | 14 / 14 |
| `--harbour-hunt-check --area=harbour` | 35 / 35 |
| `--boss-timeline` | 14 / 14, 13 arrivals in fifteen minutes, none within 60 s of another or during a fight |

Rendered at 1920×1080: `--boss-review --film-check` films the daze and the bleed frame by frame (Opus looked at both).

Late street, alone on the machine (run `20261213-175739-38368-82f47984`), the Colony lane's probe: `--endless-probe --god --seed=43 --repeatable --perf-crowd=400 --perf-adults=220 --church-rats=220 --grant=milk,milk --full-crowd --crowd-gates --fixed-kit --street-only --start-at=600 --measure-from=608 --profile-from=608 --profile-1080 --limit=628`, hidden 1920×1080: **87.56 FPS**, frame p95 19.49 ms, render CPU p95 2.69 ms, GPU p95 3.43 ms, crowd work p95 6.5 ms. The Colony lane measured 87.08 FPS and p95 18.96 ms before the Bosses merge: no measurable cost from the merge or these fixes. The staged street holds no Rider or Wyrm, so finding 12's first two rows are still unmeasured.
