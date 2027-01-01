class_name Tortoise
extends RefCounted


const SOFT: float = 0.75
const TOUCH: float = 0.48
const INSIDE: float = 0.66
const FLUFF_MOST: int = 40
const NEAR: float = 1.55

var run: Run
var horde: Horde
var hero: Hero
var fluff: float = 0.0
var _tick: float = 0.0
var _heap: int = 0
var _way: = Vector3.FORWARD
var _near: Dictionary = {}
var _was: = Vector3.INF
var _stuck: float = 0.0
var _said: bool = false
var _spin: float = 0.0
var _peek: MeshInstance3D


func _init(r: Run) -> void:
	run = r
	horde = r.horde
	hero = r.hero



func taken(d: float, kind: int) -> float:
	return d * (TOUCH if kind in [0, 1, 3] else 1.0) * (INSIDE if hero.act in ["tuck", "tuck2"] else 1.0)



func bump() -> float:
	return (6.0 + 0.045 * run.stat["hp"] + 0.16 * maxf(0.0, run.stat["armor"])) * run.skill_power() * maxf(1.0, run.foe_dmg())


func step(dt: float) -> void:
	_tick -= dt
	if _tick > 0.0 or not hero.alive or hero.arriving > 0.0 or not hero.act.is_empty() or hero.v_flat() < 2.0:
		return
	_tick = 0.16
	var ahead: Vector3 = Vector3(hero.vel.x, 0, hero.vel.z).normalized()
	var n: int = horde.area(hero.pos + ahead * 0.6 + Vector3(0, 0.6, 0), NEAR * run.stat["size"], bump(), Quirk.OWN, 9.0)
	if n == 0:
		return
	fluff = minf(FLUFF_MOST, fluff + mini(n, 4))
	horde.burst(hero.pos + ahead * 1.2 + Vector3(0, 0.8, 0), 0, 2, 3.0, Color(1, 0.98, 0.95, 0.85), 0.45, 0.4)
	Sfx.busy("pop", randf_range(0.55, 0.7), -10.0)
	if fluff >= FLUFF_MOST:
		_plump()



func _plump() -> void:
	fluff = 0.0
	var r: float = 6.5 * run.stat["size"]
	horde.area(hero.pos, r, bump() * 3.0, Quirk.OWN, 20.0)
	horde.toss(hero.pos, r * 0.7, 6.0)
	hero.heal(run.stat["hp"] * 0.06)
	run.fx.ring(hero.pos, r, Color("ffe2a0"), 0.5)
	horde.burst(hero.pos + Vector3(0, 1.0, 0), 0, 24, 9.0, Color(1, 0.98, 0.94, 0.95), 0.5, 0.9)
	Sfx.play("slam", 1.5, -4.0)
	run.heard.emit("plump", 1)
	if not _said:
		_said = true
		run.say("Poof! Walk into them, and the quilt fills up again")



func first() -> void:
	hero.act = "tuck"
	hero.skill_on = 2.4 * minf(1.6, run.stat["dur"])
	_heap = 0
	_way = Vector3(hero.look.x, 0, hero.look.z).normalized()
	_near.clear()
	_was = Vector3.INF
	_stuck = 0.0
	hero.vel.y = maxf(hero.vel.y, 4.0)
	Sfx.play("roll", 1.3, 0.0)
	Sfx.play("whoosh", 1.2, -2.0)



func second() -> void:
	hero.act = "tuck2"
	hero.skill_on = 2.5
	run.fx.ring(hero.pos, 8.0 * run.stat["size"], Color("9fd8ff"), 0.6)
	Sfx.play("pop", 0.5, 0.0)
	Sfx.play("hover", 1.4, 0.0)



func fly(dt: float, flat: Vector3, to: Vector3) -> Vector3:
	var fast: float = minf(36.0, 24.0 + 0.5 * _heap)
	if _was != Vector3.INF:
		var gone: Vector3 = hero.pos - _was
		gone.y = 0.0
		_stuck = _stuck + dt if gone.length() < fast * dt * 0.35 else 0.0
		if _stuck > 0.05:
			_stuck = 0.0
			var side: Vector3 = gone.normalized() if gone.length() > 0.01 else Vector3.ZERO
			_way = (side - _way).normalized().rotated(Vector3.UP, run.rng.randf_range(-0.5, 0.5))
			_clack(hero.pos + Vector3(0, 0.7, 0), false)
	_was = hero.pos
	if to.length() > 0.1:
		_way = _way.slerp(to.normalized(), minf(1.0, dt * 2.6)).normalized() if _way.dot(to.normalized()) > -0.98 else _way.rotated(Vector3.UP, dt * 3.0)
	return flat.move_toward(_way * fast, dt * 400.0)



func _next(from: Vector3) -> void:
	var best: float = 1000000000.0
	var to: = Vector3.ZERO
	for id: int in horde.nearest_n(from, 16.0, 40):
		if _near.has(id):
			continue
		var d: Vector3 = horde.foe_pos(id) - from
		d.y = 0.0
		var far: float = d.length()
		if far < 1.0:
			continue
		var cost: float = far - 4.0 * (d / far).dot(_way)
		if cost < best:
			best = cost
			to = d / far
	_way = to if to != Vector3.ZERO else (- _way).rotated(Vector3.UP, run.rng.randf_range(-0.7, 0.7))



func _clack(at: Vector3, hit: bool) -> void:
	run.fx.ring(Vector3(at.x, at.y - 0.6, at.z), 2.6 * run.stat["size"], Color("6ab8ff"), 0.28)
	horde.burst(at, 2 if hit else 0, 7, 8.0, Color("bfe4ff"), 0.28, 0.4)
	Sfx.climb("knock", _heap)
	run.shake(0.1)


func tick(act: String, dt: float) -> void:
	var size: float = run.stat["size"]
	match act:
		"tuck":
			for id: int in _near.keys():
				_near[id] -= dt
				if _near[id] <= 0.0:
					_near.erase(id)
			var mid: Vector3 = hero.pos + Vector3(0, 0.6, 0)
			var hit: bool = false
			if hero.skill_on > 0.0:
				for id: int in horde.nearest_n(mid, 2.1 * size, 8):
					if not _near.has(id):
						_near[id] = 0.5
						hit = true
			if hit:
				_heap += 1
				horde.area(mid, 2.5 * size, bump() * (1.5 + 0.07 * mini(_heap, 30)), Quirk.OWN, 14.0)
				_next(hero.pos)
				_clack(mid, true)
				if hero.grounded:
					hero.vel.y = 3.4
					hero.grounded = false
			elif hero._slide_hit <= 0.0:
				hero._slide_hit = 0.05
				horde.burst(hero.pos + Vector3(0, 0.3, 0), 0, 1, 1.5, Color(0.55, 0.78, 1.0, 0.75), 0.55, 0.35)
			if hero.skill_on <= 0.0:
				var r: float = (4.5 + 0.06 * mini(_heap, 30)) * size
				horde.area(hero.pos, r, bump() * (2.0 + 0.08 * mini(_heap, 30)), Quirk.OWN, 18.0)
				horde.toss(hero.pos, r, 7.0)
				run.fx.ring(hero.pos, r, Color("6ab8ff"), 0.45)
				run.shake(0.3)
				run.heard.emit("heap", _heap)
				Sfx.play("slam", 1.0, -2.0)
		"tuck2":
			horde.pull(hero.pos, 8.0 * size, 16.0 * dt)
			hero.hp = minf(run.stat["hp"], hero.hp + run.stat["hp"] * 0.02 * dt)
			if hero._slide_hit <= 0.0 and hero.skill_on > 0.0:
				hero._slide_hit = 0.12
				var back: int = horde.clear_bolts(hero.pos + Vector3(0, 0.8, 0), 3.2 * size)
				for k: int in mini(back, 6):
					_home(k)
			if hero.skill_on <= 0.0:
				var r: float = 6.5 * size
				horde.area(hero.pos, r, bump() * 3.0, Quirk.OWN, 24.0)
				horde.toss(hero.pos, r * 0.8, 8.0)
				run.fx.ring(hero.pos, r, Color("9fd8ff"), 0.55)
				horde.burst(hero.pos + Vector3(0, 0.8, 0), 0, 20, 10.0, Color(1, 1, 1, 0.9), 0.5, 0.7)
				run.shake(0.3)
				Sfx.play("boing", 0.7, 0.0)
				Sfx.play("slam", 1.2, -4.0)


func _home(k: int) -> void:
	var from: Vector3 = hero.pos + Vector3(0, 0.9, 0)
	var ids: PackedInt32Array = horde.nearest_n(from, 24.0, 12)
	if ids.is_empty():
		return
	var to: Vector3 = (horde.foe_pos(ids[k % ids.size()]) - from).normalized()
	horde.fire(from, to * 28.0, {"r": 0.4, "dmg": bump() * 1.6, "life": 1.2, "flags": Arsenal.H["HOMING"], "kind": 0, "weapon": Quirk.OWN, "knock": 6.0})
	Sfx.busy("pop", 1.6, -8.0)



func draw(_delta: float) -> void:
	var loose: bool = hero.act == "tuck"
	var in_: bool = (loose or hero.act == "tuck2") and hero.alive
	if _peek == null:
		if not in_:
			return
		_peek = World.single("tuckshell", 0.0)
		hero.add_child(_peek)
	_peek.visible = in_
	if in_:
		var t: float = run.time
		(_peek.material_override as ShaderMaterial).set_shader_parameter("tint", Color(0.62, 0.86, 1.45) if loose else Color.WHITE)
		if loose:
			_spin += _delta * 26.0
			_peek.basis = Basis(Vector3.UP.cross(_way).normalized(), 0.16) * Basis(Vector3.UP, _spin) * Basis.from_scale(Vector3(1.08, 0.94, 1.08) * 1.45)
			return
		_peek.basis = Basis(Vector3.UP, hero.yaw + 0.1 * sin(t * 17.0)) * Basis(Vector3.BACK, 0.07 * sin(t * 23.0)) * Basis.from_scale(Vector3(1.0, 1.0 + 0.05 * sin(t * 9.0), 1.0) * 1.45)


func gauge() -> Array:
	return [fluff / FLUFF_MOST, Color("9fd8ff"), "Quilt: %d%%" % roundi(fluff / FLUFF_MOST * 100.0)]
