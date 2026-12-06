# Handover: Rage lane (`rage`)

Opus lane on branch `rage` (worktree `C:\Users\Home\Documents\plaag-rage`, cut from `horde` at 98beced). It builds step 4 of `docs/plan/contrast-and-pressure.md` (Decision 10): the **Rage** key, its meter, the enraged Adults, the HUD mark and the red period. Not pushed and not merged.

## What is done

- **Key:** `rage` in `project.godot` `[input]`: physical Q and joypad button 9 (LB). UiKit's prompt fallbacks know it ("Q", "LB"). No other binding changed.
- **Meter** (`scripts/modes/endless/rage.gd`; tunables in `rage_tuning.gd` and `data/endless/rage.tres`, the pressure ladder's pattern):
  - Kills fill it. A kill is the director's `dead_count` plus `prey.eaten`, so the Colony's kills and the Lead Rat's both count. Landed Bites fill it a little: the Colony's sim Bites on townsfolk, Prey and hidden occupants (`Colony.bites_landed`), and the Lead Rat's BiteComponent `bit`.
  - Earned fill flows in at most `fill_cap_per_second` (0.022/s). A crowd that dies at once fills it over a few seconds, and the late street cannot keep it full.
  - The key fires it from `min_fire` = 1/3. Under that it does nothing. It burns at `burn_per_second` = 0.1/s from wherever it was, and Rage ends at zero. It does not fill while burning: fill earned during the burn is thrown away.
  - Nest hooks are ready and unused: `start_fill`, `fill_mult`, `burn_mult`, `auto_fire`.
  - State: `level`, `active`, `can_fire`, the signals `rage_started` and `rage_ended`, and the run totals `fired`, `seconds`, `peak` and `fill_times`. The Round owns it as `round.rage` and hands it to the Colony (`colony.rage`).
  - The key is read from its own press edge rather than `is_action_just_pressed`. A press made after the node has run in a frame (as the probe's and the checks' are) is still seen in the next frame.
- **Enraged Adults:** `Colony._sync_params()` hands the sim `speed_factor` x1.25, `bite_chunk` x1.35 and `bite_cooldown` x0.8 while Rage burns. The exports are left alone, so `effects.set_bite_stats` still owns them. The Endless override applies Rage's speed together with `street_pace()`. `synced_speed`, `synced_chunk` and `synced_cooldown` record what was handed over. Surge is untouched. native/ is untouched.
- **Red period** (`shaders/ink/colony_cut.gdshaderinc`, uniform `rage`, Adults' materials only, set by the Endless Colony's `print_rage()`):
  - While Rage burns, every cut and the rim (the cut round the block) print red, and the red eyes swell (`eye_swell` 0.016). A fresh hit flips a rat's cuts and rim back to bone, so a hit still reads.
  - At the start comes a strike of two drawings at 12 fps: ink and red exchanged (the hide turns red, the eyes turn ink), and the rat oversized 1.15.
  - Pups keep their own material. Headless runs use the VAT material and show nothing.
- **HUD mark** (`scripts/modes/endless/rage_mark.gd`, a mode control under the Colony's count). See "Decisions" for how it is cut.
  - It is a torn black block raked by three claws, one claw for each third of the meter. Empty claws are bone cuts. A claw fills red from the top edge to its tip in six steps, with a bone lip left on its upper side.
  - From a third on, the key's own name stands beside the block ("Q" or "LB", plain words, no box). Each claw that comes full flashes the block red on drawings 0, 1 and 3, the first at x1.12.
  - Fired, the block strikes red at x1.15 and then x1.06, in the same frame as the swarm's strike. It then burns: a red tongue with a black rim and a bone heart stands on each claw still red. These are the Woodcut flames re-inked: five drawings, lower as the claw drains, and the last ember drawn from `flame_low`. The red goes out of the claws last first, tip to root. When it burns out, `smoke_0`/`smoke_1` rise from the first root.
  - Reduced motion: no jolt, no boil, the flames held.
  - Prints are made one a frame ahead of need.
  - The bell and its year move down by the mark's room (`HudMarks.colony_room`, set through `HUD.make_room_under_colony()`). The rite arrows' corner zone grows to cover the room.
- **Sound:** existing pipe phrases from `bosses/music.gd`, with no new audio. The start is the rising "strong" phrase at pitch 0.5, layered with the whistle at 0.66. The burn is the falling phrase looped at pitch 0.36, fading from -13 to -24 dB with the meter, and it stops at the end. The phrases are synthesised ahead, one a frame, once the meter is half way to firing. Before that change, the synthesis cost a 79 ms frame at the start.
- **Probe:** `ENDLESS_SAMPLE` gains `rage_fired`, `rage_seconds`, `rage_peak`, plus `rage_fill_seconds`, `rage_kills` and `rage_bites` for tuning.
  - The probe presses the key for one tick when the meter is full. This is skipped under `--no-rage`, `--rage-at`, `--captures` and `--rite-tableau`.
  - `--rage-at=<s>` fills and fires at elapsed >= s.
  - The log lines are `RAGE_FULL t= after= kills= bites=`, `RAGE_START t= level=` and `RAGE_END t=`.
- **Check:** `check_rage()` in `check_flow.gd`, run after `check_pressure()`. It checks that:
  - a kill fills the meter;
  - a press under a third does nothing;
  - a press over a third fires it, and the synced chunk, cooldown and speed ratios are 1.35, 0.8 and 1.25;
  - Surge works while Rage burns;
  - nothing fills while it burns;
  - it burns out within 6.5 s and ends;
  - the numbers come back afterwards.

## Numbers measured

- `--endless-check` seed 43: PASS, `ENDLESS_FLOW checks=70 failed=0`. Seed 57: PASS, `checks=70 failed=0`.
- Quick suite (`./tests/run_tests.ps1 -TimeoutSeconds 600 -LockWaitSeconds 600`): PASS, `CHECKS_QUICK checks=88 failures=0`.
- Import: PASS. It made the three new `.uid` files, which are committed.
- **Bot run** (`--endless-probe --bot --build=carrion --seed=43 --limit=330`, 330 s, alive at the end):
  - `rage_fired` = 5, `rage_seconds` = 50.2, `rage_peak` = 1.0.
  - Fill times: 85.4 s for the first (from the round's start, the opening seconds have almost no fighting), then 46.4, 47.0, 45.8 and 45.4 s, all held by the cap.
  - Burns: 10.0-10.1 s each.
  - Kills by minute: 21, 123, 323, 921, 1509.
  - The first fill came from 72 kills and 180 Bites.
- **Tuning:** `fill_per_kill` 0.014, `fill_per_bite` 0.0005, `fill_cap_per_second` 0.022 (it was 0.025, which gave 40 s fills late), `burn_per_second` 0.1.
  - The first meter takes about 65-85 s of early fighting, against the brief's 60-90 s.
  - Later meters take about 45 s. The cap holds them there because kills run in the hundreds per minute.
- **Shares** (counted on the 3440x1440 film):
  - The raging swarm is about 8% red among its dark and red pixels (3.2% bright, 4.7% dark), against 1% calm.
  - The full mark is about 11% red.
- **Frame time:** in the rendered film, no slow frame at the meter coming full or at the strike.
- The bot run prints one warning, `ObjectDB instances leaked at exit`. The base commit 98beced prints the same warning on the same command, so Rage did not bring it.

## Files touched outside rage.gd

- `project.godot`: the `rage` action.
- `scripts/ui/ui_kit.gd`: prompt fallbacks for `rage`.
- `scripts/game/colony.gd`: `rage`, `rage_mult()`, the synced values, `bites_landed`.
- `scripts/modes/endless/colony.gd`: Rage speed with `street_pace()`, `print_rage()`.
- `shaders/ink/colony_cut.gdshaderinc`: the red period.
- `scripts/modes/endless/rage_tuning.gd`, `data/endless/rage.tres` (new): the numbers.
- `scripts/modes/endless/rage_mark.gd` (new): the HUD mark.
- `scripts/modes/endless/round.gd`: owns `rage`, adds the mark, makes the room.
- `scripts/ui/hud.gd`: `make_room_under_colony()`.
- `scripts/ui/hud_marks.gd`: `colony_room`, the bell lower by it.
- `scripts/modes/endless/rite_marks.gd`: the top-left zone grows from 0.37 to 0.44 of the height.
- `scripts/modes/endless/probe.gd`: the sample keys, the bot's press, the `rage` release between runs.
- `scripts/modes/endless/check_flow.gd`: `check_rage()`.
- The `.uid` files for rage.gd, rage_mark.gd and rage_tuning.gd.

## Films

All are at 3440x1440, today's look, JPG quality 85, in `films/`. They were made with `--endless-probe --seed=43 --god --rats=70 --rage-at=70`, rendered on the hidden desktop.

| File | What it shows |
|---|---|
| `rage_filling_t040.jpg` | meter two and a half claws full, "Q" beside it; calm swarm (bone cuts) |
| `rage_ready_t069.5.jpg` | meter full, "Q"; calm swarm |
| `rage_strike_t070.0.jpg` | strike drawing 0: the swarm exchanged red and oversized; the block red at x1.15 |
| `rage_strike_t070.1.jpg` | strike drawing 1: still exchanged; the block red at x1.06 |
| `rage_burn_t070.5.jpg` | burning: three tongues on the block; Adults cut and rimmed red (the Lead Rat surging) |
| `rage_burn_t073.5.jpg` | mid-burn: two tongues; the red period on a long stream of Adults |
| `rage_burn_t077.jpg` | late burn: one claw left, with its tongue |
| `rage_ember_t079.7.jpg` | the last ember on the first claw |
| `rage_smoke_t080.3.jpg` | burnt out: smoke from the first root; swarm back to bone cuts |
| `rage_after_t082.jpg` | after: empty bone claws, plain block, calm swarm |

The trial looks are not filmed. `--look=` exists only on the `look` branch, which is not merged into `rage`, so only today's look was filmed, as the coordinator asked. The red period uses the Colony cut's fixed `red_color`, and the mark uses `Woodcut.RED` through the Palette. A look that keeps red as it is (the lantern look does) should read the same, but it still needs filming after the merge, as does reduced motion.

## Decisions

- **The rim is red in Rage.** The brief names eyes and cuts. With the cuts alone, the change read only at a 100% crop, because the cuts are thin. The rim is the cut round each block, and with it red the swarm reads as enraged across the frame while still about 92% black. A hit flips cuts and rim back to bone, so hits stay visible.
- **The strike is two drawings, not one.** One drawing of a swarm-wide flash was easy to miss at 12 fps. Two read as a start without lingering. The Adults are oversized 1.15 in both drawings; the HUD block steps 1.15 then 1.06.
- **The mark is a claw rake, not a bar.** The skill asks a HUD mark to say its value by changing shape. Three claws make the third needed to fire one whole claw, and the burn reads as fire on the claws themselves.
- **The mark is always shown** during the Round, like health, because it is an ability the player keeps reaching for.
- **"Q" stands to the right of the block, not under it,** to keep the column under the Colony's count short.
- Fill earned while burning is thrown away, not saved for later.

## What is weak

- **Pups run faster in Rage too.** Native `speed_factor` moves every rat, and the brief forbids native changes, so Pups cannot be held back. Bite strength and cooldown are Adult-only in effect, since Pups barely Bite. Separating them needs a native `adult_speed_factor` key.
- **Red share is above the skill's 1-5%** for a figure: the swarm is about 8% red in Rage, and the full mark about 11%. This is deliberate for a 10 s red period and a meter whose value is red, and the user should judge it.
- **The bone rim round the block is even,** as on every Woodcut HUD stamp. The torn edge and the claws breaking the top edge carry the cut.
- **The tongues are the Woodcut candle flames re-inked.** That keeps them consistent with the rest of the HUD, but they are slim. A broader tongue cut for the block would carry more heat.
- **The "Q" is small** (body font 14, as the Movement prompt) and sits on a busy street. The flash and the red claws carry readiness.
- **The late-run fill is held by the cap** (about 45 s). If the user wants Rage to keep pace with a big late street, `fill_cap_per_second` is the one number to turn.
- **The trial looks and reduced motion are not filmed** on this branch.
- **The bell's new place, 68 units lower, under the mark, was not caught in a film.** It shows for 6 s at each Vigilance toll.
- During the session, a .NET file call resolved a relative path against the main checkout. It wrote once to `C:\Users\Home\Documents\plaag\scripts\ui\ui_kit.gd`, the two-line `rage` prompt fallback. It was restored at once with `git checkout`, and the main checkout shows clean.

## Sound needed

- **Rage start:** a short, hoarse, rising squeal of many rats, about 0.6-0.8 s, with a dry wooden knock on the strike. It should sound like the swarm taking a breath and lunging, not like an instrument.
- **Rage burn:** a low, rough, chittering bed of the swarm, loopable at 2-3 s, that thins and quiets as the meter drains. Ideally it has two or three layers that drop out as each claw empties.
- **Rage end:** a falling hiss and a single ember crackle as the smoke leaves, about 0.4 s.
- **Ready:** a soft, dry claw-scrape tick each time a claw comes full (a third, two thirds, full), quiet enough for the street.
