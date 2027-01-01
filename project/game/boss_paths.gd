class_name PathBoss
extends Boss



const BEAMS: int = 4
const SHADE: float = 4.2

var rays: MeshInstance3D
var more: Array[MeshInstance3D] = []
var shades: Array[Vector3] = []
var cover: Array[MeshInstance3D] = []
var burn: float = 0.0
var _side: = Vector3.RIGHT


func _setup() -> void:
	if kind != 20:
		return
	_orb(preload("res://art/sun.gdshader"), "sunhand")
	rays = World.single("sunrays")
	run.add_child(rays)
	var m: ShaderMaterial = (beam.material_override as ShaderMaterial)
	m.set_shader_parameter("tint", Color("ff8a1a"))
	m.set_shader_parameter("width", 2.0)
	for k: int in BEAMS - 1:
		var b: MeshInstance3D = beam.duplicate()
		run.add_child(b)
		more.append(b)


func _act(dt: float, to: Vector3, d: Vector3) -> void:
	match kind:
		16: _jack(dt, to, d)
		17: _fridge(dt, to, d)
		18: _net(dt, to, d)
		19: _sock(dt, to, d)
		20: _sun(dt, to, d)



func _idle(d: Vector3, moves: PackedStringArray, stroll: float) -> void:
	if state == "walk":
		_go(d * float(f()["speed"]) * PACE * (1.0 + phase * 0.18), d)
		if t <= 0.0:
			_next(moves)
			t = 0.0
	else:
		_go(Vector3.ZERO, d)
		if t <= 0.0:
			state = "walk"
			t = 0.0 if _chain else stroll - phase * 0.35


func _done(rest: float) -> void:
	_breather(rest)



func _row(from: Vector3, dir: Vector3, count: int, gap: float, r: float, delay: float, each: float, x: float, kind_: int) -> void:
	for k: int in count:
		mark(from + dir * gap * k, r, delay + each * k, 0.0, dmg(x), kind_)


func _fan(d: Vector3, count: int, wide: float, speed: float, kind_: int, r: float, high: float = 1.0) -> void:
	for k: int in count:
		var v: Vector3 = d.rotated(Vector3.UP, (float(k) / maxi(1, count - 1) - 0.5) * wide)
		_throw(at + Vector3(0, high, 0) + d * 2.0, v, speed, dmg(0.55), kind_, r, 6.0)


func landed(p: Vector3) -> void:
	if kind == 16 and state == "hop":
		run.shake(0.6)
		Sfx.play_at("slam", p, 1.0, 3.0)
		run.fx.ring(p, 7.0, Color("ffd8e0"), 0.45)
		horde.burst(p, 0, 22, 10.0, Color(1, 0.95, 0.9, 0.85), 1.1, 0.6)
		mark(p, 5.5, 0.01, 0.0, dmg(0.9), 0)
		if phase > 0:
			ring_of(8 + phase * 4, 4, 10.0, p + Vector3(0, 0.9, 0), run.rng.randf())
		t = 0.5
		if n > 2 + phase:
			_done(1.5)
		return
	super.landed(p)




func _jack(_dt: float, to: Vector3, d: Vector3) -> void:
	match state:
		"wait", "rest", "walk": _idle(d, ["hop", "pop", "juggle", "band", "punch"], 1.5)
		"hop":
			if t <= 0.0:
				n += 1
				var hang: float = 1.2
				var far: Vector3 = (soon(hang * 0.8) - at).limit_length(20.0)
				_go(Vector3(far.x / hang, 26.0 * hang * 0.5, far.z / hang), d, 2)
				mark(at + far, 5.5, hang, 0.0, 0.0, 0)
				t = 3.0
		"pop":
			_go(Vector3.ZERO, d, 1)
			if n < 9:
				if t <= 0.0:
					n += 1
					t = 0.31 - n * 0.022
					Sfx.play_at("coin", at, 0.7 + n * 0.09, -2.0)
					if n == 1:
						mark(at, 10.5, 1.8 / PACE, 0.0, dmg(1.1), 0)
			elif t <= 0.0:
				Sfx.play_at("boing", at, 0.6, 5.0)
				run.shake(0.8)
				run.fx.ring(at, 10.5, Color("ffd23e"), 0.5)
				horde.burst(at + Vector3(0, 2, 0), 1, 60, 16.0, Color("ff5a78"), 0.5, 1.2)
				ring_of(18 + phase * 6, 1, 11.0, at + Vector3(0, 0.9, 0))
				ring_of(12 + phase * 4, 4, 7.5, at + Vector3(0, 0.9, 0), 0.2)
				_done(1.9)
		"juggle":
			_go(d * 2.0, d, 1)
			if t <= 0.0:
				t = 0.24 - phase * 0.03
				n += 1
				var a: float = n * 2.4
				_lob(at + Vector3(0, 5.0, 0), around(n, 6.0, 1.15 * WARN), 1.15 * WARN, 1 + n % 2 * 3, 2.7)
				if n > 13 + phase * 5:
					_done(1.5)
		"band":
			_go(Vector3.ZERO, d, 1)
			if n == 0:
				n = 1
				t = 1.4
				var side: Vector3 = d.cross(Vector3.UP)
				for k: int in 8 + phase * 4:
					var p: Vector3 = run.prey_pos() + side * (17.0 if k % 2 == 0 else -17.0) + d * ((k / 2) * 2.4 - 4.0)
					run.add_foe(73, Vector3(p.x, horde.ground(p.x, p.z), p.z))
			elif t <= 0.0:
				_done(1.0)
		"punch":
			if t <= 0.0:
				if n >= 3 + phase:
					_done(1.4)
					return
				n += 1
				t = 0.85
				var d2: Vector3 = ahead(24.0, 0.9)
				aim_ = d2
				_row(at + d2 * 3.0, d2, 9, 2.8, 2.0, 0.75 * WARN, 0.03, 0.9, 0)
				run.arms.later(0.75 * WARN, func() -> void:
					if run.boss == self:
						Sfx.play_at("boing", at, 0.9, 2.0)
						run.fx.beam(at + Vector3(0, 1.6, 0), at + aim_ * 26.0 + Vector3(0, 1.4, 0), 1.1, Color("ff4a5a"), 0.25))
			_go(Vector3.ZERO, aim_, 1)




func _fridge(dt: float, to: Vector3, d: Vector3) -> void:
	match state:
		"wait", "rest", "walk": _idle(d, ["breath", "ice", "gravy", "doors", "toasts", "leap"], 1.7)
		"breath":
			if n == 0:
				n = 1
				t = 0.9
				beam_a = atan2(d.x, d.z)
				_side = Vector3(1.0 if run.rng.randf() < 0.5 else -1.0, 0, 0)
				Sfx.play_at("roar", at, 1.3, 3.0)
				for k: int in 6:
					run.zone(at + d * (3.0 + k * 3.2), 1.6 + k * 0.35, 0.95, 0.0, 0.0, 2)
			var turn: float = beam_a - _side.x * 1.0 + _side.x * maxf(0.0, n - 1) * 0.052
			_go(Vector3.ZERO, Vector3(sin(turn), 0, cos(turn)), 1)
			if n > 0 and t <= 0.0:
				t = 0.055
				n += 1
				var a: float = turn + run.rng.randf_range(-0.12, 0.12)
				_throw(at + Vector3(sin(a) * 2.0, 1.1, cos(a) * 2.0), Vector3(sin(a), 0, cos(a)), 15.0, dmg(0.42), 2, 0.5, 1.9)
				if n > 40 + phase * 12:
					_done(1.6)
		"ice":
			_go(d * 1.5, d, 1)
			if t <= 0.0:
				t = 0.3 - phase * 0.04
				n += 1
				var p: Vector3 = around(n, 8.0, 1.15 * WARN)
				_lob(at + Vector3(0, 4.5, 0), p, 1.15 * WARN, 2, 2.6)
				mark(p, 2.6, 1.15 * WARN, 4.0, dmg(0.35), 2)
				if n > 9 + phase * 4:
					_done(1.5)
		"gravy":
			if n == 0:
				n = 1
				t = 0.7
				aim_ = d
				Sfx.play_at("roar", at, 0.6, 5.0)
			if t > 0.0:
				aim_ = d
				_go(Vector3.ZERO, d, 1)
			else:
				aim_ = (aim_ + d * dt * 2.2).normalized()
				_go(aim_ * 18.0 * PACE, aim_, 2)
				burn -= dt
				if burn <= 0.0:
					burn = 0.2
					mark(at, 2.7, 0.72 * WARN, 5.0, dmg(0.4), 3)
				if t < -2.6 - phase * 0.6:
					_done(1.7)
		"doors":
			_go(Vector3.ZERO, d, 1)
			if t <= 0.0:
				t = 0.75 - phase * 0.08
				n += 1
				d = ahead(11.5) if n % 2 == 1 else d
				Sfx.play_at("slam", at, 1.3, 1.0)
				_fan(d.rotated(Vector3.UP, 0.12 * (1 if n % 2 == 0 else -1)), 9 + phase * 2, 2.1, 11.5, 2 if n % 2 == 0 else 3, 0.55)
				if n >= 4 + phase:
					_done(1.4)
		"toasts":
			_go(Vector3.ZERO, d, 1)
			if n < 12 + phase * 5:
				n += 1
				t = 0.8
				var a: float = n * 1.3
				run.add_foe(76, at + Vector3(sin(a) * 3.4, 0, cos(a) * 3.4))
			elif t <= 0.0:
				_done(0.9)
		"leap":
			if n == 0:
				n = 1
				t = 0.75
				_go(Vector3.ZERO, d, 1)
			elif n == 1 and t <= 0.0:
				n = 2
				var goal: Vector3 = soon(1.2)
				_go(Vector3((goal.x - at.x) / 1.5, 19.5, (goal.z - at.z) / 1.5), d, 2)
				mark(goal, 7.0, 1.5, 0.0, 0.0, 0)
				t = 2.6
			elif n == 2 and t <= 0.0:
				_done(1.0)




func _net(dt: float, to: Vector3, d: Vector3) -> void:
	match state:
		"wait", "rest", "walk": _idle(d, ["threads", "feathers", "roll", "reel", "clouds"], 1.3)
		"threads":
			_go(d * 2.0, d, 1)
			if t <= 0.0:
				t = 0.95 - phase * 0.12
				n += 1
				var a: float = run.rng.randf() * PI
				var mid: Vector3 = soon(0.9 * WARN * [0.5, 1.0][n % 2])
				for arm: int in 2 + int(phase > 0):
					var v: = Vector3(sin(a + arm * PI / (2 + int(phase > 0))), 0, cos(a + arm * PI / (2 + int(phase > 0))))
					_row(mid - v * 15.0, v, 13, 2.5, 1.45, 0.9 * WARN, 0.012, 0.85, 3)
				Sfx.play_at("shrine", at, 1.5, -6.0)
				if n > 4 + phase:
					_done(1.4)
		"feathers":
			_go(d.cross(Vector3.UP) * 5.0, d, 1)
			if t <= 0.0:
				t = 0.34 - phase * 0.04
				n += 1
				_fan(ahead(13.0) if n % 2 == 0 else d, 5 + phase * 2, 0.5 + (n % 3) * 0.45, 13.0, 3 if n % 2 == 0 else 5, 0.42, 1.2)
				if n > 9 + phase * 2:
					_done(1.4)
		"roll":
			if n % 2 == 0:
				if t <= 0.0:
					if n >= 4 + phase * 2:
						_done(1.6)
						return
					n += 1
					t = 0.8 - phase * 0.1
					aim_ = ahead(30.0, 0.9)
					_row(at, aim_, 11, 3.0, 1.7, 0.8, 0.0, 0.0, 0)
					Sfx.play_at("roar", at, 1.5, 3.0)
			elif t > 0.0:
				_go(Vector3.ZERO, aim_, 1)
			elif t > -0.95:
				_go(aim_ * 29.0 * PACE, aim_, 2)
				burn -= dt
				if burn <= 0.0:
					burn = 0.16
					for s: int in [-1, 1]:
						_throw(at + Vector3(0, 1.0, 0), aim_.cross(Vector3.UP) * s, 8.0, dmg(0.45), 5, 0.36, 3.0)
			else:
				n += 1
				t = 0.4
				_go(Vector3.ZERO, aim_)
		"reel":
			_go(Vector3.ZERO, d, 1)
			if n == 0:
				n = 1
				t = 2.0
				mark(at, 8.5, 2.0 / PACE, 0.0, dmg(1.2), 3)
				Sfx.play_at("roar", at, 0.9, 4.0)
				run.say("%s is reeling you in!" % f()["name"])
			elif n == 1:
				_tug(dt, - (6.0 + phase * 1.2))
				burn -= dt
				if burn <= 0.0:
					burn = 0.12
					run.fx.beam(at + Vector3(0, 3.2, 0), run.hero.pos + Vector3(0, 1, 0), 0.35, Color("f4e4ff"), 0.12)
				if t <= 0.0:
					n = 2
					t = 0.1
					run.shake(0.8)
					run.fx.ring(at, 8.5, Color("d8a0ff"), 0.5)
					Sfx.play_at("slam", at, 1.1, 4.0)
					ring_of(20 + phase * 5, 5, 11.0, at + Vector3(0, 1, 0))
			elif t <= 0.0:
				_done(1.6)
		"clouds":
			_go(Vector3.ZERO, d, 1)
			if n == 0:
				n = 1
				t = 1.2
				for k: int in 7 + phase * 3:
					run.add_foe(23, run.ring_spot(12.0, 18.0))
			elif t <= 0.0:
				_done(0.9)




func _sock(dt: float, to: Vector3, d: Vector3) -> void:
	if state != "dive":
		horde.foe_sink(id, 0.0)
	match state:
		"wait", "rest", "walk": _idle(d, ["dive", "lash", "buttons", "socks", "dive"], 1.2)
		"dive":
			match n:
				0:
					n = 1
					t = 0.7
					Sfx.play_at("roar", at, 0.8, 4.0)
				1:
					_go(Vector3.ZERO, d, 1)
					horde.foe_sink(id, (1.0 - clampf(t / 0.7, 0.0, 1.0)) * 7.0)
					if t <= 0.0:
						n = 2
						t = 2.0 - phase * 0.3
				2:
					horde.foe_sink(id, 7.0)
					_go(d * minf(to.length() * 4.0, 16.0 + phase * 2.0), d, 2)
					burn -= dt
					if burn <= 0.0:
						burn = 0.09
						horde.burst(at + Vector3(0, 0.3, 0), 0, 4, 4.0, Color("c89070"), 0.9, 0.5)
					if t <= 0.0:
						n = 3
						t = 1.1
						_go(Vector3.ZERO, d)
						mark(at, 5.4, 1.1 / PACE, 0.0, dmg(1.1), 0)
				3:
					_go(Vector3.ZERO, d)
					horde.foe_sink(id, 7.0)
					if t <= 0.0:
						spin = 0.0
						n = 4
						t = 0.35
						run.shake(0.8)
						run.fx.ring(at, 5.4, Color("ffb070"), 0.45)
						Sfx.play_at("slam", at, 0.8, 5.0)
						horde.burst(at, 0, 40, 14.0, Color("d8a080"), 1.4, 0.8)
						ring_of(12 + phase * 5, 3, 10.0, at + Vector3(0, 0.9, 0))
				4:
					horde.foe_sink(id, clampf(t / 0.35, 0.0, 1.0) * 7.0)
					if t <= 0.0:
						horde.foe_sink(id, 0.0)
						_side.y += 1.0
						if _side.y < 2 + phase:
							n = 0
							t = 0.0
						else:
							_side.y = 0.0
							_done(1.8)
		"lash":
			_go(Vector3.ZERO, d, 1)
			if t <= 0.0:
				n += 1
				if n > 3 + phase:
					_done(1.4)
					return
				t = 1.0 - phase * 0.1
				var s: float = 1.0 if n % 2 == 0 else -1.0
				for k: int in 11:
					var v: Vector3 = d.rotated(Vector3.UP, s * (k - 5) * 0.22)
					for r: int in 3:
						mark(at + v * (4.5 + r * 4.0), 2.1, 0.7 * WARN + k * 0.035, 0.0, dmg(0.85), 1)
		"buttons":
			_go(d * 2.0, d, 1)
			if t <= 0.0:
				t = 0.13
				n += 1
				if n % 4 == 0:
					_lob(at + Vector3(0, 5.0, 0), soon(1.1 * WARN, 0.9), 1.1 * WARN, 4, 2.6)
				else:
					var a: float = atan2(d.x, d.z) + sin(n * 0.35) * 0.8
					_throw(at + Vector3(0, 1.0, 0), Vector3(sin(a), 0, cos(a)), 13.0, dmg(0.5), 4, 0.45, 5.0)
				if n > 28 + phase * 8:
					_done(1.4)
		"socks":
			_go(Vector3.ZERO, d, 1)
			if n == 0:
				n = 1
				t = 1.2
				for k: int in 9 + phase * 4:
					var p: Vector3 = run.ring_spot(10.0, 16.0)
					horde.burst(p, 0, 8, 6.0, Color("d8a080"), 0.9, 0.5)
					run.add_foe(24, p)
			elif t <= 0.0:
				_done(0.9)




func _sun(dt: float, to: Vector3, d: Vector3) -> void:
	var keep: Vector3 = d * clampf(to.length() - 13.0, -5.0, 6.0) + d.cross(Vector3.UP) * sin(spin * 0.4) * 3.0
	glare -= dt
	_hands(dt)
	match state:
		"wait", "rest":
			_go(keep, d)
			if t <= 0.0:
				_next(["slap", "flares", "beams", "noon", "spiral", "coffee"] if phase > 0 else ["slap", "flares", "beams", "spiral"])
				t = 0.2
		"slap":
			_go(keep * 0.5, d, 1)
			if t <= 0.0:
				t = 0.75 - phase * 0.12
				n += 1
				_slap(n % 2)
				if n > 5 + phase * 2:
					_done(1.7)
		"flares":
			_go(keep, d)
			if t <= 0.0:
				t = 0.22 - phase * 0.03
				n += 1
				var p: Vector3 = around(n, 10.0, 1.25 * WARN)
				_lob(at + Vector3(0, 7.0, 0), p, 1.25 * WARN, 0, 2.5)
				mark(p, 2.5, 1.25 * WARN, 3.0, dmg(0.35), 1)
				if n > 16 + phase * 5:
					_done(1.4)
		"spiral":
			_go(Vector3.ZERO, d, 1)
			if t <= 0.0:
				t = 0.13
				n += 1
				for k: int in 2 + phase:
					for s: int in [-1, 1]:
						var a: float = n * 0.17 * s + TAU * k / (2 + phase)
						_throw(at + Vector3(0, 1.0, 0), Vector3(sin(a), 0, cos(a)), 9.0, dmg(0.5), 0 if s > 0 else 4, 0.42, 6.0)
				if n > 38:
					_done(1.5)
		"beams":
			_go(Vector3.ZERO, d, 1)
			if n == 0:
				n = 1
				t = 1.1
				beam_a = atan2(d.x, d.z) + PI / _arms()
				Sfx.play("roar", 0.8, -1.0)
				for k: int in _arms():
					var a: float = beam_a + TAU * k / _arms()
					_row(at + Vector3(sin(a), 0, cos(a)) * 5.0, Vector3(sin(a), 0, cos(a)), 9, 3.4, 1.5, 1.1 / PACE, 0.0, 0.0, 1)
			elif t <= 0.0:
				beam_a -= dt * PACE * (0.62 + phase * 0.1)
				glare = 0.1
				n += 1
				run.beam_now("beams", at, range(_arms()).map(func(k: int) -> float: return beam_a + TAU * k / _arms()), 1.3, 46.0, - PACE * (0.62 + phase * 0.1))
				if n % 4 == 0:
					for k: int in _arms():
						if _touched(beam_a + TAU * k / _arms()):
							run.hurt_by = f()["name"]
							run.hero.hurt(dmg(0.7), 4, at)
							break
				if t < -3.6 - phase * 0.6:
					_done(1.7)
		"noon":
			_go(Vector3.ZERO, d, 1)
			if n == 0:
				n = 1
				t = 2.7
				run.shouted.emit("High noon", "Get under a parasol")
				Sfx.play("gong", 0.7, 0.0)
				_open_shades()
			elif n == 1 and t <= 0.0:
				n = 2
				t = 1.5
				burn = 0.0
				Sfx.play("roar", 0.5, 0.0)
			elif n == 2:
				burn -= dt
				if burn <= 0.0:
					burn = 0.3
					run.fx.ring(at, 40.0, Color("ffd23e"), 0.5)
					var safe: bool = false
					for s: Vector3 in shades:
						safe = safe or Vector2(s.x - run.hero.pos.x, s.z - run.hero.pos.z).length() < SHADE
					if not safe:
						run.hurt_by = f()["name"]
						run.hero.hurt(dmg(0.5), 4, at)
				if t <= 0.0:
					_close_shades()
					_done(1.8)
		"coffee":
			_go(Vector3.ZERO, d, 1)
			if n == 0:
				n = 1
				t = 1.3
				run.shouted.emit("Coffee is ready", "Do not let it touch you")
				for k: int in 12 + phase * 4:
					run.add_foe(25, run.ring_spot(15.0, 22.0))
			elif t <= 0.0:
				_done(1.0)


func _arms() -> int:
	return 2 + phase


func _touched(a: float) -> bool:
	var p: = Vector2(run.hero.pos.x, run.hero.pos.z)
	var from: = Vector2(at.x, at.z)
	return Geometry2D.get_closest_point_to_segment(p, from, from + Vector2(sin(a), cos(a)) * 46.0).distance_to(p) < 1.3 and run.hero.pos.y < horde.ground(p.x, p.y) + 3.4


func _open_shades() -> void:
	_close_shades()
	for k: int in 3:
		var a: float = TAU * k / 3.0 + run.rng.randf() * 0.8
		var p: Vector3 = run.prey_pos() + Vector3(sin(a), 0, cos(a)) * run.rng.randf_range(8.0, 13.0)
		p = World.within(p, 12.0)
		p.y = horde.ground(p.x, p.z)
		shades.append(p)
		run.zone(p, SHADE, 2.7 / PACE, 1.5 / PACE, 0.0, 4)
		var m: MeshInstance3D = World.single("parasol")
		m.position = p
		run.add_child(m)
		cover.append(m)


func _close_shades() -> void:
	shades.clear()
	for m: MeshInstance3D in cover:
		m.queue_free()
	cover.clear()


func draw(alpha: float, delta: float) -> void:
	super.draw(alpha, delta)
	if kind != 20:
		return
	var m: ShaderMaterial = body.material_override
	m.set_shader_parameter("open", clampf(phase * 0.5, 0.0, 1.0))
	rays.position = body.position - body.basis.z * 1.2
	rays.basis = body.basis.orthonormalized() * Basis(Vector3.BACK, spin * 0.35) * Basis.from_scale(Vector3.ONE * (1.0 + sin(spin * 2.0) * 0.03 + (0.12 if state == "noon" else 0.0)))
	for k: int in more.size():
		more[k].visible = glare > 0.0 and k + 1 < _arms()
		if more[k].visible:
			var a: float = beam_a + TAU * (k + 1) / _arms()
			var e: Vector3 = at + Vector3(sin(a), 0, cos(a)) * 46.0
			Fx.stretch(more[k], at + Vector3(0, 1.2, 0), e + Vector3(0, 1.2, 0))
	if beam.visible:
		Fx.stretch(beam, at + Vector3(0, 1.2, 0), _beam_end() + Vector3(0, 1.2, 0))


func gone() -> void:
	super.gone()
	_close_shades()
	for x: Node in more + [rays]:
		if x != null:
			x.queue_free()
