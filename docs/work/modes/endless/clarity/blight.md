# Blight, Carrion and feeding

13 December 2026. Godot 4.6.3, isolated Town runs on seed 43. The [roster](../../../../plan/04-abomination-roster.md) and [pairing viewer](../../../../plan/04-abomination-pairings.html) cover all eleven Sources. See also the [controlled combination checks](pair-powers.md) and [impacts](impacts.md).

## What the player sees

The choice shows projected progress in stacks and distinct Perks. A banner names a winning form. The fourth [Carrion choice](blight/choice.jpg) opens two controls inside the card. Back returns to the same hand. The [chosen card](blight/ink.jpg) reaches the centre in 0.20 seconds. Its tremor builds for one second as the edges stain red and draw in loose flecks. The card springs forward and the screen kicks at 1.265 seconds. The rim bursts outwards, then scraps and torn ink trails curl into the Lead Rat. The street stays paused through the transfer, 1.965 seconds in total. Reduced motion keeps a brief fade. Map trades retain their own exits.

## Evidence

- In `4f33b82e` at 1280×720, the card shook while the camera held still. The pop and camera kick coincided at 1.267 seconds on the 30 fps recording. The camera returned to its original position by 1.40 seconds. Repeating the selection during the shake gave one Crown. Reduced motion kept a short fade. With screen shake off and fewer particles, the pick took the same time as the full effect and the camera stayed still.
- In `4d66851e` at 1920×1080, the Great Crow plate followed the last scraps and Sky Swarm produced eight birds. In `518fa9f9` at 2520×1080, the red edges on the trails remained visible over 400 Adults. All three are staged Town captures at fixed 30 fps.

### Earlier timing passes

- In the [earlier 1.20-second pick](blight/pop.jpg) run `d123e89d` at 1280×720 and 30 fps, Rat King’s Crown peaked at 1.46 times its resting size on the same frame as the screen kick. The camera returned to its original offset by 0.633 seconds. A second press during the animation still gave one stack. The next two hands tested reduced motion and then full motion with screen shake off. Each applied once without moving the camera. The last hand was fully visible after the switch.
- In `a7b7707f` at 1920×1080, the fourth Carrion pick kept its rays through the pop. Choosing Sky Swarm led to Great Crow with eight birds. In `4e5882e0` at 2520×1080 with 400 Adults, the card stayed in frame and the particles converged on the Lead Rat. These staged captures check timing and framing at fixed 30 fps.
- In the [ordinary hand](blight/rot.jpg) run `1455b69b`, a Rat Wheel upgrade was asleep. A paid reroll warning included Rat Wheel because a double prize could restore the base and win. The third Blight hand offered Rat Wheel alongside Colony and Living Tide. The player chose Rat King’s Crown and received it once. The scene stayed paused through the transfer.
- Rendered run `73059703` confirmed a Great Crow win and eight birds after choosing Sky Swarm. Returning Tail Flail reactivated Millwheel and Carrion Spokes together without replacing Great Crow. All 55 parent combinations passed the eligibility check. In `d0bebcde`, the unmodified Ratter took 35.7, 71.4 and then 100 Infection at about 0.47, 2.47 and 4.57 seconds. The explosion applied 35.7 to its target, 17.85 at 2.5 m and zero at 3.1 m. Both the market and dedicated well stopped a simulated Lead Rat move and blocked Colony navigation.
- In `31b92e93`, the original lantern stayed at the Lead Rat after two [elite meals](blight/feeding.jpg), including one with Cannibal. The small meal drew [peripheral veins](blight/veins.jpg) at 0.178 intensity. The grounded body keeps depth variation so its woodcut layers remain distinct below the rat.
- Early trade run `a2374b6d` disabled Lead Rat attacks. One Adult and one Ratter died in each of two duels, as did one Adult and one torch carrier in each of two duels. Groups of eight could still win more efficiently. The counterbite falls off between 2.6 and 4 Area minutes. Later tuning uses the actual band resistance while retaining Area and Curse multipliers.
- Draft simulation `c011d395` used 110 seeds per policy. Following offers produced 110 transformations. Steering toward a named form produced 102 intended winners, seven other winners and one miss in the simulated ten minutes. Median time to the intended winner was 153 seconds. This model assumes map access and affordable trades. It does not measure player discovery, survival or late-game frame times.

## Playtest questions

Can the player predict which hand will transform them? Is waiting for the fourth Carrion choice worth the opportunity cost? Does the full Blight animation still feel good after several Areas? Watch for pressure during the first second after the street resumes.
