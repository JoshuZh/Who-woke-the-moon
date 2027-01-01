class_name Quirk
extends Node3D



const OWN: int = 43

const FOCUS: float = 1.3
const STREAK: float = 1.0
const REACH: float = 46.0
const MARKS: int = 30

const GRUDGE_MOST: float = 3.0
const GRUDGE_DMG: float = 0.55

const CARS_MOST: int = 24

const SHELL: float = 10.0
const REGROW: float = 11.0
const MENDS: float = 90.0
const NERVE_MOST: int = 25
const NERVE_DMG: float = 0.07

const BRIGHT: float = 0.75
const WAX_BASE: float = 0.10
const WAX_HP: float = 0.0008
const TOOT_CARS: int = 2
const TOOT_SOAK: float = 0.65
const CAR_BASE: int = 9
const CAR_STEP: int = 4
const MELTS: float = 0.013
const STUB: float = 0.4

var run: Run
var horde: Horde
var hero: Hero
var id: String = ""
var gun: bool = false
var firing: bool = false
var eye: = Transform3D()
var seen: bool = false
var aim_at: = Vector3.ZERO
var aim_id: int = -1
var streak: float = 0.0
var marks: Dictionary = {}
var grudge: float = 0.0
var train: Train
var flock: Flock
var tuck: Tortoise
var heat: float = 0.0
var coal: int = 0
var nerve: int = 0
var spin: float = 0.0
var _tick: float = 0.0
var _graze: float = 0.0
var _glue: float = 0.0
var _whole: float = 0.0
var _said: bool = false


func setup(r: Run) -> void:
	run = r
	horde = r.horde
	hero = r.hero
	id = hero.data["id"]
	gun = id == "bill"
	train = Train.new()
	train.setup(run, true)
	add_child(train)
	flock = Flock.new()
	flock.setup(run, true)
	add_child(flock)
	if id == "tuck":
		tuck = Tortoise.new(r)
	if id == "toot":
		train.cars = TOOT_CARS
	if id == "shep":
		flock.many = 6
	if id == "ben":
		hero.dodged.connect(func() -> void: brave(2))





func power() -> float:
	match id:
		"bill": return FOCUS + STREAK * streak
		"bruno": return 1.0 + GRUDGE_DMG * grudge
		"toot": return 1.0 + 0.25 * heat
		"ben": return 1.6 + 0.3 * (shells_most() - shells()) + NERVE_DMG * nerve
		"wick": return 1.0 + BRIGHT * maxf(0.0, 1.0 - part())
		"tuck": return Tortoise.SOFT
	return 1.0


func part() -> float:
	return clampf(hero.hp / maxf(1.0, run.stat["hp"]), 0.0, 1.0)



func tall() -> float:
	return lerpf(0.74, 1.1, part()) if id == "wick" and hero.alive else 1.0


func hurry() -> float:
	return 0.02 * nerve if id == "ben" else 0.0



func recount(s: Dictionary) -> void:
	if id != "ben":
		return
	var over: float = maxf(0.0, s["hp"] - 100.0)
	s["dmg"] += over * 0.006 + maxf(0.0, s["armor"]) * 0.012
	s["armor"] = 0.0
	s["hp"] = SHELL * (4.0 + minf(2.0, floorf(over / 120.0)))


func shells() -> int:
	return clampi(int(hero.hp / SHELL + 0.01), 1 if hero.alive else 0, 9)
func shells_most() -> int:
	return int(run.stat["hp"] / SHELL + 0.01)



func mend() -> float:
	return {"ben": 0.5, "wick": 0.4}.get(id, 1.0)



func heart(x: float) -> float:
	return SHELL * 0.5 if id == "ben" else x





func drive(dir: Vector3) -> Vector3:
	return hero.face if id == "toot" and hero.alive and hero.arriving <= 0.0 and dir.length() < 0.1 else dir


func pace() -> float:
	return (1.0 + 0.5 * heat) * (1.45 if hero.act == "toot" else 1.0) if id == "toot" else 1.0





func taken(d: float, raw: float, kind: int = 0) -> float:
	match id:
		"tuck": return tuck.taken(d, kind)
		"bruno":
			var was: float = grudge
			grudge = minf(GRUDGE_MOST, grudge + raw / run.stat["hp"] * (2.0 if hero.act == "bruno2" else 1.0))
			if was < GRUDGE_MOST and grudge >= GRUDGE_MOST:
				run.say("Bruno has had enough. Give it back!")
				Sfx.play("gong", 1.3, -6.0)
			_answer(raw)
			return d * (0.15 if hero.act == "bruno2" else 0.6)
		"toot":
			if train.cars > 0 and d > run.stat["hp"] * 0.1:
				_lose_car()
				return d * TOOT_SOAK
		"ben":
			_crack()
			return SHELL
	return d



func rest() -> float:
	return {"bruno": 0.12, "ben": 2.0, "tuck": 0.18}.get(id, 0.22)



func _answer(raw: float) -> void:
	var r: float = (3.4 + 0.5 * grudge) * run.stat["size"]
	horde.area(hero.pos, r, clampf(raw / run.foe_dmg(), 3.0, 40.0) * 3.2 * run.skill_power(), OWN, 7.0)
	run.fx.ring(hero.pos, r, Color("ff5a4a"), 0.25)
	Sfx.busy("slam", 1.5, -9.0)


func _crack() -> void:
	var r: float = 8.5 * run.stat["size"]
	horde.area(hero.pos, r, 110.0 * run.skill_power(), OWN, 24.0)
	horde.clear_bolts(hero.pos, r)
	run.fx.ring(hero.pos, r, Color("fff0b0"), 0.5)
	horde.burst(hero.pos + Vector3(0, 0.9, 0), 1, 26, 10.0, Color("fff6e4"), 0.26, 0.9)
	horde.burst(hero.pos + Vector3(0, 0.9, 0), 2, 14, 7.0, Color("ffb52e"), 0.3, 0.6)
	nerve = 0
	Sfx.play("pop", 0.55, 2.0)
	Sfx.play("needle", 0.5, 0.0)
	var left: int = shells() - 1
	if left >= 2:
		run.say("Crack! The more he is cracked, the harder he hits")
	elif left == 1:
		run.say("One shell left")


func _lose_car() -> void:
	var at: Vector3 = train.last()
	train.cars -= 1
	var r: float = 4.0 * run.stat["size"]
	horde.area(at, r, 45.0 * run.skill_power(), OWN, 12.0)
	run.fx.ring(at, r, Color("ff9a5a"), 0.35)
	horde.burst(at + Vector3(0, 0.6, 0), 1, 16, 9.0, Color("e8344a"), 0.28, 0.8)
	Sfx.busy("bang", 1.2, -6.0, at)



func brave(by: int) -> void:
	nerve = mini(NERVE_MOST, nerve + by)
	if nerve == NERVE_MOST:
		run.heard.emit("nerve", nerve)




func step(dt: float, input: Dictionary) -> void:
	_tick -= dt
	firing = gun and bool(input.get("fire", false)) and hero.alive
	if gun or run.items.has("magnifier"):
		_look()
	match id:
		"bill":
			if firing:
				streak = minf(1.0, streak + dt / 7.0) if aim_id >= 0 else maxf(0.0, streak - dt / 2.0)
			else:
				streak = maxf(0.0, streak - dt / 12.0)
		"bruno":
			if hero.calm > 4.0:
				grudge = maxf(0.0, grudge - dt * 0.06)
		"toot":
			var fast: bool = hero.v_flat() > run.stat["speed"] * 0.8
			heat = clampf(heat + (dt / 8.0 if fast else - dt / 1.5), 0.0, 1.0)
			_ram()
		"ben":
			_whole = _whole + dt if hero.calm > 0.5 and hero.alive and hero.hp < run.stat["hp"] else 0.0
			_glue = minf(SHELL * 0.2, _glue + dt * SHELL / 12.0)
			if _whole >= REGROW:
				_whole = 0.0
				hero.heal(SHELL)
				run.fx.ring(hero.pos, 2.4, Color("fff6e4"), 0.5)
				Sfx.play("heart", 0.8, -3.0)
				run.say("A shell has grown back")
			_graze -= dt
			if _graze <= 0.0 and hero.safe <= 0.0 and hero.v_flat() > run.stat["speed"] * 0.7 and horde.nearest(hero.pos + Vector3(0, 0.8, 0), 1.5) >= 0:
				_graze = 0.3
				brave(1)
		"wick":
			if hero.alive and hero.arriving <= 0.0 and part() > STUB and run.crowded():
				hero.hp = maxf(run.stat["hp"] * STUB, hero.hp - run.stat["hp"] * MELTS * dt)
	if tuck != null:
		tuck.step(dt)
	flock.step(dt, hero.pos, hero.alive)
	if flock.tight > 0.0:
		horde.clear_bolts(hero.pos, 3.6 * run.stat["size"])
	train.toy = 3 * run.much("toytrain")
	train.step(dt)



func _look() -> void:
	var from: Vector3 = eye.origin if seen else hero.pos + Vector3(0, 2.1, 0) - hero.look * 7.0
	var d: Vector3 = - eye.basis.z.normalized() if seen else hero.look
	var s: float = maxf(0.0, (hero.pos + Vector3(0, 1, 0) - from).dot(d)) + 0.6
	var end: float = s + REACH
	aim_id = -1
	while s < end:
		var p: Vector3 = from + d * s
		var near: int = horde.nearest(p, 0.45 + s * 0.022)
		if near >= 0:
			aim_id = near
			aim_at = horde.foe_pos(near)
			return
		var g: float = horde.ground(p.x, p.z)
		if p.y < g:
			aim_at = Vector3(p.x, g + 0.5, p.z)
			aim_id = horde.nearest(aim_at, 0.9)
			if aim_id >= 0:
				aim_at = horde.foe_pos(aim_id)
			return
		s += 0.8
	aim_at = from + d * end



func way() -> Vector3:
	var v: Vector3 = aim_at - (hero.pos + Vector3(0, 0.95, 0))
	return v.normalized() if v.length() > 0.8 else hero.look



func spot(r: float) -> Vector3:
	var v: = Vector3(aim_at.x - hero.pos.x, 0, aim_at.z - hero.pos.z).limit_length(r)
	var at: Vector3 = hero.pos + v
	at.y = horde.ground(at.x, at.z)
	return at



func pick(reach: float, cosine: float) -> int:
	if aim_id >= 0 and horde.foe_alive(aim_id):
		return aim_id
	var d: Vector3 = way()
	var flat: = Vector3(d.x, 0, d.z).normalized()
	var best: int = -1
	var most: float = cosine
	for f: int in horde.nearest_n(hero.pos, reach, 80):
		var to: Vector3 = horde.foe_pos(f) - hero.pos
		to.y = 0.0
		var k: float = to.normalized().dot(flat)
		if k > most:
			most = k
			best = f
	return best




func died() -> void:
	if id == "wick" and hero.alive:
		hero.hp = minf(run.stat["hp"], hero.hp + WAX_BASE + run.stat["hp"] * WAX_HP)
	if id == "ben" and hero.alive and hero.hp < run.stat["hp"]:
		var bit: float = minf(SHELL / MENDS, _glue)
		_glue -= bit
		hero.hp = minf(run.stat["hp"], hero.hp + bit)
	if id == "shep" and flock.many < Flock.MOST:
		coal += 1
		if coal >= next_lamb():
			coal = 0
			flock.many += 1
			Sfx.busy("pop", 1.7, -8.0)
			run.heard.emit("flock", flock.many)
			if not _said:
				_said = true
				run.say("A bad dream less, a lamb more")
	if id != "toot" or train.cars >= CARS_MOST:
		return
	coal += 1
	if coal >= next_car():
		coal = 0
		train.cars += 1
		Sfx.busy("honk", 1.9, -8.0)
		if not _said:
			_said = true
			run.say("Another wagon! Drive a ring round the crowd and bite your own tail")


func next_lamb() -> int:
	return 6 + 2 * flock.many


func next_car() -> int:
	return CAR_BASE + CAR_STEP * train.cars



func _ram() -> void:
	if _tick > 0.0 or not hero.alive or hero.arriving > 0.0:
		return
	_tick = 0.12
	var full: bool = hero.act == "toot"
	var v: float = hero.v_flat()
	if v < 5.0:
		return
	var r: float = (2.5 if full else 1.5) * run.stat["size"]
	var ahead: Vector3 = Vector3(hero.vel.x, 0, hero.vel.z).normalized()
	horde.area(hero.pos + ahead * 1.0 + Vector3(0, 0.6, 0), r, (26.0 if full else 7.0) * v / 12.0 * run.skill_power(), OWN, 15.0 if full else 8.0)
	if full or heat > 0.6:
		horde.burst(hero.pos + Vector3(0, 2.0, 0) - ahead * 0.2, 0, 2 if full else 1, 2.0, Color(1, 1, 1, 0.75), 0.6, 0.7)



func ring_closed(line: PackedVector3Array) -> void:
	var flat: PackedVector2Array = []
	var mid: = Vector3.ZERO
	for p: Vector3 in line:
		flat.append(Vector2(p.x, p.z))
		mid += p / line.size()
	var far: float = 0.0
	for p: Vector3 in line:
		far = maxf(far, p.distance_to(mid))
	var inside: int = 0
	var hit: float = (70.0 + 9.0 * line.size()) * run.skill_power()
	for f: int in horde.nearest_n(mid, far + 1.0, 400):
		var p: Vector3 = horde.foe_pos(f)
		if Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), flat):
			inside += 1
			if inside <= 20:
				run.fx.beam(p + Vector3(0, 7.0, 0), p, 0.7, Color("ffe45c"), 0.22)
			horde.strike(f, hit, OWN, 3.0)
	for k: int in line.size():
		run.fx.beam(line[k] + Vector3(0, 0.8, 0), line[(k + 1) % line.size()] + Vector3(0, 0.8, 0), 0.6, Color("ffe45c"), 0.4)
	run.heard.emit("ring", inside)
	if inside == 0:
		return
	horde.toss(mid, far * 0.8, 9.0)
	run.fx.ring(mid, far, Color("fff0a0"), 0.6)
	run.shake(clampf(0.25 + inside * 0.012, 0.25, 0.8))
	Sfx.play("honk", 0.6, 0.0)
	Sfx.play("bang", 0.8, -2.0)
	coal += inside / 4




func first() -> void:
	var size: float = run.stat["size"]
	match id:
		"tuck": tuck.first()
		"bill":
			hero.act = "bill"
			hero.skill_on = 2.2 * run.stat["dur"]
			hero.guard(0.8)
			marks.clear()
			Sfx.play("gong", 1.8, -6.0)
			run.say("High Noon: look at everybody")
		"bruno":
			var p: float = run.skill_power()
			var g: float = grudge
			var r: float = (5.5 + 3.0 * g) * size
			grudge = 0.0
			run.heard.emit("grudge", g / GRUDGE_MOST)
			horde.area(hero.pos, r, (45.0 + 210.0 * g) * p, OWN, 14.0 + 6.0 * g)
			horde.toss(hero.pos, r * 0.8, 5.0 + 4.0 * g)
			hero.heal(run.stat["hp"] * 0.14 * g)
			hero.guard(0.5)
			for k: int in 3:
				run.fx.ring(hero.pos, r * (1.0 - 0.28 * k), [Color("ff4a3a"), Color("ffb52e"), Color("fff6d0")][k], 0.5 - 0.08 * k)
			horde.burst(hero.pos + Vector3(0, 0.8, 0), 2, 20 + int(16.0 * g), 10.0 + 4.0 * g, Color("ffb52e"), 0.35, 0.7)
			run.shake(0.3 + 0.25 * g)
			Sfx.play("slam", 1.1 - 0.12 * g, 0.0)
			if g > 1.0:
				Sfx.play("bang", 0.7, 0.0)
		"toot":
			hero.act = "toot"
			hero.skill_on = 3.0 * run.stat["dur"]
			hero.guard(hero.skill_on + 0.2)
			heat = 1.0
			Sfx.play("honk", 1.4, 1.0)
			Sfx.play("steam", 0.7, 0.0)
		"ben":
			hero.act = "ben"
			hero.skill_on = 1.25 * run.stat["dur"]
			hero.guard(hero.skill_on + 0.35)
			Sfx.play("roll", 1.4, 0.0)
		"shep":
			flock.out_ = 1.5 * run.stat["dur"]
			flock.tight = 0.0
			flock.way = Vector3(hero.look.x, 0, hero.look.z).normalized()
			run.fx.cone(hero.pos, flock.way, 9.0 * size, 0.7, Color("fff6ff"), 0.4)
			Sfx.play("honk", 2.2, -4.0)
			Sfx.play("whoosh", 0.8, 0.0)
		"wick":
			var pw: float = run.skill_power()
			var r: float = 7.6 * size
			hero.hp = maxf(minf(hero.hp, maxf(1.0, run.stat["hp"] * 0.04)), hero.hp - run.stat["hp"] * 0.1)
			horde.area(hero.pos, r, 78.0 * pw, OWN, 13.0)
			horde.clear_bolts(hero.pos, r)
			horde.fire(hero.pos, Vector3.ZERO, {"r": r * 0.55, "dmg": 9.0 * pw, "life": 2.6 * run.stat["dur"], "flags": Arsenal.H["PUDDLE"], "kind": Arsenal.SHOTS.find("lava"), "weapon": OWN, "tick": 0.4})
			for k: int in 2:
				run.fx.ring(hero.pos, r * (1.0 - 0.35 * k), [Color("ff8a2e"), Color("fff2a8")][k], 0.45)
			horde.burst(hero.pos + Vector3(0, 0.9, 0), 2, 26, 11.0, Color("ffae3a"), 0.38, 0.6)
			run.shake(0.3)
			Sfx.play("bang", 0.8, -2.0)
			Sfx.play("steam", 1.2, -4.0)


func second() -> void:
	var size: float = run.stat["size"]
	var p: float = run.skill_power()
	match id:
		"tuck": tuck.second()
		"bill": _trick(p, size)
		"bruno":
			hero.act = "bruno2"
			hero.skill_on = 3.0 * minf(1.5, run.stat["dur"])
			hero.safe = 0.0
			horde.area(hero.pos, 9.0 * size, 14.0 * p, OWN, 0.0)
			run.fx.ring(hero.pos, 16.0 * size, Color("ff7a5a"), 0.7)
			Sfx.play("honk", 0.5, 0.0)
		"toot": _uncouple(p, size)
		"shep":
			flock.tight = 4.0 * run.stat["dur"]
			flock.out_ = 0.0
			horde.area(hero.pos, 5.0 * size, 20.0 * p, OWN, 16.0)
			run.fx.ring(hero.pos, 5.0 * size, Color("9fe8ff"), 0.45)
			Sfx.play("hover", 1.9, 6.0)
			Sfx.play("boing", 1.5, -4.0)
		"wick":
			hero.act = "wick2"
			hero.skill_on = 1.1 * minf(1.5, run.stat["dur"])
			hero.guard(hero.skill_on + 0.35)
			horde.burst(hero.pos + Vector3(0, 0.9, 0), 0, 16, 5.0, Color(0.75, 0.72, 0.85, 0.85), 1.0, 0.8)
			Sfx.play("whoosh", 1.5, 0.0)
		"ben":
			var flat: = Vector3(hero.look.x, 0, hero.look.z).normalized()
			var at: Vector3 = hero.pos + flat * 5.0
			at.y = horde.ground(at.x, at.z)
			var r: float = 4.8 * size
			horde.fire(at, Vector3.ZERO, {"r": r, "dmg": 15.0 * p, "life": 4.0 * run.stat["dur"], "flags": Arsenal.H["PUDDLE"], "kind": Arsenal.SHOTS.find("yolk"), "weapon": OWN, "tick": 0.35})
			horde.daze(at, r, 0.4, 4.0)
			horde.burst(at + Vector3(0, 0.5, 0), 2, 20, 8.0, Color("ffb52e"), 0.3, 0.7)
			run.fx.ring(at, r, Color("ffcf3f"), 0.5)
			Sfx.play("splash", 0.9, 0.0)



func _trick(p: float, size: float) -> void:
	var from: Vector3 = hero.pos + Vector3(0, 1.1, 0)
	var sure: bool = aim_id >= 0
	var f: int = pick(34.0, 0.8)
	var line: PackedVector3Array = [from]
	if f >= 0:
		var hops: PackedVector3Array = horde.chain(horde.foe_pos(f), 0.6, 9.0 * size, 9 + 2 * int(run.stat["count"]), 58.0 * p, OWN)
		line.append_array(hops if hops.size() < 2 else hops.slice(1))
	else:
		line.append(aim_at)
	run.fx.path(line, Color("ffe45c"), 0.5)
	for k: int in range(1, line.size()):
		var at: Vector3 = line[k]
		run.arms.later(0.03 * k, func() -> void:
			horde.area(at, 1.9 * size, 18.0 * p, OWN, 9.0)
			horde.burst(at, 2, 5, 7.0, Color("ffe45c"), 0.25, 0.35)
			Sfx.busy("pop", 0.9 + 0.08 * k, -7.0, at))
	if sure:
		hero.waits[1] *= 0.5
	Sfx.play("pop", 0.6, 2.0)



func _uncouple(p: float, size: float) -> void:
	var places: PackedVector3Array = train.places()
	var many: int = clampi(ceili(train.cars * 0.5), 1, 12)
	for k: int in many:
		var i: int = places.size() - 1 - k
		var at: Vector3 = (places[i] if i >= 0 else hero.pos - hero.face * 1.5) + Vector3(0, 0.6, 0)
		var f: int = horde.any(at, 15.0)
		var to: Vector3 = (horde.foe_pos(f) if f >= 0 else at + hero.face * 9.0) - at
		var t: float = clampf(Vector2(to.x, to.z).length() / 17.0, 0.3, 1.0)
		horde.fire(at, Vector3(to.x / t, to.y / t + 12.0 * t, to.z / t), {"r": 0.8, "dmg": 78.0 * p, "life": 2.4, "grav": 24.0, "blast": 4.2 * size, "flags": Arsenal.H["BLAST"], "kind": Arsenal.SHOTS.find("wagon"), "weapon": OWN, "knock": 14.0, "scale": 0.95, "plain": true})
	train.cars = maxi(0, train.cars - many)
	Sfx.play("lob", 0.6, 0.0)
	Sfx.play("steam", 1.2, -2.0)



func tick(act: String, dt: float) -> void:
	var p: float = run.skill_power()
	var size: float = run.stat["size"]
	match act:
		"tuck", "tuck2": tuck.tick(act, dt)
		"bill":
			if hero._slide_hit <= 0.0 and hero.skill_on > 0.0:
				hero._slide_hit = 0.08
				horde.daze(hero.pos, 30.0, 0.0, 0.5)
				var d: Vector3 = way()
				var flat: = Vector3(d.x, 0, d.z).normalized()
				for f: int in horde.nearest_n(hero.pos, 36.0, 120):
					var to: Vector3 = horde.foe_pos(f) - hero.pos
					to.y = 0.0
					var had: int = int(marks.get(f, 0))
					var big: bool = run.boss != null and f == run.boss.id
					if marks.size() >= MARKS or had >= (8 if big else 1) or to.normalized().dot(flat) < 0.965 - 0.5 / maxf(4.0, to.length()):
						continue
					marks[f] = had + 1
					Sfx.busy("needle", 1.2 + 0.02 * marks.size(), -9.0)
			if hero.skill_on <= 0.0:
				_noon(p, size)
		"bruno2":
			horde.pull(hero.pos, 17.0 * size, 46.0 * dt)
			if hero._slide_hit <= 0.0:
				hero._slide_hit = 0.35
				run.fx.ring(hero.pos, 16.0 * size * clampf(hero.skill_on / 3.0, 0.2, 1.0), Color("ff7a5a"), 0.35)
		"wick2":
			horde.burst(hero.pos + Vector3(0, 0.8, 0), 0, 1, 1.5, Color(0.72, 0.7, 0.84, 0.8), 0.8, 0.6)
			if hero._slide_hit <= 0.0 and hero.skill_on > 0.0:
				hero._slide_hit = 0.12
				horde.area(hero.pos + Vector3(0, 0.6, 0), 2.2 * size, 15.0 * p, OWN, 5.0)
			if hero.skill_on <= 0.0:
				horde.area(hero.pos, 5.4 * size, 70.0 * p, OWN, 15.0)
				hero.heal(run.stat["hp"] * 0.06)
				run.fx.ring(hero.pos, 5.4 * size, Color("ffb84a"), 0.4)
				horde.burst(hero.pos + Vector3(0, 1.4, 0), 2, 16, 8.0, Color("ffd23e"), 0.3, 0.5)
				Sfx.play("spark", 0.8, 0.0)
		"ben":
			if hero._slide_hit <= 0.0 and hero.skill_on > 0.0:
				hero._slide_hit = 0.1
				var hit: int = horde.area(hero.pos + Vector3(0, 0.6, 0), 2.3 * size, 24.0 * p, OWN, 10.0)
				brave(mini(hit, 2))
				horde.burst(hero.pos, 0, 2, 3.0, Color(1, 0.98, 0.92, 0.7), 0.5, 0.4)
			if hero.skill_on <= 0.0:
				horde.area(hero.pos, 5.2 * size, 62.0 * p, OWN, 15.0)
				run.fx.ring(hero.pos, 5.2 * size, Color("fff6e4"), 0.4)
				Sfx.play("slam", 1.5, -4.0)



func _noon(p: float, size: float) -> void:
	var k: int = 0
	for f: int in marks:
		for n: int in int(marks[f]):
			run.arms.later(0.035 * k, func() -> void:
				if not horde.foe_alive(f):
					return
				var at: Vector3 = horde.foe_pos(f)
				run.fx.beam(hero.pos + Vector3(0, 1.2, 0), at, 0.45, Color("fff0a0"), 0.14)
				horde.strike(f, 105.0 * p, OWN, 12.0)
				horde.area(at, 1.7 * size, 24.0 * p, OWN, 4.0)
				horde.burst(at, 2, 6, 8.0, Color("ffe45c"), 0.28, 0.4)
				hero.puppet.throw()
				Sfx.busy("bang", 1.7, -6.0))
			k += 1
	run.heard.emit("noon", marks.size())
	marks.clear()
	if k > 0:
		run.shake(0.35)




func draw(delta: float) -> void:
	train.draw(delta)
	flock.draw(delta)
	if tuck != null:
		tuck.draw(delta)
	spin = fmod(spin + delta * hero.v_flat() * 0.9, TAU) if hero.act == "ben" else 0.0



func gauge() -> Array:
	match id:
		"tuck": return tuck.gauge()
		"bill": return [streak, Color("ffd23e"), "Never missed: +%d%%" % roundi(STREAK * streak * 100.0) if streak > 0.01 else "Hold %s to shoot" % LocalInput.name_of("fire")]
		"bruno": return [grudge / GRUDGE_MOST, Color("ff5a3a"), "Grudge: +%d%%" % roundi(grudge * GRUDGE_DMG * 100.0)]
		"toot": return [float(coal) / next_car() if train.cars < CARS_MOST else 1.0, Color("6a8aff"), "%d wagons" % train.cars if train.cars != 1 else "1 wagon"]
		"ben": return [float(nerve) / NERVE_MOST, Color("ffb52e"), "Nerve: +%d%%" % roundi(nerve * NERVE_DMG * 100.0)]
		"shep": return [float(coal) / next_lamb() if flock.many < Flock.MOST else 1.0, Color("b8d0ff"), "%d lambs" % flock.many if flock.many != 1 else "1 lamb"]
		"wick": return [1.0 - part(), Color("ff9a3a"), "Burning bright: +%d%%" % roundi(BRIGHT * (1.0 - part()) * 100.0)]
	return []



func gather() -> void:
	marks.clear()
	aim_id = -1
	train.gather()
	flock.gather()
