# Endless playtest 1: the user's notes and who does what (2026-12-02)

The user played the build of commit 8f5d160 and loves the art direction. Their
notes, verbatim, numbered here:

1. Rats currently go underneath the corpses, should go on top of them
2. the AOE of most abilities also seem to not go in the correct z-order, i often don't see them
3. Some bars of NPC 'squads' don't show the infection rate and just die
4. Some npc's get stuck walking
5. Trees look weird animated, moving too much
6. eating/gorging should be a bit more intense and feel more vicious. a bit more zoom in and shake, a bit of vignette effect during it with some of that drawn/creepy animation as a vignette from the sides. should leave blood, and the corpses should despawn after a while, while the blood remains.
7. Skeleton model is really goofy, should not be a full skeleton model. maybe something else more thematically appropriate
8. The water, doesn't really look like water. improve the shader effect for that
9. Maybe add a hitstop when the adult rat gets hit
10. Currently npc's dont seem to target the pups/other rats. should also do that while some are more focussed on the lead rat.
11. Other rats should also be eating any other nearby corpses as well if we're eating as the lead rat.
12. Some npc's should be smarter, not that dumb
13. Bosses like the rat catcher, should stand out in terms of design and color usage. they blend in too much with the crowd right now. also should move a bit more individual, and they die way too fast.
14. Animation announcements like "the rat king" should last just 2 seconds longer as a whole. its going a bit too fast now
15. When im at the edge of the map it should not be loading in view. it should've already loaded by then so load the map outside of my camera view.
16. Early game the rat should be way weaker, also be feeding on other rats or birds or other animals if possible.
17. NPC's spawning and fleeing in the houses looks weird, they pop in and out. animate this properly
18. The gnaw attack isn't really visible, it should be some sort of particle swipe attack in front of/around the rat
19. "Attacking" enemies such as soldiers etc. also shouldn't be able to walk through without doing damage to the lead rat.
20. Carry on with the animations and such as you have now. Write down the instructions for them so we don't forget how to recreate them. And add more. Also add another ridiculous over the top skill again fitting this game.

Three agents work in parallel, each in its own worktree. Stay inside your
files; if you must touch another agent's file, keep the hook to a few lines and
name it in your report, because the coordinator merges all three.

## Agent TOWN (worktree `plaag-town`): notes 3, 4, 10, 12, 13, 15, 17, 19

Files: `scripts/modes/endless/{crowd,crowd_person,crowd_infection,crowd_figures,volleys}.gd`,
`scripts/game/{townsperson,house,exterminator,rat_catcher,plague_doctor,terrier,cat,spawner}.gd`,
`scripts/components/`, `scripts/town/`, streaming in `scripts/game/district.gd`,
`scripts/ui/world_overlay.gd`.

- **3 Bars.** The overlay skips group `crowd`, whose people then die without
  any sign. Every bitten person must read as infected before they die: the
  plague blotch on the body *and* a readable cue at crowd scale (a per-person
  bar for those bitten and near, a Band bar when many are; judge what reads
  with 300 people). Cap what is drawn.
- **4 Stuck.** Find why (walk targets inside blockers, chunk seams, doors,
  Bands waiting on a blocked route, rubble from collapsed houses) with a probe
  that counts people who want to move and have not for 3 s. Fix the causes and
  add one cheap un-stick rule. Report the count before and after.
- **10 Targets.** Hostile people fight the Colony: most strike at the nearest
  rats (Adults and Pups, with bounded kills and a visible stamp/club/pitchfork
  swing), some roles hunt the Lead Rat (visibly: e.g. a role with a distinct
  prop). Bounded per second so the Colony still grows.
- **12 Smarter.** Pick behaviours the player notices: flee round the swarm
  rather than through it, away from where it heads; warn neighbours; some pick
  up a weapon; guards flank and hold a line, keep distance until the Lead Rat is
  exposed, surround; torch mobs avoid fire/Volley patches; people bar doors.
  Quality over quantity, at crowd scale performance.
- **13 Bosses.** Rat Catcher and Plague Doctor (and their Endless variants) must
  be readable at a glance among 300 people: much bigger, distinct silhouette,
  their own colour block within Endless's four inks (e.g. the only *solid
  rubric red* cloak in the street, a bone rim, a clear zone or standard),
  their own gait and rhythm (stalk, pause, lunge; not the crowd's walk cycle),
  a retinue that gives way, a ground mark. They die way too fast: raise what
  it takes (phases, a shield moment, damage caps per second so a 250-kills/s
  build needs a real fight: aim 25-40 s for a strong build, 45-70 s for a weak
  one). Candle Rounds and Prospect may share the look, keep their balance.
- **15 Streaming.** A 3x3 chunk window pops in at the screen edge with the zoomed
  out camera. Load ahead (by camera frustum ground rectangle + heading, 5x5
  or more, built over frames), unload later, with no frame worse than now:
  measure with the `--walk` probe. Nothing may appear inside the view,
  including props, people, Bands and reinforcements.
- **17 Doors.** People entering/leaving houses: walk to the door, door opens
  (swing or dark doorway), step through with a short scale/clip into the
  doorway, door shuts, light in the window flickers. Fleeing: tumble in, slam.
  Coming out: peek, step out. No pops, also for people on screen when they
  spawn.
- **19 Contact.** Attacking enemies (guards, torch mobs, mobs, bosses) hurt the
  Lead Rat on contact, with a fair wind-up shorter than their strike, knockback
  and the existing invulnerability time; the Lead Rat cannot simply walk through a rank of
  guards (they push back or block; a Surge with enough Adults breaks the
  rank).

## Agent FEEL (worktree `plaag-feel`): notes 1, 2, 5, 6, 8, 9, 11, 14, 18 and "add more animations"

Files: `scripts/vfx/`, `shaders/`, `scripts/world/`,
`scripts/game/{colony,colony_rat,lead_rat,follow_camera,game_feel,fleas,mesh_batcher}.gd`,
`scripts/modes/endless/{stains,crowd_corpse,awakening,colony}.gd`, the corpse part of
`townsperson.gd` (death, dissolve), `native/` only if truly needed.

- **1 Layers.** Corpses stand taller than rats. Rats must be seen on top of them:
  raise rats over corpse footprints (climb on) and/or flatten bodies, in
  both Candle Rounds (townsperson corpses) and Endless (Crowd bodies).
- **2 AOE.** Ability areas (waves, pulses, clouds, shockwaves, telegraphs,
  trails) vanish under crowds, rats, bodies and roofs. Define draw layers in
  one place (document in `docs/dev/vfx_contract.md`): ground marks that must
  read get drawn over bodies and rats (depth test off or lifted, render
  priority under the paper overlay), enemy telegraphs above everything but the Lead
  Rat's crown. Walk through *every* recipe in `vfx_recipes.gd` in a rendered
  test scene with a dense crowd and prove it with a sheet.
- **5 Trees.** Calm the wind on trees and other sway (a slow lean and leaf shimmer,
  not a wobble); check `wind.gdshaderinc`, `sway.gd` and the crowd of users.
- **6 Gorging.** Vicious: stronger zoom and bite-timed shakes (budgeted and respecting
  settings), blood spray and chunks in red ink, the Lead Rat's head tearing, and a
  *drawn* vignette: hand-cut woodcut teeth, rat snouts, claws and red
  strokes crawling in from the screen edges at 12 fps and biting in time, growing with
  `gorge_intensity`, gone in half a second. Same woodcut language as
  `picker_heap.gd`, `awakening.gd` and `scripts/ui/woodcut.gd`; no soft gradient. Blood
  stays as stains (a generous ring buffer, per chunk, persistent while the
  chunk lives); bodies sink into the ground/are gnawed to nothing after
  a while (say 20-40 s, faster once eaten) so the blood remains. Both modes.
- **8 Water.** `ink_water.gdshader` reads as dark slabs in Endless. Make it read as
  water at a glance from top-down at game zoom in Endless's four inks and the
  Candle palette: flowing hand-drawn ripple lines with moving breaks, bank
  foam/edge line, a light reflection band, depth tint, ripples around
  things and people walking, floating bits. Check river/canal, troughs,
  fountains and wells.
- **9 Hitstop.** Lead Rat hit: a clear hitstop, flash and recoil. An Adult follower
  killed near the Lead Rat: a tiny, budgeted one.
- **11 Feasting Colony.** While the Lead Rat feeds, followers within reach
  swarm every other corpse nearby and eat too (existing feeder system; in
  Endless Crowd bodies as well), visibly.
- **14 Plates.** `awakening.gd` lasts 2 s longer as a whole (1.78 -> about 3.8 s;
  hold on the finished print, perhaps a slow second beat of red); still
  skippable. Same for other announcements of that kind (boss arrival banner +2 s).
- **18 Gnaw.** The Lead Rat's bite is invisible: a slashing woodcut swipe in
  front/around the rat (two or three cut crescents with bone rim and red, 12 fps),
  scaled by the Perks that widen/hasten it, drawn above bodies; also on each bitten
  target a small bite mark.
- **More animations (20).** In the woodcut plate language add: the Exterminator's
  arrival (his own plate with the cut head, slammed on the edge rather than
  full screen so play barely stops), a Landmark falling, the Lead Rat's death,
  and Chain tier beats at the big tiers. Short and skippable or non-blocking.

## Agent BUILDS (worktree `plaag-builds2`): notes 7, 16, and the new over-the-top skill

Files: `scripts/modes/endless/{street_figures,street_arms,abominations,effects,titan,giants,chain,round,probe,picker_emblems,picker_cuts,perk_def,check_flow,dev_menu}.gd`,
`picker/src`, `data/endless/`, GLOSSARY, ADR 0004, new files for prey.

- **7 No skeletons.** The full 3D skeleton is goofy, everywhere it is used
  (Grave Dancer, Danse Macabre, Caffa's missiles, Foundry, Clock, splinters, Death, and
  townsperson remains if they use it). Replace with **shrouds stuffed
  with rats**: hooded, sewn burial shrouds, knotted at the head, tails and
  red eyes out of the seams, swaying and dancing like puppets; on death they
  burst into rats. Death himself is a great shroud with a scythe (rat skull in the hood at most). Caffa
  hurls sewn shrouds (as at the siege of Caffa). Clock figures are bell-ringer
  shrouds. Emblems and plates follow. Must be frightening, graceful and readable
  as silhouettes from above, with the bone rim. Author meshes procedurally or
  with headless Blender 4.4 (`C:/Program Files/Blender Foundation`); keep it
  batched as today. Judge at game zoom, several rounds.
- **16 Early game.** The first two minutes: the Lead Rat is *way* weaker. Start
  almost alone (one or two Adults), bites that take several to matter, a healthy
  adult person is dangerous; the first food is *animals*: other (rival) rats,
  pigeons/crows, chickens, cats to fear, a pig or dog as a big prize. Prey is
  alive in the streets (pecks, scatters, flees, birds fly up), gives Blight
  and births, can be eaten, and is worth hunting throughout 0:00-2:30 (the
  quiet stretch of the last pass: fill 1:00-2:30 with it and with first small
  Bands). Rival rats can be beaten and *join* the Colony. Build the prey
  in new files (`prey*.gd`), reuse existing animal models in Assets and
  `scripts/world/{crows,ambient}.gd` (read; don't edit, FEEL owns them). It must feel earned: natural first
  Evolution still around 2:00-3:00, Abomination 2:30-4:00.
- **New skill: the Plague Ship.** Grave Sling + Grave Dancer (Contagion + Carrion, the one pair
  with no Abomination) wake the sixth Abomination: the Genoese galley that brought the plague
  to Europe, crewed by rats, sailing through the streets on a tide of
  rats with the Lead Rat at the helm. It is the height of houses; the ram
  breaks them; oars of tails sweep; the crow's nest rains rats and shrouds; it grows from
  cog to galley to a fleet that follows in its wake over five stages;
  Surge drops anchor/rams full ahead. A black wave with a bone crest carries it and
  washes crowds along, piling them up against walls. Make it the most
  absurd thing in the game. Picker/plate/emblem, probe build key `ship`, dev menu,
  GLOSSARY, ADR.
- A second, smaller joke if time allows (a Cursed or Rare Perk with an absurd outcome).

## Rules for everyone

- Read AGENTS.md, `docs/guidance/godot-tooling.md`, `docs/guidance/gameplay-verification.md`,
  `../feel/REPORT.md`, ADR 0002 and `docs/dev/vfx_contract.md` first.
- Work only in your own worktree; don't commit to or touch `C:\Users\Home\Documents\plaag`.
  Commit in your worktree branch (`git -c gc.auto=0 commit`, message ending
  `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`). Never push.
- Only Godot 4.6.3 (`C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe`),
  `--audio-driver Dummy`, isolated APPDATA/LOCALAPPDATA in your worktree's
  `builds/test-runs/` (create it with a `.gdignore`), `--windowed` or headless, never fullscreen,
  never godot-mcp. The user may be playing: **never kill or touch any Godot
  process you did not start**. Launch through `tests/run_tests.ps1` where you can: its locks
  serialise runs across worktrees; for direct rendered launches wait until the lock files in
  `%TEMP%/plaag-godot-test-slots` show no rendered run. RAM is tight (about 5 GB free): one
  engine at a time per agent. Import once with no other run of yours going.
- Look: Endless's four inks (black, bone, red, the grey), hand-cut, 12 fps
  poses. No glows, blur, gradients, drop shadows. Almost no words. Reduced
  motion/FX honoured. GLOSSARY terms in code and text.
- Candle Rounds and Prospect keep their balance; visual improvements may apply there too.
- Frame rate at 1920x1080 on the RTX 3070: 60 fps average and p95 under 20 ms
  in a full broken-build crowd, explicit caps.
- Verify with rendered frames and contact sheets you looked at critically (three
  rounds at least on visual work), `--endless-check` and `run_checks` pass. Minimal tests, no new
  frameworks.
- Final message: what changed per note number, before/after numbers, sheets
  (paths), hooks in others' files, what is still weak. Put sheets and a
  `REPORT_<NAME>.md` in this folder if you can.
