class_name Fx
extends Node3D


const POOL: int = 26

var world: World
var _flats: Array[MeshInstance3D] = []
var _beams: Array[MeshInstance3D] = []
var sharing: bool = false
var _shared: Array = []
var _live: Array = []
static var _disc: ArrayMesh
static var _ribbon: ArrayMesh
static var _wedge: ArrayMesh


static func disc() -> ArrayMesh:
	if _disc == null:
		var st: = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var seg: int = 40
		var rad: PackedFloat32Array = [0.0, 0.12, 0.25, 0.38, 0.5, 0.62, 0.74, 0.86, 1.0]
		for r: int in rad.size() - 1:
			for k: int in seg:
				var a: Array[Vector3] = []
				for c: Vector2 in [Vector2(rad[r], k), Vector2(rad[r + 1], k), Vector2(rad[r + 1], k + 1), Vector2(rad[r], k + 1)]:
					a.append(Vector3(sin(TAU * c.y / seg), 0, cos(TAU * c.y / seg)) * c.x)
				for i: int in [0, 1, 2, 0, 2, 3]:
					st.add_vertex(a[i])
		_disc = st.commit()
		_disc.custom_aabb = AABB(Vector3(-1, -3, -1), Vector3(2, 6, 2))
	return _disc



static func wedge() -> ArrayMesh:
	if _wedge == null:
		var st: = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for r: int in 28:
			for k: int in 14:
				var a: Array[Vector3] = []
				for c: Vector2 in [Vector2(r, k), Vector2(r + 1, k), Vector2(r + 1, k + 1), Vector2(r, k + 1)]:
					var w: float = (c.y / 14.0 - 0.5) * 0.8
					a.append(Vector3(sin(w), 0, cos(w)) * c.x / 28.0)
				for i: int in [0, 1, 2, 0, 2, 3]:
					st.add_vertex(a[i])
		_wedge = st.commit()
		_wedge.custom_aabb = AABB(Vector3(-1, -3, -1), Vector3(2, 6, 2))
	return _wedge


static func ribbon() -> ArrayMesh:
	if _ribbon == null:
		var st: = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for k: int in 8:
			for v: Array in [[-0.5, 0], [0.5, 0], [0.5, 1], [-0.5, 0], [0.5, 1], [-0.5, 1]]:
				st.set_uv(Vector2(v[0] + 0.5, (k + v[1]) / 8.0))
				st.add_vertex(Vector3(v[0], 0, (k + v[1]) / 8.0))
		_ribbon = st.commit()
		_ribbon.custom_aabb = AABB(Vector3(-1, -1, 0), Vector3(2, 2, 1))
	return _ribbon


var _age: float = 0.0


func setup(w: World) -> void:
	world = w
	for k: int in POOL:
		_flats.append(_node(disc(), flat_material(w, 1)))
		var m: = ShaderMaterial.new()
		m.shader = preload("res://art/bolt.gdshader")
		_beams.append(_node(ribbon(), m))


static func flat_material(w: World, kind: int) -> ShaderMaterial:
	var m: = ShaderMaterial.new()
	m.shader = preload("res://art/flat.gdshader")
	m.set_shader_parameter("kind", kind)
	m.set_shader_parameter("heights", w.heights)
	m.set_shader_parameter("field", Vector3(1.0 / (World.N * World.CELL), World.ORG - World.CELL * 0.5, 0.14))
	_tune(m)
	_made.append(weakref(m))
	return m


static var _made: Array[WeakRef] = []


static func _tune(m: ShaderMaterial) -> void:
	var s: Color = Options.safe_col()
	m.set_shader_parameter("safe", Vector4(s.r, s.g, s.b, 1.0))
	m.set_shader_parameter("calm", 1.0 if Options.get_value("calm") else 0.0)


static func tune_flats() -> void:
	var live: Array[WeakRef] = []
	for r: WeakRef in _made:
		var m: ShaderMaterial = r.get_ref()
		if m == null:
			continue
		live.append(r)
		_tune(m)
		if m.next_pass is ShaderMaterial:
			_tune(m.next_pass)
	_made = live


func _node(mesh: Mesh, m: Material) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visible = false
	add_child(mi)
	return mi


func _take(from: Array[MeshInstance3D], life: float) -> MeshInstance3D:
	var mi: MeshInstance3D = from.pop_front()
	from.append(mi)
	for l: Array in _live:
		if l[0] == mi:
			_live.erase(l)
			break
	_live.append([mi, 0.0, life])
	mi.visible = true
	(mi.material_override as ShaderMaterial).set_shader_parameter("t", 0.0)
	return mi




var _heat: float = 0.0
var _last: Dictionary = {}

func _calm(what: String, c: Color, gap: float) -> Color:
	if world == null or c.a <= 0.0:
		return c
	var now: float = _age
	if now - float(_last.get(what, -9.0)) < gap:
		return Color(c, 0.0)
	_last[what] = now
	_heat += 1.0
	return Color(c.lerp(Color("e6def2"), 0.18), c.a * 0.8 / (1.0 + 0.45 * maxf(0.0, _heat - 1.5)))


# "Softer lights" halves wide rings, but never a warning: a cue passed by the caller, or any strong red-orange ring (boss telegraphs use their blood colour).
func ring(at: Vector3, r: float, c: Color, life: float = 0.4, on_ground: bool = true, cue: bool = false) -> void:
	if sharing and _shared.size() < 5:
		_shared.append([at, r, c, life])
	var warns: bool = cue or c.s > 0.45 and (c.h < 0.11 or c.h > 0.93)
	c = _calm("ring%d %s" % [int(r), c.to_html(false)], c, 0.28)
	if r > 6.0 and Options.get_value("calm") and not warns:
		c.a *= 0.5
	if c.a > 0.03:
		_flat(1, at, r, c, life, 0.0, -1.0, on_ground)


func take_shared() -> Array:
	var a: Array = _shared
	_shared = []
	return a


func cone(at: Vector3, dir: Vector3, r: float, cosine: float, c: Color, life: float = 0.35) -> void:
	c = _calm("cone%d" % int(rad_to_deg(atan2(dir.x, dir.z)) / 40.0), c, 0.22)
	if c.a > 0.03:
		_flat(2, at + Vector3(0, 0.4, 0), r, c, life, atan2(dir.x, dir.z), cosine, true)



func lane(at: Vector3, yaw: float, length_: float, width: float, secs: float, rows: int = 1, hole: int = -1) -> MeshInstance3D:
	var mi: MeshInstance3D = _take(_flats, secs)
	aim_lane(mi, at, yaw, length_, width)
	var m: ShaderMaterial = mi.material_override
	m.set_shader_parameter("kind", 8)
	m.set_shader_parameter("cosine", rows + (hole + 1) * 0.01)
	m.set_shader_parameter("conform", 1.0)
	return mi



func aim_lane(mi: MeshInstance3D, at: Vector3, yaw: float, length_: float, width: float) -> void:
	mi.transform = Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(maxf(0.7, width * 0.5), 1, length_ * 0.5)), at + Vector3(sin(yaw), 0, cos(yaw)) * length_ * 0.5)


func _flat(kind: int, at: Vector3, r: float, c: Color, life: float, yaw: float, cosine: float, on_ground: bool) -> void:
	var mi: MeshInstance3D = _take(_flats, life)
	mi.transform = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(r, 1, r)), at)
	var m: ShaderMaterial = mi.material_override
	m.set_shader_parameter("kind", kind)
	m.set_shader_parameter("tint", c)
	m.set_shader_parameter("cosine", cosine)
	m.set_shader_parameter("conform", 1.0 if on_ground else 0.0)


func beam(a: Vector3, b: Vector3, width: float, c: Color, life: float = 0.2, jag: bool = false) -> void:
	if a.distance_to(b) < 0.05:
		return
	var mi: MeshInstance3D = _take(_beams, life)
	stretch(mi, a, b)
	var m: ShaderMaterial = mi.material_override
	m.set_shader_parameter("tint", c)
	m.set_shader_parameter("width", width)
	m.set_shader_parameter("jag", jag)


static func stretch(mi: Node3D, a: Vector3, b: Vector3) -> void:
	var z: Vector3 = b - a
	var x: Vector3 = Vector3.UP.cross(z)
	x = Vector3.RIGHT if x.length() < 0.001 else x.normalized()
	mi.transform = Transform3D(Basis(x, z.cross(x).normalized(), z), a)


func path(p: PackedVector3Array, c: Color, width: float = 0.45) -> void:
	for i: int in p.size() - 1:
		beam(p[i], p[i + 1], width, c, 0.22, true)


func _process(delta: float) -> void:
	_age += delta
	_heat = maxf(0.0, _heat - delta * (1.2 + _heat * 1.1))
	for i: int in range(_live.size() - 1, -1, -1):
		var l: Array = _live[i]
		l[1] += delta
		if l[1] >= l[2]:
			(l[0] as Node3D).visible = false
			_live.remove_at(i)
		else:
			((l[0] as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("t", l[1] / l[2])


static var _burr: ArrayMesh

static func burr() -> ArrayMesh:
	if _burr != null:
		return _burr
	var g: float = (1.0 + sqrt(5.0)) * 0.5
	var p: Array[Vector3] = []
	for a: float in [-1.0, 1.0]:
		for b: float in [- g, g]:
			p.append_array([Vector3(0, a, b).normalized(), Vector3(a, b, 0).normalized(), Vector3(b, 0, a).normalized()])
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for hull: float in [1.0, 0.0]:
		for i: int in 12:
			for j: int in range(i + 1, 12):
				for k: int in range(j + 1, 12):
					if p[i].distance_to(p[j]) > 1.1 or p[j].distance_to(p[k]) > 1.1 or p[i].distance_to(p[k]) > 1.1:
						continue
					var tip: Vector3 = (p[i] + p[j] + p[k]).normalized() * 1.14
					for e: Array in [[p[i], p[j]], [p[j], p[k]], [p[k], p[i]]]:
						var t: Array[Vector3] = [e[0] * 0.68, e[1] * 0.68, tip]
						if (t[1] - t[0]).cross(t[2] - t[0]).dot(t[0] + t[1] + t[2]) > 0.0:
							t = [t[1], t[0], t[2]]
						if hull > 0.5:
							t = [t[1], t[0], t[2]]
						for v: Vector3 in t:
							st.set_uv2(Vector2(hull, 0))
							st.set_normal(v.normalized())
							st.add_vertex(v)
	_burr = st.commit()
	return _burr
