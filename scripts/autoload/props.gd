extends Node
# Procedural low-poly prop factory with optional CC0 surface textures.

var _mats = {}
var _meshes = {}

# ------------------------------ materials -------------------------------

func mat(color, emissive=false):
	var key = color.to_html() + str(emissive)
	if _mats.has(key):
		return _mats[key]
	var m = SpatialMaterial.new()
	m.albedo_color = color
	if emissive:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy = 0.6
	_mats[key] = m
	return m

func textured_or_color(path, color, scale=Vector3(1, 1, 1)):
	var material = AssetLib.textured_material(path, color, scale)
	return material if material != null else mat(color)

func bark_material(color=Color(1, 1, 1)):
	var material = AssetLib.bark_material(color)
	return material if material != null else mat(color)

func wood_material(color=Color(1, 1, 1)):
	var material = AssetLib.plank_material(color)
	return material if material != null else mat(color)

func rock_material(color=Color(1, 1, 1)):
	var material = AssetLib.textured_material("res://assets/textures/terrain/rock.jpg", color, Vector3(1.5, 1.5, 1.5))
	return material if material != null else mat(color)

func tmat(color, opacity):
	var key = "t" + color.to_html() + str(opacity)
	if _mats.has(key):
		return _mats[key]
	var m = SpatialMaterial.new()
	m.albedo_color = Color(color.r, color.g, color.b, opacity)
	m.flags_transparent = true
	m.flags_unshaded = true
	_mats[key] = m
	return m

# --------------------------- primitive meshes ---------------------------

func box_mesh(w, h, d):
	var key = "b" + str(w) + "," + str(h) + "," + str(d)
	if _meshes.has(key):
		return _meshes[key]
	var m = CubeMesh.new()
	m.size = Vector3(w, h, d)
	_meshes[key] = m
	return m

func cyl_mesh(rt, rb, h):
	var key = "c" + str(rt) + "," + str(rb) + "," + str(h)
	if _meshes.has(key):
		return _meshes[key]
	var m = CylinderMesh.new()
	m.top_radius = rt
	m.bottom_radius = rb
	m.height = h
	m.radial_segments = 10
	_meshes[key] = m
	return m

func sphere_mesh(r):
	var key = "s" + str(r)
	if _meshes.has(key):
		return _meshes[key]
	var m = SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 10
	m.rings = 8
	_meshes[key] = m
	return m

func cone_mesh(r, h):
	var key = "k" + str(r) + "," + str(h)
	if _meshes.has(key):
		return _meshes[key]
	var m = CylinderMesh.new()
	m.top_radius = 0.02
	m.bottom_radius = r
	m.height = h
	m.radial_segments = 8
	_meshes[key] = m
	return m

func plane_mesh(w, d):
	var key = "p" + str(w) + "," + str(d)
	if _meshes.has(key):
		return _meshes[key]
	var m = PlaneMesh.new()
	m.size = Vector2(w, d)
	_meshes[key] = m
	return m

func quad_mesh(w, h, material):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(material)
	st.add_uv(Vector2(0, 0))
	st.add_vertex(Vector3(-w / 2.0, -h / 2.0, 0))
	st.add_uv(Vector2(1, 0))
	st.add_vertex(Vector3(w / 2.0, -h / 2.0, 0))
	st.add_uv(Vector2(1, 1))
	st.add_vertex(Vector3(w / 2.0, h / 2.0, 0))
	st.add_uv(Vector2(0, 0))
	st.add_vertex(Vector3(-w / 2.0, -h / 2.0, 0))
	st.add_uv(Vector2(1, 1))
	st.add_vertex(Vector3(w / 2.0, h / 2.0, 0))
	st.add_uv(Vector2(0, 1))
	st.add_vertex(Vector3(-w / 2.0, h / 2.0, 0))
	return st.commit()

# --------------------------- instance helpers ---------------------------

func box(w, h, d, color, emissive=false):
	var mi = MeshInstance.new()
	mi.mesh = box_mesh(w, h, d)
	mi.material_override = mat(color, emissive)
	return mi

func wood_box(w, h, d, color):
	var mi = MeshInstance.new()
	mi.mesh = box_mesh(w, h, d)
	mi.material_override = wood_material(color)
	return mi

func cyl(rt, rb, h, color, emissive=false):
	var mi = MeshInstance.new()
	mi.mesh = cyl_mesh(rt, rb, h)
	mi.material_override = mat(color, emissive)
	return mi

func wood_cyl(rt, rb, h, color):
	var mi = MeshInstance.new()
	mi.mesh = cyl_mesh(rt, rb, h)
	mi.material_override = bark_material(color)
	return mi

func sphere(r, color, emissive=false):
	var mi = MeshInstance.new()
	mi.mesh = sphere_mesh(r)
	mi.material_override = mat(color, emissive)
	return mi

func cone(r, h, color):
	var mi = MeshInstance.new()
	mi.mesh = cone_mesh(r, h)
	mi.material_override = mat(color)
	return mi

func part(parent, node, x, y, z, rx=0.0, ry=0.0, rz=0.0):
	node.translation = Vector3(x, y, z)
	node.rotation_degrees = Vector3(rx, ry, rz)
	parent.add_child(node)
	return node

# ----------------------------- vegetation -------------------------------

func tree_trunk_mesh():
	return cyl_mesh(0.24, 0.34, 4.0)

func tree_canopy_mesh():
	return cone_mesh(1.7, 2.4)

func palm_trunk_mesh():
	return cyl_mesh(0.16, 0.22, 5.0)

func bamboo_mesh():
	return cyl_mesh(0.09, 0.09, 5.0)

func rock():
	var mi = MeshInstance.new()
	mi.mesh = sphere_mesh(1.0)
	mi.material_override = rock_material(Color(0.78, 0.78, 0.8))
	mi.scale = Vector3(1.0, 0.7, 0.9)
	return mi

func grass_tuft():
	var mi = MeshInstance.new()
	mi.mesh = cone_mesh(0.12, 0.5)
	mi.material_override = mat(Color(0.3, 0.55, 0.2))
	return mi

# ------------------------------ structures ------------------------------

func hut(w, d, wall_color, roof_color):
	var s = Spatial.new()
	part(s, wood_box(w, 2.6, d, wall_color), 0, 1.3, 0)
	part(s, wood_box(w + 0.8, 0.3, d + 0.8, roof_color), 0, 2.75, 0)
	part(s, wood_box(w * 0.5, 0.2, d * 0.5, roof_color), 0, 2.95, 0)
	part(s, wood_box(0.9, 1.6, 0.12, Color(0.55, 0.38, 0.2)), 0, 0.8, d / 2.0 + 0.05)
	part(s, box(0.7, 0.6, 0.08, Color(0.25, 0.35, 0.45)), w / 2.0 + 0.05, 1.5, 0)
	return s

func pagoda():
	var s = Spatial.new()
	var gold = Color(0.9, 0.75, 0.25)
	part(s, box(7.0, 0.8, 7.0, Color(0.75, 0.7, 0.6)), 0, 0.4, 0)
	var tiers = [[6.0, 1.8, 1.7], [4.6, 1.6, 3.5], [3.4, 1.4, 5.2]]
	for t in tiers:
		part(s, box(t[0], t[1], t[0], Color(0.85, 0.75, 0.55)), 0, t[2], 0)
		part(s, box(t[0] + 1.4, 0.25, t[0] + 1.4, gold, true), 0, t[2] + t[1] / 2.0 + 0.12, 0)
	part(s, cyl(0.12, 0.18, 2.4, gold, true), 0, 7.2, 0)
	part(s, sphere(0.35, gold, true), 0, 8.5, 0)
	for c in [[-3, -3], [3, -3], [-3, 3], [3, 3]]:
		part(s, cone(0.25, 1.0, gold), c[0], 1.3, c[1])
	return s

func shrine():
	var s = Spatial.new()
	var gold = Color(0.9, 0.75, 0.25)
	part(s, box(2.4, 0.5, 2.4, Color(0.6, 0.6, 0.58)), 0, 0.25, 0)
	part(s, box(1.2, 1.8, 1.2, Color(0.55, 0.5, 0.45)), 0, 1.4, 0)
	part(s, box(2.0, 0.2, 2.0, gold), 0, 2.4, 0)
	part(s, cone(0.5, 1.2, gold), 0, 3.1, 0)
	part(s, sphere(0.25, gold, true), 0, 3.9, 0)
	for b in [[-1.4, -1.4], [1.4, -1.4], [-1.4, 1.4], [1.4, 1.4]]:
		part(s, cyl(0.06, 0.06, 0.5, gold, true), b[0], 0.6, b[1])
	return s

func stall(color):
	var s = Spatial.new()
	for p in [[-1.8, -1.2], [1.8, -1.2], [-1.8, 1.2], [1.8, 1.2]]:
		part(s, wood_box(0.14, 2.4, 0.14, Color(0.62, 0.45, 0.25)), p[0], 1.2, p[1])
	part(s, wood_box(4.2, 0.14, 2.8, Color(0.7, 0.52, 0.3)), 0, 1.0, 0)
	part(s, box(4.6, 0.1, 3.2, color), 0, 2.5, 0)
	part(s, sphere(0.3, Color(0.85, 0.3, 0.2)), -1.2, 1.25, 0)
	part(s, sphere(0.25, Color(0.9, 0.7, 0.2)), 0.2, 1.22, 0.3)
	part(s, box(0.5, 0.3, 0.5, Color(0.5, 0.6, 0.3)), 1.3, 1.25, -0.3)
	return s

func well():
	var s = Spatial.new()
	part(s, cyl(1.1, 1.2, 1.0, Color(0.6, 0.6, 0.58)), 0, 0.5, 0)
	part(s, cyl(0.9, 0.9, 0.1, Color(0.1, 0.15, 0.2)), 0, 0.98, 0)
	for p in [[-0.9, 0], [0.9, 0]]:
		part(s, wood_box(0.14, 2.2, 0.14, Color(0.62, 0.45, 0.25)), p[0], 1.9, p[1])
	part(s, wood_box(2.4, 0.12, 1.0, Color(0.55, 0.3, 0.2)), 0, 3.0, 0)
	part(s, cyl(0.05, 0.05, 1.0, Color(0.3, 0.3, 0.3)), 0, 2.5, 0)
	part(s, wood_box(0.3, 0.3, 0.3, Color(0.65, 0.48, 0.32)), 0, 2.0, 0)
	return s

func bridge():
	var s = Spatial.new()
	for i in range(9):
		part(s, wood_box(3.4, 0.22, 1.55, Color(0.68, 0.52, 0.34)), 0, 0, -8.0 + i * 2.0)
	for side in [-1.6, 1.6]:
		for i in range(5):
			part(s, wood_box(0.18, 1.0, 0.18, Color(0.62, 0.45, 0.28)), side, 0.6, -7.0 + i * 4.0)
		part(s, wood_box(0.16, 0.14, 17.0, Color(0.62, 0.45, 0.28)), side, 1.05, 0)
	return s

func dock():
	var s = Spatial.new()
	for i in range(6):
		part(s, wood_box(2.2, 0.18, 1.9, Color(0.68, 0.52, 0.34)), 0, 0, -i * 2.0)
	for p in [[-1.0, 0.0], [1.0, 0.0], [-1.0, -10.0], [1.0, -10.0]]:
		part(s, wood_cyl(0.12, 0.12, 2.0, Color(0.62, 0.48, 0.32)), p[0], -0.9, p[1])
	return s

func waterfall():
	var s = Spatial.new()
	part(s, box(10.0, 7.0, 3.0, Color(0.45, 0.45, 0.48)), 0, 3.5, 1.5)
	var water = MeshInstance.new()
	water.mesh = box_mesh(4.0, 6.5, 0.6)
	water.material_override = tmat(Color(0.65, 0.85, 0.95), 0.65)
	part(s, water, 0, 3.4, 0)
	var pool = MeshInstance.new()
	pool.mesh = plane_mesh(9.0, 9.0)
	pool.material_override = tmat(Color(0.4, 0.65, 0.8), 0.7)
	part(s, pool, 0, 0.15, -3.0)
	var mist = CPUParticles.new()
	mist.amount = 24
	mist.lifetime = 1.2
	mist.direction = Vector3(0, 1, 0)
	mist.spread = 30.0
	mist.gravity = Vector3(0, -2.0, 0)
	mist.initial_velocity = 1.5
	mist.scale_amount = 0.6
	mist.mesh = quad_mesh(0.6, 0.6, tmat(Color(0.9, 0.95, 1.0), 0.35))
	mist.emission_shape = CPUParticles.EMISSION_SHAPE_SPHERE
	mist.emission_sphere_radius = 1.5
	part(s, mist, 0, 1.0, -2.0)
	return s

func sign(color):
	var s = Spatial.new()
	part(s, wood_cyl(0.08, 0.1, 1.6, Color(0.62, 0.48, 0.32)), 0, 0.8, 0)
	part(s, wood_box(1.4, 0.7, 0.08, color), 0, 1.5, 0)
	return s

func fence(length, color):
	var s = Spatial.new()
	var n = int(length / 2.0)
	for i in range(n + 1):
		part(s, wood_box(0.14, 1.1, 0.14, color), -length / 2.0 + i * 2.0, 0.55, 0)
	part(s, wood_box(length, 0.1, 0.08, color), 0, 0.85, 0)
	part(s, wood_box(length, 0.1, 0.08, color), 0, 0.45, 0)
	return s

func treasure_mound():
	var s = Spatial.new()
	var mound = MeshInstance.new()
	mound.mesh = sphere_mesh(1.0)
	mound.material_override = textured_or_color("res://assets/textures/terrain/mud.jpg", Color(0.65, 0.5, 0.32))
	mound.scale = Vector3(1.2, 0.55, 1.2)
	part(s, mound, 0, 0.35, 0)
	part(s, sphere(0.16, Color(0.9, 0.75, 0.2), true), 0.3, 0.85, 0.2)
	part(s, wood_cyl(0.05, 0.05, 0.8, Color(0.62, 0.5, 0.32)), -0.4, 0.6, -0.3)
	return s

func egg():
	var mi = MeshInstance.new()
	mi.mesh = sphere_mesh(0.14)
	mi.material_override = mat(Color(0.98, 0.95, 0.85))
	mi.scale = Vector3(0.85, 1.1, 0.85)
	return mi

func checkpoint_flag(color):
	var s = Spatial.new()
	part(s, cyl(0.05, 0.06, 3.2, Color(0.9, 0.9, 0.9)), 0, 1.6, 0)
	var flag = box(0.9, 0.55, 0.04, color, true)
	part(s, flag, 0.45, 2.8, 0)
	return s

func beacon():
	var s = Spatial.new()
	part(s, cyl(0.1, 0.14, 9.0, Color(0.9, 0.75, 0.2), true), 0, 4.5, 0)
	part(s, sphere(0.45, Color(1.0, 0.85, 0.3), true), 0, 9.2, 0)
	return s

# ------------------------------- people ---------------------------------

func human(shirt=null, pants=null, skin=null, hat=null):
	if shirt == null:
		shirt = Color(0.4, 0.5, 0.7)
	if pants == null:
		pants = Color(0.25, 0.3, 0.45)
	if skin == null:
		skin = Color(0.85, 0.68, 0.5)
	var s = Spatial.new()
	part(s, sphere(0.22, skin), 0, 1.62, 0)
	part(s, box(0.46, 0.55, 0.26, shirt), 0, 1.1, 0)
	var larm = box(0.14, 0.5, 0.14, shirt)
	larm.name = "LArm"
	part(s, larm, -0.3, 1.1, 0)
	var rarm = box(0.14, 0.5, 0.14, shirt)
	rarm.name = "RArm"
	part(s, rarm, 0.3, 1.1, 0)
	var lleg = box(0.16, 0.55, 0.16, pants)
	lleg.name = "LLeg"
	part(s, lleg, -0.13, 0.28, 0)
	var rleg = box(0.16, 0.55, 0.16, pants)
	rleg.name = "RLeg"
	part(s, rleg, 0.13, 0.28, 0)
	if hat != null:
		part(s, box(0.28, 0.14, 0.28, hat), 0, 1.82, 0)
	return s

func player_mesh():
	return human(Color(0.2, 0.45, 0.75), Color(0.2, 0.25, 0.35), Color(0.85, 0.68, 0.5), Color(0.9, 0.75, 0.25))

# The remainder of the original procedural factory stays in a companion script
# generated below at load time by inheritance is not supported in autoloads.
# Keep these systems lightweight while sharing the improved surface materials.

func quadruped(body_size, body_color, head_size, leg_h, extras):
	var s = Spatial.new()
	var y = leg_h + body_size.y / 2.0
	part(s, box(body_size.x, body_size.y, body_size.z, body_color), 0, y, 0)
	var head = sphere(head_size, body_color)
	part(s, head, 0, y + body_size.y * 0.25, body_size.z / 2.0 + head_size * 0.6)
	for p in [[-body_size.x / 2.0 + 0.08, body_size.z / 2.0 - 0.15], [body_size.x / 2.0 - 0.08, body_size.z / 2.0 - 0.15], [-body_size.x / 2.0 + 0.08, -body_size.z / 2.0 + 0.15], [body_size.x / 2.0 - 0.08, -body_size.z / 2.0 + 0.15]]:
		part(s, box(0.12, leg_h, 0.12, body_color.darkened(0.2)), p[0], leg_h / 2.0, p[1])
	if extras != null:
		if extras.get("tail", false):
			part(s, box(0.08, 0.08, 0.5, body_color.darkened(0.15)), 0, y + 0.05, -body_size.z / 2.0 - 0.25)
		if extras.get("horns", false):
			part(s, box(0.06, 0.25, 0.06, Color(0.75, 0.7, 0.5)), -head_size * 0.7, y + body_size.y * 0.25 + head_size * 0.8, body_size.z / 2.0 + head_size * 0.4)
			part(s, box(0.06, 0.25, 0.06, Color(0.75, 0.7, 0.5)), head_size * 0.7, y + body_size.y * 0.25 + head_size * 0.8, body_size.z / 2.0 + head_size * 0.4)
		if extras.get("beak", false):
			part(s, cone(0.07, 0.22, Color(0.9, 0.6, 0.1)), 0, y + body_size.y * 0.25, body_size.z / 2.0 + head_size * 1.3, 90, 0, 0)
		if extras.get("crest", false):
			part(s, box(0.1, 0.14, 0.24, Color(0.85, 0.2, 0.15)), 0, y + body_size.y * 0.25 + head_size * 0.9, body_size.z / 2.0 + head_size * 0.3)
	return s

func animal_mesh(id):
	if id == "chicken":
		return quadruped(Vector3(0.5, 0.45, 0.6), Color(0.8, 0.65, 0.4), 0.22, 0.25, {"beak": true, "crest": true})
	if id == "duck":
		return quadruped(Vector3(0.55, 0.42, 0.7), Color(0.9, 0.85, 0.55), 0.22, 0.22, {"beak": true})
	if id == "cow":
		return quadruped(Vector3(1.15, 0.75, 1.8), Color(0.75, 0.72, 0.65), 0.38, 0.75, {"tail": true, "horns": true})
	if id == "buffalo":
		return quadruped(Vector3(1.2, 0.8, 1.9), Color(0.25, 0.24, 0.22), 0.42, 0.72, {"tail": true, "horns": true})
	if id == "goat":
		return quadruped(Vector3(0.75, 0.55, 1.1), Color(0.8, 0.75, 0.65), 0.28, 0.52, {"tail": true, "horns": true})
	if id == "pig":
		return quadruped(Vector3(0.9, 0.55, 1.2), Color(0.8, 0.5, 0.48), 0.3, 0.38, {"tail": true})
	if id == "dog":
		return quadruped(Vector3(0.65, 0.5, 1.0), Color(0.5, 0.35, 0.2), 0.28, 0.48, {"tail": true})
	return quadruped(Vector3(0.5, 0.38, 0.75), Color(0.55, 0.52, 0.5), 0.22, 0.35, {"tail": true})

func vehicle_mesh(id, color):
	var s = Spatial.new()
	var length = 2.2
	var width = 1.15
	if id == "bicycle" or id == "motorcycle":
		length = 1.6
		width = 0.35
	elif id == "pickup" or id == "farm_truck" or id == "tractor":
		length = 2.8
		width = 1.3
	elif id == "boat":
		part(s, box(1.3, 0.45, 3.4, color), 0, 0.35, 0)
		part(s, box(0.9, 0.5, 1.1, color.lightened(0.15)), 0, 0.7, -0.4)
		return s
	part(s, box(width, 0.55, length, color), 0, 0.65, 0)
	if id != "bicycle" and id != "motorcycle":
		part(s, box(width * 0.8, 0.55, length * 0.45, color.lightened(0.12)), 0, 1.05, -0.25)
	for x in [-width * 0.55, width * 0.55]:
		for z in [-length * 0.32, length * 0.32]:
			part(s, cyl(0.24, 0.24, 0.18, Color(0.08, 0.08, 0.08)), x, 0.35, z, 0, 0, 90)
	return s

func building_mesh(id):
	var data = ItemDB.building(id)
	var c = data.get("color", Color(0.7, 0.6, 0.45))
	if id == "water_tower":
		var tower = Spatial.new()
		for p in [[-1, -1], [1, -1], [-1, 1], [1, 1]]:
			part(tower, wood_box(0.18, 4.0, 0.18, Color(0.62, 0.48, 0.3)), p[0], 2.0, p[1])
		part(tower, cyl(1.5, 1.5, 1.8, c), 0, 4.5, 0)
		return tower
	return hut(5.5, 4.2, c, c.darkened(0.3))

func crop_mesh(id, growth):
	var s = Spatial.new()
	var c = Color(0.2, 0.55, 0.15)
	if growth >= 0.8:
		c = Color(0.82, 0.72, 0.2)
	for x in [-0.55, 0, 0.55]:
		for z in [-0.55, 0, 0.55]:
			var plant = cone(0.12 + growth * 0.08, 0.3 + growth * 0.9, c)
			part(s, plant, x, 0.15 + growth * 0.45, z)
	return s

func interior(kind):
	var s = Spatial.new()
	part(s, wood_box(10.0, 0.3, 10.0, Color(0.72, 0.58, 0.42)), 0, -0.15, 0)
	for p in [[0, 1.5, -5], [0, 1.5, 5], [-5, 1.5, 0], [5, 1.5, 0]]:
		var w = 10.0 if p[0] == 0 else 0.25
		var d = 0.25 if p[0] == 0 else 10.0
		part(s, wood_box(w, 3.0, d, Color(0.82, 0.72, 0.55)), p[0], p[1], p[2])
	return s
