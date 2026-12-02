# Endless: a themed Perk picker (2026-12-02)

## What the user asked

> The "picker" for the abilities should be improved to be more thematic as
> well, both in UI and animations in how it comes in and disappears.

Today (`before.png` here if present, or run it): three cream rectangles with
a title, a metadata line, text and a red pairing hint, fading in and out over
a dark scrim. It looks like a web dialog.

## Look to match

- The new HUD (`scripts/ui/woodcut.gd`, `hud_candle.gd`, `hud_marks.gd`;
  frames in `docs/work/hud/ingame/`): hand-cut woodcut shapes, black ink, pale
  bone rim, rubric red as the second printed block, a cut alphabet, 12 fps.
- The user's standing taste: dark and simple, real fidelity. No flashy AI
  flourishes: no glows, blurred blobs, drop shadows, gradients for their own
  sake, taglines, rounded app cards. They rejected rough SVG sketches and
  papery panel UI, and complained of too much text and information fatigue.
- ADR 0002 (ink on parchment); `scripts/style/ink.gd`.

## Goal

1. **The choice belongs to this world.** Pick one strong idea and commit. Some
   starting points, take or beat them: three printed woodcut leaves pulled
   from a press; tarot-like *Danse Macabre* prints nailed to a door; three rats
   dragging scraps out of the dark; plague bills pasted on a wall; the swarm
   itself parting into three. It should be gorgeous as a still and unmistakably
   Plaag.
2. **Every Perk gets a woodcut emblem.** All Perks (52 now, about 65 when the
   builds pass in `../plaag-extremes` merges) need a bold illustration drawn
   in the woodcut voice: composed from a library of cut motifs (rat, Pup, tooth,
   bubo, flea, corpse, bell, cloud, house, crown, heart, bone...), at least one
   distinctive motif per Perk, with a fallback by archetype so a new Perk never
   breaks. The emblem is the first read; it must be recognisable at a glance
   and large. Archetype reads by emblem frame or motif, not by a word; rarity
   and Cursed read by print (one block, two blocks, a torn or inverted print).
3. **Less text.** Title, one short sentence, stack as cut marks. The pairing
   progress is drawn (the partner's small emblem, cut marks filled or open),
   with a special treatment when this pick *awakens* an Evolution: it must be
   obvious and exciting. Full numbers only for the focused leaf. Keep
   `accessibility_name` complete.
4. **Animation, in and out.** Entry: physical and quick, the leaves arrive as
   objects (slapped, pulled, dragged, printed), staggered, 12 fps posed, with a
   bit of shake/dust/ink; total under 0.7 s and skippable; input accepted as
   soon as leaves are readable. Focus/hover: alive but quiet. Choose: the
   picked leaf gets its moment (stamped, bitten, eaten by the swarm, burned by
   the Candle) and the effect seems to go into the Colony; the others leave
   in character (dropped, torn, dragged off). Under 0.8 s. Reroll: leaves are
   torn off/reprinted. Skip: its own exit. Rare/Landmark/Exterminator offers
   and Cursed Perks have a different, weightier entry. Time pauses gracefully
   (a short ease into and out of the pause), and play resumes with a beat, not a
   cut. Respect `UiKit.reduce_motion()`.
5. Sound hooks only if the project already has a sound system; don't add
   audio assets.

## Constraints

- **Your files:** `scripts/modes/endless/picker.gd` and new
  `scripts/modes/endless/picker_*.gd`, `shaders/ui/*` if needed, this folder.
  You may add stamps to `scripts/ui/woodcut.gd` (add, don't change existing).
  Don't touch `round.gd`, `effects.gd`, `perk_def.gd`, `data/`, `probe.gd`,
  `check_flow.gd` (another agent is changing them in `../plaag-extremes`) or
  other modes. Never edit in `../plaag-extremes`; reading it is fine (its
  perks and any new pairing functions will be merged under your picker).
- Keep the public API: signals `chosen(id)` and `rerolled`, `present(pool,
  stacks, reason, remaining, skips, recipes, perks)`, `select(id)`, `visible`,
  `closing`, `buttons`, `offers`, keyboard 1-4/R, mouse, gamepad
  focus, and what `check_flow.gd` and `probe.gd` read (grep them).
  `chosen` must be emitted after the pause ends and only once; a probe that
  selects the instant the picker appears must still work.
- Works at 1280x720, 1920x1080 and ultrawide, with 1-4 offers, and with an
  empty pool.
- Godot rules: read `docs/guidance/godot-tooling.md` and
  `docs/guidance/gameplay-verification.md`. Godot 4.6.3 exe
  only (`C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe`),
  `--audio-driver Dummy`, isolated APPDATA/LOCALAPPDATA under
  `builds/test-runs/` (see `builds/test-runs/shot.sh` and `hud_sheet.gd`),
  `--windowed` only, rendered runs one at a time. Never godot-mcp run/import,
  never touch other Godot processes (the user's and another agent's are
  running). Don't commit.

## Verify

- Iterate on real rendered frames: a small test scene that presents a chosen
  pool over a real town frame, capturing the still and a frame sequence of
  entry, focus, choose, reroll and skip (contact sheets). Judge harshly, crop
  and zoom, at least four rounds. A full sheet of every Perk's emblem.
- `--endless-check` passes through the runner (see `docs/testing.md`), and the
  windowed Endless round shows the picker with no script errors.
- `REPORT.md` here: the idea, what's drawn, timings, files, frames
  (`still.png`, `still_rare.png`, `still_awaken.png`, `emblems.png`,
  `sheet_in.png`, `sheet_choose.png`, `sheet_reroll.png`), what is weak.
