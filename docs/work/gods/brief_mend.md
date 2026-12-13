# Lane "Mend": two checks broken by merging Town and Rings, and the Town's cost at 1000 rats (Plaag Endless)

You are an implementer on Plaag, a Godot 4.6.3 game whose one mode is Endless. Opus orchestrates this build and reviews your work before it merges. Work only inside this worktree: `C:\Users\Home\Documents\plaag\.claude\worktrees\gods-mend` (branch `gods-mend`). Do not touch any other checkout or worktree, and above all not `C:\Users\Home\.codex\worktrees\plaag-clarity` (the user is playtesting it). Another lane ("Wrath") is working at the same time in `round.gd`, `sources.gd`, `street_arms.gd`, `titan.gd`, the bosses and the Rat Altar: stay out of those.

**Do not commit.** Leave your work uncommitted in this worktree. Opus reviews the diff, commits it and merges it.

## Read first

1. `AGENTS.md`, `scripts/AGENTS.md`, `tests/AGENTS.md`.
2. `docs/guidance/godot-tooling.md` and `docs/guidance/gameplay-verification.md`, then `docs/testing.md`.
3. `docs/adr/0017-the-town-answers-strength.md`, the "The town answers" section of `docs/plan/05-sworn-abominations.md`, and the two lanes' handovers: `docs/handoffs/gods-town.md` (per-Band blows, contact, Rout) and `docs/handoffs/gods-rings.md`.

## The problem

The `gods` branch merged two lanes. Each passed `--endless-check --seed=43` on its own (Town 312/312, Rings 336/336). Merged, two of 336 fail, the same two every run:

```
ERROR: Gnaws: a stunned boss still gets the full pile (15 rats on him, a lesser pile draws 16; 0 frames with a lesser pile on him)
ERROR: Harbour folk: Sailors' boathooks reach further than clubs and hook a Follower out of the swarm (hooks=0)
```

Commit `39cf0e80` (Town merged, before Rings) passes 312/312. So the cause is the Town's per-Band blows, contact and Rout (`crowd.gd` `Band.refill`/`spend_blow`, `_mark_contact`, `_weigh_contacts`, `_check_rout`, `_step_rout`; `harbour_folk.gd` `_try_boathook` now needs and spends one of its Band's blows) meeting the state the Rings lane's changes leave the Colony and the street in when those checks run (`check_flow.gd`, `check_harbour_folk.gd`).

One lead, not a conclusion: a Sailor's boathook reaches 1.4 to 4.6 m (`BOATHOOK_HOOK_MIN`, `BOATHOOK_HOOK_REACH`), but `_contact_reach()` counts a Sailor's contact at 1.4 m, so a Band that fights with boathooks may refill at the slowest rate. Find the real cause of each failure before changing anything.

## What to do

1. Find the cause of each failure with evidence (prints you remove afterwards, or the run logs). Fix the game, not the check, unless the check asserts something the binding spec (ADR 0017, plan 05) has since changed; then update the check to assert the new rule, and say why in the handover. Do not loosen a threshold to make a number pass.
2. **Cost.** The Town lane took no timings. `_weigh_contacts` walks every rat's stable id in GDScript five times a second while any hostile is in reach or a Surge is held. Measure the crowd's frame cost in the late street with the existing performance route (`--perf-crowd=400 --perf-adults=220`, and once with about 1000 Adults; see `docs/testing.md` and `.claude/skills/woodcut-art/review.md` "Thresholds": late street 90 fps or more at 1080p). Compare with `16c91f62` (the branch before the Town lane, with the old shared budget of blows) if you need a baseline (`git worktree add` a throwaway checkout outside this worktree is fine; copy `.godot` from this one; remove it after). If the contact pass costs more than about 1 ms a look at 1000 rats or causes a hitch every 0.2 s, make it cheaper (native queries the Colony sim already exposes, sampling, or spreading the walk over frames) without changing what it counts.
3. Add a dated handover `docs/handoffs/gods-mend.md`.

## Checks

- `./tests/run_tests.ps1` (quick) and `./tests/run_tests.ps1 -Check endless -Arguments @('--endless-check','--seed=43')` must pass with 336/336, then `--town-check`, `--surge-check`, `--harbour-folk-check --area=harbour`, and `--areas-check`.
- Rendered and performance runs take the machine alone: go through the runner, never pass `-Visible`, never a foreground window.
- If Godot cannot read the Windows certificate store in your sandbox, you may wrap a run in a temporary `override.cfg` pointing `network/tls/certificate_bundle_override` at an installed CA bundle, removed after the run; never leave it behind.
- At most one Godot job at a time from you; another lane runs in parallel.

## Handover

End with: the cause of each failure and the evidence, what changed (by file) and why it is right by the spec, the timings before and after with their commands and run ids, and anything left undone.
