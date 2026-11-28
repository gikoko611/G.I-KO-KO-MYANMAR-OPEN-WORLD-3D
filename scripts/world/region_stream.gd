extends Spatial
# Streams dense regional landmarks separately from terrain chunks. Only the
# player's current region and immediate neighbours are resident in memory.

const LandmarkScript = preload("res://scripts/world/region_landmark.gd")
const LOAD_DISTANCE = 175.0
const UNLOAD_DISTANCE = 220.0

const REGIONS = {
	"bagan": {"center": Vector2(280, 30), "builder": "_build_bagan"},
	"shan": {"center": Vector2(245, 300), "builder": "_build_shan"},
	"yangon": {"center": Vector2(-300, 225), "builder": "_build_yangon"}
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

func _mesh(parent, mesh, material, pos, rot_y=0.0, scale=Vector3.ONE):
	var node = MeshInstance.new()
	node.mesh = mesh
	node.material_override = material
	node.translation = Vector3(pos.x, TerrainGen.height(pos.x, pos.y), pos.y)
	node.rotation.y = rot_y
	node.scale = scale
	parent.add_child(node)
	return node

func _box(parent, pos, size, color, rot_y=0.0):
	var y = TerrainGen.height(pos.x, pos.y)
	return _mesh(parent, Props.box_mesh(size.x, size.y, size.z), Props.mat(color), Vector2(pos.x, pos.y), rot_y, Vector3.ONE).set_translation(Vector3(pos.x, y + size.y * 0.5, pos.y))

func _landmark(parent, id, name, pos, visual, radius=24.0, drinkable=false):
	var marker = LandmarkScript.new()
	marker.setup(id, name, radius, drinkable)
	marker.translation = Vector3(pos.x, TerrainGen.height(pos.x, pos.y), pos.y)
	marker.add_child(visual)
	parent.add_child(marker)
	return marker

func _build_bagan(root):
	# Main Ananda-inspired temple and Shwezigon-style gold pagoda.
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

func _build_shan(root):
	_landmark(root, "shan_village", "Shan Hillside Village", Vector2(245, 300), Props.hut(6.0, 5.0, Color(0.64, 0.50, 0.32), Color(0.25, 0.18, 0.12)), 32.0)
	_landmark(root, "shan_lake", "Shan Mountain Lake", Vector2(168, 335), Props.shrine(), 26.0, true)
	var homes = [Vector2(216, 278), Vector2(232, 286), Vector2(258, 286), Vector2(273, 301), Vector2(255, 318), Vector2(225, 315)]
	for i in range(homes.size()):
		var hut = Props.hut(4.8, 4.2, Color(0.58, 0.48, 0.34), Color(0.28, 0.20, 0.14))
		hut.translation = Vector3(homes[i].x, TerrainGen.height(homes[i].x, homes[i].y), homes[i].y)
		hut.rotation.y = float(i) * 0.42
		root.add_child(hut)
	# Lake docks and small boats are static here to avoid extra physics cost.
	for p in [Vector2(183, 329), Vector2(225, 340)]:
		var dock = Props.dock()
		dock.translation = Vector3(p.x, TerrainGen.height(p.x, p.y), p.y)
		root.add_child(dock)
	for p in [Vector2(192, 335), Vector2(214, 330)]:
		var boat = Props.vehicle_mesh("boat")
		boat.scale = Vector3(0.7, 0.7, 0.7)
		boat.translation = Vector3(p.x, TerrainGen.WATER_Y + 0.25, p.y)
		root.add_child(boat)

func _build_yangon(root):
	_landmark(root, "yangon_market", "Yangon Riverside Market", Vector2(-300, 225), Props.stall(Color(0.83, 0.68, 0.2)), 38.0)
	var shwedagon = Props.pagoda()
	shwedagon.scale = Vector3(2.4, 2.4, 2.4)
	_landmark(root, "yangon_pagoda", "Shwedagon-inspired Great Pagoda", Vector2(-300, 300), shwedagon, 36.0)
	# Two orthogonal streets, sidewalks, compact shop rows and market stalls.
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
		var stall = Props.stall(Color(0.25 + randf() * 0.5, 0.45, 0.25))
		stall.translation = Vector3(p.x, TerrainGen.height(p.x, p.y), p.y)
		root.add_child(stall)
