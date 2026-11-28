extends MeshInstance
# One streamed terrain chunk: heightmap mesh, GLES2 atlas material, collision
# and MultiMesh-scattered props. LOW uses vertex colours and no texture reads.

var _terrain_material = null

func setup(cx, cz):
	var origin = Vector3(cx * TerrainGen.CHUNK, 0, cz * TerrainGen.CHUNK)
	_build_mesh(origin)
	_build_collision()
	_scatter(origin)

func _build_mesh(origin):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var g = TerrainGen.GRID
	var step = TerrainGen.CHUNK / g
	for j in range(g + 1):
		for i in range(g + 1):
			var lx = i * step
			var lz = j * step
			var wx = origin.x + lx
			var wz = origin.z + lz
			var h = TerrainGen.height(wx, wz)
			st.add_color(TerrainGen.color_at(wx, wz, h))
			# Global world-space UVs keep patterns aligned across streamed chunks.
			st.add_uv(Vector2(wx, wz) / 7.5)
			st.add_uv2(TerrainGen.texture_weights(wx, wz, h))
			st.add_vertex(Vector3(lx, h, lz))
	for j in range(g):
		for i in range(g):
			var a = j * (g + 1) + i
			var b = a + 1
			var c = a + g + 1
			var d = c + 1
			st.add_index(a)
			st.add_index(c)
			st.add_index(b)
			st.add_index(b)
			st.add_index(c)
			st.add_index(d)
	st.generate_normals()
	mesh = st.commit()
	_terrain_material = _make_terrain_material()
	material_override = _terrain_material

func _make_terrain_material():
	var atlas = AssetLib.terrain_atlas()
	if atlas == null:
		return Props.mat(Color(1, 1, 1))
	var shader = Shader.new()
	shader.code = """
shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
uniform sampler2D terrain_atlas : hint_albedo;
uniform bool use_textures = true;
uniform float saturation = 0.86;

vec3 tile(sampler2D atlas, vec2 tiled_uv, float tile_index) {
	vec2 local_uv = fract(tiled_uv);
	float col = mod(tile_index, 3.0);
	float row = floor(tile_index / 3.0);
	vec2 uv = (vec2(col, row) + local_uv) / vec2(3.0, 2.0);
	return texture(atlas, uv).rgb;
}

void fragment() {
	if (!use_textures) {
		ALBEDO = COLOR.rgb;
		ROUGHNESS = 1.0;
		return;
	}
	vec4 w = UV2;
	float road = clamp(1.0 - w.r - w.g - w.b - w.a, 0.0, 1.0);
	vec3 detail = tile(terrain_atlas, UV, 0.0) * w.r;
	detail += tile(terrain_atlas, UV, 1.0) * w.g;
	detail += tile(terrain_atlas, UV, 2.0) * w.b;
	detail += tile(terrain_atlas, UV, 3.0) * w.a;
	detail += tile(terrain_atlas, UV, 4.0) * road;
	float luma = dot(detail, vec3(0.299, 0.587, 0.114));
	detail = mix(vec3(luma), detail, saturation);
	ALBEDO = mix(COLOR.rgb, detail, 0.68);
	ROUGHNESS = 0.95;
}
"""
	var material = ShaderMaterial.new()
	material.shader = shader
	material.set_shader_param("terrain_atlas", atlas)
	material.set_shader_param("use_textures", GameState.terrain_textures_enabled())
	material.set_shader_param("saturation", 0.82 if GameState.graphics == 1 else 0.9)
	return material

func _build_collision():
	var shape = mesh.create_trimesh_shape()
	if shape == null:
		return
	var cs = CollisionShape.new()
	cs.shape = shape
	var body = StaticBody.new()
	body.add_child(cs)
	add_child(body)

func _scatter(origin):
	seed(int(origin.x) * 731 + int(origin.z) * 911 + 17)
	var density = clamp(GameState.prop_density(), 0.15, 1.0)
	var buckets = {"tree": [], "palm": [], "rock": [], "grass": []}
	for j in range(8):
		for i in range(8):
			if randf() > density:
				continue
			var wx = origin.x + (i + randf()) * 6.0
			var wz = origin.z + (j + randf()) * 6.0
			var pt = TerrainGen.prop_at(wx, wz)
			if pt == "" or not buckets.has(pt):
				continue
			var h = TerrainGen.height(wx, wz)
			buckets[pt].append([wx - origin.x, h, wz - origin.z])
	# trees: trunk + canopy
	var trunk_m = Props.tree_trunk_mesh()
	var canopy_m = Props.tree_canopy_mesh()
	_trunk_canopy(trunk_m, canopy_m, buckets["tree"], Color(0.4, 0.28, 0.16), Color(0.16, 0.42, 0.14), 3.6)
	_trunk_canopy(Props.palm_trunk_mesh(), cone_mesh_palm(), buckets["palm"], Color(0.45, 0.35, 0.2), Color(0.2, 0.5, 0.18), 4.6)
	# rocks
	var rocks = []
	for p in buckets["rock"]:
		var sc = rand_range(0.5, 1.4)
		rocks.append(Transform(Basis(Vector3(sc, sc * 0.7, sc)), Vector3(p[0], p[1] + sc * 0.35, p[2])))
	_multimesh(Props.sphere_mesh(1.0), Props.rock_material(Color(0.7, 0.7, 0.72)), rocks)
	# grass
	var grass = []
	for p in buckets["grass"]:
		grass.append(Transform(Basis(), Vector3(p[0], p[1] + 0.25, p[2])))
	_multimesh(Props.cone_mesh(0.14, 0.55), Props.mat(Color(0.3, 0.55, 0.2)), grass)

func cone_mesh_palm():
	return Props.cone_mesh(1.3, 1.6)

func _trunk_canopy(trunk_m, canopy_m, spots, trunk_c, canopy_c, canopy_y):
	var trunks = []
	var canopies = []
	for p in spots:
		var sc = rand_range(0.8, 1.25)
		trunks.append(Transform(Basis(Vector3(sc, sc, sc)), Vector3(p[0], p[1] + 2.0 * sc, p[2])))
		canopies.append(Transform(Basis(Vector3(sc, sc, sc)), Vector3(p[0], p[1] + canopy_y, p[2])))
	_multimesh(trunk_m, Props.bark_material(trunk_c), trunks)
	_multimesh(canopy_m, Props.mat(canopy_c), canopies)

func _multimesh(source_mesh, material, transforms):
	if transforms.size() == 0:
		return
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = source_mesh
	mm.instance_count = transforms.size()
	for i in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
	var mmi = MultiMeshInstance.new()
	mmi.multimesh = mm
	mmi.material_override = material
	add_child(mmi)
