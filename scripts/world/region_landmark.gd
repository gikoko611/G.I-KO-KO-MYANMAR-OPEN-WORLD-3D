extends Spatial
# A lightweight streamed landmark. Discovery itself (notification, XP and
# kyat reward) is handled once by world._check_discoveries through
# ItemDB.LOCATIONS, so this node only provides the interaction prompt and,
# at the Shan lake, drinking water.

var landmark_id = ""
var title = ""
var discover_radius = 24.0
var can_drink = false

func setup(id, display_name, radius=24.0, drinkable=false):
	landmark_id = id
	title = display_name
	discover_radius = radius
	can_drink = drinkable

func _ready():
	add_to_group("interactable")

func get_prompt(player=null):
	return title

func get_actions(player=null):
	return ["Drink"] if can_drink else ["Inspect"]

func action(label, player):
	if label == "Drink" and can_drink:
		player.thirst = min(100.0, player.thirst + 30.0)
		Events.emit_signal("player_drank")
		AudioSynth.play("water")
		Events.emit_signal("notify", title, "Fresh mountain water restored your thirst.")
	else:
		Events.emit_signal("notify", title, "A landmark of the Myanmar open world.")
