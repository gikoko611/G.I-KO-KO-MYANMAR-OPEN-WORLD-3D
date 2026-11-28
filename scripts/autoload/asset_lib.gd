extends Node
# Optional CC0 asset bridge. Procedural fallbacks keep the project editable
# before the fetch script is run.
const ROOT = "res://assets/textures/"
const TERRAIN_ATLAS = ROOT + "generated/terrain_atlas.png"
const BARK = ROOT + "props/bark.jpg"
const PLANKS = ROOT + "props/planks.jpg"
var _textures = {}
var _materials = {}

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
