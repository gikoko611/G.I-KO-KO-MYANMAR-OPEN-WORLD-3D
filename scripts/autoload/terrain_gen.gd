extends Node
# Deterministic terrain generator for a streamed Myanmar-inspired world.
# Regions stay mathematical, so expanding the map does not add RAM-resident
# heightmaps. Chunk meshes are still generated only around the player.

const WATER_Y = 0.7
const CHUNK = 48.0
const GRID = 12
const WORLD_HALF = 480.0

# Region centres: legacy valley, Bagan plains, Shan highlands and Yangon.
const BAGAN_CENTER = Vector2(280.0, 30.0)
const SHAN_CENTER = Vector2(245.0, 300.0)
const SHAN_LAKE_CENTER = Vector2(205.0, 335.0)
const YANGON_CENTER = Vector2(-300.0, 225.0)

# [x, z, radius, height] - flattened play areas.
const FLAT_REGIONS = [
	[0.0, 60.0, 45.0, 3.0], [-110.0, 30.0, 40.0, 3.0],
	[160.0, 40.0, 50.0, 3.0], [120.0, 158.0, 18.0, 14.0],
	[-60.0, -95.0, 35.0, 0.4], [-85.0, -5.0, 30.0, 3.0],
	[-160.0, -100.0, 16.0, 1.2],
	[280.0, 30.0, 82.0, 2.4], [245.0, 300.0, 36.0, 18.0],
	[205.0, 335.0, 21.0, 1.0], [-300.0, 225.0, 92.0, 2.6],
	[-300.0, 300.0, 22.0, 8.0]
]

# Road segments [ax, az, bx, bz]. They connect every region.
const ROAD_SEGS = [
	[-110.0, 30.0, 0.0, 60.0], [0.0, 60.0, 160.0, 40.0],
	[160.0, 40.0, 120.0, 160.0], [-110.0, 30.0, -160.0, -84.0],
	[-160.0, -84.0, -160.0, -100.0], [-110.0, 30.0, -85.0, -5.0],
	[160.0, 40.0, 280.0, 30.0], [120.0, 158.0, 245.0, 300.0],
	[245.0, 300.0, 205.0, 335.0], [-110.0, 30.0, -300.0, 225.0],
	[-300.0, 225.0, -300.0, 300.0]
]

var n_base
var n_hill
var n_tree
var n_color

func _ready():
	randomize()
	n_base = OpenSimplexNoise.new()
	n_base.seed = 1337
	n_base.octaves = 3
	n_base.period = 90.0
	n_base.persistence = 0.5
	n_hill = OpenSimplexNoise.new()
	n_hill.seed = 777
	n_hill.octaves = 2
	n_hill.period = 45.0
	n_tree = OpenSimplexNoise.new()
	n_tree.seed = 9001
	n_tree.octaves = 1
	n_tree.period = 12.0
	n_color = OpenSimplexNoise.new()
	n_color.seed = 4242
	n_color.octaves = 1
	n_color.period = 18.0

func smoothstep01(t):
	t = clamp(t, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

func _circle_weight(x, z, center, radius):
	return smoothstep01(1.0 - Vector2(x, z).distance_to(center) / radius)

func region_id(x, z):
	var p = Vector2(x, z)
	if p.distance_to(BAGAN_CENTER) < 100.0:
		return "bagan"
	if p.distance_to(SHAN_CENTER) < 115.0:
		return "shan"
	if p.distance_to(YANGON_CENTER) < 115.0:
		return "yangon"
	if abs(z - river_z(x)) < 32.0:
		return "irrawaddy"
	return "countryside"

func river_z(x):
	return -55.0 + 30.0 * sin(x * 0.012)

func height(x, z):
	var h = 3.0 + n_base.get_noise_2d(x, z) * 2.2
	var hh = n_hill.get_noise_2d(x, z)
	if hh > 0.15:
		h += (hh - 0.15) * 22.0
	# Original peak plus a broader Shan mountain mass.
	var old_peak = Vector2(x - 230.0, z - 150.0).length()
	if old_peak < 95.0:
		h += smoothstep01(1.0 - old_peak / 95.0) * 36.0
	var shan_d = Vector2(x, z).distance_to(SHAN_CENTER)
	if shan_d < 125.0:
		h += smoothstep01(1.0 - shan_d / 125.0) * (18.0 + max(0.0, hh) * 18.0)
	# Bagan and Yangon are intentionally flatter and cheaper to navigate.
	var bagan_w = _circle_weight(x, z, BAGAN_CENTER, 112.0)
	h = lerp(h, 2.4 + n_base.get_noise_2d(x * 0.8, z * 0.8) * 0.45, bagan_w * 0.85)
	var yangon_w = _circle_weight(x, z, YANGON_CENTER, 120.0)
	h = lerp(h, 2.6 + n_base.get_noise_2d(x, z) * 0.35, yangon_w * 0.9)
	# Flatten landmark and village pads.
	for r in FLAT_REGIONS:
		var fd = Vector2(x - r[0], z - r[1]).length()
		if fd < r[2] + 18.0:
			var ft = smoothstep01((r[2] + 18.0 - fd) / 18.0)
			h = lerp(h, r[3], ft)
	# Legacy river and stream.
	var rz = river_z(x)
	var dr = abs(z - rz)
	if dr < 14.0 and abs(x + 160.0) > 8.0:
		h = lerp(h, -1.6, smoothstep01(1.0 - dr / 14.0))
	var sd = dist_to_seg(x, z, 40.0, 100.0, 30.0, -40.0)
	if sd < 7.0:
		h = lerp(h, -1.2, smoothstep01(1.0 - sd / 7.0))
	# Original lake and island.
	var old_lake = Vector2(x + 160.0, z + 150.0).length()
	if old_lake < 60.0:
		h = lerp(h, -4.0, smoothstep01(1.0 - old_lake / 60.0))
	var island = Vector2(x + 160.0, z + 130.0).length()
	if island < 9.0:
		h = lerp(h, 1.6, smoothstep01(1.0 - island / 9.0))
	# Shan lake with a walkable hillside village rim.
	var shan_lake = Vector2(x, z).distance_to(SHAN_LAKE_CENTER)
	if shan_lake < 39.0:
		h = lerp(h, -2.8, smoothstep01(1.0 - shan_lake / 39.0))
	if abs(x + 160.0) <= 8.0 and z > -100.0 and z < -64.0:
		h = lerp(h, max(h, 1.3), smoothstep01(1.0 - abs(x + 160.0) / 8.0))
	return h

func dist_to_seg(px, pz, ax, az, bx, bz):
	var abx = bx - ax
	var abz = bz - az
	var denom = abx * abx + abz * abz
	if denom < 0.0001:
		return Vector2(px - ax, pz - az).length()
	var t = clamp(((px - ax) * abx + (pz - az) * abz) / denom, 0.0, 1.0)
	return Vector2(px - (ax + abx * t), pz - (az + abz * t)).length()

func road_dist(x, z):
	var best = 99999.0
	for seg in ROAD_SEGS:
		best = min(best, dist_to_seg(x, z, seg[0], seg[1], seg[2], seg[3]))
	return best

func color_at(x, z, h):
	var n = n_color.get_noise_2d(x, z)
	var c = Color(0.36 + n * 0.08, 0.5 + n * 0.06, 0.22)
	var region = region_id(x, z)
	if region == "bagan":
		c = Color(0.62 + n * 0.05, 0.39 + n * 0.04, 0.19)
	elif region == "shan":
		c = Color(0.23 + n * 0.04, 0.39 + n * 0.05, 0.2)
	elif region == "yangon":
		c = Color(0.34 + n * 0.03, 0.43 + n * 0.04, 0.25)
	if h < WATER_Y - 0.3:
		c = Color(0.2, 0.3, 0.35)
	elif h < WATER_Y + 0.35:
		c = Color(0.76, 0.7, 0.5)
	if h > 22.0:
		c = Color(0.55 + n * 0.1, 0.55 + n * 0.1, 0.58)
	if road_dist(x, z) < 4.5:
		c = Color(0.52, 0.35, 0.22) if region == "bagan" else Color(0.52, 0.45, 0.35)
	return c

# RGBA stores laterite, mud, sand and rock weights. Grass is the remainder.
func texture_weights(x, z, h):
	var road = smoothstep01(1.0 - road_dist(x, z) / 7.0)
	var bagan = _circle_weight(x, z, BAGAN_CENTER, 115.0) * 0.9
	var laterite = max(road, bagan)
	var farm_mud = _circle_weight(x, z, Vector2(0.0, 60.0), 52.0) * 0.58
	var mud = farm_mud * (1.0 - laterite)
	var sand = smoothstep01(1.0 - (h - WATER_Y) / 1.25)
	sand *= (1.0 - laterite) * (1.0 - mud)
	var rock = smoothstep01((h - 14.0) / 11.0)
	rock *= (1.0 - laterite) * (1.0 - mud) * (1.0 - sand)
	var total = laterite + mud + sand + rock
	if total > 0.98:
		var scale = 0.98 / total
		laterite *= scale
		mud *= scale
		sand *= scale
		rock *= scale
	return Color(laterite, mud, sand, rock)

func is_water(x, z):
	return height(x, z) < WATER_Y - 0.05

func in_flat_region(x, z, margin):
	for r in FLAT_REGIONS:
		if Vector2(x - r[0], z - r[1]).length() < r[2] + margin:
			return true
	return false

func prop_at(x, z):
	var h = height(x, z)
	if h < 1.0 or h > 28.0 or road_dist(x, z) < 6.0 or in_flat_region(x, z, -8.0):
		return ""
	var n = n_tree.get_noise_2d(x, z)
	var region = region_id(x, z)
	if region == "bagan":
		if n < -0.35:
			return "rock"
		if n > 0.48:
			return "palm"
		return "grass" if n > 0.12 else ""
	if region == "shan":
		if n > 0.15:
			return "tree"
		if n < -0.42:
			return "rock"
		return "grass"
	if region == "yangon":
		return "palm" if n > 0.34 else ("grass" if n > -0.08 else "")
	if abs(z - river_z(x)) < 26.0 and z > river_z(x) and n > 0.05:
		return "palm"
	if n > 0.35:
		return "tree"
	if n < -0.45 and h > 6.0:
		return "rock"
	if h > 1.2 and h < 6.0 and n > -0.1:
		return "grass"
	return ""

func rock_at(x, z):
	return prop_at(x, z) == "rock"
