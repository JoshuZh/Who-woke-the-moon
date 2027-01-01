class_name Flock
extends Node3D


const MOST: int = 24
const HIT: float = 13.0

var run: Run
var mine: bool = true
var many: int = 0
var out_: float = 0.0
var way: = Vector3.FORWARD
var tight: float = 0.0
var all: Array[Dictionary] = []
var _turn: int = 0
var _clock: float = 0.0


func setup(r: Run, own: bool) -> void:
	run = r
	mine = own


func gather() -> void:
	for l: Dictionary in all:
		l["foe"] = -1
		l["at"] = Vector3.INF
	out_ = 0.0
	tight = 0.0



func home(i: int, at: Vector3) -> Vector3:
	var n: int = maxi(1, all.size())
	if tight > 0.0:
		var a: float = TAU * i / n + _clock * 2.4
		return at + Vector3(sin(a), 0, cos(a)) * (2.1 + 0.6 * (i % 2)) * run.stat["size"]
	var a: float = i * 2.4 + 0.25 * sin(_clock * 0.7 + i)
	return at + Vector3(sin(a), 0, cos(a)) * (1.7 + 0.62 * sqrt(i + 1.0))


func step(dt: float, at: Vector3, alive: bool) -> void:
	_clock += dt
	out_ -= dt
	tight -= dt
	while all.size() < many:
		all.append({"at": Vector3.INF, "v": Vector3.ZERO, "foe": -1, "t": randf(), "up": 0.0, "node": null})
	while all.size() > many:
		var gone: Dictionary = all.pop_back()
		if gone["node"] != null:
			(gone["node"] as Node).queue_free()
	_turn += 1
	var h: Horde = run.horde
	var might: float = HIT * run.skill_power() * run.piper(1.5) if mine else 0.0
	for i: int in all.size():
		var l: Dictionary = all[i]
		var p: Vector3 = l["at"]
		if p == Vector3.INF or p.distance_to(at) > 40.0:
			p = at + Vector3(randf_range(-2, 2), 0.5, randf_range(-2, 2))
			l["foe"] = -1
		l["t"] -= dt
		var goal: Vector3 = home(i, at)
		var fast: float = 13.0
		if out_ > 0.0:
			goal = p + way.rotated(Vector3.UP, (float(i) / maxf(1.0, all.size() - 1.0) - 0.5) * 0.9) * 6.0
			fast = 25.0
			if mine and (i + _turn) % 7 == 0:
				h.area(p + Vector3(0, 0.5, 0), 1.5 * run.stat["size"], might * 1.7, Quirk.OWN, 13.0)
		elif tight > 0.0:
			fast = 19.0
			if mine and (i + _turn) % 14 == 0:
				h.area(p + Vector3(0, 0.5, 0), 1.3 * run.stat["size"], might * 0.7, Quirk.OWN, 12.0)
		elif alive:
			if l["foe"] >= 0 and not h.foe_alive(l["foe"]):
				l["foe"] = -1
			if l["foe"] < 0 and l["t"] <= 0.0 and (i + _turn) % 6 == 0:
				l["foe"] = h.any(at + Vector3(0, 0.5, 0), 11.0)
				l["t"] = 0.5
			if l["foe"] >= 0:
				goal = h.foe_pos(l["foe"])
				fast = 18.0
				if Vector2(goal.x - p.x, goal.z - p.z).length() < 1.25:
					if mine:
						h.area(p + Vector3(0, 0.5, 0), 1.45 * run.stat["size"], might, Quirk.OWN, 9.0)
					h.burst(p + Vector3(0, 0.7, 0), 0, 2, 3.0, Color(1, 1, 1, 0.85), 0.35, 0.35)
					l["foe"] = -1
					l["t"] = randf_range(0.7, 1.2)
					l["up"] = 6.0
					l["v"] = - (l["v"] as Vector3) * 0.5
		var to: = Vector3(goal.x - p.x, 0, goal.z - p.z)
		var v: Vector3 = l["v"]
		v = v.lerp((to * 5.0).limit_length(fast), 1.0 - exp(- dt * 8.0))
		p += v * dt
		var g: float = h.ground(p.x, p.z)
		if at.y - g > 3.0 and Vector2(p.x - at.x, p.z - at.z).length() < 9.0 and l["foe"] < 0:
			g = at.y
		l["up"] -= 26.0 * dt
		p.y += l["up"] * dt
		if p.y <= g:
			p.y = g
			l["up"] = 3.2 if v.length() > 3.0 else 0.0
		elif p.y > g + 6.0:
			p.y = lerpf(p.y, g, 1.0 - exp(- dt * 6.0))
		l["v"] = v
		l["at"] = p


func draw(delta: float) -> void:
	for i: int in all.size():
		var l: Dictionary = all[i]
		if l["at"] == Vector3.INF:
			continue
		if l["node"] == null:
			var mi: MeshInstance3D = World.single("lamb")
			(mi.material_override as ShaderMaterial).set_shader_parameter("tint", Color(0.66, 0.9, 1.0))
			mi.scale = Vector3.ONE * 0.01
			mi.position = l["at"]
			add_child(mi)
			l["node"] = mi
		var n: MeshInstance3D = l["node"]
		n.position = n.position.lerp(l["at"], 1.0 - exp(- delta * 26.0)) if n.position.distance_to(l["at"]) < 6.0 else l["at"]
		var s: float = lerpf(n.scale.x, 0.72 + 0.1 * (i % 3), 1.0 - exp(- delta * 8.0))
		var v: Vector3 = l["v"]
		var yaw: float = lerp_angle(n.rotation.y, atan2(v.x, v.z), 1.0 - exp(- delta * 12.0)) if v.length() > 1.0 else n.rotation.y
		n.basis = (Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, clampf(- float(l["up"]) * 0.05, -0.35, 0.35))).scaled(Vector3.ONE * s)
