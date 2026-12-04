# Endless playtest 4: notes, decisions and lanes (2026-12-03)

The user's notes, verbatim, followed by what was decided with them in a grilling.
Where a note and a decision differ, the decision wins.

## Notes

What the user likes: "It gets absurd in terms of abilities I love the direction".

1. The new art that seems to be astra made. I need opus to make it since it follows the style of the game much better. I want opus to have detailed descriptions on how to make this art and make it a skill and put it in our agent.md of progressive guidance when new art needs to be made so we no agent can ever forget.
2. I think the hitstop causes too much stops and makes it look like its lagging, maybe only hitstop on crits and player damage
3. Still unclear when player is damaged. should flash white/red maybe
4. weaponized npc's die way too quick. should be harder to kill them, especially ones with armor.
5. I think we also want sometimes an "elite" unit like in risk of rain, I think I saw some executioner or something, add more of those.
6. It still gets very unclear, zoom out more when swarm gets bigger
7. I think the swarm in of itself should be weak in HP, and easier to kill for NPC/Enemies/bosses. But it should be relatively easy for me as the player to rebuild my swarm by feeding.
8. Still unclear if I'm "hitting" an npc/boss. Make the hp bard redness flash whenever they get hit, maybe also briefly on their portrait but lower opacity.
9. Some bosses maybe should have phases where they are invincible for a while, while charging a big attack for example. It should feel like an MMO raid for me. focussing on weaving in and out between attacks to do damage.
10. The chain combo number in the lower right corner, should have a small "grow" animation every time it gets added onto it.
11. early game should be slower still. Don't spawn with a single extra rat, only if I have it as the "extra" perks in between the runs, then it can be.
12. early game should feature more smaller enemies that I should be afraid of, maybe up the damage of the npc's and cats+dogs+hens?
13. Unclear what my HP is really, is it the candle? in the upper left? Maybe we should have a cooler HP/counter/bar for it.
14. A big thing in Risk of Rain is abilities that alter movement. Maybe we should add those as well. E.g. more flat/percentage speed buffs, or a speed buff when not actively in aggressive/combat mode after 2s.
15. In the direction where bosses spawn. Maybe don't spawn as many buildings around them, have more open space for the boss battle to be taking place. Some bosses should also be able to break buildings.
16. It's very unclear to me the "altar" stuff we have going on. I can see the signs and icons off to the side but if im there its not clear to me that I can then do something to gain something. I just stand there and ill get a popup. This should be a bit more clear, e.g. if its a quest to kill surrounding enemies there then maybe it should fill up a bar when standing still and then spawn surrounding enemies etc, like in vampire survivors. And have a clear "quest" with a counter that pops up then.
17. A lot of times, the amount of popups was a bit too much, maybe too much EXP?
18. Abilities like the tentacles a bit too OP. should not be able to pick up elites/bosses, only dmg them. Also maybe they clear too far out, have them a bit closer to the player. And only from in and around water sources at first.
19. The blood from teeth graphic when e.g. eating/gorging should be improved. looks a bit out of style, too blocky, too ai like.

## Decisions

- **Who draws (1).** Only Opus draws. Astra never makes or alters a figure, mesh, pose, emblem, mark, texture or drawn effect. Opus redraws everything Astra drew: the four Exterminators, The Church with the Archangel, The Maw King, The Living Tide, Landmarks, Rat Altars, Plague Bonfires, Trophies. What they do stays; only their look changes. The detail the crowd and the roofs lost in Astra's speed-up comes back, without losing the speed. How it is drawn becomes the skill `woodcut-art`, and AGENTS.md sends every agent to it before any art.
- **Hitstop (2).** Time stops only for the Lead Rat's own wound, an Exterminator's or Church boss's death, and an Awakening. Nothing else anywhere in Endless. Everything else keeps its shake, flash and poses. No crits.
- **The Lead Rat's wound (3).** He flashes white then red over three drawings, a hard red rim cut runs in from the page's edge nearest the blow and is gone in about 0.4 s, his health mark cracks. Reduced motion and effects honoured: the flash becomes one held red drawing.
- **Armed people (4).** Torch and fork bearers about 2x as hard to kill as now. The Watch and the retinue about 4x, with plate and shield that crack off in pieces at about half, after which they are softer. They grow with the minutes. A small bar once they are bitten.
- **Elites (5).** Eight kinds of their own, each with one attack to learn and a Trophy: Butcher (cleaver charge), Leper (cloud), Sexton (digs up the dead), Midwife (calls help), Miller (sack slam), Knight (shield wall), Houndmaster (dogs), Torchbearer (a trail of fire). One at first, up to four at once late.
- **View (6).** 13 m high alone, 34 at 100 rats, 55 at 400, 70 at 1000. The crown, the Lead Rat's outline, warnings and bars keep their size on the screen. No jump when rats die.
- **The Colony is weak (7).** Adults take two hits, Pups one. Feeding births and grows about twice as fast as now. Feeding is standing still near bodies, gorging on all bodies within a few metres at once; with the Perk that feeds by touch, walking over them. New small Perks: faster feeding, and letting Pups feed too. Bodies lie long enough to be used in a boss fight.
- **Hits are seen (8).** Every hit on a person, Prey, elite or boss that has a bar flashes the bar's red; a boss's portrait flashes with it at lower strength.
- **Raids (9).** Exterminators and the Church: at 60 % and 25 % a boss wards itself (it cannot be hurt, hard outline, its bar crossed out), runs its own rule, then stands exhausted for about 4 s taking double. Fights about 60 to 90 s.
  - Rat-catcher: bait lanterns all over the square; gnaw four down to break the ward.
  - Plague Doctor: he hides in vapour among patients; kill the patients before he bleeds them.
  - Executioner: one great cast, the axe thrown round the square; find the safe wedge. Fells houses.
  - Piper: a song in beats; stand in the silent lanes and free your rats.
  - Bell: rings with gaps. Inquisitor: burning crosses with a safe cell. Reliquary: kill the bearers. Archangel: two great casts and a choir to kill.
- **Chain (10).** The number grows a little each time it rises, on poses, back within a quarter second.
- **Start (11, 12).** Alone, unless Starting Adults was bought. First followers at about 0:45 to 1:15, crowds about a minute later than now. Three mistakes kill: more and smaller packs to be afraid of (hens with a rooster, pairs of cats, dogs in threes, ratters with sticks), and all early bites and blows hurt about that much.
- **Health (13).** The candle is the wait for the next Exterminator, not health. Three drawn concepts of a health mark in the real HUD at 3440x1440 (a rat's jaw whose teeth are knocked out; a heart in thorns that drains; a ribcage) go to the user, who picks. It has a number. The candle then moves beside the boss's bar.
- **Movement (14).** Speed Perks, flat and in percent, and a burst after a kill or a feed. Out of combat: 2 s without Surge, Bite or wound give +35 % speed, weakly built in, strengthened by Perks; rats gallop in a line. And one **movement ability** per run, on the right mouse button and a pad button, taken from its own offer of three at about 1:30, kept all run; later Perks improve the one held. Scurry (dash through people, biting), Burrow (1.2 s under the street, untouchable, bursts up), Rooftop Run (3 s over roofs), Tail Swing (hook a house, fling yourself), Swap (trade places with the farthest rat), Pack Leap (jump with the front rank).
- **Squares (15).** When the candle is nearly out the town ahead opens into a square of about 60 x 40 m with few props, and the Exterminator comes there. The player may leave; then it hunts, and it may break houses if it is one that can. House breakers: Executioner, Archangel, Bell. Their ruins are walkable.
- **Quests (16).** Every site has a ring on the ground and says what it wants at the top of the page, short, with a counter. Landmark: stand in the ring 2 s, its keepers come, kill them (0/18). Plague Bonfire: charge the ring like a teleporter while enemies pour in; leaving drains it slowly. **Gallows** (new): 30 s, kill as many as you can; the reward's rarity rises at marked counts. Rat Altar: ring, the trade is shown, hold to accept. A reward rises and is walked into; nothing pops up by itself.
- **Hands (17).** One hand about every 35 to 45 s, about 8 in five minutes and each stronger; Blight costs about 50 % more; no choice opens within 20 s of another; Trophies give their Perk directly with a small banner.
- **The well (18).** Stacks one and two: only from wells, canals and puddles, within 8 m of the Lead Rat. Third stack: also from the street within 6 m. Full stack and the Drowned God: 10 m. Elites and bosses are struck, never lifted. Damage 35 % down.
- **Gorging (19).** Opus redraws the teeth and the blood.

## Added after the first art sheets

- Health mark: "Improve the jaw one but also come up with 2 other options in theme". Heart and ribs are dropped; the knot and the flea are drawn beside a better jaw (HUD lane).
- Exterminators: "look better, but they can have a bit more green detail to make them sand out just a bit more" (bosses lane).
- Reaper: "remodel the reaper a bit. i find it looks goofy with the eyes" and "the bird flying animation should be improved" (new Opus lane, `playtest4-art-reaper`, plaag-p3-ink).
- Elites: Opus, `playtest4-art-elites`, plaag-deep. Sites and movement abilities: Opus, `playtest4-art-sites`, plaag-town.
- Church: "I actually liked the white and green in the abilities from these bosses, it gave a lot more clarity to the game. but I do like opus's "form" a bit more. maybe iterate on it once more to improve it but use the white and green colors." Archangel: "supposed to be a more semi-demonic looking but still angel (albeit a traditional looking creature. Lean more into the traditional angel with eyes looking angel. now its too black." "The bell announcement card still needs another pass IMO."
- Announcements: "I think it would be cool if the bosses have a full screen announcement screen over the top as well, just like our final upgrades. Players can tick a check box to skip these next time and within settings as well. Then it just shows the cards from then on." (Opus, `playtest4-announce`, plaag-poison.)

## Added the same evening: menus, one game, colour

**Not started, by the user's word.** This comes on top of the notes above and begins only once the playtest 4 lanes are merged; no lane builds any of it before then.

The user's words: "In addition to the implementation feedback i gave u I want you to make an over the top dark but cool main menu with animations as well as the ESC menu. Improve the in between menu where we buy "perks" that last between rounds as well. And you can remove the astro prospector gamemode/direction and make the endless one the main one. What I do want to try out tho is having more color at the beginning of the game and the stronger we get/bigger the swarm the more color gets devoid of the map. and it becomes just red/creme/black/green like we already have in endless right now"

- **One game.** The title starts only Endless. Prospect and then Candle (Districts, Scroll Map, Upgrade Tree, Years) are deleted at the very end, when all else is merged and accepted; until then nothing of them is touched beyond the title.
- **Title.** The picture is over the top, the type plain. Black page. A hill of thousands of carved rats heaves and climbs at 12 fps, red eyes opening in the dark, the crowned Lead Rat on top; behind it the city's silhouette under a great bone moon with a rat's skull in it, bells swinging. Moving through the menu makes the pile turn and look. Play: the pile rears into a wave and swallows the screen into the run. Entries: Play, The Nest, Settings, Quit.
- **ESC.** Carved rats gnaw the frozen street away from one side until a black torn half remains, still chewing at its edge. Resume, Settings, End the run, Quit; beside them the run so far: Perks held as woodcut leaves, Chain, Death Toll, time. The hidden lean is never shown. Resume pushes the paper back.
- **The Nest** (between runs). A cross-section woodcut of the rats' nest under the city. Each upgrade is a chamber that visibly fills and comes alive with its ranks. Bones lie on a heap really spent from. Keys, pad and mouse. About 24 upgrades in five chambers: Throne (Lead Rat: health, speed, Bite, choice of movement ability), Brood (starting Adults, litter, Pup growth), Larder (feeding speed, Pups feed, bodies last), Bone heap (Bones, rerolls, banish, luck), Ossuary (unlocks: Perks, weapons, Abominations, a starting gift). Small gains, a few big unlocks; a first purchase after one run, full after about 25. Ranks bought under the old ten carry over.
- **Colour.** A run starts in the old full colour of the town and drains smoothly and evenly to the four inks by 50 deaths, people and Prey together. It never comes back during the run. The player's red, the crown and the enemy ink stay as they are throughout. `palette_mix` on the page already goes from one to the other.
- **Menus are drawn by Opus.** Reduced motion and effects honoured, all sizes from 1280x720 to 3440x1440, readable at once, quick to pass: input is never held by an animation for more than half a second.

| Lane | Who | What | Branch, worktree |
|---|---|---|---|
| MENUS | Opus | title and ESC | `playtest4-menus`, plaag-town |
| NEST | Opus | the Nest and its upgrades, then the colour | `playtest4-nest`, plaag-deep |

## After the merge: the health mark, the Candle, the Blight meter, the Doctor

The user, having seen the jaw, the knot and the flea: "I like the rat approach, Though I think it looks too complex in style. It should be way more simplistic as some sort of "icon" like style. Also, the candle doesn't really help us I think we can remove it. See if we can make the bottom exp bar move up on top and make it a bit more stylized. I was thinking a long candle that gets reduced but that doesnt make sense since its more of a number going up, but something like that. The plague doctor looks a bit goofy/too cartoonish in my opinion. should be sticking more to the grim/dark medieval lino style theme we have going on."

- **Health mark.** The rat's head (the jaw) is kept and cut again as an icon: few bold shapes, read in a glance at 1280x720, still losing teeth as it is hit. The knot, the flea and the first marks are deleted.
- **Candle.** Gone from the Endless HUD. The wait for the next Exterminator still runs, unseen; the announcement tells of the arrival.
- **Blight meter.** Leaves the bottom and goes along the top, cut as a long woodcut thing that grows as Blight is taken, the way a candle burns down but the other way.
- **Plague Doctor.** Drawn again grim: a dark medieval linocut, nothing cartoonish, in the street, the announcement and the portrait.

| Lane | Who | What | Branch, worktree |
|---|---|---|---|
| HUD | Opus | health icon, Candle off, Blight meter on top | `playtest4-hud2`, plaag-p3-glutton |
| DOCTOR | Opus | the Plague Doctor | `playtest4-doctor`, plaag-p3-all |

## Lanes

Astra builds behaviour with what is already drawn (existing meshes, area marks, emblems) and lists what must be drawn in its handover under "Art needed", with pose names and sizes. Opus draws.

| Lane | Who | Notes | Branch, worktree |
|---|---|---|---|
| FEEL | Astra | 2, 3, 6, 8, 10, 11, 12, 17 | `playtest4-feel`, plaag-p3-base |
| STREET | Astra | 4, 5 (behaviour), 7, 18, speed Perks and out of combat of 14 | `playtest4-street`, plaag-p3-ink |
| RAIDS | Astra | 9, 15 | `playtest4-raids`, plaag-p3-bosses |
| RITES | Astra | 16, movement ability of 14 | `playtest4-rites`, plaag-p3-runs |
| SKILL | Opus | 1 (the skill and guidance), lost crowd and roof detail | `playtest4-skill`, plaag-p3-all |
| ART | Opus | 1 (redraws), 5, 13, 19, what the Astra lanes list | after SKILL |

## Rules for everyone

- Read AGENTS.md, `docs/guidance/godot-tooling.md`, `docs/guidance/gameplay-verification.md`, `docs/guidance/woodcut-animation.md`, `GLOSSARY.md`, ADR 0004 and 0005 first.
- Work only in your own worktree on your branch and commit there often (`git -c gc.auto=0 commit`), ending `Co-Authored-By: gpt-6.2-astra <noreply@openai.com>` (Astra) or `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>` (Opus). Never push. Never write outside your worktree; another lane's file gets only a hook of a few lines, named in your handover. No other worktree, checkout or project.
- Only Godot 4.6.3 (`C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe`), through `tests/run_tests.ps1` so its locks serialise runs; rendered runs open on a hidden desktop, never a visible window and never fullscreen. Never godot-mcp. Never touch a Godot process you did not start: the user may be playing. "Timed out waiting for Godot slot" is a queue; retry with a longer `-LockWaitSeconds`. After an edit run `--endless-check` with a short `-TimeoutSeconds 40` first: a parse error floods the log. Delete large logs of yours; the disk has about 14 GB free.
- Only Endless changes. The Candle and Prospect stay as they are (shared code asks for the mode).
- Hand-cut woodcut look, 12 fps poses, no glows, blur, gradients, drop shadows or see-through fills, almost no words, GLOSSARY terms in text. Reduced motion and effects honoured. Speed stays: late street at 1080p at least 90 fps.
- Minimal tests. Acceptance is the real game: bot films you look at, and numbers where the decision has numbers. Write `docs/work/modes/endless/playtest4/<lane>/HANDOVER.md`: what is done against each decision, numbers measured, what is not done, hooks in others' files, art needed.
- The decisions are made; do not ask, do not stop between steps.
