class_name Train
extends Node3D


const GAP: float = 1.55
const DOT: float = 0.25
const MOST: int = 34

var run: Run
var mine: bool = true
var cars: int = 0
var toy: int = 0
var trail: PackedVector3Array = []
var _nodes: Array[MeshInstance3D] = []
var _turn: int = 0
var _wait: float = 0.0


func setup(r: Run, own: bool) -> void:
	run = r
	mine = own


func many() -> int:
	return mini(cars + toy, MOST)



func walk(at: Vector3) -> void:
	if trail.is_empty() or trail[0].distance_to(at) > 6.0:
		trail = [at]
	var from: Vector3 = trail[0]
	var far: float = from.distance_to(at)
	var k: float = DOT
	while k <= far:
		trail.insert(0, from.lerp(at, k / far))
		k += DOT
	var need: int = int((many() + 1) * GAP / DOT) + 4
	if trail.size() > need:
		trail.resize(need)


func place(i: int) -> Vector3:
	return trail[mini(int((i + 1) * GAP / DOT), trail.size() - 1)] if not trail.is_empty() else Vector3.ZERO



func places() -> PackedVector3Array:
	var out: PackedVector3Array = []
	for i: int in many():
		if int((i + 1) * GAP / DOT) < trail.size():
			out.append(place(i))
	return out


func last() -> Vector3:
	var p: PackedVector3Array = places()
	return p[-1] if not p.is_empty() else (trail[0] if not trail.is_empty() else Vector3.ZERO)


func step(dt: float) -> void:
	if many() == 0:
		return
	walk(run.hero.pos)
	if not run.hero.alive:
		return
	_wait -= dt
	_turn = (_turn + 1) % 12
	var p: PackedVector3Array = places()
	var full: bool = run.hero.act == "toot"
	var size: float = run.stat["size"]
	var hit: float = 9.0 * (3.0 if full else 1.0) * run.power() * run.piper(1.5)
	for i: int in range(_turn, p.size(), 12):
		run.horde.area(p[i] + Vector3(0, 0.5, 0), 1.35 * size, hit, Quirk.OWN if i < cars else Oddments.OWN, 5.0)
	if _wait <= 0.0 and p.size() > 6 and run.quirk.id == "toot":
		var h: Vector3 = run.hero.pos
		for i: int in range(5, p.size()):
			if absf(p[i].y - h.y) < 3.0 and Vector2(p[i].x - h.x, p[i].z - h.z).length() < 1.9:
				_wait = 1.0
				var line: PackedVector3Array = p.slice(0, i + 1)
				line.append(h)
				run.quirk.ring_closed(line)
				break


func draw(delta: float) -> void:
	var p: PackedVector3Array = places()
	while _nodes.size() < p.size():
		var mi: MeshInstance3D = World.single("wagon", 0.0)
		(mi.material_override as ShaderMaterial).set_shader_parameter("air_pose", 1.0)
		add_child(mi)
		mi.scale = Vector3.ONE * 0.01
		_nodes.append(mi)
	while _nodes.size() > p.size():
		(_nodes.pop_back() as Node).queue_free()
	for i: int in p.size():
		var small: float = 0.92 if i < cars else 0.62
		var ahead: Vector3 = (trail[maxi(0, int((i + 1) * GAP / DOT) - 3)] - p[i])
		var goal: Vector3 = p[i]
		var n: MeshInstance3D = _nodes[i]
		n.position = n.position.lerp(goal, 1.0 - exp(- delta * 26.0)) if n.position.distance_to(goal) < 6.0 else goal
		var s: float = lerpf(n.scale.x, small, 1.0 - exp(- delta * 9.0))
		if ahead.length() > 0.05:
			n.basis = Basis.looking_at(- ahead.normalized(), Vector3.UP) if absf(ahead.normalized().y) < 0.95 else n.basis.orthonormalized()
		else:
			n.basis = n.basis.orthonormalized()
		n.basis = n.basis.scaled(Vector3.ONE * s)
		n.visible = i < cars + 3


func gather() -> void:
	trail.clear()
