extends ColorRect

const RANKS := {
	"start": "Starting Adults +1",
	"health": "Lead Rat health +2",
	"reroll": "Starting rerolls +1",
	"luck": "Favour unowned Perks",
	"blight": "Blight gain +15%",
	"reach": "Scrap reach +1 m",
	"bite": "Bite interval −0.08 s",
	"speed": "Speed +0.25 m/s",
	"drop": "Exterminator bounty +5 Bones",
	"unlock": "Unlock two more Perks",
}
const LOCKS := ["trail", "milk", "chain", "cloud", "choice", "magnet"]
var balance: Label
var buttons := {}

func _ready() -> void:
	Run.select_mode("endless")
	theme = UiKit.theme()
	color = UiKit.PARCHMENT
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var col := VBoxContainer.new()
	center.add_child(col)
	col.add_theme_constant_override("separation", 12)
	col.add_child(UiKit.label("Endless", 36))
	balance = UiKit.label("", 22)
	col.add_child(balance)
	var grid := GridContainer.new()
	grid.columns = 2
	col.add_child(grid)
	for id: String in RANKS:
		var button := Button.new()
		grid.add_child(button)
		buttons[id] = button
		button.pressed.connect(buy.bind(id))
	var play := Button.new()
	play.text = "Play"
	col.add_child(play)
	play.pressed.connect(Run.start_round)
	play.grab_focus()
	refresh()

func buy(id: String) -> void:
	var rank := int(Run.mode_progress.get(id, 0))
	var cost := 8 * (rank + 1)
	if rank >= 3 or Run.bones < cost:
		return
	Run.bones -= cost
	Run.mode_progress[id] = rank + 1
	Run.save_run()
	refresh()

func refresh() -> void:
	balance.text = "%d Bones" % Run.bones
	for id: String in buttons:
		var rank := int(Run.mode_progress.get(id, 0))
		var cost := 8 * (rank + 1)
		var title := str(RANKS[id])
		if id == "unlock" and rank < 3:
			var names := []
			for index in range(2 * rank, 2 * rank + 2):
				names.append(load("res://data/endless/perks/%s.tres" % LOCKS[index]).title)
			title = " + ".join(names)
		buttons[id].text = "%s   %d/3\n%s" % [title, rank, "Complete" if rank == 3 else "%d Bones" % cost]
		buttons[id].disabled = rank == 3 or Run.bones < cost
