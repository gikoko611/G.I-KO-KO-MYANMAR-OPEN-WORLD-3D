extends Spatial
# A lightweight streamed landmark. It emits discovery events when the player
# reaches it and can optionally provide drinking water at the Shan lake.

var landmark_id = ""
var title = ""
var discover_radius = 24.0
var can_drink = false
var discovered = false

func setup(id, display_name, radius=24.0, drinkable=false):
	landmark_id = id
	title = display_name
	discover_radius = radius
	can_drink = drinkable

func _ready():
	add_to_group("interactable")

func _process(_delta):
	if discovered:
		return
	var players = get_tree().get_nodes_in_group("player")
	if players.size() == 0:
		return
	if global_transform.origin.distance_to(players[0].global_transform.origin) <= discover_radius:
		discovered = true
		GameState.discovered[landmark_id] = true
		Events.emit_signal("location_discovered", landmark_id)
		Events.emit_signal("notify", "Location Discovered", title)
		AudioSynth.play("success")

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
