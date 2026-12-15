# Swipe handover · 15 December 2026

Uncommitted on `gods-swipe`. The Lead Rat starts ready, then swings every 1.2 s, even in an empty street. The 1.6 m stat still gives a 2.5 m front cut. Above 2.6 m of stat a second cut reaches 0.5 m less behind. I chose 20° of extra full width per point of bulk above 1, capped at 180° per cut.

## Files and decisions

- `scripts/components/bite_component.gd` owns the beat, sectors, Infection and existing effects. One scan of living, exposed `townsfolk` includes the Crowd's pooled members, Bands, Elites, Anointed, Prey, hunters and Ward objectives. Both cuts use `DangerZone.arc_contains` on the ground. Each victim gets the existing chunk and rate bonus with `lead_biting` set only during the call. Adult Bites still wait for the nearest target or a random house occupant. Removed the capped sort.
- `scripts/game/lead_rat.gd` remembers travel direction through stops and feeding, disables the Adult scan on the Lead's teeth, checks the arc for readiness, tracks eye charge and keeps the slow lunge. The pivot smooths turns and turns to food, so it cannot reliably hold the last movement.
- `scripts/modes/endless/lead_rat.gd` steps the Swipe after movement, pauses for death, Hide or stun, and starts the existing flare each beat. Only hits trigger combat and the Glutton snap or ordinary lunge. Movement locks on the teeth still apply.
- `scripts/modes/endless/colony.gd` replaces extra target slots with arc growth and keeps reach and Infection bonuses. `scripts/modes/endless/glutton.gd` updates the snap comment.
- `scripts/vfx/vfx.gd` and `scripts/vfx/vfx_recipes.gd` pass the hit test's half-angle through to the existing cut. The old recipe supplied 72° **half** width and ignored the Lead's constant. The brief specifies 78° **full** width, so the Lead supplies 39° each side. Other moves keep their old default.
- `scripts/modes/endless/shire/shire.gd` keeps the map free of combat effects. Thresholds still use Surge. `scripts/modes/endless/street_study.gd` faces the staged trial along its target line.
- `scripts/modes/endless/first_night/first_night.gd` teaches facing and automatic Swipes. `scripts/modes/endless/first_night/check_night.gd` walks toward the Drunkard then stops for four Swipes and stages the farm, Watch and Gatewarden ahead.
- `tests/glutton_flow.gd` samples an empty beat, charge, three targets in one cut, excluded neighbours, the per-hit flag, Rage and bulk opening both cuts. It now grants Bottomless Gullet itself before testing it.
- `docs/work/gods/swipe_handover.md` records decisions and evidence.

## Listeners and Perk wording

One `bit` per successful Swipe reaches the Lead's handler, Rage and the HUD mark. Adult `colony_rat.gd` listens to its own teeth. `violent_bite` remains separate for feeding and gnawing, including Colony meals, the probe and the Round's `_mauled` effect. The contact pounce on Prey is intact. No overlay, Infection component, Settings or Perk edits.

No current Ravenous Maw or two-person promise found. Cannibal calls growth “Bite” and Clear Street says “a Bite” where a landed Swipe breaks the quiet too. Gnaw, Long Teeth and Drawn Sinew still change the shared stats by the stated amounts but only mention Bites. A miss does not break the quiet.

## Headless checks for Opus

Use the worktree root. Logs are under `builds/test-runs/<run>/<check>/godot.log`. Times include slot waits.

```powershell
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check run_checks -LockWaitSeconds 600"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -Arguments @('--endless-check','--glutton-check','--seed=43') -LockWaitSeconds 600"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -Arguments @('--endless-check','--first-night=0','--first-night-check','--seed=43') -LockWaitSeconds 600"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -Arguments @('--endless-check','--seed=43') -LockWaitSeconds 600"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -Arguments @('--endless-check','--town-check','--seed=43') -LockWaitSeconds 600"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check endless -TimeoutSeconds 240 -Arguments @('--endless-check','--surge-check','--seed=43') -LockWaitSeconds 600"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check shire -Arguments @('--shire-check','--shire-reached=pits','--shire-reveal') -LockWaitSeconds 600"
pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check endless -TimeoutSeconds 340 -Arguments @('--endless-probe','--bot','--build=carrion','--seed=43','--limit=315') -LockWaitSeconds 600"
```

- Quick passed 138 checks, exit 0, 90.02 s, `20261215-020121-6296-bfd4c3bc`. The first run completed the assertions but exited 1 on the Windows certificate store (10.78 s, `20261215-020047-40828-71351229`). For retries I used a temporary worktree-only `override.cfg` pointing Godot to pip's installed certifi bundle, as in the Town handover. No error filters changed.
- Glutton passed 10 checks, exit 0, 19.80 s, `20261215-020505-27424-52d0b946`. Six real Band members staged before followers. A nearer rear target, 40° and 2.51 m missed the base cut. Bulk 3 caught all six. Recovery, a swallowed person and door exits passed. First run failed only the old Gullet setup, exit 1, 18.77 s, `20261215-020302-33468-1c11ba56`.
- First Night reached the Gatewarden but missed openings while facing away, exit 1, 59.28 s, `20261215-020332-44548-4298fd60`. After correcting the scripted positions the drive filled while writing logs, exit 1, `20261215-020530-14692-0c58a9a2`. I cleared local generated editor and export cache entries and duplicate test streams and restored the interrupted glossary write byte-for-byte from HEAD.
- First Night and remaining routes need a clean run. Town covers crowded streets and Surge covers Adult pursuit. The long bot probe is optional.

## Risks

Opus should turn sharply, stop, miss, line up several targets, stand with one behind, grow the Glutton and try Gnaw, Long Teeth and Drawn Sinew. Check that stun suspends the beat, no attacks continue after death and damage numbers remain legible. Many simultaneous hits can recycle old marks in the effect pool.

## Art needed

- The shader prints four slanted claw strokes. Its inputs now match both sectors exactly, but the strokes are stylised. Opus should verify their visible ends against 2.5 m at ±39° and both larger cuts, including empty beats. Headless checks cannot judge this.
- The active woodcut figure hides the legacy rig meshes, including its eye gleam. Charge and flare state now follow each beat, but the cut eyes have no dynamic hookup. Opus should make the refill and ready accent readable at the existing eye positions for run, crouch, sit, gape and snap, from First Night scale 0.35 to 1.0 and at Glutton bulk. Use the existing rig's 0.033 m × 1.54 eye radius as a scale reference, respect reduced motion and review from the gameplay camera. No substitute drawn.
