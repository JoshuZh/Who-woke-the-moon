class_name BossSky
extends RefCounted




const SKY: int = 8
const AIR: int = 16
const TOP: float = 3.7


const WHO: Dictionary = {
	"baaron": [1, 3, ["sky_hail", "sky_fence"]], "bedthing": [3, 5, ["sky_duck", "sky_rain"]], "oldtock": [1, 4, ["sky_wheel", "sky_duck"]], "moon": [1, 4, ["sky_rain", "sky_walk", "sky_wheel"]],
	"jack": [0, 4, ["sky_duck", "sky_hail"]], "leftovers": [2, 2, ["sky_hail", "sky_fence"]], "catcher": [3, 5, ["sky_net", "sky_rain"]], "oddsock": [1, 4, ["sky_duck", "sky_rain"]], "sun": [1, 0, ["sky_walk", "sky_net", "sky_rain"]],
	"scarecrow": [1, 4, ["sky_hail", "sky_rain"]], "hotbottle": [0, 0, ["sky_rain", "sky_duck"]], "toadlamp": [1, 4, ["sky_walk", "sky_rain"]], "matryoshka": [0, 4, ["sky_duck", "sky_wheel"]], "bigkettle": [0, 0, ["sky_hail", "sky_fence"]],
	"stork": [2, 5, ["sky_hail", "sky_walk"]], "grandmoth": [3, 3, ["sky_net", "sky_hail"]], "duke": [2, 2, ["sky_duck", "sky_hail"]], "crabtaps": [2, 2, ["sky_fence", "sky_walk"]], "wardrobe": [3, 5, ["sky_duck", "sky_fence"]],
	"rockhorse": [1, 4, ["sky_fence", "sky_duck"]], "nutcracker": [0, 0, ["sky_fence", "sky_rain"]], "yeti": [2, 2, ["sky_hail", "sky_walk"]], "claw": [0, 4, ["sky_walk", "sky_net"]], "librarian": [3, 3, ["sky_net", "sky_wheel"]],
	"underbed": [3, 5, ["sky_net", "sky_walk", "sky_duck"]],
	"nightmare": [3, 5, ["sky_walk", "sky_hail"]], "popup": [1, 0, ["sky_net", "sky_rain"]],
	"washer": [2, 2, ["sky_wheel", "sky_rain"]], "gnome": [0, 4, ["sky_hail", "sky_walk"]], "exam": [0, 0, ["sky_net", "sky_fence", "sky_rain"]],
	"goldie": [2, 2, ["sky_rain", "sky_duck"]], "queen": [5, 1, ["sky_net", "sky_walk", "sky_fence"]], "cow": [1, 4, ["sky_walk", "sky_wheel", "sky_hail"]]}

var b: Boss
var mark: int = 1
var bolt: int = 4
var moves: PackedStringArray = []
var _next: float = 3.0
var _up: float = 0.0


func _init(boss: Boss) -> void:
	b = boss
	var l: Array = WHO.get(b.born(), [1, 4, ["sky_rain", "sky_duck"]])
	mark = l[0]
	bolt = l[1]
	moves = PackedStringArray(l[2])



func _late() -> int:
	return mini(3, b.run.trail.size() - 1 + b.run.loops * 3)


func _beam(p: Vector3, secs: float, r: float = 2.1, stay: float = 0.3) -> void:
	b.run.zone(p, r * lerpf(1.0, b.wide(), 0.7), secs * Boss.WARN, stay, b.dmg(0.7), mark + SKY)


func _ball(p: Vector3, secs: float, r: float = 2.4) -> void:
	b.run.zone(p, r * b.wide(), secs * Boss.WARN, 0.0, b.dmg(0.65), mark + AIR)


func _low(p: Vector3, secs: float, r: float) -> void:
	b.mark(p, r, secs * Boss.WARN, 0.0, b.dmg(0.7), mark)


func _on(p: Vector3, up: float) -> Vector3:
	return Vector3(p.x, b.horde.ground(p.x, p.z) + up, p.z)



func support(dt: float) -> void:
	var p: Vector3 = b.run.prey_pos()
	var high: float = p.y - b.horde.ground(p.x, p.z)
	_up = lerpf(_up, float(high > 1.0), 1.0 - exp(- dt * 0.8))
	_next -= dt * Boss.PACE * (1.0 + b.phase * 0.25)
	if _next > 0.0 or b.state in ["wait", "rest", "walk"] or b.state.begins_with("sky_"):
		return
	_next = 3.6 - _late() * 0.4
	if _up > 0.42 or high > 1.2:
		var at: Vector3 = b.soon(0.75, 0.9)
		_ball(_on(at, clampf(high + 0.8 + b.run.prey_vel().y * 0.3, TOP, 8.0)), 0.75)
		if b.phase > 0:
			_beam(b.soon(1.3, 0.7), 1.3, 1.8)
	else:
		_beam(b.soon(1.0, 0.85), 1.0)
		if _late() > 0:
			_beam(b.run.prey_pos(), 1.25, 1.8)


func act(dt: float, to: Vector3, d: Vector3) -> void:
	call("_" + b.state, dt, to, d)



func _sky_rain(_dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(d * 1.5, d, 1)
	if b.t > 0.0:
		return
	b.t = 0.4 - b.phase * 0.05 - _late() * 0.03
	b.n += 1
	_beam(b.around(b.n, 6.0, 1.05), 1.05)
	if b.n % 3 == 0:
		_ball(_on(b.soon(0.95), TOP), 0.95, 2.2)
	if b.n == 1:
		Sfx.play_at("shrine", b.at, 0.6, 2.0)
	if b.n >= 9 + b.phase * 3 + _late() * 2:
		b._breather(1.5)



func _sky_fence(_dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(Vector3.ZERO, d, 1)
	if b.t > 0.0:
		return
	if b.n >= 3 + b.phase + _late() / 2:
		b._breather(1.5)
		return
	b.t = 1.25 - b.phase * 0.12
	b.n += 1
	var mid: Vector3 = b.soon(1.15, [0.9, 0.5][b.n % 2])
	var way: Vector3 = d if b.n % 2 == 1 else d.cross(Vector3.UP)
	var side: Vector3 = way.cross(Vector3.UP)
	var gap: int = b.run.rng.randi_range(-2, 2)
	for k: int in range(-4, 5):
		if k != gap:
			_beam(mid + side * k * 3.6, 1.15, 1.75, 0.5)
	_ball(_on(mid + side * gap * 3.6, TOP + 0.4), 1.15, 1.9)
	Sfx.play_at("warn", mid, 1.1, -3.0)



func _sky_duck(_dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(d * 1.5, d, 1)
	if b.t > 0.0:
		return
	if b.n >= 4 + b.phase + _late() / 2:
		b._breather(1.5)
		return
	b.t = 1.0 - b.phase * 0.1
	b.n += 1
	var mid: Vector3 = b.soon(0.8, 0.9)
	var high: bool = b.n % 2 == 0 if b.n < 4 else b.run.rng.randf() < 0.5
	for k: int in 7:
		var p: Vector3 = mid + (Vector3(sin(k * TAU / 6.0), 0, cos(k * TAU / 6.0)) * 4.1 if k > 0 else Vector3.ZERO)
		if high:
			_ball(_on(p, TOP), 0.85, 2.3)
		else:
			_low(p, 0.85, 2.7)
	Sfx.play_at("warn", mid, 1.5 if high else 0.8, -3.0)



func _sky_walk(_dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(Vector3.ZERO, d, 1)
	if b.t > 0.0:
		return
	if b.n >= 3 + b.phase:
		b._breather(1.6)
		return
	b.t = 1.7 - b.phase * 0.2
	b.n += 1
	var mid: Vector3 = b.soon(1.6, 0.7)
	var many: int = 2 + int(b.phase > 0) + int(_late() > 1)
	var turn: float = b.run.rng.randf() * TAU
	for k: int in many:
		var from: = Vector3(sin(turn + TAU * k / many), 0, cos(turn + TAU * k / many))
		b.run.sweep_zone(mid + from * 9.0, - from.rotated(Vector3.UP, 0.18) * (7.0 + b.phase), 1.8, 1.05 * Boss.WARN, 2.5, b.dmg(0.65), mark)
	Sfx.play_at("shrine", mid, 0.8, 1.0)



func _sky_wheel(_dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(Vector3.ZERO, d, 1)
	if b.n == 0:
		b.beam_a = atan2(d.x, d.z) + 0.8
	if b.t > 0.0:
		return
	b.t = 0.36 - b.phase * 0.03
	b.n += 1
	b.beam_a -= 0.24
	var arms: int = 2 + int(b.phase > 1)
	for k: int in arms:
		var a: float = b.beam_a + TAU * k / arms
		for s: int in 5:
			_beam(b.at + Vector3(sin(a), 0, cos(a)) * (5.0 + s * 4.2), 0.9, 1.7, 0.1)
	if b.n % 4 == 0:
		_ball(_on(b.soon(0.8), TOP), 0.8, 2.2)
	if b.n >= 15:
		b._breather(1.6)



func _sky_net(_dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(d, d, 1)
	if b.t > 0.0:
		return
	if b.n >= 2 + b.phase + _late() / 2:
		b._breather(1.6)
		return
	b.t = 2.3 - b.phase * 0.25
	b.n += 1
	var mid: Vector3 = b.soon(1.0, 0.8)
	var out: int = b.run.rng.randi() % 10
	for k: int in 10:
		if posmod(k - out, 10) > 1:
			var from: = Vector3(sin(TAU * k / 10.0), 0, cos(TAU * k / 10.0))
			b.run.sweep_zone(mid + from * 9.5, - from * 2.6, 1.5, 1.0 * Boss.WARN, 1.5, b.dmg(0.6), mark)
	_beam(mid, 2.1, 4.0, 0.3)
	Sfx.play_at("warn", mid, 0.9, 0.0)



func _sky_hail(_dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(d * 2.0, d, 1)
	if b.t > 0.0:
		return
	b.t = 0.13 - b.phase * 0.015
	b.n += 1
	if b.n == 1:
		Sfx.play_at("roar", b.at, 1.3, 2.0)
	var p: Vector3 = _on(b.around(b.n, 8.0, 1.1), 0.0)
	var fall: float = 1.1 * Boss.WARN
	b.horde.bolt(p + Vector3(0, 24.0, 0), Vector3(0, - (24.0 - 0.5 * 14.0 * fall * fall) / fall, 0), b.dmg(0.55), bolt, 0.62, fall + 0.6, 14.0, 0.0, 0.0)
	b.run.shot_by_boss(fall + 0.6)
	b.run.zone(p, 1.3, fall, 0.0, 0.0, mark)
	b.run.threats[-1]["counts"] = true
	if b.n % 7 == 0:
		_ball(_on(b.soon(0.9), TOP + 0.3), 0.9)
	if b.n >= 26 + b.phase * 8 + _late() * 5:
		b._breather(1.5)
