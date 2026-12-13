# Review a plan before it is built: the second beta playtest (Plaag Endless)

You review a plan, not code changes. Plaag is a Godot 4.6.3 game whose one mode is Endless. The user played Steam beta 0.1.0.1011 (branch `gods`) and gave feedback; Opus grilled it with the user into decisions in `docs/work/gods/feedback_beta2.md`. Before two build lanes start, the user wants a second mind on it: **find what the plan leaves open, what clashes, what will surprise the player, and what you would suggest.** You change no file, commit nothing and run nothing that writes. Do not launch Godot. Read only.

## Read

1. `AGENTS.md`, `GLOSSARY.md`, `docs/adr/0016-two-sworn-abominations.md`, `docs/adr/0017-the-town-answers-strength.md`, `docs/adr/0018-the-colony-has-a-cap.md`, `docs/plan/05-sworn-abominations.md`.
2. The plan under review: `docs/work/gods/feedback_beta2.md`. The first round of playtest decisions, already built: `docs/work/gods/feedback_beta.md`.
3. The code each decision touches. Starting points: the director and Town pressure (`scripts/modes/endless/vigilance_director.gd`, `pressure.gd`, `pressure_ladder.gd`, `crowd.gd`, `arrivals.gd`, `spawner` and `round.gd`), Elites (`elites.gd`, `defence.gd`), the Bone Wyrm (`bone_wyrm.gd`, `wyrm_meshes.gd`, `beast_figures.gd`), Sacrifice and Pounce (`movement.gd`), the Pale Rider (`pale_rider.gd`), the dealer (`sources.gd`, `data/endless/perks/`), the picker (`picker.gd`), curses (`cows.gd` and the cursed Perks), the death flow (`round_director.gd`, `plates.gd`, `death_plate.gd`, `scripts/ui/results_panel.gd`, `scripts/ui/nest/nest.gd`, `scripts/modes/endless/shire/shire.gd`, `run.gd`), the gnaws (`gnaws.gd`), the HUD (`scripts/ui/hud.gd`, `chain_marks.gd`), the loading screen.

## What to bring back

1. **Questions for the user**: decisions the plan leaves open that a builder would otherwise guess at. Each as a question with two or three concrete answers and the one you recommend, and why it matters. Only real decisions; facts you can find in the code are yours to find.
2. **Clashes**: places where two decisions, or a decision and an ADR, GLOSSARY entry or existing system, contradict each other (for example the clock against ADR 0017's Town answering strength, harmless townsfolk against Bands, break lines and Routs, the Wyrm's egg against the oath and the dealer's Rings, the Rider's scythe against Surge, the Nest flow against the Shire and the First Night). Quote both sides.
3. **Suggestions**: what you would add or change to make the feedback land, in the spirit of what the user asked (Vampire Survivors' clarity and pacing, a late-game Wyrm, a bodyguard Rider, over-the-top legendary picks). Keep each to a few lines and say what it costs.
4. **Risks**: what is likely to break (saves and restoring a Run, Walk on, checks in `tests/` and `scripts/modes/endless/check_flow.gd` that assert the old behaviour, performance on a late street, controller play).

Do not review art or style; Opus draws and reviews the look. Do not re-open a decision the user made unless it clashes with another; then say which and propose how to reconcile.

Order everything most important first. Be concrete: file and line where it helps.
