extends RefCounted

## The gods in this Run. The other plates stay available to the film tools.
const MAX_FORMS := 3
const OFFERED := {
	"Rat Wheel": "rat_wheel", "Great Crow": "great_crow", "Great Bubo": "great_bubo",
	"Maw King": "maw", "Living Tide": "tide", "Drowned God": "drowned",
	"Black Mother": "danse", "Rat King": "rat_king",
	"Bone Wyrm": "wyrm", "Pale Rider": "rider",
}
const WEAPONS := ["wyrm", "rider", "lash", "mortar", "march", "runner", "pox", "deep", "press", "cannibal", "pounce", "crow_call", "crow_peck"]
const TIDE_TEXT := "The whole Colony rears into a breaking wave. It carries the Crowd, and each kill under its breaking lip births a Pup. The more rats, the greater the wave. Surge throws it."
const GREAT_CROW_TEXT := "The Murder gathers into one Great Crow wheeling over the Lead Rat. It grows with the dead until its wings black the page out. Surge sends it diving down the street, carrying the Crowd along its line."
const FORMS := {
	"rider": ["The Pale Rider", "Death rides on every Surge, twice as fast. The Hellmouth at his heels swallows his whole line."],
	"wyrm": ["The Bone Wyrm", "The Wyrm takes flight and sweeps hellfire where Surge points."],
	"rat_king": ["The Rat King", "The Giants knot their tails into the Rat King. Each birth that feeds them makes him greater. Surge sends him charging."],
	"maw": ["The Maw King", "The Colony feeds one enormous Lead Rat. He leaps, sweeps, bellows and brings his supper back up."],
	"rat_wheel": ["The Rat Wheel", "The flails knot into two rolling wheels. Every Adult adds weight to their Bites."],
	"hellmouth": ["The Hellmouth", "A jaw opens in the street and comes after you. Tongues of rats drag the Crowd in, and every death it feeds on comes back up as charging Pups."],
	"danse": ["The Black Mother", "Her young follow in a herd. The fallen are born among them. Each kill they make births two Pups."],
	"foundry": ["The Bell Foundry", "A swinging bell tolls graves open under the Crowd. Every grave winds it faster."],
	"clock": ["The Ossuary Clock", "Two hands of bone sweep the street. Every twelfth strike deals sixteenfold Infection. Twelve Dark Young then strike around the dial. Their kills widen the remaining blows."],
	"ship": ["The Plague Ship", "A galley sails the streets on a tide of rats, and the Lead Rat has the helm. It rams what stands in its way. Surge is full ahead, and letting go drops the anchor."],
	"great_bubo": ["The Great Bubo", "A mother sore beats under the cobbles. Every beat splits what is ripe, and every burst seeds two more. Boils split the roofs, and the sick swell and burst."],
	"drowned": ["The Drowned God", "The street sinks into black water. Limbs slam in lines, sweep crowds and wring houses. Those its eye rests on walk in by themselves."],
	"tide": ["The Living Tide", TIDE_TEXT],
	"great_crow": ["The Great Crow", GREAT_CROW_TEXT],
}

static func forms() -> Array:
	return OFFERED.values()


static func rows(_catalog: Dictionary) -> Array:
	return forms()
