You are an expert roguelite game designer and engineer working on the Godot 4.6 game Plaag, in this git worktree (`C:/Users/Home/Documents/plaag-builds`, branch `horde-builds`). Work only inside this worktree.

Read `AGENTS.md`, then `docs/work/modes/endless/builds/BRIEF.md` and follow it exactly. If you have web access, research Vampire Survivors (weapons, passives, evolutions, reroll/skip/banish, chests) and Risk of Rain 2 (item stacking, proc chains, rarity tiers including lunar items, printers) further; otherwise work from the brief's summary and your knowledge.

Design first: archetypes, Perk list with numbers, evolutions and signature combos, cursed Perks, offer rules. Write the design down. Then implement it in Endless, in data and code, with the picker showing archetype, rarity, stacks and evolution hints. Then balance it with the headless bot probe across archetype builds and seeds, iterating on numbers until good builds clearly outpace the escalation and scattered ones struggle.

Headless runs only, through the test runner; no game windows. Don't commit. Final message: the design summary, files changed, probe numbers per build, checks with results, the rendered-run command lines I should use to see each archetype, and anything still weak, matching `docs/work/modes/endless/builds/REPORT.md`.
