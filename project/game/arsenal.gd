class_name Arsenal
extends Node3D


const H: Dictionary = {"HOMING": 1, "BOUNCE": 2, "RICOCHET": 4, "RETURN": 8, "BLAST": 16, "ROLL": 32, "PUDDLE": 64, "ORBIT": 256}

const SHOTS: PackedStringArray = ["needle", "cracker", "bubble", "cymbal", "banana", "marble", "spoon", "steam", "bubble", "star", "i_t_knight", "i_t_raccoon", "i_dart", "i_stringmoon", "i_lantern", "coin", "pillow", "cork", "mitt", "wagon", "yolk", "lava", "i_yoyo", "i_nightbus", "i_paperplane"]

var run: Run
var horde: Horde
var slots: Array[Dictionary] = []
var _queue: Array = []
var _beams: Array[MeshInstance3D] = []
var _ball: MeshInstance3D
var _spin: float = 0.0
var _tick: float = 0.0
var _swing_side: float = 1.0


func setup(r: Run) -> void:
	run = r
	horde = r.horde
	_ball = World.single("disco")
	_ball.visible = false
	add_child(_ball)


func add(id: String, level: int = 1) -> void:
	var d: Dictionary = Db.weapon(id)
	var s: Dictionary = {}
	for k: String in ["dmg", "cd", "count", "size", "life", "pierce"]:
		s[k] = float(d.get(k, 0.0))
	for k: int in range(1, level):
		s["dmg"] *= 1.14
		s["cd"] /= 1.05 if id != "cymbals" else 1.0
	slots.append({"id": id, "def": d, "level": level, "evo": false, "s": s, "t": 0.3, "n": 0, "knacks": []})



func words(id: String, level: int = 1) -> String:
	var d: Dictionary = Db.weapon(id)
	var hits: float = float(d["dmg"]) * pow(1.14, level - 1) * run.power()
	var many_: int = int(d["count"]) + int(run.stat["count"])
	var far: float = float(d.get("size", 1.0)) * float(run.stat["size"])
	return "%d damage%s, every %s s%s" % [roundi(hits), " x%d" % many_ if many_ > 1 else "", String.num(float(d["cd"]) / float(run.stat["haste"]), 1), ", %d m wide" % roundi(far) if far >= 2.0 else ""]


func find(id: String) -> Dictionary:
	for w: Dictionary in slots:
		if w["id"] == id:
			return w
	return {}


func dealt() -> PackedFloat32Array:
	return horde.damage()



func shares() -> Array:
	var sums: PackedFloat32Array = dealt()
	var all: float = 0.0
	for x: float in sums:
		all += x
	var out: Array = []
	for w: Dictionary in slots:
		var n: float = sums[Db.at(Db.WEAPONS, w["id"])]
		out.append([w["id"], n])
		all -= n
	out.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	if all > 1.0:
		out.append(["rest", all])
	return out





func more(w: Dictionary, k: String, or_: float) -> float:
	return float((run.gifts.get(w["id"], {}) as Dictionary).get(k, or_))



func shoot(p: Vector3, v: Vector3, d: Dictionary) -> void:
	if float(d.get("scale", 1.0)) > 1.7:
		d["scale"] = 1.7 + (float(d["scale"]) - 1.7) * 0.3
	horde.fire(p, v, d)
	if run.pals.twin != null and not (int(d.get("flags", 0)) & (H["ORBIT"] | H["RETURN"])):
		var c: Dictionary = d.duplicate()
		c["dmg"] = float(d["dmg"]) * 0.4 * run.pals.might() / run.power() * run.much("twin")
		c["scale"] = float(d.get("scale", 1.0)) * 0.7
		c["weapon"] = 45
		horde.fire(run.pals.twin_at + (p - run.hero.pos) * 0.62, v, c)



const EVEN: Dictionary = {"honk": 0.9, "torch": 0.45, "bubble": 0.8, "wool": 0.8, "banana": 1.5, "spoon": 1.35, "mitts": 1.5, "mousetrap": 1.2, "cymbals": 1.6, "bass": 1.25, "popgun": 1.8, "disco": 1.2}
const WIDE: Dictionary = {"spoon": 1.35, "mitts": 1.35, "bass": 1.35, "cymbals": 1.3, "disco": 1.2, "mousetrap": 1.15, "popgun": 1.2}




const PART: float = 0.32
const MOST: float = 6.0
var _learn_t: float = 0.0
func _learn(dt: float) -> void:
	_learn_t -= dt
	if _learn_t > 0.0 or slots.size() < 2:
		return
	_learn_t = 1.0
	var sums: PackedFloat32Array = horde.damage()
	var best: float = 0.0
	for w: Dictionary in slots:
		var now: float = sums[Db.at(Db.WEAPONS, w["id"])]
		w["lately"] = float(w.get("lately", 0.0)) * 0.92 + maxf(0.0, now - float(w.get("sum", now)))
		w["sum"] = now
		best = maxf(best, w["lately"])
	if best <= 0.0:
		return
	for w: Dictionary in slots:
		var part: float = float(w["lately"]) / best
		var up: float = 1.04 if int(w.get("fired", 0)) != int(w.get("fired_seen", -1)) else 1.0
		w["fired_seen"] = int(w.get("fired", 0))
		w["taught"] = clampf(float(w.get("taught", 1.0)) * (up if part < PART * 0.8 else 0.96 if part > PART * 1.25 else 1.0), 1.0, MOST)


func dmg(w: Dictionary) -> float:
	return float(w.get("taught", 1.0)) * Knacks.might(w, run) * w["s"]["dmg"] * run.power() * (1.5 + 0.15 * run.star("eye") if w["evo"] else 1.0) * more(w, "dmg", 1.0) * w.get("more", 1.0) * w.get("pack", 1.0) * (float(EVEN.get(w["id"], 1.0)) if w["evo"] else 1.0) * _rule(w)
func size(w: Dictionary) -> float:
	return Knacks.reach(w, run) * w["s"]["size"] * run.stat["size"] * more(w, "size", 1.0) * (float(WIDE.get(w["id"], 1.0)) if w["evo"] else 1.0)
func many(w: Dictionary) -> int:
	var c: float = run.stat["count"]
	var all: int = int(w["s"]["count"]) + int(more(w, "count", 0)) + int(c) + int(run.rng.randf() < c - floorf(c))
	var shown: int = all if all <= FEW else mini(FEW + 3, FEW + ceili((all - FEW) * 0.34))
	w["pack"] = pow(float(all) / maxf(1.0, shown), 0.8)
	return shown



const FEW: int = 3



const SLOWEST: Dictionary = {"honk": 0.6, "bass": 0.7, "spoon": 0.42, "mitts": 0.42, "crackers": 0.65, "wool": 0.6, "kettle": 0.9, "mousetrap": 0.65, "banana": 0.6, "marble": 0.65, "planes": 0.55, "needles": 0.36, "bubble": 0.45, "popgun": 0.22, "disco": 0.5, "cymbals": 0.5}


func step(dt: float) -> void:
	for i: int in range(_queue.size() - 1, -1, -1):
		_queue[i][0] -= dt
		if _queue[i][0] <= 0.0:
			var c: Callable = _queue[i][1]
			_queue.remove_at(i)
			c.call()
	for w: Dictionary in slots:
		w["t"] -= dt
		if w["t"] > 0.0 or not run.hero.alive or run.quirk.gun and not run.quirk.firing:
			continue
		w["swell"] = 3.0 if Knacks.has(w, "giant") and int(w["n"]) % 5 == 4 else 1.0
		if not fire(w):
			w["t"] = 0.12
			continue
		run.hero.puppet.throw()
		if Knacks.has(w, "encore") and int(w["n"]) % 3 == 2:
			later(0.16, fire.bind(w))
		var wait: float = w["s"]["cd"] / (run.stat["haste"] * run.hurry()) * (0.5 if Knacks.has(w, "temper") and run.hero.hp < run.stat["hp"] * 0.5 else 1.0)
		var least: float = SLOWEST.get(w["id"], 0.3)
		w["t"] = maxf(wait, least)
		w["more"] = maxf(1.0, least / wait)
		if w["id"] in ["honk", "spoon", "bass", "wool", "cymbals", "banana", "kettle", "disco"]:
			run.pals.twin_swings(dmg(w))
		w["n"] += 1
		w["fired"] = int(w.get("fired", 0)) + 1
	_learn(dt)
	_dance(dt)
	_shine(dt)
	_snap(dt)
	_brew(dt)



func lift(but: String = "") -> void:
	for w: Dictionary in slots:
		if w["id"] == but:
			continue
		w["level"] += 1
		w["s"]["dmg"] *= 1.18
		w["s"]["cd"] /= 1.05 if w["id"] != "cymbals" else 1.0



func answer(knack: String, n: int) -> void:
	for w: Dictionary in slots:
		if Knacks.has(w, knack):
			for k: int in n:
				later(0.05 + 0.15 * k, fire.bind(w))


func later(t: float, c: Callable) -> void:
	_queue.append([t, c])


func hero_mid() -> Vector3:
	return run.hero.pos + Vector3(0, 0.95, 0)



func aim(reach: float) -> Vector3:
	if run.quirk.gun:
		var w: Vector3 = run.quirk.way()
		w.y = 0.0
		return w.normalized() if w.length() > 0.05 else run.hero.face
	var id: int = horde.nearest(hero_mid(), reach)
	if id < 0:
		return Vector3.ZERO
	var d: Vector3 = horde.foe_pos(id) - hero_mid()
	d.y = 0.0
	return d.normalized() if d.length() > 0.05 else run.hero.face



func ways(reach: float, n: int) -> PackedVector3Array:
	var out: PackedVector3Array = []
	if run.quirk.gun:
		var w: Vector3 = run.quirk.way()
		for i: int in n:
			out.append(w.rotated(Vector3.UP, 0.045 * ceilf(i * 0.5) * (1.0 if i % 2 == 0 else -1.0)))
		return out
	for id: int in horde.nearest_n(hero_mid(), reach, n):
		out.append((horde.foe_pos(id) - hero_mid()).normalized())
	return out



func place(reach: float, i: int) -> Vector3:
	if run.quirk.gun:
		var at: Vector3 = run.quirk.spot(reach + 4.0) + Vector3(sin(i * 2.4), 0, cos(i * 2.4)) * (0.0 if i == 0 else 2.2)
		return at if i > 0 or run.quirk.aim_id < 0 else run.quirk.aim_at
	var id: int = horde.any(run.hero.pos, reach)
	return horde.foe_pos(id) if id >= 0 else Vector3.INF


func fire(w: Dictionary) -> bool:
	return bool(call("_" + str(w["id"]), w, Db.at(Db.WEAPONS, w["id"])))


func _honk(w: Dictionary, k: int) -> bool:
	var r: float = size(w)
	var d: Vector3 = aim(r + 3.0)
	if d == Vector3.ZERO:
		return false
	var n: int = many(w)
	if w["evo"]:
		for i: int in n:
			later(i * 0.13, func() -> void:
				var p: Vector3 = run.hero.pos
				horde.area(p, r * 1.35, dmg(w), k, 9.0)
				run.fx.cone(p, Vector3.FORWARD, r * 1.35, -1.0, Color("ffe08a"), 0.4)
				Sfx.busy("honk", randf_range(0.6, 0.7), -5.0))
		return true
	for i: int in n:
		var turn: float = [0.0, PI, PI * 0.5, - PI * 0.5, PI * 0.25, - PI * 0.25, PI * 0.75, - PI * 0.75][i % 8]
		later(i * 0.07, func() -> void:
			var v: Vector3 = d.rotated(Vector3.UP, turn)
			horde.cone(run.hero.pos, v, r, 0.52, dmg(w), k, 8.0)
			run.fx.cone(run.hero.pos, v, r, 0.52, Color("fff0a8"), 0.36)
			Sfx.busy("honk", randf_range(0.92, 1.1), -8.0))
	return true


func _spoon(w: Dictionary, k: int) -> bool:
	var r: float = size(w)
	var d: Vector3 = aim(r + 1.5)
	if d == Vector3.ZERO:
		return false
	var throw: bool = more(w, "do_throw", 0.0) > 0.0 and int(w["n"]) % 3 == 2
	if throw:
		run.did("pudding")
	for i: int in many(w):
		later(i * 0.16, func() -> void:
			var v: Vector3 = d if i % 2 == 0 else - d
			horde.cone(run.hero.pos, v, r, 0.05, dmg(w), k, 10.0)
			_sweep(v, r, w["evo"])
			Sfx.busy("swing", randf_range(0.9, 1.15), -6.0)
			if w["evo"] or throw and i == 0:
				shoot(hero_mid() + v, v * 26.0 * run.stat["pspeed"], {"r": 1.1, "dmg": dmg(w) * 0.7, "life": 0.9, "pierce": 99, "kind": 6, "weapon": k, "knock": 7.0, "scale": 1.7 * run.stat["size"]}))
	return true



func _sweep(v: Vector3, r: float, big: bool) -> void:
	_swing_side = - _swing_side
	var mi: MeshInstance3D = World.single("spoon")
	(mi.material_override as ShaderMaterial).shader = preload("res://art/shot.gdshader")
	add_child(mi)
	var side: float = _swing_side
	var yaw: float = atan2(v.x, v.z)
	var go: Callable = func(t: float) -> void:
		mi.position = run.hero.position + Vector3(0, 0.95, 0)
		mi.basis = Basis(Vector3.UP, yaw + side * lerpf(-1.6, 1.6, t)).scaled(Vector3.ONE * r / 2.0 * (1.25 if big else 1.0))
	go.call(0.0)
	var tw: Tween = create_tween()
	tw.tween_method(go, 0.0, 1.0, 0.18)
	tw.tween_callback(mi.queue_free)
	run.fx.cone(run.hero.pos, v, r, 0.05, Color("dfe9ff"), 0.22)


func _bass(w: Dictionary, k: int) -> bool:
	var r: float = size(w)
	if not run.quirk.gun and horde.nearest(hero_mid(), r + 1.0) < 0:
		return false
	var stun: bool = more(w, "do_stun", 0.0) > 0.0
	if stun:
		run.did("drop")
	for i: int in many(w) + int(w["evo"]):
		later(i * 0.22, func() -> void:
			var at: Vector3 = run.quirk.spot(18.0) if run.quirk.gun else run.hero.pos
			horde.area(at + Vector3(0, 0.4, 0), r, dmg(w), k, 4.0)
			if w["evo"] or stun:
				horde.daze(at, r, 0.35, 0.0)
			run.fx.ring(at, r, Color("c08ae8"), 0.5)
			Sfx.busy("bass", randf_range(0.95, 1.05), -5.0))
	return true


func _needles(w: Dictionary, k: int) -> bool:
	var n: int = many(w) + (3 if w["evo"] else 0)
	var ids: PackedInt32Array = horde.nearest_n(hero_mid(), 24.0, n)
	if ids.is_empty() and not run.quirk.gun:
		return false
	for i: int in n:
		var id: int = ids[i % ids.size()] if not ids.is_empty() else -1
		later(i * 0.05, func() -> void:
			if not run.quirk.gun and not horde.foe_alive(id):
				id = horde.nearest(hero_mid(), 24.0)
				if id < 0:
					return
			var d: Vector3 = (horde.foe_pos(id) - hero_mid()).normalized() if not run.quirk.gun else run.quirk.way()
			shoot(hero_mid(), d.rotated(Vector3.UP, randf_range(-0.04, 0.04)) * 40.0 * run.stat["pspeed"], {"r": 0.28 * run.stat["size"], "dmg": dmg(w), "life": 0.75, "pierce": 99 if w["evo"] else int(w["s"]["pierce"]), "kind": 0, "weapon": k, "knock": 2.5, "scale": 1.15 * run.stat["size"]})
			Sfx.busy("needle", randf_range(0.9, 1.2), -12.0))
	return true


func _crackers(w: Dictionary, k: int) -> bool:
	var any: bool = false
	for i: int in many(w):
		var id: int = horde.any(run.hero.pos, 19.0)
		if id < 0 and not run.quirk.gun:
			break
		any = true
		later(i * 0.1, func() -> void:
			var at: Vector3 = place(19.0, i) if run.quirk.gun else horde.foe_pos(id) if horde.foe_alive(id) else run.hero.pos + run.hero.face * 6.0
			var to: Vector3 = at - hero_mid()
			var t: float = clampf(Vector2(to.x, to.z).length() / (15.0 * run.stat["pspeed"]), 0.35, 1.1)
			var v: = Vector3(to.x / t, to.y / t + 0.5 * 22.0 * t, to.z / t)
			shoot(hero_mid(), v, {"r": 0.35, "dmg": dmg(w), "life": 2.2, "grav": 22.0, "blast": size(w), "flags": H["BLAST"], "kind": 1, "weapon": k, "knock": 7.0, "scale": 1.3 * run.stat["size"], "forks": 5 if w["evo"] else 0})
			if more(w, "do_fire", 0.0) > 0.0:
				later(t, _relight.bind(w, k, at))
			Sfx.busy("lob", randf_range(0.9, 1.15), -10.0))
	return any


func _bubble(w: Dictionary, k: int) -> bool:
	var to: PackedVector3Array = ways(20.0, many(w))
	if to.is_empty():
		return false
	for i: int in many(w):
		var d: Vector3 = to[i % to.size()].rotated(Vector3.UP, 0.18 * (i / to.size()))
		var big: float = size(w) * (1.8 if w["evo"] else 1.0)
		shoot(hero_mid(), d * 21.0 * run.stat["pspeed"], {"r": 0.42 * big, "dmg": dmg(w), "life": 1.5 * run.stat["dur"], "pierce": int(w["s"]["pierce"]) + (4 if w["evo"] else 0), "flags": H["RICOCHET"] | H["BOUNCE"], "kind": 2, "weapon": k, "knock": 4.0, "scale": big})
	Sfx.busy("bubble", randf_range(0.85, 1.2), -9.0)
	return true


func _cymbals(w: Dictionary, k: int) -> bool:
	var n: int = many(w)
	var life: float = w["s"]["life"] * run.stat["dur"]
	if w["evo"]:
		life = w["s"]["cd"] / run.stat["haste"] + 0.05
	if run.quirk.gun:
		for i: int in n * (2 if w["evo"] else 1):
			later(i * 0.12, func() -> void:
				shoot(hero_mid(), run.quirk.way() * 26.0 * run.stat["pspeed"], {"r": 0.62 * run.stat["size"], "dmg": dmg(w) * 2.4, "life": 2.6 * run.stat["dur"], "flags": H["RETURN"], "kind": 3, "weapon": k, "knock": 5.0, "scale": 1.25 * run.stat["size"], "dist": 26.0})
				Sfx.busy("cymbal", randf_range(0.95, 1.1), -10.0))
		w["t"] = 0.0
		return true
	if more(w, "do_throw", 0.0) > 0.0 and int(w["n"]) % 3 == 2:
		var out: PackedVector3Array = ways(20.0, n)
		if not out.is_empty():
			run.did("circus")
		for i: int in out.size():
			later(i * 0.12, func() -> void:
				shoot(hero_mid(), out[i] * 26.0 * run.stat["pspeed"], {"r": 0.62 * run.stat["size"], "dmg": dmg(w), "life": 2.6 * run.stat["dur"], "flags": H["RETURN"], "kind": 3, "weapon": k, "knock": 5.0, "scale": 1.25 * run.stat["size"], "dist": 20.0}))
	for ring: int in (2 if w["evo"] else 1):
		for i: int in n:
			shoot(hero_mid(), Vector3.ZERO, {"r": 0.85 * run.stat["size"], "dmg": dmg(w), "life": life, "flags": H["ORBIT"], "kind": 3, "weapon": k, "knock": 1.0, "tick": 0.3, "ang": TAU * i / n + w["n"] * 0.6, "dist": size(w) * (1.0 if ring == 0 else 1.75), "spin": (3.6 if ring == 0 else -2.6) * run.stat["pspeed"], "scale": 1.25 * run.stat["size"]})
	Sfx.busy("cymbal", randf_range(0.95, 1.1), -10.0)
	return true


func _wool(w: Dictionary, k: int) -> bool:
	var any: bool = false
	for i: int in many(w) + (2 if w["evo"] else 0):
		var from: Vector3 = hero_mid()
		var path: PackedVector3Array = _aimed_bolt(w, k) if run.quirk.gun and i == 0 else horde.chain(from, 13.0 * run.stat["size"], 7.5 * run.stat["size"], int(w["s"]["pierce"]) + 1, dmg(w), k) if i == 0 else _bolt_from(horde.any(run.hero.pos, 16.0), w, k)
		if path.size() > 1:
			any = true
			run.fx.path(path, Color("8fb4ff"), 0.55)
			if w["evo"]:
				for p: Vector3 in path.slice(1):
					horde.area(p, 2.2 * run.stat["size"], dmg(w) * 0.3, k, 3.0)
				run.fx.ring(path[path.size() - 1], 2.4 * run.stat["size"], Color("c0d0ff"), 0.25, false)
	if any:
		Sfx.busy("spark", randf_range(0.9, 1.15), -9.0)
	return any



func _aimed_bolt(w: Dictionary, k: int) -> PackedVector3Array:
	var out: PackedVector3Array = [hero_mid()]
	var id: int = run.quirk.pick(17.0 * run.stat["size"], 0.92)
	if id < 0:
		out.append(run.quirk.way() * 9.0 + hero_mid())
		return out
	out.append_array(horde.chain(horde.foe_pos(id), 0.8, 7.5 * run.stat["size"], int(w["s"]["pierce"]) + 1, dmg(w), k).slice(1))
	return out


func _bolt_from(id: int, w: Dictionary, k: int) -> PackedVector3Array:
	if id < 0:
		return PackedVector3Array()
	var p: Vector3 = horde.foe_pos(id)
	var out: PackedVector3Array = [p + Vector3(randf_range(-2, 2), 11.0, randf_range(-2, 2))]
	out.append_array(horde.chain(p, 1.5, 7.5 * run.stat["size"], int(w["s"]["pierce"]), dmg(w), k).slice(1))
	return out


func _banana(w: Dictionary, k: int) -> bool:
	var d: Vector3 = aim(17.0)
	if d == Vector3.ZERO:
		return false
	var n: int = many(w) * (2 if w["evo"] else 1)
	var big: float = size(w) * (1.6 if w["evo"] else 1.0)
	for i: int in n:
		var v: Vector3 = d.rotated(Vector3.UP, TAU * i / n if n > 2 else i * PI)
		var sp: float = 20.0 * run.stat["pspeed"]
		shoot(hero_mid(), v * sp, {"r": 0.6 * big, "dmg": dmg(w), "life": 2.6 * run.stat["dur"], "flags": H["RETURN"], "kind": 4, "weapon": k, "knock": 3.0, "scale": 1.35 * big, "dist": sp})
	Sfx.busy("whoosh", randf_range(0.95, 1.1), -8.0)
	return true


func _marble(w: Dictionary, k: int) -> bool:
	var d: Vector3 = aim(20.0)
	if d == Vector3.ZERO:
		return false
	var n: int = many(w)
	var big: float = size(w) * (2.7 if w["evo"] else 1.0)
	for i: int in n:
		var v: Vector3 = d.rotated(Vector3.UP, (i - (n - 1) * 0.5) * 0.34)
		shoot(run.hero.pos + Vector3(0, 0.8 * big, 0) + v * 0.6, v * 17.0 * run.stat["pspeed"], {"r": 0.55 * big, "dmg": dmg(w), "life": 2.6 * run.stat["dur"], "grav": 24.0, "pierce": 99 if w["evo"] else int(w["s"]["pierce"]), "flags": H["ROLL"], "kind": 5, "weapon": k, "knock": 13.0, "scale": 1.1 * big})
	Sfx.busy("roll", randf_range(0.9, 1.1), -8.0)
	return true


func _kettle(w: Dictionary, k: int) -> bool:
	var any: bool = false
	var r: float = size(w) * (1.7 if w["evo"] else 1.0)
	for i: int in many(w):
		var at: Vector3 = place(15.0, i)
		if at == Vector3.INF:
			break
		any = true
		at.y = horde.ground(at.x, at.z)
		horde.fire(at, Vector3.ZERO, {"r": r, "dmg": dmg(w), "life": w["s"]["life"] * run.stat["dur"], "flags": H["PUDDLE"], "kind": 7, "weapon": k, "tick": 0.4})
		if more(w, "do_heal", 0.0) > 0.0:
			_steam.append([at, r, run.time + float(w["s"]["life"]) * run.stat["dur"]])
			if _steam.size() > 12:
				_steam.remove_at(0)
		if w["evo"]:
			horde.daze(at, r, 0.0, 3.0)
	if any:
		Sfx.busy("steam", randf_range(0.9, 1.1), -10.0)
	return any


func _disco(w: Dictionary, _k: int) -> bool:
	_party = w["s"]["life"] * run.stat["dur"] if not w["evo"] else 99999.0
	Sfx.busy("disco", 1.0, -8.0)
	return true


var _party: float = 0.0


func _dance(dt: float) -> void:
	_party -= dt
	var w: Dictionary = find("disco")
	var on: bool = _party > 0.0 and not w.is_empty() and run.hero.alive
	_ball.visible = on
	var n: int = many(w) + (2 if w["evo"] else 0) if on else 0
	while _beams.size() < n:
		var mi: = MeshInstance3D.new()
		mi.mesh = Fx.ribbon()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var m: = ShaderMaterial.new()
		m.shader = preload("res://art/bolt.gdshader")
		m.set_shader_parameter("tint", [Color("ff4fa0"), Color("5ff0e4"), Color("ffe45c"), Color("8f7aff")][_beams.size() % 4])
		m.set_shader_parameter("width", 0.9)
		mi.material_override = m
		add_child(mi)
		_beams.append(mi)
	for i: int in _beams.size():
		_beams[i].visible = i < n
	if not on:
		return
	_spin += dt * 1.9 * run.stat["pspeed"]
	_tick -= dt
	var hit: bool = _tick <= 0.0
	if hit:
		_tick = 0.2
	var from: Vector3 = run.hero.pos + Vector3(0, 2.7, 0)
	_ball.position = from
	_ball.rotation.y = - _spin * 2.0
	for i: int in n:
		var a: float = _spin + TAU * i / n
		if run.quirk.gun:
			var d: Vector3 = run.quirk.way()
			a = atan2(d.x, d.z) + (i - (n - 1) * 0.5) * 0.26 + 0.07 * sin(_spin * 3.0)
		var to: Vector3 = run.hero.pos + Vector3(sin(a), 0, cos(a)) * size(w)
		to.y = lerpf(run.hero.pos.y, horde.ground(to.x, to.z), 0.8) + 0.5
		Fx.stretch(_beams[i], from, to)
		if hit:
			horde.beam(run.hero.pos + Vector3(0, 0.8, 0), to, 0.65 * run.stat["size"], dmg(w), Db.at(Db.WEAPONS, "disco"), 1.5)




func _planes(w: Dictionary, k: int) -> bool:
	if not run.quirk.gun and horde.nearest(hero_mid(), 24.0) < 0:
		return false
	var n: int = many(w) + (3 if w["evo"] else 0)
	for i: int in n:
		later(i * 0.07, func() -> void:
			var a: float = run.hero.yaw + (i - (n - 1) * 0.5) * 0.55 + w["n"] * 0.3
			if run.quirk.gun:
				var d: Vector3 = run.quirk.way()
				a = atan2(d.x, d.z) + (i - (n - 1) * 0.5) * 0.14
			shoot(hero_mid() + Vector3(0, 0.6, 0), Vector3(sin(a), 0.38, cos(a)) * 17.0 * run.stat["pspeed"], {"r": 0.42 * run.stat["size"], "dmg": dmg(w), "life": 2.4 * run.stat["dur"], "pierce": 0 if w["evo"] else int(w["s"]["pierce"]), "flags": H["HOMING"] | (H["BLAST"] if w["evo"] else 0), "blast": 2.6 * run.stat["size"] if w["evo"] else 0.0, "kind": 12, "weapon": k, "knock": 3.0, "scale": 1.0 * run.stat["size"]})
			Sfx.busy("whoosh", randf_range(1.5, 1.8), -13.0))
	return true


var _beam: = Vector3.ZERO
var _lamps: Array[MeshInstance3D] = []
var _pools: Array[MeshInstance3D] = []
var _lamp: MeshInstance3D


func _torch(w: Dictionary, k: int) -> bool:
	var r: float = size(w) * (1.2 if w["evo"] else 1.0)
	if horde.nearest(run.hero.pos, r + 4.0) < 0:
		return false
	var lull: bool = more(w, "do_sleep", 0.0) > 0.0 and run.time >= _lull
	if lull:
		_lull = run.time + 0.8
		run.did("highbeam")
	for v: Vector3 in _rays(w):
		horde.cone(run.hero.pos, v, r, 0.93, dmg(w), k, 1.6)
		if lull:
			horde.daze(run.hero.pos + v * r * 0.6, r * 0.45, 1.2, 0.0)
	return true



func _rays(w: Dictionary) -> PackedVector3Array:
	var d: Vector3 = _beam if _beam != Vector3.ZERO else Vector3(run.hero.look.x, 0, run.hero.look.z).normalized()
	var out: PackedVector3Array = []
	for i: int in many(w):
		out.append(d.rotated(Vector3.UP, [0.0, 0.42, -0.42, 0.84, -0.84, 1.26, -1.26, 1.68, -1.68][i % 9]))
		if w["evo"]:
			out.append(- out[-1])
	return out


func _shine(dt: float) -> void:
	var w: Dictionary = find("torch")
	var on: bool = not w.is_empty() and run.hero.alive and run.hero.arriving <= 0.0 and not (run.moon != null and run.moon.napping)
	if on:
		var to_: Vector3 = Vector3(run.hero.look.x, 0, run.hero.look.z).normalized()
		_beam = to_ if _beam == Vector3.ZERO else _beam.slerp(to_, 1.0 - exp(- dt * 18.0)).normalized() if _beam.dot(to_) > -0.95 else to_
	if _lamp != null:
		_lamp.visible = on
	var rays: PackedVector3Array = _rays(w) if on else PackedVector3Array()
	while _lamps.size() < rays.size():
		var mi: = MeshInstance3D.new()
		mi.mesh = Fx.ribbon()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.material_override = ShaderMaterial.new()
		(mi.material_override as ShaderMaterial).shader = preload("res://art/torch.gdshader")
		add_child(mi)
		_lamps.append(mi)
		var pool: = MeshInstance3D.new()
		pool.mesh = Fx.wedge()
		pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pool.material_override = Fx.flat_material(run.world, 7)
		(pool.material_override as ShaderMaterial).set_shader_parameter("tint", Color(1.0, 0.88, 0.46, 1.0))
		(pool.material_override as ShaderMaterial).set_shader_parameter("cosine", 0.93)
		(pool.material_override as ShaderMaterial).set_shader_parameter("field", Vector3(1.0 / (World.N * World.CELL), World.ORG - World.CELL * 0.5, 0.35))
		add_child(pool)
		_pools.append(pool)
	for i: int in _lamps.size():
		_lamps[i].visible = i < rays.size()
		_pools[i].visible = i < rays.size()
	if not on:
		return
	if _lamp == null:
		_lamp = Oddments._own("i_torch")
		_lamp.scale = Vector3.ONE * 0.6
		add_child(_lamp)
	var r: float = size(w) * (1.2 if w["evo"] else 1.0)
	var from: Vector3 = run.hero.pos + Vector3(0, 1.25, 0) + rays[0] * 0.8
	_lamp.position = from
	_lamp.rotation.y = atan2(rays[0].x, rays[0].z)
	for i: int in rays.size():
		var to: Vector3 = run.hero.pos + rays[i] * r
		to.y = maxf(horde.ground(to.x, to.z) + 1.4, run.hero.pos.y - 4.0)
		(_lamps[i].material_override as ShaderMaterial).set_shader_parameter("wide", r * 0.17)
		_pools[i].transform = Transform3D(Basis(Vector3.UP, atan2(rays[i].x, rays[i].z)).scaled(Vector3(r, 1, r)), run.hero.pos + Vector3(0, 0.05, 0))
		Fx.stretch(_lamps[i], from if i == 0 else run.hero.pos + Vector3(0, 1.1, 0) + rays[i] * 0.6, to)



func _popgun(w: Dictionary, k: int) -> bool:
	var to: PackedVector3Array = ways(28.0, 1)
	if to.is_empty():
		return false
	var n: int = many(w) + (2 if w["evo"] else 0)
	var pop: bool = more(w, "do_blast", 0.0) > 0.0
	if pop:
		run.did("poppop")
	for i: int in n:
		later(i * 0.06, func() -> void:
			var d: Vector3 = (run.quirk.way() if run.quirk.gun else to[0]).rotated(Vector3.UP, 0.075 * ceilf(i * 0.5) * (1.0 if i % 2 == 0 else -1.0))
			shoot(hero_mid() + d * 0.5, d * 46.0 * run.stat["pspeed"], {"r": 0.42 * size(w), "dmg": dmg(w), "life": 0.9, "pierce": int(w["s"]["pierce"]), "flags": H["BLAST"] if w["evo"] or pop else 0, "blast": 2.4 * size(w) if w["evo"] else 2.0 * size(w) if pop else 0.0, "kind": SHOTS.find("cork"), "weapon": k, "knock": 7.0, "scale": 1.35 * size(w)})
			horde.burst(hero_mid() + d * 0.9, 0, 3, 3.0, Color(1, 1, 1, 0.8), 0.4, 0.25)
			Sfx.busy("pop", randf_range(0.65, 0.8), -5.0))
	return true



func _mitts(w: Dictionary, k: int) -> bool:
	var r: float = size(w)
	var d: Vector3 = aim(r + 1.5)
	if d == Vector3.ZERO:
		return false
	for i: int in many(w) * 2:
		later(i * 0.13, func() -> void:
			var v: Vector3 = (aim(r + 3.0) if i > 0 else d)
			if v == Vector3.ZERO:
				v = d
			if w["evo"] and i % 2 == 1:
				v = - v
			horde.cone(run.hero.pos, v, r, 0.55, dmg(w), k, 14.0)
			if w["evo"]:
				horde.daze(run.hero.pos + v * r * 0.6, r * 0.6, 0.5, 0.0)
			_punch(v, r, 1.0 if i % 2 == 0 else -1.0)
			Sfx.busy("slam", randf_range(1.6, 1.9), -9.0))
	return true



func _punch(v: Vector3, r: float, side: float) -> void:
	var mi: MeshInstance3D = World.single("mitt")
	(mi.material_override as ShaderMaterial).shader = preload("res://art/shot.gdshader")
	add_child(mi)
	var yaw: float = atan2(v.x, v.z)
	var go: Callable = func(t: float) -> void:
		var out: float = sin(minf(1.0, t * 1.25) * PI * 0.5) if t < 0.8 else (1.0 - t) * 5.0
		mi.position = run.hero.position + Vector3(0, 0.9, 0) + v.cross(Vector3.UP) * 0.45 * side + v * (0.5 + (r - 0.9) * out)
		mi.basis = Basis(Vector3.UP, yaw).scaled(Vector3(side, 1, 1) * (0.45 + 0.65 * out) * r / 4.0)
	go.call(0.0)
	var tw: Tween = create_tween()
	tw.tween_method(go, 0.0, 1.0, 0.24)
	tw.tween_callback(mi.queue_free)
	run.fx.cone(run.hero.pos, v, r, 0.55, Color("ffd0c0"), 0.16)


const TRAPS: int = 14
var _traps: Array[Dictionary] = []


func _mousetrap(w: Dictionary, _k: int) -> bool:
	for i: int in many(w):
		if _traps.size() >= TRAPS:
			(_traps[0]["node"] as Node).queue_free()
			_traps.remove_at(0)
		var a: float = run.hero.yaw + PI + i * 2.3
		var at: Vector3 = run.hero.pos + Vector3(sin(a), 0, cos(a)) * (1.0 + 1.3 * i)
		if run.quirk.gun:
			at = place(16.0, i)
		at.y = horde.ground(at.x, at.z)
		var mi: MeshInstance3D = World.single("i_mousetrap", 0.0)
		add_child(mi)
		var up: Vector3 = horde.normal(at.x, at.z)
		var x: Vector3 = up.cross(Vector3.BACK).normalized()
		mi.transform = Transform3D(Basis(x, up, x.cross(up)).rotated(up, randf() * TAU).scaled(Vector3.ONE * (1.25 if w["evo"] else 0.85)), at)
		_traps.append({"at": at, "node": mi, "left": 3 if w["evo"] else 1, "wait": 0.25, "t": 14.0 * run.stat["dur"]})
	Sfx.busy("needle", 0.5, -12.0)
	return true


func _snap(dt: float) -> void:
	if _traps.is_empty():
		return
	var w: Dictionary = find("mousetrap")
	var bait: bool = not w.is_empty() and more(w, "do_pull", 0.0) > 0.0
	for i: int in range(_traps.size() - 1, -1, -1):
		var t: Dictionary = _traps[i]
		t["wait"] -= dt
		t["t"] -= dt
		if bait and t["wait"] <= 0.0:
			t["pull"] = float(t.get("pull", 0.0)) - dt
			if float(t["pull"]) <= 0.0:
				t["pull"] = 0.5
				horde.pull(t["at"], 6.0, 8.0)
				run.did("bait")
		if t["wait"] <= 0.0 and not w.is_empty() and horde.nearest(t["at"] + Vector3(0, 0.5, 0), 1.5) >= 0:
			var r: float = size(w) * (1.35 if w["evo"] else 1.0)
			horde.area(t["at"], r, dmg(w), Db.at(Db.WEAPONS, "mousetrap"), 5.0)
			horde.toss(t["at"], r * 0.7, 7.5)
			run.fx.ring(t["at"], r, Color("ffd9a0"), 0.28)
			horde.burst(t["at"] + Vector3(0, 0.4, 0), 1, 6, 7.0, Color("ffcf4a"), 0.18, 0.5)
			Sfx.busy("slam", randf_range(1.7, 2.0), -9.0, t["at"])
			t["left"] -= 1
			t["wait"] = 0.7
		if t["left"] <= 0 or t["t"] <= 0.0:
			(t["node"] as Node).queue_free()
			_traps.remove_at(i)



func gather() -> void:
	for t: Dictionary in _traps:
		(t["node"] as Node).queue_free()
	_traps.clear()



const SOFT_KEY: PackedStringArray = ["honk", "spoon", "bass", "cymbals", "disco", "torch", "mitts", "kettle", "mousetrap", "wool"]
const FIRES: int = 6
var _lull: float = 0.0
var _steam: Array = []
var _fires: PackedFloat32Array = []
var _sip: float = 0.0
var _slid_t: float = 0.0


func _rule(w: Dictionary) -> float:
	var k: float = 1.0
	if run.items.has("ricochet") and SOFT_KEY.has(str(w["id"])):
		k *= 0.6
	if run.items.has("piedpiper"):
		k *= 0.65
	return k


static func soft(c: Color) -> Color:
	return Color(c, minf(c.a, 0.6) * (0.5 if bool(Options.get_value("calm")) else 1.0))


func _relight(w: Dictionary, k: int, at: Vector3) -> void:
	var live: PackedFloat32Array = []
	for t: float in _fires:
		if t > run.time:
			live.append(t)
	_fires = live
	if _fires.size() >= FIRES or not run.hero.alive:
		return
	var life: float = 2.5 * run.stat["dur"]
	_fires.append(run.time + life)
	horde.fire(Vector3(at.x, horde.ground(at.x, at.z), at.z), Vector3.ZERO, {"r": size(w) * 0.8, "dmg": dmg(w) * 0.15, "life": life, "flags": H["PUDDLE"], "kind": SHOTS.find("lava"), "weapon": k, "tick": 0.35})
	run.did("relight")


func _brew(dt: float) -> void:
	if _steam.is_empty():
		return
	_sip -= dt
	if _sip > 0.0:
		return
	_sip = 0.3
	var p: Vector3 = run.hero.pos
	for i: int in range(_steam.size() - 1, -1, -1):
		var s: Array = _steam[i]
		if float(s[2]) <= run.time:
			_steam.remove_at(i)
		elif Vector2(p.x - s[0].x, p.z - s[0].z).length() < float(s[1]):
			run.hero.heal(run.stat["hp"] * 0.006)
			run.did("brew")
			return


func side_bananas() -> void:
	var w: Dictionary = find("banana")
	if w.is_empty() or more(w, "do_slide", 0.0) <= 0.0 or run.time - _slid_t < 0.4:
		return
	_slid_t = run.time
	var k: int = Db.at(Db.WEAPONS, "banana")
	var big: float = size(w) * (1.6 if w["evo"] else 1.0)
	var sp: float = 20.0 * run.stat["pspeed"]
	for side: float in [PI * 0.5, - PI * 0.5]:
		var v: Vector3 = run.hero.face.rotated(Vector3.UP, side)
		shoot(hero_mid(), v * sp, {"r": 0.6 * big, "dmg": dmg(w), "life": 2.6 * run.stat["dur"], "flags": H["RETURN"], "kind": 4, "weapon": k, "knock": 3.0, "scale": 1.35 * big, "dist": sp})
	Sfx.busy("whoosh", randf_range(1.1, 1.25), -8.0)
	run.did("slippery")


func hop_punch() -> void:
	var w: Dictionary = find("mitts")
	if w.is_empty() or more(w, "do_hop", 0.0) <= 0.0:
		return
	var k: int = Db.at(Db.WEAPONS, "mitts")
	var r: float = size(w)
	var f: Vector3 = Vector3(run.hero.face.x, 0, run.hero.face.z).normalized()
	if f == Vector3.ZERO:
		f = Vector3.FORWARD
	for side: float in [1.0, -1.0]:
		var v: Vector3 = f * side
		horde.cone(run.hero.pos, v, r, 0.55, dmg(w), k, 14.0)
		_punch(v, r, side)
	Sfx.busy("slam", randf_range(1.6, 1.9), -9.0)
	run.did("montage")
