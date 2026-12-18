# Art 15 handover: the Bell team's hood points (Opus, 18 December)

Worktree gods-art-bell, made from gods at da26f900. Nothing is committed.

## The note

The owner wrote: "keep bell tea, white add some green elements to that thing pointing out".

I read it against the owner's picture, `builds/looks/bell_team_look.jpg`:

- The four men who haul the cart stay as they are: black, with bone cone hoods and bone straps.
- The "thing pointing out" is each man's pointed bone hood. Nothing else white points out of them at full size.
- The green is the enemy's teal, `FOE` (`Cast.K_FOE` = `Pigment.KEY`), the church's name for `EnemyInk.KEY`.

## What I drew

- **Files:** `church/people.gd` and `church/bell_meshes.gd`.
- **`people.gd`:**
  - `_penitent` keeps its hood rings and, when the pose says `dipped`, calls the new `_dipped`.
  - `_dipped` lays a skin of `FOE` 0.016 m over the last of the cone, cut as trim: flat, with no rim of its own.
  - The skin's edge is torn (`DIP_TORN`) and runs three tongues back down the hood (`DIP`), one each toward his left, his back and his right. Whichever way the cart runs, one tongue faces the camera.
  - The skin closes 0.04 m past the cloth's own point, so no bone shows at the very tip.
  - The page's contour still rims the point.
  - `DIP_FROM` is 3.88, so the dip comes down just below the kink (ring 4). At 55 m the page contour eats the narrow tip, and lower down the hood is broad enough to keep its colour.
  - The `pull0`–`pull3` poses carry `dipped: true`.
- **`bell_meshes.gd`:** `TEAM_BASE` carries `dipped: true`, so every team pose has it: pull_brace, pull_heave0–1, pull_run0–1 and pull_spent. The comment above it now says so.
- **Unchanged:**
  - The black share, the bone rim, the strap, the cuts, the eyes and the five teal points round the foot of each hood.
  - The ringer, the one lit figure, is not dipped.
  - No rule, timing or hit area changed.
- **Cost:** the dip adds about 220 triangles to each team mesh. The boss review logs each team pose at about 2,100 triangles, cut once in about 7.5 ms.
- **Tried and dropped:**
  - v1 stopped above the kink (`DIP_FROM` 4.18). It was fine close up and at 34 m, but at 55 m it was 2–3 px specks that the contour ate.
  - v2 used `DIP_FROM` 4.0 with shorter tongues. v3 replaced it: it gives 1.5 times the teal at 55 m and still reads as a dipped point close up (3.7 % of a man, against v2's 2.9 %).

## Not dipped, on purpose or left for a decision

- **`tired_cone`:** the pikemen share it. In the "exhausted" bearing, `bell.gd:834` and `bell_sealed.gd:1125` put the team in `tired_cone`, so while they kneel their points show bone.
  - This was already a mismatch before this pass: `tired_cone` has no `cape_ink`, so the exhausted team wears the Church's teal cape and loses its black cape and strap.
  - If the team should keep its look while exhausted, show them `pull_spent` there. `pull_spent` is the team's own kneeling pose: black cape, slack strap, dipped point. That is a one-word pose change in each of the two `put` calls. I did not make it, because it changes the team's exhausted look, which the brief did not ask for.
- **Ringer while climbing:** for the first third of his climb, the ringer takes a `pull%d` pose (`bell.gd:865`, `bell_sealed.gd:1148`), so for that moment his point is dipped too. Those poses already gave him the team's black cape there.
- **Untouched:** `fall_cone`, the pikemen and `ring0`–`ring3`.

## Measured (f1 of the rendered takes, inside hand-drawn outlines)

Counted as: black L<62, bone >175, teal g−r>25 and b−r>15. The outlines include street paper, so the black shares are lower than a figure alone.

| | Black | Bone | Grey | Teal |
|---|---|---|---|---|
| One team man, close (21 m) | 51.6 → 51.5 % | 30.3 → 28.2 % | 17.8 → 16.6 % | 0.4 → **3.7 %** |
| One hood seen, close | 24.7 → 24.1 % | 61.2 → 48.0 % | 14.2 → 6.3 % | 0 → 21.6 % |
| Team block, close | 51.9 → 51.7 % | 33.3 → 31.3 % | 14.5 → 13.6 % | 0.3 → 3.4 % |
| Team block, 34 m | 55.2 → 55.2 % | 25.6 → 24.8 % | 19.1 → 17.6 % | 0.1 → 2.5 % |
| Team block, 55 m | 57.7 → 57.9 % | 20.0 → 20.2 % | 22.0 → 20.6 % | 0.2 → 1.3 % |

- **Teal pixels added per man, at 1080p, across f1–f260:**
  - 21 m: about 450–650 px.
  - 34 m: about 130–230 px.
  - 55 m: about 30–50 px, a spark of 5–7 px on each point.
- **Whole frame, f1:** teal rises by 0.02–0.1 points.

## Judgement

- **Close and at 34 m:** each man's point reads as dipped in the enemy's ink, with a torn edge and a tongue down the near side. The rest of the hood stays bone, and the black is unchanged.
- **Over the Bell's own teal lane warning (f75):** the points stay distinct from it.
- **In the frame-edge vignette:** the bone prints grey there, so the teal points are the loudest part of each man. This is the strongest read. It is still trim: the black bodies carry the mass.
- **At 55 m:** the green is a small spark on each point. Enlarged it can be seen; at the frame's own size it barely registers. The hood's bone itself prints grey at that view, before and after. Going further would mean making most of the hood teal, which would turn it into a teal hood.
- **Other headings:** filmed at 34 m with `--playground-from=180/90/-90`.
  - Running right shows the tongue down his right flank.
  - Running up the page shows the points from behind, with green tips and the tongue down the back. This is the clearest read of all.
  - Running down the page, the points are seen end on, as a teal spot on the crown of each hood.
- **Among 100 rats:** the points stay distinct against the black swarm.

## Sheets

- **Owner sheet:** `gods/builds/looks/bell_hood_teal.jpg`, at 0.96 MB, 1400 px wide, with big labels. It shows close, 34 m and 55 m, now against green.
- **Evidence sheets,** in `gods/builds/art15/`:
  - `bell_hood_teal_close.jpg`: before / v2 / v3 at f1, the vignette frames, and one hood at ×6.6.
  - `bell_hood_teal_34m.jpg`: before / v3 at f1, f75, f150 and f260, and both at 1:1.
  - `bell_hood_teal_55m.jpg`: before / v2 / v3 at the same frames, and both as played.
  - `bell_hood_teal_headings.jpg`: running right, down and up, and among 100 rats.
- **How they were filmed:**
  - Every take was rendered through `tests/run_tests.ps1 -Check endless -Rendered` on the hidden desktop at 1920×1080.
  - Arguments: `--endless-probe --god --rats=0 --playground-no-intro --seed=43 --playground=bell --playground-moves=run,toll --playground-frame=16|34|55`.
  - `--playground-frame=16` is clamped to the Bell street's least view, which is 21 m.
  - The heading takes add `--playground-from=180|90|-90` at `--playground-frame=34`, for 240 frames.
  - The swarm take uses `--rats=100` with no frame override.
  - All run folders are deleted.

## Checks (headless, gods-art-bell, after the last drawing change)

All five passed, each with 0 SCRIPT ERROR lines in its logs. The runner times include waiting for a Godot slot.

| Check | Runner result | Check log |
|---|---|---|
| `-Check import` | `PASS import 50,26s` | none |
| `-Check run_checks` | `PASS run_checks 86,04s` | `CHECKS_QUICK checks=138 failures=0` |
| `-Check endless --endless-check --seed=43` | `PASS endless 43,06s` | `ENDLESS_FLOW checks=359 failed=0` |
| `-Check endless --endless-check --boss-review` | `PASS endless 72,72s` | `BOSS_REVIEW checks=623 failed=0` |
| `-Check endless --endless-check --church-check` | `PASS endless 64,32s` | `ENDLESS_CHURCH checks=6 failed=0` |

After the checks, only a comment in `people.gd` changed: the wording above `DIP`.

## Opus review (18 December 2026)

- **Sheets:** `looks/bell_hood_teal.jpg` was checked at full size and kept.
  - Close and at 34 m, each point reads as dipped in teal, and the hood stays mostly bone.
  - At 55 m it is a small spark.
- **The exhausted bearing.** Both bells now show the team's own `pull_spent` in place of the shared `tired_cone`:
  - in `bell.gd`, the street Bell's "pull" when a bearing is up and it isn't the ward;
  - in `bell_sealed.gd`, `WARD1_EXHAUSTED`.

  So the kneeling team keeps its black cape, strap and dipped point, and no longer takes the Church's teal cape. Only the pose changes.
- **Rechecks, headless:**
  - `--endless-check --boss-review`: PASS.
  - `--endless-check --church-check`: PASS.
  - Neither run logged a SCRIPT ERROR or an engine ERROR.
