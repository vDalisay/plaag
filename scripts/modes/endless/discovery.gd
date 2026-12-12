extends RefCounted
## One place for the whole Area. Its street can be unloaded, its challenge
## retried and its prize left lying. Only the Rites can consume the offer.
const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")
const Hourglass := preload("res://scripts/modes/endless/hourglass.gd")

var host: Node
var scene: Node
var crowd: Node
var colony: Colony
var lead: Node3D
var area: String
var kind: String
var title: String
var family := ""
var key: String
var due := 0.0
var cell := Vector2i.MAX
var at := Vector3.ZERO
var spotted := false
var state := "waiting"
var progress := 0.0
var elapsed := 0.0
var prize := Vector3.ZERO
var sign_: MeshInstance3D
var band: RefCounted


func _init(owner_: Node) -> void:
	host = owner_
	scene = host.rites.scene
	area = scene.area_id
	crowd = host.rites.crowd
	colony = host.rites.colony
	lead = host.rites.lead


func pin() -> Vector3:
	return prize if state == "reward" else at


func dress(_chunk: Node3D) -> void:
	pass


func step(delta: float) -> void:
	if state == "reward" or state == "taken":
		elapsed += delta
		if state == "reward" and elapsed >= 0.65 and lead.position.distance_to(prize) < 1.85 \
				and scene.chunks.has(cell) and not lead.is_dead and not lead.is_hidden:
			if host.rites.offer_discovery(kind, key, title, family, prize):
				state = "taken"
				if sign_:
					sign_.hide()
		return
	challenge(delta, at.distance_to(lead.position))


func earn(point: Vector3) -> void:
	prize = host.rites.movement.landing(point, point)
	state = "reward"
	elapsed = 0.0
	progress = 1.0
	if sign_:
		host.art.reveal(self)
	Vfx.play(host.get_tree(), &"endless_litter", prize)


## The Crowd retains ownership of movement, wounds, corpses and payouts. Its
## native walkers call the host's post() only while under these orders.
func recruit(role: String, point: Vector3, slot: int, gain: float) -> Person:
	if crowd.count() >= crowd.CAP:
		return null
	if not band:
		band = host.rites._band("keepers", self, [role], gain)
		band.host = host
	elif not crowd.bands.has(band):
		crowd.bands.append(band)
	band.waiting += 1
	var here: Vector3 = crowd.free_spot(point) if colony.nav.is_blocked_xy(point.x, point.z) else point
	return crowd.recruit(band, here, Vector2(slot, 0))


func release() -> void:
	if band:
		band.company = null
		band = null


func challenge(_delta: float, _gap: float) -> void:
	pass


func post(_p: Person, _slow: float) -> void:
	pass


func instruction() -> String:
	return ""
