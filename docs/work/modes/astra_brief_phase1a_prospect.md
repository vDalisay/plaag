# Astra brief: Phase 1a, the Prospect mode

Plaag is a Godot 4.6.3 game at `C:\Users\Home\Documents\plaag`. Godot is at
`C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe`.

Build the **Prospect** playable slice described in `docs/work/modes/modes_plan.md`. Read these
first, in full:
- `modes_plan.md`, `phase0_hooks.md` and `phase0_report.md` (Round 1 included);
- `GLOSSARY.md`, using its terms exactly: Prospect, Zone, Wisp, Candle, Round, Upgrade Tree,
  Exterminator, Outcry and the rest;
- `docs/game_concept.md` and `docs/adr/*`;
- `scripts/game/run.gd`, `round_director.gd`, `colony.gd` and `lead_rat.gd`;
- `scripts/ui/upgrade_tree.gd`, `hud.gd` and `results_panel.gd`;
- `scripts/town/*` and `data/upgrades/*.tres`.

## Scope: very important

Another Astra job is building **Endless** at the same time. You may create and edit files
**only** inside:
- `scripts/modes/prospect/`
- `data/prospect/`
- `scenes/modes/prospect/`
- `docs/work/modes/prospect/` (reports and captures)

Use the shared code only through the Phase 0 hooks.

If a shared file truly must change, **don't change it**. Work around it in your folders, for
example by subclassing, composition or a mode-owned node. Then list the change you wanted under
"Shared requests" in your report.

Do not touch `GLOSSARY.md`. If you need a new domain term, put it under "Glossary requests".

## What to build

### 1. The Round

- The Candle is **45 s**. Only the Prospect tree lengthens it, up to about +60 s.
- The Round ends when the Candle burns out, the Lead Rat dies, or the Zone's Exterminator is
  beaten.
- Controls are the same as Candle: move, Surge, Hide and Raid.
- Rounds are short, so the Round start must be immediate: no long intro card. Use a short Zone
  title fade of about 1 s or less.

### 2. Wisps

- Every 4–6 s, a Wisp drifts in somewhere within about 10–16 m of the Lead Rat, preferably along
  a street.
- It drifts slowly and fades out after about 8 s if it isn't taken.
- Running the Lead Rat through a Wisp adds a stack. Each stack gives +Bite rate and +loot
  (Pestilence and Bones from kills and Scraps) for the rest of the Round.
- Every 5th Wisp also triggers a short Frenzy, using the existing Frenzy Bite-speed mechanics.
- Show a small Wisp counter and its stacked bonus through `HUD.add_mode_control`.
- **Look:**
  - a small drifting curl of greenish-grey ink miasma, drawn in the ink style;
  - it uses or extends the existing VFX vocabulary: Miasma ring and smoke curls;
  - it steps at 12 fps like everything else;
  - it is readable at the gameplay camera;
  - no glow or bloom (the user dislikes flashy effects).
- Tree upgrades for Wisps:
  - more Wisps (a shorter interval);
  - bigger stacks;
  - Wisp magnetism (a pull radius);
  - longer Wisp life;
  - the Frenzy every 4th Wisp instead of every 5th.

### 3. Six Zones

| Zone | Build |
|---|---|
| 1. The Alleys | alley-heavy |
| 2. The Market Square | market and square, themed on the Candle District |
| 3. The Churchyard | churchyard and chapel |
| 4. The Riverside | riverside |
| 5. The Merchant Row | merchant row |
| 6. The Cathedral Close | chapel, square and merchant row, the hardest Zone |

- Each Zone is a `bounded_build` from a fixed Zone seed and a theme list.
- Each Zone is harder and pays more, through its townsfolk mix, Guards and Hygiene, set in
  per-Zone config resources under `data/prospect/`.
- **Exterminator gate:** each Zone uses the existing Outcry rule. Filling the Outcry summons
  the Zone's Exterminator; beating it (Infection to 100%) opens the next Zone.
- **Bosses:**
  - Zones 1–2: the Rat-catcher;
  - Zones 3–4: the Plague Doctor;
  - Zones 5–6: new variants recombined from the existing boss scripts and kit. Change their
    stats and attack mix, recolour them, and give them a new title. Examples: "The Ratcatcher
    General" with more terriers, and "The Inquisitor" with Cleanse plus torches.
- **Zone picker:** between Rounds, the player picks any unlocked Zone. Put it on the Prospect
  tree screen as a simple row of Zone names along the top or bottom edge, in the existing tree
  screen style. Store progress in `Run.mode_progress`.

### 4. The Prospect Upgrade Tree: the heart of this mode

- It is a **separate** tree with **100–120 nodes**, loaded from `data/prospect/upgrades/`.
- It uses the **existing Upgrade Tree UI**, which the user likes: parchment, ink lines, its
  layout and its purchase feel. Build it as a mode-owned scene or subclass in
  `scenes/modes/prospect/`, and set `tree_scene` and `upgrades_dir` in the Prospect config.
- If 100+ nodes need pan and zoom, or branch grouping, add that inside the subclass:
  - drag to pan, wheel to zoom, and centre on the newest purchasable nodes on open;
  - the branches fan out from a central "Colony" root.

**Branches**, about 15–22 nodes each:

| Branch | Nodes |
|---|---|
| Teeth | Bite rate, Bite chunk, Bite range, Surge radius and speed; rat types (Biters bite faster, Runners are faster, Bruisers have more health), using per-rat stat variety inside the mode where the sim allows it, or else tiered Colony-wide stats |
| Brood | Feed speed, Pups per Feed, maturity time, start pack, Carry-over |
| Plague | Miasma unlock, radius, strength and rate; Contagion; Fleas; Bubo burst |
| Cunning | Hide and Raid unlocks and improvements; the Wisp upgrades above; Scrap value and reach |
| Candle | Candle time, in small steps up to +60 s total |
| Nests | automation, below |

**Nests** (automation):
- Scout rats bring Scraps home: an automatic trickle of Scrap value during the Round.
- Nests keep breeding between Rounds: an idle Pestilence or Bones trickle credited when the
  results open, based on real elapsed time, capped.
- Auto-Surge: the Colony Surges on its own when prey is close.

**Rules for the tree:**
- **Every node must change play noticeably.** No +1% nodes. Prefer chunky steps and multi-level
  nodes, typically 1–5 levels, with costs that grow per level.
- **Task unlocks:** about 10–15 nodes are locked until a task is done, for example "Feed 100
  times", "Beat the Churchyard", "Collect 50 Wisps" or "End a Round with 300 rats". Show the
  task text on the locked node, and track counters in `Run.mode_progress`.
- **Goal nodes:** each branch has a visible capstone from the start, shown greyed out with its
  description, so the tree has targets.
- **Currencies:** Pestilence and Bones. The first Round, about 45 s with default play, must
  afford **3–4 cheap nodes**. Tune it so that, as in `modes_plan.md`, clearing Zone 6 takes
  about **20–25 Rounds** for a competent player.
- **New stat keys:** these are fine; `Run.stat()` returns 0 for unknown keys. Apply them from
  your mode scripts. Existing stat keys keep their meaning.
- **Text:** node titles and descriptions follow the Candle tree's tone and plain wording, in
  the existing data format (`UpgradeNodeDef`).

### 5. Results

- Use the existing results panel through `configure_results`.
- Show the Zone name, Wisps taken, peak Wisp stack, Pestilence and Bones earned, and any task
  that finished this Round.
- Continue goes to the Prospect tree screen.

## Style rules

- Don't change the look: ink style, camera, rigs, the HUD layout (only additive mode controls)
  and the Candle tree screen.
- Any new full-screen UI is restrained and simple, with plain type and quiet motion, and uses the
  existing UI kit.
- No glows, screen shake or flashy flourishes.

## Verify

- **Bot balance test:**
  - Write a Prospect bot or probe in your folders that plays Rounds headless with `--bot`
    (not god mode).
  - After each Round it buys the cheapest affordable useful nodes, with a simple greedy
    priority: Teeth, then Brood, then Candle.
  - It plays until Zone 6 is beaten or 40 Rounds have passed.
  - Report a table, one row per Round: Zone, Round length, Pestilence and Bones earned, nodes
    bought, Colony peak, and whether the Exterminator was beaten.
  - Check the pacing against the targets: 3–4 nodes after Round 1, and about 20–25 Rounds to
    clear Zone 6. Retune until it is close.
- **5-minute bot run** in Prospect with no script errors.
- **Captures** in `docs/work/modes/prospect/`:
  - a gameplay frame per Zone (6), as a contact sheet;
  - a Wisp close-up strip of 12 frames at 12 fps;
  - the full tree screen, plus a zoomed tree crop;
  - a results panel.
- **Candle stays untouched:** run the Candle bot for 120 s and confirm the Candle save file is
  byte-identical.
- **Perf:** at Prospect with 1,500 rats, ≥ 100 fps at 3440 × 1440. Note any contention: the
  Endless job may be benchmarking at the same time. Check `Get-Process Godot*`, never close
  processes you didn't start, and retry later if contended.
- **Report:** write `docs/work/modes/prospect/phase1a_report.md`, covering what was built, the
  node list by branch, the balance table, captures, Shared requests and Glossary requests.
- Delete temporary files. No git commits.
