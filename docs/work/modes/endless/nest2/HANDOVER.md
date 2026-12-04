# NEST2 handover: the Nest as a skill tree, the swarm transition, the title, the dark pages

Branch `nest2` (from `horde` at 9105770). Opus drew everything here.

## What changed

**The swarm (scripts/ui/transition.gd, autoload Transition).** One system for every
menu change. A swarm of black carved rats with red eyes crosses the screen and
covers it: left to right going forward, right to left going back. It takes 3
drawings at 12 fps to cover, the change happens under the black, and 4 drawings
to run off while the new screen already takes input. Input is held for 4 drawings
plus 2 frames (about 0.35 s). Reduced motion gives a plain 0.12 s fade each way;
headless changes at once.

- `Transition.go(path, forward)` changes the scene. `Run.go(path, forward)` is the
  usual way in.
- `Transition.cover(forward, callable)` runs a callable under the black. Settings
  uses this to open and close.
- `Transition.crows(birds)` hands the title's crows to the swarm, which flies them
  up and away over the black.
- A paused tree (the ESC menu's Quit) stays frozen under the swarm. It is unpaused
  as the scene changes.
- The title's wave and the old ink blot are gone.

| Forward | Back |
|---|---|
| Play from the title | Back from the Nest |
| The Nest from the title | Cancel in the Nest |
| Results to the Nest | Quit from the ESC menu |
| Nest to a run | Closing Settings |
| Opening Settings (title and ESC menu) | |

**The title (scripts/ui/menus/title_page.gd, menu_cuts.gd from menus.py).**

- The moon is now plain bone. The rat skull is gone.
- A bare tree stands on the hill against the moon. The Hanged King hangs from it as
  a silhouette without his crown, swaying on his rope. Blood drops from his feet
  into a pool, and a blood trail runs down the hill as smears, breaks and drips.
- Crows sit on the branches (one caws now and then). Four more circle slowly.
- Rats creep up the ridge into the moonlight toward the crowned Lead Rat on the top.
- The bell ropes are red.
- On Play the crows burst up and fly off over the swarm.

New pieces in menus.py: `moon`, `tree`, `king`, `crow_perch0/1`, `crow_fly0-3`.

**The Nest (scripts/ui/nest/nest_page.gd, nest_cuts.gd from nest2/src/nest2.py).**
The warren under the street is drawn in section and grown as a skill tree. A shaft
runs down to the Lead Rat's chamber. Five branches of tunnels lead from it to
23 chambers, one per upgrade. Each chamber has an icon of what it gives; the
Weapons and Abominations icons change by rank.

| State | Chamber | Tunnel |
|---|---|---|
| Bought | Dug out in bone, icon black, red tallies for the ranks held | Dug in bone |
| Buyable | Dark hollow ringed in bone, icon carved in bone; the next tally blinks bone | Scratched in grey |
| Too dear | Ringed in grey, icon grey | Scratched in grey |
| Locked | A shape in the earth | A faint line |

- Rats run the dug tunnels at 12 fps, more of them on upgrades with more ranks.
- A purchase jolts the chamber. On a first rank it also digs the tunnel (4 drawings),
  lights the chamber (3), scratches out the tunnels it opens (4) and sends a run of
  rats in.
- The words on the left show the branch, the name, the line, the ranks and the
  price. For a locked upgrade they show "Opens with <parent>".

**Prerequisites (scripts/modes/endless/nest_upgrades.gd: `PARENTS`, `is_open`,
`parent`).** `can_buy` now also needs `is_open`.

| Branch | Root (first-rank price) | Tree |
|---|---|---|
| Brood | start (8) | start → litter, growth; growth → hide |
| Larder | reach (8) | reach → feed, blight; feed → stores → pups_feed |
| Throne | health (10) | health → speed, bite; speed → move; bite → quiet |
| Bone Heap | reroll (20) | reroll → banish → luck; reroll → drop → bones |
| Ossuary | unlock (80) | unlock → weapons → forms → gift |

- Ranks already held always stay open, so no save loses anything.
- One run's Bones buys a root.
- Prices, saves and wiring are unchanged.

**Results (scripts/ui/results_panel.gd).** The black page in the title's type:

- the title;
- the Run in two columns, counting up;
- earnings and the wallet;
- the Perks held by name;
- Continue with the claw.

It sits at z 60, over the death plate. Its API is unchanged: `open`, `skip`,
`is_tallying`, `_on_continue_pressed`, `continued`. Round's "Perks" row (empty
value) is left out; the page names the Perks itself.

**Settings (scripts/ui/settings_panel.gd).** The black page with plain rows:

- grey labels, bone values, the focused row in bone with the red claw;
- cut strips for the sliders;
- On / Off words;
- hand-cut blocks for the pigments.

The real HSlider and Buttons sit invisible over the rows, so keys, pad and mouse
work as before. `closed`, `close()` and `_inks` keep their names. It opens and
closes behind the swarm, from the title and from the ESC menu.

## Films

The finals are in `docs/work/modes/endless/nest2/films/`, at 1280x720, 1920x1080 and
3440x1440, plus reduced motion at 1920x1080:

- title: rest, focus, Settings open and close, and Play;
- ESC: Settings and Quit;
- loop: title → Play → run → ESC End the run → results → Nest → Back → title;
- Nest: empty, part bought, full, a purchase, a first rank dug, a refusal, the keys.

```
.\tests\run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -Arguments @('--endless-probe','--menu-film=title','--seed=43')
   --menu-film=esc | --menu-film=loop | --nest-film   (add ,reduced / =reduced)
.\tests\run_tests.ps1 -Check endless -Arguments @('--endless-check','--seed=43')
```

## Checks

- All the films above passed (summary ok) at every size and in reduced motion.
- `--endless-check` passes on seeds 43 and 57 (ENDLESS_FLOW checks=41 failed=0).
- Frame cost: the title averages about 6 ms a frame; the Nest draws in about 0.1 ms.

Best pictures:

- `films/1920x1080_title_04_rest_c.jpg`
- `films/3440x1440_title_04_rest_c.jpg`
- `films/1920x1080_title_21_play_01.jpg`
- `films/1920x1080_nest_10_part.jpg`
- `films/1920x1080_nest_50_full.jpg`
- `films/1920x1080_loop_05_results_tallied.jpg`

## Notes for the next lane

- Probe runs force Weapons and Abominations open (`probe_ranks`), so in probe films
  their tunnels show dug while Unlock is not bought. A real save never shows this.

- To change the art, regenerate it:
  - title pieces: `python -B docs/work/modes/endless/playtest4/menus/src/menus.py`;
  - Nest pieces: `python -B docs/work/modes/endless/nest2/src/nest2.py`. To get an
    icon contact sheet, add `sheet OUT.png`.
- A tree layout change goes in `NODES` in nest2.py and must agree with `PARENTS` in
  nest_upgrades.gd.
- The tree's rats reuse the title's gallop drawings (menu_cuts `climb0-3`).
