## The names the big boss bar carries. Kept apart from ward.gd, which pulls in
## scripts that name autoloads, so the quick checks (no autoloads) can load it.

const TITLES := {
	"catcher": "The Rat-catcher",
	"doctor": "The Plague Doctor",
	"executioner": "The Executioner",
	"piper": "The Piper",
	"fumigator": "The Fumigator",
	"gravedigger_captain": "The Gravedigger Captain",
	"bone_burner": "The Charnel Abbot",
	"quarantine_master": "The Quarantine Master",
	"net_caster": "The Net-Caster",
	"field_burner": "The Burning Rider",
	"mother_of_cats": "The Mother of Cats",
	"rat_knotter": "The Rat-Knotter",
	"reliquary": "The Reliquary",
	"reliquary_end": "The Reliquary",
	"inquisitor": "The Inquisitor",
	"inquisitor_end": "The Inquisitor",
	"bell": "The Bell of Saint Roch",
	"bell_end": "The Bell of Saint Roch",
	"cherub_end": "The Cherub",
	"archangel": "The Archangel",
	"forsworn": "The Forsworn",
}


## The boss's own title if it carries one (an Area end boss), else its kind's.
static func of(actor: Node, id: String) -> String:
	if actor != null and is_instance_valid(actor):
		var t: Variant = actor.get("title")
		if t is String and t != "":
			return t
	return String(TITLES.get(id, "The Exterminator"))
