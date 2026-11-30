extends Spatial
# Streams regional landmarks and NPCs separately from terrain chunks. Only a
# nearby region is resident, keeping schedules, collision and dialogue cost off
# the Redmi 9A while the player is elsewhere.

const LandmarkScript = preload("res://scripts/world/region_landmark.gd")
const NpcScript = preload("res://scripts/world/npc.gd")
const LOAD_DISTANCE = 175.0
const UNLOAD_DISTANCE = 220.0

const REGIONS = {
	"bagan": {"center": Vector2(280, 30), "builder": "_build_bagan"},
	"shan": {"center": Vector2(245, 300), "builder": "_build_shan"},
	"yangon": {"center": Vector2(-300, 225), "builder": "_build_yangon"}
}

# Home/work points are kept on open ground: temples and shophouses are
# mesh-only (no collision), so a point inside their footprint would leave the
# NPC standing inside the walls.
const BAGAN_NPCS = {
	"bagan_caretaker": {"name": "U Htun", "role": "Temple Caretaker", "shop": "", "color": Color(0.72, 0.42, 0.16), "home": [274, 44], "work": [288, 38], "lines": ["These temples have watched the plain for centuries.", "Walk gently among the old brick shrines.", "The golden pagoda catches the last light of every sunset."]},
	"bagan_trader": {"name": "Ma Nyein", "role": "Bagan Market Trader", "shop": "market", "color": Color(0.66, 0.25, 0.18), "home": [244, 16], "work": [252, 25], "lines": ["Travellers need food for the long road.", "I buy crops carried here from every village.", "Trade before the heat settles over the plain."]}
}

const SHAN_NPCS = {
	"shan_tea_seller": {"name": "Nang Kham", "role": "Tea Seller", "shop": "general", "color": Color(0.28, 0.55, 0.34), "home": [226, 290], "work": [236, 300], "lines": ["Warm tea makes the mountain wind kinder.", "The lake water is clear, but the path is steep.", "Rest here before you climb again."]},
	"shan_farmer": {"name": "Sai Long", "role": "Highland Farmer", "shop": "seed", "color": Color(0.35, 0.48, 0.22), "home": [263, 314], "work": [254, 306], "lines": ["Seeds grow differently in the cool hills.", "Rain reaches us before it reaches the plains.", "A careful farmer listens to the mountain."]}
}

const YANGON_NPCS = {
	"yangon_vendor": {"name": "Daw Nilar", "role": "Riverside Vendor", "shop": "market", "color": Color(0.26, 0.42, 0.72), "home": [-335, 212], "work": [-315, 223], "lines": ["Fresh goods arrive at the jetty every morning.", "The city pays well for a farmer's best harvest.", "Keep your money close when the market is crowded."]},
	"yangon_mechanic": {"name": "Ko Aung", "role": "City Mechanic", "shop": "vehicle", "color": Color(0.33, 0.36, 0.40), "home": [-266, 236], "work": [-278, 236], "lines": ["Long roads punish a machine that is not maintained.", "I can find transport for city or countryside.", "Check your fuel before you leave Yangon."]}
}

var loaded = {}
var _tick = 0.0

func _process(delta):
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.75
	var players = get_tree().get_nodes_in_group("player")
	if players.size() == 0:
		return
	var pos = Vector2(players[0].translation.x, players[0].translation.z)
	for region_id in REGIONS.keys():
		var distance = pos.distance_to(REGIONS[region_id]["center"])
		if distance <= LOAD_DISTANCE and not loaded.has(region_id):
			_load_region(region_id)
		elif distance > UNLOAD_DISTANCE and loaded.has(region_id):
			loaded[region_id].queue_free()
			loaded.erase(region_id)

func _load_region(region_id):
	var root = Spatial.new()
	root.name = "Region_" + region_id
	add_child(root)
	call(REGIONS[region_id]["builder"], root)
	loaded[region_id] = root

func _landmark(parent, id, name, pos, visual, radius=24.0, drinkable=false):
	var marker = LandmarkScript.new()
	marker.setup(id, name, radius, drinkable)
	marker.translation = Vector3(pos.x, TerrainGen.height(pos.x, pos.y), pos.y)
	marker.add_child(visual)
	parent.add_child(marker)
	return marker

func _npc(parent, id, definition):
	var npc = NpcScript.new()
	parent.add_child(npc)
	npc.setup_definition(id, definition)
	return npc

func _spawn_region_npcs(parent, definitions):
	for id in definitions.keys():
		_npc(parent, id, definitions[id])

func _build_bagan(root):
	_landmark(root, "bagan_temples", "Bagan Temple Plains", Vector2(280, 30), Props.temple_ruin(Color(0.68, 0.30, 0.13)), 34.0)
	_landmark(root, "bagan_gold_pagoda", "Golden Bagan Pagoda", Vector2(320, 6), Props.pagoda(), 22.0)
	var temples = [Vector2(225, 2), Vector2(238, 55), Vector2(258, -18), Vector2(292, 72), Vector2(328, 48), Vector2(340, -22), Vector2(300, -45), Vector2(350, 26)]
	for i in range(temples.size()):
		var ruin = Props.temple_ruin(Color(0.54 + float(i % 3) * 0.04, 0.23, 0.11))
		ruin.scale = Vector3.ONE * (0.65 + float(i % 2) * 0.18)
		ruin.translation = Vector3(temples[i].x, TerrainGen.height(temples[i].x, temples[i].y), temples[i].y)
		root.add_child(ruin)
	for p in [Vector2(245, 20), Vector2(275, 86), Vector2(314, 65), Vector2(335, 12)]:
		var palm = Props.palm()
		palm.translation = Vector3(p.x, TerrainGen.height(p.x, p.y), p.y)
		root.add_child(palm)
	var stall = Props.stall(Color(0.62, 0.26, 0.14))
	stall.translation = Vector3(252, TerrainGen.height(252, 25), 25)
	root.add_child(stall)
	_spawn_region_npcs(root, BAGAN_NPCS)

func _build_shan(root):
	_landmark(root, "shan_village", "Shan Hillside Village", Vector2(245, 300), Props.hut(6.0, 5.0, Color(0.64, 0.50, 0.32), Color(0.25, 0.18, 0.12)), 32.0)
	_landmark(root, "shan_lake", "Shan Mountain Lake", Vector2(168, 335), Props.shrine(), 26.0, true)
	var homes = [Vector2(216, 278), Vector2(232, 286), Vector2(258, 286), Vector2(273, 301), Vector2(255, 318), Vector2(225, 315)]
	for i in range(homes.size()):
		var hut = Props.hut(4.8, 4.2, Color(0.58, 0.48, 0.34), Color(0.28, 0.20, 0.14))
		hut.translation = Vector3(homes[i].x, TerrainGen.height(homes[i].x, homes[i].y), homes[i].y)
		hut.rotation.y = float(i) * 0.42
		root.add_child(hut)
	for p in [Vector2(183, 329), Vector2(225, 340)]:
		var dock = Props.dock()
		dock.translation = Vector3(p.x, TerrainGen.height(p.x, p.y), p.y)
		root.add_child(dock)
	for p in [Vector2(192, 335), Vector2(214, 330)]:
		var boat = Props.vehicle_mesh("boat")
		boat.scale = Vector3(0.7, 0.7, 0.7)
		boat.translation = Vector3(p.x, TerrainGen.WATER_Y + 0.25, p.y)
		root.add_child(boat)
	var tea_stall = Props.stall(Color(0.30, 0.56, 0.30))
	tea_stall.translation = Vector3(236, TerrainGen.height(236, 300), 300)
	root.add_child(tea_stall)
	_spawn_region_npcs(root, SHAN_NPCS)

func _build_yangon(root):
	_landmark(root, "yangon_market", "Yangon Riverside Market", Vector2(-300, 225), Props.stall(Color(0.83, 0.68, 0.2)), 38.0)
	var shwedagon = Props.pagoda()
	shwedagon.scale = Vector3(2.4, 2.4, 2.4)
	_landmark(root, "yangon_pagoda", "Great Pagoda of Yangon", Vector2(-300, 300), shwedagon, 36.0)
	for p in [Vector2(-300, 180), Vector2(-300, 210), Vector2(-300, 240), Vector2(-300, 270), Vector2(-345, 225), Vector2(-315, 225), Vector2(-285, 225), Vector2(-255, 225)]:
		var road = Props.road_slab(28.0, 8.0, Color(0.16, 0.17, 0.18))
		road.translation = Vector3(p.x, TerrainGen.height(p.x, p.y) + 0.03, p.y)
		if p.x != -300:
			road.rotation.y = PI * 0.5
		root.add_child(road)
	var blocks = [Vector2(-342, 188), Vector2(-322, 188), Vector2(-278, 188), Vector2(-258, 188), Vector2(-342, 244), Vector2(-322, 244), Vector2(-278, 244), Vector2(-258, 244)]
	for i in range(blocks.size()):
		var floors = 2 + i % 3
		var building = Props.urban_building(floors, Color(0.52 + 0.04 * (i % 3), 0.48, 0.40))
		building.translation = Vector3(blocks[i].x, TerrainGen.height(blocks[i].x, blocks[i].y), blocks[i].y)
		root.add_child(building)
	for p in [Vector2(-320, 220), Vector2(-310, 220), Vector2(-290, 232), Vector2(-280, 232), Vector2(-305, 248)]:
		var market_stall = Props.stall(Color(0.25 + randf() * 0.5, 0.45, 0.25))
		market_stall.translation = Vector3(p.x, TerrainGen.height(p.x, p.y), p.y)
		root.add_child(market_stall)
	_spawn_region_npcs(root, YANGON_NPCS)
