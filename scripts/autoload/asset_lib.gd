extends Node
# Optional external asset bridge. The game remains playable with procedural
# materials if source textures have not been fetched yet.

const ROOT = "res://assets/textures/"
const TERRAIN_ATLAS = ROOT + "generated/terrain_atlas.png"
const TERRAIN_META = ROOT + "generated/terrain_atlas.json"
const BARK = ROOT + "props/bark.jpg"
const PLANKS = ROOT + "props/planks.jpg"

var _textures = {}
var _materials = {}

func available(path):
	return ResourceLoader.exists(path)

func texture(path):
	if _textures.has(path):
		return _textures[path]
	if not available(path):
		return null
	var tex = load(path)
	_textures[path] = tex
	return tex

func terrain_atlas():
	return texture(TERRAIN_ATLAS)

func textured_material(path, tint=Color(1, 1, 1, 1), scale=Vector3(1, 1, 1)):
	var key = path + ":" + tint.to_html() + ":" + str(scale)
	if _materials.has(key):
		return _materials[key]
	var tex = texture(path)
	if tex == null:
		return null
	var m = SpatialMaterial.new()
	m.albedo_texture = tex
	m.albedo_color = tint
	m.uv1_scale = scale
	m.roughness = 0.9
	_materials[key] = m
	return m

func bark_material(tint=Color(1, 1, 1, 1)):
	return textured_material(BARK, tint, Vector3(1.0, 2.5, 1.0))

func plank_material(tint=Color(1, 1, 1, 1)):
	return textured_material(PLANKS, tint, Vector3(2.0, 2.0, 2.0))
