class_name BossSign
extends RefCounted





const WHO: Dictionary = {
	"baaron": ["stampede", "Counting time", "Jump over every row"],
	"scarecrow": ["doubles", "Which one is he?", "Beat all the straw men"],
	"bedthing": ["hunt", "It is under you", "Run from the dust"],
	"hotbottle": ["scald", "Everything is hot", "Stand in the circle of light"],
	"oldtock": ["clockface", "Midnight", "Jump over the hands of the clock"],
	"toadlamp": ["follow", "Lights out", "Stay in the circle of light"],
	"jack": ["boxes", "Where is Jack?", "Follow his box, then walk up to it"],
	"matryoshka": ["sisters", "Her sisters", "Beat all her sisters"],
	"leftovers": ["mould", "It is growing", "Keep a clean spot to stand on"],
	"bigkettle": ["boil", "It is about to boil", "Hit it hard, or get far away"],
	"catcher": ["web", "Caught", "Jump over the threads"],
	"stork": ["strafe", "Express delivery", "Stay off the marked rows"],
	"oddsock": ["pair", "A pair, after all", "Stay out of the arrow lanes"],
	"grandmoth": ["lamps", "Drawn to the light", "Stand by the lit lamp, then run"],
	"duke": ["whirlpool", "He pulled the plug", "Run against it, and jump the ducks"],
	"crabtaps": ["halves", "Hot side, cold side", "Change sides, and change again"],
	"wardrobe": ["coats", "All the coats", "They only move when you do not look"],
	"rockhorse": ["laps", "Derby night", "The track gets smaller. Jump over him"],
	"nutcracker": ["volley", "Take aim", "Stand in a row that is not marked"],
	"yeti": ["avalanche", "Avalanche", "Find the gap"],
	"claw": ["grab", "One more go", "Keep moving until it gets stuck"],
	"librarian": ["silence", "Quiet, please", "When she looks up, stand still"],
	"moon": ["follow", "Eclipse", "Stay in the circle of light"],
	"underbed": ["hunt", "Knock, knock", "Run from the dust"],
	"nightmare": ["steps", "Every step you take", "Do not touch your own trail"],
	"popup": ["pages", "The page turns", "Stand in the circle of light"],
	"washer": ["spin", "The spin cycle", "Stay in the circle of light"],
	"gnome": ["weeds", "Something is growing", "Step on the mushrooms before they burst"],
	"exam": ["questions", "Pop quiz", "Stand on the right answer"],
	"goldie": ["feeding", "Feeding time", "Get the stars before she does"],
	"queen": ["check", "Check!", "Stand between the marked lines"],
	"cow": ["milk", "The milk is coming", "Bounce on a pail when it floods"],
}
const WIDE: float = 21.0

var b: Boss
var run: Run
var horde: Horde
var age: float = 0.0
var mid: Vector3
var done: int = 0
var dizzy: float = 0.0
var _beats: Dictionary = {}
var _props: Array[MeshInstance3D] = []
var _rays: Array[MeshInstance3D] = []
var _words: Array[Label3D] = []
var _ids: PackedInt32Array = []
var _rng: = RandomNumberGenerator.new()
var goals: Array = []
var _poles: Array[MeshInstance3D] = []
var _was: String = ""
var _sore: float = 0.0
var _bag: Array = []
var _hp: float = 1.0
var _graced: Dictionary = {}


func _init(boss: Boss) -> void:
	b = boss
	run = b.run
	horde = b.horde



func due() -> bool:
	return b.phase > done and (b.form == 0 or b.second.def["trick"]) and WHO.has(b.born()) and b.state in ["wait", "rest", "walk"] and dizzy <= 0.0 and not b._guest()


func begin() -> void:
	b.state = "sign_" + str(WHO[b.born()][0])
	b.n = 0
	b.t = 0.0


func act(dt: float, to: Vector3, d: Vector3) -> void:
	if _was != b.state:
		_start()
	age += dt
	_sore -= dt
	goals.clear()
	horde.foe_shield(b.id, b.state != "sign_boil")
	call("_" + b.state.trim_prefix("sign_"), dt, to, d)
	for k: int in maxi(goals.size(), _poles.size()):
		_pole(k, k < goals.size())
	if _host() and age < 0.9 and b.state.begins_with("sign_") and b.state != "sign_pair":
		horde.foe_move(b.id, _down(b.at.lerp(mid, minf(1.0, dt * 5.0)), maxf(0.0, b.at.y - horde.ground(b.at.x, b.at.z))))



func _clearing() -> Vector3:
	var best: Vector3 = b.at
	var least: float = INF
	var spots: Array[Vector3] = [b.at]
	for k: int in 14:
		spots.append(b.at + Vector3(sin(k * 2.4), 0, cos(k * 2.4)) * (6.0 + k))
	if b.at.distance_to(run.world.gong_at) < 26.0:
		spots.append(run.world.gong_at)
	for p: Vector3 in spots:
		p = World.within(p, WIDE + 3.0)
		var y: float = horde.ground(p.x, p.z)
		var rough: float = 0.0
		for k: int in 16:
			var r: float = 8.0 if k % 2 == 0 else 16.0
			rough += absf(horde.ground(p.x + sin(k * PI / 8.0) * r, p.z + cos(k * PI / 8.0) * r) - y) / r
		if rough < least:
			least = rough
			best = Vector3(p.x, y, p.z)
	return best


func _start() -> void:
	_clear()
	_was = b.state
	age = 0.0
	done = maxi(done + 1, b.phase)
	if _host():
		mid = _clearing()
	_rng.seed = hash([run.seed_, run.stage_i, run.loops, done, b.kind])
	_hp = b.hp()
	var w: Array = WHO[b.born()]
	run.shouted.emit(w[1], w[2])
	if not run.met.has(b.born()) and not _graced.has(b.state):
		_graced[b.state] = true
		run.hero.safe = maxf(run.hero.safe, 2.5)
	run.shake(0.6)
	Sfx.play_at("roar", b.at, 0.75, 4.0)
	run.fx.ring(b.at, 14.0, b.f()["blood"], 0.8)
	horde.clear_bolts(mid, 60.0)



var asked: String = ""

func drop() -> void:
	_clear()
	_was = ""
	dizzy = 0.0
	horde.foe_weak(b.id, 0.0)



func finish(stars: float = 4.0) -> void:
	_clear()
	if b._guest():
		return
	horde.foe_sink(b.id, 0.0)
	horde.foe_shield(b.id, false)
	if stars > 0.0:
		b.state = "dizzy"
		b.t = stars * Boss.PACE
		b.run.punch(70)
		horde.foe_weak(b.id, 1.2)
	else:
		b._breather(1.0)


func rest(dt: float, d: Vector3) -> void:
	if _was != "dizzy":
		_clear()
		_was = "dizzy"
		run.say("%s is dizzy! Hit it now" % Db.FOES[b.kind]["name"])
		Sfx.play_at("disco", b.at, 0.8, 0.0)
	horde.foe_shield(b.id, false)
	b._go(Vector3.ZERO, d.rotated(Vector3.UP, sin(b.spin * 7.0) * 0.5), 1)
	if _beat("stars", 0.12, dt):
		var a: float = b.spin * 6.0
		horde.burst(b.at + Vector3(sin(a) * 1.6, float(b.f()["height"]) + 0.5, cos(a) * 1.6), 2, 1, 0.6, Color("ffe45c"), 0.42, 0.5)
	if b.t <= 0.0 and not b._guest():
		horde.foe_weak(b.id, 0.0)
		_was = ""
		b._breather(0.6)


func gone() -> void:
	_clear()


func _clear() -> void:
	asked = ""
	goals.clear()
	for l: Array in [_props, _rays, _poles]:
		for m: MeshInstance3D in l:
			m.queue_free()
		l.clear()
	for l: Label3D in _words:
		l.queue_free()
	_words.clear()
	_beats.clear()
	_ids.clear()
	_bag = []
	_was = ""
	if run.world != null:
		run.world.dim(0.0)






func _go_to(p: Vector3, r: float, words: String, safe: bool = true) -> void:
	goals.append([p, r, words, safe])


func _pole(k: int, on: bool) -> void:
	while _poles.size() <= k:
		var n: = MeshInstance3D.new()
		var c: = CylinderMesh.new()
		c.top_radius = 0.92
		c.bottom_radius = 1.0
		c.height = 1.0
		c.radial_segments = 26
		c.rings = 1
		c.cap_top = false
		c.cap_bottom = false
		n.mesh = c
		var s: = ShaderMaterial.new()
		s.shader = preload("res://art/goal.gdshader")
		n.material_override = s
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		run.add_child(n)
		_poles.append(n)
	var m: MeshInstance3D = _poles[k]
	m.visible = on
	if not on:
		return
	var g: Array = goals[k]
	var r: float = g[1]
	var high: float = 13.0 if g[3] else 8.0
	m.transform = Transform3D(Basis.from_scale(Vector3(r, high, r)), _down(g[0]) + Vector3(0, high * 0.5 - 0.1, 0))
	(m.material_override as ShaderMaterial).set_shader_parameter("tint", Color("5dff9a") if g[3] else Color("ffd45a"))


func _down(p: Vector3, up: float = 0.0) -> Vector3:
	return Vector3(p.x, horde.ground(p.x, p.z) + up, p.z)


func _round(a: float, r: float) -> Vector3:
	return _down(mid + Vector3(sin(a), 0, cos(a)) * r)



func _beat(what: String, every: float, dt: float, first: float = 0.0) -> bool:
	_beats[what] = float(_beats.get(what, first)) - dt
	if _beats[what] > 0.0:
		return false
	_beats[what] = float(_beats[what]) + every
	return true



func _bite(p: Vector3, r: float, x: float = 0.8, high: float = 1.5) -> void:
	var h: Hero = run.hero
	if _sore <= 0.0 and h.alive and Vector2(p.x - h.pos.x, p.z - h.pos.z).length() < r and h.pos.y < p.y + high:
		_hurt(x, p)



func _cut(p: Vector3, q: Vector3, r: float, x: float = 0.7, high: float = 1.3) -> void:
	var h: = Vector2(run.hero.pos.x, run.hero.pos.z)
	var c: Vector2 = Geometry2D.get_closest_point_to_segment(h, Vector2(p.x, p.z), Vector2(q.x, q.z))
	_bite(_down(Vector3(c.x, 0, c.y)), r, x, high)


func _hurt(x: float, from: Vector3) -> void:
	_sore = 0.7
	run._blame(b.kind * 16)
	run.hero.hurt(b.dmg(x * 0.8), 0, from)



func _someone(p: Vector3, r: float) -> bool:
	var all: Array = [run.hero] if run.hero.alive else []
	if run.co != null:
		all += run.co.mates.values().filter(func(m: Mate) -> bool: return m.alive)
	return all.any(func(h: Object) -> bool: return Vector2(h.pos.x - p.x, h.pos.z - p.z).length() < r)


func _prop(k: int, model: String, size: float) -> MeshInstance3D:
	while _props.size() <= k:
		var m: MeshInstance3D = World.single(model)
		m.scale = Vector3.ONE * size
		run.add_child(m)
		_props.append(m)
	return _props[k]



func _ray(k: int, p: Vector3, q: Vector3, width: float, c: Color) -> void:
	while _rays.size() <= k:
		var m: = MeshInstance3D.new()
		m.mesh = Fx.ribbon()
		var s: = ShaderMaterial.new()
		s.shader = preload("res://art/bolt.gdshader")
		s.set_shader_parameter("t", 0.15)
		s.set_shader_parameter("theirs", true)
		m.material_override = s
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		run.add_child(m)
		_rays.append(m)
	Fx.stretch(_rays[k], p, q)
	var s: ShaderMaterial = _rays[k].material_override
	s.set_shader_parameter("width", width)
	s.set_shader_parameter("tint", c)



func _friends(type: int, count: int, r: float, tough: float, size: float, speed: float) -> void:
	for k: int in count:
		var p: Vector3 = _round(TAU * k / count + 0.4, r)
		var id: int = horde.spawn(type, p, run.foe_hp() * tough, run.foe_dmg(), speed, size, 5, false)
		run._spawned(id, type)
		if id >= 0:
			_ids.append(id)
			horde.burst(p, 0, 8, 6.0, Color(1, 0.95, 0.9, 0.85), 0.9, 0.5)



func _linked(dt: float) -> bool:
	var left: PackedInt32Array = []
	for id: int in _ids:
		if horde.foe_alive(id):
			left.append(id)
	_ids = left
	for id: int in left:
		_go_to(horde.foe_pos(id), 1.7, "Beat it", false)
	if _beat("link", 0.18, dt):
		for id: int in left:
			run.fx.beam(horde.foe_pos(id), b.at + Vector3(0, float(b.f()["height"]) * 0.6, 0), 0.3, Color("c8a0ff"), 0.22, true)
	return left.is_empty()


func _host() -> bool:
	return not b._guest()





func _stampede(dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(Vector3.ZERO, d, 1)
	var rows: int = 5 + done * 2
	var every: float = 1.75 - done * 0.2
	for k: int in rows * 11:
		var row: int = k / 11
		var a: float = float(row) * 1.35 + done
		var go: = Vector3(sin(a), 0, cos(a))
		var x: float = (age - 1.2 - row * every) * 14.0 - WIDE
		var m: MeshInstance3D = _prop(k, "sheep", 1.7)
		m.visible = x > - WIDE and x < WIDE and k % 11 != (row * 7 + done) % 11
		if m.visible:
			var p: Vector3 = _down(mid + go * x + go.cross(Vector3.UP) * (k % 11 - 5) * 3.3)
			m.position = p + Vector3(0, absf(sin(age * 11.0 + k)) * 0.5, 0)
			m.rotation.y = a
			_bite(p, 1.25, 0.7, 1.7)
	if _beat("bleat", every, dt, 0.4) and age < 1.0 + rows * every:
		Sfx.play_at("roar", mid, 1.7, -4.0)
		var a: float = floorf((age - 0.2) / every) * 1.35 + done
		run.fx.lane(_down(mid - Vector3(sin(a), 0, cos(a)) * WIDE), a, WIDE * 2.0, 11 * 3.3, 1.55, 11, 10 - (int((age - 0.2) / every) * 7 + done) % 11)
	if age > 1.4 + rows * every + 3.0:
		finish()



func _doubles(dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(Vector3.ZERO, d, 1)
	if age < dt * 1.5 and _host():
		_friends(68, 3 + done, 12.0, 7.0, 2.3, 0.01)
	if _host() and _beat("fork", 0.85 - done * 0.1, dt, 1.2) and not _ids.is_empty():
		b.n += 1
		var p: Vector3 = horde.foe_pos(_ids[b.n % _ids.size()])
		var to: Vector3 = b.soon(0.7) - p
		var go: Vector3 = Vector3(to.x, 0, to.z).normalized()
		b._row(p + go * 2.0, go, 9, 2.6, 1.7, 0.85, 0.04, 0.6, 0)
	if _linked(dt) and age > 0.5 or age > 22.0:
		finish(5.0)



func _hunt(dt: float, _to: Vector3, d: Vector3) -> void:
	var one: float = 2.1 - done * 0.2
	var k: int = int(age / one)
	var x: float = fmod(age, one) / one
	if k >= 4 + done:
		finish()
		return
	horde.foe_sink(b.id, lerpf(9.0, 0.0, smoothstep(0.8, 0.86, x)) if x < 0.95 else lerpf(0.0, 9.0, (x - 0.95) * 20.0))
	if _host():
		if x < 0.16:
			var to: Vector3 = b.soon(0.6) - b.at
			b._go(Vector3(to.x, 0, to.z).limit_length(1.0) * minf(30.0, to.length() * 5.0), d)
			b.n = 0
		else:
			b._go(Vector3.ZERO, d, 2 if x > 0.8 else 1)
			if b.n == 0:
				b.n = 1
				run.zone(b.at, 4.8 + done * 0.6, one * 0.66, 0.0, b.dmg(1.0), 3)
	if x < 0.8 and _beat("dust", 0.05, dt):
		horde.burst(b.at + Vector3(0, 0.3, 0), 0, 2, 3.0, Color(0.55, 0.42, 0.75, 0.8), 1.1, 0.5)
	if x > 0.8 and _beat("up%d" % k, 99.0, dt):
		run.shake(0.6)
		Sfx.play_at("slam", b.at, 0.7, 3.0)
		horde.burst(b.at, 1, 14, 11.0, b.f()["blood"], 0.4, 0.7)



func _scald(dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(Vector3.ZERO, d, 1)
	var one: float = 3.3 - done * 0.3
	var k: int = int(age / one)
	if k >= 3 + done:
		finish()
		return
	if _bag.size() <= k:
		var spots: Array = []
		for i: int in 3:
			spots.append(_round(_rng.randf() * TAU, _rng.randf_range(5.0, 14.0)))
		_bag.append(spots)
		for p: Vector3 in spots:
			run.zone(p, 3.6, one - 0.1, 0.0, 0.0, 4)
		run.zone(mid, WIDE, one - 0.1, 0.5, 0.0, 1)
		Sfx.play_at("steam", mid, 0.8, 2.0)
	for p: Vector3 in _bag[k]:
		_go_to(p, 3.6, "Safe")
	if _beat("burst", one, dt, one - 0.12):
		run.shake(0.5)
		Sfx.play_at("steam", mid, 1.3, 6.0)
		for i: int in 26:
			horde.burst(_round(_rng.randf() * TAU, sqrt(_rng.randf()) * WIDE), 0, 3, 6.0, Color(1, 0.9, 0.85, 0.8), 1.5, 0.8)
		if not (_bag[k] as Array).any(func(p: Vector3) -> bool: return Vector2(p.x - run.hero.pos.x, p.z - run.hero.pos.z).length() < 3.9):
			_bite(mid, WIDE, 0.95, 9.0)



func _clockface(dt: float, _to: Vector3, d: Vector3) -> void:
	b._go((mid - b.at) * 2.0, d, 1)
	for k: int in 2 + int(done > 1):
		var a: float = age * [0.95, -0.42, 1.4][k] * (1.0 if age > 1.2 else 0.0) + k * 2.2
		var e: Vector3 = _round(a, [WIDE, 14.0, 9.0][k])
		var from: Vector3 = _down(mid, 0.7)
		_ray(k, from, e + Vector3(0, 0.7, 0), 0.9, Color("ffd45a") if age > 1.2 else Color(1, 0.8, 0.4, 0.35))
		if age > 1.2:
			_cut(mid, e, 0.85, 0.7)
	if _beat("hour", 0.62, dt, 1.2):
		b.n = b.n + 1 if _host() else b.n
		var p: Vector3 = _round(TAU * b.n / 12.0, 15.0)
		b.mark(p, 3.0, 1.0, 0.0, b.dmg(0.7), 1)
		b.mark(_round(TAU * b.n / 12.0 + PI, 8.0), 2.4, 1.0, 0.0, b.dmg(0.7), 1)
		Sfx.play_at("gong", mid, 1.5, -8.0)
	if age > 9.5 + done * 1.5:
		finish()



func _follow(dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(Vector3.ZERO, d, 1)
	run.world.dim(minf(1.0, age) * minf(1.0, maxf(0.0, 12.5 - age)))
	var a: float = age * (0.42 + done * 0.1) + float(done) * 2.0
	var p: Vector3 = _round(a, 9.0 + 4.5 * sin(age * 0.9))
	var r: float = 5.0 - done * 0.3
	if age < 12.0:
		_go_to(p, r, "Stay in here")
		if _beat("light", 0.08, dt):
			run.zone(p, r, 0.14, 0.0, 0.0, 4)
	var m: MeshInstance3D = _prop(0, "lampshroom" if b.kind != 15 else "rollmoon", 1.5)
	m.position = p + Vector3(0, 0.25 * absf(sin(age * 6.0)) + (3.5 if b.kind == 15 else 0.0), 0)
	m.rotation.y = a + PI * 0.5
	if age > 3.0 and age < 12.0 and Vector2(p.x - run.hero.pos.x, p.z - run.hero.pos.z).length() > r and _beat("dark", 0.75, dt):
		_bite(run.hero.pos, 1.0, 0.32, 99.0)
		horde.burst(run.hero.pos + Vector3(0, 1, 0), 0, 5, 3.0, Color(0.2, 0.1, 0.35, 0.9), 0.8, 0.5)
	if _beat("spark", 1.0 - done * 0.1, dt, 2.5) and age < 11.5:
		b.mark(b.soon(0.7), 2.0, 1.0, 0.2, b.dmg(0.6), 8 + b.sky.mark)
	if age > 12.5:
		finish()



func _boxes(dt: float, _to: Vector3, d: Vector3) -> void:
	const N: int = 5
	horde.foe_sink(b.id, minf(9.0, age * 12.0))
	b._go((mid - b.at) * 2.0, d)
	var swaps: int = 5 + done * 2
	var one: float = 0.75 - done * 0.1
	if _bag.is_empty():
		_bag = [range(N), []]
		for k: int in swaps:
			var i: int = _rng.randi() % N
			(_bag[1] as Array).append([i, (i + 1 + _rng.randi() % (N - 1)) % N])
	var spot: Array = range(N)
	var now: float = (age - 1.8) / one
	for k: int in swaps:
		var s: Array = _bag[1][k]
		if now >= k + 1:
			var x: int = spot.find(s[0])
			var y: int = spot.find(s[1])
			spot[x] = s[1]
			spot[y] = s[0]
	var mixed: bool = now >= swaps
	for k: int in N:
		var m: MeshInstance3D = _prop(k, "popjack", 3.2)
		var p: Vector3 = _round(TAU * int(spot[k]) / N, 9.0)
		if now >= 0.0 and not mixed:
			var s: Array = _bag[1][int(now)]
			if spot[k] in s:
				var other: int = s[1] if spot[k] == s[0] else s[0]
				var q: Vector3 = _round(TAU * other / N, 9.0)
				var f: float = smoothstep(0.0, 1.0, now - floorf(now))
				p = _down(p.lerp(q, f) + (q - p).cross(Vector3.UP).normalized() * sin(f * PI) * 2.0)
		m.position = p
		m.rotation.y = TAU * int(spot[k]) / N
		m.scale = Vector3.ONE * 3.2 * Vector3(1, 0.62 + 0.1 * sin(age * 9.0 + k), 1)
		if k == 0 and age < 1.7:
			if _beat("him", 0.2, dt):
				run.fx.ring(p, 4.0, Color("ffe45c"), 0.4)
				horde.burst(p + Vector3(0, 3.0, 0), 2, 4, 5.0, Color("ffe45c"), 0.3, 0.5)
		if mixed and not _ids.has(k) and _someone(p, 2.8):
			_ids.append(k)
			run.fx.ring(p, 7.0, Color("ffe45c") if k == 0 else Color("ff5a5a"), 0.5)
			Sfx.play_at("boing", p, 0.7, 3.0)
			if k == 0:
				if _host():
					horde.foe_move(b.id, p)
				finish(5.5)
				return
			b.ring_of(14, 4, 9.0, p + Vector3(0, 1, 0))
			b.mark(p, 4.0, 1.0, 0.0, b.dmg(0.7), 0)
	if age > 1.8 + swaps * one + 10.0:
		finish(1.5)



func _sisters(dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(Vector3.ZERO, Vector3(sin(b.spin * 4.0), 0, cos(b.spin * 4.0)), 1)
	if age < dt * 1.5 and _host():
		_friends(74, 3 + done, 7.0, 5.0, 1.9, 0.9)
	if _beat("wave", 1.5, dt, 1.5) and _host():
		b.n += 1
		b.ring_of(12, 1, 8.0, b.at + Vector3(0, 1, 0), b.n * 0.26)
	if _linked(dt) and age > 0.5 or age > 24.0:
		finish(5.0)



func _mould(dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(d * 2.0, d, 1)
	if _beat("spot", 0.62 - done * 0.08, dt, 0.6) and age < 9.0 and _host():
		b.n += 1
		var p: Vector3 = _down(b.around(b.n, 6.0, 1.0))
		b._lob(b.at + Vector3(0, 4.0, 0), p, 1.0, 2, 0.6)
		b.mark(p, 3.1, 1.0, 11.0 - age, b.dmg(0.35), 3)
	if age > 11.0:
		finish()



func _boil(dt: float, _to: Vector3, d: Vector3) -> void:
	const SECS: float = 8.5
	b._go(Vector3.ZERO, d, 1)
	if age < dt * 1.5:
		run.zone(b.at, WIDE, SECS, 0.4, 0.0, 1)
	if _beat("whistle", 0.55, dt):
		Sfx.play_at("steam", b.at, 0.8 + age * 0.13, 0.0)
		run.shake(age * 0.03)
		horde.burst(b.at + Vector3(0, 5.0, 0), 0, 3 + int(age), 5.0, Color(1, 1, 1, 0.8), 1.1, 0.7)
	if _host() and b.hp() < _hp - 0.035:
		run.say("The lid is off! It cools down")
		finish(4.5)
	elif age > SECS:
		run.shake(1.0)
		Sfx.play_at("bang", b.at, 0.5, 8.0)
		run.fx.ring(b.at, WIDE * 1.2, Color("ff9a5a"), 0.7)
		for k: int in 24:
			horde.burst(_round(TAU * k / 24.0, 9.0), 0, 5, 12.0, Color(1, 0.9, 0.85, 0.9), 1.8, 0.8)
		_bite(b.at, WIDE, 1.5, 30.0)
		finish(1.0)



func _web(dt: float, _to: Vector3, d: Vector3) -> void:
	b._go((mid - b.at) * 2.0, d, 1)
	var arms: int = 4 + done
	var live: bool = age > 1.4
	for k: int in arms:
		var a: float = TAU * k / arms + maxf(0.0, age - 1.4) * 0.52 * (1.0 if done == 1 else -1.0) + 0.25 * sin(age * 1.4)
		var e: Vector3 = _round(a, WIDE)
		_ray(k, _down(mid, 0.8), e + Vector3(0, 0.8, 0), 0.55, Color("e8c8ff") if live else Color(0.9, 0.8, 1.0, 0.3))
		if live:
			_cut(mid, e, 0.7, 0.6)
	if _beat("bead", 1.35, dt, 2.0) and _host():
		b.n += 1
		b.ring_of(16, 5, 9.0, mid + Vector3(0, 1.0, 0), b.n * 0.2)
	if age > 11.0:
		finish()



func _strafe(dt: float, _to: Vector3, d: Vector3) -> void:
	horde.foe_sink(b.id, - minf(9.0, age * 9.0))
	var one: float = 1.9 - done * 0.2
	var k: int = int(age / one)
	if k >= 5 + done:
		finish()
		return
	if _host():
		if _beat("run", one, dt):
			var a: float = _rng.randf() * TAU
			var go: = Vector3(sin(a), 0, cos(a))
			var c: Vector3 = b.soon(0.8)
			_bag = [c - go * 20.0, go]
			for i: int in 11:
				for s: int in [-1, 0, 1]:
					if (i + s + k) % 4 != 0:
						b.mark(_down(c + go * (i - 5) * 3.6 + go.cross(Vector3.UP) * s * 4.2), 2.0, 1.0 + i * 0.05, 0.2, b.dmg(0.75), 10)
			if k % 2 == 1:
				run.add_foe(78, _down(c + go * 14.0))
		var x: float = fmod(age, one) / one
		var want: Vector3 = (_bag[0] as Vector3) + (_bag[1] as Vector3) * 40.0 * x
		b._go(Vector3(want.x - b.at.x, 0, want.z - b.at.z) * 8.0, _bag[1], 2)



func _pair(dt: float, _to: Vector3, _d: Vector3) -> void:
	var one: float = 1.55 - done * 0.15
	var k: int = int(age / one)
	if k >= 6 + done:
		finish()
		return
	var a: float = k * 1.9 + done
	var x: float = fmod(age, one) / one
	var go: = Vector3(sin(a), 0, cos(a))
	var side: Vector3 = go.cross(Vector3.UP)
	var y: float = lerpf(-17.0, 17.0, smoothstep(0.55, 1.0, x))
	var last: Vector3 = Vector3(sin(a - 1.9), 0, cos(a - 1.9)) * 17.0 if k > 0 else b.at - mid
	var p: Vector3 = _down(mid + (go * y if x > 0.55 else last.lerp(- go * 17.0, smoothstep(0.0, 0.4, x))))
	var q: Vector3 = _down(mid - (p - mid).rotated(Vector3.UP, 0.0)) if x <= 0.55 else _down(mid + side * y)
	if x <= 0.55:
		q = _down(mid + ((- last).lerp(- side * 17.0, smoothstep(0.0, 0.4, x)) if k > 0 else - side * 17.0))
	if _beat("lanes", one, dt):
		run.fx.lane(_down(mid - go * 17.0), a, 34.0, 4.4, one * 0.56)
		run.fx.lane(_down(mid - side * 17.0), atan2(side.x, side.z), 34.0, 4.4, one * 0.56)
		Sfx.play_at("whoosh", mid, 0.7, 2.0)
	if _host():
		horde.foe_move(b.id, p)
		b._go(Vector3.ZERO, go, 2 if x > 0.55 else 1)
	var m: MeshInstance3D = _prop(0, "oddsock", 1.0)
	m.position = q
	m.rotation.y = atan2(side.x, side.z)
	if x > 0.55:
		_bite(p, 2.2, 0.9, 4.0)
		_bite(q, 2.2, 0.9, 4.0)



func _lamps(dt: float, _to: Vector3, d: Vector3) -> void:
	horde.foe_sink(b.id, -5.0 if b.n < 100 else 0.0)
	var lit: int = (b.n * 2 + done) % 5
	for k: int in 5:
		var m: MeshInstance3D = _prop(k, "bedlamp", 0.55)
		var p: Vector3 = _round(TAU * k / 5.0, 12.0)
		m.position = p
		(m.material_override as ShaderMaterial).set_shader_parameter("tint", Color(1.5, 1.4, 1.0) if k == lit else Color(0.35, 0.32, 0.5))
	var at_: Vector3 = _round(TAU * lit / 5.0, 12.0)
	if b.t <= 0.0:
		_go_to(at_, 3.6, "Lure her here", false)
	if _host():
		if b.t > 0.0:
			var to: Vector3 = at_ - b.at
			b._go(Vector3(to.x, 0, to.z) * 4.0, d, 2)
			if b.t < 0.1:
				b.t = 0.0
				b.n += 1
				run.shake(0.6)
				Sfx.play_at("slam", at_, 0.9, 3.0)
				if b.n >= 2 + done:
					finish(5.0)
					return
		else:
			b._go(d.cross(Vector3.UP) * 6.0, d)
			if age > 1.0 and _someone(at_, 3.6):
				b.t = 1.2
				b.mark(at_, 4.8, 1.2, 0.0, b.dmg(1.0), 1)
		if _beat("dust", 1.1, dt, 1.5):
			b.mark(b.soon(0.8), 2.4, 1.05, 0.0, b.dmg(0.6), 3)
	if age > 22.0:
		finish(1.5)



func _whirlpool(dt: float, _to: Vector3, d: Vector3) -> void:
	b._go((mid - b.at) * 2.0, d, 1)
	var off: Vector3 = run.hero.pos - mid
	off.y = 0.0
	if age > 0.8 and off.length() < WIDE + 4.0 and off.length() > 1.0 and run.hero.alive:
		var n: Vector3 = off.normalized()
		run.hero.pos += (n.cross(Vector3.UP) * -5.0 - n * (3.2 + done * 0.8)) * dt
	for k: int in 9 + done * 2:
		var r: float = [6.0, 11.0, 16.0][k % 3]
		var a: float = k * 2.1 + age * (0.95 - 0.12 * (k % 3))
		var p: Vector3 = _round(a, r)
		var m: MeshInstance3D = _prop(k, "duck", 1.9)
		m.position = p + Vector3(0, 0.15 * sin(age * 5.0 + k), 0)
		m.rotation.y = a + PI * 0.5
		if age > 1.0:
			_bite(p, 1.3, 0.6, 1.9)
	if age > 1.0:
		_bite(mid, 3.4, 0.8, 3.0)
	if _beat("swirl", 0.4, dt):
		run.fx.ring(mid, WIDE * (0.4 + 0.3 * fmod(age, 2.0)), Color("9ff0ff"), 0.7)
	if age > 10.0:
		finish()



func _halves(dt: float, _to: Vector3, d: Vector3) -> void:
	b._go((mid - b.at) * 2.0, d, 1)
	var one: float = 1.75 - done * 0.2
	if _beat("side", one, dt, 0.4) and age < one * (6 + done):
		b.n += 1
		var a: float = float(b.n / 2) * 0.8 + (PI if b.n % 2 == 0 else 0.0)
		for k: int in 13:
			var c: Vector2 = [Vector2(0, 4.2), Vector2(7, 4.2), Vector2(-7, 4.2), Vector2(14, 4.2), Vector2(-14, 4.2), Vector2(0, 11), Vector2(7, 11), Vector2(-7, 11), Vector2(13.5, 11), Vector2(-13.5, 11), Vector2(0, 17.5), Vector2(6.5, 17), Vector2(-6.5, 17)][k]
			run.zone(_down(mid + Vector3(c.x, 0, c.y).rotated(Vector3.UP, a)), 4.1, one * 0.86, 0.0, b.dmg(0.8), 1 + b.n % 2)
		Sfx.play_at("steam" if b.n % 2 == 0 else "splash", mid, 0.9, 0.0)
	if age > one * (6 + done) + 1.0:
		finish()



func _coats(dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(Vector3.ZERO, d, 1)
	if age < dt * 1.5 and _host():
		_friends(82, 5 + done * 2, 13.0, 2.2, 1.35, 1.0)
	run.world.dim(minf(0.55, age))
	if _linked(dt) and age > 0.5 or age > 24.0:
		finish(5.0)



func _laps(dt: float, _to: Vector3, _d: Vector3) -> void:
	const SECS: float = 10.0
	var x: float = maxf(0.0, age - 1.0) / SECS
	var r: float = lerpf(17.0, 4.5, x)
	var a: float = done + x * TAU * (4.0 + done)
	var p: Vector3 = _round(a, r)
	if _host():
		var to: Vector3 = p - b.at
		b._go(Vector3(to.x, 0, to.z) * (9.0 if age > 1.0 else 3.0), Vector3(cos(a), 0, - sin(a)), 2)
	if age > 1.0:
		_bite(b.at, 2.4, 0.9, 3.2)
	if _beat("track", 0.16, dt, 1.1):
		b.mark(b.at, 1.7, 0.65, 1.5, b.dmg(0.4), 1)
		horde.burst(b.at, 0, 2, 4.0, Color(1, 0.95, 0.85, 0.8), 1.0, 0.5)
	if _beat("ring", 0.8, dt):
		run.fx.ring(mid, maxf(3.0, r) * 1.05, Color("ffd8a0"), 0.7)
	if age > SECS + 1.2:
		finish()



func _volley(dt: float, _to: Vector3, d: Vector3) -> void:
	const ROWS: int = 7
	b._go(Vector3.ZERO, d, 1)
	var one: float = 1.5 - done * 0.15
	var k: int = int(maxf(0.0, age - 0.8) / one)
	var a: float = float(done) * 1.1 + float(k / 4) * PI * 0.5
	var go: = Vector3(sin(a), 0, cos(a))
	var side: Vector3 = go.cross(Vector3.UP)
	for i: int in ROWS:
		var m: MeshInstance3D = _prop(i, "tin", 1.7)
		m.position = _down(mid - go * 20.0 + side * (i - 3) * 5.6)
		m.rotation.y = a
	if k >= 8 + done:
		finish()
		return
	var marked: Callable = func(i: int) -> bool: return (i + k) % 2 == 0 if k % 3 != 2 else (i + k) % 3 != 0
	if _beat("aim", one, dt, 0.8):
		for i: int in ROWS:
			if marked.call(i):
				run.fx.lane(_down(mid - go * 19.0 + side * (i - 3) * 5.6), a, 40.0, 5.0, one * 0.72)
	if _beat("fire", one, dt, 0.8 + one * 0.72):
		Sfx.play_at("bang", mid, 1.2, 2.0)
		run.shake(0.35)
		for i: int in ROWS:
			if marked.call(i):
				var p: Vector3 = _down(mid - go * 19.0 + side * (i - 3) * 5.6, 1.2)
				var q: Vector3 = _down(mid + go * 21.0 + side * (i - 3) * 5.6, 1.2)
				run.fx.beam(p, q, 2.0, Color("ffb04a"), 0.25)
				_cut(p, q, 2.4, 0.85, 30.0)



func _avalanche(dt: float, _to: Vector3, d: Vector3) -> void:
	const ACROSS: int = 7
	b._go(Vector3.ZERO, d, 1)
	var waves: int = 5 + done
	var every: float = 1.7 - done * 0.15
	var a: float = float(done) * 2.0
	var go: = Vector3(sin(a), 0, cos(a))
	var side: Vector3 = go.cross(Vector3.UP)
	for k: int in waves * ACROSS:
		var wave: int = k / ACROSS
		var x: float = (age - 1.4 - wave * every) * 13.0 - WIDE
		var m: MeshInstance3D = _prop(k, "rollsnow", 2.5)
		var gap: int = (wave * 3 + done) % ACROSS
		m.visible = x > - WIDE and x < WIDE and k % ACROSS != gap and k % ACROSS != (gap + 1) % ACROSS
		if m.visible:
			var p: Vector3 = _down(mid + go * x + side * ((k % ACROSS) - 3) * 5.8)
			m.position = p + Vector3(0, 2.3, 0)
			m.basis = Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, x / 2.4 + k) * Basis.from_scale(Vector3.ONE * 2.5)
			_bite(p, 2.7, 0.85, 4.4)
	if _beat("rumble", every, dt, 0.5) and age < 1.0 + waves * every:
		var w: int = int((age - 0.4) / every)
		var gap: int = (w * 3 + done) % ACROSS
		for k: int in ACROSS:
			if k != gap and k != (gap + 1) % ACROSS:
				run.fx.lane(_down(mid - go * WIDE + side * (k - 3) * 5.8), a, WIDE * 2.0, 5.2, 0.95)
		run.shake(0.4)
		Sfx.play_at("roll", mid, 0.6, 4.0)
	if age > 1.6 + waves * every + 3.0:
		finish()



func _grab(dt: float, _to: Vector3, d: Vector3) -> void:
	var one: float = 1.85 - done * 0.2
	var k: int = int(age / one)
	var x: float = fmod(age, one) / one
	horde.foe_sink(b.id, -11.0 * (smoothstep(0.0, 0.25, x) if x < 0.78 else 1.0 - smoothstep(0.78, 0.84, x)))
	if _host():
		if x < 0.14:
			var to: Vector3 = b.soon(0.45) - b.at
			b._go(Vector3(to.x, 0, to.z) * 7.0, d)
			b.n = 0
		else:
			b._go(Vector3.ZERO, d, 1)
			if b.n == 0:
				b.n = 1
				b.mark(b.at, 4.2, one * 0.68, 0.0, b.dmg(1.05), 0)
	if x > 0.83 and _beat("thump%d" % k, 99.0, dt):
		run.shake(0.6)
		Sfx.play_at("slam", b.at, 0.9, 3.0)
		run.fx.ring(b.at, 6.0, Color("ff9ad0"), 0.4)
		b.ring_of(8 + done * 2, 4, 9.0, b.at + Vector3(0, 1, 0))
		if k >= 4 + done:
			run.say("It is stuck!")
			finish(5.5)



func _silence(dt: float, _to: Vector3, d: Vector3) -> void:
	const READ: float = 2.3
	const HUSH: float = 0.95
	const LOOK: float = 1.5
	b._go(Vector3.ZERO, d, 1)
	var one: float = READ + HUSH + LOOK
	var k: int = int(age / one)
	var x: float = fmod(age, one)
	if k >= 3 + done:
		finish()
		return
	if x < READ and _beat("page", 0.8 - done * 0.1, dt, 0.7):
		b.mark(b.soon(0.7), 2.5, 1.0, 0.0, b.dmg(0.65), 3)
	if x > READ and _beat("shh%d" % k, 99.0, dt):
		run.shouted.emit("Shhhh!", "Stand still")
		run.stare(b.at, HUSH, LOOK)
		Sfx.play("steam", 1.8, -2.0)
	if x > READ + HUSH:
		var h: Hero = run.hero
		_ray(0, b.at + Vector3(0, float(b.f()["height"]) * 0.85, 0), h.pos + Vector3(0, 1.0, 0), 0.5, Color("ff5a5a"))
		_rays[0].visible = true
		if Vector2(h.vel.x, h.vel.z).length() > 2.4 or h.vel.y > 2.0:
			_bite(h.pos, 1.0, 0.75, 99.0)
	elif not _rays.is_empty():
		_rays[0].visible = false



func _steps(dt: float, _to: Vector3, d: Vector3) -> void:
	const FIRST: float = 1.4
	var secs: float = 11.0 + done
	b._go((mid - b.at) * 1.5, d, 1)
	var h: Hero = run.hero
	var stay: float = 3.2 + done * 1.3
	if _bag.is_empty():
		_bag = [[], 0.0]
	var trail: Array = _bag[0]
	if age < secs and h.alive and (trail.is_empty() or Vector2(h.pos.x - trail[-1][0].x, h.pos.z - trail[-1][0].z).length() > 1.5):
		trail.append([_down(h.pos, 0.35), age])
	while not trail.is_empty() and (age - float(trail[0][1]) > stay or trail.size() > 90 or age > secs):
		trail.pop_front()
	for k: int in maxi(_props.size(), trail.size()):
		var m: MeshInstance3D = _prop(k, "star", 1.0) if k < 90 else null
		if m == null:
			break
		m.visible = k < trail.size()
		if not m.visible:
			continue
		if m.get_meta("hot", false) == false:
			m.set_meta("hot", true)
			(m.material_override as ShaderMaterial).set_shader_parameter("tint", Color(1.0, 0.3, 0.55))
		var old: float = age - float(trail[k][1])
		m.position = trail[k][0] + Vector3(0, 0.12 * sin(age * 6.0 + k), 0)
		m.rotation.y = age * 2.0 + k
		m.scale = Vector3.ONE * 2.1 * clampf(old * 2.2, 0.35, 1.0) * clampf((stay - old) * 3.0, 0.1, 1.0)
		if old > (0.9 if run.met.has(b.born()) else 1.3) and age > FIRST:
			_bite(trail[k][0], 0.95, 0.45, 1.2)

	if not trail.is_empty() and age > FIRST + 1.0:
		_bag[1] = float(_bag[1]) + dt * (0.55 + done * 0.1)
		var x: float = fmod(float(_bag[1]), 1.0) * (trail.size() - 1)
		var i: int = int(x)
		var p: Vector3 = (trail[i][0] as Vector3).lerp(trail[mini(i + 1, trail.size() - 1)][0], x - i)
		var foal: MeshInstance3D = _foal()
		var to: Vector3 = (trail[mini(i + 1, trail.size() - 1)][0] as Vector3) - p
		foal.visible = true
		foal.position = p + Vector3(0, absf(sin(age * 12.0)) * 0.45 - 0.3, 0)
		if to.length() > 0.05:
			foal.rotation.y = atan2(to.x, to.z)
		_bite(p, 1.2, 0.6, 1.9)
	elif not _rays.is_empty():
		_rays[0].visible = false
	if _beat("hoof", 0.42, dt, FIRST) and age < secs:
		Sfx.play_at("step", h.pos, 0.7, 2.0)
	if _beat("comet", 1.7 - done * 0.2, dt, 3.0) and age < secs - 0.5:
		b.mark(b.soon(0.8), 2.2, 1.05, 0.2, b.dmg(0.6), BossSky.SKY + b.sky.mark)
	if age > secs + 0.6:
		finish()


func _foal() -> MeshInstance3D:
	if _rays.is_empty():
		var m: MeshInstance3D = World.single("foal")
		m.scale = Vector3.ONE * 1.35
		run.add_child(m)
		_rays.append(m)
	return _rays[0]



func _pages(dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(Vector3.ZERO, d, 1)
	var one: float = 3.3 - done * 0.25
	var k: int = int(maxf(0.0, age - 0.6) / one)
	if k >= 4 + done:
		finish()
		return
	var a: float = done * 1.1 + k * PI * 0.5 + (PI if k % 2 == 1 else 0.0)
	var from: Vector3 = mid - Vector3(sin(a), 0, cos(a)) * WIDE
	if _bag.size() <= k:
		var holes: Array[Vector3] = []
		for i: int in 4:
			holes.append(_round(a + PI * 0.25 + TAU * i / 4.0 + _rng.randf_range(-0.4, 0.4), _rng.randf_range(5.0, 14.0)))
		_bag.append(holes)
		for p: Vector3 in holes:
			run.zone(p, 3.7, one - 0.35, 0.0, 0.0, 4)
			run.fx.ring(p, 4.2, Color("a8ffb0"), one * 0.6)
		Sfx.play_at("whoosh", mid, 0.5, 4.0)
	for p: Vector3 in _bag[k]:
		_go_to(p, 3.7, "Safe")
	var x: float = clampf((age - 0.6 - k * one) / (one - 0.3), 0.0, 1.0)
	var fall: float = clampf((x - 0.12) / 0.88, 0.0, 1.0)
	var m: MeshInstance3D = _page()
	var s: ShaderMaterial = m.material_override
	m.visible = age > 0.6
	m.position = from + Vector3(0, 0.4, 0)
	m.basis = Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, PI * 0.5 * (pow(fall, 2.6) - 1.0))
	s.set_shader_parameter("near", fall)
	var flat: Array[Vector4] = []
	for p: Vector3 in _bag[k]:
		var q: Vector3 = Basis(Vector3.UP, - a) * (p - from)
		flat.append(Vector4(q.x, q.z, 3.9, 0))
	s.set_shader_parameter("holes", flat)
	if x >= 1.0 and _beat("slam%d" % k, 99.0, dt):
		run.shake(0.8)
		Sfx.play_at("slam", mid, 0.6, 6.0)
		for i: int in 20:
			horde.burst(_round(_rng.randf() * TAU, sqrt(_rng.randf()) * WIDE), 0, 2, 5.0, Color(1, 0.96, 0.86, 0.8), 1.4, 0.6)
		if not (_bag[k] as Array).any(func(p: Vector3) -> bool: return Vector2(p.x - run.hero.pos.x, p.z - run.hero.pos.z).length() < 4.1):
			_bite(mid, WIDE, 0.95, 99.0)


func _page() -> MeshInstance3D:
	if _rays.is_empty():
		var m: = MeshInstance3D.new()
		var plane: = PlaneMesh.new()
		plane.size = Vector2(WIDE * 2.0, WIDE * 2.0)
		plane.center_offset = Vector3(0, 0, WIDE)
		m.mesh = plane
		var s: = ShaderMaterial.new()
		s.shader = preload("res://art/page.gdshader")
		m.material_override = s
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		run.add_child(m)
		_rays.append(m)
	return _rays[0]



func _spin(dt: float, _to: Vector3, d: Vector3) -> void:
	b._go((mid - b.at) * 2.0, d.rotated(Vector3.UP, sin(age * 6.0) * 0.4), 1)
	var secs: float = 11.0 + done * 1.5
	if _bag.is_empty():
		_bag = [_rng.randf() * TAU, 1.0, 0.0]
	var turn: float = 3.4 - done * 0.4
	if _beat("turn", turn, dt, turn + 1.4) and age < secs - 1.5:
		_bag[1] = - float(_bag[1])
		Sfx.play_at("warn", mid, 1.3, -4.0)
	_bag[2] = lerpf(_bag[2], float(_bag[1]) * (0.42 + done * 0.05) * float(age > 1.6), minf(1.0, dt * 2.2))
	_bag[0] = float(_bag[0]) + float(_bag[2]) * dt
	var dry: bool = false
	var me: = Vector2(run.hero.pos.x, run.hero.pos.z)
	for k: int in 3:
		var p: Vector3 = _round(float(_bag[0]) + TAU * k / 3.0, 10.0)
		_go_to(p, 4.2, "Safe")
		dry = dry or me.distance_to(Vector2(p.x, p.z)) < 4.4
		if _beat("patch%d" % k, 0.1, dt):
			run.zone(p, 4.2, 0.16, 0.0, 0.0, 4)
		var m: MeshInstance3D = _prop(k, "dustpile", 0.75)
		m.position = p
		m.rotation.y = float(_bag[0]) * 2.0
		(m.material_override as ShaderMaterial).set_shader_parameter("tint", [Color(1.6, 0.9, 1.1), Color(0.8, 1.4, 1.6), Color(1.6, 1.4, 0.7)][k])
	if _beat("boil", 1.2, dt, 0.9) and age < secs - 1.2:
		run.zone(mid, WIDE, 1.15, 0.5, 0.0, 2)
	if _beat("scald", 1.2, dt, 2.05) and age < secs:
		Sfx.play_at("steam", mid, 1.2, 2.0)
		for i: int in 14:
			horde.burst(_round(_rng.randf() * TAU, sqrt(_rng.randf()) * WIDE), 0, 2, 5.0, Color(1, 1, 1, 0.75), 1.2, 0.6)
		if not dry:
			_bite(mid, WIDE, 0.55, 9.0)
	if age > secs:
		finish(5.0)



func _weeds(dt: float, _to: Vector3, d: Vector3) -> void:
	b._go(Vector3.ZERO, d, 1)
	var one: float = 5.2 - done * 0.4
	var many: int = 4 + done + (run.co.mates.size() if run.co != null else 0)
	var k: int = int(maxf(0.0, age - 0.7) / one)
	if k >= 3:
		finish(5.0)
		return
	if _bag.size() <= k:
		var row: Array = []
		var a: float = _rng.randf() * TAU
		for i: int in many:
			row.append([_round(a + TAU * i / many + _rng.randf_range(-0.3, 0.3), _rng.randf_range(5.5, 12.0)), true])
		_bag.append(row)
		Sfx.play_at("pop", mid, 0.6, 2.0)
	var x: float = clampf((age - 0.7 - k * one) / (one - 0.6), 0.0, 1.0)
	for i: int in many:
		var w: Array = _bag[k][i]
		var m: MeshInstance3D = _prop(i, "toadstool", 1.0)
		m.visible = w[1] and x < 1.0
		m.position = w[0]
		m.scale = Vector3.ONE * (0.1 + 0.42 * x + 0.03 * sin(age * (6.0 + 16.0 * x) + i))
		if not w[1]:
			continue
		if age > 0.7 and x < 0.98 and _someone(w[0], 2.1):
			w[1] = false
			horde.burst(w[0] + Vector3(0, 0.6, 0), 0, 10, 6.0, Color("ff8ab0"), 0.5, 0.5)
			run.fx.ring(w[0], 3.0, Color("a8ffb0"), 0.4)
			Sfx.play_at("pop", w[0], 1.2 + 0.1 * i, 3.0)
		if w[1] and x < 0.72:
			_go_to(w[0], 1.5, "Step on it", false)
		if not w[1]:
			continue
		if x >= 0.72 and _beat("ripe%d_%d" % [k, i], 99.0, dt):
			run.zone(w[0], 6.2, (1.0 - x) * (one - 0.6), 0.0, 0.0, 1)
		elif x >= 1.0:
			w[1] = false
			run.shake(0.5)
			Sfx.play_at("bang", w[0], 0.8, 3.0)
			horde.burst(w[0] + Vector3(0, 1.0, 0), 0, 16, 9.0, Color("ffd0e0"), 0.9, 0.7)
			_bite(w[0], 6.2, 0.75, 6.0)



const QUIZ: Array[Array] = [
	["How many legs does a spider have?", "8", "6", "10", "4"], ["What do you count to fall asleep?", "Sheep", "Coins", "Stairs", "Teeth"], ["What is asleep all day?", "The moon", "The sun", "The fridge", "The bus"],
	["What does a goose say?", "Honk", "Moo", "Please", "Woof"], ["Which one is a fruit?", "Apple", "Carrot", "Bread", "Sock"], ["Which one is not a day?", "Yesterweek", "Monday", "Friday", "Sunday"],
	["How many minutes are in an hour?", "60", "24", "12", "100"], ["What rang and woke the moon?", "The gong", "The phone", "The bell", "The cat"], ["Which one can fly?", "An owl", "A snail", "A spoon", "A cheese"],
	["What do you drink at night?", "Water", "Soup", "Paint", "Shampoo"], ["How many socks are in a pair?", "2", "1", "3", "7"], ["What is under the bed?", "Dust", "The sea", "A bus", "Tuesday"],
]

func _questions(dt: float, _to: Vector3, d: Vector3) -> void:
	b._go((mid - b.at) * 2.0, d, 1)
	var one: float = 6.6 - done * 0.5
	var k: int = int(maxf(0.0, age - 1.0) / one)
	if k >= 2 + done:
		finish(5.0)
		return
	var t: float = age - 1.0 - k * one
	if _bag.size() <= k:
		var ask: Array = _ask()
		var right: int = _rng.randi() % 4
		var words: PackedStringArray = []
		var others: Array = ask.slice(2)
		for i: int in 4:
			words.append(ask[1] if i == right else others.pop_front())
		_bag.append([ask[0], words, right])
		Sfx.play_at("warn", mid, 0.9, 0.0)
	var q: Array = _bag[k]
	var cam: Camera3D = run.get_viewport().get_camera_3d() if run.is_inside_tree() else null
	var seen_from: Vector3 = cam.global_position if cam != null else mid + Vector3(0, 9, 20)
	var red: float = one - 1.9
	asked = q[0]
	for i: int in 4:
		var l: Label3D = _word(i)
		var p: Vector3 = _round(PI * 0.5 * i + PI * 0.25, 11.5)
		var back: float = clampf(0.5 + (seen_from.distance_to(p) - seen_from.distance_to(mid)) / 20.0, 0.0, 1.0)
		l.position = p + Vector3(0, lerpf(1.0, 4.0, back) + 0.15 * sin(age * 3.0 + i), 0)
		l.text = "> %s <" % q[1][i] if t >= red and i == int(q[2]) else q[1][i]
		l.pixel_size = 0.018 * clampf(seen_from.distance_to(l.position) / 22.0, 0.4, 1.25)
		l.modulate = Color("fff6dc") if t < red else Options.safe_ui() if i == int(q[2]) else Color("ff6a7a", 0.35)
		l.visible = age > 1.0 and t < one - 0.35
	if t >= red and t < red + 1.2:
		_go_to(_round(PI * 0.5 * int(q[2]) + PI * 0.25, 11.5), 6.0, "Stand here")
	if t >= red and _beat("marks%d" % k, 99.0, dt):
		for i: int in 4:
			var a: float = PI * 0.5 * i + PI * 0.25
			if i == int(q[2]):
				run.zone(_round(a, 11.5), 6.0, 1.2, 0.0, 0.0, 4)
			else:
				run.zone(_round(a, 11.5), 7.4, 1.2, 0.0, 0.0, 1)
		run.zone(mid, 4.4, 1.2, 0.0, 0.0, 1)
	if t >= red + 1.2 and _beat("ink%d" % k, 99.0, dt):
		run.shake(0.6)
		Sfx.play_at("slam", mid, 0.8, 4.0)
		var h: Vector3 = run.hero.pos - mid
		var at_: int = posmod(roundi((atan2(h.x, h.z) - PI * 0.25) / (PI * 0.5)), 4)
		for i: int in 4:
			if i != int(q[2]):
				for n: int in 5:
					horde.burst(_round(PI * 0.5 * i + PI * 0.25 + _rng.randf_range(-0.6, 0.6), _rng.randf_range(5.0, 17.0)), 0, 3, 6.0, Color(1.0, 0.45, 0.5, 0.85), 1.1, 0.6)
		if at_ != int(q[2]) or Vector2(h.x, h.z).length() < 4.0:
			_bite(mid, WIDE, 0.95, 9.0)
		else:
			run.say("Correct")



func _ask() -> Array:
	if _bag.size() % 2 == done % 2:
		var x: int = _rng.randi_range(3, 9)
		var y: int = _rng.randi_range(2, 9)
		var by: Array = [["%d + %d = ?" % [x, y], x + y], ["%d x %d = ?" % [x, mini(y, 5)], x * mini(y, 5)], ["%d - %d = ?" % [x + y, y], x]][_rng.randi() % 3]
		return [by[0], str(by[1]), str(int(by[1]) + 1 + _rng.randi() % 2), str(maxi(0, int(by[1]) - 1 - _rng.randi() % 2)), str(int(by[1]) + 10)]
	var from: int = absi(hash([run.seed_, run.stage_i])) % QUIZ.size()
	return QUIZ[(from + done * 3 + _bag.size()) % QUIZ.size()]


func _word(k: int) -> Label3D:
	while _words.size() <= k:
		var l: = Label3D.new()
		l.font = Kit.fat
		l.font_size = 96 if k < 4 else 72
		l.outline_size = 26
		l.outline_modulate = Color("1c1030")
		l.pixel_size = 0.022
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.render_priority = 6
		l.outline_render_priority = 5
		run.add_child(l)
		_words.append(l)
	return _words[k]



func _feeding(dt: float, _to: Vector3, d: Vector3) -> void:
	var one: float = 6.4 - done * 0.4
	var many: int = 5 + done + (run.co.mates.size() if run.co != null else 0)
	var k: int = int(maxf(0.0, age - 0.8) / one)
	if k >= 3:
		finish(5.0)
		return
	if _bag.size() <= k:
		var row: Array = []
		var a: float = _rng.randf() * TAU
		for i: int in many:
			row.append([_round(a + TAU * i / many + _rng.randf_range(-0.3, 0.3), _rng.randf_range(6.0, 15.0)), true])
		_bag.append(row)
		Sfx.play_at("star", mid, 0.8, 0.0)
	var t: float = age - 0.8 - k * one
	var next: int = -1
	var near: float = INF
	for i: int in many:
		var w: Array = _bag[k][i]
		var fall: float = smoothstep(0.0, 1.3, t - i * 0.12)
		var m: MeshInstance3D = _prop(i, "star", 1.0)
		m.visible = w[1] and t > 0.0
		m.scale = Vector3.ONE * (1.5 + 0.12 * sin(age * 7.0 + i))
		m.position = w[0] + Vector3(sin(age * 2.0 + i) * 0.8 * (1.0 - fall), 0.7 + 13.0 * (1.0 - fall), 0)
		m.rotation.y = age * 2.0 + i
		if not w[1] or t < 0.0:
			continue
		if _beat("crumb%d_%d" % [k, i], 0.5, dt):
			run.zone(w[0], 1.9, 0.6, 0.0, 0.0, 4)
		if fall < 0.96:
			continue
		_go_to(w[0], 1.6, "Get it first", false)
		if _someone(w[0], 2.3):
			w[1] = false
			run.fx.ring(w[0], 3.4, Color("a8ffb0"), 0.4)
			horde.burst(w[0] + Vector3(0, 0.8, 0), 2, 8, 6.0, Color("ffe27a"), 0.4, 0.5)
			Sfx.climb("coin", i, -4.0)
			continue
		var l: float = Vector2(b.at.x - w[0].x, b.at.z - w[0].z).length()
		if l < near:
			near = l
			next = i
	if next < 0:
		b._go(Vector3.ZERO, d, 1)
		return
	var goal: Vector3 = _bag[k][next][0]
	var way: Vector3 = Vector3(goal.x - b.at.x, 0, goal.z - b.at.z)
	if _host():
		b._go(way.normalized() * (8.0 + done * 1.2), way.normalized(), 1)
	if near < 2.4:
		_bag[k][next][1] = false
		run.shake(0.35)
		run.fx.ring(b.at, 9.0, Color("ff5a5a"), 0.5)
		Sfx.play_at("gulp", b.at, 0.6, 3.0)
		if _host():
			for i: int in 14:
				var a: float = TAU * i / 14.0
				run.bolt(b.at + Vector3(0, 1.1, 0), Vector3(sin(a), 0, cos(a)) * 11.0, b.dmg(0.7), 0, 0.62, 2.4, 0.0, 0.0, 0.0)
			run.shot_by_boss(2.4)



func _check(dt: float, _to: Vector3, _d: Vector3) -> void:
	var one: float = maxf(1.5, 2.5 - done * 0.22)
	var k: int = int(maxf(0.0, age - 0.8) / one)
	var turns: int = 5 + done * 2
	if k >= turns:
		run.say("Checkmate")
		finish(5.0)
		return
	while _bag.size() <= k:
		var from: Vector3 = _bag[-1] if not _bag.is_empty() else mid
		var p: Vector3 = mid
		for i: int in 12:
			p = from + Vector3(_rng.randi_range(-1, 1), 0, _rng.randi_range(-1, 1)) * World.SQUARE
			if p.distance_to(from) > 1.0 and Vector2(p.x - mid.x, p.z - mid.z).length() < 14.0:
				break
		_bag.append(_down(p))
	var t: float = age - 0.8 - k * one
	var at: Vector3 = _bag[k]
	if t < 0.0:
		return
	if _host():
		var was: Vector3 = _bag[k - 1] if k > 0 else b.at
		var x: float = smoothstep(0.0, 0.3, t)
		horde.foe_move(b.id, _down(was.lerp(at, x), sin(x * PI) * 2.2))
		b._go(Vector3.ZERO, Vector3(sin(PI * 0.25 * k), 0, cos(PI * 0.25 * k)), 2 if t > one * 0.7 else 1)
	var lean: float = PI * 0.125 * float((k + done) % 2)
	var ripe: float = one * 0.7
	if _beat("lines%d" % k, 99.0, dt):
		Sfx.play_at("knock", at, 0.8, 3.0)
		for i: int in 4:
			var a: float = lean + PI * 0.25 * i
			var go: = Vector3(sin(a), 0, cos(a))
			run.fx.lane(_down(at - go * 24.0), a, 48.0, 4.2, ripe)
	if t >= ripe and _beat("take%d" % k, 99.0, dt):
		run.shake(0.45)
		Sfx.play_at("slam", at, 1.2, 3.0)
		for i: int in 4:
			var a: float = lean + PI * 0.25 * i
			var go: = Vector3(sin(a), 0, cos(a))
			run.fx.beam(_down(at - go * 24.0, 0.9), _down(at + go * 24.0, 0.9), 1.5, Color("ff5a7a"), 0.22)
			_cut(at - go * 24.0, at + go * 24.0, 2.1, 0.8, 9.0)



func _milk(dt: float, _to: Vector3, d: Vector3) -> void:
	b._go((mid - b.at) * 2.0, d, 1)
	var one: float = maxf(3.3, 4.6 - done * 0.3)
	var k: int = int(maxf(0.0, age - 1.0) / one)
	if k >= 3 + done:
		finish(5.0)
		return
	var t: float = age - 1.0 - k * one
	for i: int in 5:
		var p: Vector3 = _round(TAU * i / 5.0 + done * 0.6, 10.5)
		var m: MeshInstance3D = _prop(i, "pail", 0.62)
		m.position = p + Vector3(0, 2.1, 0)
		m.rotation = Vector3(PI, i * 1.3, 0)
		_go_to(p, 2.0, "Bounce")
		if _beat("pail%d" % i, 0.4, dt):
			run.zone(p, 2.3, 0.5, 0.0, 0.0, 4)
		var h: Hero = run.hero
		if h.alive and Vector2(h.pos.x - p.x, h.pos.z - p.z).length() < 2.4 and h.pos.y < p.y + 3.2 and h.vel.y < 6.0 and _beats.get("up", 0.0) <= age:
			_beats["up"] = age + 0.5
			h.vel.y = 21.0 * sqrt(h.gravity)
			h.grounded = false
			h.jumps_left = int(run.stat["jumps"])
			run.fx.ring(p, 3.0, Color("a8ffb0"), 0.3)
			Sfx.play("boing", 1.15, -2.0)
	if t < 0.0:
		return
	var flood: float = one - 0.55
	if _beat("warn%d" % k, 99.0, dt):
		run.zone(mid, WIDE, flood, 0.6, 0.0, 1)
		Sfx.play_at("warn", mid, 0.8, 0.0)
	if t > flood and t < flood + 0.42:
		if _beat("wave", 0.05, dt):
			for i: int in 5:
				horde.burst(_round(_rng.randf() * TAU, sqrt(_rng.randf()) * WIDE), 0, 2, 6.0, Color(1.0, 0.98, 0.94, 0.9), 1.3, 0.5)
		if _beat("splash%d" % k, 99.0, dt):
			run.shake(0.5)
			run.fx.ring(mid, WIDE, Color("fffaf0"), 0.6)
			Sfx.play_at("splash", mid, 0.7, 5.0)
		_bite(mid, WIDE, 0.7, 2.6)
