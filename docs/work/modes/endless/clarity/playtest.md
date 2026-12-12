---
type: handoff
title: Black Death playtest changes
description: December 12 Windows frame, Play sequence, Blight cadence and late-game combat captures.
---

# Black Death: Rise of the Rat King

12 December 2026 · [Woodcut and combat follow-up](woodcut-playtest.md) · [Windowed preview](playtest1/window.html) · [Perk art review](card-recut.md) · [Earlier list of 18 requests](README.md#the-18-interrupted-requests)

## What the first test missed

The old loading film called `Run.start_in("town")` directly. That skipped Play, the Telling and the Shire. It also checked a sample of a four-pose, rotating ring. It could not establish that the outlines stayed still. Title Play now goes through a loading screen in both cases. The engine submits the complete seal before requesting the next scene. The rats hold still. The stone pulses gently and the groove fills. Reduced motion holds the stone still as well.

- In `f172f429` a real Play press entered the loader after 229 ms. From entering the loader it took 548 ms to present the full drawing, 974 ms to finish reading and 1,559 ms to finish constructing the Shire. The longest gap during construction measured 317 ms under cover. Across 42 full-brightness frames of the 186-frame sequence, the greyscale pixels of the ring were identical. The checked annulus had radii 76–119 px at half resolution, excluding the moving stone and progress mark.
- A separate run after adding the input gate (`61824fe4`) sent Cancel under the cover of a fresh Telling. The first beat still appeared. A pending Harbour reveal waited until the Shire was visible and played to completion.
- `658319af` exercised native maximize, restore, minimize, fullscreen return and close through the Windows frame. The caption, left sizing edge and lower right corner returned the expected system hit tests. The preview places actual game views inside the separately captured border because the hidden desktop returns a blank GPU client surface through GDI. No decoration remains in fullscreen. The executable launch contract and save directory still use the internal Plaag name.

## Changes to play

| Area | Expected result |
|---|---|
| Blight | One pick per level. Grasp adds one or two distinct choices on Blight hands, up to seven with Wide Hand. The next banked level waits 36 seconds of play. A fast run can finish with unspent levels. Earlier build timing samples predate this change. |
| Cards | Eight recut illustrations across thirteen restaged cards. Sage green Common, ash grey Uncommon, violet Rare, gold Legendary. A Curse keeps a separate label. [Seven choices](playtest1/hand_corpse.jpg) |
| Input | Right-stick travel is 30% faster, including its fine travel and zoom scaling. Neutral recalls the target in one physics update. Followers run back normally. RT still sends the swarm, RB keeps Movement. A simulated pad in `0d6bc315` moved the target 2.9 m in a quarter second, reached 5.0 m and cleared the offset and Surge when released. |
| Clock | The upper-right clock counts total gameplay time and carries across Areas. Each minute burns one taper. No new limit or forced end to the Run. |
| Space | Ordinary capture radii and quest interaction circles start 22% larger and grow to 65% larger at 1,000 followers. Deaths cannot shrink an active ring. Overlapping doors and ropes only advance the nearest target. The Town detour with a Guardian and Granary passed in `1562f3ec`. |
| Streets | New streets progressively leave out secondary lots between 45 and 620 followers. At full strength the target is 56% fewer lots, retaining at least one building per occupied street. Reserved encounters are exempt. Existing streets keep their layout on revisits so houses never disappear in front of the player. |
| Threats | Living Exterminators, Journeymen and Elites print above the Colony. Enemy circles and lane warnings keep their strokes over tall bodies. An 869-follower Plague Doctor setup in `3b60360c` shows [the spin](playtest1/royal_018.jpg) and [the open interval](playtest1/royal_098.jpg). |
| Heavy attacks | Rat King spins for 0.72 s every 3.6 s. Surge runs the cycle 20% faster. Rat Wheel spins for 0.78 s every 2.8 s. The hits concentrate the former contact damage, with starting power bonuses of 12% and 10% respectively. Actual damage depends on positioning. |
| Crows | A bird banks from its orbit, folds, strikes and carries forward through a beating recovery. [Dive film](playtest1/crow_dive_sheet.jpg) from `2ea144fa`. The Great Crow's first corridor hit, carry and crack now begin on contact. |

## Verification and limits

The release pack `7ecf3c41` was built with both native artifacts rebuilt and the temporary capture code removed. The local Windows playtest uses the release template and the same pack and extension without the benchmark's main-scene override. Its title rendered at 1280 × 720 in `7b1c2497`. This is a local playtest. The previous Steam beta remains unchanged.

The 138 quick checks passed in `780a35a9`. All 295 full gameplay checks passed on seeds 38 (`c730aac7`) and 43 (`4829adfa`). The two obsolete multi-pick assertions were removed when rewriting the hand checks. Full gameplay checks cover a single pick, an intact bank, the next hand's delay and a seven-choice hand. During the seed checks the Inquisitor scenario needed enough slack before the sprint. Thirteen staged rats were also lost 0.13 seconds after capture in one Ward II attempt. The check can now restage a lost catch within the existing time limit and still requires two hooked chains and a live knot dragged over half a metre. The reduced-motion pile uses the Colony's current location after the preceding fight. These fixture changes do not affect enemy combat.

## Stress measurements

Same overloaded live-stream benchmark as [the earlier performance report](performance.md), 1920 × 1080 on an RTX 3070 with 999 or more followers, up to 384 people restocked every half second, 20 staged grants and repeated Surge. Each row lists two ten-second laps in order. Streaming, stocks, other machine activity and the route varied. The samples do not establish a fixed speedup.

| Pack and run | Average fps | p95 frame time | Travel |
|---|---|---|---|
| New · `698d5b38` | 55.77 / 52.02 | 27.04 / 30.09 ms | 55.3 / 45.7 m |
| Previous pack retested · `b2a7886b` | 78.99 / 49.49 | 19.92 / 31.73 ms | 46.3 / 36.1 m |
| New · `daa4103e` | 94.18 / 88.19 | 16.59 / 17.80 ms | 2.7 / 0.7 m |
| New · `0339b6bf` | 86.33 / 73.09 | 17.91 / 21.03 ms | 30.6 / 55.1 m |

**120 fps is still open.** The third run barely travelled and cannot establish moving performance. On the final pair, GPU time at p95 was 4.29 / 4.60 ms. Frames including physics took 18.53 / 21.67 ms at p95. The next performance investigation should separate follower simulation, simultaneous kills, navigation and crowd processing. No disappearance of friendly attack hits or hostile warnings was used as a performance shortcut.

The controller was simulated and the runner used dummy audio. A physical pad, the subjective feel of the timing, large-swarm navigation on longer routes and a campaign through all five Areas still need human play. Prior observations on the [review board](progress.md) remain historical evidence.
