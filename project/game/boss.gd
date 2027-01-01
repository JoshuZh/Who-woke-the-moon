class_name Boss
extends RefCounted




const RUN: float = 27.0
const PACE: float = 0.94
const WARN: float = 1.08
const CHAIN: float = 0.38
const LEAD: float = 34.0
const QUICK_FROM: float = 14.0
const QUICK_MOST: float = 0.2
const CUT: int = 64

func hits() -> float:
	return minf(1.28 if kind != 15 else 0.98, 0.64 + 0.15 * run.deep()) * (0.85 if run.deep() == 0 and float(run.level_def["dmg"]) > 1.1 else 1.0)

const HEALTH: float = 1.12

var run: Run
var horde: Horde
var kind: int
var id: int = -1
var at: Vector3
var state: String = "wait"
var t: float = 1.6
var n: int = 0
var last: String = ""
var phase: int = 0
var spin: float = 0.0
var aim_: = Vector3.FORWARD
var _lane: MeshInstance3D
var hands: Array[MeshInstance3D] = []
var hand_to: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var hand_t: PackedFloat32Array = [0.0, 0.0]
var body: MeshInstance3D
var beam: MeshInstance3D
var beam_a: float = 0.0
var glare: float = 0.0
var chained: int = 0
var _chain: bool = false
var _flash: float = 0.0
var _flash_at: float = -9.0
var _phase_was: int = 0
var _hp: float = 1.0
var _center: Vector3
var sky: BossSky
var own: BossSign
var second: BossSecond
var form: int = 0
var turned: float = 0.0
var _bend: float = 0.0
var _way: float = 0.0
var _lap: float = 0.0
var _cut: float = 0.0
var _aloft: float = 0.0
var _swats: float = 0.0
const RIM: float = 5.0
var _enter: float = 1.5
const FROM_BELOW: PackedInt32Array = [13, 19, 46, 64]
const FROM_ABOVE: PackedInt32Array = [18, 49, 50]


func _init(r: Run, k: int, where: Vector3) -> void:
	run = r
	horde = r.horde
	kind = k
	t = 4.0 if run.deep() <= 1 else 2.5
	_center = where
	var to: Vector3 = (run.prey_pos() - where)
	to.y = 0.0
	var p: Vector3 = where - to.normalized() * 11.0 if to.length() > 1.0 else where + Vector3(0, 0, -11)
	p.y = horde.ground(p.x, p.z) + (30.0 if k in [15, 20] else 0.0 if k in FROM_BELOW or k in FROM_ABOVE else 24.0)

	id = horde.spawn(k, p, run.foe_hp() * grown(HP_BY) / sqrt(run.rouse(0.14)) * (0.72 + run.minutes() * 0.045) * (HEALTH if run.deep() > 0 else 0.92) * pow(0.55, run.much("wrongname")) / (1.35 if run.items.has("wrongname") else 1.0) * (1.7 if k == 15 else 1.0) * run.night.boss_hp() * (1.0 - 0.1 * run.star("point3")), run.bite() * grown(DMG_BY, "dmg") * hits() * run.night.boss_dmg(), 1.0, 1.0, 0, true)
	at = p
	sky = BossSky.new(self)
	own = BossSign.new(self)
	if BossSecond.turns(run, k):
		second = BossSecond.new(self)
		horde.foe_spare(id, second.def["at"])
	_court(where)
	_setup()



const HP_BY: PackedFloat32Array = [2600.0, 4200.0, 6200.0, 14000.0, 32000.0, 42000.0]
const DMG_BY: PackedFloat32Array = [22.0, 26.0, 30.0, 32.0, 34.0, 36.0]
const STEADY: float = 0.03
const HEALS: float = 0.4
var _shrugged: bool = false
var _room: float = STEADY * 3.0
func grown(ladder: PackedFloat32Array, what: String = "hp") -> float:
	return maxf(1.0, ladder[mini(run.deep(), ladder.size() - 1)] / float(f()[what]))



func _court(where: Vector3) -> void:
	if _guest() or id < 0:
		return
	horde.daze(where, 48.0, 2.6, 0.0)
	var crew: Array = (run.here().get("crew", {}) as Dictionary).get(kind, run.here()["foes"])
	for k: int in 8:
		var a: float = TAU * k / 8.0
		var p: = Vector3(where.x + sin(a) * 9.0, 0, where.z + cos(a) * 9.0)
		run.add_foe(crew[k % mini(3, crew.size())][0], Vector3(p.x, horde.ground(p.x, p.z), p.z))



func _arrive(dt: float) -> void:
	var was: float = _enter
	_enter -= dt
	if not (kind in FROM_BELOW or kind in FROM_ABOVE):
		return
	var x: float = clampf(_enter / 1.5, 0.0, 1.0)
	horde.foe_sink(id, (11.0 if kind in FROM_BELOW else -30.0) * x * x)
	if fmod(was, 0.1) < fmod(_enter, 0.1):
		run.shake(0.35)
		horde.burst(at, 0 if kind in FROM_ABOVE else 1, 4, 7.0, f()["blood"], 0.6, 0.7)
	if _enter <= 0.0:
		run.shake(0.9)
		Sfx.play_at("roar", at, 0.7, 6.0)
		run.fx.ring(at, 12.0, f()["blood"], 0.6)


func _setup() -> void:
	if kind == 15:
		_moon()


func f() -> Dictionary:
	if form == 0:
		return Db.FOES[kind]
	return Db.FOES[Db.at(Db.FOES, second.def["to"])] if kind != 15 else _far


var _far: Dictionary = Db.FOES[15].merged({"name": BossSecond.WHO["moon"]["name"], "title": BossSecond.WHO["moon"]["title"], "blood": Color("b08aff")}, true)



func born() -> String:
	return Db.FOES[kind]["id"]



func become(to_form: int) -> void:
	if form == to_form:
		return
	if second == null:
		second = BossSecond.new(self)
	form = to_form
	horde.foe_turn(id, Db.at(Db.FOES, second.def["to"]) if kind != 15 else 15)
	horde.foe_spare(id, 0.0)
	_hp = hp()
	phase = 1
	own.done = maxi(own.done, 1)
	second.up()


func dmg(x: float = 1.0) -> float:
	return float(f()["dmg"]) * run.foe_dmg() * hits() * x * run.night.boss_dmg()
func hp() -> float:
	return horde.foe_hp(id)



func part() -> float:
	if second == null:
		return hp()
	var cut: float = second.def["at"]
	return hp() / cut if form == 1 else (hp() - cut) / (1.0 - cut)


const TIRED: float = 90.0
var _yawned: bool = false


func horde_shut() -> bool:
	return state == "turn" or hp() < 0.03



func shut_words() -> String:
	if state.begins_with("sign_") and state != "sign_boil":
		return BossSign.WHO[born()][2]
	return "Nothing hurts it while it changes" if state == "turn" else ""


func step(dt: float) -> void:
	if not horde.foe_alive(id):
		return
	at = horde.foe_pos(id) - Vector3(0, float(f()["height"]) * 0.5, 0)
	_fence(dt)
	if _enter > 0.0:
		_arrive(dt)
	if run.moon != null and run.moon.looking() and not run.moon.off() and _enter <= 0.0:
		_hp = hp()
		_still(dt)
		return
	if run.boss_time > TIRED and run.co == null and not horde_shut():
		horde.foe_heal(id, - dt * 0.009)
		if not _yawned:
			_yawned = true
			run.say("%s is getting tired" % Db.FOES[kind]["name"])
	t -= dt * PACE
	spin += dt * PACE
	_room = minf(_room + STEADY * dt, STEADY * 3.0)
	var now: float = hp()
	if now < _hp:
		if _flash < 0.2 and run.time - _flash_at >= 0.33:
			_flash = 1.0
			_flash_at = run.time
		if state != "dizzy":
			_room -= _hp - now
		if _room < 0.0:
			if now > 0.0 and run.co == null:
				horde.foe_heal(id, - _room * HEALS)
				now = hp()
				if not _shrugged:
					_shrugged = true
					var who: String = Db.FOES[kind]["name"]
					run.say("%s %s some of that off. Keep hitting" % [who, "shrug" if who in ["The Leftovers", "Hot and Cold"] else "shrugs"])
			_room = 0.0
	_hp = now
	if second == null:
		phase = 0 if now > 0.66 else 1 if now > 0.33 else 2
		if phase > _phase_was and not _guest() and _enter <= 0.0:
			run.punch(50)
		_phase_was = maxi(_phase_was, phase)
	else:
		phase = form + int(part() < 0.5)
	_watch(dt)
	var to: Vector3 = run.prey_pos() - at
	to.y = 0.0
	var d: Vector3 = to.normalized() if to.length() > 0.1 else aim_
	if second != null and form == 0 and state != "turn" and not _guest() and now <= float(second.def["at"]) + 0.0005:
		own.drop()
		second.fall()
	if state == "turn":
		second.turn(dt, d)
		_still(dt)
		return
	if own.due():
		own.begin()
	if state.begins_with("sign_"):
		if not _guest() or own.has_method(state.replace("sign_", "_")):
			own.act(dt, to, d)
		_still(dt)
		return
	if state == "dizzy":
		own.rest(dt, d)
		_still(dt)
		return
	if state.begins_with("sky_"):
		if not _guest() or sky.has_method("_" + state):
			sky.act(dt, to, d)
		_still(dt)
		return
	sky.support(dt)
	_cut_off(dt)
	_swat(dt)
	if form == 0:
		_act(dt, to, d)
	else:
		second.act(dt, to, d)
		if kind == 15:
			_still(dt)



func _watch(dt: float) -> void:
	var v: Vector3 = run.prey_vel()
	var fast: float = Vector2(v.x, v.z).length()
	var way: float = atan2(v.x, v.z)
	if fast > 4.0:
		_bend = lerpf(_bend, clampf(angle_difference(_way, way) / maxf(dt, 0.001), -2.2, 2.2), 1.0 - exp(- dt * 4.0))
	else:
		_bend = lerpf(_bend, 0.0, 1.0 - exp(- dt * 6.0))
	_way = way
	var near: bool = Vector2(run.prey_pos().x - at.x, run.prey_pos().z - at.z).length() < 48.0
	_lap = clampf(_lap + (dt if fast > 15.5 and near else - dt * 1.5), 0.0, 4.0)


const TALL: int = 32

func wide() -> float:
	return minf(1.42, 1.12 + 0.07 * run.deep()) * (0.9 if float(run.level_def["dmg"]) < 0.6 else 1.0)



func mark(p: Vector3, r: float, delay: float, life: float, hurts: float, kind_: int) -> void:
	if hurts <= 0.0 and delay >= 0.5:
		_ring = [p, r, run.time + delay]
	elif hurts > 0.0 and delay <= 0.05:
		if not _ring.is_empty() and absf(float(_ring[1]) - r) < 0.01 and float(_ring[2]) > run.time - 2.0 and float(_ring[2]) < run.time + 1.5:
			p = _ring[0]
			delay = maxf(delay, float(_ring[2]) - run.time)
		else:
			delay = Warn.REACT + r * wide() / Warn.slowest()
		_ring = []
	run.zone(p, r * wide(), delay, life, hurts, kind_ | (TALL if life < 0.6 else 0))
	if run.time >= _marked:
		_marked = run.time + 0.25
		Warn.mark_sound(p, r * wide())
		if run.warn != null:
			run.warn.mark_sounds += 1


var _marked: float = -9.0
var _ring: Array = []
const Warn = preload("res://game/warn.gd")


func grace_left() -> float:
	return maxf(0.0, t / PACE) if state == "wait" else 0.0



func _swat(dt: float) -> void:
	var h: Vector3 = run.prey_pos()
	var up: float = h.y - horde.ground(h.x, h.z)
	var solo_glide: bool = run.co == null and run.hero.gliding
	_swats -= dt
	if solo_glide and run.hero.v_flat() > 12.0:
		_aloft = maxf(0.0, _aloft - dt * 2.0)
		return
	_aloft = clampf(_aloft + (dt * (0.5 if solo_glide else 1.0) if up > 4.0 else - dt * 2.0), 0.0, 3.0)
	if _guest() or _aloft < 1.0 or _swats > 0.0 or state == "wait":
		return
	var secs: float = 0.72
	_swats = (1.25 - phase * 0.2) * (1.6 if float(run.level_def["dmg"]) < 0.6 or run.deep() == 0 else 1.0)
	var p: Vector3 = soon(secs, 0.95)
	p.y = maxf(horde.ground(p.x, p.z) + 2.5, h.y + clampf(run.prey_vel().y * secs * 0.5, -5.0, 6.0) + 0.8)
	run.zone(p, 2.9 * wide(), secs * WARN, 0.0, dmg(0.7), sky.mark + BossSky.AIR, true)
	Sfx.play_at("whoosh", p, 1.4, -5.0)



func quick() -> float:
	var v: Vector3 = run.prey_vel()
	return 1.0 + clampf((Vector2(v.x, v.z).length() - QUICK_FROM) / 40.0, 0.0, QUICK_MOST)




func _cut_off(dt: float) -> void:
	_cut -= dt
	if _guest() or _lap < 3.0 or _cut > 0.0 or state == "wait":
		return
	_cut = 3.2 - phase * 0.4
	run.volley += 1
	if not run.loop_told:
		run.loop_told = true
		run.say("It is onto your loop! Change direction")
	var secs: float = 0.85
	var mid: Vector3 = soon(secs, 1.0)
	var a: float = _way + _bend * secs
	var side: = Vector3(cos(a), 0, - sin(a))
	var open: float = 1.0 if run.rng.randf() < 0.5 else -1.0
	for k: int in 4 + int(phase == 2):
		run.zone(mid + side * open * (k * 3.6 - 3.0), 2.3, secs * WARN, 0.0, dmg(0.75), sky.mark, true)
		run.threats.back()["kind"] = sky.mark | CUT
		run.threats.back()["volley"] = run.volley
	Sfx.play_at("whoosh", mid, 1.2, -6.0)



func _still(dt: float) -> void:
	glare -= dt
	if not hands.is_empty():
		_hands(dt)


func _act(dt: float, to: Vector3, d: Vector3) -> void:
	match kind:
		12: _baaron(dt, to, d)
		13: _bed(dt, to, d)
		14: _clock(dt, to, d)
		15: _face(dt, to, d)



func _fence(dt: float) -> void:
	var p: Vector3 = World.within(at, RIM)
	if Vector2(at.x - p.x, at.z - p.z).length() < 0.05:
		return
	p.y = maxf(horde.ground(p.x, p.z), at.y - 14.0 * dt)
	horde.foe_move(id, p)
	at = p


func _go(v: Vector3, look: Vector3, s: int = 0) -> void:
	var fast: float = Vector2(v.x, v.z).length()
	var lunge: float = maxf(12.0, float(f()["speed"]) * PACE * 1.6)
	if fast > lunge and _asked <= lunge and v.y < 0.5 and _enter <= 0.0 and not state.begins_with("sign_") and state != "dive":
		_flash = 0.6
		Sfx.play_at("warn", at, 0.8, -6.0)
		horde.burst(at, 0, 8, 5.0, Color(1, 0.95, 0.88, 0.8), float(f()["radius"]) * 0.8, 0.35)
		if not _guest():
			_wind = run.time + Warn.LUNGE
			_wind_t = t
			var yaw: float = atan2(v.x, v.z)
			var far: float = minf(fast * 0.8, 24.0)
			var w: float = float(f()["radius"]) * 2.0
			run.fx.lane(at, yaw, far, w, Warn.LUNGE + 0.1)
			run.note_threat({"shape": "lane", "p": at, "yaw": yaw, "far": far, "r": w * 0.5 + 0.6, "fire": run.time + Warn.LUNGE, "until": run.time + Warn.LUNGE + 0.8, "hurts": 1.0, "kind": 0})
			if run.warn != null:
				run.warn.lunges += 1
	_asked = fast
	if run.time < _wind:
		t = _wind_t
		v = Vector3.ZERO
		s = 1
	var out: = Vector2(at.x, at.z)
	var near: float = out.length() - (World.EDGE - RIM - 5.0)
	if near > 0.0:
		var way: Vector2 = out.normalized()
		var off: float = maxf(0.0, v.x * way.x + v.z * way.y) * clampf(near / 5.0, 0.0, 1.0)
		v -= Vector3(way.x, 0, way.y) * off
	horde.foe_set(id, v, atan2(look.x, look.z), s)


var _asked: float = 0.0
var _wind: float = -9.0
var _wind_t: float = 0.0



func _tug(dt: float, speed: float) -> void:
	var to: Vector3 = run.hero.pos - at
	to.y = 0.0
	if to.length() > 3.0 and to.length() < 42.0 and run.hero.alive:
		run.hero.pos += to.normalized() * dt * speed


var _thrown: int = 0



func told() -> Array:
	return [state, t, n, spin, beam_a, aim_, own.mid, form]


func hear(l: Array) -> void:
	if l.size() != 8 or not l[7] is int or not l[0] is String or not l[5] is Vector3 or not l[6] is Vector3:
		return
	if state != l[0] or n > int(l[2]) + 1 or n < int(l[2]) - 1:
		n = l[2]
	if l[0] == "turn" and state != "turn":
		turned = 0.0
	if int(l[7]) == 1:
		become(1)
	state = l[0]
	t = l[1]
	spin = l[3]
	beam_a = l[4]
	aim_ = l[5]
	own.mid = l[6]



func soon(secs: float, skill: float = 0.85) -> Vector3:
	var v: Vector3 = run.prey_vel()
	var along: = Vector3(v.x, 0, v.z) * secs * skill
	var x: float = _bend * secs * skill
	if absf(x) > 0.05:
		along = (Vector3(v.x, 0, v.z).rotated(Vector3.UP, x) - Vector3(v.x, 0, v.z)).rotated(Vector3.UP, - PI / 2.0) / _bend
	var go: Vector3 = along.limit_length(LEAD)
	var p: Vector3 = run.prey_pos() + go
	return World.within(p, 6.0)



func ahead(speed: float, skill: float = 0.8) -> Vector3:
	var far: float = Vector2(run.prey_pos().x - at.x, run.prey_pos().z - at.z).length()
	var d: Vector3 = soon(minf(1.6, far / maxf(speed, 1.0)), skill) - at
	d.y = 0.0
	return d.normalized() if d.length() > 0.5 else aim_



func around(k: int, wide: float, secs: float) -> Vector3:
	match k % 3:
		0: return run.prey_pos()
		1: return soon(secs)
	return soon(secs * 0.6) + Vector3(run.rng.randf_range(- wide, wide), 0, run.rng.randf_range(- wide, wide))


func _guest() -> bool:
	return run.co != null and not run.co.host


func _next(list: PackedStringArray) -> void:
	if _guest():
		return
	var a: Array = Array(list) + Array(sky.moves)
	a.erase(last)
	state = a[run.rng.randi() % a.size()]
	last = state
	n = 0
	chained = 0 if not _chain else chained + 1
	_chain = false



func _breather(secs: float) -> void:
	state = "rest"
	_chain = chained < 1 + int(phase == 2) and run.rng.randf() < CHAIN + phase * 0.18
	t = 0.2 if _chain else secs * ((0.72 if run.deep() > 0 else 0.85) - phase * 0.12)



func _slope(from: Vector3) -> float:
	var to: Vector3 = run.prey_pos() + Vector3(0, 0.9 + clampf(run.prey_vel().y * 0.22, -1.5, 2.5), 0) - from
	return clampf(to.y / maxf(5.0, Vector2(to.x, to.z).length()), -0.35, 0.85)




func _throw(from: Vector3, d: Vector3, speed: float, hurts: float, kind_: int, r: float, life: float) -> void:
	speed *= quick()
	r *= lerpf(1.0, wide(), 0.8)
	run.bolt(from, Vector3(d.x, _slope(from), d.z) * speed, hurts, kind_, r, life, 0.0, 0.0, 0.0)
	run.shot_by_boss(life)
	_thrown += 1
	if _thrown % 2 == 0:
		if _thrown % 4 == 0:
			run.bolt(from, Vector3(d.x, _slope(from) + 0.36, d.z) * speed, hurts, kind_, r, minf(life, 3.0), 0.0, 0.0, 0.0)
		else:
			run.bolt(from, Vector3(d.x * speed, 7.5, d.z * speed), hurts, kind_, r * 1.15, minf(life, 3.0), 8.0, 0.0, 0.0)


func ring_of(count: int, kind_: int, speed: float, from: Vector3, turn: float = 0.0, r: float = 0.42) -> void:
	for k: int in count:
		var a: float = TAU * k / count + turn
		_throw(from, Vector3(sin(a), 0.0, cos(a)), speed * 0.88, dmg(0.55), kind_, r, 7.0)


func landed(p: Vector3) -> void:
	run.shake(0.8)
	Sfx.play_at("slam", p, 0.8, 5.0)
	run.fx.ring(p, 9.0, Color("ffe3c0"), 0.5)
	horde.burst(p, 0, 30, 11.0, Color(1, 0.95, 0.9, 0.85), 1.3, 0.7)
	if state == "leap" or state == "hop":
		mark(p, 7.0, 0.01, 0.0, dmg(), 0)
		ring_of(14 + phase * 6, 3 if kind == 12 else 4, 11.0, p + Vector3(0, 0.9, 0))
		_breather(1.4 - phase * 0.2)




func _baaron(_dt: float, to: Vector3, d: Vector3) -> void:
	match state:
		"wait", "rest":
			_go(Vector3.ZERO, d)
			if t <= 0.0:
				state = "walk"
				t = 0.0 if _chain else 1.4 - phase * 0.35
		"walk":
			_go(d * float(f()["speed"]) * PACE * (1.0 + phase * 0.15), d)
			if t <= 0.0:
				_next(["charge", "leap", "wool", "flock"])
				t = 0.0
		"charge":
			if n % 2 == 0:
				if t <= 0.0:
					if n >= 2 + phase * 2:
						_breather(1.3)
						return
					n += 1
					t = 0.75 - phase * 0.12
					aim_ = ahead(30.0)
					_lane = run.fx.lane(at, atan2(aim_.x, aim_.z), RUN, float(f()["radius"]) * 2.4, t + 0.12)
					Sfx.play_at("roar", at, 1.1, 4.0)
			else:
				if t > 0.0:
					if t > 0.18 and _lane != null:
						aim_ = ahead(30.0)
						run.fx.aim_lane(_lane, at, atan2(aim_.x, aim_.z), RUN, float(f()["radius"]) * 2.4)
					_go(Vector3.ZERO, aim_, 1)
				elif t > -0.95:
					aim_ = (aim_ + d * _dt * 0.5).normalized()
					_go(aim_ * 30.0 * PACE, aim_, 2)
				else:
					n += 1
					t = 0.35
					_go(Vector3.ZERO, aim_)
		"leap":
			if n == 0:
				n = 1
				t = 0.6
				_go(Vector3.ZERO, d, 1)
			elif n == 1 and t <= 0.0:
				n = 2
				var hang: float = 1.45
				var goal: Vector3 = soon(hang * 0.8)
				_go(Vector3((goal.x - at.x) / hang, 26.0 * hang * 0.5, (goal.z - at.z) / hang), d, 2)
				mark(goal, 7.0, hang, 0.0, 0.0, 0)
				t = 2.5
			elif n == 2 and t <= 0.0:
				state = "rest"
		"wool":
			_go(d * 2.0, d, 1)
			if t <= 0.0:
				t = 0.16
				n += 1
				var p: Vector3 = around(n, 7.0, 1.1 * WARN)
				_lob(at + Vector3(0, 4.0, 0), p, 1.1 * WARN, 3, 2.6)
				if n > 12 + phase * 6:
					_breather(1.5)
		"flock":
			_go(Vector3.ZERO, d, 1)
			if n == 0:
				n = 1
				t = 1.3
				Sfx.play_at("roar", at, 0.8, 5.0)
				for k: int in 14 + phase * 8:
					var a: float = TAU * k / (14.0 + phase * 8)
					var p: Vector3 = at + Vector3(sin(a), 0, cos(a)) * 8.0
					run.add_foe(0, Vector3(p.x, horde.ground(p.x, p.z), p.z), 4 if k % 7 == 0 else 0)
			elif t <= 0.0:
				_breather(1.0)


func _lob(from: Vector3, to: Vector3, hang: float, kind_: int, r: float) -> void:
	r *= wide()
	to.y = horde.ground(to.x, to.z)
	var v: Vector3 = (to - from) / hang
	v.y += 0.5 * 20.0 * hang
	horde.bolt(from, v, dmg(0.8), kind_, 0.75, hang + 1.0, 20.0, 0.0, r)
	run.shot_by_boss(hang + 1.0)
	run.zone(to, r, hang, 0.0, 0.0, 1)
	run.threats[-1]["counts"] = true




func _bed(dt: float, to: Vector3, d: Vector3) -> void:
	match state:
		"wait", "rest":
			_go(d * 1.0, d)
			if t <= 0.0:
				state = "walk"
				t = 0.0 if _chain else 1.6 - phase * 0.4
		"walk":
			_go(d * float(f()["speed"]) * PACE * (1.0 + phase * 0.18), d)
			if t <= 0.0:
				_next(["grab", "rush", "pillows", "bugs", "leap"])
				t = 0.0
		"grab":
			_go(Vector3.ZERO, d, 1)
			if t <= 0.0:
				t = 0.34 - phase * 0.06
				n += 1
				mark(soon(0.8 * WARN * [0.0, 1.0, 0.6][n % 3], 0.9), 3.2, 0.8 * WARN, 0.0, dmg(0.85), 3)
				if n > 9 + phase * 4:
					_breather(1.5)
		"rush":
			if n == 0:
				n = 1
				t = 0.8
				Sfx.play_at("roar", at, 0.7, 5.0)
			if t > 0.0 and n == 1:
				aim_ = ahead(24.0)
				_go(Vector3.ZERO, aim_, 1)
			elif n == 1:
				aim_ = (aim_ + d * dt * 1.8).normalized()
				_go(aim_ * 24.0 * PACE, aim_, 2)
				spin += dt
				if fmod(spin, 0.24) < dt * 2.0:
					mark(at, 2.6, 0.71 * WARN, 2.5, dmg(0.4), 3)
				if t < -2.0 - phase * 0.5:
					_breather(1.6)
		"pillows":
			_go(Vector3.ZERO, d, 1)
			if t <= 0.0:
				t = 0.42 - phase * 0.08
				n += 1
				ring_of(12 + phase * 3, 5, 10.0 + (n % 3) * 1.5, at + Vector3(0, 1.0, 0), n * 0.13)
				if n > 6 + phase * 2:
					_breather(1.5)
		"bugs":
			_go(Vector3.ZERO, d, 1)
			if n < 20 + phase * 10:
				n += 1
				var a: float = run.rng.randf() * TAU
				run.add_foe(27, at + Vector3(sin(a) * 3.0, 0, cos(a) * 3.0))
				t = 0.8
			elif t <= 0.0:
				state = "rest"
		"leap":
			if n == 0:
				n = 1
				t = 0.7
				_go(Vector3.ZERO, d, 1)
			elif n == 1 and t <= 0.0:
				n = 2
				var goal: Vector3 = soon(1.2)
				_go(Vector3((goal.x - at.x) / 1.5, 19.5, (goal.z - at.z) / 1.5), d, 2)
				mark(goal, 7.0, 1.5, 0.0, 0.0, 0)
				t = 2.6
			elif n == 2 and t <= 0.0:
				state = "rest"




func _clock(dt: float, _to: Vector3, d: Vector3) -> void:
	match state:
		"wait", "rest":
			_go(Vector3.ZERO, d)
			if t <= 0.0:
				state = "walk"
				t = 0.0 if _chain else 1.4 - phase * 0.3
		"walk":
			_go(d * float(f()["speed"]) * PACE * (1.0 + phase * 0.25), d)
			if t <= 0.0:
				_next(["hands", "chime", "stomp", "alarm", "ticks"])
				t = 0.0
		"hands":
			_go(Vector3.ZERO, d, 1)
			if n == 0:
				beam_a = atan2(d.x, d.z) + 0.9
			if t <= 0.0:
				t = 0.3 - phase * 0.04
				n += 1
				beam_a -= 0.3
				for arm: int in 1 + int(phase > 0) + int(phase > 1):
					var a: float = beam_a + arm * (TAU / (1 + int(phase > 0) + int(phase > 1)))
					for k: int in 7:
						mark(at + Vector3(sin(a), 0, cos(a)) * (4.0 + k * 3.6), 2.0, 0.75 * WARN, 0.0, dmg(0.8), 1)
				if n > 15:
					_breather(1.5)
		"chime":
			_go(Vector3.ZERO, d, 1)
			if t <= 0.0:
				t = 0.7 - phase * 0.1
				n += 1
				Sfx.play_at("gong", at, 1.4, 0.0)
				run.fx.ring(at, 6.0, Color("ffe08a"), 0.4)
				ring_of(20 + phase * 5, 4, 8.5 + phase, at + Vector3(0, 1.0, 0), n * 0.16)
				if n >= 5 + phase:
					_breather(1.3)
		"stomp":
			_go(d * 3.0, d, 1)
			if t <= 0.0:
				t = 0.42
				n += 1
				aim_ = ahead(12.0) if n == 1 else (aim_ + ahead(12.0) * 0.5).normalized()
				for k: int in 4:
					mark(at + aim_ * (3.0 + n * 3.6) + aim_.cross(Vector3.UP) * (k - 1.5) * (2.2 + n * 0.5), 2.4, 0.68 * WARN, 0.0, dmg(0.9), 0)
				if n > 5 + phase:
					_breather(1.2)
		"alarm":
			_go(Vector3.ZERO, d, 1)
			if n == 0:
				n = 1
				t = 1.4
				for k: int in 9 + phase * 4:
					run.add_foe(3, at + Vector3(sin(k * 1.1), 0, cos(k * 1.1)) * 5.0)
			elif t <= 0.0:
				_breather(0.9)
		"ticks":
			_go(Vector3.ZERO, d, 1)
			spin += dt * 0.6
			if t <= 0.0:
				t = 0.09
				n += 1
				for k: int in 3 + phase:
					var a: float = spin * 1.5 + TAU * k / (3 + phase)
					_throw(at + Vector3(0, 1.0, 0), Vector3(sin(a), 0, cos(a)), 10.5, dmg(0.5), 2, 0.36, 5.0)
				if n > 44:
					_breather(1.5)




func _moon() -> void:
	_orb(preload("res://art/moon.gdshader"), "moonhand")



func _orb(paint: Shader, hand: String) -> void:
	run.world.hide_moon(true)
	body = MeshInstance3D.new()
	var s: = SphereMesh.new()
	s.radius = 4.4
	s.height = 8.8
	s.radial_segments = 48
	s.rings = 26
	body.mesh = s
	var m: = ShaderMaterial.new()
	m.shader = paint
	body.material_override = m
	run.add_child(body)
	for k: int in 2:
		var h: MeshInstance3D = World.single(hand)
		h.scale = Vector3(1.9 if k == 0 else -1.9, 1.9, 1.9)
		run.add_child(h)
		h.position = at
		hands.append(h)
	beam = MeshInstance3D.new()
	beam.mesh = Fx.ribbon()
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var b: = ShaderMaterial.new()
	b.shader = preload("res://art/bolt.gdshader")
	b.set_shader_parameter("tint", Color("ff5a5a"))
	b.set_shader_parameter("width", 2.4)
	b.set_shader_parameter("theirs", true)
	beam.material_override = b
	beam.visible = false
	run.add_child(beam)


func _face(dt: float, to: Vector3, d: Vector3) -> void:
	var keep: Vector3 = d * clampf(to.length() - 13.0, -5.0, 6.0) + d.cross(Vector3.UP) * sin(spin * 0.4) * 3.0
	glare -= dt
	_hands(dt)
	match state:
		"wait", "rest":
			_go(keep, d)
			if t <= 0.0:
				_next(["slap", "stars", "glare", "tears", "dreams"] if phase > 0 else ["slap", "stars", "tears"])
				t = 0.2
		"slap":
			_go(keep * 0.5, d, 1)
			if t <= 0.0:
				t = 0.85 - phase * 0.15
				n += 1
				_slap(n % 2)
				if n > 5 + phase * 2:
					_breather(1.8)
		"stars":
			_go(Vector3.ZERO, d, 1)
			if t <= 0.0:
				t = 0.11
				n += 1
				for k: int in 2 + phase:
					var a: float = n * 0.23 * (1.0 if n < 30 else -1.0) + TAU * k / (2 + phase)
					_throw(at + Vector3(0, 1.0, 0), Vector3(sin(a), 0, cos(a)), 9.7, dmg(0.5), 4, 0.42, 6.0)
				if n > 56:
					_breather(1.4)
		"tears":
			_go(keep, d)
			if t <= 0.0:
				t = 0.15 - phase * 0.02
				n += 1
				var p: Vector3 = around(n, 11.0, 1.25 * WARN)
				_lob(at + Vector3(0, 7.0, 0), p, 1.25 * WARN, 2, 2.4)
				if n > 26 + phase * 8:
					_breather(1.3)
		"glare":
			_go(Vector3.ZERO, d, 1)
			if n == 0:
				n = 1
				t = 1.0
				beam_a = atan2(d.x, d.z) + 1.5
				Sfx.play("roar", 0.6, -1.0)
			elif t <= 0.0:
				beam_a -= dt * PACE * (0.95 + phase * 0.2)
				glare = 0.1
				if n % 4 == 0 and _hit_by_glare():
					run.hurt_by = f()["name"]
					run.hero.hurt(dmg(0.75), 4, at)
				n += 1
				if t < -3.4 - phase * 0.7:
					_breather(1.7)
		"dreams":
			_go(Vector3.ZERO, d, 1)
			if n == 0:
				n = 1
				t = 1.4
				run.shouted.emit("Sweet dreams", "Here come all of them")
				for k: int in 26:
					run.add_foe([0, 72, 30, 72, 10, 0][k % 6], run.ring_spot(16.0, 24.0), 1 + k % 5 if k % 9 == 0 else 0)
			elif t <= 0.0:
				_breather(1.1)


func _hands(dt: float) -> void:
	for k: int in 2:
		hand_t[k] -= dt


func _slap(k: int) -> void:
	var p: Vector3 = soon(0.95 * WARN * [0.55, 1.0][n % 2], 0.9)
	p.y = horde.ground(p.x, p.z)
	hand_to[k] = p
	hand_t[k] = 0.95 * WARN
	mark(p, 4.6, 0.95 * WARN, 0.0, dmg(), 0)
	run.arms.later(0.95 * WARN, func() -> void:
		if run.boss == self:
			_slapped(p))


func _beam_end() -> Vector3:
	return at + Vector3(sin(beam_a), 0, cos(beam_a)) * 46.0


func _hit_by_glare() -> bool:
	var a: = Vector2(at.x, at.z)
	var e: Vector3 = _beam_end()
	var p: = Vector2(run.hero.pos.x, run.hero.pos.z)
	return Geometry2D.get_closest_point_to_segment(p, a, Vector2(e.x, e.z)).distance_to(p) < 1.5 and run.hero.pos.y < horde.ground(p.x, p.y) + 3.6


func _slapped(p: Vector3) -> void:
	run.shake(0.7)
	run.fx.ring(p, 5.5, Color("ffe9b0"), 0.45)
	Sfx.play_at("slam", p, 0.75, 4.0)
	if phase > 0:
		ring_of(10, 4, 10.0, p + Vector3(0, 0.9, 0), 0.0, 0.36)


func draw(_alpha: float, delta: float) -> void:
	_flash = maxf(0.0, _flash - delta * 6.0)
	if body == null:
		return
	var up: float = 7.0 + sin(spin * 1.2) * 0.6
	var goal: Vector3 = at + Vector3(0, up, 0)
	body.position = body.position.lerp(goal, 1.0 - exp(- delta * 6.0)) if body.position != Vector3.ZERO else goal
	var to: Vector3 = run.prey_pos() - body.position
	body.rotation = Vector3(clampf(- atan2(to.y, Vector2(to.x, to.z).length()) * 0.6, -0.2, 0.7), lerp_angle(body.rotation.y, atan2(to.x, to.z), 1.0 - exp(- delta * 5.0)), sin(spin * 0.8) * 0.06)
	var m: ShaderMaterial = body.material_override
	m.set_shader_parameter("open", 1.0 if state != "glare" else 1.0)
	m.set_shader_parameter("flash", _flash * (0.35 if not Options.get_value("calm") else 0.08) + (maxf(0.0, 1.0 - absf(turned - BossSecond.FALLS) * 2.5) if state == "turn" or form == 1 and turned < 3.0 else 0.0))
	if kind == 15:
		m.set_shader_parameter("far_side", float(form))
	for k: int in 2:
		var h: MeshInstance3D = hands[k]
		var side: Vector3 = body.basis.x.normalized() * (7.0 if k == 0 else -7.0)
		var rest: Vector3 = body.position + side + Vector3(0, -2.5 + sin(spin * 1.6 + k * 2.0) * 0.7, 0) + body.basis.z.normalized() * 2.5
		if hand_t[k] > -0.35:
			var p: Vector3 = hand_to[k] + Vector3(0, 0.9, 0)
			rest = p + Vector3(0, 11.0 * smoothstep(0.0, 0.32, hand_t[k]), 0)
		h.position = h.position.lerp(rest, 1.0 - exp(- delta * (22.0 if hand_t[k] > -0.35 and hand_t[k] < 0.35 else 7.0)))
		h.rotation.y = body.rotation.y
	beam.visible = glare > 0.0
	if beam.visible:
		var e: Vector3 = _beam_end()
		e.y = horde.ground(clampf(e.x, -100, 100), clampf(e.z, -100, 100))
		Fx.stretch(beam, body.position + body.basis.z * 3.5 + Vector3(0, 0.8, 0), e)
		horde.burst(e, 2, 2, 6.0, Color("ff7a5a"), 0.3, 0.3)



func _bow(b: Node3D) -> void:
	var y: float = b.position.y
	var s: Vector3 = b.scale
	var tw: Tween = b.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(b, "scale", s * Vector3(0.92, 1.12, 0.92), 0.35)
	tw.tween_property(b, "scale", s * Vector3(1.22, 0.62, 1.22), 0.45)
	tw.parallel().tween_property(b, "rotation:z", 0.16, 0.45)
	for k: int in 2:
		tw.tween_callback(func() -> void: run.horde.burst(Vector3(b.position.x, y + 4.0, b.position.z), 2, 5, 2.0, Color("c9d6ff"), 0.5, 1.4))
		tw.tween_property(b, "scale", s * Vector3(1.16, 0.7, 1.16), 0.45)
		tw.tween_property(b, "scale", s * Vector3(1.24, 0.58, 1.24), 0.45)
	tw.tween_property(b, "scale", Vector3.ONE * 0.01, 0.35).set_ease(Tween.EASE_IN)
	tw.tween_callback(b.queue_free)


func gone() -> void:
	own.gone()
	if run.co == null:
		if body != null:
			_bow(body)
		else:
			var b: MeshInstance3D = World.single(f()["id"], 0.0)
			run.add_child(b)
			b.position = Vector3(at.x, horde.ground(at.x, at.z), at.z)
			var to: Vector3 = run.hero.pos - at
			b.rotation.y = atan2(to.x, to.z)
			_bow(b)
	for x: Node in hands + ([beam] if run.co == null else [body, beam]):
		if x != null:
			x.queue_free()
	if body != null:
		run.world.hide_moon(false)
