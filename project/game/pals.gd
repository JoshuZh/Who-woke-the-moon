class_name Pals
extends Node3D


var run: Run
var moths: Array[MeshInstance3D] = []
var ducks: Array[MeshInstance3D] = []
var twin: MeshInstance3D
var twin_at: = Vector3.ZERO
var _trail: PackedVector3Array = []
var _t: PackedFloat32Array = []
var _heart: float = 60.0
var _clock: float = 0.0


func setup(r: Run) -> void:
	run = r


func _fill(list: Array[MeshInstance3D], n: int, model: String, size: float) -> void:
	while list.size() < n:
		var mi: MeshInstance3D = World.single(model)
		mi.scale = Vector3.ONE * size
		mi.position = run.hero.pos
		add_child(mi)
		list.append(mi)
	while list.size() > n:
		(list.pop_back() as Node).queue_free()



func recount() -> void:
	var zoo: bool = run.sets.has("zoo")
	_fill(moths, run.much("moth") + (2 if zoo else 0), "i_moth", 0.55)
	_fill(ducks, run.much("duckling"), "i_duckling", 0.75)
	_t.resize(moths.size())
	if twin == null and run.items.has("twin"):
		twin = World.single(run.hero.data["id"], 0.0)
		twin.scale = Vector3.ONE * 0.62
		(twin.material_override as ShaderMaterial).set_shader_parameter("tint", Color(0.62, 0.38, 0.95))
		add_child(twin)
		twin_at = run.hero.pos
	elif twin != null and not run.items.has("twin"):
		twin.queue_free()
		twin = null


func might() -> float:
	return run.power() * (2.0 if run.sets.has("zoo") else 1.0) * (2.0 if run.pairs.has("family") else 1.0) * run.piper(3.0)


func step(dt: float) -> void:
	_clock += dt
	var h: Hero = run.hero
	if _trail.is_empty() or _trail[0].distance_to(h.pos) > 0.5:
		_trail.insert(0, h.pos)
		if _trail.size() > 80:
			_trail.resize(80)
	if not h.alive:
		return
	for i: int in moths.size():
		_t[i] -= dt
		if _t[i] <= 0.0:
			var from: Vector3 = moth_at(i)
			var id: int = run.horde.nearest(from, 17.0)
			_t[i] = 0.75 if id >= 0 else 0.15
			if id >= 0:
				run.horde.fire(from, (run.horde.foe_pos(id) - from).normalized() * 30.0, {"r": 0.3, "dmg": 17.0 * might(), "life": 0.8, "kind": 9, "weapon": 45, "knock": 2.0, "scale": 0.6})
				Sfx.busy("needle", randf_range(1.5, 1.8), -17.0)
	if not ducks.is_empty():
		for i: int in ducks.size():
			run.horde.vacuum_near(behind(3 + i * 3), 9.0)
		_heart -= dt * ducks.size()
		if _heart <= 0.0:
			_heart = 70.0
			run.horde.pick(4, behind(3) + Vector3(0, 0.8, 0), 1, 1)
			Sfx.busy("honk", 1.9, -10.0)
	if twin != null:
		twin_at = behind(4)



func twin_swings(dmg: float) -> void:
	if twin == null:
		return
	run.horde.area(twin_at + Vector3(0, 0.5, 0), 3.4 * run.stat["size"], dmg * 0.4 * run.much("twin") * (2.0 if run.sets.has("zoo") else 1.0) * (2.0 if run.pairs.has("family") else 1.0), 45, 4.0)
	run.fx.ring(twin_at, 3.4 * run.stat["size"], Color(0.62, 0.38, 0.95, 0.7), 0.25)


func moth_at(i: int) -> Vector3:
	var a: float = _clock * 1.7 + TAU * i / maxi(1, moths.size())
	return run.hero.pos + Vector3(sin(a) * 1.5, 1.9 + sin(_clock * 3.0 + i) * 0.25, cos(a) * 1.5)


func behind(n: int) -> Vector3:
	if _trail.is_empty():
		return run.hero.pos
	return _trail[mini(n, _trail.size() - 1)]


func draw(delta: float) -> void:
	var k: float = 1.0 - exp(- delta * 11.0)
	for i: int in moths.size():
		moths[i].visible = i < 4
		moths[i].position = moths[i].position.lerp(moth_at(i), k)
		moths[i].rotation = Vector3(0.3, _clock * 1.7 + TAU * i / moths.size() + PI / 2, sin(_clock * 18.0 + i) * 0.25)
	for i: int in ducks.size():
		ducks[i].visible = i < 2
		_walk(ducks[i], behind(3 + i * 3), k, i, 0.36)
	if twin != null:
		_walk(twin, twin_at, k, 9, 0.0)


func _walk(m: MeshInstance3D, to: Vector3, k: float, seed_: int, up: float) -> void:
	var was: Vector3 = m.position
	var goal: Vector3 = to + Vector3(0, up, 0)
	m.position = was.lerp(goal, k) if was.distance_to(goal) < 25.0 else goal
	var v: Vector3 = m.position - was
	if Vector2(v.x, v.z).length() > 0.004:
		m.rotation.y = lerp_angle(m.rotation.y, atan2(v.x, v.z), k)
		m.position.y += absf(sin(_clock * 11.0 + seed_)) * 0.05
	(m.material_override as ShaderMaterial).set_shader_parameter("pose", Vector4(_clock * 10.0 + seed_, 0, 0, 0))
