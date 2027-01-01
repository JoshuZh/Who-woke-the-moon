class_name Bot
extends RefCounted


var smart: float = 1.0
var goal: = Vector3.INF
var ring_at: float = 200.0
var watch: bool = false
var racing: bool = false
var _side: float = 1.0
var _turn_t: float = 0.0
var _stuck: float = 0.0
var _last: = Vector3.ZERO
var _yaw: float = 0.0
const Persona = preload("res://game/persona.gd")
var human: Persona = null


func _init() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	var i: int = a.find("--profile")
	var n: String = a[i + 1] if i >= 0 and i + 1 < a.size() else OS.get_environment("WWM_PROFILE")
	var j: int = a.find("--seed")
	if not n.is_empty():
		var k: int = a.find("--hero")
		human = Persona.new(n, self, hash([int(a[j + 1]) if j >= 0 and j + 1 < a.size() else 1, a[k + 1] if k >= 0 and k + 1 < a.size() else ""]))


func think(run: Run, inp: LocalInput) -> Dictionary:
	var h: Hero = run.hero
	var dt: float = 1.0 / 60.0
	if racing:
		return _race(run, inp)
	if human != null:
		return human.think(run, inp)
	var away: = Vector3.ZERO
	for id: int in run.horde.nearest_n(h.pos + Vector3(0, 0.8, 0), 6.0, 14):
		var v: Vector3 = h.pos - run.horde.foe_pos(id)
		v.y = 0.0
		var d: float = maxf(0.6, v.length())
		away += v.normalized() * (7.0 / (d * d + 1.5))
	if run.boss != null:
		var b: Vector3 = h.pos - run.boss.at
		b.y = 0.0
		away += b.normalized() * clampf(8.0 - b.length(), -4.0, 9.0) * 0.4
	if run.co != null:
		for m: Mate in run.co.mates.values():
			if not m.alive and m.pos.distance_to(h.pos) < 7.0:
				away *= 0.15
	_turn_t -= dt
	if _turn_t <= 0.0:
		_turn_t = run.rng.randf_range(1.5, 4.0)
		_side = - _side if run.rng.randf() < 0.4 else _side
	goal = _want(run)
	var to: Vector3 = goal - h.pos
	to.y = 0.0
	var use: bool = to.length() < 2.8 and not run.prompt.is_empty() and run.prompt_ok
	var dir: Vector3 = to.normalized() * (1.0 if to.length() > 1.2 else 0.0) + away * 0.7
	if away.length() > 1.2:
		dir += away.cross(Vector3.UP).normalized() * _side * 0.8
	var out: = Vector2(h.pos.x, h.pos.z)
	if out.length() > World.EDGE - 14.0:
		dir -= Vector3(out.x, 0, out.y).normalized() * 1.4
	_stuck = _stuck + dt if h.pos.distance_to(_last) < 0.05 else maxf(0.0, _stuck - dt)
	_last = h.pos
	var gun: Vector3 = _aim(run) if run.quirk.gun else Vector3.INF
	var jump: bool = _stuck > 0.25 or away.length() > 3.0 and run.rng.randf() < 0.05 or run.rng.randf() < 0.004
	if _stuck > 1.2:
		dir = dir.rotated(Vector3.UP, 1.8 * _side)
	if dir.length() > 0.1:
		var see: Vector3 = dir if run.boss == null else run.boss.at - h.pos
		if watch and run.boss == null:
			var mid: = Vector3.ZERO
			var near: PackedInt32Array = run.horde.nearest_n(h.pos, 16.0, 40)
			for id: int in near:
				mid += run.horde.foe_pos(id) - h.pos
			if near.size() > 5:
				see = mid / near.size()
		_yaw = lerp_angle(_yaw, atan2(- see.x, - see.z), 0.03)
	inp.pitch = -0.3
	if gun != Vector3.INF:
		var v: Vector3 = gun - (h.pos + Vector3(0, 2.1, 0))
		_yaw = lerp_angle(_yaw, atan2(- v.x, - v.z), 0.22)
		inp.pitch = clampf(atan2(v.y, Vector2(v.x, v.z).length()), -1.2, 0.5)
	inp.yaw = _yaw
	if run.moon.down() and (h.hp < run.stat["hp"] * 0.55 or run.moon.state == "look" and Movers.d2(run.moon.at, h.pos) < run.moon.radius() + 9.0 or run.moon.caught or run.moon.noise > 0.6):
		return {"move": Vector2.ZERO, "yaw": _yaw, "pitch": inp.pitch, "fire": false, "jump": false, "slide": false, "jump_now": false, "skill_now": false, "skill2_now": false, "gadget_now": false, "smash_now": false, "use_now": false}
	var m: Vector3 = Basis(Vector3.UP, - _yaw) * dir.limit_length(1.0)
	var rush: bool = to.length() > 9.0 and away.length() < 2.0 and fmod(run.time, 10.0) < 6.0
	if rush and h.grounded and h.sliding:
		jump = jump or h._slide_time > 0.12
	return {"move": Vector2(m.x, m.z), "yaw": _yaw, "pitch": inp.pitch, "fire": gun != Vector3.INF, "jump": h.vel.y > 0.0 and not rush or away.length() > 2.5, "slide": rush or fmod(run.time, 7.0) < 1.3 and away.length() < 2.0, "jump_now": jump, "skill_now": away.length() > 2.6, "skill2_now": away.length() > 2.0 or run.boss != null and run.rng.randf() < 0.05, "gadget_now": away.length() > 1.2 or run.boss != null and h.hp < run.stat["hp"] * 0.6, "smash_now": h.crowd_here() > 5 and not rush, "use_now": use}



func _aim(run: Run) -> Vector3:
	if run.boss != null and run.boss.at.distance_to(run.hero.pos) < 40.0:
		return run.boss.at + Vector3(0, 1.5, 0)
	var id: int = run.horde.nearest(run.hero.pos, 24.0)
	return run.horde.foe_pos(id) if id >= 0 else Vector3.INF



func _race(run: Run, inp: LocalInput) -> Dictionary:
	var h: Hero = run.hero
	var best: float = - INF
	var turn: float = 0.0
	for k: int in range(-7, 8):
		var a: float = _yaw + k * 0.16
		var d: = Vector3(- sin(a), 0, - cos(a))
		var score: float = - absf(k) * 0.35
		var y: float = h.pos.y
		for s: int in range(1, 9):
			var p: Vector3 = h.pos + d * s * 3.5
			var g: float = run.horde.ground(p.x, p.z)
			score -= maxf(0.0, g - y - 1.2) * 5.0 + (g - y) * 0.15
			y = g
			p.y = maxf(g, h.pos.y - 1.0)
			score -= run.horde.push_out(p, 1.2, 1.6).distance_to(p) * 4.0
			score -= 6.0 if Vector2(p.x, p.z).length() > World.EDGE - 8.0 else 0.0
		if score > best:
			best = score
			turn = k * 0.16
	_turn_t = lerpf(_turn_t, turn, 0.1)
	_yaw = wrapf(_yaw + _turn_t * 0.045, - PI, PI)
	inp.yaw = _yaw
	inp.pitch = -0.2
	var hop: bool = h.sliding and h._slide_time > (0.12 if h.hops % 4 < 3 else 0.6)
	return {"move": Vector2(sin(_turn_t) * 0.8, -1).limit_length(1.0), "yaw": _yaw, "jump": h.vel.y > 0.0, "slide": h.speed_now > 7.0, "jump_now": hop, "skill_now": false, "use_now": false}


func _want(run: Run) -> Vector3:
	var h: Vector3 = run.hero.pos
	if run.co != null:
		for m: Mate in run.co.mates.values():
			if not m.alive and m.pos.distance_to(h) < 60.0:
				return m.pos
	if run.boss != null and run.boss.own != null and not run.boss.own.goals.is_empty():
		var near: Vector3 = h
		var least: float = INF
		for g: Array in run.boss.own.goals:
			if h.distance_to(g[0]) < least:
				least = h.distance_to(g[0])
				near = g[0]
		return near
	if run.boss != null or run.fight_left() > 0:
		var l: Vector3 = run.horde.loot_near(h, 9.0)
		return l if l.y > -900.0 and fmod(run.time, 6.0) < 3.0 else (run.boss.at if run.boss != null else h) + Vector3(cos(run.time * 0.5), 0, sin(run.time * 0.5)) * 12.0
	if run.gate.has("node") and not run.gate["used"]:
		var ways: Array = run.things.filter(func(t: Dictionary) -> bool: return t["kind"] == "gate" and t["to"] != "again" and t["shut"] == "")
		return ways[absi(hash(run.seed_ * 7 + run.trail.size())) % ways.size()]["at"] if not ways.is_empty() else run.gate["at"]
	if run.stage_time > ring_at and not run.called:
		return run.world.gong_at
	var best: = Vector3.INF
	var bd: float = 60.0
	for t: Dictionary in run.things:
		if t["kind"] == "nightstand" and not run.gadget.id.is_empty():
			continue
		if t["used"] or t.has("high") or t["kind"] in ["moonspring", "gong", "gate", "trampoline", "bench", "hamper", "deal", "angel", "page", "stall", "smallbell", "friend"]:
			continue
		if run.coins < run.cost_of(t) * (2.5 if t["kind"] in ["gumball", "jukebox", "piggybank"] else 1.0) or t["kind"] == "milkbar" and run.hero.hp > run.stat["hp"] * 0.6 or t["kind"] == "jukebox" and run.tune > 0.0 or t["kind"] == "shrine" and run.hero.hp < run.stat["hp"] * 0.7:
			continue
		var d: float = h.distance_to(t["at"])
		if d < bd:
			bd = d
			best = t["at"]
	if best != Vector3.INF and fmod(run.stage_time, 30.0) < 22.0:
		return best
	var l: Vector3 = run.horde.loot_near(h, 16.0)
	if l.y > -900.0:
		return l
	return best if best != Vector3.INF else Vector3(cos(run.time * 0.09), 0, sin(run.time * 0.09)) * 45.0



func pick_wish(run: Run) -> int:
	return human.pick_wish(run) if human != null else randi() % 3


func pick(run: Run) -> int:
	if human != null:
		_tools(run)
		return human.pick(run)
	var best: int = 0
	var score: float = -1.0
	for i: int in run.offers.size():
		var o: Dictionary = run.offers[i]
		var s: float = float(o["rarity"]) + {"evolve": 9.0, "new": 2.6, "weapon": 2.6, "charm": 1.2, "habit": 1.4, "knack": 2.0, "item": 1.6}.get(o["kind"], 0.0) + run.rng.randf() * 0.8
		if (o["lines"] as Array if o["lines"] is Array else Array(o["lines"])).any(func(l: String) -> bool: return l.contains(" needs this to become ")):
			s += 2.0
		if s > score:
			score = s
			best = i
	return best



# AD-21: the persona may reroll a weak hand, then banish a quiet weapon's card when it is on the page.
func _tools(run: Run) -> void:
	if not run.tools_shown():
		return
	if run.can_reroll() and human.wants_reroll(run):
		run.reroll()
	if run.banishes_left <= 0:
		return
	var b: String = human.wants_banish(run)
	if b.is_empty():
		return
	for i: int in run.offers.size():
		if str(run.offers[i]["id"]) == b and str(run.offers[i]["kind"]) in ["weapon", "new"]:
			run.banish(i)
			return



func pick_item(run: Run) -> String:
	if human != null:
		return human.pick_item(run)
	if OS.has_environment("WWM_CARELESS"):
		return run.picks[0]
	var best: String = run.picks[0]
	for id: String in run.picks:
		if run.fits(id) and not run.fits(best) or run.fits(id) == run.fits(best) and not run.goes_with(id).is_empty():
			best = id
	return best
