class_name Pests
extends RefCounted



const THIEF: int = 92
const SNOOZER: int = 93
const HOOVER: int = 94
const BROLLY: int = 95
const YAWNER: int = 96
const MIRROR: int = 97
const FLEES: float = 16.0
const RINGS: float = 6.0
const SHELTER: float = 7.5
const MEET: float = 9.0
const WORDS: Dictionary = {
	THIEF: "A coin thief! Catch it and it drops more than it took",
	SNOOZER: "That alarm wakes everybody. Break it before it rings",
	HOOVER: "A hoover is eating your stars. Beat it and it spits them all out",
	BROLLY: "Whatever stands under that umbrella is hard to hurt",
	YAWNER: "First it breathes in. Then it breathes out",
	MIRROR: "Your reflection does what you do. Meet it in the middle"}

var run: Run
var horde: Horde
var all: Dictionary = {}
var caught: int = 0
var _next: float = 45.0
var _last: int = -1
var _met: Dictionary = {}
var _tick: float = 0.0
var _dry: bool = true


func setup(r: Run) -> void:
	run = r
	horde = r.horde


func gather() -> void:
	all.clear()
	_next = 45.0 if run.deep() == 0 else 25.0
	if run.early and run.time < 100.0:
		_next = maxf(_next, 100.0 - run.time)


func kinds() -> Array:
	if Edition.demo():
		return [THIEF, SNOOZER]
	return [THIEF, SNOOZER, YAWNER] if run.deep() == 0 else [THIEF, SNOOZER, HOOVER, BROLLY, YAWNER, MIRROR]


func step(dt: float) -> void:
	var host: bool = run.co == null or run.co.host
	if host and not run.lesson and run.boss == null and run.gate.is_empty():
		_next -= dt
		if _next <= 0.0:
			_next = run.rng.randf_range(26.0, 40.0) / float(run.level_def["pace"])
			if _one_goal():
				_next = 6.0
			elif all.size() < 2 + run.deep():
				var list: Array = kinds()
				if _last == THIEF or run.time < (150.0 if run.early else 80.0):
					list.erase(THIEF)
				_last = list[run.rng.randi() % list.size()]
				come(_last)
	var here: Dictionary = {}
	var l: PackedInt32Array = horde.band(THIEF, MIRROR)
	for k: int in range(0, l.size(), 2):
		here[l[k]] = true
		if not all.has(l[k]):
			all[l[k]] = {"kind": l[k + 1], "age": 0.0, "at": Vector3.ZERO, "from": horde.foe_pos(l[k]), "since": -1.0, "purse": 0.0, "stars": 0.0, "t": 0.0, "mid": Vector3.INF, "said": false, "turn": 0.0, "n": 0}
	for id: int in all.keys():
		if not here.has(id):
			_gone(all[id], host)
			all.erase(id)
	if host and run.early and run.time < 180.0 and not all.is_empty():
		run.hold_side(4.0)
	_tick -= dt
	var now: bool = _tick <= 0.0
	if now:
		_tick = 0.12
		if not _dry:
			horde.uncover()
			_dry = true
	for id: int in all:
		var d: Dictionary = all[id]
		d["age"] += dt
		d["at"] = horde.foe_pos(id)
		var far: float = _flat(run.hero.pos - d["at"]).length()
		if not d["said"] and far < 30.0:
			d["said"] = true
			if not _met.has(d["kind"]):
				_met[d["kind"]] = true
				run.say(WORDS[d["kind"]])
		if run.moon != null and run.moon.looking() and not run.moon.off():
			if host:
				horde.foe_set(id, Vector3.ZERO, 0.0, 0)
			continue
		match d["kind"]:
			THIEF: _thief(id, d, dt, far, host)
			SNOOZER: _snoozer(id, d, dt, far, host)
			HOOVER: _hoover(id, d, dt, now, host)
			BROLLY: _brolly(id, d, now, host)
			YAWNER: _yawner(id, d, dt, far, host)
			MIRROR: _mirror(id, d, dt, host)


func _one_goal() -> bool:
	return run.early and run.time < 180.0 and run.goals_now() > 0


func come(kind: int) -> int:
	return run.add_foe(kind, run.ring_spot(22.0, 30.0))




static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0, v.z)



func _near(p: Vector3) -> Array:
	var best: Array = [run.hero.pos, run.hero.vel, _flat(run.hero.pos - p).length() if run.hero.alive else INF]
	if run.co != null:
		for m: Mate in run.co.mates.values():
			var l: float = _flat(m.pos - p).length()
			if m.alive and l < best[2]:
				best = [m.pos, m.vel, l]
	return best


func _walk(id: int, v: Vector3, look: Vector3, state: int = 0) -> void:
	horde.foe_set(id, _flat(v), atan2(look.x, look.z) if look.length() > 0.05 else 0.0, state)



func _quick() -> float:
	return minf(1.5, 1.0 + 0.07 * run.deep())


func _inside(p: Vector3) -> bool:
	return Vector2(p.x, p.z).length() < World.EDGE - 3.0





func _thief(id: int, d: Dictionary, dt: float, far: float, host: bool) -> void:
	if d["since"] < 0.0:
		var who: Array = _near(d["at"])
		if far < 2.0 and run.hero.alive and absf(run.hero.pos.y - float(d["at"].y)) < 2.6:
			d["purse"] = floorf(minf(run.coins, run.chest_price() * 1.4))
			run.coins -= d["purse"]
			if d["purse"] > 0.0:
				run.say("A thief took %d coins! Catch it and get them back" % d["purse"])
			Sfx.play("coin", 0.6, 2.0)
			horde.burst(run.hero.pos + Vector3(0, 1.2, 0), 2, 9, 6.0, Color("ffd23e"), 0.4, 0.6)
			d["since"] = 0.0
		elif who[2] < 2.0 and absf(who[0].y - float(d["at"].y)) < 2.6:
			d["since"] = 0.0
		if host:
			var to: Vector3 = _flat(who[0] + who[1] * 0.25 - d["at"])
			_walk(id, to.normalized() * 12.5 * _quick(), to)
			if d["age"] > 45.0:
				horde.foe_leave(id)
		return
	d["since"] += dt
	if not host:
		return
	var out_: Vector3 = _flat(d["at"] - _near(d["at"])[0])
	var puffed: bool = fmod(d["since"], 4.2) > 3.0
	var go: Vector3 = out_.normalized().rotated(Vector3.UP, sin(d["age"] * 1.3) * 0.7)
	if not _inside(d["at"] + go * 6.0):
		go = (go - _flat(d["at"]).normalized() * 1.4).normalized()
	_walk(id, go * (1.5 if puffed else 13.0 * _quick()), - out_ if puffed else go)
	if puffed and fmod(d["age"], 0.3) < dt:
		horde.burst(d["at"] + Vector3(0, 0.8, 0), 0, 1, 1.0, Color(1, 1, 1, 0.8), 0.5, 0.5)
	if d["since"] > FLEES or out_.length() > 62.0:
		d["away"] = true
		horde.foe_leave(id)



func _snoozer(id: int, d: Dictionary, dt: float, far: float, host: bool) -> void:
	if d["since"] < 0.0:
		var who: Array = _near(d["at"])
		if who[2] < 16.0:
			d["since"] = 0.0
		elif host:
			_walk(id, _flat(who[0] - d["at"]).normalized() * 8.0 * _quick(), _flat(who[0] - d["at"]))
		return
	d["since"] += dt
	var x: float = clampf(d["since"] / RINGS, 0.0, 1.0)
	d["t"] -= dt
	if d["t"] <= 0.0:
		d["t"] = lerpf(0.75, 0.16, x)
		run.fx.ring(d["at"], 3.0 + 3.0 * x, Color("ffd23e").lerp(Color("ff5a4a"), x), 0.35)
		if far < 40.0:
			Sfx.play_at("click", d["at"], 0.8 + x * 0.8, 4.0)
	if host:
		horde.foe_set(id, Vector3(0, 2.5 if d["t"] > 0.1 and fmod(d["since"], 0.5) < dt else 0.0, 0), sin(d["since"] * 30.0) * 0.6 * x, 1)
	if d["since"] >= RINGS and d["n"] == 0:
		d["n"] = 1
		Sfx.play_at("gong", d["at"], 1.8, 6.0)
		run.fx.ring(d["at"], 24.0, Color("ff8a5a"), 0.6)
		run.shake(0.5)
		if host:
			var many: int = int((9 + run.deep() * 2) * float(run.level_def.get("crowd", 1.0)))
			var mid: Vector3 = _near(d["at"])[0]
			for k: int in many:
				var p: Vector3 = mid + Vector3(sin(TAU * k / many), 0, cos(TAU * k / many)) * 15.0
				if _inside(p):
					run.add_foe(run.pick_foe(), Vector3(p.x, horde.ground(p.x, p.z), p.z))
			horde.foe_leave(id)



func _hoover(id: int, d: Dictionary, dt: float, now: bool, host: bool) -> void:
	if now:
		var got: float = horde.eat(d["at"], 4.6)
		if got > 0.0:
			d["stars"] += got
			Sfx.busy("gulp", 1.4, -8.0, d["at"])
			horde.burst(d["at"] + Vector3(0, 0.6, 0), 2, 2, 2.0, Color("fff0a0"), 0.35, 0.4)
	if host:
		var who: Array = _near(d["at"])
		d["turn"] += dt * 0.55
		var goal: Vector3 = who[0] + Vector3(sin(d["turn"]), 0, cos(d["turn"])) * (10.0 + 3.0 * sin(d["age"] * 0.8))
		var to: Vector3 = _flat(goal - d["at"])
		_walk(id, to.limit_length(1.0) * 8.0 * _quick(), to)



func _brolly(id: int, d: Dictionary, now: bool, host: bool) -> void:
	if now:
		horde.cover(d["at"], SHELTER, -0.65)
		horde.foe_weak(id, 0.0)
		_dry = false
		d["n"] += 1
		if d["n"] % 5 == 0:
			run.fx.ring(d["at"], SHELTER, Color("8a7af0"), 0.62)
	if host:
		var who: Array = _near(d["at"])
		var to: Vector3 = _flat(who[0] - d["at"])
		var go: Vector3 = to.normalized() * clampf((to.length() - 8.0) * 0.6, -1.0, 1.0) + to.normalized().cross(Vector3.UP) * 0.45
		_walk(id, go * 5.4 * _quick(), to)



func _yawner(id: int, d: Dictionary, dt: float, far: float, host: bool) -> void:
	var who: Array = _near(d["at"])
	var to: Vector3 = _flat(who[0] - d["at"])
	if d["since"] < 0.0:
		d["t"] += dt
		if host:
			_walk(id, to.normalized() * 5.0 * _quick() * float(to.length() > 6.0), to)
		if d["t"] > 2.2 and who[2] < 15.0:
			d["since"] = 0.0
			Sfx.play_at("whoosh", d["at"], 0.5, 2.0)
		return
	d["since"] += dt
	if d["since"] < 2.6:
		if host:
			_walk(id, Vector3.ZERO, to, 1)
		if far < 16.0 and far > 2.0 and run.hero.alive and absf(run.hero.pos.y - float(d["at"].y)) < 5.0:
			run.hero.pos += _flat(d["at"] - run.hero.pos).normalized() * dt * 5.5
		if fmod(d["since"], 0.28) < dt:
			run.fx.ring(d["at"], 14.0 * (1.0 - d["since"] / 2.8), Color("e8dcff"), 0.3)
	elif d["n"] == 0:
		d["n"] = 1
		Sfx.play_at("whoosh", d["at"], 1.2, 4.0)
		horde.burst(d["at"] + Vector3(0, 1.0, 0), 0, 14, 9.0, Color(1, 0.98, 0.94, 0.9), 0.9, 0.7)
		if host:
			var hurts: float = float(Db.FOES[YAWNER]["dmg"]) * run.foe_dmg()
			for k: int in 14:
				var a: float = TAU * k / 14.0
				run.bolt(d["at"], Vector3(sin(a), 0.0, cos(a)) * 11.0, hurts, 5, 0.42, 3.0, 0.0, 0.0, 0.0)
	elif d["since"] > 3.6:
		d["since"] = -1.0
		d["t"] = 0.0
		d["n"] = 0



func _mirror(id: int, d: Dictionary, dt: float, host: bool) -> void:
	var who: Array = _near(d["at"])
	var open: bool = who[2] < MEET
	if not host:
		return
	if d["mid"] == Vector3.INF or _flat(d["mid"] - who[0]).length() > 34.0:
		d["mid"] = (d["at"] + who[0]) * 0.5
	horde.foe_shield(id, not open)
	var goal: Vector3 = d["mid"] * 2.0 - who[0]
	var to: Vector3 = _flat(goal - d["at"])
	_walk(id, (to * 6.0).limit_length(5.0 if open else 21.0), _flat(who[0] - d["at"]))
	d["t"] += dt
	if d["t"] > 2.4 and who[2] < 40.0:
		d["t"] = 0.0
		var v: Vector3 = who[0] + who[1] * 0.35 + Vector3(0, 1.0, 0) - d["at"]
		run.bolt(d["at"], v.normalized() * 15.0, float(Db.FOES[MIRROR]["dmg"]) * run.foe_dmg(), 2, 0.42, 4.0, 0.0, 0.0, 0.0)
		Sfx.busy("shoot", 1.4, -6.0, d["at"])




func _gone(d: Dictionary, host: bool) -> void:
	var p: Vector3 = d["at"]
	match d["kind"]:
		THIEF:
			if d.has("away") or d["since"] > FLEES - 0.2 or _flat(run.hero.pos - p).length() > 60.0 or d["since"] < 0.0 and d["age"] > 44.8:
				if d["purse"] > 0.0:
					run.say("The thief got away with your coins")
				return
			var back: float = maxf(d["purse"] * 1.5, run.chest_price() * 0.35)
			horde.pick(3, p, ceilf(back / 8.0), 8)
			if d["purse"] > 0.0:
				run.say("Got it! Your coins are back, and some more")
			caught += 1
			run.heard.emit("thief", caught)
		SNOOZER:
			if d["n"] == 0:
				if host:
					horde.daze(p, 16.0, 3.0, 0.0)
				run.fx.ring(p, 16.0, Color("a8d8ff"), 0.6)
				run.say("Silence. They all nod off for a moment")
		HOOVER:
			if d["stars"] > 0.0:
				horde.pick(1, p, ceilf(d["stars"] * 1.25 / 10.0), 10)
				run.say("Out come the stars")
		MIRROR:
			horde.burst(p, 1, 16, 9.0, Color("d8f4ff"), 0.4, 0.8)
			Sfx.play_at("cymbal", p, 1.6, 2.0)
