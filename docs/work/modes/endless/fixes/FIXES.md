# FIXES · the playtest batch

Branch `fixes` in `C:\Users\Home\Documents\plaag-fixes`, cut from `horde` at c4ff003. Opus, one commit per item; nothing merged or pushed. Films are in `films/`, named `before_*` and `after_*`, at 1920x1080 and 3440x1440.

| Commit | Item |
|---|---|
| 514be33 | Colours: the Tab key no longer takes the woodcut page away |
| 898914a | Boss announcements play again (`plates.dying()`) |
| 46f1a30 | Tail Flail: a small braid at stack 1, the old braid at stack 3 |
| c1c056d | Tail Swing: at level 1 the swung tail is as thick as the Lead Rat's own |
| 70a334e | Hits flash white |
| aff7df2 | Violent bite: a red burst of thorns round the jaws |
| 92b385f | Skill slot: a cut block with the move drawn on it as a rat |
| c0cb076 | Drop card: Finds and Bones as picker leaves |
| 12bc04c | ESC tooltip: the words have no box and cover no token |

## 1. Colours that "suddenly got really saturated"

**Root cause.** `scripts/parchment_overlay.gd` still had a dev toggle from the prototype. Any Tab press hid the whole page pass, and Alt+Tab counts as a Tab press. After one, the street printed in its raw, saturated colours for the rest of the Run. A 600 s bot Run to level 45 kept the page the whole time, and one Tab press reproduced the playtest screenshot.

**Fix.**
- The toggle is gone.
- The overlay now feeds whichever page material it prints with.
- `round.gd page_fault()` returns why the page is not printing, or an empty string when it is.
- `--endless-check` fails if `page_fault()` is not empty at any of four points: at the start, after a Tab press, after a palette is set, and with every Perk taken.
- The probe checks it every frame (`PAGE_FAULT`, and `page_fault` in its summary). It also measures how much colour is left in frames (`PAGE_COLOUR`), and `--tab-at=<s>` presses Tab at a given time.
- Films: `before_colour_*`, `after_colour_*`.

**Also fixed on the way:** `announcer.gd` read `plates._death_t`, which no longer exists. Every boss announcement raised a script error and never played. It now calls `plates.dying()`.

## 2. Perk scales

**Tail Flail (lash).** "Still too big on lvl 1."

Reach in metres (`street_arms.gd _flail_radius`, then multiplied by Reach):

| Stack | Reach |
|---|---|
| 1 | 2.3 |
| 2 | 3.15 |
| 3 or more | 4.0 |
| Evolved | 6.0 |

- Surging with Sinew adds 2 m.
- At stack 1 the braid is two or three lean rats, smaller than the Lead Rat, knotted into a head of four rats about his size.
- Rats, knot and the ground it Bites all grow with `_flail_grown()` = (stack − 1) / 2, so the braid as first cut comes back at stack 3.
- Damage per stack is unchanged.
- Films: `before_/after_lash_*`.

**Tail Swing.** "Just a very thick rat tail."
- The tail he swings by is now his own tail's width (`movement_art.gd`): 0.135 at the root down to 0.077 at the tip, times his size. It was about four times that.
- Each level of Quick or Long Tail adds 25 % (`TAIL_GROWS`).
- The coil round the house and the whip's crack come in three cuts (first, middle, grown) to match the tail (`move_meshes.gd tail_tier`).
- Films: `before_/after_swing_*`.

## 3. White hit flash

Every hit that lands (`InfectionComponent._mark_hit`) starts a 167 ms flash: two drawings at 12 fps, at most three times a second. Under Reduced motion it lasts 250 ms and comes at most once a second.

**How each kind of figure flashes:**
- **Shared shader.** `ink_titan.gdshaderinc` has a `flash` instance uniform at index 2 (`edged` is 0, `lift_scale` is 1), or reads INSTANCE_CUSTOM.w behind `custom_flash`. The body goes to paper with no shade or hatch and the rim goes to ink. Printed far off, it is bone.
- **The Crowd** reads INSTANCE_CUSTOM.w. The native street step draws most townsfolk and cannot be told to flash. So whoever is flashing is drawn once more over themselves in paper, 12 cm towards the page (`crowd.gd _flash_struck`).
- **Elites, Exterminators, hounds, archers, the Church cast, Prey and wide-street residents** each flash through their own path. Elites also keep their old red-rim flinch.

No run logs "More than one material ... instance shader uniform". Films: `after_flash_*`.

## 4. Violent bite red

Each `violent_bite(at, strength)` from COMBAT2 now prints a new cut mark, `MAUL` (`vfx_areas.gd` kind 20, cuts layer), round the Lead Rat's jaws. The mark sits where the jaws fall on the street as the camera sees them (`round.gd _mauled`).

- **Shape.** 10 to 13 red thorns, fat at the root and sharp at the tip, every third one long and gouged. They stand on a broken ring that hugs the mouth.
- **Open space.** The middle (his head) and the neck side are left open.
- **Four drawings at 12 fps** (`vfx_area.gdshader maul`):
  1. The strike, cut 1.15x oversized.
  2. The thorns tear away from the jaws.
  3. They thin out and let their drops fly.
  4. Slivers.
- **Strength.** 1.0 → 1.35 maps to hardness 0.29 → 0.79. A harder bite gives more and fatter thorns.
- **Radius.** (1.45 + 0.55 × hardness) × the rat's growth, which is clamped between 1 and 2.2.
- **Unchanged.** COMBAT2's gore spill, hitstop, lunge and speed window.
- **Film driver.** `--bite-film=<n>` makes him bite violently n times, soft and hard in turn, and keeps every frame after each.
- Films: `before_bite_1080`, `after_bite_*`. `after_bite_alone_sheet` shows the burst with the gore switched off.

## 5. Skill slot

The ruled square, the fill and the keycap box are gone. The slot is now a cut black block (Woodcut `skill_block`, 84x70 stamp units at 0.92). The held move is drawn on it in bone as a rat in that motion (`skill_<move>`, 60x46):
- scurry: flat out
- burrow: diving into the street, clods thrown
- rooftop: over a ridge
- swing: hung by the tail from a beam
- swap: two rats round each other
- leap: his whole length in the air

**Cooling.** The rat goes grey and the bone rises up it from the feet (`Woodcut.draw_below`). The whole seconds left are printed beside the block in the cut numerals.

**Ready.** The block prints red on drawings 0, 1 and 3, with the first cut 1.12x large. Under Reduced motion it holds red for three drawings with no punch. While the move is in use, the block is red.

**Prompt.** The input prompt sits under the block in plain outlined words, with no box.

`--ui2-film` now also shoots the slot for every move and the ready flash drawing by drawing. Films: `before_slot_*` (UI2's frames), `after_slot_*`, and `after_slot_icons_cut.png` (the six cuts large and at 1x).

## 6. Drop card

Find and Bones cards are now picker leaves (`picker_emblems.item_leaf_svg`):
- the torn black block with its bone rim
- the General frame's window left bare, with the drop's existing UiIcons mark printed in ink in it
- the GLOSSARY name cut in the leaf's lettering, with its one line under it

They are rastered off the main thread like the Perk leaf, and are 164 px wide against the Perk leaf's 180. The Perk leaf itself is unchanged: its lettering moved into a shared `_words`. Films: `before_/after_card_*`.

## 7. ESC tooltip

The box is gone. The inspected Perk's name, stacks and notes sit on the black under the token rows, at the menu's margin, in room kept for them (`TIP_ROOM` 72). So they cover no token, and the swarm keeps clear of them. Lines that would run off the page are dropped. Films: `before_/after_tooltip_*`.

## Checks

- **`--endless-check` headless:** seed 43 and seed 57 each ran 49 checks with 0 failures.
- **Quick suite (`-Check run_checks`):** 66 checks, 0 failures.
- **Films:** made at 1920x1080 and 3440x1440, and every frame was viewed at full size.

## Decisions

- **Gore spill kept.** COMBAT2's spill stays as it is. It lands on the jaws and paints over the Lead Rat inside his outline for about 0.3 s, which reads as the rat glowing red on the bite. The thorns carry the "red on each bite" outside it.
- **Slot block shape.** The slot keeps a block shape, chipped and uneven, so the cooldown has somewhere to read. It is printed, not ruled.
- **Cooldown under 1 s** prints as 1, because the cut numerals have no point.
- **Find card marks.** Find cards keep their existing UiIcons marks rather than new cuts.

## Weak spots

- **Violent bite in real play.** The bite films trigger the bite from the probe. The gameplay trigger (a big corpse) was not caught on film, though the path is the same signal. In real play COMBAT2 throws the spill back over the rat (`pull_dir` points away from the corpse), so he is under red for about 0.3 s.
- **Flash coverage.** The Hound and the Inquisitor flash in code but were not filmed. Pale prey (hens) barely change. These do not flash at all: rigged wide-street residents when they are not batched, the Archangel, siege engines and the drowned god. The 3440 townsfolk frame is unclear.
- **Swing icon.** The swing rat reads as a rat under a beam more than a rat swinging.
- **Burrow icon.** The burrow rat shows no eye, by design, since its head is in the hole.
- **Item leaf.** The item leaf has an empty band of black under its line, where a Perk leaf carries its tally.
- **3440 bite frame.** There is one hard-bite frame at 3440 and no before frame at that size.

## Art needed

None. Opus cut everything this batch needed.
