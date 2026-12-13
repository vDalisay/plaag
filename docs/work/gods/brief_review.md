# Final review: the sworn Abominations build (`gods`) against its spec (Plaag Endless)

You are the final reviewer of a build on Plaag, a Godot 4.6.3 game whose one mode is Endless. Several Astra lanes built it under Opus, who reviewed and merged each. You review the whole of it, read-only, and report. **You change no file, commit nothing and switch no branch.** Work in `C:\Users\Home\Documents\plaag\.claude\worktrees\gods-review` (branch `gods-review`, a copy of `gods`), and never in `C:\Users\Home\.codex\worktrees\plaag-clarity` (the user is playtesting it).

## Read first

1. `AGENTS.md`, `scripts/AGENTS.md`, `tests/AGENTS.md`, `docs/AGENTS.md`, `docs/guidance/godot-tooling.md`, `docs/guidance/gameplay-verification.md`, `docs/testing.md`.
2. The spec: `docs/adr/0016-two-sworn-abominations.md`, `docs/adr/0017-the-town-answers-strength.md`, `docs/adr/0018-the-colony-has-a-cap.md` if it is there, `docs/plan/05-sworn-abominations.md`, and the user's settled playtest decisions `docs/work/gods/feedback_beta.md`.
3. The lanes' handovers: `docs/handoffs/gods-*.md`.
4. The diff: `git diff 1796dff5..HEAD` (1796dff5 is the build the user played; everything after it is this work). `git log --oneline 1796dff5..HEAD` lists the merges.

## What to look for, in this order

1. **Correctness bugs** a player would hit: crashes, a state that never clears (a Perk left asleep, the Movement ability lost after renouncing, Sacrifice or Pounce left on the input, a cap that never rises), save/restore or Walk on losing state, double payment or a lost Run, a timer that runs while the game is paused or during the picker, an arrival that never comes, a boss fight that cannot end.
2. **The spec not met**: any rule in ADR 0016/0017/0018, plan 05 or `feedback_beta.md` that the code does differently or not at all. Quote the rule and the code.
3. **Interactions between lanes** merged separately: Sacrifice and Pounce sharing one input; stun against the Movement ability and Surge; the Colony cap against Sacrifice, the Pyre, the Rider's Pups, the Blight, the Town's checks; Wrath against every new form; the arrival director against the Wrath roll and the Church hours; intros once per Run against Walk on.
4. **Performance** on the late street: anything per frame that scales with rats, people or figures and is new.
5. **Tests**: checks that pass without testing what they name, or a spec rule with no check.

Do not report style, naming, or art (Opus reviews the look). Do not report what a handover already lists as not done, unless it breaks something.

## Checks you may run

Read-only runs through `./tests/run_tests.ps1` only: the quick suite, `-Check endless` with `--endless-check --seed=43`, `--rites-check --wrath-check`, `--rites-check --trade-check`, `--rites-check --quest-tour`, `--town-check`, and the lanes' own checks. Headless only, at most one Godot job at a time, `-LockWaitSeconds 600`. If the sandbox blocks the runner or Godot cannot read the Windows certificate store, you may wrap a run in a temporary `override.cfg` pointing `network/tls/certificate_bundle_override` at an installed CA bundle, removed after the run.

## Report

A list of findings, most severe first. Each: file and line, what is wrong, the concrete way a player meets it (inputs, state, what happens), and how sure you are (confirmed by a run, or by reading). Then the commands you ran with their results. Then a short verdict: ready for the user's playtest, or not, and what must change first.
