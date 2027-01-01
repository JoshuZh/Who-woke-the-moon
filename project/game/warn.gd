extends RefCounted
# Fair-death signals (X-1, X-2). No class_name: the dev build cannot add one to the global class cache, so users preload it as Warn. Dust mounds over burrowers near you, the fuse rings of exploders,
# the creation sound of a boss mark, and the wedges the HUD draws at the screen edge for a hit or a mark you cannot see.
# Burrowers pop from below with no event of their own, and their height does not rise before a pop
# (W's check night: 36 of 151 pops), so the cue is where they are: a dashed ring within 8.5 m, filled within 3 m.
# A ring covers every burrower within 1.4 m of the one it sits on, so six rings cover a crowd under your feet.



const DUST: Color = Color(0.85, 0.78, 0.66, 0.55)
const CLOSE_FILL: Color = Color(Options.CAUTION, 0.42)
const FUSE: Color = Color(Options.DANGER, 0.6)
const HIT: Color = Color(Options.DANGER, 0.7)
const MARK: Color = Color(Options.CAUTION, 0.8)
const REACH: float = 8.5
const CLOSE: float = 3.0
const COVER: float = 1.4
const MOST: int = 6
const EVERY: float = 0.15
const LUNGE: float = 0.35
const REACT: float = 0.35
const BLUE: Color = Color(0.18, 0.55, 1.0)
const INK: Color = Color(0.08, 0.05, 0.16, 0.8)
const INK_OUT: float = 1.045
const INK_IN: float = 0.955
static var _slowest: float = 0.0


# Danger colours never fade with "Softer lights" (XAG 103). Red-green help turns hit and fuse cues blue; burrow rings follow the ground:
# dark ink on light sand, where the old sand-coloured ring had almost no contrast (T8, deut.py).
static func dust_col(r: Run, fill: bool) -> Color:
	var cvd: int = int(Options.values.get("cvd", 0))
	if cvd == 1:
		return Color(BLUE, 0.55 if fill else 0.85)
	if cvd == 2:
		return Color(1.0, 0.25, 0.10, 0.55 if fill else 0.85)
	var g: Color = Db.STAGES[clampi(r.stage_i, 0, Db.STAGES.size() - 1)]["grass"][1]
	if g.get_luminance() > 0.55:
		return Color(0.22, 0.10, 0.30, 0.5 if fill else 0.8)
	return Color(CLOSE_FILL, CLOSE_FILL.a) if fill else DUST


static func hit_col() -> Color:
	return BLUE if int(Options.values.get("cvd", 0)) == 1 else HIT


static func fuse_col() -> Color:
	return Color(BLUE, FUSE.a) if int(Options.values.get("cvd", 0)) == 1 else FUSE

var run: Run
var horde: Horde
var _types: PackedInt32Array = []
var _every: Dictionary = {}
var _tick: float = 0.0
var _ids: Dictionary = {}
var _shown: Array[int] = []
var _since: Dictionary = {}
var _seen_at: Dictionary = {}
var _puff: Dictionary = {}
var _noted: Dictionary = {}
var _hiss: float = -9.0
var _rings: Array[MeshInstance3D] = []
var _fills: Array[MeshInstance3D] = []
var _inks: Array[MeshInstance3D] = []
var _fuses: Array = []
var _hits: Array = []
var _marks: Array = []
var _scan: float = 0.0
var _wedged: Dictionary = {}
var _recent: Array = []

var burrow_threats: int = 0
var burrow_hits: int = 0
var burrow_hits_with_mound: int = 0
var burrow_hits_early: int = 0
var mounds_max: int = 0
var fuse_rings: int = 0
var wedges_hit: int = 0
var wedges_mark: int = 0
var lunges: int = 0
var mark_sounds: int = 0
var _log: bool = OS.get_cmdline_user_args().has("--warnlog")
var _log_t: float = 0.0
var _wedge_src: Dictionary = {}


func _init(r: Run) -> void:
	run = r
	horde = r.horde
	for k: int in Db.FOES.size():
		if Db.FOES[k]["move"] == Db.Mv.BURROW:
			_types.append(k)
			_every[k] = float(Db.FOES[k].get("every", 2.2))


func step(dt: float) -> void:
	if run.hero == null:
		return
	if _rings.is_empty() and run.world != null:
		_nodes()
	_tick += dt
	if _tick >= EVERY:
		_tick = 0.0
		_pick()
	_show()
	_fused()
	_scan -= dt
	if _scan <= 0.0:
		_scan = 0.1
		_look()
	_hits = _hits.filter(func(w: Dictionary) -> bool: return float(w["until"]) > run.time)
	if _log:
		_log_t -= dt
		if _log_t <= 0.0:
			_log_t = 15.0
			print("WARN_COUNTS t=%.1f boss=%s grace=%.2f %s" % [run.time, run.boss != null, run.boss.grace_left() if run.boss != null else 0.0, JSON.stringify(counts()) + " wedge_src=" + JSON.stringify(_wedge_src)])


func _nodes() -> void:
	for k: int in MOST:
		for kind: int in [5, 3]:
			var mi: = MeshInstance3D.new()
			mi.mesh = Fx.disc()
			mi.material_override = Fx.flat_material(run.world, kind)
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visible = false
			run.add_child(mi)
			(_rings if kind == 5 else _fills).append(mi)
			if kind == 5:
				(mi.material_override as ShaderMaterial).render_priority = 1
		for _k2: int in 2:
			var ink: = MeshInstance3D.new()
			ink.mesh = Fx.disc()
			ink.material_override = Fx.flat_material(run.world, 5)
			(ink.material_override as ShaderMaterial).set_shader_parameter("tint", INK)
			ink.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			ink.visible = false
			run.add_child(ink)
			_inks.append(ink)


func _burrowers() -> Dictionary:
	var out: Dictionary = {}
	for t: int in _types:
		var b: PackedInt32Array = horde.band(t, t)
		for k: int in range(0, b.size() - 1, 2):
			out[b[k]] = b[k + 1]
	if out.is_empty() and run.has_method("burrowers"):
		var map: Dictionary = run.get("_kind_of") if run.get("_kind_of") is Dictionary else {}
		for id: int in run.call("burrowers"):
			out[id] = int(map.get(id, _types[0] if not _types.is_empty() else 0))
	return out


func _flat(p: Vector3) -> float:
	return Vector2(p.x - run.hero.pos.x, p.z - run.hero.pos.z).length()


func _pick() -> void:
	_ids = _burrowers() if run.hero.alive else {}
	var near: Array = []
	for id: int in _ids:
		if not horde.foe_alive(id):
			continue
		var p: Vector3 = horde.foe_pos(id)
		var d: float = _flat(p)
		if d <= REACH:
			near.append([d, id, p])
	near.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var now: Array[int] = []
	var at: Array[Vector3] = []
	for e: Array in near:
		var id: int = e[1]
		var p: Vector3 = e[2]
		var under: bool = at.any(func(q: Vector3) -> bool: return Vector2(q.x - p.x, q.z - p.z).length() <= COVER)
		if not under:
			if now.size() >= MOST:
				continue
			now.append(id)
			at.append(p)
		if run.time - float(_seen_at.get(id, -9.0)) > 1.0:
			_since[id] = run.time
		_seen_at[id] = run.time
		if run.time >= float(_noted.get(id, 0.0)):
			_noted[id] = run.time + float(_every.get(_ids[id], 2.2))
			burrow_threats += 1
			run.note_threat({"shape": "disc", "p": p, "r": 1.6, "fire": run.time + 0.6, "until": run.time + 0.8, "hurts": 1.0, "kind": 0, "src": "burrow"})
	for id: int in now:
		var p: Vector3 = horde.foe_pos(id)
		if not _shown.has(id) and run.time - _hiss >= 0.5:
			_hiss = run.time
			Sfx.busy("whoosh", 0.5, -14.0, p)
		if run.time >= float(_puff.get(id, 0.0)):
			_puff[id] = run.time + 0.3
			horde.burst(Vector3(p.x, horde.ground(p.x, p.z) + 0.1, p.z), 0, 3, 2.0, Color(0.85, 0.78, 0.66, 0.7), 0.25, 0.3)
	_shown = now
	mounds_max = maxi(mounds_max, _shown.size())
	if _seen_at.size() > 64:
		for id: int in _seen_at.keys():
			if run.time - float(_seen_at[id]) > 4.0:
				_seen_at.erase(id)
				_since.erase(id)
				_puff.erase(id)
				_noted.erase(id)


func _show() -> void:
	if _rings.is_empty():
		return
	var edge: Color = dust_col(run, false)
	var inside: Color = dust_col(run, true)
	var inked: bool = edge.get_luminance() > 0.35
	for k: int in MOST:
		var ring: MeshInstance3D = _rings[k]
		var fill: MeshInstance3D = _fills[k]
		var id: int = _shown[k] if k < _shown.size() else -1
		if id < 0 or not horde.foe_alive(id):
			ring.visible = false
			fill.visible = false
			_inks[k * 2].visible = false
			_inks[k * 2 + 1].visible = false
			continue
		var p: Vector3 = horde.foe_pos(id)
		var at: = Vector3(p.x, horde.ground(p.x, p.z), p.z)
		var close: bool = _flat(p) <= CLOSE
		ring.visible = true
		ring.transform = Transform3D(Basis.from_scale(Vector3(1.4, 1, 1.4)), at)
		(ring.material_override as ShaderMaterial).set_shader_parameter("tint", edge)
		for j: int in 2:
			var ink: MeshInstance3D = _inks[k * 2 + j]
			ink.visible = inked
			if inked:
				var sc: float = 1.4 * (INK_OUT if j == 0 else INK_IN)
				ink.transform = Transform3D(Basis.from_scale(Vector3(sc, 1, sc)), at)
		fill.visible = close
		if close:
			fill.transform = Transform3D(Basis.from_scale(Vector3(1.15, 1, 1.15)), at)
			(fill.material_override as ShaderMaterial).set_shader_parameter("tint", inside)


func fuse(at: Vector3) -> void:
	_fuses.append([at, run.time, 0])


func _fused() -> void:
	if _fuses.is_empty():
		return
	var col: Color = fuse_col()
	for f: Array in _fuses:
		while int(f[2]) < 3 and run.time >= float(f[1]) + 0.3 * int(f[2]):
			f[2] = int(f[2]) + 1
			fuse_rings += 1
			run.fx.ring(f[0], 3.5, col, 0.3, false, true)
	_fuses = _fuses.filter(func(f: Array) -> bool: return int(f[2]) < 3)


func hit_from(from: Vector3, d: float) -> void:
	if run.hero == null:
		return
	if int(run.last_hurt.get("kind", -1)) == 2 and float(run.last_hurt.get("t", -9.0)) >= run.time - 0.001:
		_burrow_hit(from)
	if d < 0.10 * run.hero.stat("hp") or _flat(from) < 1.0 or not _hidden(from):
		return
	wedges_hit += 1
	_hits.append({"hit": true, "p": from, "until": run.time + 0.6})
	while _hits.size() > 3:
		_hits.pop_front()


func _burrow_hit(from: Vector3) -> void:
	var best: int = -1
	var most: float = 2.5
	for id: int in _ids:
		if horde.foe_alive(id):
			var p: Vector3 = horde.foe_pos(id)
			var d: float = Vector2(p.x - from.x, p.z - from.z).length()
			if d <= most:
				most = d
				best = id
	if best < 0:
		return
	burrow_hits += 1
	if run.time - float(_seen_at.get(best, -9.0)) <= 1.0:
		burrow_hits_with_mound += 1
		if run.time - float(_since.get(best, run.time)) >= 0.4:
			burrow_hits_early += 1
	if _log:
		var p: Vector3 = horde.foe_pos(best)
		var near: int = 0
		for id: int in _ids:
			near += int(horde.foe_alive(id) and _flat(horde.foe_pos(id)) <= REACH)
		print("WARN_BURROW t=%.2f id=%d d_hero=%.2f d_from=%.2f from_hero=%.2f shown=%s seen_ago=%.2f since=%.2f near7=%d speed=%.1f" % [run.time, best, _flat(p), most, _flat(from), _shown.has(best), run.time - float(_seen_at.get(best, -9.0)), run.time - float(_since.get(best, run.time)), near, run.hero.v_flat()])


func _hidden(p: Vector3) -> bool:
	var cam: Camera3D = run.get_viewport().get_camera_3d() if run.is_inside_tree() else null
	if cam == null:
		return false
	var at: Vector3 = p + Vector3(0, 0.8, 0)
	if cam.is_position_behind(at):
		return true
	return not run.get_viewport().get_visible_rect().grow(-24.0).has_point(cam.unproject_position(at))


func _where(t: Dictionary) -> Vector3:
	var p: Vector3 = t["p"]
	if t["shape"] == "sweep":
		p += (t["v"] as Vector3) * clampf(run.time - float(t["fire"]), 0.0, float(t["until"]) - float(t["fire"]))
	return p if t["shape"] == "lane" else Vector3(p.x, horde.ground(p.x, p.z), p.z)


func _look() -> void:
	var now: Array = []
	if run.hero.alive:
		for t: Dictionary in run.threats:
			if float(t["hurts"]) <= 0.0 or t["shape"] not in ["disc", "sweep", "lane"] or str(t["src"]) == "burrow":
				continue
			var left: float = float(t["fire"]) - run.time
			if left <= 0.0 or left > 1.0:
				continue
			var p: Vector3 = _where(t)
			var d: float = _flat(p)
			if d > 10.0 + (0.0 if t["shape"] == "lane" else float(t["r"])) or not run.threat_inside(t, run.hero.pos, float(t["fire"]), 1.0) or not _hidden(p):
				continue
			now.append([d, t, p])
	now.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	_marks = []
	for e: Array in now.slice(0, 3):
		var t: Dictionary = e[1]
		if not _wedged.has(t["id"]):
			_wedged[t["id"]] = true
			var yaw: float = atan2(float(e[2].x) - run.hero.pos.x, float(e[2].z) - run.hero.pos.z)
			if not _recent.any(func(r: Array) -> bool: return run.time - float(r[0]) < 0.6 and absf(angle_difference(float(r[1]), yaw)) < 0.45):
				wedges_mark += 1
			_recent.append([run.time, yaw])
			_recent = _recent.filter(func(r: Array) -> bool: return run.time - float(r[0]) < 0.6)
			if _log:
				var k: String = str(t["src"]).get_slice("/", 0) + "|" + str(t["shape"])
				_wedge_src[k] = int(_wedge_src.get(k, 0)) + 1
		_marks.append({"hit": false, "p": e[2], "until": float(t["fire"])})
	if _wedged.size() > 200:
		_wedged.clear()


func wedges() -> Array:
	return _hits + _marks


static func slowest() -> float:
	if _slowest <= 0.0:
		_slowest = 99.0
		for h: Dictionary in Db.HEROES:
			_slowest = minf(_slowest, float(Db.BASE["speed"]) + float((h["stats"] as Dictionary).get("speed", 0.0)))
	return _slowest


static func mark_sound(p: Vector3, r: float) -> void:
	if Sfx.me == null:
		return
	if Sfx.me.has_method("mark_at"):
		Sfx.me.call("mark_at", p, r)
		return
	var db: float = -10.0
	var cam: Camera3D = Sfx.me.get_viewport().get_camera_3d() if Sfx.me.is_inside_tree() else null
	if cam != null and (- cam.global_basis.z).dot(p - cam.global_position) < 0.0:
		db += 3.0
	Sfx.busy("whoosh", lerpf(1.4, 0.8, clampf(r / 8.0, 0.0, 1.0)), db, p)


func counts() -> Dictionary:
	return {"burrow_threats": burrow_threats, "burrow_hits": burrow_hits, "burrow_hits_with_mound": burrow_hits_with_mound, "burrow_hits_early": burrow_hits_early, "mounds_max": mounds_max, "fuse_rings": fuse_rings, "wedges_hit": wedges_hit, "wedges_mark": wedges_mark, "lunges": lunges, "mark_sounds": mark_sounds}
