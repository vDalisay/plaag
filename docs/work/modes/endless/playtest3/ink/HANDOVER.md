# INK lane handover

## Done
- Enemy ink. `scripts/style/enemy_ink.gd` (INKS, KEY, mark/solid/printed/bright, choose, print_on/lift). World meshes use KEY; `shaders/ink/page.gdshader` recolours it (`pal_enemy`), so a change is live, baked meshes included. Marks printed after the page use `mark()`/`bright()`.
- Covered: telegraphs, volleys and shadows, archers, trebuchet and shots, hives, boss dress and the red cloth on boss models (`boss_dress.gd dye()`), Watch and lantern-man red cloth (`crowd_figures.gd ENEMIES`), mob torches, edge marks, HUD boss bar, boss plate, flasks and fire patches.
- Own but dangerous (Blazing Star, Wild Hunt): red with our yellow edge, `calamity_meshes.gd WARN_EDGE`.
- Setting `enemy_ink` (`settings.gd`, `settings_panel.gd _ink_row`, `--enemy-ink=`).
- Blows. `scripts/game/impact.gd`: `boom(colony, at, core, ring, strength, lead_damage, most)`, `sweep`, `pin`. Native `ColonySim.blast` (combat.cpp) kills the core and throws the ring; one rat in five flies high. `scripts/game/fallen_rats.gd` (cap 180) draws the dead, the pinned, and bleeds into `crowd.stains`. `foe_blow`/`foe_ward` in `vfx_recipes.gd`. `crowd.gd fling()` throws people near engine shots.
- Film scenes: `--vfx-film=4 --vfx-scenes=blows,ours,inks` (use `--limit=900` with `--start-at=380`).

## Decisions and why
- `share(core) = clamp(0.03 + 0.025 core, 0.05, 0.15)` of the Colony per full hit; hive, swing and volley pass a smaller `most`.
- The red ring of an opened boss shield stays red: it says the Colony has broken through. Red flash when a boss is bitten and Infection marks stay red for the same reason.
- Verdigris moved towards blue (0.04, 0.47, 0.43): under protanopia it was grey. It is still weak there.
- Blood of a blow goes into `stains.gd`; the `vfx_decals` blood and crack marks did not show on the Endless street (y 0.03, stains lie at 0.05). Cause not proven. The crack mark of `foe_blow` is probably still invisible.
- Both DLLs are built from `native/`; after a merge that touches native, rebuild with `native/build.ps1`.

## Evidence
- Delta E to red/black/bone/grey/yellow, simulated protanopia and deuteranopia: woad at least 38, smalt at least 59, folium at least 45. Verdigris printed ink to grey only 7 (protan) and 14 (deutan). Terre verte to red 11 to 25: weak.
- Film, colony before and after the filmed window (other attacks and births included): boulder 396 to 343, 388 to 360, 395 to 368; barrel 420 to 373; hive 434 to 425.
- Bots `--dodge`, limit 900 s. Before: seeds 11 and 12 both lived 900 s (kills 44116, 39076; beaten 5, 5). After: seed 11 died at 742 s by boss contact (kills 30734, beaten 4), seed 12 at 724 s by its own Wild Hunt (kills 38460, beaten 4). Colony still at the 1401 cap at minute 12 in both. Two seeds only.
- `-Check endless --endless-check --seed=43` passed (32 checks) BEFORE the last round of edits; afterwards only rendered probe films ran (no script errors).

## Unverified
- `-Check endless --endless-check` and `run_checks` on the final code.
- 1920x1080 frame time in a full late crowd. Only headless bot p95 is known (10 to 12 ms), which is no render measure.
- Whether the shorter bot lives come from the blows: needs seeds 13 to 16 on both sides. Suspects: `lead.knockback` in `Impact._blow` (LEAD_THROW 3 m) pushes the Lead Rat into a boss or its own Wild Hunt lane; the `_roar` boom.
- Candle and Prospect by eye. Reduced motion and reduced effects for thrown rats and `fallen_rats.gd` (they only follow the swarm's own drawing).
- Pinned rats are only legible close up. Watch strikes and the sweep were seen in frames only in a packed scene. The dyed shield and scarf (`dye`, `ENEMIES`) were filmed but not looked at up close.

## Next
1. Headless: `--endless-check`, quick suite, then bots 13 to 16 against commit 2454247. If lives stay about 20 % shorter, lower `LEAD_THROW` first, then `MOST`.
2. `_foe_blow` in `vfx_recipes.gd`: lift the `crack` mark above the street or draw it as an area.
3. When rendering is allowed: late-crowd frame time; terrier.gd:86 and plague_doctor.gd:356 still draw `Props.RED` strips, believed hidden by areas in Endless.

## Hooks in other lanes' files
`round.gd _use_four_inks` (print_on/lift), `weapon_component.gd` FirePatch, `plates.gd` boss plate, `world_overlay.gd`, `hud_marks.gd`, `woodcut.gd` (ENEMY layers), `calamity_meshes.gd` (WARN_EDGE), `doctor.gd` (flask boom), `colony.gd settle()`.
