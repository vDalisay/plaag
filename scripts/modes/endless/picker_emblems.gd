## What the Perk picker prints: an emblem per Perk composed from PickerCuts, a
## short line without numbers, and cut lettering, all built as SVG and
## rasterised for the screen. A Perk without an entry gets its archetype's
## emblem and the first sentence of its text, so a new Perk never breaks.
extends RefCounted

const PrintBudget := preload("res://scripts/modes/endless/print_budget.gd")
const PickerCuts := preload("res://scripts/modes/endless/picker_cuts.gd")
const RunClock := preload("res://scripts/game/run_clock.gd")
const BLOCK := Vector2(264, 430)
## Room round a leaf for its rim (units).
const PAD := 10.0
const LEAF_BOX := Rect2(-10, -10, 284, 450)
const WINDOW := Vector2(132, 136)
const WINDOW_SCALE := 2.3
const FONT_SIZE := 64

const INK := Woodcut.INK
const BONE := Woodcut.BONE
const RED := Woodcut.RED
## Rubric red lifted so thin lettering reads on ink.
const RED_LIT := "#c4432f"

## A Perk's colour is its Ring (ADR 0016): grey for the Colony, then green, blue,
## purple and the legendary gold of an Abomination. The same muted paper values
## as the rarity block, so a Ring reads by hue and never by brightness.
const RING_PAPER := ["#bcbab2", "#97b184", "#92aac4", "#b29ece", "#deb058"]

## id -> [motif, x, y, scale, rotation, flipped]... in the window's 100 units.
const EMBLEMS := {
	"move_scurry": [["move_scurry", 50, 50, 1.0]],
	"move_burrow": [["move_burrow", 50, 50, 1.0]],
	"move_rooftop": [["move_rooftop", 50, 50, 1.0]],
	"move_swing": [["move_swing", 50, 50, 1.0]],
	"move_swap": [["move_swap", 50, 50, 1.0]],
	"move_leap": [["move_leap", 50, 50, 1.0]],
	"cannibal": [["maw", 42, 43, 0.85], ["pup", 76, 73, 0.49]],
	"pounce": [["speed", 26, 28, 0.46, -28], ["rat_run", 55, 40, 0.75, 25], ["cracked", 68, 82, 0.48]],
	"belly": [["ribs", 50, 44, 0.89], ["pup", 49, 62, 0.44]],
	"haunch": [["rat_rear", 42, 49, 0.8], ["claw_marks", 73, 68, 0.49, -40]],
	"bellow": [["rat_head", 32, 50, 0.7], ["burst", 78, 44, 0.52]],
	"blubber": [["sovereign", 47, 49, 0.94], ["burst", 84, 81, 0.30]],
	"table": [["corpse", 50, 72, 0.96], ["rat_head", 42, 38, 0.7], ["crown", 46, 8, 0.3, -10]],
	"retch": [["rat_head", 29, 32, 0.61], ["pup", 56, 60, 0.4, 42], ["bone", 82, 80, 0.34]],
	"bell": [["bell", 50, 49, 0.84]],
	"champions_sword": [["greatsword", 50, 50, 1.0]],
	"bile": [["cloud", 50, 28, 0.8], ["drop", 50, 73, 0.44], ["drop", 27, 68, 0.22], ["drop", 73, 71, 0.27]],
	"birth": [["pup", 50, 29, 0.67, -10], ["pup", 33, 62, 0.56, 13, true], ["pup", 65, 73, 0.53, -8]],
	"breaker": [["cross", 50, 50, 0.9], ["claw_marks", 50, 42, 0.62, 14]],
	"breath": [["lungs", 50, 50, 0.94]],
	"brood": [["burrow", 50, 43, 0.84], ["pup", 28, 80, 0.36], ["pup", 53, 72, 0.4], ["pup", 77, 82, 0.36, 0, true]],
	"bubo": [["bubo", 50, 47, 0.98]],
	"carrion": [["corpse", 50, 68, 0.91, -7], ["pup", 51, 34, 0.76, 11, true]],
	"chain": [["fork", 50, 50, 0.98]],
	"choice": [["hand4", 50, 50, 0.86]],
	"cloud": [["house", 50, 62, 0.74], ["cloud", 50, 24, 0.8]],
	"contagion": [["person", 65, 41, 0.67, 5], ["person", 37, 56, 0.71, -8], ["bubo", 51, 58, 0.26]],
	"corpse": [["corpse", 48, 76, 0.86], ["rat_rear", 50, 41, 0.72]],
	"crown": [["rat_face", 50, 61, 0.78], ["crown", 50, 20, 0.5]],
	"death": [["scythe", 62, 48, 0.96], ["hood", 40, 60, 0.62]],
	"fang": [["cross", 27, 57, 0.76], ["fang", 62, 50, 0.92]],
	"feeding": [["rat_top", 32, 29, 0.52, 141], ["rat_top", 73, 25, 0.51, 210], ["corpse", 49, 50, 0.96, -4], ["rat_top", 43, 82, 0.48, 12], ["rat_top", 73, 78, 0.42, -31]],
	"flung": [["speed", 25, 29, 0.51, -36], ["corpse", 49, 46, 1, -39], ["burst", 77, 77, 0.42]],
	"fleas": [["flea", 48, 50, 0.96]],
	"foul": [["wisp", 50, 34, 0.86], ["flea", 52, 72, 0.5]],
	"frenzy": [["maw", 50, 50, 0.96]],
	"red_heels": [["wet_heel", 52, 49, 0.9]],
	"fuse": [["powder", 60, 40, 0.8], ["pup", 33, 74, 0.54]],
	"glass": [["cracked", 50, 50, 0.94]],
	"gnaw": [["incisors", 50, 50, 0.86]],
	"gorge": [["rat_head", 42, 46, 0.8], ["bone", 78, 74, 0.44, -30]],
	"second_helping": [["second_bowl", 48, 52, 0.86]],
	"hardy": [["pelt", 50, 50, 0.96]],
	"heart": [["heart", 50, 50, 0.92]],
	"heavy": [["cradle", 50, 30, 0.72], ["pup", 44, 26, 0.3], ["weight", 50, 76, 0.5]],
	"heel": [["heelbone", 50, 50, 0.84]],
	"clear_street": [["empty_street", 50, 50, 0.86]],
	"hollow": [["fang", 70, 47, 0.8], ["fang", 30, 47, 0.8, 0, true]],
	"ink": [["ring", 50, 72, 0.7], ["drop", 50, 44, 0.74]],
	"itch": [["flea", 30, 32, 0.54], ["flea", 70, 42, 0.54, 0, true], ["flea", 42, 74, 0.56]],
	"king": [["rat_top", 50, 24, 0.5, 0], ["rat_top", 75, 38, 0.5, 60], ["rat_top", 74, 66, 0.5, 120], ["rat_top", 50, 78, 0.5, 180], ["rat_top", 26, 66, 0.5, 240], ["rat_top", 25, 38, 0.5, 300], ["crown", 50, 51, 0.3]],
	"knot": [["rat_top", 50, 22, 0.56, 0], ["rat_top", 74, 64, 0.56, 120], ["rat_top", 26, 64, 0.56, 240], ["crown", 50, 48, 0.26]],
	"lash": [["flail", 46, 52, 0.98]],
	"litters": [["rat_run", 50, 36, 0.86, 5], ["pup", 29, 66, 0.4, -5], ["pup", 51, 79, 0.37], ["pup", 72, 66, 0.4, 9]],
	"long_teeth": [["rat_face", 50, 46, 0.92]],
	"magnet": [["lure", 48, 50, 0.96]],
	"march": [["young", 50, 52, 0.92]],
	"maturing": [["pup", 44, 44, 0.88, 16], ["scrap", 68, 71, 0.48, -12]],
	"pup_table": [["milk_teeth", 50, 49, 0.86, -7]],
	"miasma": [["cloud", 50, 58, 0.98], ["skull", 50, 40, 0.46]],
	"milk": [["pup", 50, 32, 0.73, -7], ["incisors", 50, 74, 0.43]],
	"mortar": [["grave_young", 50, 52, 0.9]],
	"pox": [["sores", 50, 50, 0.9]],
	"lancet": [["lancet", 50, 50, 0.9]],
	"fire": [["dancefire", 50, 50, 0.92]],
	"carts": [["cart", 48, 52, 0.86]],
	"quarantine": [["house", 50, 54, 0.9], ["redcross", 50, 66, 0.5]],
	"nose": [["snout", 50, 50, 0.9]],
	"overbite": [["overbite", 50, 50, 0.94]],
	"reach": [["pawhand", 50, 54, 0.94]],
	"cow": [["caffa_dead", 50, 50, 0.96]],
	"deep": [["tentacle", 52, 36, 0.86], ["tentacle", 22, 48, 0.46, -14, true], ["wellhead", 50, 78, 0.62]],
	"star": [["comet", 50, 50, 1.02]],
	"locusts": [["locust", 52, 56, 0.72, 12], ["locust", 20, 22, 0.34, -30], ["locust", 84, 24, 0.36, 40], ["locust", 18, 82, 0.3, -60], ["locust", 88, 84, 0.28, 100]],
	"vitus": [["dancers", 50, 54, 0.94]],
	"hunt": [["huntsman", 56, 42, 0.66], ["hound", 46, 80, 0.62]],
	"piper": [["fiddle", 34, 41, 0.78], ["person", 77, 42, 0.38, -7, true], ["person", 66, 68, 0.5, 5, true], ["person", 36, 72, 0.51, -7, true]],
	"red": [["drop", 50, 31, 0.58], ["pup", 31, 69, 0.5, -15], ["pup", 69, 71, 0.5, 18, true]],
	"regen": [["wisp", 50, 32, 0.88], ["heart", 52, 72, 0.48]],
	"relic": [["pilgrim", 50, 50, 0.88]],
	"press": [["speed", 22, 30, 0.5], ["rat_run", 46, 22, 0.5], ["rat_run", 58, 50, 0.62], ["rat_run", 46, 80, 0.5]],
	"muster": [["burrow", 50, 34, 0.6], ["rat_top", 24, 76, 0.42, 180], ["rat_top", 50, 80, 0.42, 180], ["rat_top", 76, 76, 0.42, 180]],
	"numbers": [["rat_face", 50, 30, 0.44], ["rat_face", 26, 64, 0.44], ["rat_face", 74, 64, 0.44], ["rat_face", 50, 80, 0.4]],
	"shoulder": [["rat_top", 20, 50, 0.6], ["rat_top", 50, 46, 0.66], ["rat_top", 80, 50, 0.6]],
	"foundations": [["house", 50, 42, 0.86], ["incisors", 50, 84, 0.46]],
	"rend": [["claw_marks", 50, 50, 0.86]],
	"rib": [["ribs", 50, 50, 0.86], ["heart", 50, 54, 0.24]],
	"rot": [["milk", 50, 40, 0.8], ["skull", 50, 84, 0.26]],
	"rosary": [["chain", 46, 50, 0.9], ["cross", 78, 78, 0.36]],
	"runner": [["speed", 36, 46, 0.9], ["powder", 20, 30, 0.36, -70], ["pup", 60, 56, 0.76]],
	"runt": [["moon", 67, 30, 0.5], ["pup", 44, 72, 0.5]],
	"shard": [["shard", 50, 50, 0.94]],
	"shelter": [["rat_top", 50, 20, 0.44, 90], ["rat_top", 79, 36, 0.44, 150], ["rat_top", 78, 68, 0.44, 210], ["rat_top", 50, 82, 0.44, 270], ["rat_top", 22, 68, 0.44, 330], ["rat_top", 21, 36, 0.44, 30], ["pup", 50, 52, 0.42]],
	"sinew": [["sinew", 48, 50, 0.9]],
	"skin": [["shield", 50, 50, 0.9], ["rat_face", 50, 46, 0.46]],
	"swift": [["speed", 30, 50, 0.9], ["rat_run", 54, 50, 0.94]],
	"long_stride": [["long_leap", 50, 52, 0.84]],
	"tally": [["claw_marks", 50, 46, 0.8], ["skull", 50, 84, 0.3]],
	"teeth": [["rat_head", 34, 28, 0.5], ["rat_head", 60, 48, 0.54], ["rat_head", 40, 73, 0.54]],
	"thick": [["pelt", 50, 48, 0.98], ["pup", 50, 54, 0.56]],
	"tithe": [["tithe", 50, 50, 0.88]],
	"touch": [["corpse", 50, 77, 0.8], ["rat_run", 50, 42, 0.86]],
	"trail": [["footprints", 50, 50, 0.96]],
	"vapour": [["shroudman", 50, 44, 0.84], ["cloud", 50, 82, 0.74]],
	"wake": [["wave_tide", 48, 50, 0.96]],
	"wave": [["ring", 50, 50, 1.0], ["rat_top", 50, 50, 0.56]],
	"wisp": [["wisp", 50, 50, 0.96]],
	"crow_call": [["crow_stoop", 52, 54, 0.92]],
	"crow_wings": [["crow_roofs", 50, 50, 1.0]],
	"crow_peck": [["crow_peck", 46, 50, 0.92]],
	"crow_feast": [["corpse", 50, 78, 0.80], ["crow_tear", 52, 40, 0.80]],
	# The Breeds (breeds.gd): each its own rat, doing its one thing.
	"bloaters": [["bubo", 56, 56, 0.9], ["rat_head", 20, 38, 0.48], ["burst", 84, 20, 0.32]],
	"plague_bearers": [["cloud", 30, 34, 0.62], ["rat_run", 60, 62, 0.8]],
	"sewer_brutes": [["rat_rear", 60, 43, 0.77], ["person", 30, 71, 0.43, -53]],
	# The sworn Abominations' own cards (ADR 0016): the Bone Wyrm's and the Pale Rider's Rings, and every legendary.
	"wyrm": [["wyrm_skull", 50, 52, 0.84]],
	"wyrm_egg": [["wyrm_egg", 50, 52, 0.94]],
	"wyrm_hoard": [["ribs", 50, 48, 0.94], ["rat_top", 41, 40, 0.3, 24], ["rat_top", 60, 58, 0.3, -36], ["rat_top", 44, 72, 0.26, 70]],
	"wyrm_embers": [["burning_ground", 50, 54, 0.94]],
	"wyrm_pyre": [["ribs", 50, 40, 0.8], ["burning_ground", 50, 72, 0.78], ["rat_rear", 82, 16, 0.3, 160]],
	"wyrm_brimstone": [["fire_fan", 58, 52, 0.94], ["wyrm_skull", 20, 46, 0.48]],
	"manifest_wyrm": [["ribs", 66, 64, 0.7, -64], ["wyrm_skull", 38, 36, 0.64]],
	"rider": [["pale_horse", 52, 54, 0.88]],
	"hell_follows": [["hellmouth", 34, 66, 0.66], ["pale_horse", 68, 36, 0.6]],
	"rider_sickle": [["sickle", 50, 50, 0.96]],
	"manifest_rider": [["sickle", 62, 38, 0.8, 15], ["pale_horse", 44, 60, 0.8]],
	"manifest_rat_wheel": [["wheel", 50, 50, 0.92], ["rat_top", 50, 11, 0.28, 90], ["rat_top", 89, 50, 0.28, 180], ["rat_top", 50, 89, 0.28, 270], ["rat_top", 11, 50, 0.28, 0]],
	"manifest_great_crow": [["great_crow", 50, 50, 1]],
	"manifest_great_bubo": [["bladderman", 50, 52, 0.96]],
	"manifest_maw": [["sovereign", 50, 56, 0.94], ["crown", 50, 10, 0.3]],
	"manifest_tide": [["wave_tide", 50, 58, 0.88], ["rat_run", 26, 18, 0.4, -16], ["rat_run", 60, 12, 0.32, -8]],
	"manifest_drowned": [["godeye", 50, 32, 0.72], ["tentacle", 22, 70, 0.56, 0, true], ["tentacle", 78, 70, 0.56], ["blackwater", 50, 94, 1]],
	"manifest_danse": [["mother", 50, 52, 1]],
	"manifest_rat_king": [["rat_head", 20, 66, 0.5], ["rat_head", 80, 66, 0.5, 0, true], ["rat_face", 50, 62, 0.66], ["crown", 50, 18, 0.46]],
	"giants_table": [["corpse", 50, 80, 0.86], ["rat_rear", 50, 40, 0.86], ["crown", 70, 6, 0.22, 14]],
	# Renouncing a Patron at a Rat Altar (site_offers.gd): the god under its broken chain, burning.
	"renounce_rat_wheel": [["burning_ground", 50, 96, 0.56], ["wheel", 50, 60, 0.62], ["snapped_chain", 50, 24, 0.82]],
	"renounce_great_crow": [["burning_ground", 50, 96, 0.56], ["great_crow", 50, 60, 0.66], ["snapped_chain", 50, 24, 0.82]],
	"renounce_great_bubo": [["burning_ground", 50, 96, 0.56], ["bladderman", 50, 60, 0.62], ["snapped_chain", 50, 24, 0.82]],
	"renounce_maw": [["burning_ground", 50, 96, 0.56], ["sovereign", 50, 60, 0.62], ["snapped_chain", 50, 24, 0.82]],
	"renounce_tide": [["burning_ground", 50, 96, 0.56], ["wave_tide", 50, 60, 0.62], ["snapped_chain", 50, 24, 0.82]],
	"renounce_drowned": [["burning_ground", 50, 96, 0.56], ["godeye", 50, 60, 0.6], ["snapped_chain", 50, 24, 0.82]],
	"renounce_danse": [["burning_ground", 50, 96, 0.56], ["mother", 50, 60, 0.64], ["snapped_chain", 50, 24, 0.82]],
	"renounce_rat_king": [["burning_ground", 50, 96, 0.56], ["rat_face", 50, 60, 0.56], ["snapped_chain", 50, 24, 0.82]],
	"renounce_wyrm": [["burning_ground", 50, 96, 0.56], ["wyrm_skull", 50, 60, 0.6], ["snapped_chain", 50, 24, 0.82]],
	"renounce_rider": [["burning_ground", 50, 96, 0.56], ["pale_horse", 50, 60, 0.6], ["snapped_chain", 50, 24, 0.82]],
	"runners": [["speed", 16, 29, 0.42], ["rat_run", 48, 34, 0.76, 15], ["person", 66, 66, 0.46, 43]],
}
const BY_ARCHETYPE := {
	"Glutton": [["sovereign", 50, 50, 1.0]],
	"Brood": [["pup", 50, 50, 0.86]],
	"Contagion": [["cloud", 50, 50, 0.96]],
	"Carrion": [["skull", 50, 50, 0.84]],
	"Frenzy": [["incisors", 50, 50, 0.84]],
	"General": [["rat_rear", 48, 50, 0.9]],
}

## The line under a title: what it does, no numbers.
const SHORT := {
	"wyrm": "A skull follows and breathes hellfire.",
	"wyrm_hoard": "Adults held feed the fire.",
	"wyrm_embers": "Hellfire burns on the ground.",
	"wyrm_pyre": "The Wyrm takes fallen Adults.",
	"wyrm_brimstone": "Hellfire sweeps a wider arc.",
	"rider": "Death guards you or rides on Surge.",
	"hell_follows": "His dead come back as Pups.",
	"rider_sickle": "The sickle cuts a wider line.",
	"upgrade_runner": "A kill sends more Pups charging.",
	"cannibal": "Eat your own and grow.",
	"champions_sword": "Surge drags a burning cut.",
	"pounce": "Replaces Movement. Leap every 3 s.",
	"belly": "Every meal mends you.",
	"haunch": "Sweep the Crowd aside.",
	"bellow": "Knock down all below a Knight.",
	"retch": "Bring supper back up.",
	"blubber": "Blows sink in.",
	"table": "Bodies fatten you.",
	"bell": "Death bursts grow wider.", "bile": "Miasma sickens more.", "birth": "Pups with every Blight.",
	"breaker": "Bites defy Cleanse.", "breath": "Miasma pulses faster.", "brood": "Pups, without end.",
	"bubo": "The dead burst.", "carrion": "The dead bear Pups.", "chain": "Bites leap to a second.",
	"choice": "One more leaf each Blight.", "cloud": "Fallen houses breathe plague.", "contagion": "The sick infect the well.",
	"corpse": "A finished Corpse bursts.", "crown": "More Adults, harder Bites.", "death": "Plague falls on all around.",
	"fang": "Far harder Bites.", "feeding": "The Colony Feeds itself.", "fleas": "Fleas Bite for you.", "flung": "The thrown dead strike too.", "knot": "Births feed giants twice.",
	"deep": "Limbs drag people under.", "star": "A comet falls. Unaimed.", "locusts": "A cloud eats all.", "vitus": "They dance till they drop.", "hunt": "The Hunt takes a street.",
	"cow": "The plague-dead fall. Unaimed.", "piper": "Half again the Crowd.", "rosary": "The Chain holds longer.", "tally": "Each Chain tier fires all.",
	"foul": "Fleas jump farther.", "frenzy": "A Corpse quickens Bites.", "fuse": "Pups now, grown sooner.",
	"glass": "Triple blows. One health.", "gnaw": "Bites land sooner.", "gorge": "Feed faster.",
	"crow_call": "1, 2, then 4 crows. Each dives every 2 s.", "crow_wings": "Crows carry plague from roof to roof.",
	"crow_peck": "Crows peck eyes and drop weapons.", "crow_feast": "Crows strip Corpses into Blight.",
	"hardy": "Adults take another hit.", "heart": "More health, and healed.", "heavy": "Pups pour out. You slow.",
	"heel": "Faster, with new Adults.", "hollow": "Savage Bites. You break easily.", "ink": "Blight fills faster.",
	"itch": "Fleas Bite more often.", "king": "Bites double near you.", "lash": "A braid of rats sweeps round.",
	"litters": "Each Feed births a Pup.", "long_teeth": "Bites reach farther.", "magnet": "Scraps fly to you.",
	"march": "One of her young takes root and lashes.", "maturing": "Pups Mature sooner.", "miasma": "The air around you sickens.",
	"milk": "Pups Bite too.", "mortar": "Graves open under the Crowd.", "nose": "Scraps drift closer.",
	"overbite": "Bites repeat.", "reach": "Surge reaches farther.", "red": "Feed births a litter.",
	"regen": "You heal, slowly.", "relic": "Landmarks strengthen blows.", "rend": "Harder Bites.",
	"press": "A rank of your rats rushes ahead.", "muster": "Pups now, and more each Blight.", "numbers": "More rats, stronger blows.", "shoulder": "More rats, quicker blows.",
	"foundations": "Dead houses fall. Walk across.",
	"rib": "Double blows. Rerolls cost flesh.", "rot": "Deaths bear Pups, slow to grow.", "runner": "Pups charge down the street.",
	"runt": "Wounds strengthen blows.", "shard": "Bites jump onward.", "shelter": "Adults shield the Pups.",
	"sinew": "Bites reach far.", "skin": "A great deal of health.", "swift": "You run faster.",
	"teeth": "Biting raises Adults.", "thick": "Hardier Pups, born in plague.", "tithe": "Bones strengthen blows.",
	"touch": "Feed without stopping.", "trail": "Adults leave plague behind.", "vapour": "Miasma reaches farther.",
	"pox": "The sick leave sores that burst.", "lancet": "Some Bites spray plague.", "fire": "The sick dance, and burn.",
	"carts": "Carts gather the dead, and tip.", "quarantine": "A boarded house breaks open.",
	"wake": "Surge leaves a spreading wake.", "wave": "Surge strikes all around.", "wisp": "Your breath sickens.",
	"bloaters": "Swollen rats that burst.", "plague_bearers": "Their Bites leave plague.",
	"sewer_brutes": "Great rats knock people down.", "runners": "Fast rats drag people down.",
}

static var _stamps := {}
static var _glyphs := {}
static var _warmed := {}
static var _warm_task := -1
static var _title_font: Font


static func recipe(perk: PerkDef) -> Array:
	# A Perk cut for itself prints its own; the rest borrow (sources.gd, movement.gd).
	# A card that changes in a Run (the Wyrm's Egg, sources.gd) names its print.
	var block: String = perk.get_meta("emblem", perk.id if EMBLEMS.has(perk.id) else perk.get_meta("existing_emblem", perk.id))
	if EMBLEMS.has(block):
		return EMBLEMS[block]
	return BY_ARCHETYPE.get(perk.archetype, BY_ARCHETYPE["General"])


static func short_text(perk: PerkDef) -> String:
	if perk.id == "wyrm" and perk.max_stacks == 1:
		return "Hatches after 500 kills."
	if perk.ring == 4:
		return "Manifest for this Run."
	if perk.id == "giants_table":
		return "Feed Giants from 200 followers."
	if perk.id == "upgrade_crow_call":
		return "Choose four bombers or eight divers."
	if SHORT.has(perk.id):
		return SHORT[perk.id]
	return perk.text.get_slice(". ", 0).trim_suffix(".") + "."


## The emblem as SVG groups. `ink` and `ground` swap for an inverted print.
static func figure(items: Array, at: Vector2, scale: float, ink := INK, ground := BONE, red := RED) -> String:
	var s := PackedStringArray()
	var fill := {"g": ground, "k": ink, "b": ground, "r": red}
	for e: Array in items:
		if not PickerCuts.MOTIFS.has(e[0]):
			continue
		var rot: float = e[4] if e.size() > 4 else 0.0
		var flip: bool = e[5] if e.size() > 5 else false
		var k: float = e[3] * scale
		var o := at + (Vector2(e[1], e[2]) - Vector2(50, 50)) * scale
		s.append('<g transform="translate(%.2f %.2f) rotate(%.1f) scale(%.4f %.4f) translate(-50 -50)">' % [o.x, o.y, rot, -k if flip else k, k])
		for l: Array in PickerCuts.MOTIFS[e[0]]:
			s.append('<path fill="%s" fill-rule="evenodd" d="%s"/>' % [fill[l[0]], l[1]])
		s.append("</g>")
	return "".join(s)


static func svg(box: Rect2, body: String) -> String:
	return '<svg xmlns="http://www.w3.org/2000/svg" width="%.2f" height="%.2f" viewBox="%.2f %.2f %.2f %.2f">%s</svg>' % [
		box.size.x, box.size.y, box.position.x, box.position.y, box.size.x, box.size.y, body]


## Safe off the main thread.
static func image(source: String, px: float) -> Image:
	var img := Image.new()
	if img.load_svg_from_string(source, px) != OK:
		return Image.create_empty(4, 4, true, Image.FORMAT_RGBA8)
	img.fix_alpha_edges()
	img.generate_mipmaps()
	return img


static func raster(box: Rect2, body: String, px: float) -> ImageTexture:
	return ImageTexture.create_from_image(image(svg(box, body), px))


## A motif on its own, cached. Its box runs from -15 to 115. `dim` prints it as a
## half-seen body in the dark of the heap.
static func stamp(motif: String, px: float, dim := 0) -> Texture2D:
	var key := _stamp_key(motif, px, dim)
	if not _stamps.has(key):
		_stamps[key] = ImageTexture.create_from_image(_stamp_image(motif, px, dim))
	return _stamps[key]


static func _stamp_key(motif: String, px: float, dim: int) -> String:
	return "%s@%.1f#%d" % [motif, snappedf(maxf(0.2, px), 0.2), dim]


static func _stamp_image(motif: String, px: float, dim: int) -> Image:
	var bone: String = [BONE, "#a8977a", "#4a3e33", "#2b241f"][dim]
	var fill := {"g": bone, "k": INK, "b": bone, "r": RED if dim < 2 else INK}
	var s := PackedStringArray()
	for l: Array in PickerCuts.MOTIFS[motif]:
		var extra := ' stroke="%s" stroke-width="1.3" stroke-linejoin="round"' % bone if l[0] == "g" else ""
		s.append('<path fill="%s"%s fill-rule="evenodd" d="%s"/>' % [fill[l[0]], extra, l[1]])
	return image(svg(Rect2(-15, -15, 130, 130), "".join(s)), snappedf(maxf(0.2, px), 0.2))


## Cuts `wanted` ([motif, px, dim] each) off the main thread, and the alphabet on it.
static func warm(wanted: Array) -> void:
	if _warm_task >= 0 or not _warmed.is_empty():
		return
	var jobs := {}
	for w: Array in wanted:
		var key := _stamp_key(w[0], w[1], w[2])
		if not _stamps.has(key):
			jobs[key] = w
	for f in 2:
		if not _stamps.has("glory%d" % f):
			jobs["glory%d" % f] = ["", f, 0]
	for font: Font in [title_font(), UiKit.body_font()]:
		for c in range(32, 127):
			_glyph(font, char(c))
	if not jobs.is_empty():
		_warm_task = WorkerThreadPool.add_task(_cut_all.bind(jobs))


static func _cut_all(jobs: Dictionary) -> void:
	for key: String in jobs:
		var w: Array = jobs[key]
		_warmed[key] = _stamp_image(w[0], w[1], w[2]) if w[0] != "" else _glory_image(w[1])


## Takes over what `warm` has cut, waiting for it if `wait`.
static func take_warm(wait: bool) -> void:
	if _warm_task < 0 and _warmed.is_empty():
		return
	if not wait and not PrintBudget.available():
		return
	if _warm_task >= 0:
		if not wait and not RunClock.task_done(_warm_task):
			return
		WorkerThreadPool.wait_for_task_completion(_warm_task)
		_warm_task = -1
	for key: String in _warmed.keys():
		_stamps[key] = ImageTexture.create_from_image(_warmed[key])
		_warmed.erase(key)
		if not wait:
			break


# ------------------------------------------------------------------ lettering
static func title_font() -> Font:
	if _title_font == null:
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["Palatino Linotype", "Book Antiqua", "Georgia", "serif"])
		f.font_weight = 700
		_title_font = f
	return _title_font


## One glyph at FONT_SIZE as [advance, contours]: each contour faceted for the
## knife, and again finer.
static func _glyph(font: Font, ch: String) -> Array:
	var alphabet: Dictionary = _glyphs.get_or_add(font, {})
	if not alphabet.has(ch):
		var ts := TextServerManager.get_primary_interface()
		var out := []
		var rids := font.get_rids()
		if not rids.is_empty():
			var index := ts.font_get_glyph_index(rids[0], FONT_SIZE, ch.unicode_at(0), 0)
			var data := ts.font_get_glyph_contours(rids[0], FONT_SIZE, index)
			var from := 0
			if data.has("contours"):
				for last: int in data["contours"]:
					var points := Array(data["points"]).slice(from, last + 1)
					out.append([_flatten(points, 2), _flatten(points, 4)])
					from = last + 1
		alphabet[ch] = [font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x, out]
	return alphabet[ch]


static func text_width(font: Font, text: String, size: float, tracking := 0.0) -> float:
	var w := 0.0
	for ch in text:
		w += float(_glyph(font, ch)[0]) * size / FONT_SIZE + tracking
	return maxf(0.0, w - tracking)


## Lettering as a path with its baseline's left end at `at`. `cut` facets the
## curves and lets the knife slip, as in the HUD's numerals.
static func text_path(font: Font, text: String, at: Vector2, size: float, tracking := 0.0, cut := false) -> String:
	var s := PackedStringArray()
	var k := size / FONT_SIZE
	var x := at.x
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(text)
	for ch in text:
		var g := _glyph(font, ch)
		for contour: Array in g[1]:
			var pts: PackedVector2Array = contour[0 if cut else 1]
			var first := true
			for p: Vector2 in pts:
				var q := Vector2(x, at.y) + p * k
				if cut:
					q += Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * size * 0.011
				s.append("%s%.2f %.2f" % ["M" if first else "L", q.x, q.y])
				first = false
			s.append("Z")
		x += float(g[0]) * k + tracking
	return "".join(s)


## Quadratic (TrueType) and cubic outlines to points.
static func _flatten(c: Array, steps: int) -> PackedVector2Array:
	var pts: Array[Vector2] = []
	var tags: Array[int] = []
	for p: Vector3 in c:
		pts.append(Vector2(p.x, p.y))
		tags.append(int(p.z))
	var n := pts.size()
	var out := PackedVector2Array()
	if n < 3:
		return out
	var full: Array[Vector2] = []
	var kind: Array[int] = []
	for i in n:
		full.append(pts[i])
		kind.append(tags[i])
		var j := (i + 1) % n
		if tags[i] == TextServer.CONTOUR_CURVE_TAG_OFF_CONIC and tags[j] == TextServer.CONTOUR_CURVE_TAG_OFF_CONIC:
			full.append((pts[i] + pts[j]) * 0.5)
			kind.append(TextServer.CONTOUR_CURVE_TAG_ON)
	var start := kind.find(TextServer.CONTOUR_CURVE_TAG_ON)
	if start < 0:
		return out
	var m := full.size()
	var i := 0
	while i < m:
		var a := full[(start + i) % m]
		var b := full[(start + i + 1) % m]
		match kind[(start + i + 1) % m]:
			TextServer.CONTOUR_CURVE_TAG_ON:
				out.append(a)
				i += 1
			TextServer.CONTOUR_CURVE_TAG_OFF_CONIC:
				var d := full[(start + i + 2) % m]
				for q in steps:
					var t := float(q) / steps
					out.append(a.lerp(b, t).lerp(b.lerp(d, t), t))
				i += 2
			_:
				var d := full[(start + i + 2) % m]
				var e := full[(start + i + 3) % m]
				for q in steps + 1:
					out.append(a.bezier_interpolate(b, d, e, float(q) / (steps + 1)))
				i += 3
	return out


## Breaks `text` into at most `lines` balanced lines no wider than `width`.
static func break_lines(font: Font, text: String, size: float, width: float, lines: int) -> PackedStringArray:
	if text_width(font, text, size) <= width or not " " in text:
		return PackedStringArray([text])
	var words := text.split(" ")
	var best := PackedStringArray([text])
	if lines == 2:
		var low := INF
		for i in range(1, words.size()):
			var a := " ".join(words.slice(0, i))
			var b := " ".join(words.slice(i))
			var w := maxf(text_width(font, a, size), text_width(font, b, size))
			if w < low:
				low = w
				best = PackedStringArray([a, b])
	return best


# ------------------------------------------------------------------ a leaf
## Everything a leaf prints. `info`: perk, have, partner (or null), partner_have,
## partner_need, need, awakens (title or ""), seed. `proof` pulls the black block
## alone, before the second, red one.
static func leaf_svg(info: Dictionary, proof := false) -> String:
	var perk: PerkDef = info.perk
	var cursed := perk.cursed
	var field := RED if cursed else INK
	var paper: String = BONE if proof else RING_PAPER[0 if info.get("asleep", false) else perk.ring]
	var ground := INK if cursed else BONE
	var ink := BONE if cursed else INK
	var red := RED
	var tick := INK if cursed else RED_LIT
	if proof:
		red = ground
		tick = BONE
		if cursed:
			field = INK
	var block: String = PickerCuts.TORN if cursed else PickerCuts.BLOCKS[posmod(hash(perk.id), PickerCuts.BLOCKS.size())]
	var frame: Array = PickerCuts.FRAMES.get(perk.archetype, PickerCuts.FRAMES["General"])
	var s := PackedStringArray()
	s.append('<path d="%s" fill="%s" stroke="%s" stroke-width="5.6" stroke-linejoin="round"/>' % [block, paper, paper])
	s.append('<path d="%s" fill="%s"/>' % [block, field])
	s.append('<path d="%s" fill="%s" fill-rule="evenodd"/>' % [frame[1], BONE])
	s.append('<clipPath id="w"><path d="%s"/></clipPath>' % frame[0])
	if cursed:
		s.append('<path d="%s" fill="%s" stroke="%s" stroke-width="5" stroke-linejoin="round"/>' % [frame[0], BONE, BONE])
	s.append('<path d="%s" fill="%s"/>' % [frame[0], ground])
	s.append('<g clip-path="url(#w)">')
	if perk.rare:
		# The second block: glory in red behind the figure.
		s.append('<g transform="translate(%.1f %.1f) scale(3.9) translate(-50 -50)"><path d="%s" fill="%s"/></g>' % [WINDOW.x, WINDOW.y, PickerCuts.GLORY[0], red])
	s.append(figure(recipe(perk), WINDOW, WINDOW_SCALE, ink, ground, red))
	s.append("</g>")
	if perk.rare and not cursed:
		s.append('<path transform="translate(132 215) scale(0.957 0.965) translate(-132 -215)" d="%s" fill="none" stroke="%s" stroke-width="2.6"/>' % [block, red if not proof else field])
	s.append(_tab(info, paper))
	var words := _lettering(perk, info)
	s.append(words[0])
	var caption: String = info.get("caption", "")
	var y := clampf(float(words[1]) + 31.0, 366.0, 376.0)
	if not caption.is_empty():
		# Print the quote on the leaf so it rises with focus and never sits on
		# the lower border. Leave 40 units each side for the rats’ noses.
		y = minf(y, 367.0)
		var font := UiKit.body_font()
		var size := minf(19.0, 19.0 * 184.0 / maxf(1.0, text_width(font, caption, 19.0)))
		var x := 132.0 - text_width(font, caption, size) * 0.5
		# Put the red behind the shortfall. Thin red lettering disappears on ink.
		if info.get("shortfall", false):
			s.append('<path d="M20 384 L75 385 131 383 219 385 244 382 240 397 245 412 172 410 108 412 49 410 18 412 24 399 Z" fill="%s"/>' % (INK if cursed else RED))
		s.append('<path d="%s" fill="%s"/>' % [text_path(font, caption, Vector2(x, 405), size), BONE])
	s.append(_marks(info, y, field, tick))
	return svg(LEAF_BOX, "".join(s))


## A torn tab over the upper jaw. The type rides its own leaf through the lift.
static func ring_label(perk: PerkDef) -> String:
	return perk.source + "  ·  " + perk.ring_name() + ("  ·  Cursed" if perk.cursed else "")


static func _tab(info: Dictionary, paper: String) -> String:
	var font := title_font()
	var name: String = info.get("tab", ring_label(info.perk))
	var size := 17.0
	size *= minf(1.0, 214.0 / maxf(1.0, text_width(font, name, size, 0.4)))
	var width := text_width(font, name, size, 0.4)
	var half := width * 0.5 + 13.0
	var band := "M%.1f 6 L129 3 %.1f 6 l-4 10 5 14 L135 31 %.1f 30 l5 -11 Z" % [132.0 - half, 132.0 + half, 132.0 - half]
	var cut := text_path(font, name, Vector2(132.0 - width * 0.5, 23), size, 0.4)
	return '<path d="%s" fill="%s" stroke="%s" stroke-width="2.1"/><path d="%s" fill="%s"/>' % [band, paper, INK, cut, INK]


static func leaf(info: Dictionary, px: float, proof := false) -> ImageTexture:
	return ImageTexture.create_from_image(image(leaf_svg(info, proof), px))


## A leaf for a drop that is not a Perk (a Find, Bones): the same block and window,
## the window left bare for its mark (drawn over it by the caller), its name cut
## and one short line under it.
static func item_leaf_svg(title: String, text: String, seed_value: int) -> String:
	var block: String = PickerCuts.BLOCKS[posmod(seed_value, PickerCuts.BLOCKS.size())]
	var frame: Array = PickerCuts.FRAMES["General"]
	var s := PackedStringArray()
	s.append('<path d="%s" fill="%s" stroke="%s" stroke-width="5.6" stroke-linejoin="round"/>' % [block, BONE, BONE])
	s.append('<path d="%s" fill="%s"/>' % [block, INK])
	s.append('<path d="%s" fill="%s" fill-rule="evenodd"/>' % [frame[1], BONE])
	s.append('<path d="%s" fill="%s"/>' % [frame[0], BONE])
	s.append(_words(title, text, "#d9c9a6")[0])
	return svg(LEAF_BOX, "".join(s))


static func _lettering(perk: PerkDef, info: Dictionary) -> Array:
	var words := _words(perk.title, info.get("summary", short_text(perk)), "#d9c9a6" if not perk.cursed else BONE, info.get("caption", "") != "")
	var banner: String = info.get("banner", info.awakens)
	if banner != "":
		return [String(words[0]) + _banner(banner), words[1]]
	return words


## The name cut in the leaf's lettering and `text` under it in `pale`: [svg, the
## last line's top].
static func _words(title: String, text: String, pale: String, priced := false) -> Array:
	var s := PackedStringArray()
	var font := title_font()
	var size := 29.0
	var lines := PackedStringArray([title])
	var w := text_width(font, title, size)
	if w > 216.0:
		lines = break_lines(font, title, 26.0, 216.0, 2)
		size = 26.0
		for l in lines:
			size = minf(size, 26.0 * 216.0 / maxf(1.0, text_width(font, l, 26.0)))
	var y := 295.0 if lines.size() == 1 else 285.0
	if priced:
		y -= 5.0
		size = minf(size, 24.0 if lines.size() > 1 else 28.0)
	for l in lines:
		var lw := text_width(font, l, size, 0.4)
		s.append('<path d="%s" fill="%s"/>' % [text_path(font, l, Vector2(132 - lw * 0.5, y), size, 0.4, true), BONE])
		y += 21.0 if priced else 25.0
	y += 2.0 if lines.size() > 1 else 4.0
	var body := UiKit.body_font()
	var small := 18.0
	var rows := text.split("\n") if "\n" in text else break_lines(body, text, small, 212.0, 2)
	for r in rows:
		small = minf(small, 18.0 * 212.0 / maxf(1.0, text_width(body, r, 18.0)))
	if lines.size() > 1 and rows.size() > 1:
		small = minf(small, 15.5)
		y -= 4.0
	for r in rows:
		var lw := text_width(body, r, small)
		s.append('<path d="%s" fill="%s"/>' % [text_path(body, r, Vector2(132 - lw * 0.5, y), small), pale])
		y += small + 3.0
	return ["".join(s), y - small - 3.0]


## A special term of this choice: a red strip struck across the window.
static func _banner(title: String) -> String:
	var font := title_font()
	var size := 26.0
	size = minf(size, size * 214.0 / maxf(1.0, text_width(font, title, size, 0.6)))
	var w := text_width(font, title, size, 0.6)
	var band := "M-7 226 L40 220 132 223 220 218 271 224 264 241 270 259 190 262 120 259 40 264 -6 260 1 243Z"
	return '<path d="%s" fill="%s" stroke="%s" stroke-width="4.4" stroke-linejoin="round"/><path d="%s" fill="%s"/><path d="%s" fill="%s"/>' % [
		band, BONE, BONE, band, RED, text_path(font, title, Vector2(132 - w * 0.5, 250), size, 0.6, true), BONE]


## Stacks as cut marks and, with a recipe, the partner's small print: both
## ingredients' marks are cut in bone when held and left open when not.
static func _marks(info: Dictionary, y: float, field: String, tick: String) -> String:
	var s := PackedStringArray()
	var perk: PerkDef = info.perk
	var partner: PerkDef = info.partner
	var total: int = info.need if partner != null else perk.max_stacks
	var have: int = info.have
	var inspecting: bool = bool(info.get("inspect", false))
	var marks := PackedInt32Array()     # 2 held, 1 this pick, 0 open
	var copies := 0 if inspecting else int(info.get("copies", 1))
	var shown := mini(total if total > 0 else have + copies, 8)
	if total != 1 or partner != null:
		for i in shown:
			marks.append(2 if i < have else int(i < have + copies))
	var each := 13.0
	var own := marks.size() * each
	if partner == null:
		s.append(_tally(marks, 132 - own * 0.5, y, field, tick))
		return "".join(s)
	var partner_marks := PackedInt32Array()
	for i in int(info.partner_need):
		partner_marks.append(2 if i < int(info.partner_have) else int(i < int(info.partner_have) + int(info.get("partner_copies", 0))))
	var pw := partner_marks.size() * each
	var disc := 18.0 if info.get("caption", "") != "" else 24.0
	var gap := 30.0
	var width := own + gap + disc * 2 + 10.0 + pw
	var x := 132 - width * 0.5
	s.append(_tally(marks, x, y, field, tick))
	x += own + 3.0
	# The stitch that ties the two together.
	for i in 3:
		s.append('<path d="M%.1f %.1f l5 -1.6 1 2 -5 1.6Z" fill="%s"/>' % [x + i * 8.4, y + 1.0, BONE])
	x += gap - 3.0
	var c := Vector2(x + disc, y)
	var held: bool = int(info.partner_have) >= int(info.partner_need)
	var ring := _ring(c, disc, hash(partner.id))
	s.append('<path d="%s" fill="%s" stroke="%s" stroke-width="2.2" stroke-linejoin="round"/>' % [ring, BONE if held else field, BONE])
	s.append(figure(recipe(partner), c, disc * 0.017, INK if held else BONE, BONE if held else field, RED if held else BONE))
	s.append(_tally(partner_marks, x + disc * 2 + 9.0, y, field, tick))
	return "".join(s)


static func _tally(marks: PackedInt32Array, x: float, y: float, field: String, tick: String) -> String:
	var s := PackedStringArray()
	for i in marks.size():
		var at := Vector2(x + i * 13.0 + 1.0, y)
		var d := "M%.1f %.1f l2 -22 5.6 -2 -1.6 22.8 -2.8 2Z" % [at.x, at.y + 12.0]
		if marks[i] == 2:
			s.append('<path d="%s" fill="%s"/>' % [d, BONE])
		elif marks[i] == 1:
			s.append('<path d="%s" fill="%s" stroke="%s" stroke-width="2.4" stroke-linejoin="round"/><path d="%s" fill="%s"/>' % [d, BONE, BONE, d, tick])
		else:
			s.append('<path d="%s" fill="%s" stroke="%s" stroke-width="1.7" stroke-linejoin="round"/>' % [d, field, BONE])
	return "".join(s)


static func _ring(c: Vector2, r: float, seed_value: int) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var s := PackedStringArray()
	for i in 20:
		var a := TAU * i / 20.0
		var p := c + Vector2(cos(a), sin(a)) * (r + rng.randf_range(-1.0, 0.8))
		s.append("%s%.1f %.1f" % ["M" if i == 0 else "L", p.x, p.y])
	return "".join(s) + "Z"


## The glory behind a leaf that awakens an Evolution.
static func glory(frame: int) -> Texture2D:
	var key := "glory%d" % frame
	if not _stamps.has(key):
		_stamps[key] = ImageTexture.create_from_image(_glory_image(frame))
	return _stamps[key]


static func _glory_image(frame: int) -> Image:
	return image(svg(Rect2(-4, -4, 108, 108), '<path d="%s" fill="%s" stroke="%s" stroke-width="0.7" stroke-linejoin="round"/><path d="%s" fill="%s"/>' % [
		PickerCuts.GLORY[frame], BONE, BONE, PickerCuts.GLORY[frame], RED]), 16.0)


## A line of lettering: [image, box]. Safe off the main thread once primed.
static func line(text: String, size: float, px: float, fill := BONE, cut := true) -> Array:
	var font := title_font() if cut else UiKit.body_font()
	var gap := 0.8 if cut else 0.1
	var w := text_width(font, text, size, gap)
	var box := Rect2(-6, -size - 4, w + 12, size * 1.5 + 8)
	return [image(svg(box, '<path d="%s" fill="%s"/>' % [text_path(font, text, Vector2.ZERO, size, gap, cut), fill]), px), box]


## Fetches every glyph of `text`, so that other threads only read the cache.
static func prime(text: String) -> void:
	for font: Font in [title_font(), UiKit.body_font()]:
		for ch in text:
			_glyph(font, ch)

