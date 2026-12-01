# Astra brief: Phase 1b, the Endless mode

Plaag is a Godot 4.6.3 game at `C:\Users\Home\Documents\plaag`. Godot is at
`C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe`.

Build the **Endless** playable slice described in `docs/work/modes/modes_plan.md`. The feel is
Vampire Survivors × Be My Horde.

Read these first, in full:
- `modes_plan.md`, `phase0_hooks.md` and `phase0_report.md` (Round 1 included);
- `GLOSSARY.md`, using its terms exactly: Endless, Blight, Perk, Landmark, Lead Rat, Colony,
  Surge, Exterminator, Vigilance and the rest;
- `docs/game_concept.md` and `docs/adr/*`;
- `scripts/game/run.gd`, `round_director.gd`, `spawner.gd`, `colony.gd`, `lead_rat.gd` and
  `swarm_sim.gd`;
- `scripts/ui/hud.gd`, `results_panel.gd` and `upgrade_tree.gd`;
- `scripts/town/*` and `data/upgrades/*.tres`.

## Scope: very important

Another Astra job is building **Prospect** at the same time. You may create and edit files
**only** inside:
- `scripts/modes/endless/`
- `data/endless/`
- `scenes/modes/endless/`
- `docs/work/modes/endless/` (reports and captures)

Use the shared code only through the Phase 0 hooks.

If a shared file truly must change, **don't change it**. Work around it in your folders, for
example by subclassing, composition or a mode-owned node. Then list the change you wanted under
"Shared requests" in your report.

Do not touch `GLOSSARY.md`. If you need a new domain term, put it under "Glossary requests".

## What to build

### 1. Controls and world

- **Controls:** move and Surge only. Bite, Miasma, Fleas, Contagion and the Perk effects all fire
  on their own. Hide and Raid are off in Endless.
- **World:** `streaming_build` with the ordinary street kinds, and a run seed per run.
- **Landmarks:** a well, chapel or granary chunk is reserved about every **150–250 m** of walking
  distance from the last Landmark (use `themes_at`). It sits in a direction the player is
  heading, or off to the side, but never behind.
- **Landmark arrow:** a small ink arrow at the screen edge points towards the nearest unvisited
  Landmark, with its distance in metres. Add it through `HUD.add_mode_control`.

### 2. Blight and the Perk picker

- **Blight fill:** Pestilence from first infections fills Blight (not Scraps; see the hooks).
  Show it as a thin meter across the top or bottom of the screen, in the HUD style.
- **Level curve:** each level needs more than the last. Target one choice every **20–40 s** in
  the first 5 minutes, then slightly slower; the curve must keep up with rising kill rates.
- **On fill:** the game pauses and offers **3 random Perks**.
  - Picking one applies it immediately.
  - **Rerolls:** the run starts with 2. A Landmark gives one back, and the meta adds more.
  - There is also a Skip, which gives a small amount of Bones.
  - Keyboard, mouse and gamepad all work: number keys 1–3, R to reroll.
- **Picker look:**
  - restrained and simple;
  - a dimmed game behind three parchment cards in the existing UI kit style;
  - each card shows a plain title, one line of effect text, and its current stack such as
    "II → III";
  - a rare Perk gets a subtle dark-red ink border;
  - a slow fade in and out of about 0.25 s;
  - no glow, shake or bouncy motion.

### 3. Perks

There are about **40–50 Perks**. They stack, with no slots, tags or evolutions. Some have caps.
They come in three groups:

- **About 25–30 drawn from existing tree effects** (see `data/upgrades/*.tres` and
  `Run.BASE_STATS`):
  - Bite rate, Bite chunk and Bite range;
  - Swift Paws (speed);
  - Surge reach;
  - Miasma (the first pick unlocks it; later picks add radius, strength and rate);
  - Fleas and Contagion;
  - Plague Litters (more Pups);
  - faster Maturing;
  - Bubo burst;
  - Carrion Tide (death Pups);
  - Tide of Teeth;
  - Rat King's Crown;
  - Ravenous Frenzy;
  - Hardy Pelt, Thick Hide (health);
  - Lead Rat health;
  - Scrap reach;
  - Cleanse Breaker;
  - Colony Feeding;
  - Feed on touch.
- **About 10–15 new run-only Perks.** Make them feel good:
  - a Pup burst on every Blight level;
  - a Wisp-like aura around the Lead Rat that slowly infects;
  - corpse explosions, where a Corpse bursts into an Infection puff when it is eaten;
  - Lead Rat regeneration;
  - rats leaving a short plague trail;
  - a Bite that chains to a second person;
  - a Surge shockwave on press;
  - more Blight per first infection;
  - more choices: a 4th card;
  - a magnet that pulls Scraps and Bones from far off;
  - Pups that Bite weakly;
  - plague clouds left by fallen houses.
- **About 6–10 rare Perks:** a stronger tier offered only at Landmarks and by Exterminator
  drops. Examples:
  - Rat King, which doubles Colony Bite damage near the Lead Rat;
  - Black Death, a huge Miasma pulse every 10 s;
  - Endless Brood, which births a Pup every 2 s;
  - Plague Tide, where Surge leaves a spreading Infection wake.

All Perks are data resources in `data/endless/perks/`, using a small `PerkDef` script in your
folder with `id`, `title`, `text`, `rare`, `max_stacks`, `effects` and an optional custom hook.
Apply them through the live Colony and Lead Rat as the hooks describe. A Perk whose prerequisite
isn't owned (Miasma strength before Miasma) shouldn't be offered.

### 4. Landmarks

- When the Lead Rat reaches the Landmark's centre, the game pauses and offers **3 rare Perks**,
  and gives back one reroll.
- The Landmark then **falls to the plague**: its houses and centrepiece are inked over or
  stained in the Decay style, crows gather, and its townsfolk die or flee.
- It stays fallen if the player revisits it; store the fallen coordinates on the run.

### 5. Escalation

- Vigilance climbs every minute.
- The townsfolk mix shifts over time through the config: plain, then brooms, then cats, then
  Guards, then torches, then clubs.
- Crowd density rises: more townsfolk per chunk and faster spawns.
- **Every 4 minutes an Exterminator hunts the Lead Rat** as a mini-boss:
  - It alternates between the Rat-catcher and the Plague Doctor, and gets stronger each time.
  - Beating it (Infection to 100%) drops a rare Perk choice and some Bones.
  - It doesn't end the run.
  - If it is ignored it keeps hunting. The next one can stack, which is dangerous.
- Tune so that a default first run lasts about **8–12 minutes** for a decent player, and a good
  build can reach 20+ minutes.

### 6. Death and results

- The run ends only when the Lead Rat dies.
- Use the existing results panel through `configure_results`. It shows:
  - time survived;
  - distance walked (m);
  - peak Colony;
  - Perks taken, as a compact list of titles with stack counts;
  - Landmarks fallen;
  - Exterminators beaten;
  - Bones earned.
- Continue goes to the Endless meta screen.

### 7. Meta: the Bones screen

- Bones earned in Endless buy about **10 permanent ranks**, each with 3–5 levels:
  - start Colony;
  - Lead Rat health;
  - +1 reroll;
  - luck (a better chance of rare Perks or fewer duplicate offers);
  - Blight gain;
  - Pickup reach;
  - Bite rate;
  - speed;
  - Exterminator drop quality;
  - and some that **unlock extra Perks into the pool**, for example 6 of the new run-only Perks
    locked at first.
- It is a small, simple screen in the existing UI kit or tree style, set as `tree_scene` for the
  Endless config. It has a Play button.
- Store ranks in `Run.mode_progress`.
- No townsfolk join the horde. The Colony grows only through Feed, Pups and Perks.

## Style rules

- Don't change the look: ink style, camera, rigs, the HUD layout (only additive mode controls)
  and the Candle tree screen.
- Any new UI is restrained and simple, with plain type and quiet motion, and uses the existing
  UI kit.
- No glows, screen shake or flashy flourishes.

## Verify

- **Bot runs:**
  - Write an Endless bot or probe in your folders. It walks a wandering path, Surges near
    crowds, picks Perks with a simple priority, and heads to Landmarks.
  - Run it headless (not god mode) **three times with different seeds**.
  - Report, for each run: time survived, distance, Blight level-up times (to check the 20–40 s
    early cadence), Perks taken, Landmarks reached, Exterminators met and beaten, peak Colony
    and cause of death.
  - Tune toward the 8–12 minute default target.
- **10-minute god-mode walk:** frame times, with no frame above 33 ms, and Colony size over time.
  Also check performance at 3,000 rats.
- **Captures** in `docs/work/modes/endless/`:
  - Perk picker, normal and rare;
  - Landmark before and after it falls;
  - the Landmark arrow;
  - a gameplay frame at minute 1, 5 and 10;
  - the results panel;
  - the meta screen.
- **Candle stays untouched:** run the Candle bot for 120 s and confirm the Candle save file is
  byte-identical.
- **Perf:** note any contention, since the Prospect job may be benchmarking at the same time.
  Check `Get-Process Godot*`, never close processes you didn't start, and retry later if
  contended.
- **Report:** write `docs/work/modes/endless/phase1b_report.md`, covering what was built, the
  full Perk list, tuning tables, captures, Shared requests and Glossary requests.
- Delete temporary files. No git commits.
