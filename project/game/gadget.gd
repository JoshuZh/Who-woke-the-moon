class_name Gadget
extends Node3D



const OWN: int = 43
const LIGHTS: PackedColorArray = [Color("ff6fc0"), Color("ffe45c"), Color("6fe8ff"), Color("b48aff"), Color("ff9a5a")]

var run: Run
var horde: Horde
var id: String = ""
var wait: float = 0.0
var used: int = 0
var _on: Dictionary = {}
var _full: float = 0.0
var _tick: Dictionary = {}
var _ducks: Array[Dictionary] = []
var _ball: MeshInstance3D
var _brolly: MeshInstance3D
var _flame: MeshInstance3D
var _clock: float = 0.0
var _light: int = 0


func setup(r: Run) -> void:
	run = r
	horde = r.horde


static func ids() -> PackedStringArray:
	var out: PackedStringArray = []
	for d: Dictionary in Db.GADGETS:
		if Edition.has_gadget(d["id"]):
			out.append(d["id"])
	return out



static func on_stand(seed_: int, place: int, k: int) -> String:
	var all: PackedStringArray = ids()
	return all[posmod(hash([seed_, place]) + k * (5 if all.size() > 5 else 1), all.size())]


func secs(of: String = "") -> float:
	return float(Db.gadget(id if of.is_empty() else of).get("cd", 1.0)) / run.stat["skill"] / run.night.quick * (1.0 - 0.06 * run.star("gadget") - 0.06 * run.star("trinket"))



func take(what: String) -> String:
	var was: String = id
	id = what
	wait = minf(wait, 1.0) if was.is_empty() else maxf(wait, 1.0)
	return was


func going(what: String) -> bool:
	return float(_on.get(what, 0.0)) > 0.0



func power() -> float:
	return 1.5 if going("candle") else 1.0


func use() -> void:
	if id.is_empty() or wait > 0.0 or not run.hero.alive:
		return
	if id == "cocoa" and run.hero.hp >= run.stat["hp"] - 0.5:
		Sfx.play("no", 1.0, -4.0)
		return
	wait = secs()
	used += 1
	run.hero.puppet.throw()
	run.heard.emit("gadget", 1)
	if id != "dice":
		_do(id)
		return
	var all: Array = Array(ids()).filter(func(x: String) -> bool: return x != "dice")
	var two: Array = []
	for k: int in 2:
		var x: String = all[run.rng.randi() % all.size()]
		all.erase(x)
		two.append(x)
		_do(x)
	run.shouted.emit("%s and %s" % [Db.gadget(two[0])["name"], Db.gadget(two[1])["name"]], "The die has decided")
	Sfx.play("coin", 0.8, -2.0)


func _do(what: String) -> void:
	var h: Hero = run.hero
	var p: float = run.skill_power()
	var size: float = run.stat["size"]
	var long: float = run.stat["dur"]
	var flat: = Vector3(h.look.x, 0, h.look.z).normalized()
	match what:
		"alarm":
			horde.daze(h.pos, 26.0, 3.2 * long, 0.0)
			horde.area(h.pos, 26.0, 45.0 * p, OWN, 5.0)
			horde.clear_bolts(h.pos, 40.0)
			for k: int in 4:
				run.fx.ring(h.pos, 7.0 + 6.5 * k, Color("ff5a68") if k % 2 == 0 else Color("ffd23e"), 0.35 + 0.12 * k)
			run.shake(0.5)
			Sfx.play("gong", 1.7, -2.0)
		"umbrella":
			h.spring(25.0)
			_on[what] = 7.0 * long
			_full = float(_on[what])
			horde.area(h.pos, 8.0 * size, 50.0 * p, OWN, 24.0)
			horde.toss(h.pos, 8.0 * size, 11.0)
			run.fx.ring(h.pos, 8.0 * size, Color("b48aff"), 0.5)
			horde.burst(h.pos, 0, 24, 9.0, Color(1, 1, 1, 0.9), 0.7, 0.6)
			Sfx.play("whoosh", 0.7, 0.0)
		"cannon":
			_on[what] = 1.9 * long
			_full = float(_on[what])
		"snooze":
			_on[what] = 7.0 * long
			_full = float(_on[what])
			horde.clear_bolts(h.pos, 60.0)
			run.fx.ring(h.pos, 30.0, Color("9ab0ff"), 1.0)
			Sfx.play("disco", 0.6, -4.0)
		"magnet":
			horde.vacuum_near(h.pos, 60.0)
			_on[what] = 1.6 * long
			_full = float(_on[what])
			Sfx.play("evolve", 1.4, -4.0)
		"cocoa":
			h.heal(run.stat["hp"] * 0.5)
			h.guard(2.0)
			run.fx.ring(h.pos, 4.0, Color("ffb8a0"), 0.7)
			horde.burst(h.pos + Vector3(0, 1.4, 0), 0, 14, 3.0, Color(1, 0.93, 0.85, 0.8), 0.7, 1.0)
			Sfx.play("gulp", 0.8, 0.0)
			Sfx.play("heart", 0.8, -2.0)
		"disco":
			_on[what] = 8.0 * long
			_full = float(_on[what])
			Sfx.play("disco", 1.0, -1.0)
		"duck":
			var at: Vector3 = h.pos + flat * 11.0
			var near: Array = Array(horde.nearest_n(h.pos + flat * 9.0, 11.0, 1))
			if not near.is_empty():
				at = horde.foe_pos(near[0])
			at.y = horde.stand(Vector3(at.x, at.y + 4.0, at.z), 0.5)
			var mi: MeshInstance3D = World.single("i_g_duck")
			mi.scale = Vector3.ONE * 5.4 * size
			mi.rotation.y = randf() * TAU
			(mi.material_override as ShaderMaterial).set_shader_parameter("bounce", 0.0)
			add_child(mi)
			mi.position = at + Vector3(0, 60, 0)
			_ducks.append({"at": at, "t": 0.0, "node": mi, "fell": false, "size": size})
			run.fx.ring(at, 10.0 * size, Color("ffd62e"), 0.9)
			Sfx.play("lob", 0.5, 0.0)
		"slippers":
			_blink(flat, 18.0, p, size)
		"snowglobe":
			horde.toss(h.pos, 20.0, 15.0)
			horde.daze(h.pos, 20.0, 0.6, 6.0 * long)
			horde.area(h.pos, 20.0, 60.0 * p, OWN, 0.0)
			_on[what] = 1.3
			_full = float(_on[what])
			run.fx.ring(h.pos, 20.0, Color("d8f4ff"), 0.7)
			for k: int in 8:
				var a: float = TAU * k / 8.0
				horde.burst(h.pos + Vector3(sin(a) * 9.0, 2.0, cos(a) * 9.0), 0, 6, 8.0, Color(0.92, 0.98, 1.0, 0.95), 0.6, 1.1)
			run.shake(0.6)
			Sfx.play("land", 0.6, 0.0)
		"candle":
			_on[what] = 10.0 * long
			_full = float(_on[what])
			run.fx.ring(h.pos, 6.0, Color("ffb52e"), 0.6)
			Sfx.play("evolve", 0.8, -4.0)



func _blink(flat: Vector3, far: float, p: float, size: float) -> void:
	var h: Hero = run.hero
	var from: Vector3 = h.pos
	var at: Vector3 = from
	for k: int in int(far * 2.0):
		var to: Vector3 = at + flat * 0.5
		var up: float = horde.stand(Vector3(to.x, to.y + 1.3, to.z), 1.3)
		if up > to.y + 1.3 or horde.push_out(to + Vector3(0, 0.3, 0), 0.4, 1.4).distance_to(to + Vector3(0, 0.3, 0)) > 0.3 or Vector2(to.x, to.z).length() > World.EDGE - 1.0:
			break
		at = Vector3(to.x, maxf(to.y, up), to.z)
	h.pos = at
	h.vel = Vector3(flat.x * 16.0, maxf(3.0, h.vel.y), flat.z * 16.0)
	h.safe = maxf(h.safe, 0.6)
	horde.beam(from + Vector3(0, 1, 0), at + Vector3(0, 1, 0), 2.0 * size, 60.0 * p, OWN, 9.0)
	run.fx.beam(from + Vector3(0, 1, 0), at + Vector3(0, 1, 0), 1.6 * size, Color("ff9ad0"), 0.35)
	for q: Vector3 in [from, at]:
		horde.area(q, 5.0 * size, 60.0 * p, OWN, 12.0)
		run.fx.ring(q, 5.0 * size, Color("ff9ad0"), 0.4)
		horde.burst(q + Vector3(0, 0.8, 0), 0, 10, 6.0, Color(1, 0.85, 0.95, 0.9), 0.6, 0.5)
	Sfx.play("whoosh", 1.5, 0.0)


func _due(what: String, dt: float, every: float) -> bool:
	_tick[what] = float(_tick.get(what, 0.0)) - dt
	if _tick[what] > 0.0:
		return false
	_tick[what] = every
	return true


func step(dt: float) -> void:
	var h: Hero = run.hero
	wait = maxf(0.0, wait - dt)
	for d: Dictionary in _ducks.duplicate():
		_duck(d, dt)
	for k: String in _on:
		_on[k] = float(_on[k]) - dt
	if not h.alive:
		return
	var p: float = run.skill_power()
	var size: float = run.stat["size"]
	var mid: Vector3 = h.pos + Vector3(0, 1.2, 0)
	if going("umbrella"):
		if h.grounded and _on["umbrella"] < 6.0 * run.stat["dur"]:
			_on["umbrella"] = 0.0
		elif h.vel.y < -3.2 and not h.smashing:
			h.vel.y = -3.2
	if going("cannon") and _due("cannon", dt, 0.13):
		var side: Vector3 = Vector3(h.look.z, 0, - h.look.x) * randf_range(-0.35, 0.35)
		horde.fire(mid + h.look * 0.8, (h.look + side + Vector3(0, randf_range(0.05, 0.3), 0)).normalized() * 24.0, {"r": 0.75 * size, "dmg": 46.0 * p, "life": 2.4, "flags": Arsenal.H["HOMING"] | Arsenal.H["BLAST"], "blast": 3.2 * size, "kind": Arsenal.SHOTS.find("pillow"), "weapon": OWN, "knock": 12.0, "scale": 1.0 * size, "plain": true})
		h.vel -= Vector3(h.look.x, 0, h.look.z) * 0.8
		Sfx.busy("lob", randf_range(0.7, 0.9), -4.0)
	if going("snooze") and _due("snooze", dt, 0.25):
		horde.daze(h.pos, 80.0, 0.0, 0.45)
		horde.burst(h.pos + Vector3(randf_range(-9, 9), 2.0, randf_range(-9, 9)), 0, 1, 1.0, Color(0.72, 0.78, 1.0, 0.7), 0.8, 1.4)
	if going("magnet") and _due("magnet", dt, 0.1):
		horde.pull(h.pos, 24.0, 22.0)
		if _light % 4 == 0:
			run.fx.ring(h.pos, 24.0 * float(_on["magnet"]) / 1.6, Color("ff5a68"), 0.3)
		_light += 1
	if going("disco") and _due("disco", dt, 0.12):
		var top: Vector3 = h.pos + Vector3(0, 4.2, 0)
		var ids_: PackedInt32Array = horde.nearest_n(h.pos, 19.0, 24)
		_light += 1
		var to: Vector3 = top + Vector3(sin(_clock * 3.0) * 12.0, -4.0, cos(_clock * 3.0) * 12.0)
		if not ids_.is_empty():
			to = horde.foe_pos(ids_[run.rng.randi() % ids_.size()]) + Vector3(0, 0.6, 0)
		horde.beam(top, to, 1.1 * size, 30.0 * p, OWN, 2.0)
		run.fx.beam(top, to, 0.55 * size, LIGHTS[_light % LIGHTS.size()], 0.2)
		horde.burst(to, 2, 3, 5.0, LIGHTS[_light % LIGHTS.size()], 0.25, 0.3)
	if float(_on.get("snowglobe", -1.0)) > 0.0 and _on["snowglobe"] < 0.12:
		_on["snowglobe"] = 0.0
		horde.area(h.pos, 20.0, 70.0 * p, OWN, 0.0)
		run.shake(0.5)
		Sfx.play("slam", 1.1, -3.0)
	if going("candle") and _due("candle", dt, 0.4):
		horde.area(h.pos, 5.0 * size, 16.0 * p, OWN, 1.0)
		horde.burst(h.pos + Vector3(randf_range(-1, 1), 0.8, randf_range(-1, 1)), 2, 5, 4.0, Color("ffb52e"), 0.3, 0.6)


func _duck(d: Dictionary, dt: float) -> void:
	d["t"] = float(d["t"]) + dt
	var node: Node3D = d["node"]
	var at: Vector3 = d["at"]
	var size: float = d["size"]
	if not d["fell"]:
		var k: float = minf(1.0, float(d["t"]) / 0.9)
		node.position = at + Vector3(0, 60.0 * (1.0 - k * k) + 0.55 * 5.4 * size, 0)
		if k >= 1.0:
			d["fell"] = true
			var p: float = run.skill_power()
			horde.area(at, 10.0 * size, 260.0 * p, OWN, 22.0)
			horde.daze(at, 10.0 * size, 1.2, 0.0)
			run.fx.ring(at, 10.0 * size, Color("ffd62e"), 0.5)
			run.fx.ring(at, 6.0 * size, Color("ffffff"), 0.35)
			horde.burst(at + Vector3(0, 1, 0), 2, 34, 15.0, Color("ffe45c"), 0.5, 0.7)
			run.shake(1.0)
			Sfx.play("slam", 0.7, 0.0)
			Sfx.play("honk", 1.9, -2.0)
		return
	var on: float = float(d["t"]) - 0.9
	var squash: float = 1.0 - 0.45 * exp(- on * 5.0) * cos(on * 20.0)
	var gone: float = clampf((on - 2.6) / 0.5, 0.0, 1.0)
	var s: float = 5.4 * size * (1.0 - gone)
	node.scale = Vector3(s * (2.0 - squash), s * squash, s * (2.0 - squash)).max(Vector3.ONE * 0.01)
	node.position = at + Vector3(0, 0.55 * s * squash, 0)
	if gone >= 1.0:
		node.queue_free()
		_ducks.erase(d)



func gather() -> void:
	for d: Dictionary in _ducks:
		(d["node"] as Node).queue_free()
	_ducks.clear()
	_on.clear()




func draw(delta: float) -> void:
	_clock += delta
	var h: Hero = run.hero
	_ball = _show(_ball, "i_g_disco", going("disco"), h.position + Vector3(0, 4.2, 0), 1.7, delta)
	if _ball != null:
		_ball.rotation.y = _clock * 3.0
	_brolly = _show(_brolly, "i_g_umbrella", going("umbrella"), h.position + Vector3(h.face.z * 0.32, 2.05, - h.face.x * 0.32), 1.5, delta)
	if _brolly != null:
		_brolly.rotation = Vector3(0, h.yaw, sin(_clock * 3.0) * 0.12)
	_flame = _show(_flame, "i_g_candle", going("candle"), h.position + Vector3(0, 2.7 + sin(_clock * 2.0) * 0.1, 0), 0.9, delta)


func _show(mi: MeshInstance3D, model: String, on: bool, at: Vector3, size: float, delta: float) -> MeshInstance3D:
	if mi == null:
		if not on:
			return null
		mi = Oddments._own(model)
		mi.scale = Vector3.ONE * 0.05
		add_child(mi)
	mi.position = at
	mi.scale = mi.scale.move_toward(Vector3.ONE * size if on else Vector3.ONE * 0.01, delta * 9.0)
	mi.visible = mi.scale.x > 0.02
	return mi



func time_left() -> float:
	return maxf(0.0, float(_on.get(id, 0.0)))


func lasts() -> float:
	return clampf(time_left() / _full, 0.0, 1.0) if _full > 0.7 else 0.0
