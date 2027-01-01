class_name Novelties
extends Node3D


const OWN: int = 41

var run: Run
var horde: Horde
var _t: Dictionary = {}
var _hops: int = 0
var _still: float = 0.0
var _clock: float = 0.0
var _notes: int = 0
var free_left: int = 0
var _cup: MeshInstance3D
var _stack: int = 0
var starry: bool = false
var _high: float = 0.0
var _low: float = 0.0
var _top: float = 0.0
var _past: Array = []
var _crane: MeshInstance3D
var _grab: Array = []
var _tea: float = 0.0
var _brew: float = 0.0
var _was_sliding: bool = false
const FEATHER: float = 0.66


func setup(r: Run) -> void:
	run = r
	horde = r.horde


func n(id: String) -> int:
	return run.much(id)


func _due(id: String, dt: float, secs: float) -> bool:
	if not run.items.has(id):
		return false
	_t[id] = float(_t.get(id, secs * 0.4)) - dt
	if _t[id] > 0.0:
		return false
	_t[id] = secs
	return true



func power() -> float:
	var p: float = 1.0
	if run.items.has("blackbook"):
		p += 0.06 * n("blackbook") * mini(_notes, 12)
	if run.items.has("pillowfort") and _still > 0.8:
		p += 0.28 * n("pillowfort")
	if run.items.has("loosescrew"):
		p *= 0.5 + (2.0 + 0.4 * (n("loosescrew") - 1)) * fposmod(sin(floorf(_clock) * 78.233 + run.seed_) * 43758.5, 1.0)
	if run.items.has("rung"):
		p += minf(0.02 * _high, 0.6) * n("rung")
	return p



func taken(d: float) -> float:
	if run.items.has("bubblewrap"):
		d = maxf(d * 0.25, d - 2.5 * n("bubblewrap"))
	if run.items.has("pillowfort") and _still > 0.8:
		d *= pow(0.6, n("pillowfort"))
	if run.items.has("eggcup") and float(_t.get("eggcup", 0.0)) <= 0.0:
		_t["eggcup"] = 14.0 * pow(0.8, n("eggcup") - 1) * (0.5 if run.pairs.has("soldiers") else 1.0)
		run.hero.safe = maxf(run.hero.safe, 0.8)
		horde.burst(run.hero.pos + Vector3(0, 1.0, 0), 1, 14, 8.0, Color("fff6e4"), 0.22, 0.6)
		run.fx.ring(run.hero.pos, 3.0, Color("8fe0ff"), 0.3)
		Sfx.play("pop", 0.8, 0.0)
		return 0.0
	return d


func hurt() -> void:
	_notes += 1


func leveled() -> void:
	if not run.items.has("cake"):
		return
	run.hero.heal(run.stat["hp"] * 0.1 * n("cake"))
	for k: int in 2 if run.pairs.has("surprise") else 1:
		run.arms.later(0.05 + 0.35 * k, func() -> void:
			var r: float = 8.0 * run.stat["size"]
			horde.area(run.hero.pos, r, 60.0 * n("cake") * run.item_power(), OWN, 16.0)
			run.fx.ring(run.hero.pos, r, Color("ff9ad0"), 0.5)
			horde.burst(run.hero.pos + Vector3(0, 1.4, 0), 1, 24, 10.0, Color("ffd23e"), 0.2, 0.9)
			Sfx.busy("bang", 1.5, -6.0))


func step(dt: float) -> void:
	_clock += dt
	var h: Hero = run.hero
	run._angry = maxf(0.0, run._angry - dt)
	_tea -= dt
	_brew -= dt
	if not h.alive:
		return
	_t["eggcup"] = float(_t.get("eggcup", 0.0)) - dt
	_still = _still + dt if h.v_flat() < 1.2 and h.grounded else 0.0
	if h.hops > _hops and run.items.has("jumprope"):
		var r: float = 4.0 * run.stat["size"]
		horde.area(h.pos, r, (16.0 + 3.0 * mini(h.hops, 12)) * n("jumprope") * run.item_power(), OWN, 6.0)
		run.fx.ring(h.pos, r, Color("ff8fb0"), 0.22)
		Sfx.busy("whoosh", 1.7, -10.0)
		run.arms.hop_punch()
	_hops = h.hops
	if h.sliding and not _was_sliding:
		run.arms.side_bananas()
	_was_sliding = h.sliding
	if run.items.has("featherweight"):
		h.gravity *= FEATHER
	if run.pairs.has("elevenses") and _still > 1.0 and _tea <= 0.0:
		_tea = 11.0
		_brew = 5.0
		h.heal(run.stat["hp"] * 0.06)
		run.fx.ring(h.pos, 3.2, Arsenal.soft(Color("ffd86a")), 0.45)
		Sfx.play("gulp", 1.15, -6.0)
		run.did("elevenses")
	if _due("magnifier", dt, 0.35) and run.quirk.aim_id >= 0:
		var id: int = run.quirk.aim_id
		horde.strike(id, 11.0 * n("magnifier") * run.item_power(), OWN, 0.0)
		run.fx.beam(h.pos + Vector3(0, 1.5, 0), horde.foe_pos(id), 0.16, Color("fff3a0"), 0.16)
		horde.burst(horde.foe_pos(id), 2, 2, 3.0, Color("ffb52e"), 0.2, 0.4)
	if _due("gluestick", dt, 0.3):
		horde.daze(h.pos, (3.6 + 0.9 * n("gluestick")) * run.stat["size"], 0.0, 0.4)
	if _due("yoyo", dt, 2.0 / run.stat["haste"]):
		_yoyo()
	if _due("metronome", dt, 7.0 * pow(0.85, n("metronome") - 1)):
		for w: Dictionary in run.arms.slots:
			run.arms.later(0.05, run.arms.fire.bind(w))
		run.fx.ring(h.pos, 3.0, Color("d8b0ff"), 0.25)
		Sfx.busy("needle", 0.8, -8.0)
	if _due("seashell", dt, 9.0 * pow(0.85, n("seashell") - 1)):
		_wave()
	if _due("lavalamp", dt, 2.6 * pow(0.8, n("lavalamp") - 1)):
		var at: = Vector3(h.pos.x, horde.ground(h.pos.x, h.pos.z), h.pos.z)
		horde.fire(at, Vector3.ZERO, {"r": 2.5 * run.stat["size"], "dmg": 11.0 * run.item_power(), "life": 5.0 * run.stat["dur"], "flags": 64, "kind": Arsenal.SHOTS.find("lava"), "weapon": OWN, "tick": 0.35})
	if _due("thunderjar", dt, 6.0 / run.stat["haste"]):
		_storm()
	if _due("nightbus", dt, 9.0 * pow(0.8, n("nightbus") - 1)):
		_bus()
	if run.items.has("pancakes") and mini(run.kills / 60, 40) != _stack:
		_stack = mini(run.kills / 60, 40)
		run.recount()
	_climb(dt)
	_remember()
	_reach(dt)
	if _due("hiccup", dt, 6.0):
		var near: int = horde.nearest_n(h.pos, 7.0 * run.stat["size"], 12).size()
		if near == 0:
			_t["hiccup"] = 0.4
		else:
			var r: float = 7.0 * run.stat["size"]
			horde.area(h.pos, r, (14.0 + 5.0 * near) * n("hiccup") * run.item_power(), OWN, 12.0)
			run.fx.ring(h.pos, r, Color("ffd08a"), 0.3)
			h.puppet.kick(4.0)
			Sfx.busy("boing", 1.7, -7.0)
	if starry and _due("dots", dt, 2.0):
		starry = false
		_dots()
	if _due("grabclaw", dt, 9.0 * pow(0.8, n("grabclaw") - 1)):
		_grabs()
	if _due("magicball", dt, 18.0 * pow(0.8, n("magicball") - 1)):
		_ask()


func _yoyo() -> void:
	var id: int = horde.nearest(run.hero.pos, 14.0)
	if id < 0:
		_t["yoyo"] = 0.2
		return
	var mid: Vector3 = run.hero.pos + Vector3(0, 0.95, 0)
	var d: Vector3 = horde.foe_pos(id) - mid
	d.y = 0.0
	var many: int = n("yoyo") + (2 if run.pairs.has("walkies") else 0)
	for k: int in many:
		horde.fire(mid, d.normalized().rotated(Vector3.UP, TAU * k / many) * 24.0, {"r": 0.7 * run.stat["size"], "dmg": 32.0 * run.item_power(), "life": 2.2, "flags": 8, "kind": Arsenal.SHOTS.find("i_yoyo"), "weapon": OWN, "knock": 5.0, "scale": 0.85 * run.stat["size"], "dist": 24.0})
	Sfx.busy("whoosh", 1.4, -11.0)



func _wave() -> void:
	var at: Vector3 = run.hero.pos
	for k: int in 5:
		run.arms.later(0.1 * k, func() -> void:
			var r: float = (3.0 + 2.4 * k) * run.stat["size"]
			horde.area(at, r, 13.0 * n("seashell") * run.item_power(), OWN, 9.0)
			run.fx.ring(at, r, Color("7ad8ff"), 0.35))
	Sfx.busy("splash", 0.7, -5.0)


func _storm() -> void:
	var hit: int = 0
	for k: int in 3 + n("thunderjar") + (4 if run.pairs.has("forecast") else 0):
		var id: int = horde.any(run.hero.pos, 17.0)
		if id < 0:
			break
		hit += 1
		run.arms.later(0.06 * k, func() -> void:
			if not horde.foe_alive(id):
				return
			var at: Vector3 = horde.foe_pos(id)
			run.fx.beam(at + Vector3(randf_range(-2, 2), 12.0, randf_range(-2, 2)), at, 0.7, Color("b0c8ff"), 0.2, true)
			horde.area(at, 2.0 * run.stat["size"], 42.0 * run.item_power(), OWN, 4.0)
			Sfx.busy("spark", 0.7, -7.0, at))
	if hit == 0:
		_t["thunderjar"] = 0.5



func _bus() -> void:
	var id: int = horde.any(run.hero.pos, 20.0)
	if id < 0:
		_t["nightbus"] = 0.5
		return
	var to: Vector3 = horde.foe_pos(id)
	var d: = Vector3(1, 0, 0).rotated(Vector3.UP, run.rng.randf() * TAU)
	var from: Vector3 = to - d * 26.0
	from.y = maxf(horde.ground(from.x, from.z), run.hero.pos.y) + 1.6
	horde.fire(from, d * 30.0, {"r": 2.8, "dmg": 170.0 * run.item_power(), "life": 1.8, "grav": 24.0, "pierce": 99, "flags": Arsenal.H["ROLL"], "kind": Arsenal.SHOTS.find("i_nightbus"), "weapon": OWN, "knock": 26.0, "scale": 4.2, "tick": 0.5, "plain": true})
	Sfx.busy("honk", 0.55, 0.0, from)
	Sfx.busy("roll", 0.6, -2.0, from)



func _climb(dt: float) -> void:
	var y: float = run.hero.pos.y
	_low = minf(y, _low + dt * 0.25)
	var up: float = maxf(0.0, y - _low)
	if up >= _high:
		_high = up
		_top = 20.0
	else:
		_top -= dt
		if _top <= 0.0:
			_high = move_toward(_high, up, dt * 12.0)


func _remember() -> void:
	if not run.items.has("rewind"):
		return
	if _past.is_empty() or _clock - float(_past[-1][0]) >= 0.25:
		_past.append([_clock, run.hero.pos, run.hero.hp])
		if _past.size() > 21:
			_past.pop_front()



func rewind() -> bool:
	if not run.items.has("rewind") or _clock < float(_t.get("rewind", 0.0)) or _past.is_empty():
		return false
	var best: float = run.stat["hp"] * 0.4
	for l: Array in _past:
		best = maxf(best, float(l[2]))
	var h: Hero = run.hero
	_t["rewind"] = _clock + 60.0 * pow(0.7, n("rewind") - 1)
	var way: = PackedVector3Array()
	for l: Array in _past:
		way.append(l[1] + Vector3(0, 1.0, 0))
	if way.size() > 1:
		run.fx.path(way, Color("c9a6ff"), 0.5)
	h.put(_past[0][1])
	h.hp = minf(best, run.stat["hp"])
	h.guard(1.2)
	_past.clear()
	run.fx.ring(h.pos, 7.0, Color("c9a6ff"), 0.6)
	horde.pull(h.pos, 7.0, -18.0)
	run.say("That never happened")
	Sfx.play("whoosh", 0.5, 0.0)
	return true



func _dots() -> void:
	var at: Vector3 = run.hero.pos + Vector3(0, 1.0, 0)
	var way: = PackedVector3Array([at])
	for id: int in horde.nearest_n(run.hero.pos, 16.0, 4 + 2 * n("dots")):
		way.append(horde.foe_pos(id))
		horde.strike(id, 40.0 * run.item_power(), OWN, 0.0)
	if way.size() < 2:
		_t["dots"] = 0.3
		starry = true
		return
	run.fx.path(way, Color("ffe27a"), 0.3)
	Sfx.climb("star", 4, -12.0)



func jumped() -> void:
	if not run.items.has("paperplane"):
		return
	var far: Array = Array(horde.nearest_n(run.hero.pos, 34.0, 40))
	far.reverse()
	var mid: Vector3 = run.hero.pos + Vector3(0, 1.0, 0)
	for k: int in mini(far.size(), n("paperplane")):
		var d: Vector3 = (horde.foe_pos(far[k]) - mid).normalized()
		horde.fire(mid, d * 26.0, {"r": 0.6 * run.stat["size"], "dmg": 48.0 * run.item_power(), "life": 2.4, "pierce": 3, "flags": Arsenal.H["HOMING"], "kind": Arsenal.SHOTS.find("i_paperplane"), "weapon": OWN, "knock": 4.0, "scale": 0.8 * run.stat["size"]})
	Sfx.busy("whoosh", 1.6, -9.0)



func _grabs() -> void:
	var best: int = -1
	var most: float = 0.0
	for id: int in horde.nearest_n(run.hero.pos, 20.0, 40):
		if horde.foe_left(id) > most:
			most = horde.foe_left(id)
			best = id
	if best < 0:
		_t["grabclaw"] = 0.5
		return
	_grab = [best, horde.foe_pos(best), 0.0]
	Sfx.busy("tick", 0.7, -3.0)


func _reach(dt: float) -> void:
	if _grab.is_empty():
		return
	_grab[2] += dt
	var id: int = _grab[0]
	var s: float = _grab[2]
	if horde.foe_alive(id) and s < 0.45:
		_grab[1] = horde.foe_pos(id)
	var big: bool = run.boss != null and id == run.boss.id
	if not big and horde.foe_alive(id) and s >= 0.45 and s < 1.0 and (run.co == null or run.co.host):
		var p: Vector3 = _grab[1]
		p.y = horde.ground(p.x, p.z) + 6.0 * smoothstep(0.45, 0.8, s) * (1.0 - smoothstep(0.88, 1.0, s))
		horde.foe_move(id, p)
	if s >= 1.0:
		var at: Vector3 = _grab[1]
		if horde.foe_alive(id):
			horde.strike(id, 260.0 * run.item_power(), OWN, 0.0)
		horde.area(at, 4.5 * run.stat["size"], 130.0 * run.item_power(), OWN, 16.0)
		run.fx.ring(at, 4.5 * run.stat["size"], Color("ff9ad0"), 0.4)
		Sfx.busy("slam", 1.3, -4.0, at)
		_grab = []



func _ask() -> void:
	var h: Hero = run.hero
	var says: String = ""
	match run.rng.randi() % 6:
		0:
			says = "Without a doubt. Skills ready"
			h.refill()
		1:
			says = "Signs point to yes. Stars!"
			horde.pick(3, h.pos + Vector3(0, 1.5, 0), 2.0 + run.minutes(), 8)
		2:
			says = "Better not tell you now. They doze off"
			horde.daze(h.pos, 16.0, 2.5, 4.0)
			run.fx.ring(h.pos, 16.0, Color("a9a4ff"), 0.7)
		3:
			says = "Outlook good. You heal"
			h.heal(run.stat["hp"] * 0.25)
		4:
			says = "My reply is no. Boom"
			horde.area(h.pos, 11.0, 150.0 * run.item_power(), OWN, 20.0)
			run.fx.ring(h.pos, 11.0, Color("6a8aff"), 0.6)
			run.shake(0.4)
		5:
			says = "It is certain. A little wiser"
			horde.pick(1, h.pos + Vector3(0, 1.5, 0), Db.need(run.level) * 0.02, 8)
	run.say("Magic Ball: %s" % says)
	Sfx.play("shrine", 1.7, -6.0)


func draw(_delta: float) -> void:
	if not _grab.is_empty() and _crane == null:
		_crane = Oddments._own("i_grabclaw")
		_crane.scale = Vector3.ONE * 1.6
		add_child(_crane)
	if _crane != null:
		_crane.visible = not _grab.is_empty()
		if _crane.visible:
			var s: float = _grab[2]
			_crane.position = _grab[1] + Vector3(0, 1.6 + 9.0 * (1.0 - smoothstep(0.0, 0.42, s)) + 6.0 * smoothstep(0.45, 0.8, s), 0)
	var on: bool = run.items.has("eggcup") and float(_t.get("eggcup", 0.0)) <= 0.0 and run.hero.alive
	if on and _cup == null:
		_cup = Oddments._own("i_eggcup")
		_cup.scale = Vector3.ONE * 0.5
		add_child(_cup)
	if _cup != null:
		_cup.visible = on
		_cup.position = run.hero.position + Vector3(sin(_clock * 1.6) * 1.25, 1.2 + sin(_clock * 2.3) * 0.15, cos(_clock * 1.6) * 1.25)



func gather() -> void:
	_notes = 0
	_past.clear()
	_grab = []
	_low = run.hero.pos.y
	_high = 0.0
	if run.items.has("envelope") and run.trail.size() > 0 and run.coins >= 4.0 and not run.resuming:
		var pay: float = minf(run.coins * 0.25 * n("envelope"), run.chest_price() * 3.0)
		run.coins += pay
		run.say("Under the pillow: %d coins" % int(pay))
	free_left = run.much("coupon")
	_hops = 0
	_was_sliding = false
