# Town boss behaviour handover

15 December 2026 · `gods-town` · uncommitted for Opus. The incoming `docs/work/gods/town_brief.md` is untouched. All paths beginning `bosses/` below are relative to `scripts/modes/endless/`, as are the other bare script names.

## 1. Playground changes to stage separately

- `playground.gd` validates the first hunter's moves, rejects the six master-only moves for Journeymen and refuses a Fumigator barrage. An explicit `ward,exhausted` breaks the Ward on the next tick, including one that would otherwise wait for player input.
- `bosses/hunt.gd` adds the common actions in `playground_move`, the timed stand and the walk into range on retries. `bite` opens him and sets the flinch clock if there is a figure. `death` sets the Infection meter to 100 through the component and uses its normal death signal.
- `bosses/ward.gd` closes a pending cast and clears its wait flag when a forced break interrupts it. `exhausted` alone starts and immediately finishes a playground Ward.
- `bosses/catcher.gd`, `doctor.gd` and `bosses/piper.gd` each add a `playground_move` override. Stage those overrides and the Doctor's optional forced drain with the playground. They call the same move starts as item 7, so stage the shared starts with them if this commit must run on its own. No street residents are spawned. With no patient a forced bleed plays the 2.55 s drain, then takes the interrupted path and heals nothing.
- `docs/testing.md` lists the moves, range retries, Ward sequencing and filming limits.

## 2–8. Behaviour and checks

| Item | Files and changes |
|---|---|
| 2 | `bosses/figure.gd` reads the drawn kind's blow and brace lists once, defaults to empty, and handles a glint clock that restarts on a fresh exposure. `bosses/executioner_meshes.gd` receives the original two lists verbatim. No other mesh script changed. |
| 3 | `bosses/catcher.gd` splits the 2.3 s after rage into 0.9 s exposed and 1.4 s walking. `doctor.gd` remembers the preceding move on entry to a bow. `bosses/barrage.gd` selects fling, dose, chord and their rests. `bosses/figure.gd` allows flinches during the five bow and curtsy rests. |
| 4 | `bosses/hunt.gd` supplies the Ward phase and Town Shrug action and phase. `bosses/piper.gd` follows his own cast through the 2.5 s tell and 0.8 s strike. |
| 5 | `bosses/marks.gd` supplies a throw with a fixed apex and the flask flight shared by `doctor.gd` and `bosses/barrage.gd`. `bosses/catcher.gd` locks bait at 0.70 s, flies it at 1.5× and starts its five seconds on landing. Barrage traps leave the cage and bottles leave the hand at each mark, at 1.6× like the single flask. `scripts/vfx/vfx_recipes.gd` reuses the bite with enemy ink and the Ward swing's grit separately from its axe print. The catcher uses both, the Doctor and Piper use grit. |
| 6 | `scripts/game/impact.gd` measures health loss in the call and adds a distance-scaled camera lunge alongside shake. `bosses/barrage.gd` and `bosses/ward_cast.gd` call the lunge for Town barrages and Silent lanes. The chord faces the first arc and turns on each strike. |
| 7 | `bosses/hunt.gd` reuses the barbed charge lane for both thrusts and lets a hunter offset its figure in flight. `bosses/catcher.gd` adds drop and snare, `doctor.gd` adds gape and lance, `bosses/piper.gd` adds reel and leap. Each uses its master's rotation, a 1.0 hit, an exposed rest and enough walk to make 2.3 s before the next free turn. Journeymen keep the old rotations. |
| 8 | `tests/boss_review.gd` reads live warning times, steps the six new contacts and checks the recovery window. `journeymen_film.gd` samples the new rests and handles missing area entries in the drawing list, gallery pair and street sequence. This film is shared with every area's lane. `docs/work/gods/town_handover.md` records this handoff. |

### Item 6 across areas

The shared `Impact.boom` and `Impact.sweep` paths cover the Rat-catcher's rage and drop, the Doctor's flask, vapour and gape, the Piper's reel and leap, the Executioner's arc and block, the Rat-Knotter's swing, the Inquisitor's pyre, the Gatewarden's strikes and the Great Bubo's burst and Maw King's pounce in Wrath. This includes Journeymen wherever they use those moves. The Executioner already calls his own jolt, so he keeps it without a second lunge. The weight threshold for the extra freeze is still 0.3. The Maw King's 2.65 m ring falls below it. The shared path also reaches non-boss blows such as guardians, crowd strikes, siege engines and volleys.

A miss or absorbed hit can shake and jolt. Only a drop in health can request the extra wound freeze. Previously the proximity request used the ordinary reason, which `GameFeel` already filters out. The Lead Rat's own wound freeze still takes priority. Direct lane hits, barrages and Silent lanes use the Lead Rat's normal wound handling. The note remains a lure with its original distance-scaled landing shake.

### Warning times in seconds

| Existing move | Before | After |
|---|---:|---:|
| Sweep after taunt / lost dog | 1.05 / 1.30 | 1.05 / 1.30 |
| Trap row | 1.48 | 1.48 |
| Bait | No Lead Rat damage | Same |
| Flask / vapour | 1.35 / 2.00 | 1.35 / 2.00 |
| Four bottles, each | 1.18 | 1.18 |
| Note to first capture | 0.99 | 0.99 |
| Chord, each arc | 1.35 | 1.35 |
| Silent lanes, each cast | 2.50 | 2.50 |

| Master and floor | New warnings | Exposed rests |
|---|---|---|
| Rat-catcher 1.05 | drop 1.30, snare 1.20 | 1.6, 1.4 |
| Doctor 1.18 | gape 1.40, lance 1.25 | 1.5, 1.3 |
| Piper 1.35 | reel 1.40, leap 1.50 | 1.3, 1.2 |

## Checks run

Godot 4.6.3 headless, one runner invocation at a time with `-LockWaitSeconds 600`. Times include slot waits. Logs are `builds/test-runs/<run>/<check>/godot.log`. Each passing job exited 0 with no runner errors. The drive had about 27 GB free. No imports, rendered jobs or direct engine launches.

The first quick run (`20261215-063910-2676-4294f02a`, 23.17 s) exited 1 despite 138 clean assertions because Godot could not read the Windows root certificate store. For every subsequent job I wrote just these two lines to a temporary worktree `override.cfg` and removed it in a `finally` block.

```ini
[network]
tls/certificate_bundle_override="C:/Program Files/Git/mingw64/etc/ssl/certs/ca-bundle.crt"
```

The six playground runs used the move lists under “Checks for Opus”, seed 43, a stationary protected Lead Rat, no followers and no intro. Each printed every requested move in order and `PLAYGROUND PASS`, with the Area clock at zero and no crowd or Finds. These runs deliberately broke the Ward immediately. Their purpose was to see the actions start, recover and reach the real fall without another fight or an Infection threshold interrupting.

| Hunter | Starts | Limit (s) | Runner (s) | Run |
|---|---:|---:|---:|---|
| Rat-catcher | 12 | 60 | 51.27 | `20261215-064001-44604-43f6763c` |
| Doctor | 11 | 50 | 422.57 | `20261215-064102-32324-c59c0fff` |
| Piper | 10 | 45 | 12.19 | `20261215-064806-39464-5e672bd0` |
| Rat-catcher Journeyman | 10 | 45 | 260.83 | `20261215-064819-26368-e0645ff6` |
| Doctor Journeyman | 9 | 45 | 76.34 | `20261215-065242-16168-cde07528` |
| Piper Journeyman | 8 | 45 | 11.73 | `20261215-065359-45380-8d0a93a5` |

| Route | Result | Runner (s) | Run |
|---|---|---:|---|
| Quick, initial retry and final | 138 checks, 0 failures both times | 1.24 each | `20261215-063951-42412-7682cb8d`, `20261215-065742-38760-0581ec3e` |
| Boss review | 63 checks, 0 failed. Includes all six new contacts at 4.1 m and the Executioner's arc, bleed, dash and defence | 74.45 | `20261215-065416-19788-4542dfd1` |
| Journeymen film | `ok=true` through all 12 roster kinds. Town cuts 20 catcher, 23 Doctor, 31 Piper, 38 Executioner | 85.60 | `20261215-065532-14564-38ced634` |
| Endless flow | 357 checks, 0 failed | 37.04 | `20261215-065658-30196-5614d9d2` |

I also ran headless playground jobs with `--steady --rats=32` to build the actual figures and tokens while playing these moves. Other flags matched the zero-follower setup. Every row below printed `PLAYGROUND PASS`. The first Doctor attempt at 42 s exited 1 after 12.26 s (`20261215-065758-8396-7826dfdd`) with death still queued. At 65 s he reached it at age 51.417. Allow extra time for natural Infection thresholds with followers present.

| Hunter | Moves | Limit (s) | Runner (s) | Run |
|---|---|---:|---:|---|
| Rat-catcher | `walk=2,bait,sweep,drop,snare,barrage,exhausted,death` | 44 | 12.23 | `20261215-065744-32788-f4d01afa` |
| Doctor | `walk=2,flask,vapour,gape,lance,barrage,exhausted,death` | 65 | 12.62 | `20261215-065820-45104-f4e54ab8` |
| Piper | `walk=2,note,reel,leap,barrage,ward` | 39 | 12.34 | `20261215-065834-34820-ec22ad82` |
| Executioner | `arc,block,dash,ward` | 43 | 12.03 | `20261215-065847-26336-ed2d8f1e` |
| Piper Journeyman | `barrage,ward` | 25 | 11.65 | `20261215-065945-38436-b6a21f65` |

I repeated the Rat-catcher's 12-move run after tightening the scripted range check. It passed again in 12.33 s (`20261215-065931-45304-224f2867`). Two deliberate invalid requests exited 1 with the expected list of allowed moves before spawning. These were `catcher:journeyman` with `drop` (11.01 s, `20261215-065957-14348-f06a58b8`) and `fumigator` with `barrage` (35.95 s, `20261215-070010-41368-46412a9b`). Neither produced a script error. `git diff --check` passed.

## Checks for Opus

After merging the poses, run each headless job in turn from this worktree. These are PowerShell commands. If the Windows root store fails, create the temporary override under “Checks run” before each job and remove it immediately afterwards.

```powershell
pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-check','--seed=43','--boss-review')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-check','--seed=43')"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-probe','--seed=43','--journeymen-film')"
```

For the six scripted runs, use the same headless runner with the following lists. For a full Ward take, end the list with `ward` and omit `exhausted`.

```powershell
$turns = [ordered]@{
  'catcher' = 'walk=2,whistle,bait,sweep,rage,drop,snare,barrage,bite,ward,exhausted,death'
  'doctor' = 'walk=2,flask,vapour,bleed,gape,lance,barrage,bite,ward,exhausted,death'
  'piper' = 'walk=2,note,curtsy,reel,leap,barrage,bite,ward,exhausted,death'
  'catcher:journeyman' = 'walk=2,whistle,bait,sweep,rage,barrage,bite,ward,exhausted,death'
  'doctor:journeyman' = 'walk=2,flask,vapour,bleed,barrage,bite,ward,exhausted,death'
  'piper:journeyman' = 'walk=2,note,curtsy,barrage,bite,ward,exhausted,death'
}
foreach ($kind in $turns.Keys) {
  $moves = $turns[$kind]
  pwsh -NoProfile -Command "./tests/run_tests.ps1 -LockWaitSeconds 600 -Check endless -TimeoutSeconds 300 -Arguments @('--endless-probe','--seed=43','--playground-no-intro','--god','--rats=0','--playground=$kind','--playground-moves=$moves','--limit=60')"
  if ($LASTEXITCODE) { break }
}
```

For visual review on the hidden desktop, use the same playground arguments with `-Rendered -FixedFps -Resolution 1280x720 -TimeoutSeconds 600` and add `'--frames=1800'` to the argument array. Check free space first. For the Ward take, use `'--playground=piper','--playground-moves=ward','--rats=80','--frames=600'` and check both the tell and the strike. Repeat with reduced motion. For a live hit and miss, omit `--god` and compare standing still with `--playground-lead=circle`. Verify that only wounds freeze the game and that the camera kick gets weaker farther from contact.

## Risks and decisions

- Headless runs cannot establish the read of a drawing, ground contact, the camera response or the perceived duration of a freeze. Check the first strike drawing, the change to rest, the 1.5× and 1.6× props, the sweep bite and dust, and the leap trajectory after cutting the missing art. The present rage and vapour meshes already show contact near the end of the tell.
- The snare strikes the union of the printed lane and its round tip once. The lance uses the existing straight axe groove. The leap stays in place if its full path is blocked, as the Executioner's block does. Its vertical rise is visual only. The timing follows the explicit 0.35–1.40 s flight window.
- A bite frees the Piper's dancers without replacing a new attack, its recovery or Ward exhaustion with a curtsy. Normal note counting still controls every third curtsy.
- The film's unscripted area fallback samples the first non-walk action in the street. Give those bosses their own warning and strike timings before relying on the gallery pair for final art review.

## Art needed

The six new actions and their rests currently reach the default walk in this checkout. Other entries below reuse existing poses. Opus owns all drawing and pose timing. No new audio was added.

| Action | Poses and scale to read beside the mark |
|---|---|
| `fling`, `fling_rest` | `fling_gather`, `fling_heave`, `fling`, `flung`, `cram0`, `cram1`. The cage releases five traps from 3 m as the marks appear, then heaves shut. |
| `drop`, `drop_rest` | `drop_gather`, `drop_heave`, `drop_hold0`, `drop_hold0b`, `drop_hold1`, `drop_hold1b`, `drop_slam`, `drop_bounce`, `haul0`, `haul1`, `hitch`. Mouth down 3.2 m ahead inside the 2.4 m radius, cage 2.3×, straps dragging on the haul. |
| `snare`, `snare_rest` | `snare_gather`, `snare_cock0`, `snare_cock0b`, `snare_cock1`, `snare_cock1b`, `snare_thrust`, `reel0`–`reel2`. Jaws close 7.5 m out on the 1.3 m bite, then reel back. |
| `dose`, `dose_rest` | `dose_reach`, `dose_aloft`, `dose_throw` alternating hands, `dose_rest`. Four releases from 2.7 m at 0, 0.46, 0.92 and 1.38 s. |
| `gape`, `gape_rest` | `gape0`–`gape2` and their `b` drawings, `gape_shut`, `tangle0`, `tangle1`, `shake`. Skirts meet at the 4.6 m edge. |
| `lance`, `lance_rest` | `lance_cock0`, `lance_cock0b`, `lance_cock1`, `lance_cock1b`, `lance_lunge`, `lance_back0`, `lance_back1`, `wipe`. The blade reaches the end of the 6.5 m cut. |
| `chord`, `chord_rest` | `chord_breath`, `chord_blast0`–`chord_blast2`, `chord_rest`. Turn with the three 16.5 m arcs at 1.35, 1.90 and 2.45 s. |
| `ward_tell`, `ward_blow` | `ward_tell0`–`ward_tell2`, `ward_blast` for the four 26 × 2.7 m lanes. The Piper Journeyman has no dedicated cast actions for a playground Ward. |
| `reel`, `reel_rest` | `reel_coil`, `reel_hold0`, `reel_hold0b`, `reel_hold1`, `reel_hold1b`, `reel_spin`, `dizzy0`, `dizzy1`. Bell out to 4.4 m over the 4.2 m circle, then sit. |
| `leap`, `leap_rest` | `leap_plie`, `leap_air0`, `leap_air1`, `leap_land`, then the existing curtsy. Travel 5 m onto the 2.2 m mark. Behaviour already supplies the stepped height up to 2.6 m from 0.35 to 1.40 s. Keep mesh rise zero to avoid doubling it. |
| `shrug` | `shrug0`, `shrug1` for each master at normal size. Rise and cast off the gnawers as the 0.6 s warning fills. Journeymen reuse their existing drawings at 0.8×. |
