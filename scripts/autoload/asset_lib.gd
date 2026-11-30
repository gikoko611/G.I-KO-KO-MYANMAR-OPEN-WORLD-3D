extends Node
# Optional CC0 asset bridge. Procedural fallbacks keep the project editable
# before the fetch script is run.

const ROOT = "res://assets/textures/"
const TERRAIN_ATLAS = ROOT + "generated/terrain_atlas.png"
const BARK = ROOT + "props/bark.jpg"
const PLANKS = ROOT + "props/planks.jpg"

const TERRAIN_SHADER = """
shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

uniform sampler2D terrain_atlas : hint_albedo;

vec3 atlas_tile(vec2 tiled_uv, vec2 cell) {
	vec2 inset = mix(vec2(0.008), vec2(0.992), fract(tiled_uv));
	vec2 atlas_uv = (cell + inset) / vec2(3.0, 2.0);
	return texture(terrain_atlas, atlas_uv).rgb;
}

void fragment() {
	vec4 weights = max(COLOR, vec4(0.0));
	float grass_w = max(0.0, 1.0 - dot(weights, vec4(1.0)));
	float total = max(0.001, grass_w + dot(weights, vec4(1.0)));
	grass_w /= total;
	weights /= total;

	vec3 grass = atlas_tile(UV, vec2(0.0, 0.0));
	vec3 laterite = atlas_tile(UV, vec2(1.0, 0.0));
	vec3 mud = atlas_tile(UV, vec2(2.0, 0.0));
	vec3 sand = atlas_tile(UV, vec2(0.0, 1.0));
	vec3 rock = atlas_tile(UV, vec2(1.0, 1.0));

	ALBEDO = grass * grass_w + laterite * weights.r + mud * weights.g + sand * weights.b + rock * weights.a;
	ROUGHNESS = 0.94;
}
"""

var _textures = {}
var _materials = {}
var _terrain_material = null

func texture(path):
	if _textures.has(path):
		return _textures[path]
	if not ResourceLoader.exists(path):
		return null
	var tex = load(path)
	_textures[path] = tex
	return tex

func terrain_atlas():
	return texture(TERRAIN_ATLAS)

func terrain_material():
	if _terrain_material != null:
		return _terrain_material
	var atlas = terrain_atlas()
	if atlas == null:
		return null
	var shader = Shader.new()
	shader.code = TERRAIN_SHADER
	var material = ShaderMaterial.new()
	material.shader = shader
	material.set_shader_param("terrain_atlas", atlas)
	_terrain_material = material
	return _terrain_material

func textured_material(path, tint=Color(1, 1, 1, 1), scale=Vector3(1, 1, 1)):
	var key = path + tint.to_html() + str(scale)
	if _materials.has(key):
		return _materials[key]
	var tex = texture(path)
	if tex == null:
		return null
	var material = SpatialMaterial.new()
	material.albedo_texture = tex
	material.albedo_color = tint
	material.uv1_scale = scale
	material.roughness = 0.9
	_materials[key] = material
	return material

func bark_material(tint):
	return textured_material(BARK, tint, Vector3(1.0, 2.5, 1.0))

func plank_material(tint):
	return textured_material(PLANKS, tint, Vector3(2.0, 2.0, 2.0))
