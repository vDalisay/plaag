# Plaag: horde build plan (M8–M13)

> **Superseded (2026-12-04).** Plaag is one game, Endless (docs/adr/0007). This document describes the removed Candle game (Districts, Rounds, the Candle, Years, the Outcry, the Upgrade Tree and the Scroll Map) and is kept as history; the last code with it is the git tag `pre-one-game-removal`.

This plan rebuilds the prototype into the Be My Horde × Astro Prospector design
from [game_concept.md](game_concept.md) (the 2026-11-28 decisions). The reasons
are in [ADR 0001](adr/0001-horde-swarm-with-candle-rounds.md), and terms are in
[GLOSSARY.md](../GLOSSARY.md). It continues on from
[prototype_build_plan.md](prototype_build_plan.md), which covered M1–M7.

As before, every milestone ends with something you can play, and each one
builds on the last. The order puts the core "hold to hunt" feel in your hands
as early as possible (M9). Everything after that adds the loop around it.

Line numbers are from the 2026-11-28 code survey. Check them before editing.

## Before starting

- **Branch.** Build on a fresh branch from the V2 overhaul (`8a0feb2`, the tip
  of `web-export`). `main` only holds the initial commit, and `woodcut-tryout`
  adds an unrelated tryout level on top of V2.
- **Saves.** The game was never shipped, so old saves are reset rather than
  migrated:
  - Add a `run/version` key.
  - A save without it is wiped on load.
  - The save's `[mutations]` section and levels of removed nodes go with it.
- **Determinism.** Add `--seed=<n>` before re-rolling contents (M12), so bot
  runs and screenshots stay reproducible.
- **The bot is the test harness.** `--bot` must learn each new verb in the
  same milestone that adds it, or the headless boss runs regress.

## M8: Candle, small pack, fast Bites (S)

The groundwork: remove the old rules that fight the new feel.

- **Candle:**
  - Default `round_length` becomes 75 s (`round_director.gd:44`; `district.gd:1139` keeps passing the stat).
  - Delete every time source:
    - `add_time` and `time_added` (120-125);
    - the timer freeze and St. Vitus scale (93-103);
    - house time and heal (309-318);
    - `_on_boss_cleanse_broken` time (341-349);
    - death time and heal (429-443).
  - Remove the `+time` pops (`hud.gd:188-189,422-425`, `world_overlay.gd:191`).
  - Long Night becomes **Long Candle**: Candle length only, no `requires=["hide"]`.
- **Starting pack:** `start_adults` becomes 3 (`run.gd:48`). Brood's `level_stat` currently *replaces* the base (`run.gd:132-141`), so switch Brood to additive effects.
- **The Lead Rat doesn't Bite:**
  - Remove its Bite (`lead_rat.gd:116,134-135,277-286,536-546,601,629,696`, and the BiteComponent in `lead_rat.tscn`).
  - Remove the Lead Bite wiring in `colony.gd:256-271,305-313`.
  - Remove `lead_cleave` (`district.gd:1340-1342`) and the Ravenous Cleave node.
  - The eye glow (`lead_rat.gd:209-265`) idles until Miasma drives it in M10.
- **Infection doesn't climb on its own:**
  - `base_rate` defaults to 0 (`infection_component.gd:20`).
  - Add `bites_raise_rate` (default false) and set it true on the Rat-catcher and Plague Doctor scenes, so Exterminators keep their rate model.
  - Retune `bite_chunk` from 3 to about 15 (`run.gd:47`), so 3 Adults drop a peasant in about 3 s.
  - The lethality hook (`district.gd:1343,1361-1375`) goes. Black Bile becomes a Bite-chunk node.
- **Feeding:**
  - `MEALS` becomes 1, one Pup per corpse (`townsperson.gd:52,668`).
  - Follower corpse-seeking (`swarm_sim.gd:815-825`) is gated on a `colony_feed` stat, default off.
  - Stand-still Lead Feeding (`lead_rat.gd:558-583`) stays as it is.
- **Year:** stop advancing on Lead death (`run.gd:227`). The first-win rule comes in M11.
- **Mutations:**
  - Hide the Evolve entry.
  - Make `mutation_sum` / `mutation_mult` return `stat(k)`, so the ~40 call sites keep working until M13.
- **Tests to update:** #1 (`bites_raise_rate`), #7 (meals), #8 (Brood), #13 (eyes).

*Playable:* steer a pack of 3 whose Bites drop people in seconds, and grow by
standing on corpses, all inside a fixed 75 s Candle.

## M9: Surge (L, core risk)

The Be My Horde feel.

- **Input** (`project.godot`):
  - New `surge` action: left mouse button and right trigger (JoypadMotion axis 5).
  - `hide` becomes `door` (E and A).
  - Remove `raid`, which currently owns the left mouse button.
  - Update the prompt fallbacks: `ui_kit.gd:43-44`, `hud.gd:684,867-872`, `world_overlay.gd:265`, `prompt_hint.gd`.
- **Lead Rat:** add `surging`, read from `Input.is_action_pressed("surge")`, or from `_bot_wants_surge()` in bot mode.
- **Surge engage** (`swarm_sim.gd`, driven from `colony._update_swarm` 465-483):
  - **Targets:** while surging, about 5 times a second, assign each rat a target among the townsfolk within `surge_radius` of the Lead. Cap the rats per target using the ring maths from `assign_swarm` (371-388). Rats with no target keep following.
  - **Stored as indices:** keep targets as a `PackedInt32Array` index into `_t_nodes`, remapped each frame in `_cache_townsfolk` (1052). Don't hold a Node ref per rat; 3,500 `global_position` reads a frame is too slow.
  - **Steering:** replace the single swarm centre (`sw_cx/sw_cz`, 518-521, 811-813) with per-rat target positions. Inside the Surge radius, steer directly, with the nav push as a safety net (872).
  - **Release:** `clear_swarm()`, then a tight follow (a scale on the `relayout` radii, 340-341). Rats still Bite whoever comes in reach.
  - **Exterminator latch:** the auto-ring around an Exterminator (SWARM_ENTER) only applies while surging.
- **Door button** (`district.gd:1394-1409`): Raid the nearest house when surging (and Raid is unlocked), otherwise Hide.
  - `colony.can_hide` requires not surging.
  - Remove `house_at_screen` mouse picking.
- **Fleeing is slower than a Surge:** clamp the flee speed below the rats' Surge speed (`townsperson.gd:45,390,549` against `swarm_sim` `top_speed` at 516). Add a small `surge_speed_mult`.
- **Bot:**
  - Surge when at least 2 townsfolk are in the Surge radius, or an Exterminator is near.
  - Release to Hide when hurt.
  - Raid only while surging.
- **Performance:** a `--perf` run at 3,500 rats must stay inside test #6's 16.6 ms budget. The interleave fast path (`swarm_sim.gd:594`) updates half the rats a frame, so target logic must survive that.

*Playable:* hold to hunt, release to huddle. This is the milestone to judge the
whole direction on.

## M10: Health pools and Miasma (M)

- **Health:**
  - Add a `hp` `PackedFloat32Array` to `swarm_sim.gd` (`_grow`, `add_rat` 228-270, `_copy` 296-325).
  - `hit_circle`, `hit_arc` and `hit_one_near` (1155-1265) take `damage` and kill only at 0.
  - Add a hurt tint.
  - Stats: `rat_health`, `pup_health` (a smaller pool), `lead_health`. No healing.
- **Lead Rat:** `max_hits` / `hits_left` (62, 71, 650-663) become `max_health` / `health` with `hit(damage)`. Delete `heal` (269-273).
- **Weapons:**
  - `WeaponDef` gets `damage`.
  - Update the callers:
    - `weapon_component.gd:199-224`
    - cat `192-195`
    - Plague Doctor `114,300-307`
    - Rat-catcher `256-263,351-356,490-499`
    - terrier `103-108,319-328`
    - `colony.gd:339-386`
  - The fire patch (`weapon_component.gd:384-387`) hits every frame, so it becomes `damage * delta`.
  - The broom stays especially deadly to Pups through its damage against their smaller pool.
- **HUD:** the hit pips (`hud.gd:100,259-280,451`) become a Lead health bar.
- **Miasma:**
  - Turn `lead_rat._update_miasma_trail` (321-342) into a pulse. Stats: `unlock_miasma`, `miasma_radius`, `miasma_strength`, `miasma_interval`.
  - The ring expands over about 0.4 s and hits each person once per pulse.
  - It hits Exterminators too, scaled by their `gain_multiplier`.
  - Visual: the `cleanse_pulse` Vfx recipe, or the `colony._show_ring` torus (636-651).
  - The eye glow now shows pulse readiness.
- **Tests:** #6 (the swap-remove assertion at 215), plus a new health test.

*Playable:* losses stay losses, and the Lead Rat has its own attack to grow.

## M11: Outcry, Exterminator and the Year (M)

- **Outcry:**
  - `RoundDirector` gains `outcry` (0..1), filled in `_on_died` against a new `DistrictDef.outcry_deaths`, scaled up by the Year.
  - `spawner.gd:38,196-206` summons on `outcry_full` instead of `EXTERMINATOR_AT`.
- **HUD:**
  - The District Infection bar (`hud.gd:283-309`) becomes the Outcry bar.
  - Remove the 50% tick (396-399, 898-912) and the objective text (594).
  - No best-fill notch.
- **Results:**
  - Add `outcry_peak` to the Round stats.
  - `Run.is_best_round` / `_record_best` (294-310) compare Outcry first, then whether the boss was beaten.
  - `results_panel.gd` gets a "your best" comparison row.
- **Year, first win only:**
  - `run.gd:227-228` advances only on `exterminator_beaten` for a District not yet beaten (checked before `_beat`).
  - The `results_panel.gd:279-310` Year preview follows the new rule.
- **Year cutscene:** a new `scenes/ui/year_cutscene.tscn`, shown full screen through `Transition` from `results_panel._on_continue_pressed` (100-115) when the Year changed.
- **Scroll Map:** it already lets you pick any open District (`scroll_map.gd:160,244-257`). `Run._beat` (397-405) only pre-selects the new one.

*Playable:* the full progression goal. Fill the Outcry, beat the Exterminator,
watch the Year turn, open the next District.

## M12: Re-rolled Districts and Scraps (M)

- **Re-roll:**
  - `Run.round_seed()` is based on `rounds_played`, with a `--seed` override.
  - It feeds `district.gd:1163,1183,1215,1244` and `spawner.gd:73`.
  - The layout seeds (170-173, 509, 512) stay fixed.
  - Optional "richer folk" roll: a `payout_mult` on `TownsfolkDef`.
- **Scraps:**
  - A new `scripts/game/scrap.gd` (group `scraps`; kinds: crumb, bone scrap, rare valuable).
  - `district._spawn_scraps()` places them with the round seed.
  - Within `scrap_radius` they drift to the Lead Rat and call `director.add_scrap(kind, n)`. That emits `payout`, so the flying wallet icons work as they are.
  - Pickup puff: the `nibble` Vfx.
  - Fixed values, never scaled.

*Playable:* every Candle in a District plays out differently, and the first
Rounds have income worth chasing.

## M13: The new Upgrade Tree (L)

- **Delete the mutation shop:**
  - `mutations.gd`
  - `run.gd:22-23,76-81,549-631,643-646,700-716`
  - `upgrade_tree.gd:198-201,1443,1557-1779`
  - `chronic_strain.tres`
  - test #10 (`run_tests.gd:264-305`)

  Then rename the shimmed `mutation_*` calls to `stat`.
- **Keystones from the old shop:**
  - Bursting Womb
  - Tide of Teeth
  - Rat King's Crown
  - Ravenous Frenzy
  - Cleanse Breaker
  - Black Boils, folded into Bubo Rupture
- **New nodes:**
  - Miasma: unlock, radius, strength, rate.
  - Health: Hardy Pelt (rats), Thick Hide (Lead), Pup health.
  - Feeding: Feed on Touch, Colony Feeding.
  - Others: Long Candle, Keen Nose (Scrap radius), Surge Reach.
- **Contagion:** sets a slow Infection rate on the people it reaches, instead of a Bite (`contagion.gd`). This is the plague's slow second stage.
- **Layout and costs:**
  - Re-lay out the nodes with `tree_position`.
  - Retune costs.
  - Gates stay currency-only. `requires` links stay as tree shape, not as extra gates.
  - Update labels: `upgrade_tree.gd:51,88-92`, `pause_menu.gd:26`.

*Playable:* the complete new loop. Buy upgrades, light the Candle, Surge, fill
the Outcry, beat the Exterminator.

## Top risks

1. **Surge at 3,500 rats.** Per-rat targets, a flow field that only points at
   the Lead Rat, and the half-rate interleave. Prototype it early in M9 and
   measure it against the 16.6 ms budget before polishing.
2. **Health pools touch every kill path:** about 12 call sites, the fire patch
   and the broom's Pup kills.
3. **Bite balance without the climb.** Exterminators must keep their own rate
   model, or boss fights break.
4. **Test churn.** Tests #1, #6, #7, #8, #10, #11 and #13 all change.
5. **The bot.** If it can't Surge, Hide and Feed correctly, the headless
   verification the project relies on stops working.

## Start tuning values (adjust in play)

| What | Start value |
| --- | --- |
| Candle | 75 s |
| Starting pack | 3 Adults |
| Bite chunk | about 15 (a peasant drops in about 3 s to 3 Adults) |
| Surge radius | about 6 u |
| Pup maturity | 15 s |
| Rat / Pup / Lead health | to be found in M10 |
| Outcry deaths | to be found in M11 (per District, rising with the Year) |
| Miasma | to be found in M10 |
| Scrap values | crumb 1 Pestilence, bone scrap 1 Bone, rare item larger |
