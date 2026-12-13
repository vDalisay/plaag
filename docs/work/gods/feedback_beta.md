# Beta playtest feedback, grilled into the gods build (2026-12-13)

The user played Steam beta 0.1.0.976 (`codex/plaag-clarity` at 1796dff5, the base of `gods`) and gave this feedback while the gods build ran. Every item below was settled with the user in a grill. They are built on `gods` as extra lanes and are reviewed before the final review. Only Opus draws: an item marked **Opus** needs art, and a lane uses existing art and lists what it needs.

## Bosses

| # | Item | Decision |
|---|---|---|
| B1 | Bosses pile up around minute 8 | One arrival director. No two boss-class arrivals (Exterminator, escort hunter, Church boss, Wrath boss, Elite, Journeyman) within **60 s** of each other, and none while a boss fight is on. Vigilance credit stops banking during boss fights. Church hours wait for a boss fight to end. Cause found: the Exterminator at 4:00/8:00/12:00 Run time, an escort hunter 12 s later when a form is manifested, the Reliquary at 7:30 town time (which drifts toward 8:00 with Curse or Pilgrimage), a second Elite allowed from Vigilance 8, and banked Elite credit spent the moment a fight ends. |
| B2 | Intro pages repeat | An enemy's full intro page plays the first time it enters **in a Run**. Later entrances in that Run show only the announcement card on the right. |
| B3 | Bosses defend themselves | After **4 s** with the Lead Rat out of its reach, a boss or miniboss turns its next attack on the densest knot of rats on it. It resets when the Lead Rat comes back in reach. |
| B4 | Knockback, stun and bleed | New on the Lead Rat: stun (never over 0.8 s, then 3 s immune to stun) and bleed. Executioner: swings bleed (the hit again at 40 % over 3 s), and his dash knocks back hard. Gravedigger Captain's cave-in and Quarantine Master's chain pen: 0.6 s stun. Net-Caster's net: holds 0.8 s. Rat-catcher's rage sweep and Mother of Cats' pounce: knockback. Knight's arc: 0.5 s stun. Butcher's charge: bleed. **Opus**: a dazed Lead Rat and bleeding drops. |
| B5 | Trophies are eaten silently | Every Trophy, the Knight's and the Piper's included: the Lead Rat stops and gnaws it for about 0.8 s (gorge drawings, a burst of bone, the gorge hitstop), then the Perk card drops in on the right. |
| B6 | The Inquisitor is too small | Bigger, into the boss band (8-14 % of the view's height). **Opus** |
| B7 | The Inquisitor's marks are rounded | They are Church Light patches, a separate system. They are redrawn with the same printed telegraphs as every other boss (torn rim, strokes filling). Also check `own_mark` (vfx_areas.gd skips any zone that has the meta, whatever its value). |
| B8 | The Executioner's dash slides | A real attack: wind-up, lunge drawings, a strike drawing, recovery, in place of the slid "arc" pose. **Opus** |

## The Colony and the forms

| # | Item | Decision |
|---|---|---|
| C1 | Swarm size is a build choice | A Colony cap on followers (Adults and Pups; Giants apart). Baseline **100**. **+20** per level of any god's blue or purple Perk. **+80** per level of a birth god's Perk, in any Ring (Living Tide, Black Mother, Rat King, Pale Rider). The Living Tide's legendary lifts it to the engine's limit (1400). Births past the cap are **lost, always**. Giants feed from births past 320 only while that stays under the cap. |
| C2 | The cap on the HUD | The rat count always reads count / cap (e.g. "86 / 100"). The cap pops when a Perk raises it. |
| C3 | Low-swarm routes | The Maw King and the Bone Wyrm leave the cap alone and grow stronger for every rat they eat or hold. |
| C4 | The Maw King's automatic jump | Pounce stops being automatic. From the moment Pounce is taken it replaces the Movement ability on the same input, aimed where you point, with a **3 s** cooldown. Renouncing the Maw King gives the Movement ability back. Haunch and retch stay automatic. |
| C5 | Pounce and Sacrifice on one input | When both are held, a tap Pounces and a 0.4 s hold Sacrifices. Each keeps its own cooldown and HUD mark. |
| C6 | The Maw King's fear | The bellow no longer flings people away. It knocks down in place, for about 1.5 s, every NPC ranked lower than a Knight: all Band townsfolk (ratters, mob, guards, pikemen, fire watch, men-at-arms) and residents. Knights, other Elites, Journeymen, Exterminators and Church bosses are untouched. |
| C7 | The Rat King's spin is unreadable | One full circle per attack, like a saw, taking about **2 s** (from 0.72 s), with the same rest after it. Each tooth hits harder so the damage per second stays the same. **Opus** for sawing drawings if the existing ones do not carry it. |
| C8 | Hits go unnoticed | A subtle red flash at the screen's edges for about 0.25 s, the Lead Rat printed red for one drawing, and a small shake scaled by damage, through the existing Screen shake setting. Today's pieces (the wound rim, the health crack, the 0.45 shake, the figure's 250 ms wound overlay, and an unused `world_overlay.flash_hit`) are too weak to notice. **Opus** for the flash's cut. |
| C9 | Controller cursor speed | A Cursor speed slider under Controls, 50-200 %, default today's speed. Today the right stick places the cursor at a fraction of the view and glides it there; the slider scales the glide. |

## Order

- Lane **Bosses** (B1-B5, B7) can run beside the Wyrm and Rider lane: it stays out of the forms, `sources.gd` and `movement.gd`.
- Lane **Colony** (C1-C9) runs after the Wyrm and Rider lane merges, because C5 shares Sacrifice's input and C1 touches the birth gods' Perks.
- Opus draws B4's daze and bleed, B6, B8, C7 and C8 while the lanes run, and reviews each lane in the game before it merges.
