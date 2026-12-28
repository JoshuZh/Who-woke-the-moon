class_name Oddments
extends Node3D


const JAMS: int = 16
const OWN: int = 41

var run: Run
var horde: Horde
var _t: Dictionary = {}
var _jam: Array[Dictionary] = []
var _balloon: MeshInstance3D
var _glow: Array[MeshInstance3D] = []
var _lit: int = 0
var _paid: int = 0
var _walked: float = 0.0
var _was: = Vector3.INF
var _fallen: int = 0
var _change: float = 0.0
var _clock: float = 0.0
var _bob: float = 0.0


func setup(r: Run) -> void:
	run = r
	horde = r.horde


func n(id: String) -> int:
	return run.much(id)



func power() -> float:
	var p: float = 1.0
	if run.items.has("goldstars"):
		p += minf(0.25, 0.01 * floorf(run.hero.calm / 4.0)) * n("goldstars")
	if run.items.has("airtime") and not run.hero.grounded:
		p += 0.28 * n("airtime")
	if run.items.has("hopscotch"):
		p += 0.04 * n("hopscotch") * mini(run.hero.hops, 10) * (2.0 if run.pairs.has("playtime") else 1.0)
	if run.items.has("nightowl"):
		p += 0.04 * n("nightowl") * floorf(run.mood())
	return p



func recount() -> void:
	if run.items.has("balloon") and _balloon == null:
		_balloon = _own("i_balloon")
		add_child(_balloon)
		_balloon.position = run.hero.pos + Vector3(0, 3, 0)
	elif _balloon != null and not run.items.has("balloon"):
		_balloon.queue_free()
		_balloon = null



func _due(id: String, dt: float, secs: float) -> bool:
	if not run.items.has(id):
		return false
	_t[id] = float(_t.get(id, secs * 0.4)) - dt
	if _t[id] > 0.0:
		return false
	_t[id] = secs
	return true


func step(dt: float) -> void:
	_clock += dt
	_fallen = 0
	_change = minf(_change + dt * 9.0, 3.0)
	var h: Hero = run.hero
	if not h.alive:
		return
	_t["pop"] = float(_t.get("pop", 0.0)) - dt
	if _was != Vector3.INF and run.items.has("pedometer"):
		_walked += minf(2.0, Vector2(h.pos.x - _was.x, h.pos.z - _was.z).length())
		if _walked >= 30.0:
			_walked = 0.0
			var r: float = 6.5 * run.stat["size"]
			horde.area(h.pos, r, 90.0 * n("pedometer") * run.item_power(), OWN, 9.0)
			run.fx.ring(h.pos, r, Color("9af0b0"), 0.45)
			Sfx.busy("shrine", 1.8, -9.0)
	_was = h.pos
	if _due("eggtimer", dt, 15.0 / (1.0 + 0.3 * (n("eggtimer") - 1)) * (0.5 if run.pairs.has("teaparty") else 1.0)):
		horde.daze(h.pos, 30.0, 0.0, 3.0)
		run.fx.ring(h.pos, 30.0, Color("fff0c0"), 0.9)
		Sfx.busy("cymbal", 1.7, -12.0)
		if run.pairs.has("teaparty"):
			h.heal(run.stat["hp"] * 0.06)
	if _due("cutlery", dt, 5.0 / run.stat["haste"]):
		_cutlery()
	if _due("handmirror", dt, 4.0 / (1.0 + 0.35 * (n("handmirror") - 1))):
		var back: int = horde.clear_bolts(h.pos + Vector3(0, 1, 0), 6.5)
		if back == 0:
			_t["handmirror"] = 0.1
		else:
			for k: int in mini(back, 14):
				var a: float = TAU * k / mini(back, 14)
				horde.fire(h.pos + Vector3(sin(a), 1.1, cos(a)), Vector3(sin(a), 0.1, cos(a)) * 24.0, {"r": 0.4, "dmg": 30.0 * run.item_power(), "life": 1.8, "flags": 1, "kind": 9, "weapon": OWN, "knock": 5.0, "scale": 0.8})
			run.fx.ring(h.pos, 6.5, Color("d8f4ff"), 0.4)
			Sfx.busy("shrine", 2.0, -8.0)
	if _due("stringmoon", dt, 6.0):
		var big: float = run.stat["size"] * (0.9 + 0.12 * mini(run.moon.pulls, 12))
		for k: int in n("stringmoon") + int(run.pairs.has("eclipse")):
			var other: bool = run.pairs.has("eclipse") and k == n("stringmoon")
			horde.fire(h.pos, Vector3.ZERO, {"r": big, "dmg": 44.0 * run.item_power() * big, "life": 6.05, "flags": 256, "kind": 13, "weapon": OWN, "knock": 11.0, "tick": 0.5, "ang": _clock * 1.5 * (-1.0 if other else 1.0) + TAU * k / n("stringmoon"), "dist": 6.6 * run.stat["size"] * (1.3 if other else 1.0), "spin": -1.5 if other else 1.5, "scale": 1.5 * big})
	if run.sets.has("party"):
		_t["present"] = float(_t.get("present", 12.0)) - dt
		if _t["present"] <= 0.0:
			_t["present"] = 25.0
			_prize(h.pos + h.face * 3.0)
	_jams(dt)


func _cutlery() -> void:
	var ids: Array[int] = []
	for k: int in 4 + 2 * n("cutlery"):
		var id: int = horde.any(run.hero.pos, 16.0)
		if id >= 0:
			ids.append(id)
	if ids.is_empty():
		_t["cutlery"] = 0.4
		return
	for k: int in ids.size():
		run.arms.later(k * 0.05, func() -> void:
			if not horde.foe_alive(ids[k]):
				return
			var at: Vector3 = horde.foe_pos(ids[k]) + Vector3(randf_range(-0.6, 0.6), 11.0, randf_range(-0.6, 0.6))
			horde.fire(at, Vector3(0, -34, 0), {"r": 0.7, "dmg": 34.0 * run.item_power(), "life": 0.6, "pierce": 3, "kind": 6 if k % 2 == 0 else 0, "weapon": OWN, "knock": 4.0, "scale": 1.0 if k % 2 == 0 else 1.8, "plain": true}))
	Sfx.busy("cymbal", 1.5, -10.0)




func died(at: Vector3) -> void:
	if run.items.has("domino") and _fallen < 6:
		var ids: PackedInt32Array = horde.nearest_n(at, 6.0, 3 if run.pairs.has("rally") else 1)
		for id: int in ids:
			_fallen += 1
			horde.strike(id, 20.0 * n("domino") * run.item_power(), OWN, 6.0)
			if _fallen == 1:
				run.fx.beam(at + Vector3(0, 0.6, 0), horde.foe_pos(id), 0.35, Color("fff6e0"), 0.18)
				Sfx.busy("needle", 0.6, -14.0)
	if run.items.has("lantern"):
		_lit += 1
		if _lit >= 12:
			_lit = 0
			var many: int = 2 + 2 * n("lantern")
			for k: int in many:
				var a: float = TAU * k / many + _clock
				horde.fire(run.hero.pos + Vector3(sin(a) * 1.2, 2.2, cos(a) * 1.2), Vector3(sin(a) * 9.0, 4.0, cos(a) * 9.0), {"r": 0.55, "dmg": 30.0 * run.item_power(), "life": 3.0, "flags": 1, "kind": 14, "weapon": OWN, "knock": 4.0, "scale": 0.36, "blast": 2.2 * run.stat["size"]})
			Sfx.busy("whoosh", 1.5, -14.0)
	if run.items.has("jackpot"):
		_paid += 1
		if _paid >= maxi(4, (10 if run.pairs.has("casino") else 20) - 2 * (n("jackpot") - 1)):
			_paid = 0
			_prize(at)



func _prize(at: Vector3) -> void:
	var up: Vector3 = at + Vector3(0, 1.0, 0)
	var x: float = run.rng.randf()
	if x < 0.34:
		horde.pick(3, up, 1.0 + run.minutes() * 0.5, 5)
	elif x < 0.62:
		horde.pick(1, up, Db.need(run.level) * 0.012, 4)
	elif x < 0.66:
		horde.pick(5, up, 1, 1)
	else:
		horde.area(at, 6.0 * run.stat["size"], 90.0 * maxi(1, n("jackpot")) * run.item_power(), OWN, 15.0)
		run.fx.ring(at, 6.0 * run.stat["size"], Color("ffcf3f"), 0.45)
		Sfx.busy("bang", 0.9, -6.0, at)
	horde.burst(up, 1, 12, 8.0, [Color("ff5a8a"), Color("ffd23e"), Color("6ae0ff")][run.rng.randi() % 3], 0.2, 0.7)
	Sfx.busy("coin", 0.7, -8.0)


func paid(coins: float) -> void:
	if not run.items.has("receipt") or _change < 1.0:
		return
	var id: int = horde.nearest(run.hero.pos, 18.0)
	if id < 0:
		return
	_change -= 1.0
	var from: Vector3 = run.hero.pos + Vector3(0, 1.2, 0)
	horde.fire(from, (horde.foe_pos(id) + Vector3(0, 0.6, 0) - from).normalized() * 34.0, {"r": 0.45, "dmg": (18.0 + minf(coins, 40.0)) * n("receipt") * run.item_power(), "life": 0.8, "pierce": 1, "kind": 15, "weapon": OWN, "knock": 6.0, "scale": 1.1})
	Sfx.busy("coin", 1.5, -12.0)


func hurt() -> void:
	if _balloon == null or float(_t.get("pop", 0.0)) > 0.0:
		return
	_t["pop"] = 12.0 / (1.0 + 0.35 * (n("balloon") - 1))
	var at: Vector3 = run.hero.pos
	var r: float = 7.5 * run.stat["size"]
	horde.area(at, r, 25.0 * run.item_power(), OWN, 22.0)
	horde.toss(at, r, 9.0)
	run.fx.ring(at, r, Color("ff5a5a"), 0.4)
	horde.burst(_balloon.position, 1, 18, 10.0, Color("f04848"), 0.22, 0.7)
	run.hero.safe = maxf(run.hero.safe, 0.6)
	Sfx.play("pop", 0.6, 2.0)


func leveled() -> void:
	for k: int in 4 + 2 * n("wishstar"):
		run.arms.later(k * 0.07, func() -> void:
			var id: int = horde.any(run.hero.pos, 18.0)
			if id < 0:
				return
			var at: Vector3 = horde.foe_pos(id)
			horde.fire(at + Vector3(-5, 15, 3), Vector3(10, -30, -6), {"r": 0.9, "dmg": 55.0 * run.item_power(), "life": 0.9, "flags": 16, "blast": 3.0 * run.stat["size"], "kind": 9, "weapon": OWN, "knock": 8.0, "scale": 1.7, "plain": true})
			Sfx.busy("star", 0.6 + 0.05 * (k % 8), -9.0))


func smashed(at: Vector3, r: float, drop: float) -> void:
	var weight: float = run.hero.heavy
	for k: int in n("doubledip"):
		run.arms.later(0.32 * (k + 1), func() -> void:
			horde.area(at, r, (24.0 + drop * 9.0) * 0.7 * weight * run.item_power(), 44, 9.0)
			run.fx.ring(at, r, Color("ffc48a"), 0.35)
			Sfx.busy("slam", 1.35, -6.0, at))


func slid_out() -> void:
	if n("cannonball") == 0 or float(_t.get("cannon", 0.0)) > _clock:
		return
	_t["cannon"] = _clock + 0.35
	var at: Vector3 = run.hero.pos
	var r: float = 4.2 * run.stat["size"]
	horde.area(at, r, 30.0 * n("cannonball") * run.item_power(), OWN, 12.0)
	run.fx.ring(at, r, Color("8fd8ff"), 0.3)
	horde.burst(at + Vector3(0, 0.4, 0), 0, 10, 6.0, Color(0.8, 0.94, 1.0, 0.8), 0.6, 0.4)
	Sfx.busy("splash", 1.3, -7.0)



func butter(at: Vector3) -> void:
	if run.rng.randf() >= Db.odds("butterfingers", n("butterfingers")):
		return
	run.arms.later(0.5, func() -> void:
		horde.burst(at + Vector3(0, 1.0, 0), 1, 20, 8.0, Color("ffe27a"), 0.24, 0.8)
		run.give(run.random_item())
		run.say("Oops. Two of them"))




func _jams(dt: float) -> void:
	var h: Hero = run.hero
	if run.items.has("jamjar") and h.sliding:
		_t["drip"] = float(_t.get("drip", 0.0)) - dt
		if _t["drip"] <= 0.0:
			_t["drip"] = 0.22
			_spill(h.pos)
	if _jam.is_empty():
		return
	_t["stick"] = float(_t.get("stick", 0.0)) - dt
	var now: bool = _t["stick"] <= 0.0
	if now:
		_t["stick"] = 0.3
	for i: int in range(_jam.size() - 1, -1, -1):
		var j: Dictionary = _jam[i]
		j["t"] -= dt
		if now and j["t"] > 0.0:
			horde.daze(j["at"], 2.3, 0.12, 0.6)
			horde.area(j["at"], 2.2, 5.0 * n("jamjar") * run.item_power(), OWN, 0.0)
			if run.pairs.has("victoria") and h.pos.distance_to(j["at"]) < 2.4:
				h.heal(run.stat["hp"] * 0.006)
		(j["node"] as Node3D).scale = Vector3(1, 0.4, 1) * 2.6 * minf(1.0, minf((4.5 - j["t"]) * 6.0, j["t"] * 2.0 + 0.01))
		if j["t"] <= 0.0:
			(j["node"] as Node).queue_free()
			_jam.remove_at(i)


func _spill(at: Vector3) -> void:
	at.y = horde.ground(at.x, at.z)
	if _jam.size() >= JAMS:
		(_jam[0]["node"] as Node).queue_free()
		_jam.remove_at(0)
	var mi: = MeshInstance3D.new()
	mi.mesh = Fx.disc()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m: ShaderMaterial = Fx.flat_material(run.world, 6)
	m.set_shader_parameter("tint", Color("6a4ad0"))
	m.set_shader_parameter("cosine", randf())
	mi.material_override = m
	add_child(mi)
	mi.position = at + Vector3(0, 0.02 * (_jam.size() % 5), 0)
	_jam.append({"at": at, "t": 4.5, "node": mi})



func gather() -> void:
	for j: Dictionary in _jam:
		(j["node"] as Node).queue_free()
	_jam.clear()
	_was = Vector3.INF




func draw(delta: float) -> void:
	_bob += delta
	var h: Vector3 = run.hero.position
	if _balloon != null:
		var back: float = float(_t.get("pop", 0.0))
		_balloon.visible = back <= 0.0 and run.hero.alive
		var to: Vector3 = h + Vector3(sin(_bob * 1.1) * 0.25, 2.55 + sin(_bob * 1.9) * 0.12, cos(_bob * 0.9) * 0.25) - run.hero.face * 0.55 - run.hero.vel * 0.02
		_balloon.position = _balloon.position.lerp(to, 1.0 - exp(- delta * 14.0)) if _balloon.position.distance_to(to) < 8.0 else to
		var lean: Vector3 = _balloon.position - to
		_balloon.rotation = Vector3(clampf(lean.z, -0.6, 0.6), 0.0, clampf(- lean.x, -0.6, 0.6))
	var want: int = _lit / 2 if run.items.has("lantern") else 0
	while _glow.size() < want:
		var mi: MeshInstance3D = _own("i_lantern")
		mi.scale = Vector3.ONE * 0.45
		mi.position = h + Vector3(0, 1.2, 0)
		add_child(mi)
		_glow.append(mi)
	while _glow.size() > want:
		(_glow.pop_back() as Node).queue_free()
	for i: int in _glow.size():
		var a: float = _bob * 0.8 + TAU * i / 4.0
		_glow[i].position = _glow[i].position.lerp(h + Vector3(sin(a) * 1.25, 2.0 + sin(_bob * 2.0 + i) * 0.12, cos(a) * 1.25), 1.0 - exp(- delta * 10.0))



static func _own(model: String) -> MeshInstance3D:
	var mi: MeshInstance3D = World.single(model, 0.0)
	(mi.material_override as ShaderMaterial).set_shader_parameter("air_pose", 1.0)
	return mi
