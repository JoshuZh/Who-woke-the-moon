class_name BossSecond
extends RefCounted





const WHO: Dictionary = {
	"baaron": {"at": 0.5, "to": "baaron2", "says": "You shaved him", "trick": true, "moves": {"zip": [5, 0.46, 38.0, 17.0, 2.6], "sneeze": [3, 9, 1.5, 3, 15.0], "rows": [4, 12.0, 3]}},
	"scarecrow": {"at": 0.4, "bell": true, "to": "scarecrow2", "says": "The coat is moving", "trick": false, "moves": {"zip": [4, 0.6, 34.0, 24.0, 3.6], "spiral": [34, 0.1, 3, 11.0, 2], "call": ["raven", 9], "rain": [18, 0.17]}},
	"bedthing": {"at": 0.5, "bell": true, "to": "bedthing2", "says": "It never needed the bed", "trick": true, "moves": {"claws": [5, 0.62], "hops": [3, 1.25, 6.0, 0], "sneeze": [4, 7, 1.1, 5, 14.0]}},
	"oldtock": {"at": 0.34, "bell": true, "to": "oldtock2", "says": "He sprang a spring", "trick": true, "moves": {"hops": [5, 1.2, 5.6, 14], "ticktock": [6, 0.85], "spiral": [40, 0.09, 2, 12.0, 2], "zip": [3, 0.55, 32.0, 20.0, 3.0]}},
	"jack": {"at": 0.34, "to": "jack2", "says": "Now he is out", "trick": false, "moves": {"hops": [6, 1.1, 5.0, 10], "sneeze": [5, 8, 1.7, 3, 14.0], "coil": [9, 0.42], "zip": [4, 0.5, 36.0, 18.0, 2.8]}},
	"claw": {"at": 0.5, "to": "claw", "says": "Tilt! Free play now", "trick": false, "late": true, "moves": {"claws": [5, 0.62], "zip": [4, 0.5, 36.0, 18.0, 2.8], "rain": [18, 0.17], "call": ["goldfish", 9]}},
	"moon": {"at": 0.5, "to": "moon", "says": "This side was never meant to be seen", "trick": true, "name": "The Far Side of the Moon", "title": "Nobody was meant to see this", "moves": {"hole": [6, 0.95], "rows": [5, 13.0, 4], "coil": [8, 0.55], "spiral": [44, 0.09, 3, 10.5, 4]}},
}
const LATE_FORMS: bool = false
const FALLS: float = 1.7
const RISES: float = 1.5

var b: Boss
var run: Run
var horde: Horde
var def: Dictionary
var _side: float = 1.0


func _init(boss: Boss) -> void:
	b = boss
	run = b.run
	horde = b.horde
	def = WHO[Db.FOES[b.kind]["id"]]


static func turns(r: Run, kind_: int) -> bool:
	var w: Dictionary = WHO.get(Db.FOES[kind_]["id"], {})
	if w.has("late") and not LATE_FORMS:
		return false
	return not w.is_empty() and (r.night.bells > 0 or not w.has("bell") or r.deep() >= 2)




func fall() -> void:
	b.state = "turn"
	b.t = 0.0
	b.n = 0
	b.turned = 0.0
	horde.foe_shield(b.id, true)
	horde.clear_bolts(b.at, 90.0)
	run.punch(90)



func turn(dt: float, d: Vector3) -> void:
	var was: float = b.turned
	b.turned += dt
	b._go(Vector3.ZERO, d, 1)
	if b.kind != 15:
		horde.foe_sink(b.id, float(b.f()["height"]) * (0.55 * smoothstep(0.0, FALLS * 0.8, b.turned) if b.turned < FALLS else 0.55 * (1.0 - smoothstep(FALLS, FALLS + 0.5, b.turned))))
	if was == 0.0:
		Sfx.play_at("roar", b.at, 0.55, 4.0)
		run.shake(0.8)
	if fmod(was, 0.14) > fmod(b.turned, 0.14) and b.turned < FALLS:
		var a: float = run.time * 9.0
		horde.burst(b.at + Vector3(sin(a) * 2.0, 1.5 + b.turned, cos(a) * 2.0), 2, 7, 9.0, b.f()["blood"], 0.5, 0.7)
		run.fx.ring(b.at, 10.0 - 5.0 * b.turned, Color("fff0b0"), 0.3)
		run.shake(0.15 + b.turned * 0.15)
	if was < FALLS and b.turned >= FALLS:
		b.become(1)
	if b.turned >= FALLS + RISES and not b._guest():
		horde.foe_shield(b.id, false)
		horde.foe_sink(b.id, 0.0)
		b.last = ""
		b._breather(0.5)


func up() -> void:
	var f: Dictionary = b.f()
	run.boss_came.emit(f["name"], f["title"])
	run.shouted.emit(def["says"], str(f.get("name", "")))
	run.shake(1.0)
	Sfx.play_at("roar", b.at, 1.25, 7.0)
	Sfx.play("slam", 0.6, 2.0)
	Sfx.duck(0.6)
	for k: int in 3:
		run.fx.ring(b.at, 6.0 + k * 6.0, f["blood"], 0.4 + k * 0.2)
	horde.burst(b.at + Vector3(0, 2.5, 0), 1, 50, 17.0, f["blood"], 0.6, 1.2)
	horde.burst(b.at + Vector3(0, 1.0, 0), 0, 26, 13.0, Color(1, 0.96, 0.9, 0.9), 1.6, 0.8)
	if not b._guest():
		horde.pick(4, b.at + Vector3(0, 1, 0), 1, 1)




func act(dt: float, to: Vector3, d: Vector3) -> void:
	match b.state:
		"wait", "rest":
			b._go(Vector3.ZERO, d)
			if b.t <= 0.0:
				b.state = "walk"
				b.t = 0.0 if b._chain else 0.9 - b.phase * 0.2
		"walk":
			b._go(d * float(b.f()["speed"]) * Boss.PACE if to.length() > 5.0 else Vector3.ZERO, d)
			if b.t <= 0.0:
				var l: PackedStringArray = []
				for k: String in def["moves"]:
					l.append("two_" + k)
				b._next(l)
				b.t = 0.0
		_:
			var what: String = b.state.trim_prefix("two_")
			if def["moves"].has(what):
				call("_" + what, def["moves"][what], dt, to, d)
			elif not b._guest():
				b.state = "rest"



func _zip(p: Array, _dt: float, _to: Vector3, d: Vector3) -> void:
	var wind: float = maxf(0.34, p[1] - 0.06 * (b.phase - 1))
	if b.n % 2 == 0:
		if b.t <= 0.0:
			if b.n >= int(p[0]) * 2:
				b._breather(1.4)
				return
			b.n += 1
			b.t = wind
			b.aim_ = b.ahead(p[2], 0.95)
			run._warn_rush(b.at, atan2(b.aim_.x, b.aim_.z), p[3], p[4], wind)
			Sfx.play_at("whoosh", b.at, 0.7, 1.0)
		else:
			b._go(Vector3.ZERO, d)
	elif b.t > 0.0:
		b._go(- b.aim_ * 2.5, b.aim_, 1)
	elif b.t > - float(p[3]) / float(p[2]) * Boss.PACE:
		b._go(b.aim_ * float(p[2]), b.aim_, 2)
	else:
		b.n += 1
		b.t = 0.22
		b._go(Vector3.ZERO, b.aim_)
		horde.burst(b.at, 0, 8, 6.0, Color(1, 0.96, 0.9, 0.8), 1.0, 0.5)



func _sneeze(p: Array, _dt: float, _to: Vector3, d: Vector3) -> void:
	if b.n == 0:
		b.n = 1
		b.t = 0.75
		Sfx.play_at("roar", b.at, 1.6, 2.0)
	b._go(Vector3.ZERO, d, 1)
	if b.t > 0.0:
		return
	b.n += 1
	b.t = 0.55 - b.phase * 0.06
	var aim: Vector3 = b.ahead(p[4], 0.9)
	var many: int = int(p[1]) + b.phase * 2
	var gap: int = run.rng.randi() % many
	for k: int in many:
		if absi(k - gap) == 0 and b.n % 2 == 0:
			continue
		b._throw(b.at + Vector3(0, 1.3, 0), aim.rotated(Vector3.UP, (float(k) / (many - 1) - 0.5) * float(p[2])), p[4], b.dmg(0.5), int(p[3]), 0.45, 5.0)
	run.shake(0.25)
	Sfx.busy("shoot", 0.6, 0.0, b.at)
	if b.n > int(p[0]) + b.phase:
		b._breather(1.4)



func _rows(p: Array, _dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(Vector3.ZERO, d, 1)
	if b.t > 0.0:
		return
	if b.n >= int(p[0]):
		b._breather(1.6)
		return
	b.n += 1
	b.t = 1.15 - b.phase * 0.12
	var go: Vector3 = d.rotated(Vector3.UP, [0.0, PI / 2.0, - PI / 2.0][b.n % 3])
	var side: Vector3 = go.cross(Vector3.UP)
	var mid: Vector3 = b.soon(1.0, 0.8)
	var gap: int = run.rng.randi_range(-2, 2)
	for k: int in range(-4, 5):
		if k == gap:
			continue
		run.sweep_zone(mid - go * 15.0 + side * k * 3.4, go * float(p[1]), 1.7, 0.8 * Boss.WARN, 2.6, b.dmg(0.6), int(p[2]))
	Sfx.play_at("whoosh", b.at, 0.5, 0.0)



func _spiral(p: Array, _dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(d * 1.5, d, 1)
	if b.t > 0.0:
		return
	b.t = p[1]
	b.n += 1
	var arms: int = int(p[2]) + b.phase - 1
	var a: float = 0.19 * (b.n if b.n < int(p[0]) / 2 else int(p[0]) - b.n)
	for k: int in arms:
		var x: float = a + TAU * k / arms
		b._throw(b.at + Vector3(0, 1.2, 0), Vector3(sin(x), 0, cos(x)), p[3], b.dmg(0.5), int(p[4]), 0.42, 6.0)
	if b.n % 4 == 0:
		Sfx.busy("shoot", 1.3, -8.0, b.at)
	if b.n >= int(p[0]):
		b._breather(1.4)



func _call(p: Array, _dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(Vector3.ZERO, d, 1)
	if b.n == 0:
		b.n = 1
		b.t = 1.0
		Sfx.play_at("roar", b.at, 1.5, 4.0)
		var many: int = int(p[1]) + b.phase * 3
		for k: int in many:
			var a: float = TAU * k / many
			run.add_foe(Db.at(Db.FOES, p[0]), b.at + Vector3(sin(a) * 5.0, 3.0, cos(a) * 5.0))
	elif b.t <= 0.0:
		b._breather(0.5)



func _rain(p: Array, _dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(d * 3.0, d, 1)
	if b.t > 0.0:
		return
	b.t = p[1]
	b.n += 1
	b.mark(b.around(b.n, 8.0, 0.95), 2.3, 0.95 * Boss.WARN, 0.0, b.dmg(0.7), 1)
	if b.n >= int(p[0]) + b.phase * 5:
		b._breather(1.4)



func _claws(p: Array, _dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(d * 4.0, d, 1)
	if b.t > 0.0:
		return
	if b.n >= int(p[0]) + b.phase:
		b._breather(1.3)
		return
	b.n += 1
	b.t = 0.72 - b.phase * 0.08
	var mid: Vector3 = b.soon(p[1], 0.95)
	var go: Vector3 = d.rotated(Vector3.UP, [0.5, -0.5][b.n % 2])
	var side: Vector3 = go.cross(Vector3.UP)
	for k: int in 4:
		for j: int in 5:
			b.mark(mid + side * (k - 1.5) * 3.4 + go * (j - 2) * 2.0, 1.25, float(p[1]) * Boss.WARN + j * 0.05, 0.0, b.dmg(0.8), 3)
	Sfx.play_at("whoosh", b.at, 0.9, 0.0)



func _hops(p: Array, _dt: float, _to: Vector3, d: Vector3) -> void:
	var hang: float = float(p[1])
	if b.n % 2 == 0:
		b._go(Vector3.ZERO, d, 1)
		if b.t <= 0.0:
			if b.n >= int(p[0]) * 2:
				b._breather(1.3)
				return
			b.n += 1
			var goal: Vector3 = b.soon(hang, 0.9)
			var far: Vector3 = (goal - b.at).limit_length(30.0)
			b._go(Vector3(far.x / hang, 26.0 * hang * 0.5, far.z / hang), d, 2)
			b.mark(b.at + far, p[2], hang, 0.0, b.dmg(0.9), 0)
			b.t = hang * Boss.PACE
			Sfx.play_at("boing", b.at, 0.6, 2.0)
	elif b.t <= -0.05:
		b.n += 1
		b.t = 0.18
		run.shake(0.5)
		run.fx.ring(b.at, p[2], b.f()["blood"], 0.4)
		Sfx.play_at("slam", b.at, 1.0, 0.0)
		if int(p[3]) > 0:
			b.ring_of(int(p[3]) + b.phase * 2, 4, 10.5, b.at + Vector3(0, 0.9, 0), b.n * 0.2)



func _ticktock(p: Array, _dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(Vector3.ZERO, d, 1)
	if b.t > 0.0:
		return
	if b.n >= int(p[0]) + b.phase:
		b._breather(1.4)
		return
	if b.n % 2 == 0:
		b.own.mid = b.soon(0.6, 0.8).snapped(Vector3(0.1, 0.1, 0.1))
	b.n += 1
	b.t = float(p[1]) - b.phase * 0.08
	for x: int in range(-3, 4):
		for z: int in range(-3, 4):
			if posmod(x + z, 2) == b.n % 2:
				run.zone(b.own.mid + Vector3(x, 0, z) * 4.4, 2.35, float(p[1]) * Boss.WARN, 0.0, b.dmg(0.75), 1)
	Sfx.play_at("gong", b.at, 2.0 if b.n % 2 == 0 else 1.6, -4.0)



func _coil(p: Array, _dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(Vector3.ZERO, d, 1)
	if b.t > 0.0:
		return
	if b.n % 4 == 0:
		b.own.mid = b.soon(0.9, 0.9)
		_side = run.rng.randf() * TAU
	b.t = p[1]
	b.n += 1
	var r: float = 15.0 - 3.6 * ((b.n - 1) % 4)
	var many: int = maxi(6, int(r * 1.6))
	for k: int in many:
		var a: float = TAU * k / many
		if absf(angle_difference(a, _side + b.n * 0.5)) < 0.45:
			continue
		run.zone(b.own.mid + Vector3(sin(a), 0, cos(a)) * r, 2.0, 0.95 * Boss.WARN, 0.0, b.dmg(0.7), 4)
	if b.n >= int(p[0]) + b.phase * 2:
		b._breather(1.6)



func _hole(p: Array, dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(Vector3.ZERO, d, 1)
	b._tug(dt, 7.0)
	if b.n == 0 and b.t <= 0.0:
		Sfx.play_at("splash", b.at, 0.4, 4.0)
	if b.t > 0.0:
		return
	b.t = p[1]
	b.n += 1
	run.fx.ring(b.at, 26.0, Color("b08aff"), 0.7)
	b.ring_of(16 + b.phase * 3, 4, 8.5, b.at + Vector3(0, 1.0, 0), b.n * 0.17)
	if b.n % 2 == 0:
		b.mark(b.at, 8.5, 1.7, 0.0, b.dmg(0.9), 3)
	if b.n >= int(p[0]) + b.phase:
		b._breather(1.8)
