## The Nest's upgrades (GLOSSARY: Nest). Bones buy ranks between Endless runs; a
## rank lasts for every run after. The ranks live in Run.mode_progress under the
## upgrade's id, so the ten bought on the old Bones screen (meta.gd) carry over with
## their ids and their effects. The Nest scene (scripts/ui/nest/) draws them; the
## Endless round reads them through rank().
##
## Probe and check runs start from an empty save. Without --nest= they open the
## weapons and forms the Ossuary would hold, so the runs play as they did before
## the Nest. --nest=full buys everything; --nest=id:rank,id:rank buys those.
extends RefCounted

const CHAMBERS := ["throne", "brood", "larder", "heap", "ossuary"]
const CHAMBER_NAMES := {"throne": "The Throne", "brood": "The Brood", "larder": "The Larder", "heap": "The Bone Heap", "ossuary": "The Ossuary"}
## id: [chamber, name, what each rank gives (one line for all, or one a rank), cost of each rank]
const UPGRADES := {
	"health": ["throne", "Hide", "The Lead Rat takes two more wounds.", [10, 60, 400]],
	"speed": ["throne", "Legs", "The Lead Rat runs faster.", [12, 70, 450]],
	"bite": ["throne", "Teeth", "The Lead Rat Bites sooner.", [15, 80, 500]],
	"quiet": ["throne", "Stillness", "After a quiet spell, Bites strike harder.", [20, 150, 600]],
	"move": ["throne", "Ways", ["A fourth move to choose from.", "Moves come at 45 seconds.", "A fifth move to choose from."], [200, 950, 3000]],
	"start": ["brood", "Adults", "One more Adult at the start.", [8, 60, 550]],
	"litter": ["brood", "Litters", "One more Pup with every Blight.", [25, 200, 800]],
	"growth": ["brood", "Growth", "Pups grow up sooner.", [30, 200, 900]],
	"hide": ["brood", "Thick Skins", "Adults take three hits.", [4000]],
	"feed": ["larder", "Gullets", "The Colony Feeds faster.", [15, 90, 550]],
	"pups_feed": ["larder", "Weaning", "Pups Feed too.", [1600]],
	"stores": ["larder", "Stores", "Rats breed sooner after a meal.", [350, 1400]],
	"reach": ["larder", "Noses", "Scraps are taken from a metre farther.", [8, 40, 250]],
	"blight": ["larder", "Rot", "Blight gathers faster.", [40, 250, 1100]],
	"bones": ["heap", "Haulers", "A tenth more Bones from every run.", [50, 400, 2000]],
	"reroll": ["heap", "Torn Leaves", "One more reroll.", [20, 200, 950]],
	"banish": ["heap", "Burnt Leaves", "A rerolled hand is burnt: its Perks never come again.", [150, 600, 2400]],
	"luck": ["heap", "Charms", "Perks you lack come more often.", [60, 400, 1500]],
	"drop": ["heap", "Trophies", "Five more Bones for each Exterminator.", [30, 200, 800]],
	"unlock": ["ossuary", "Relics", "", [80, 700, 2700]],
	"weapons": ["ossuary", "Weapons", ["The Pox.", "The Deep.", "The Press."], [400, 1600, 5000]],
	"forms": ["ossuary", "Abominations", ["The Bell Foundry.", "The Ossuary Clock.", "The Plague Ship."], [700, 2700, 7000]],
	"gift": ["ossuary", "The Gift", "Each run opens with a hand of Rare Perks.", [5500]],
}
## The tree: each upgrade's parent, whose first rank opens it (none: a root, open from
## the start). Ranks bought before the tree stay bought, so a save never loses one.
## The roots' first ranks are the cheapest in the Nest (8 to 80 Bones): one run buys one.
const PARENTS := {
	"health": "", "speed": "health", "bite": "health", "move": "speed", "quiet": "bite",
	"start": "", "litter": "start", "growth": "start", "hide": "growth",
	"reach": "", "feed": "reach", "blight": "reach", "stores": "feed", "pups_feed": "stores",
	"reroll": "", "banish": "reroll", "luck": "banish", "drop": "reroll", "bones": "drop",
	"unlock": "", "weapons": "unlock", "forms": "weapons", "gift": "forms",
}
## The Perks the old Bones screen held back, two a rank of "unlock" (meta.gd keeps them too).
const LOCKS := ["trail", "milk", "chain", "cloud", "choice", "magnet"]
## The weapon Perks and the Abominations the Ossuary holds, one a rank.
const WEAPONS := ["pox", "deep", "press"]
const FORMS := ["foundry", "clock", "ship"]


## Ranks a probe or check run is given on top of the save (probe_ranks()).
static var forced := {}
## The last chamber bought this session; the Nest opens centred on it when still held.
static var last_bought := ""


static func rank(id: String) -> int:
	var r := maxi(int(Run.mode_progress.get(id, 0)), int(forced.get(id, 0)))
	return clampi(r, 0, top(id)) if UPGRADES.has(id) else r


static func top(id: String) -> int:
	return (UPGRADES[id][3] as Array).size()


## The next rank's cost, or -1 when it is full.
static func cost(id: String) -> int:
	var r := rank(id)
	return -1 if r >= top(id) else int(UPGRADES[id][3][r])


## True when the tree has opened the upgrade: a root, its parent bought, or a rank
## of its own already held.
static func is_open(id: String) -> bool:
	var p: String = PARENTS.get(id, "")
	return p == "" or rank(p) >= 1 or rank(id) >= 1


static func parent(id: String) -> String:
	return str(PARENTS.get(id, ""))


static func can_buy(id: String) -> bool:
	var c := cost(id)
	return c >= 0 and Run.bones >= c and is_open(id)


## Spends the Bones and gives the rank. False when it is full or too dear.
static func buy(id: String) -> bool:
	if not can_buy(id):
		return false
	Run.bones -= cost(id)
	Run.mode_progress[id] = rank(id) + 1
	last_bought = id
	Run.save_run()
	return true


## What the next rank gives, or the last one's when it is full.
static func line(id: String) -> String:
	var r := mini(rank(id), top(id) - 1)
	if id == "unlock":
		var names := PackedStringArray()
		for i in range(2 * r, 2 * r + 2):
			var path := "res://data/endless/perks/%s.tres" % LOCKS[i]
			names.append(load(path).title if ResourceLoader.exists(path) else LOCKS[i])
		return "%s and %s." % [names[0], names[1]]
	var l: Variant = UPGRADES[id][2]
	return str(l[r]) if l is Array else str(l)


static func name_of(id: String) -> String:
	return str(UPGRADES[id][1])


static func chamber(id: String) -> String:
	return str(UPGRADES[id][0])


static func weapon_open(perk_id: String) -> bool:
	var i := WEAPONS.find(perk_id)
	return i < 0 or i < rank("weapons")


static func form_open(form: String) -> bool:
	var i := FORMS.find(form)
	return i < 0 or i < rank("forms")


## The forms still shut in the Ossuary.
static func closed_forms() -> Dictionary:
	var out := {}
	for f: String in FORMS:
		if not form_open(f):
			out[f] = true
	return out


static func ranks_bought() -> int:
	var n := 0
	for id: String in UPGRADES:
		n += rank(id)
	return n


static func ranks_total() -> int:
	var n := 0
	for id: String in UPGRADES:
		n += top(id)
	return n


static func cost_total() -> int:
	var n := 0
	for id: String in UPGRADES:
		for c: int in UPGRADES[id][3]:
			n += c
	return n


## Probe and check runs: the ranks --nest= names, else the Ossuary's weapons and
## forms open so the runs play as before.
static func probe_ranks(args: PackedStringArray) -> void:
	var given := ""
	for a in args:
		if a.begins_with("--nest="):
			given = a.trim_prefix("--nest=")
	forced = {}
	if given == "":
		forced["weapons"] = top("weapons")
		forced["forms"] = top("forms")
		return
	if given == "full":
		for id: String in UPGRADES:
			forced[id] = top(id)
		return
	for part in given.split(",", false):
		var kv := part.split(":")
		if UPGRADES.has(kv[0]):
			forced[kv[0]] = clampi(int(kv[1]) if kv.size() > 1 else top(kv[0]), 0, top(kv[0]))
