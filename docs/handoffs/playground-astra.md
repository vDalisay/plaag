---
type: handoff
title: Endless boss playground
description: Debug controls, integration hooks, film cuts and runner evidence for Opus.
---

# Playground · 14 December 2026

Branch `gods-play`, uncommitted. Launch `playground.bat executioner` for normal player controls in a window. The Round requires both `OS.is_debug_build()` and the editor feature, so a debug export also ignores the playground. There is no menu entry.

## Controls

- `--playground=<kind>[,<kind>...]` takes the Exterminator roster keys. Each slot is a Master unless suffixed `:journeyman`. They start on a 12 m circle around the Lead Rat. The Town streams only its existing square ground. The Round clock stays at zero.
- `--rats=N` sets the follower count and cap, default 80, up to the native simulation limit. The driver replaces losses. `--god` still uses the District's Lead Rat protection.
- `--playground-respawn` brings each slot back three game seconds after its beaten signal. The move list plays once. `--playground-no-intro` skips the entrance page and card, keeping the hunter's walk-in.
- `--endless-probe` leaves the Lead Rat stationary by default. Add `--playground-lead=circle` for a slow 5 m radius walk. An unfilmed probe runs for the greater of 45 seconds and 10 seconds per listed move unless given `--limit=<seconds>`. It fails if moves are still queued at the end.
- `--playground-moves=arc,block,dash,ward` queues the first hunter's attacks in order. All hunters accept `barrage` and `ward`. The Executioner also accepts `arc` for one beat, `block` for the leap and `dash` as his barrage. A forced Ward runs the first rule without consuming either normal threshold. The next selection waits for a free attack turn and range. Normal decisions resume when the list runs out.
- `--frames=N` ends a rendered recording after N frames. `--frames-zoom` works as usual. `--frames-slow` uses playground age. Use the zero-based `frame=` in the move lines for edits, since entrance pages pause age while the recorder runs.

## Film evidence

Use `builds/test-runs/20261214-214743-2396-66d97ede/endless/`. The hidden desktop recorded 600 frames at 1280×720 and 30 fixed FPS with the entrance enabled.

```text
PLAYGROUND move=block boss=executioner age=2.983 frame=186
PLAYGROUND move=ward boss=executioner age=10.167 frame=402
```

I opened `f000008.jpg` (approach), `f000220.jpg` (leap), `f000340.jpg` (landing recovery), `f000498.jpg` (Axe sweep with one gap) and `f000568.jpg` (exhaustion). Only the Executioner, Lead Rat and swarm were in the fight. The Lead Rat is partly behind the Executioner during recovery. The earlier take showed the Town title and Surge hint. Both are absent in this retake.

## Files

Paths below are relative to `scripts/modes/endless/` except where noted.

| File | Change |
|---|---|
| `playground.gd`, `playground.gd.uid` | New driver and Godot UID. Parse the flags, prepare open ground, stop schedules and the escort, suppress title and hint, stock followers, steer probes, run the move queue, report cuts and handle respawns. Keep the camera bounds current for the charge lane. |
| `round.gd` | Debug gate, separate probe save slot, first Area, open chunk completion, scripted Prey setup, no ambient hunt rewards or level decisions. Keep normal Round and probe setup for all other launches. |
| `scripts/game/spawner.gd` (repo root) | `exterminator_limit` defaults to two. The playground sets it to the roster size, also used by `Round.call_hunter()`. Masters still use the Spawner and its ordinary retirement. |
| `vigilance_director.gd` | `bring_journeyman()` permits the mixed roster. Skip the Trophy and death drops in the playground. |
| `plates.gd` | Skip the arrival listener's page and fallback card when no intro is requested. |
| `probe.gd`, `frame_film.gd` | Keep the resolution and recorder, hand control to the playground, use its age for slow motion. |
| `bosses/hunt.gd` | Optional `playground_turn` at free entrance or walk decisions. `playground_move()` handles Ward and barrage. Extracted `_start_barrage()` shares preparation and recovery with `_try_barrage()`. |
| `bosses/executioner.gd` | `playground_move()` selects a beat through `beat_count` and the existing `advance()`, or maps dash to barrage. |
| `bosses/ward.gd` | `playground_ward()` raises the shield and calls `begin(1)`. The real cast, exhaustion, shrug and resume logic run unchanged. |
| `playground.bat` (repo root) | Windowed 4.6.3 launcher. Preserves the original argument string, including commas and equals signs. |
| `docs/testing.md`, `docs/handoffs/playground-astra.md` (repo root) | Playground examples and this review record. |

## Checks

All jobs used Godot 4.6.3 and the PowerShell runner, one at a time. Logs are under `builds/test-runs/<id>/<route>/godot.log`, with stdout and stderr alongside. Durations include slot waits. PASS rows exited 0. Failed checks and intentional rejections returned 1 from the runner.

Commands A and B ran directly at first. From the quick retry onward I ran each command separately in this wrapper, substituting the command for `CMD`. The sandbox prevents Godot from reading the Windows root certificate store. Git's installed CA bundle worked for the game. The editor still reported the certificate error during import. The runner's error checks stayed enabled.

```powershell
if (Test-Path override.cfg) { throw 'Existing override' }
try {
    Set-Content -LiteralPath override.cfg -Value @('[network]', 'tls/certificate_bundle_override="C:/Program Files/Git/mingw64/etc/ssl/certs/ca-bundle.crt"')
    CMD
} finally {
    Remove-Item -LiteralPath override.cfg
}
```

```powershell
# A
./tests/run_tests.ps1 -Check import -LockWaitSeconds 600
# B
./tests/run_tests.ps1 -TimeoutSeconds 300 -LockWaitSeconds 600
# C
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -LockWaitSeconds 600 -Arguments @('--endless-probe','--god','--playground=executioner','--playground-moves=arc,arc,arc,block,dash,ward')
# D
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -LockWaitSeconds 600 -Arguments @('--endless-check','--seed=43')
# E
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -LockWaitSeconds 600 -Arguments @('--endless-check','--seed=43','--boss-review')
# F
./tests/run_tests.ps1 -Check import -TimeoutSeconds 300 -LockWaitSeconds 600
# G
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 480 -LockWaitSeconds 600 -Rendered -FixedFps -Resolution 1280x720 -Arguments @('--endless-probe','--god','--playground=executioner','--playground-moves=block,ward','--frames=600')
# H
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -LockWaitSeconds 600 -Arguments @('--endless-probe','--god','--playground=doctor,executioner:journeyman,piper','--playground-lead=circle','--playground-no-intro','--rats=120','--playground-moves=barrage,ward','--limit=20')
# I
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -LockWaitSeconds 600 -Arguments @('--endless-probe','--god','--playground=executioner:journeyman','--playground-moves=barrage,ward','--playground-respawn','--rats=120','--limit=120')
# J
./tests/run_tests.ps1 -Check endless -TimeoutSeconds 300 -LockWaitSeconds 600 -Arguments @('--endless-probe','--god','--playground=executioner','--playground-moves=bogus')
```

| Command | Run ID | Seconds | Result |
|---|---|---:|---|
| A | `20261214-213508-18660-ebe8145b` | 95.10 | FAIL. Initial import populated the fresh cache. Certificate error only. |
| B | `20261214-213937-37976-90895ea8` | 1.45 | FAIL. All 138 checks passed but the certificate error failed the runner. |
| B | `20261214-213959-14960-6e60140d` | 1.71 | PASS. 138 checks, zero failures. |
| C | `20261214-214004-45204-803ca68c` | 15.70 | PASS. All six moves. |
| D | `20261214-214032-35668-2d870087` | 58.24 | PASS. ENDLESS_FLOW 357 checks, zero failures. |
| E | `20261214-214146-19340-8eafc98b` | 30.30 | PASS. BOSS_REVIEW 28 checks, zero failures. |
| F | `20261214-214232-24680-4aa79822` | 19.32 | FAIL. Editor generated the playground UID. Certificate error only. |
| G | `20261214-214306-30584-91a19abd` | 41.91 | PASS. First 600 frames. Inspected frames 8, 220, 340 and 498. Removed title and tutorial prompt afterwards. |
| H | `20261214-214437-33920-4f7c68b5` | 18.73 | PASS. Doctor, Journeyman Executioner and Piper. Only the Doctor took the queue. |
| I | `20261214-214503-26368-9c403208` | 19.73 | PASS. Journeyman barrage and Ward. Fell at 69.650 s, returned at 72.683 s. Still 120 followers after 120 seconds. |
| J | `20261214-214530-16176-c9192cfc` | 16.07 | Expected rejection. Immediate quit also left startup workers pending. |
| J | `20261214-214631-23832-73f63668` | 12.53 | Expected rejection. Waiting one frame still produced worker cleanup errors. |
| J | `20261214-214710-36576-df047685` | 12.77 | Expected rejection. Allowing one second for startup left just the unknown-move error listing barrage, ward, arc, block and dash. |
| G | `20261214-214743-2396-66d97ede` | 48.89 | PASS. Retake reviewed above, 600 JPEGs. |
| C | `20261214-214842-35508-831657f8` | 28.20 | PASS. Final sequence below. |
| H | `20261214-214926-29524-b620a8a5` | 35.22 | PASS. 120 followers, circle radius 4.98 m, clock zero, no crowd or Finds. |

```text
PLAYGROUND move=arc boss=executioner age=3.967
PLAYGROUND move=arc boss=executioner age=7.633
PLAYGROUND move=arc boss=executioner age=11.067
PLAYGROUND move=block boss=executioner age=16.017
PLAYGROUND move=dash boss=executioner age=23.200
PLAYGROUND move=ward boss=executioner age=29.850
PLAYGROUND PASS reason=limit age=60.02 clock=0.00 rats=80 crowd=0 finds=0
```

## Limitations

- I checked the batch file and export guard in source. The runner-only constraint ruled out directly launching the batch file. Physical controls and an exported binary were not exercised.
- Only the Executioner was filmed. The mixed roster and Journeyman runs were headless. A hunter's own summons and Ward objectives remain part of the fight. A stationary probe cannot solve every hunter's objectives.
- Neither editor import returned a clean runner result. The game checks passed with the temporary override. I removed the override and unrelated generated UID files. The existing brief remains untouched.

## Art needed

None. The playground uses existing ground, hunters, effects, plates and HUD. No poses or sizes are requested.
