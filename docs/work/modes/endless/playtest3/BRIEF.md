# Endless playtest 3: notes, decisions and lanes (2026-12-03)

The user's notes, verbatim, followed by what was decided with them in a grilling.
The decisions are the user's own; where the notes and a decision differ, the decision wins.

## Notes

1. The bigger the swarm gets, the more zoomed out the game should be. Should start just "alone" and quite zoomed in.
2. Feeding/gorging when upgraded to be only on touch it should not activate the vignette-like animation. That is only for standing still.
3. The ability with the rats bound together by tail and spinning should be spinning around the main rat.
4. The main rat should visually be more distinct, maybe the crown should be yellow and the main rat have a bit of a red outline around it to make it more distinct.
5. I'm looking to have a fitting contrast color pallette for the enemies to make it more clear which abilities are due to enemy abilities and which are ours. I would like ours to be all the red tinted abilities, maybe some yellow. But I love the limited color pallette scope so it should be a color thats fits the rest well, as well as the vibe but can be used to indicate the incoming arrows etc. And give more distinct personality and character to special enemy characters like the bosses
6. The animals are a bit too big, relative to the humans. scale them down a bit, especially the chickens
7. Hens should be defending chickens and be aggressive to mice
8. Its a bit unclear as to whether we can hurt the animals like the cat or chickens etc or not, doesn't feel satisfying to hit them yet.
9. The number in the lower left [corrected by the user: lower right] should be a "Death Toll" counter if you will
10. There should be another more distinct ridiculous ability that focusses more on the "swarm" aspect and uses the sheer amount of rats more to its advantage. Make something for that
11. Some abilities that allow for building destroying are good, but should be scarce. Really just 1. And that should then also allow use to walk over it, making space.
12. The tree looks a bit off, tone it down just a bit in detail and fix the hitbox/walkbox around it
13. Have some more late game enemies that are from the holy faction and are seeking to cleanse the black plague away and have over the top holy abilities. Should be really dangerous and require more strategy/movement to defeat
14. Gameplay/gamedesign wise we should take more inspiration from games like Risk of Rain. A run feels more different each time and very deliberate. It should feel more like a player choice that you're steering towards certain abilities but the run won't always give you what you might want. The run itself in those games seem to be steered/weighted more towards a certain set of abilities/items so it feels really different each time and the skill is more to be able to steer towards that. But bruteforcing a certain build should always be somewhat possible, just not always the optimal strategy.
15. Have some path to abilities that are also more focussed on making our lead rat king stronger and giving it more "abilities" and is inversely less swarm focussed but more focussed on making 1 big rat, maybe with being able to eat pups as well etc.
16. Abilities from enemies should be able to kill pups etc more and leave more of a visual impact as well, i like that our abilities shove some npc's/enemies around. But they should be able to do the same e.g. when a big boulder is launched from the trebuchet and hits the swarm it should have a bigger boom impact and shove nearby rats close to it outwards as well.

## Decisions

- **Ink.** Everything hostile is *verdigris*; ours is rubric red, with yellow for the crown and special things of ours. Woad, smalt, folium and terre verte are offered in the settings for colour vision. Sheet: `../playtest1/enemy_inks.jpg`. Code: `scripts/style/enemy_ink.gd` (`EnemyInk.mark()` flat, `.solid()` for blocks). Never write the colour elsewhere.
- **Church.** The enemy ink plus bare white paper: its powers burn the page blank in cut rays. Four of them: the **Reliquary**, the **Inquisitor**, the **Bell of Saint Roch**, the **Archangel**. The Archangel is the run's goal (about minute 12, sooner for a high Death Toll); beating it is the win, a page names the run, and the player may end there or walk on into worse streets.
- **Blows.** Core dies (Adults too), ring is thrown outward, crater and red smear, page shakes; a full hit costs a big Colony 5-15 %. Arrows pin single rats. Code: `scripts/game/impact.gd` `boom()`.
- **Bosses.** Rat-catcher (terriers, baited traps, hat heaped with tails, taunts the Lead Rat) and Plague Doctor (calm, theatrical, vapours, bleeds his own patients to heal) reworked; new: the **Executioner** (slow, hooded, axe arcs through the swarm) and the **Piper** (lures your own Adults to dance behind him; striking him frees them). Each has a moveset, an entrance and a death.
- **Run lean.** Hidden, rolled per run: two of the families come 1.5x to 1.8x as often (each rolled), one 0.4x to 0.7x (rolled). Landmarks, Altars and elites of any family always exist, so a starved build is reachable by hunting for it.
- **Steering rites.** Landmarks are family sites (charnel pit, brood cellar, pest house, slaughter yard, ...) with a sign seen from afar, taken by killing their people. **Rat Altar**: sacrifice Adults and one held Perk for one of the altar's family. **Banish**: burn a card for the run in a plague bonfire the player lights with bodies. **Elites and bosses** wear their Perk as a trophy and drop it.
- **The Press** (Brood street weapon): every few seconds a rank of your own rats rushes ahead, bites and returns, wider per rat you own. Evolved and paired with any other evolved street weapon it wakes the Abomination **The Living Tide**: the whole Colony rears into one breaking wave of rats as wide as the street; width, height and reach come from how many rats you have; it carries the Crowd along; rats that break at its crest swim back. Surge throws it.
- **Gnawed Foundations**, one rare Perk: with it, street weapons and Abominations bring down a house whose people are dead, and the ruin is flat ground everyone can walk over. Without it none of ours fells a house (Ship, Hellmouth, Great Bubo, Drowned God, Siege Cow, Wild Hunt, Blazing Star, sickness, Landmarks included). The enemy Trebuchet still does, and its ruins are walkable too.
- **Glutton**, a new family: the Lead Rat devours Pups, then Adults, to grow in size, health and bite; the Colony shrinks as he swells. Weapons **Cannibal** and **Pounce**; king's moves: leaping pounce that cracks the street, tail sweep, a roar that throws the Crowd, vomit of half-eaten rats. Both Glutton Evolutions together wake **The Maw King**, one monstrous rat. Mixing with any family is allowed and has its price: a devoured rat is gone.
- **Camera.** About 13 units high alone, today's 25 at about 100 rats, 45 at 1000+. Eases slowly, never jumps when rats die. The Lead Rat's size widens it as numbers would.
- **Lower right.** The big number is the current Chain; under it, smaller, the Death Toll of the run. Represent both better. The rat count stays lower left.
- **Animals.** About 35 % smaller, hens most. Chicks follow a hen; she puffs up, charges and pecks rats (Lead Rat included) near them; alone she scatters. Now and then a rooster, stronger, guards the whole flock. Every animal, the cat too, is clearly hurtable: nick, flash, knock, squeal, a small bar for the larger, a satisfying death.
- **Rat King** (the knot of Giants) revolves round the Lead Rat as one slow, heavy wheel.

## Lanes

Each in its own worktree from `horde`. Stay inside your files; a hook into another lane's file is a few lines and named in your report. The coordinator merges.

| Lane | Notes | Main files |
|---|---|---|
| BASE | 1, 2, 3, 4, 6, 7, 8, 9, 12 | `follow_camera`, `colony.gd` (gorge only), `game/lead_rat.gd`, `giants.gd`, `prey*.gd`, `cat.gd`, `chain_marks.gd`, HUD, trees |
| INK | 5 (ink), 16 | `enemy_ink.gd`, `impact.gd`, `vfx_areas.gd`, `vfx_area.gdshader`, settings, `archer*`, `volleys`, `siege_engine`, `trebuchet_meshes`, the `crowd*` strikes, `weapon_component.gd` |
| TIDE | 10, 11 | new `press.gd`, `living_tide*.gd`, `titan.gd`, `abominations.gd`, `street_arms.gd`, `house.gd` |
| GLUTTON | 15 | new `glutton*.gd`, `modes/endless/lead_rat.gd` |
| RUNS | 14 | `round.gd`, `picker*`, `meta.gd`, Landmarks, new `rites*.gd` |
| CHURCH | 13 | new `church/*.gd` |
| BOSSES | 5 (characters) | `rat_catcher`, `plague_doctor`, `exterminator`, `boss_dress`, `doctor`, new `executioner`, `piper`; after INK |

## Rules for everyone

- Read AGENTS.md, `docs/guidance/godot-tooling.md`, `docs/guidance/gameplay-verification.md`, `docs/guidance/woodcut-animation.md` (the look, and its traps), `GLOSSARY.md`, ADR 0004 and 0005, `docs/dev/vfx_contract.md` first.
- Work only in your own worktree and commit there (`git -c gc.auto=0 commit`, message ending `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`). Never push, never touch `C:\Users\Home\Documents\plaag`.
- Only Godot 4.6.3 (`C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe`), through `tests/run_tests.ps1` so its locks serialise runs. `--audio-driver Dummy`, isolated APPDATA/LOCALAPPDATA under your `builds/test-runs/`, headless or `--windowed`, never fullscreen, never godot-mcp. The user may be playing and other projects run engines: never touch a Godot process you did not start. One engine at a time per lane. Import once. "Timed out waiting for Godot slot" is a lock wait: retry with a longer `-LockWaitSeconds`.
- Look: hand-cut woodcut in black, bone, grey, rubric red (ours), our little yellow, and the enemy ink. 12 fps poses, black silhouettes with a bone rim. No glows, blur, gradients, drop shadows, see-through fills, full skeletons. Almost no words. Reduced motion and effects honoured. Text the player reads uses GLOSSARY terms.
- Endless only, unless a note says otherwise: Candle Rounds and Prospect keep their signed-off look and balance.
- 60 fps average and p95 under 20 ms at 1920x1080 in a full late crowd; explicit caps.
- Verify with rendered frames looked at critically (three rounds at least on anything visual) at game zoom, and `-Check endless` plus `run_checks` passing. Minimal tests, no frameworks.
- Put contact sheets in `docs/work/modes/endless/playtest3/<lane>/` (jpg, few).
- Final message, under 500 words: what changed per note, numbers, sheets, hooks in other lanes' files, what is weak or unverified. Be blunt.
