# Art 15 handover: the Watch's iron plates (Opus, 18 December)

Worktree `gods-art-plate` (branch `gods-art-plate`, from gods at `da26f900`). Nothing is committed.

The only changed file is `scripts/modes/endless/elites/street_meshes.gd`. `native/` is untouched.

## The note

The owner saw `builds/looks/1_gatewarden_guard_plates.jpg`. From the camera over the roofs, the Watch's iron read as a heavy black blob with a rim. The ask: keep iron plates, but rework the whole look for this point of view so it reads drastically more clearly as armour.

## What stays exactly as it was

- **Keys and pools:** `plate0` (whole), `plate1` (cracked at 25 Infection) and `shard0`–`shard4` (shed at 50). Pool sizes are 48 per plate state and 24 per shard.
- **Placement:** the transform is the figure's own, so `street_walk.cpp` `plates[sick >= 25.0].place(xf)` is unchanged.
- **Materials:** the same `mats` (rim 0.085).
- **Behaviour:** who wears the plates, when each state shows and every rule.
- **The Abbey:** `_abbey_shield`, blaze and breath are untouched. The shard keys are shared, so the Abbey sheds the new pieces too, as it shed the old ones.

## What I drew

**`plate(0)`, whole:**

- **Kettle hat:**
  - a dome stands on a brim that slopes down and out, with a dented edge (16 radii, 0.50–0.54);
  - a comb fin runs from brow to nape;
  - 7 of 8 rivets round the dome's foot;
  - the brim's near lip is painted in light.
- **Two pauldrons:** each is a cap over lames: 3 lames on the shield side, 2 on the pike side.
- **Breastplate:** a breastplate with a keel, over three hoops of fauld.
- **Shield:**
  - a little smaller than before (scale 1.06, was 1.22) and tipped towards the camera;
  - a boss stands off its face;
  - a lit edge in pieces, rivets, and a larger chevron.

**`plate(1)`, cracked:**

- The hat is knocked askew (rolled 0.24, pitched 0.10). Its brim is bitten and its dome split down to the bite.
- The shield-side pauldron is gone. The other pauldron's cap is split and it is one lame short.
- The breastplate is split front and back, with one half standing proud. The last hoop is sprung.
- The shield is bitten and split.

**`shard(n)`:**

| n | Piece |
|---|---|
| 0 | Shield half, with chevron and split |
| 1 | Shield half |
| 2 | The torn hat |
| 3 | A cap with two lames |
| 4 | A breast piece |

**New helpers:** `_kettle`, `_pauldron`, `_lames`, `_breast`, `_gleam`, `_shine` and `_split`. The old `_hat` and `_pot` are gone. `plate`, `_shield`, `_shield_at`, `shard` and `_half` are redrawn.

## Why it reads from above

1. **Plates stacked, not one black.**
   - Every plate is black and stands proud of the plate under it, so the rim pass rings it in bone only where it overlaps: the dome on its brim, lame over lame, hoop over hoop.
   - Close up, the man reads as a stack of iron plates rather than one silhouette with a sticker outline.
2. **Lights painted into the iron, away from the edges.**
   - Cut marks standing off a surface die at 34 m. The page pools grey into anything within about 2.5 px of a depth drop, and inks the edges of anything standing off it.
   - So each round plate's one broad light is painted into its own faces, through the skin's tone callable, under a flat cut 0.012 m over it. These plates are the dome, the two caps and the breast keel.
   - The light is kept off the plates' side and back edges. At 34 m it survives as:
     - a light wedge on the hat;
     - a light disc on the near shoulder;
     - a pale keel down the chest.
   - The old plate shows none of these.
3. **A knight's silhouette.**
   - Broad lobed shoulders and a round brimmed hat are wider than the man under them.
   - At 55 m the armoured guard covers about twice the bare guard's pixels and prints darker.
4. **Cracked reads as split iron.**
   - Light lips with a black seam down each split.
   - The askew hat, the missing shoulder lobe and the bitten shield.

## Measured shares

These are from the gallery (`--elite-gallery=armour`). Each value is the mean over five poses and yaws, on the figure's closed ink mask:

- black is L < 62;
- bone is L > 175;
- teal is measured by chroma;
- "largest" is the largest unbroken black shape.

| Column | 13 m black / bone / grey / teal, largest | 34 m black / bone / grey / teal, largest | 55 m black / bone / grey / teal, figure px |
|---|---|---|---|
| Bare guard | 39 / 4 / 57 / 0, 22 % | 62 / 4 / 34 / 0, 50 % | 74 / 4 / 23 / 0, 743 px |
| Now, whole | 68 / 12 / 16 / 3.7, 55 % | 82 / 3 / 11 / 3.4, 79 % | 81 / 5 / 11 / 2.8, 1329 px |
| **New, whole** | **61 / 20 / 16 / 1.8, 53 %** | **77 / 9 / 13 / 1.7, 71 %** | **76 / 9 / 13 / 1.2, 1536 px** |
| Now, cracked | 63 / 14 / 20 / 2.4, 48 % | 79 / 5 / 14 / 2.1, 72 % | 76 / 7 / 15 / 1.9, 1342 px |
| **New, cracked** | **59 / 22 / 19 / 0.9, 52 %** | **75 / 11 / 13 / 1.1, 70 %** | **77 / 7 / 15 / 0.7, 1375 px** |

How this compares with the woodcut targets:

- **Black, grey and largest shape:** inside the targets everywhere.
- **Bone:** inside the targets everywhere except New cracked at 13 m, which is 22 %, two points over. The split lips account for it.
- **Bone at 34 m:** three times Now's.
- **Teal:**
  - whole: 1.7–1.8 % at 13 and 34 m, against the target of about 2 %;
  - cracked: 0.9–1.1 %, because the bitten shield keeps only half its chevron.
- **No white, no gradients:** inks only.

## Draw surfaces and triangles

| Mesh | Surfaces before → after | Triangles before → after |
|---|---|---|
| `plate0` | 2 → 2 (dark + marks) | 486 → 2767 |
| `plate1` | 2 → 2 | 488 → 2569 |
| `shard0`–`shard4` | 2 each → 2 each | not counted before → 102, 40, 898, 516, 50 |

- No surface is added.
- One plated guard now costs about what an elite figure does (gallery elites average about 2536 triangles).
- The pool still holds at most 48 per state. The worst case for `plate0` is about 133k triangles, against about 23k before.
- **For the performance lane:** the triangle count went up roughly fivefold per guard, even though draws did not.

## Sheets

**Owner sheet:** `gods/builds/looks/plates_rework.jpg` (0.6 MB). It shows Now and New, whole and cracked, at 13 m and at 34 m enlarged with nearest-neighbour pixels.

The takes are from a real First Night with the Gatewarden, rendered at 1920×1080 on the hidden desktop:

- the Gatewarden's own guard (`_call_guard`) is held still 6 m out of the gate at yaw 0.46;
- the town is held with the Hourglass and the HUD is off;
- the Lead Rat is 3.2 m in front, so the guard stands in its light.

**Evidence in `gods/builds/art15/`:**

- `plates_gallery_13m.jpg`, `plates_gallery_34m.jpg` (2.5×) and `plates_gallery_55m.jpg` (3.5×):
  - columns: bare guard, Now and New whole, Now and New cracked, shed guard with the five shards;
  - rows: five poses and yaws, including from behind.
- `plates_first_night.jpg`: every First Night take, Now and New, whole and cracked, at 13, 34 and 55 m.
- `plates_first_night_frame_new_34m.jpg`: one whole 34 m frame.
- `plates_probes.diff`: the two probes used (the gallery's armour page, and `--look-guard` in `check_night.gd`). Both are removed from the tree. The Now meshes came from a temporary copy of the old `street_meshes.gd`, which is deleted.

## Judgement

- **13 m: drastically clearer.**
  - Now is a black disc in a bone ring over a black shield.
  - New is plainly a man in plate: a kettle hat with its comb and its light, ringed shoulder plates, a keel over banded hoops, and a bossed shield.
  - Cracked is unmistakable: the hat askew and split, one shoulder bare, the shield bitten.
- **34 m: clearer, not transformed.**
  - Facing or three-quarter, the hat wedge, the near shoulder disc and the keel print in bone, and the lobed shoulders and brim give a knight's outline where Now is a blob.
  - Seen from behind, it is still mostly black, read by its silhouette and the ring lines. All the lights are on the near and front sides.
- **55 m: heavier than unarmoured.** About twice the bare guard's area, darker, with a few light flecks.

## Checks

Run headless on this tree after the probes were removed, each through `tests/run_tests.ps1` with `-LockWaitSeconds 600`:

| Check | Arguments | Result line | Time | SCRIPT ERROR |
|---|---|---|---|---|
| `import` | | PASS import | 10.1 s | 0 |
| `run_checks` | | `CHECKS_QUICK checks=138 failures=0` | 1.4 s | 0 |
| `endless` | `--endless-check --seed=43` | `ENDLESS_FLOW checks=359 failed=0` | 35.8 s | 0 |
| `endless` | `--endless-check --first-night=0 --first-night-check --seed=43` | `FIRST_NIGHT_CHECK checks=61 failed=0` | 18.8 s | 0 |
| `endless` | `--endless-check --town-check` | `TOWN_FLOW checks=29 failed=0` | 13.8 s | 0 |
| `endless` | `--endless-check --boss-review` | `BOSS_REVIEW checks=623 failed=0` | 20.6 s | 0 |

The First Night check needs `--first-night=N`. Run with only `--endless-check --first-night-check`, it stops at its first check ("the Round is the First Night", 1 of 1 failed, 0 SCRIPT ERROR). With `--first-night=0` it passes as above.

The rendered takes all passed too: the gallery and the First Night probe, 0 SCRIPT ERROR.

## Art needed

None for this pass.

If the owner wants the 34 m read stronger still, the next step would be a light on the back of the hat and the caps, for guards walking away. It was left out to keep bone under 20 %.

## Opus review (18 December 2026)

`looks/plates_rework.jpg` and the gallery sheets were checked at full size. The redraw is kept.

- **At 13 m the armour plainly reads:** a kettle hat with a comb, hooped pauldrons, and a breastplate with a ridge. In the cracked state the hat is knocked askew and a shoulder is gone. This is the drastic change the owner asked for.
- **At 34 m it is better but still mostly black,** read by the shine on the hat and the near shoulder. More bone would break the woodcut limit (20 %); that is the owner's call.
- **Triangles go up fivefold per plate, but the draw surfaces are unchanged.** The worst case is about 133k with all 48 slots full, against the 2.5 million primitives in the late lap.
