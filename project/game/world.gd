class_name World
extends Node3D


const N: int = 209
const CELL: float = 1.5
const ORG: float = -156.0
const EDGE: float = 130.0
const CALM: float = 0.8
const CHESTS: int = 12
const CHESTS_NEAR: int = 4
const GUMBALLS: int = 2

const ADRIFT: PackedStringArray = ["clock", "teapot", "cottage", "bench", "gramophone", "bedlamp", "slipper", "parasol", "hatstand", "rockhorse", "bedpost", "hotbottle", "carousel", "harp", "bigtap", "shelves"]

const SOLID: Dictionary = {
	"mesa1": [[0.0, 0.0, 3.8, 6.0], [2.2, 1.0, 3.1, 3.2], [-2.4, -1.4, 2.7, 9.0]], "mesa2": [[0.0, 0.0, 2.6, 12.0], [1.8, 0.8, 2.3, 4.5], [-1.4, 1.2, 2.0, 7.0]], "mesa3": [[0.0, 0.0, 3.0, 1.6], [1.4, 0.4, 1.8, 2.8]],
	"dune1": [[0.0, 0.0, 2.7, 10.6], [-2.0, 0.6, 2.4, 4.0]], "dune2": [[0.0, 0.0, 2.0, 7.0]], "dune3": [[0.0, 0.0, 2.8, 1.4], [-1.6, 0.6, 1.8, 2.6]],
	"bog1": [[0.0, 0.0, 3.2, 4.0], [-1.8, 1.0, 2.3, 7.4]], "bog2": [[0.0, 0.0, 2.8, 1.6], [1.4, 0.4, 1.6, 3.0]], "lune1": [[0.0, 0.0, 2.5, 9.0], [1.8, 0.8, 2.1, 4.0], [-1.6, -0.8, 1.9, 6.0]], "lune2": [[0.0, 0.0, 2.7, 1.6], [1.0, 0.4, 1.7, 3.0]],
	"arch": [[-6.6, 0.3, 1.9, 9.0], [6.9, 0.1, 1.7, 7.0]], "shroom": [[0.0, 0.0, 0.5, 5.0]], "lampshroom": [[0.0, 0.0, 0.5, 4.6]], "pillowcactus": [[0.0, 0.0, 0.85, 4.4]],
	"column": [[0.0, 0.0, 0.95, 5.6]], "oak": [[0.0, 0.0, 0.55, 5.6]], "pine": [[0.0, 0.0, 0.45, 5.6]], "deadtree": [[0.0, 0.0, 0.5, 4.2]], "grave": [[0.0, 0.0, 0.55, 1.75]], "pumpkin": [[0.0, 0.0, 0.8, 1.1]],
	"ruin": [[-3.0, 0.0, 0.6, 4.4], [-1.7, 0.0, 0.6, 5.0], [1.7, 0.0, 0.6, 5.0], [3.0, 0.0, 0.6, 4.4]], "halo": [[0.0, 0.0, 1.6, 1.0]],
	"ringtower": [[0.0, 0.0, 2.8, 1.75], [0.0, 0.0, 2.35, 3.4], [0.0, 0.0, 1.9, 4.95], [0.0, 0.0, 1.5, 6.3], [0.0, 0.0, 0.9, 9.4]], "topper": [[0.9, 0.0, 2.6, 3.4], [-1.0, 0.0, 1.9, 5.0]], "skittle": [[0.0, 0.0, 0.72, 3.8]], "pinwheel": [[0.0, 0.0, 0.35, 4.6]],
	"teapot": [[0.0, 0.0, 2.9, 5.2], [0.0, 0.0, 1.7, 6.0]], "dishes": [[0.0, 0.0, 2.9, 2.4], [0.3, 0.0, 1.8, 5.2]], "fork": [[0.0, 0.0, 0.45, 4.6]], "cake": [[0.6, 0.0, 1.5, 3.3]], "spool": [[0.0, 0.0, 2.8, 0.9], [0.0, 0.0, 2.3, 7.5]], "thimble": [[0.0, 0.0, 2.6, 2.0], [0.0, 0.0, 2.1, 6.0]], "buttons": [[0.0, 0.0, 1.0, 2.6]], "pegs": [[0.0, 0.0, 0.7, 4.8]],
	"bigtap": [[0.0, 0.0, 1.6, 2.5], [0.0, 0.2, 1.0, 8.6]], "shampoo": [[0.0, 0.0, 2.4, 4.0], [0.0, 0.0, 1.9, 6.4], [0.0, 0.0, 0.9, 7.6]], "sponge": [[-0.5, 0.0, 1.0, 1.7], [0.5, 0.0, 1.0, 1.7]], "plunger": [[0.0, 0.0, 1.1, 1.3], [0.0, 0.0, 0.35, 5.0]],
	"oldtrunk": [[-1.7, 0.0, 2.0, 3.3], [1.7, 0.0, 2.0, 3.3], [0.0, -1.0, 2.0, 5.0]], "gramophone": [[0.0, 0.0, 2.3, 3.0]], "boxpile": [[0.0, 0.0, 1.4, 1.8], [0.0, 0.0, 1.0, 3.3]], "hatstand": [[0.0, 0.2, 0.5, 5.2]],
	"cottage": [[-1.4, 1.1, 1.7, 4.4], [1.4, 1.1, 1.7, 4.4], [-1.4, -1.1, 1.7, 4.4], [1.4, -1.1, 1.7, 4.4], [0.0, 0.0, 2.2, 6.6]], "snowpine": [[0.0, 0.0, 0.7, 3.0], [0.0, 0.0, 1.6, 6.0]], "candycane": [[0.0, 0.0, 0.42, 5.0]], "bauble": [[0.0, 0.0, 1.25, 2.4]],
	"cumulus": [[0.0, 0.0, 4.0, 3.2], [0.4, 0.0, 2.4, 7.0]], "harp": [[-2.4, 0.0, 1.3, 8.4], [0.4, 0.0, 0.9, 3.2]], "quill": [[0.0, 0.0, 0.4, 5.6]], "nightbell": [[0.0, 0.0, 0.35, 4.8]], "bedlamp": [[0.0, 0.0, 1.8, 0.6], [0.0, 0.0, 1.3, 8.4]], "curtain": [[-3.7, 0.0, 1.1, 9.6], [3.7, 0.0, 1.1, 9.6]], "sunflower": [[0.0, 0.0, 0.35, 6.4]], "toothbrush": [[0.0, 0.0, 0.45, 6.8]],
	"bigtop": [[0.0, 0.0, 3.8, 4.4], [0.0, 0.0, 1.8, 7.0]], "carousel": [[0.0, 0.0, 3.4, 0.7], [0.0, 0.0, 3.3, 5.4]], "lollipop": [[0.0, 0.0, 0.4, 5.8]], "balloons": [[0.0, 0.0, 0.6, 1.4]], "bookstack": [[0.0, 0.0, 2.6, 3.2], [0.0, 0.0, 1.9, 6.4]], "shelves": [[-1.9, 0.0, 1.1, 9.4], [0.0, 0.0, 1.1, 9.4], [1.9, 0.0, 1.1, 9.4]], "candles": [[0.0, 0.0, 1.0, 2.8]], "inkpot": [[0.0, 0.0, 1.0, 2.0]],
	"bedpost": [[0.0, 0.0, 1.8, 2.4], [0.0, 0.0, 1.3, 11.4]], "slipper": [[0.0, 1.4, 1.9, 2.6], [0.0, -1.2, 1.8, 2.2]], "dustpile": [[0.0, 0.0, 1.5, 2.2]], "lostsock": [[0.0, 0.3, 0.8, 4.4]], "angel": [[0.0, 0.0, 0.9, 1.2]],
	"stall": [[-1.4, 0.35, 0.65, 1.2], [-0.45, 0.35, 0.65, 1.2], [0.45, 0.35, 0.65, 1.2], [1.4, 0.35, 0.65, 1.2]], "well": [[0.0, 0.0, 1.2, 1.2]], "milkbar": [[0.0, 0.0, 0.95, 2.9]], "jukebox": [[0.0, 0.0, 0.95, 2.8]], "piggybank": [[0.0, 0.0, 0.85, 1.7]],
	"castle": [[0.0, 0.0, 2.2, 5.0]], "kelp": [[0.0, 0.0, 0.4, 5.0]], "sunkchest": [[-0.9, 0.0, 1.4, 2.6], [0.9, 0.0, 1.4, 2.6]], "rook": [[0.0, 0.0, 1.7, 1.0], [0.0, 0.0, 1.2, 5.2]], "bigdie": [[0.0, 0.0, 1.9, 3.2]], "cardtent": [[-1.0, 0.0, 0.9, 2.4], [1.0, 0.0, 0.9, 2.4], [0.0, 0.0, 0.9, 4.0]], "pail": [[0.0, 0.0, 2.0, 3.5]], "starbloom": [[0.0, 0.0, 0.35, 4.8]], "moonfence": [[-2.4, 0.0, 0.7, 2.2], [-0.8, 0.0, 0.7, 2.2], [0.8, 0.0, 0.7, 2.2], [2.4, 0.0, 0.7, 2.0]],
	"machine": [[-0.8, 0.0, 1.5, 7.0], [0.8, 0.0, 1.5, 7.0]], "washline": [[-3.4, 0.0, 0.35, 4.8], [3.4, 0.0, 0.35, 4.8]], "soapbox": [[-0.5, 0.0, 0.8, 3.6], [0.5, 0.0, 0.8, 3.6]], "toadstool": [[0.0, 0.0, 0.7, 5.0]], "wateringcan": [[0.0, 0.0, 1.8, 3.9]], "flowerpot": [[0.0, 0.0, 1.15, 1.6]], "schooldesk": [[-1.3, 0.0, 1.3, 3.45], [1.3, 0.0, 1.3, 3.45], [0.2, 2.9, 0.9, 1.85]], "blackboard": [[-2.8, 0.0, 0.9, 6.4], [0.0, 0.0, 0.9, 6.4], [2.8, 0.0, 0.9, 6.4], [-1.4, 0.0, 0.9, 6.4], [1.4, 0.0, 0.9, 6.4]], "bigapple": [[0.0, 0.0, 1.5, 2.6]],
	"chest": [[0.0, 0.0, 0.6, 1.0]], "hamper": [[0.0, 0.0, 0.8, 1.6]], "smallbell": [[0.0, 0.0, 0.6, 1.3]], "oddoor": [[-0.55, 0.0, 0.45, 3.0], [0.55, 0.0, 0.45, 3.0]], "bigchest": [[0.0, 0.0, 1.0, 1.7]], "moonchest": [[0.0, 0.0, 1.0, 1.7]], "gong": [[-2.5, 0.0, 0.5, 5.0], [2.5, 0.0, 0.5, 5.0]], "shrine": [[0.0, 0.0, 0.9, 2.6]], "gumball": [[0.0, 0.0, 0.55, 2.2]], "bench": [[0.0, 0.0, 0.9, 1.0]], "deal": [[0.0, 0.0, 1.1, 1.4]], "gate": [[-2.6, 0.0, 0.5, 3.0], [2.6, 0.0, 0.5, 3.0]]}


const LAND: PackedStringArray = ["mesa1", "mesa2", "mesa3", "dune1", "dune2", "dune3", "bog1", "bog2", "lune1", "lune2", "arch", "islet", "cumulus"]

var stage: Dictionary
var horde: Horde
var rng: = RandomNumberGenerator.new()
var gong_at: Vector3
var islets: Array[Vector3] = []
var _walk: Dictionary = {}
var page_at: Vector3
var door_at: = Vector3.INF
var spots: Array[Dictionary] = []
var heights: ImageTexture
var _h: = PackedFloat32Array()
var _n1: = FastNoiseLite.new()
var _n2: = FastNoiseLite.new()
var open_view: bool = false
var _taken: Array[Vector3] = []
var _flat: Array[Vector4] = []
var _groups: Dictionary = {}
var _walls: Array[Array] = []
static var _warm: Dictionary = {}
static var _mats: Dictionary = {}
static var _tris: Dictionary = {}
static var _meshes: Dictionary = {}


func build(s: Dictionary, seed_: int, h: Horde) -> void:
	stage = s
	horde = h
	rng.seed = seed_
	_n1.seed = seed_
	_n1.frequency = 0.0115
	_n1.fractal_octaves = 3
	_n2.seed = seed_ + 9
	_n2.frequency = 0.021
	_n2.fractal_octaves = 2
	var a: float = rng.randf() * TAU
	rng_turn = a
	var far: float = rng.randf_range(72.0, 98.0)
	var g: = Vector2(cos(a), sin(a)) * far
	_flat = [Vector4(0, 0, 13, 0), Vector4(g.x, g.y, 27, 0)]
	for k: int in _flat.size():
		_flat[k].w = clampf(_raw(_flat[k].x, _flat[k].y), -5.0, 22.0)
	_land()
	gong_at = _on(g.x, g.y)
	_taken = [Vector3(0, 0, 9), Vector3(g.x, g.y, 17)]
	var climbs: bool = not stage.has("tall") and not open_view and not stage.has("flat_out")
	if climbs:
		_stair_foot()
	_scenery()
	if stage.has("tall"):
		_tower()
	elif climbs:
		_stair()
	_paths_on_foot()
	_useful()
	_show_groups()
	_adrift()
	_grass()
	_air()



func _raw(x: float, z: float) -> float:
	var k: float = float(stage["bumps"])
	var n: float = _n1.get_noise_2d(x, z)
	var fine: float = _n2.get_noise_2d(x * 2.0, z * 2.0)
	var r: float = Vector2(x, z).length()
	match str(stage.get("shape", "")):
		"hills":
			var a: float = n * 20.0
			return a + maxf(0.0, _n2.get_noise_2d(x * 0.8, z * 0.8) - 0.12) * 16.0 + fine * 0.9
		"craters":
			var y: float = n * 5.0
			for c: Vector3 in _holes(9, 13.0, 27.0, 34.0):
				var d: float = Vector2(x - c.x, z - c.y).length() / c.z
				y += (pow(minf(d, 1.0), 2.4) - 1.0) * c.z * 0.42 * (1.0 if d < 1.0 else 0.0) + c.z * 0.26 * exp(- pow((d - 1.0) * 4.2, 2.0))
			return y + fine * 0.7
		"boards":
			var c: = Vector2(floorf(x / 26.0 + 0.5), floorf(z / 26.0 + 0.5))
			var f: = Vector2(x / 26.0 + 0.5 - c.x, z / 26.0 + 0.5 - c.y)
			var here: float = _board(c)
			var ax: float = smoothstep(0.86, 1.0, f.x) if posmod(int(c.x + c.y), 2) == 0 else smoothstep(0.55, 1.0, f.x)
			var az: float = smoothstep(0.86, 1.0, f.y) if posmod(int(c.x - c.y), 3) != 0 else smoothstep(0.55, 1.0, f.y)
			return lerpf(lerpf(here, _board(c + Vector2(1, 0)), ax), lerpf(_board(c + Vector2(0, 1)), _board(c + Vector2(1, 1)), ax), az)
		"tables":
			var t: float = smoothstep(-0.1, 0.06, n) * 7.5 + smoothstep(0.2, 0.3, n) * 5.5
			return t - smoothstep(0.16, 0.05, absf(_n2.get_noise_2d(x * 0.55 + 90.0, z * 0.55))) * 4.0 * smoothstep(20.0, 40.0, r) + fine * 0.6
		"basin":
			var a: float = clampf(r / EDGE, 0.0, 1.0)
			return pow(a, 1.7) * 26.0 - 6.0 + sin(r * 0.17 + n * 3.0) * 2.4 * smoothstep(12.0, 40.0, r) + n * 5.0 + fine * 0.6
		"folds":
			var w: float = x * 0.82 + z * 0.57 + _n2.get_noise_2d(x * 0.5, z * 0.5) * 16.0
			return (0.5 + 0.5 * sin(w * 0.155)) * 8.5 + n * 9.0 + fine * 0.5
		"mountain":
			var c: = Vector2(x - 58.0, z + 34.0).length()
			var y: float = 27.0 * exp(- c * c / 1900.0) + n * 9.0 * k
			return y + sin(atan2(z + 34.0, x - 58.0) * 2.0 + c * 0.16) * 2.2 * exp(- c * c / 3600.0) + fine
		"track":
			var a: float = atan2(z, x)
			var mid: float = 74.0 + sin(a * 3.0 + rng_turn) * 15.0
			var up: float = 7.0 + 6.0 * sin(a * 5.0 + rng_turn * 2.0)
			return up * exp(- pow((r - mid) / 9.0, 2.0)) * 1.25 + n * 7.0 + fine * 0.7
		"aisles":
			var s: float = floorf((n * 17.0 + 8.0) / 5.5)
			var y: float = (s + smoothstep(0.72, 0.97, (n * 17.0 + 8.0) / 5.5 - s)) * 5.5 - 8.0
			var cut: float = minf(absf(fposmod(x + 21.0, 62.0) - 31.0), absf(fposmod(z + 9.0, 74.0) - 37.0))
			return lerpf(-3.0, y, smoothstep(4.0, 13.0, cut)) + fine * 0.4
		"quilt":
			var q: float = absf(sin(x * PI / 34.0)) * absf(sin(z * PI / 34.0))
			return pow(q, 0.55) * 7.5 + n * 12.0
		"planks":
			var b: float = floorf(x / 17.0)
			var high: float = float(posmod(hash(int(b) * 7 + int(stage["bumps"] * 100.0)), 5)) * 2.6
			var next_: float = float(posmod(hash(int(b + 1.0) * 7 + int(stage["bumps"] * 100.0)), 5)) * 2.6
			var along: float = smoothstep(0.8, 1.0, x / 17.0 - b) if posmod(int(z / 40.0 + 40.0), 2) == 0 else smoothstep(0.25, 1.0, x / 17.0 - b)
			return lerpf(high, next_, along) + n * 11.0 + fine * 0.4
		"beds":
			var gx: float = absf(fposmod(x + _n2.get_noise_2d(z * 0.6, 7.0) * 26.0, 44.0) - 22.0)
			var gz: float = absf(fposmod(z + _n2.get_noise_2d(x * 0.6, 91.0) * 26.0, 56.0) - 28.0)
			var y: float = smoothstep(3.0, 8.5, minf(gx, gz)) * (5.0 + 2.5 * sin(floorf(x / 44.0) * 2.1 + floorf(z / 56.0) * 3.7)) + n * 13.0
			for c: Vector3 in _holes(12, 6.0, 10.0, 26.0):
				y += c.z * 0.55 * exp(- Vector2(x - c.x, z - c.y).length_squared() / (c.z * c.z * 0.3))
			return y + fine * 0.6
		"waves":
			var w: float = z * 0.9 + sin(x * 0.045 + rng_turn) * 22.0 + _n2.get_noise_2d(x * 0.4, z * 0.4) * 14.0
			var y: float = pow(0.5 + 0.5 * sin(w * 0.125), 1.5) * 8.0 + n * 10.0
			for c: Vector3 in _holes(4, 17.0, 24.0, 70.0):
				var d: float = Vector2(x - c.x, z - c.y).length() / c.z
				y += (pow(minf(d, 1.0), 3.0) - 1.0) * c.z * 0.3 * float(d < 1.0) + c.z * 0.22 * exp(- pow((d - 1.0) * 4.6, 2.0))
			return y + fine * 0.4
		"rows":
			var a: float = atan2(z, x) + rng_turn
			var q: float = maxf(0.0, r - 22.0) / 13.0
			var ramp: float = smoothstep(0.72, 0.9, absf(sin(a * 2.5)))
			var up: float = floorf(q) + lerpf(smoothstep(0.7, 0.98, q - floorf(q)), q - floorf(q), ramp)
			return up * 2.7 * lerpf(0.35, 1.0, 0.5 + 0.5 * sin(a + 0.6)) + n * 6.0 + fine * 0.4
		"bowl":
			var a: float = clampf(r / EDGE, 0.0, 1.0)
			var y: float = pow(a, 2.0) * 22.0 + n * 14.0
			var shelf: float = y / 5.0
			y = (floorf(shelf) + smoothstep(0.45, 0.95, shelf - floorf(shelf))) * 5.0
			return y + sin(x * 0.3 + z * 0.12 + n * 14.0) * 0.55 + fine * 0.5
		"chess":
			var q: = Vector2(x, z) / SQUARE
			var in_: Vector2 = (q - q.floor() - Vector2(0.5, 0.5)).abs()
			var up: float = 1.0 - smoothstep(0.43, 0.49, maxf(in_.x, in_.y))
			return float(posmod(int(floorf(q.x)) + int(floorf(q.y)), 2)) * up * 1.3 + n * 20.0
		"milky":
			var w: float = _river(x, z)
			return smoothstep(0.0, 0.42, absf(w)) * 7.5 + n * 15.0 + maxf(0.0, _n2.get_noise_2d(x * 0.7, z * 0.7)) * 7.0 + fine * 0.5
		"pillars":
			return absf(n) * 30.0 - 5.0 + maxf(0.0, _n2.get_noise_2d(x, z)) * 9.0 + fine * 0.8
	return _steps(x, z)


const SQUARE: float = 9.0



static func _river(x: float, z: float) -> float:
	return sin(x * 0.055 + sin(z * 0.047) * 1.9 + sin(z * 0.021 + 1.3) * 1.4)


var rng_turn: float = 0.0
var _pits: Array[Vector3] = []


func _holes(many: int, least: float, most: float, away: float) -> Array[Vector3]:
	if _pits.is_empty():
		var own: = RandomNumberGenerator.new()
		own.seed = _n1.seed + 77
		for k: int in 200:
			if _pits.size() >= many:
				break
			var a: float = own.randf() * TAU
			var r: float = sqrt(own.randf_range(0.08, 1.0)) * (EDGE - 18.0)
			var c: = Vector3(cos(a) * r, sin(a) * r, own.randf_range(least, most))
			if Vector2(c.x, c.y).length() > c.z + 14.0 and not _pits.any(func(o: Vector3) -> bool: return Vector2(o.x - c.x, o.y - c.y).length() < maxf(away, o.z + c.z)):
				_pits.append(c)
	return _pits


func _board(c: Vector2) -> float:
	return roundf((_n1.get_noise_2d(c.x * 31.0, c.y * 31.0) * 2.4 + 0.5 * float(posmod(hash(Vector2i(c) + Vector2i(_n1.seed % 97, 0)), 4))) * 1.3) * 3.4


func _steps(x: float, z: float) -> float:
	var b: float = _n1.get_noise_2d(x, z) * 17.0 * float(stage["bumps"])
	var steps: float = stage["steps"]
	if steps > 0.0:
		var q: float = b / steps
		var f: float = floorf(q)
		var ramp: float = smoothstep(-0.1, 0.12, _n2.get_noise_2d(x + 300.0, z))
		var r: float = lerpf(smoothstep(0.1, 0.98, q - f), smoothstep(0.62, 0.9, q - f), ramp)
		b = (f + r) * steps
	else:
		b += pow(0.5 + 0.5 * sin((x * 0.7 + z * 0.4) * 0.11 + _n2.get_noise_2d(x, z) * 4.0), 1.6) * 7.0 - 2.0
	return b + _n2.get_noise_2d(x * 2.0, z * 2.0) * 1.3


func _height(x: float, z: float) -> float:
	var y: float = _raw(x, z)
	for f: Vector4 in _flat:
		var d: float = Vector2(x - f.x, z - f.y).length()
		y = lerpf(f.w, y, smoothstep(f.z * 0.62, f.z * 1.35, d))
	var r: float = Vector2(x, z).length()
	if r > EDGE - 4.0:
		y += smoothstep(EDGE - 4.0, EDGE + 9.0, r) * 9.0
	return y


func _land() -> void:
	_h.resize(N * N)
	for j: int in N:
		for i: int in N:
			_h[j * N + i] = _height(ORG + i * CELL, ORG + j * CELL)
	horde.set_ground(_h, N, CELL, ORG)
	heights = ImageTexture.create_from_image(Image.create_from_data(N, N, false, Image.FORMAT_RF, _h.to_byte_array()))
	var m: ShaderMaterial = _dream(preload("res://art/ground.gdshader"))
	var way: = PackedFloat32Array()
	way.resize(N * N * 2)
	for j: int in N:
		for i: int in N:
			way[(j * N + i) * 2] = (_at(i - 1, j) - _at(i + 1, j)) / (2.0 * CELL)
			way[(j * N + i) * 2 + 1] = (_at(i, j - 1) - _at(i, j + 1)) / (2.0 * CELL)
	m.set_shader_parameter("slopes", ImageTexture.create_from_image(Image.create_from_data(N, N, false, Image.FORMAT_RGF, way.to_byte_array())))
	m.set_shader_parameter("grid", Vector3(ORG, CELL, N))
	m.set_shader_parameter("rim_at", EDGE if not open_view else 1000000.0)
	m.set_shader_parameter("rim_color", hem())
	var worn: = PackedVector4Array()
	for k: int in 8:
		worn.append(Vector4(_flat[k].x, _flat[k].y, _flat[k].z * 0.8, 0) if k < _flat.size() else Vector4.ZERO)
	m.set_shader_parameter("spots", worn)
	var part: int = 52
	for pj: int in 4:
		for pi: int in 4:
			var vs: = PackedVector3Array()
			var ns: = PackedVector3Array()
			var ix: = PackedInt32Array()
			for j: int in part + 1:
				for i: int in part + 1:
					var gi: int = pi * part + i
					var gj: int = pj * part + j
					vs.append(Vector3(ORG + gi * CELL, _h[gj * N + gi], ORG + gj * CELL))
					ns.append(Vector3(_at(gi - 1, gj) - _at(gi + 1, gj), 2.0 * CELL, _at(gi, gj - 1) - _at(gi, gj + 1)).normalized())
			for j: int in part:
				for i: int in part:
					var k: int = j * (part + 1) + i
					ix.append_array([k, k + 1, k + part + 1, k + 1, k + part + 2, k + part + 1])
			var a: Array = []
			a.resize(Mesh.ARRAY_MAX)
			a[Mesh.ARRAY_VERTEX] = vs
			a[Mesh.ARRAY_NORMAL] = ns
			a[Mesh.ARRAY_INDEX] = ix
			var mesh: = ArrayMesh.new()
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			var mi: = MeshInstance3D.new()
			mi.mesh = mesh
			mi.material_override = m
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mi)
			var low_vs: = PackedVector3Array()
			var low_ix: = PackedInt32Array()
			var wide: int = part / 2 + 1
			for j: int in wide:
				for i: int in wide:
					low_vs.append(vs[j * 2 * (part + 1) + i * 2] - Vector3(0, 0.12, 0))
					if i < wide - 1 and j < wide - 1:
						var k: int = j * wide + i
						low_ix.append_array([k, k + 1, k + wide, k + 1, k + wide + 1, k + wide])
			a = []
			a.resize(Mesh.ARRAY_MAX)
			a[Mesh.ARRAY_VERTEX] = low_vs
			a[Mesh.ARRAY_INDEX] = low_ix
			var hill: = ArrayMesh.new()
			hill.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			var shade: = MeshInstance3D.new()
			shade.mesh = hill
			shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			add_child(shade)



func hem() -> Color:
	var a: Color = stage["flower"]
	var b: Color = stage["grass"][1]
	return a if absf(a.get_luminance() - b.get_luminance()) + absf(a.h - b.h) > 0.45 else Color("ffd98a")



func _curtain() -> void:
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n: int = 128
	for k: int in n:
		for c: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]:
			var a: float = TAU * (k + c.x) / n
			var r: float = EDGE + 0.9
			st.set_uv(Vector2(float(k + c.x) / n, c.y))
			st.add_vertex(Vector3(cos(a) * r, horde.ground(cos(a) * r, sin(a) * r) - 0.3 + c.y * 15.0, sin(a) * r))
	var mi: = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m: = ShaderMaterial.new()
	m.shader = preload("res://art/hem.gdshader")
	m.set_shader_parameter("dream", preload("res://art/dream.png"))
	m.set_shader_parameter("color", hem())
	m.set_shader_parameter("radius", EDGE)
	mi.material_override = m
	add_child(mi)


func _dream(s: Shader) -> ShaderMaterial:
	var m: = ShaderMaterial.new()
	m.shader = s
	m.set_shader_parameter("dream", preload("res://art/dream.png"))
	m.set_shader_parameter("soft", preload("res://art/grain.png"))
	var c: Dictionary = {"grass_a": stage["grass"][0], "grass_b": stage["grass"][1], "bloom": stage["bloom"], "flower": stage["flower"], "soil_a": stage["soil"][0], "soil_b": stage["soil"][1], "path": stage["path"], "glowing": stage.get("glowing", 0.0), "floor_": float({"attic": 1, "library": 1, "under": 1, "kitchen": 2, "bath": 2, "drawer": 3, "board": 4, "over": 5}.get(stage["id"], 0)), "blooms": 0.0 if stage["id"] in INDOORS else 1.0}
	for k: String in c:
		m.set_shader_parameter(k, c[k])
	return m


func _at(i: int, j: int) -> float:
	return _h[clampi(j, 0, N - 1) * N + clampi(i, 0, N - 1)]


func _on(x: float, z: float) -> Vector3:
	return Vector3(x, horde.ground(x, z), z)




func _paths_on_foot() -> void:
	var todo: Array[Vector2i] = [Vector2i.ZERO]
	_walk[Vector2i.ZERO] = horde.ground(0, 0)
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n: Vector2i = c + d
			if _walk.has(n) or n.length_squared() > EDGE * EDGE / 2.25:
				continue
			var y: float = horde.ground(n.x * 1.5, n.y * 1.5)
			if y - float(_walk[c]) < 1.6:
				_walk[n] = y
				todo.append(n)


func place(room: float, near: float, far: float, flat: float = 0.9, apart: Array[Vector3] = []) -> Vector3:
	var best: = Vector3.INF
	var alone: float = -1.0
	for k: int in 1 if apart.is_empty() else 7:
		var p: Vector3 = _free(room, near, far, flat)
		if p == Vector3.INF:
			break
		var d: float = 1000000000.0
		for o: Vector3 in apart:
			d = minf(d, Vector2(o.x - p.x, o.z - p.z).length())
		if d > alone:
			alone = d
			best = p
	if best != Vector3.INF:
		_taken.append(Vector3(best.x, best.z, room))
		apart.append(best)
	return best


func _free(room: float, near: float, far: float, flat: float) -> Vector3:
	for k: int in 160:
		var a: float = rng.randf() * TAU
		var r: float = sqrt(rng.randf_range(near * near, far * far))
		var p: = Vector2(cos(a), sin(a)) * r
		var ok: bool = horde.normal(p.x, p.y).y > flat
		for t: Vector3 in _taken:
			if not ok:
				break
			ok = Vector2(t.x - p.x, t.y - p.y).length() > t.z + room
		if ok:
			if not _walk.is_empty() and not _walk.has(Vector2i((p / 1.5).round())):
				continue
			return _on(p.x, p.y)
	return Vector3.INF



static func within(p: Vector3, off: float) -> Vector3:
	var r: = Vector2(p.x, p.z).limit_length(EDGE - off)
	return Vector3(r.x, p.y, r.y)


static func skin(model: String) -> ShaderMaterial:
	if not _mats.has(model):
		var m: = ShaderMaterial.new()
		m.shader = preload("res://art/creature.gdshader")
		m.set_shader_parameter("skin", load("res://art/tex/%s.png" % model))
		_mats[model] = m
	return _mats[model]


static func model(n: String) -> Mesh:
	return _fetch("res://art/models/%s.res" % n)



static func _fetch(p: String) -> Mesh:
	if not _meshes.has(p):
		_meshes[p] = load(p) if ResourceLoader.exists(p) else null
	return _meshes[p]



static func warm(names: Array) -> void:
	for n: String in names:
		if not _warm.has(n) and ResourceLoader.exists("res://art/models/%s.res" % n):
			_warm[n] = model(n)
			skin(n)



static func low(n: String, bare: bool = false) -> Mesh:
	var p: String = "res://art/low/%s%s.res" % [n, "_s" if bare else ""]
	return _fetch(p)




func on_foot(p: Vector3) -> bool:
	if Vector2(p.x, p.z).length() > EDGE - 4.0 or not _walk.is_empty() and not _walk.has(Vector2i((Vector2(p.x, p.z) / 1.5).round())):
		return false
	p.y = horde.ground(p.x, p.z)
	return horde.push_out(p, 0.5, 1.6).distance_to(p) < 0.05


static func single(n: String, hum: float = 1.0) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	mi.mesh = model(n)
	var m: ShaderMaterial = skin(n).duplicate()
	m.set_shader_parameter("one", true)
	m.set_shader_parameter("hum", hum)
	mi.material_override = m
	return mi


func _put(n: String, at: Vector3, yaw: float, size: float, sink: float = 0.0, solid: bool = true) -> void:
	if not _groups.has(n):
		_groups[n] = []
	(_groups[n] as Array).append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * size), at - Vector3(0, sink, 0)))
	if solid:
		block(n, at - Vector3(0, sink, 0), yaw, size)


func block(n: String, at: Vector3, yaw: float, size: float) -> void:
	if HOLLOW.has(n):
		var turn: = Basis(Vector3.UP, yaw)
		for q: Array in _pieces(n):
			var p: Vector3 = at + turn * Vector3(q[0], 0, q[1]) * size
			horde.add_rock(Vector3(p.x, at.y + float(q[3]) * size + 1.0, p.z), float(q[2]) * size, at.y + float(q[4]) * size)
	for c: Array in SOLID.get(n, []):
		var p: Vector3 = at + Basis(Vector3.UP, yaw) * Vector3(c[0], 0, c[1]) * size
		horde.add_rock(p - Vector3(0, 2, 0), float(c[2]) * size, at.y + float(c[3]) * size)


const HOLLOW: PackedStringArray = ["ribs", "halo", "arch", "harp", "ruin", "gramophone", "bigtap", "curtain", "teapot", "islet"]
const BIT: float = 0.8
static var _bits: Dictionary = {}


static func _pieces(n: String) -> Array:
	if _bits.has(n):
		return _bits[n]
	var out: Array = []
	var wide: float = BIT * (2.0 if n == "islet" else 1.0)
	var cells: Dictionary = {}
	var f: PackedVector3Array = low(n, true).get_faces()
	for i: int in range(0, f.size(), 3):
		var long: float = maxf(f[i].distance_to(f[i + 1]), maxf(f[i].distance_to(f[i + 2]), f[i + 1].distance_to(f[i + 2])))
		var m: int = clampi(ceili(long / wide * 1.6), 1, 8)
		for a: int in m + 1:
			for b: int in m + 1 - a:
				var p: Vector3 = f[i] + (f[i + 1] - f[i]) * a / m + (f[i + 2] - f[i]) * b / m
				(cells.get_or_add(Vector2i(roundi(p.x / wide), roundi(p.z / wide)), []) as Array).append(p.y)
	for c: Vector2i in cells:
		var ys: Array = cells[c]
		ys.sort()
		var from: float = ys[0]
		var last: float = ys[0]
		for y: float in ys + [1000000000.0]:
			if y - last > (9.0 if n == "islet" else 2.0):
				if last > 0.4 or n == "islet":
					out.append([c.x * wide, c.y * wide, wide * 0.56, from, last])
				from = y
			last = y
	_bits[n] = out
	return out


func _scenery() -> void:
	var big: Array = stage["big"]
	var landmarks: Array[Vector3] = [Vector3.ZERO]
	var small: Array[Vector3] = [Vector3.ZERO]
	for k: int in 19:
		var n: String = big[k % big.size()]
		var s: float = rng.randf_range(0.95, 1.7)
		var p: Vector3 = place((9.0 if n in ["arch", "ribs", "ruin", "teapot", "curtain", "bigtop", "carousel"] else 5.5) * s * 0.8, 20.0, EDGE - 6.0, 0.86, landmarks)
		if p != Vector3.INF and not (open_view and _ahead(p)) and _clear_start(p, 1):
			_put(n, p, rng.randf() * TAU, s, 0.3 * s)
	for k: int in 18:
		var p: Vector3 = place(4.5, 14.0, EDGE - 4.0, 0.85, small)
		if p != Vector3.INF and _clear_start(p, 2):
			_put(stage["rocks"][0], p, rng.randf() * TAU, rng.randf_range(0.7, 1.35), 0.2)
	for k: int in 58:
		var trees: Array = stage["trees"]
		var p: Vector3 = place(2.2, 12.0, EDGE, 0.8, small)
		if p != Vector3.INF and not (open_view and _ahead(p)) and _clear_start(p, 3):
			_put(trees[rng.randi() % trees.size()], p, rng.randf() * TAU, rng.randf_range(0.75, 1.45), 0.15)

	for k: int in 11 if not stage.has("tall") else 4:
		var a: float = TAU * k / 11.0 + rng.randf_range(-0.2, 0.2)
		var r: float = rng.randf_range(42.0, 185.0)
		if _ahead(Vector3(cos(a), 0, sin(a))) and (open_view or r > 110.0):
			continue
		var s: float = rng.randf_range(0.8, 1.5) + r * 0.012
		if stair_at != Vector3.INF and Vector2(cos(a) * r - stair_at.x, sin(a) * r - stair_at.z).length() < ROUND + 16.0:
			continue
		var at: Vector3 = _on(cos(a) * r, sin(a) * r) + Vector3(0, 19.0 + r * 0.12 + rng.randf() * 9.0 + s * 4.0, 0)
		_put("islet", at, rng.randf() * TAU, s, 0.0, r < EDGE + 10.0)
		_floor(at, s)
		if r < EDGE - 6.0:
			islets.append(Vector3(at.x, horde.stand(Vector3(at.x, 1000, at.z), 0.0), at.z))
		_put(stage["trees"][0], at + Vector3(s, 0.3 * s, 0), rng.randf() * TAU, s * 0.75, 0.0, r < EDGE + 10.0)

	for k: int in 8:
		var a: float = TAU * k / 8.0 + rng.randf_range(-0.15, 0.15)
		var r: float = rng.randf_range(172.0, 225.0)
		var n: String = big[k % big.size()]
		if _ahead(Vector3(cos(a), 0, sin(a))):
			continue
		_put(n, Vector3(cos(a) * r, rng.randf_range(-4.0, 6.0), sin(a) * r), rng.randf() * TAU, rng.randf_range(4.8, 8.5), 4.0, false)




const TIERS: Array = [[6, 60.0, 13.0, 2.0], [5, 40.0, 29.0, 1.9], [3, 21.0, 46.0, 1.8], [1, 0.0, 64.0, 3.4]]
var tiers: Array = []


func _tower() -> void:
	var own: = RandomNumberGenerator.new()
	own.seed = int(rng_turn * 1000000.0)
	for n: int in TIERS.size():
		var t: Array = TIERS[n]
		var tops: Array[Vector3] = []
		for k: int in t[0]:
			var a: float = rng_turn + TAU * k / t[0] + n * 0.5
			var s: float = float(t[3]) * own.randf_range(0.94, 1.08)
			var at: = Vector3(cos(a) * float(t[1]), float(t[2]), sin(a) * float(t[1]))
			_put("islet", at, own.randf() * TAU, s)
			_floor(at, s)
			at.y = horde.stand(Vector3(at.x, 1000, at.z), 0.0)
			tops.append(at)
			var out: Vector3 = Vector3(at.x, 0, at.z).normalized() if t[1] > 0.0 else Vector3.RIGHT
			var side: Vector3 = out.cross(Vector3.UP)
			var r: float = s * 2.6
			if n < 3:
				spots.append({"kind": "trampoline", "at": _top(at + side * r * 0.95), "yaw": 0.0})
			if n == 0 and k % 2 == 0:
				spots.append({"kind": "chest", "at": _top(at - side * r * 0.8), "yaw": own.randf() * TAU})
			elif n == 1:
				spots.append({"kind": ["bigchest", "milkbar", "chest", "gumball", "bigchest"][k], "at": _top(at - side * r * 0.8), "yaw": own.randf() * TAU})
			elif n == 2:
				spots.append({"kind": ["bigchest", "nightstand", "bigchest"][k], "at": _top(at - side * r * 0.8), "yaw": own.randf() * TAU, "free": k != 1})
			elif n == 3:
				for i: int in 4:
					spots.append({"kind": "bigchest" if i < 2 else "chest", "at": _top(at + Vector3(cos(i * TAU / 4.0), 0, sin(i * TAU / 4.0)) * r * 0.85), "yaw": i * 1.6, "free": true})
			if n < 3:
				_put(stage["trees"][own.randi() % (stage["trees"] as Array).size()], _top(at + out * r * 0.9) - Vector3(0, 0.1, 0), own.randf() * TAU, 0.8, 0.0)
		tiers.append(tops)
	for k: int in 7:
		var a: float = rng_turn + TAU * k / 6.0 + 0.24
		if k < 6:
			spots.append({"kind": "trampoline", "at": _on(cos(a) * 60.0, sin(a) * 60.0), "yaw": 0.0})
			_taken.append(Vector3(cos(a) * 60.0, sin(a) * 60.0, 3.0))




const STEPS: int = 6
const ROUND: float = 17.0
const LIFT: float = 11.6
var stair: Array[Vector3] = []
var stair_at: = Vector3.INF
var spring_at: = Vector3.INF
var _foot: Vector3
var _from: float = 0.0


func _stair_foot() -> void:
	var own: = RandomNumberGenerator.new()
	own.seed = hash([rng.seed, "stair"])
	var least: float = INF
	for k: int in 26:
		var a: float = own.randf() * TAU
		var c: = Vector2(cos(a), sin(a)) * own.randf_range(38.0, 92.0)
		var from: float = own.randf() * TAU
		if c.distance_to(Vector2(gong_at.x, gong_at.z)) < ROUND + 24.0:
			continue
		var p: = Vector2(c.x + cos(from) * ROUND, c.y + sin(from) * ROUND)
		var y: float = horde.ground(p.x, p.y)
		var bad: float = 0.0 if horde.normal(p.x, p.y).y > 0.9 else 6.0
		for i: int in STEPS:
			var b: float = from + TAU * (i + 1) / STEPS
			bad = maxf(bad, horde.ground(c.x + cos(b) * ROUND, c.y + sin(b) * ROUND) - y - i * 5.0)
		if bad < least:
			least = bad
			stair_at = Vector3(c.x, y, c.y)
			_foot = Vector3(p.x, y, p.y)
			_from = from
	if stair_at != Vector3.INF:
		_taken.append(Vector3(_foot.x, _foot.z, 4.0))


func _stair() -> void:
	if stair_at == Vector3.INF:
		return
	var own: = RandomNumberGenerator.new()
	own.seed = hash([rng.seed, "steps"])
	spots.append({"kind": "trampoline", "at": _foot, "yaw": 0.0, "stair": true})
	for k: int in STEPS:
		var a: float = _from + TAU * (k + 1) / STEPS
		var s: float = 1.75 if k < STEPS - 1 else 2.3
		var at: = Vector3(stair_at.x + cos(a) * ROUND, _foot.y + LIFT + k * 11.4 - 1.0, stair_at.z + sin(a) * ROUND)
		_put("islet", at, own.randf() * TAU, s)
		_floor(at, s)
		at.y = horde.stand(Vector3(at.x, 1000, at.z), 0.0)
		stair.append(at)
		var on: Vector3 = Vector3(- sin(a), 0, cos(a))
		var out: = Vector3(cos(a), 0, sin(a))
		var r: float = s * 2.6
		if k < STEPS - 1:
			spots.append({"kind": "trampoline", "at": _top(at + on * r * 0.8), "yaw": 0.0, "stair": true})
			var what: String = ["chest", ["gumball", "milkbar"][own.randi() % 2], "chest", "nightstand", "bigchest"][k]
			spots.append({"kind": what, "at": _top(at - on * r * 0.62 + out * r * 0.35), "yaw": own.randf() * TAU, "free": k == 4})
			_put(stage["trees"][own.randi() % (stage["trees"] as Array).size()], _top(at + out * r * 0.9 - on * r * 0.3) - Vector3(0, 0.1, 0), own.randf() * TAU, 0.7, 0.0)
		else:
			spring_at = at
			for i: int in 2:
				spots.append({"kind": "bigchest" if i == 0 else "chest", "at": _top(at + out * r * 0.7 * (1.0 if i == 0 else -1.0)), "yaw": own.randf() * TAU, "free": true})



func sink_moon(up: float) -> void:
	if _heaven != null and not open_view:
		_heaven.set_shader_parameter("moon_dir", Vector3(0.0, lerpf(float(stage.get("moon_at", 0.22)), -0.42, smoothstep(12.0, 150.0, up)), -0.96))


var _heaven: ShaderMaterial



func _floor(at: Vector3, s: float) -> void:
	var top: float = horde.stand(Vector3(at.x, 1000, at.z), 0.0)
	horde.add_rock(Vector3(at.x, top - 0.3, at.z), s * 3.0, top)


func _top(p: Vector3) -> Vector3:
	return Vector3(p.x, horde.stand(Vector3(p.x, p.y + 1.5, p.z), 0.0), p.z)



func _adrift() -> void:
	var own: = RandomNumberGenerator.new()
	own.seed = rng.seed + 5
	var pool: Array = Array(ADRIFT).duplicate()
	var n: int = 7 if not Options.get_value("light") else 4
	for k: int in n:
		var what: String = (stage["big"] as Array)[k % 3] if k % 4 == 3 else pool.pop_at(own.randi() % pool.size())
		var a: float = TAU * (k + own.randf_range(-0.25, 0.25)) / n + 0.35
		if _ahead(Vector3(cos(a), 0, sin(a))) and open_view:
			continue
		var r: float = own.randf_range(150.0, 205.0)
		var mesh: Mesh = low(what)
		if mesh == null:
			mesh = model(what)
		var tall: float = mesh.get_aabb().size.y
		var m: ShaderMaterial = _dream(preload("res://art/land.gdshader")) if LAND.has(what) else skin(what).duplicate()
		m.set_shader_parameter("hum", 1.0)
		m.set_shader_parameter("warp", own.randf_range(0.8, 1.3) * 9.0 / maxf(tall, 9.0))
		var size: float = own.randf_range(24.0, 40.0) / maxf(tall, 0.1)
		var lies: Basis = Basis(Vector3.UP, own.randf() * TAU) * Basis(Vector3.RIGHT, own.randf_range(-0.5, 0.5)) * Basis(Vector3.BACK, own.randf_range(-0.6, 0.6))
		_crowd_of(mesh, [Transform3D(lies.scaled(Vector3.ONE * size), Vector3(cos(a) * r, own.randf_range(45.0, 105.0), sin(a) * r))], m, func(_i: int) -> Color: return Color.WHITE)



func _clear_start(p: Vector3, draws: int) -> bool:
	if Vector2(p.x, p.z - 7.5).length() >= 8.0:
		return true
	for k: int in draws:
		rng.randf()
	return false


func _ahead(p: Vector3) -> bool:
	return p.z < 0.0 and absf(p.x) < - p.z * 0.45


func _useful() -> void:
	page_at = place(2.0, 30.0, EDGE - 12.0, 0.9)
	if page_at == Vector3.INF:
		page_at = _on(0.0, 14.0)
	var want: Array = [["bigchest", 3, 3.0], ["shrine", 4, 4.0], ["gumball", GUMBALLS, 2.5], ["bench", 1, 2.5], ["chest", CHESTS, 2.0], ["trampoline", 13, 3.0], ["stall", 1, 4.5], ["milkbar", 3, 3.0], ["jukebox", 1, 3.0], ["piggybank", 1, 3.0]]
	var toys: Array = ["sentry", "tintank", "airmouse", "milkfly"]
	toys.remove_at(rng.randi() % 4)
	for t: String in toys:
		want.append([t, 1, 2.5])
	want.append(["nightstand", 3, 2.5])
	want.append(["hamper", 2, 3.0])
	want.append(["smallbell", 2, 2.5])
	var useful: Array[Vector3] = [Vector3.ZERO, gong_at]
	for w: Array in want:
		var same: Array[Vector3] = useful.duplicate() if w[1] == 1 else ([Vector3.ZERO] as Array[Vector3])
		for k: int in w[1]:
			var p: Vector3 = place(w[2], 16.0, 58.0 if w[0] == "chest" and k < CHESTS_NEAR else EDGE - 10.0, 0.93, same)
			if p != Vector3.INF:
				spots.append({"kind": w[0], "at": p, "yaw": rng.randf() * TAU})
				useful.append(p)
	door_at = place(3.0, 20.0, 62.0, 0.9)
	var gold: = RandomNumberGenerator.new()
	gold.seed = hash([rng.seed, "gold"])
	if gold.randf() < Run.GOLD:
		var p: Vector3 = place(3.0, 26.0, EDGE - 10.0, 0.93, useful)
		if p != Vector3.INF:
			spots.append({"kind": "moonchest", "at": p, "yaw": gold.randf() * TAU})



func sight(a: Vector3, b: Vector3) -> float:
	var best: float = 1.0
	for w: Array in _walls:
		if (w[2] as Vector3).distance_to(a) > float(w[3]) + a.distance_to(b):
			continue
		var inv: Transform3D = w[0]
		var hit: Dictionary = (w[1] as TriangleMesh).intersect_segment(inv * a, inv * b)
		if not hit.is_empty():
			best = minf(best, (inv.affine_inverse() * (hit["position"] as Vector3)).distance_to(a) / maxf(0.01, a.distance_to(b)))
	return best


func _show_groups() -> void:
	if not open_view:
		_curtain()
	for n: String in _groups:
		var ts: Array = _groups[n]
		if LAND.has(n):
			if not _tris.has(n):
				_tris[n] = model(n).generate_triangle_mesh()
			var box: AABB = model(n).get_aabb()
			for t: Transform3D in ts:
				if t.origin.length() < EDGE + 20.0:
					_walls.append([t.affine_inverse(), _tris[n], t * box.get_center(), box.size.length() * 0.5 * t.basis.get_scale().x])
		var m: ShaderMaterial = _dream(preload("res://art/land.gdshader")) if LAND.has(n) else skin(n).duplicate()
		m.set_shader_parameter("hum", 1.0)
		var parts: Dictionary = {}
		for t: Transform3D in ts:
			var c: Vector2i = Vector2i((Vector2(t.origin.x, t.origin.z) / PART).round())
			if not parts.has(c):
				parts[c] = []
			(parts[c] as Array).append(t)
		for c: Vector2i in parts:
			_crowd_of(model(n), parts[c], m, func(_i: int) -> Color: return Color(1, 1, 1, 1) * rng.randf_range(0.92, 1.06))
	_boulders()
	_shade()
	if OS.get_cmdline_user_args().has("--lab"):
		_cover_setup()


const PART: float = 58.0


var prop_cover: float = 0.0
var prop_cover_old: float = 0.0
var _spheres: Array = []
static var _covers: PackedFloat32Array = []
static var _covers_old: PackedFloat32Array = []


func _cover_setup() -> void:
	_spheres.clear()
	for n: String in _groups:
		var box: AABB = model(n).get_aabb()
		for t: Transform3D in _groups[n]:
			_spheres.append([t * box.get_center(), box.size.length() * 0.5 * t.basis.get_scale().x * 0.6, LAND.has(n)])
	var tick: = Timer.new()
	tick.wait_time = 0.5
	tick.timeout.connect(_cover_tick)
	add_child(tick)
	tick.start()


func _cover_tick() -> void:
	var r: Node = get_parent()
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null or r == null or not r.get("hero") is Node3D or not (r.get("hero") as Node3D).is_inside_tree():
		return
	var eye: Vector3 = cam.global_position
	var hero: Vector3 = (r.get("hero") as Node3D).global_position
	var aims: Array[Vector3] = [hero + Vector3(0, 0.7, 0)]
	for k: int in 12:
		aims.append(hero + Vector3(cos(k * TAU / 12.0) * 3.0, 0.6, sin(k * TAU / 12.0) * 3.0))
	var hit: int = 0
	var hit_old: int = 0
	for aim: Vector3 in aims:
		var b: Vector2i = _blocked(eye, aim, hero)
		hit += b.x
		hit_old += b.y
	_covers.append(hit / 13.0)
	_covers_old.append(hit_old / 13.0)
	prop_cover = _p95(_covers)
	prop_cover_old = _p95(_covers_old)


func _p95(a: PackedFloat32Array) -> float:
	var s: PackedFloat32Array = a.duplicate()
	s.sort()
	return snappedf(s[mini(s.size() - 1, int(s.size() * 0.95))], 0.001)


func _blocked(eye: Vector3, aim: Vector3, hero: Vector3) -> Vector2i:
	var l: float = eye.distance_to(aim)
	if l < 0.01:
		return Vector2i.ZERO
	var d: Vector3 = (aim - eye) / l
	var out: = Vector2i.ZERO
	for sp: Array in _spheres:
		var c: Vector3 = sp[0]
		var rad: float = sp[1]
		var t: float = (c - eye).dot(d)
		if t < - rad or t > l + rad:
			continue
		var gap: float = (eye + d * clampf(t, 0.0, l) - c).length()
		if gap >= rad:
			continue
		var w: Vector3 = eye + d * maxf(0.0, t - sqrt(maxf(0.0, rad * rad - gap * gap)))
		if w.distance_to(eye) > l:
			continue
		if out.x == 0 and not _cut(w, eye, hero, 2.8 if sp[2] else 3.2):
			out.x = 1
		if out.y == 0 and not _cut_old(w, eye, hero, 2.5):
			out.y = 1
		if out.x == 1 and out.y == 1:
			break
	return out


func _cut(w: Vector3, eye: Vector3, hero: Vector3, wide: float) -> bool:
	var near: float = w.distance_to(eye)
	if near < 4.0 and 0.5 > 0.15 + 0.85 * clampf((near - 1.4) / 2.6, 0.0, 1.0):
		return true
	var to: Vector3 = hero + Vector3(0, 0.7, 0) - eye
	var far: float = maxf(to.length(), 0.01)
	var d: Vector3 = to / far
	var t: float = (w - eye).dot(d)
	if t > far - 0.6 or w.y < hero.y - 0.3:
		return false
	return (w - eye - d * t).length() / (0.45 + wide * clampf(t / far, 0.0, 1.0)) < 1.0


func _cut_old(w: Vector3, eye: Vector3, hero: Vector3, wide: float) -> bool:
	if w.distance_to(eye) < 2.3:
		return true
	var to: Vector3 = hero + Vector3(0, 0.95, 0) - eye
	var far: float = maxf(to.length(), 0.01)
	var d: Vector3 = to / far
	var t: float = (w - eye).dot(d)
	if t > far - 0.75 or w.y < hero.y + 0.45:
		return false
	if eye.y + (w.y - eye.y) * far / maxf(t, 0.01) < hero.y + 0.1:
		return false
	return (w - eye - d * t).length() / (0.2 + wide * clampf(t / far, 0.0, 1.0)) < 0.93



func _shade() -> void:
	var parts: Dictionary = {}
	for n: String in _groups:
		var m: Mesh = low(n, true)
		if m == null:
			push_error("no shadow for " + n)
			continue
		var tall: bool = LAND.has(n) or (stage["big"] as Array).has(n)
		for t: Transform3D in _groups[n]:
			var c: = Vector3i(roundi(t.origin.x / PART), roundi(t.origin.z / PART), int(tall))
			if not parts.has(c):
				parts[c] = SurfaceTool.new()
				(parts[c] as SurfaceTool).begin(Mesh.PRIMITIVE_TRIANGLES)
			(parts[c] as SurfaceTool).append_from(m, 0, t)
	var still: = StandardMaterial3D.new()
	for c: Vector3i in parts:
		var a: Array = (parts[c] as SurfaceTool).commit_to_arrays()
		for k: int in Mesh.ARRAY_MAX:
			if k != Mesh.ARRAY_VERTEX and k != Mesh.ARRAY_INDEX:
				a[k] = null
		var mesh: = ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		var mi: = MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = still
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		if c.z == 0:
			mi.visibility_range_end = 75.0 + PART * 0.7
		add_child(mi)


func _crowd_of(mesh: Mesh, ts: Array, m: Material, paint: Callable) -> void:
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = ts.size()
	for i: int in ts.size():
		mm.set_instance_transform(i, ts[i])
		mm.set_instance_color(i, paint.call(i))
		mm.set_instance_custom_data(i, Color(rng.randf() * TAU, 0, 0, 0))
	var mi: = MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _boulders() -> void:
	var parts: Dictionary = {}
	var all: Array = _groups.get_or_add("boulder", [])
	for i: int in 80:
		var a: float = rng.randf() * TAU
		var r: float = sqrt(rng.randf()) * (EDGE + 8.0)
		var p: Vector3 = _on(cos(a) * r, sin(a) * r)
		var c: Vector2i = Vector2i((Vector2(p.x, p.z) / PART).round())
		if not parts.has(c):
			parts[c] = []
		(parts[c] as Array).append(Transform3D(Basis.from_euler(Vector3(rng.randf() * 0.5, rng.randf() * TAU, 0)).scaled(Vector3.ONE * rng.randf_range(0.12, 0.42)), p))
		all.append(parts[c][-1])
	var m: ShaderMaterial = skin("boulder").duplicate()
	m.set_shader_parameter("hum", 1.0)
	for c: Vector2i in parts:
		_crowd_of(model("boulder"), parts[c], m, func(_i: int) -> Color: return (stage["soil"][rng.randi() % 2] as Color).lightened(0.25))


const INDOORS: PackedStringArray = ["attic", "library", "under", "kitchen", "bath", "drawer", "laundry", "school", "board"]

func _tuft() -> ArrayMesh:
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b: int in 5:
		var a: float = b * 2.4
		var o: = Vector3(cos(a), 0, sin(a)) * 0.16
		var s: = Vector3(- sin(a), 0, cos(a)) * 0.055
		var tip: Vector3 = o * 2.1 + Vector3(0, 0.42 + 0.13 * (b % 3), 0)
		var mid: Vector3 = o * 1.35 + Vector3(0, 0.24, 0)
		for v: Array in [[o - s, 0.0], [o + s, 0.0], [mid + s * 0.8, 0.5], [o - s, 0.0], [mid + s * 0.8, 0.5], [mid - s * 0.8, 0.5], [mid - s * 0.8, 0.5], [mid + s * 0.8, 0.5], [tip, 1.0]]:
			st.set_uv(Vector2(0, v[1]))
			st.set_normal(Vector3.UP)
			st.add_vertex(v[0])
	return st.commit()


func _grass() -> void:
	var bare: bool = stage["id"] in INDOORS
	var tuft: ArrayMesh = _tuft()
	var m: = ShaderMaterial.new()
	m.shader = preload("res://art/grass.gdshader")
	m.set_shader_parameter("low", stage["grass"][0])
	m.set_shader_parameter("tip", (stage["grass"][1] as Color).lerp(stage["bloom"], 0.35).lightened(0.15))
	var part: float = 27.0
	for pj: int in 10:
		for pi: int in 10:
			var o: = Vector2(-135.0 + pi * part, -135.0 + pj * part)
			if (o + Vector2(part, part) * 0.5).length() > 146.0:
				continue
			var ts: Array[Transform3D] = []
			for k: int in 300:
				var p: = o + Vector2(rng.randf(), rng.randf()) * part
				if _n2.get_noise_2d(p.x * 1.7, p.y * 1.7) + rng.randf() * 0.35 < 0.1 or horde.normal(p.x, p.y).y < 0.86 or p.length() < 7.0 or p.length() > EDGE - 0.5 or Vector2(gong_at.x, gong_at.z).distance_to(p) < 12.0:
					continue
				ts.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.7, 1.5)), _on(p.x, p.y)))
			if ts.is_empty():
				continue
			if bare:
				for i: int in ts.size():
					rng.randf()
				continue
			var mm: = MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = true
			mm.mesh = tuft
			mm.instance_count = ts.size()
			for i: int in ts.size():
				mm.set_instance_transform(i, ts[i])
				mm.set_instance_color(i, Color(rng.randf(), 0, 0))
			var mi: = MultiMeshInstance3D.new()
			mi.multimesh = mm
			mi.material_override = m
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = 62.0 + part * 0.75
			mi.add_to_group("grass")
			mi.visible = Options.get_value("grass")
			add_child(mi)



func dim(x: float) -> void:
	if absf(x - _dim) < 0.004:
		return
	if _dim == 0.0 and _light != null:
		_bright = _light.adjustment_brightness
	_dim = x
	var dark: = Color("0a0618")
	for r: Array in [["fog_near", stage["fog"][0]], ["fog_far", stage["fog"][1]], ["shade_tint", stage["shade"]]]:
		RenderingServer.global_shader_parameter_set(r[0], (r[1] as Color).lerp(dark, x * 0.92).srgb_to_linear())
	var f: Vector4 = stage["fog_range"]
	RenderingServer.global_shader_parameter_set("fog_range", Vector4(lerpf(f.x, 5.0, x), lerpf(f.y, 46.0, x), lerpf(f.z, 0.97, x), f.w))
	if _sunlight != null:
		_sunlight.light_energy = _sunny * (1.0 - 0.6 * x)
	if _light != null:
		_light.adjustment_brightness = _bright * (1.0 - 0.42 * x)


var _dim: float = 0.0
var _light: Environment
var _bright: float = 1.0
var _sunlight: DirectionalLight3D
var _sunny: float = 1.0


func _air() -> void:
	var rs: Array = [["fog_near", stage["fog"][0]], ["fog_far", stage["fog"][1]], ["fog_range", stage["fog_range"]], ["sun_dir", (stage["sun_dir"] as Vector3).normalized()], ["shade_tint", stage["shade"]], ["rim_tint", stage["rim"]]]
	for r: Array in rs:
		RenderingServer.global_shader_parameter_set(r[0], (r[1] as Color).srgb_to_linear() if r[1] is Color else r[1])
	var sm: = ShaderMaterial.new()
	sm.shader = preload("res://art/sky.gdshader")
	sm.set_shader_parameter("top", stage["sky"][0])
	sm.set_shader_parameter("low", stage["sky"][1])
	sm.set_shader_parameter("haze", stage["fog"][1])
	sm.set_shader_parameter("sun", stage["sun"])
	sm.set_shader_parameter("cloud", stage["cloud"])
	sm.set_shader_parameter("dust", stage["bloom"])
	sm.set_shader_parameter("heaven", preload("res://art/heaven.png"))
	sm.set_shader_parameter("sunny", stage.get("sunny", false))
	sm.set_shader_parameter("stars", 0.9 if (stage["sky"][0] as Color).v < 0.4 else 0.25)
	sm.set_shader_parameter("moon_dir", Vector3(0.13 if open_view else 0.0, 0.29 if open_view else float(stage.get("moon_at", 0.22)), -0.96))
	_heaven = sm
	sm.set_shader_parameter("moon_size", 0.42 if stage["id"] == "far" else 0.33)
	var sky: = Sky.new()
	sky.sky_material = sm
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	var e: = Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = (stage["shade"] as Color).lerp(stage["fog"][0], 0.55).lightened(0.25)
	e.ambient_light_energy = 0.62
	e.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	e.fog_enabled = true
	e.fog_density = 0.0
	e.fog_sky_affect = 0.0
	e.adjustment_enabled = true
	e.adjustment_saturation = CALM
	var we: = WorldEnvironment.new()
	we.name = "Air"
	we.environment = e
	_light = e
	add_child(we)
	var sun: = DirectionalLight3D.new()
	sun.name = "Sun"
	sun.add_to_group("sun")
	sun.light_color = stage["sun"]
	sun.light_energy = 1.38
	sun.shadow_enabled = Options.get_value("shadows")
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 75.0
	sun.directional_shadow_split_1 = 0.28
	sun.directional_shadow_fade_start = 0.8
	sun.shadow_bias = 0.06
	sun.shadow_normal_bias = 1.4
	add_child(sun)
	_sunlight = sun
	_sunny = sun.light_energy
	sun.look_at_from_position(Vector3.ZERO, - (stage["sun_dir"] as Vector3).normalized(), Vector3.UP)


func hide_moon(on: bool) -> void:
	((get_node("Air") as WorldEnvironment).environment.sky.sky_material as ShaderMaterial).set_shader_parameter("hide_moon", 1.0 if on else 0.0)
