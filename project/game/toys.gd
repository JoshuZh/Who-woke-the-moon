class_name Toys
extends Node3D



const SIZE: Dictionary = {"sentry": 1.15, "airmouse": 0.95, "milkfly": 0.72, "tintank": 1.05}
const LEASH: float = 34.0
const TOUGH: Dictionary = {"sentry": 340.0, "airmouse": 200.0, "milkfly": 200.0, "tintank": 560.0}
const GONE: float = 1.2

var run: Run
var list: Array[Dictionary] = []
var _clock: float = 0.0
var _next: = Vector3.INF


func setup(r: Run) -> void:
	run = r


func bought_at(p: Vector3) -> void:
	_next = p



func recount() -> void:
	for id: String in SIZE:
		var mine: Array = list.filter(func(t: Dictionary) -> bool: return t["id"] == id)
		for k: int in range(mine.size(), int(run.items.get(id, 0))):
			var mi: MeshInstance3D = World.single("i_" + id)
			mi.scale = Vector3.ONE * float(SIZE[id])
			var m: ShaderMaterial = mi.material_override
			m.set_shader_parameter("air_pose", 1.0 if id == "milkfly" else 0.0)
			m.set_shader_parameter("bounce", 0.0)
			add_child(mi)
			var at: Vector3 = _next if _next != Vector3.INF else run.hero.pos + Vector3(2.0, 0, 1.0 + k)
			mi.position = at
			list.append({"id": id, "at": at, "yaw": 0.0, "t": 0.3, "t2": 2.0 + k, "v": Vector3.ZERO, "node": mi, "from": at, "hop": 0.0, "kick": 0.0, "n": k, "hp": 1.0, "out": 0.0, "safe": 1.0, "calm": 9.0})
		for k: int in range(int(run.items.get(id, 0)), mine.size()):
			(mine[k]["node"] as Node).queue_free()
			list.erase(mine[k])
	_next = Vector3.INF



func gather() -> void:
	for i: int in list.size():
		var a: float = TAU * i / list.size()
		list[i]["at"] = _ground(run.hero.pos + Vector3(sin(a), 0, cos(a)) * 3.5)
		list[i]["hop"] = 0.0
		(list[i]["node"] as Node3D).position = list[i]["at"]



func might() -> float:
	return run.power() * (1.0 + 0.05 * run.level + 0.0025 * run.level * run.level) * run.piper(3.0)


func _rate() -> float:
	return run.stat["haste"] * run.hurry() * (1.5 if run.pairs.has("patrol") else 1.0)


func _ground(p: Vector3) -> Vector3:
	return Vector3(p.x, run.horde.ground(p.x, p.z), p.z)


func step(dt: float) -> void:
	_clock += dt
	if not run.hero.alive:
		return
	for t: Dictionary in list.duplicate():
		if _hurting(t, dt):
			continue
		t["t"] = float(t["t"]) - dt * _rate()
		t["t2"] = float(t["t2"]) - dt
		t["kick"] = maxf(0.0, float(t["kick"]) - dt * 7.0)
		match str(t["id"]):
			"sentry": _sentry(t, dt)
			"airmouse": _airmouse(t, dt)
			"milkfly": _milkfly(t, dt)
			"tintank": _tintank(t, dt)



func _hurting(t: Dictionary, dt: float) -> bool:
	var at: Vector3 = t["at"]
	if t["out"] > 0.0:
		t["out"] = float(t["out"]) - dt
		at.y = move_toward(at.y, run.horde.ground(at.x, at.z) + 0.1, dt * 9.0)
		if at.distance_to(run.hero.pos) > LEASH:
			at = _ground(run.hero.pos + Vector3(2.0, 0, 2.0))
		t["at"] = at
		if fmod(float(t["out"]), 0.4) < dt:
			run.horde.burst(at + Vector3(0, 0.9, 0), 0, 1, 1.5, Color(0.35, 0.32, 0.45, 0.8), 0.7, 1.0)
		if t["out"] <= 0.0:
			run.horde.burst(at + Vector3(0, 0.6, 0), 2, 14, 7.0, Color("ffcf3f"), 0.3, 0.7)
			(t["node"] as Node).queue_free()
			list.erase(t)
			run.spend_item(t["id"])
			run.recount()
		return true
	t["safe"] = float(t["safe"]) - dt
	t["calm"] = float(t["calm"]) + dt
	if t["calm"] > 4.0:
		t["hp"] = minf(1.0, float(t["hp"]) + dt * 0.07)
	if t["hop"] > 0.0:
		return false
	var d: float = run.horde.harm_at(at + Vector3(0, 0.6, 0), 0.7)
	if d <= 0.0 or t["safe"] > 0.0:
		return false
	t["safe"] = 0.6
	t["calm"] = 0.0
	t["kick"] = 1.0
	t["hp"] = float(t["hp"]) - d / (float(TOUGH[t["id"]]) * maxf(0.5, run.foe_dmg()))
	run.horde.burst(at + Vector3(0, 0.8, 0), 2, 4, 5.0, Color("ffb060"), 0.2, 0.3)
	if t["hp"] <= 0.0:
		t["hp"] = 0.0
		t["out"] = GONE
		run.horde.burst(at + Vector3(0, 0.6, 0), 0, 12, 5.0, Color(0.4, 0.36, 0.5, 0.9), 1.0, 0.8)
		run.say("Your %s is broken" % Db.item(t["id"])["name"])
		Sfx.play_at("die", at, 1.7, -8.0)
		return true
	return false


func _face(t: Dictionary, v: Vector3, dt: float) -> void:
	if Vector2(v.x, v.z).length() > 0.05:
		t["yaw"] = lerp_angle(t["yaw"], atan2(v.x, v.z), 1.0 - exp(- dt * 12.0))



func _sentry(t: Dictionary, dt: float) -> void:
	var at: Vector3 = t["at"]
	if t["hop"] > 0.0:
		t["hop"] = float(t["hop"]) - dt * 1.3
		if t["hop"] <= 0.0:
			run.fx.ring(at, 4.0, Color("ffcf3f"), 0.3)
			run.horde.area(at + Vector3(0, 0.5, 0), 4.0, 22.0 * might(), 46, 9.0)
			Sfx.busy("land", 0.8, -4.0, at)
		return
	if at.distance_to(run.hero.pos) > LEASH:
		var a: float = randf() * TAU
		t["from"] = at
		t["at"] = _ground(run.hero.pos + Vector3(run.hero.vel.x, 0, run.hero.vel.z) * 0.6 + Vector3(sin(a), 0, cos(a)) * 5.0)
		t["hop"] = 1.0
		return
	var from: Vector3 = at + Vector3(0, 1.0, 0)
	var id: int = run.horde.nearest(from, 24.0)
	if id < 0:
		return
	var v: Vector3 = run.horde.foe_pos(id) + Vector3(0, 0.6, 0) - from
	_face(t, v, dt)
	if t["t"] <= 0.0:
		t["t"] = 0.36
		t["kick"] = 1.0
		run.horde.fire(from + v.normalized() * 0.8, v.normalized() * 34.0, {"r": 0.35, "dmg": 13.0 * might(), "life": 0.9, "kind": 9, "weapon": 46, "knock": 3.0, "scale": 0.75, "pierce": 1})
		Sfx.busy("shoot", randf_range(1.5, 1.7), -15.0, from)


func _airmouse(t: Dictionary, dt: float) -> void:
	var a: float = _clock * 0.9 + float(t["n"]) * 2.4
	var goal: Vector3 = run.hero.pos + Vector3(sin(a) * 6.5, 4.6 + sin(_clock * 2.0 + float(t["n"])) * 0.4, cos(a) * 6.5)
	var was: Vector3 = t["at"]
	goal.y = maxf(goal.y, run.horde.ground(was.x, was.z) + 3.0)
	t["at"] = was.lerp(goal, 1.0 - exp(- dt * 3.5)) if was.distance_to(goal) < 40.0 else goal
	var at: Vector3 = t["at"]
	_face(t, at - was, dt)
	if t["t"] <= 0.0:
		var id: int = run.horde.nearest(at - Vector3(0, 4.0, 0), 16.0)
		t["t"] = 0.55 if id >= 0 else 0.15
		if id >= 0:
			run.horde.fire(at, (run.horde.foe_pos(id) + Vector3(0, 0.4, 0) - at).normalized() * 36.0, {"r": 0.35, "dmg": 15.0 * might(), "life": 0.8, "kind": 0, "weapon": 47, "knock": 2.0, "scale": 0.9})
			Sfx.busy("needle", randf_range(1.2, 1.4), -16.0, at)
	if t["t2"] <= 0.0:
		var id: int = run.horde.any(run.hero.pos, 18.0)
		t["t2"] = 3.6 / _rate() if id >= 0 else 0.3
		if id >= 0:
			var to: Vector3 = run.horde.foe_pos(id) - at
			run.horde.fire(at, Vector3(to.x / 0.7, 0.0, to.z / 0.7), {"r": 0.4, "dmg": 34.0 * might(), "life": 2.0, "grav": 22.0, "blast": 3.4 * run.stat["size"], "flags": 16, "kind": 1, "weapon": 47, "knock": 8.0, "scale": 1.5})
	if run.pairs.has("airmail"):
		t["v"].x += dt
		if t["v"].x > 45.0:
			t["v"].x = 0.0
			run.horde.pick(4, at, 1, 1)


func _milkfly(t: Dictionary, dt: float) -> void:
	var h: Hero = run.hero
	var side: Vector3 = Vector3(cos(_clock * 0.5 + float(t["n"]) * 1.7), 0, sin(_clock * 0.5 + float(t["n"]) * 1.7)) * 1.7
	var goal: Vector3 = h.pos + side + Vector3(0, 1.7 + sin(_clock * 2.4 + float(t["n"])) * 0.2, 0)
	t["at"] = (t["at"] as Vector3).lerp(goal, 1.0 - exp(- dt * 6.0)) if goal.distance_to(t["at"]) < 40.0 else goal
	_face(t, h.pos - t["at"], dt)
	if t["t2"] <= 0.0 and (h.hp < run.stat["hp"] - 0.5 or list.any(func(o: Dictionary) -> bool: return o["out"] <= 0.0 and o["hp"] < 0.75)):
		t["t2"] = 5.0
		t["kick"] = 1.0
		h.heal(1.0 + run.stat["hp"] * 0.02)
		run.horde.burst(h.pos + Vector3(0, 1.0, 0), 2, 5, 3.0, Color("ffb8d0"), 0.2, 0.5)
		for o: Dictionary in list:
			if o["out"] <= 0.0:
				o["hp"] = minf(1.0, float(o["hp"]) + 0.1)
		Sfx.busy("heart", 1.5, -14.0, h.pos)



func _tintank(t: Dictionary, dt: float) -> void:
	var at: Vector3 = t["at"]
	var h: Vector3 = run.hero.pos
	if at.distance_to(h) > 45.0:
		t["at"] = _ground(h + Vector3(3, 0, 3))
		return
	var id: int = run.horde.nearest(h, 15.0)
	var goal: Vector3 = run.horde.foe_pos(id) if id >= 0 and at.distance_to(h) < 18.0 else h + Vector3(sin(float(t["n"]) * 2.0 + 1.0), 0, cos(float(t["n"]) * 2.0 + 1.0)) * 3.5
	var to: Vector3 = goal - at
	to.y = 0.0
	var fast: float = 11.0 if at.distance_to(h) < 14.0 else 22.0
	t["v"] = (t["v"] as Vector3).lerp(to.limit_length(1.0) * fast, 1.0 - exp(- dt * 3.0))
	t["at"] = _ground(at + t["v"] * dt)
	_face(t, t["v"], dt)
	if t["t2"] <= 0.0:
		t["t2"] = 0.4
		run.horde.area(at + Vector3(0, 0.5, 0), 2.0, 12.0 * might(), 48, 8.0)
	if t["t"] <= 0.0:
		var far: int = run.horde.any(at, 20.0)
		t["t"] = 1.5 if far >= 0 else 0.2
		if far >= 0:
			t["kick"] = 1.0
			var v: Vector3 = run.horde.foe_pos(far) - at
			run.horde.fire(at + Vector3(0, 1.0, 0), Vector3(v.x / 0.8, 8.0, v.z / 0.8), {"r": 0.35, "dmg": 30.0 * might(), "life": 2.2, "grav": 21.0, "blast": 3.0 * run.stat["size"], "flags": 16, "kind": 1, "weapon": 48, "knock": 9.0, "scale": 1.2})
			Sfx.busy("bang", 1.5, -13.0, at)


func draw(delta: float) -> void:
	var k: float = 1.0 - exp(- delta * 18.0)
	var small: float = maxf(0.6, 1.0 - 0.07 * maxi(0, list.size() - 2))
	var seen: Dictionary = {}
	for t: Dictionary in list:
		var n: MeshInstance3D = t["node"]
		var at: Vector3 = t["at"]
		var s: float = SIZE[t["id"]] * small
		seen[t["id"]] = int(seen.get(t["id"], 0)) + 1
		n.visible = int(seen[t["id"]]) <= 2 or t["out"] > 0.0
		if t["hop"] > 0.0:
			var x: float = 1.0 - float(t["hop"])
			n.position = (t["from"] as Vector3).lerp(at, x) + Vector3(0, sin(x * PI) * 12.0, 0)
			n.rotation = Vector3(x * TAU, t["yaw"], 0)
			continue
		n.position = n.position.lerp(at, k) if n.position.distance_to(at) < 12.0 else at
		var kick: float = t["kick"]
		n.scale = Vector3(1.0 + kick * 0.1, 1.0 - kick * 0.12, 1.0 + kick * 0.1) * s
		n.rotation = Vector3(- kick * 0.16, t["yaw"], sin(_clock * 21.0) * 0.03 if t["id"] == "tintank" else 0.0)
		var off: bool = t["out"] > 0.0
		(n.material_override as ShaderMaterial).set_shader_parameter("tint", Color(0.45, 0.43, 0.58) if off else Color.WHITE.lerp(Color(1.0, 0.4, 0.4), kick * float(t["calm"] < 0.4)))
		if off:
			n.rotation = Vector3(0.25, t["yaw"], 1.25)
			continue
		if t["id"] == "airmouse":
			n.rotation.x = 0.16
			n.rotation.z = 0.18
