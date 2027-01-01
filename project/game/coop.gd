class_name Coop
extends RefCounted




signal room_changed
signal begin_(how: Dictionary)
signal lost(why: String)

const VERSION: String = "17"

const BEAT: float = 1.0 / 15.0
const PICKING: float = 10.0
const WAKE: float = 2.5
const NEAR: float = 3.4
const NAP: float = 8.0
const SHARE: float = 1.0
const CHAIN_SAFE: float = 12.0
const SAFE: float = CHAIN_SAFE
const BLAME: float = 10.0



const COLORS: Array[Color] = [Color("ffd23e"), Color("5fe0ff"), Color("ff8fd0"), Color("9cff7a")]

var wire: Callable
var host: bool = false
var me: int = 1
var players: Dictionary = {}
var level: int = 1
var run: Run
var mates: Dictionary = {}
var prey: int = 0
var waking: float = 0.0
var wakes: int = 0
var leaving: float = 0.0
var going: String = ""
var _pick_t: float = 0.0
var _pick_n: int = 0
var _page_t: float = 0.0
var _pend_was: int = 0
var _beat: float = 0.0
var _prey_t: float = 0.0
var _earned: float = 0.0
var _arrived: Dictionary = {}
var _dead: Dictionary = {}
var leg: int = 0
var _early: Array = []
var _starting: bool = false
var _ended: bool = false
var woke: Dictionary = {}
var _woke_at: Dictionary = {}
var watching: int = 0


func setup(wire_: Callable, host_: bool, me_: int, name_: String, hero: String) -> void:
	wire = wire_
	host = host_
	me = me_
	if host:
		players = {me: {"name": _clean(name_), "hero": hero, "slot": 0, "in": false}}
	else:
		_tell(1, "hello", [VERSION, Edition.demo(), name_, hero])


static func _clean(n: String) -> String:
	n = n.strip_edges().left(16)
	return n if not n.is_empty() else "Sleeper"


func count() -> int:
	var n: int = 0
	for id: int in players:
		n += int(players[id]["in"])
	return maxi(1, n)


func color(id: int) -> Color:
	return COLORS[int(players[id]["slot"]) % 4] if players.has(id) else Color.WHITE


func _tell(to: int, what: String, args: Array = [], sure: bool = true) -> void:
	if to == me:
		got(me, what, args)
	else:
		wire.call(to, what, args, sure)



func _all(what: String, args: Array = [], sure: bool = true) -> void:
	for id: int in players:
		if id != me and (players[id]["in"] or run == null):
			wire.call(id, what, args, sure)




func got(from: int, what: String, args: Array) -> void:
	if _starting and from == 1 and not what in ["room", "begin", "crowd", "clock", "mate"]:
		_early.append([from, what, args])
		return
	if has_method("on_" + what):
		if not what in ["hello", "looks", "hits", "tape", "earn", "use", "arrived", "woke", "down", "mate", "slept", "again", "stir", "caught"] and from != 1:
			return
		callv("on_" + what, [from] + args) if args.size() == _wants("on_" + what) - 1 else null


var _sizes: Dictionary = {}
func _wants(m: String) -> int:
	if _sizes.is_empty():
		for d: Dictionary in get_method_list():
			_sizes[d["name"]] = (d["args"] as Array).size()
	return int(_sizes.get(m, -1))


func on_hello(from: int, version: String, demo: bool, name_: String, hero: String) -> void:
	if not host:
		return
	if version != VERSION or demo != Edition.demo():
		_tell(from, "sorry", ["You need the same version of the game"])
		return
	var again_: bool = players.has(from)
	var used: Array = players.values().map(func(p: Dictionary) -> int: return p["slot"])
	var slot: int = int(players[from]["slot"]) if again_ else 0
	while used.has(slot) and not again_:
		slot += 1

	if slot > 3:
		_tell(from, "sorry", ["The bed is full"])
		return
	players[from] = {"name": _clean(name_), "hero": hero if Db.at(Db.HEROES, hero) >= 0 else "goose", "slot": slot, "in": false}
	_room()
	if run != null and run.hero != null and not run.over:
		_let_in(from)


func on_sorry(_from: int, why: String) -> void:
	lost.emit(why)


func pick_hero(id: String) -> void:
	if host:
		players[me]["hero"] = id
		_room()
	else:
		_tell(1, "looks", [id])


func on_looks(from: int, hero: String) -> void:
	if host and players.has(from) and Db.at(Db.HEROES, hero) >= 0 and not players[from]["in"]:
		players[from]["hero"] = hero
		_room()


func set_level(l: int) -> void:
	level = l
	_room()


func _room() -> void:
	room_changed.emit()
	for id: int in players:
		if id != me:
			wire.call(id, "room", [players, level], true)


func on_room(_from: int, who: Dictionary, l: int) -> void:
	players = who
	level = l
	for id: int in mates.keys():
		if not players.has(id) or not players[id]["in"]:
			_forget(id)
	room_changed.emit()


func gone(id: int) -> void:
	if not host or not players.has(id):
		return
	var n: String = players[id]["name"]
	players.erase(id)
	_out(id, "%s left" % n)


func _forget(id: int) -> void:
	if mates.has(id):
		var m: Mate = mates[id]
		run.horde.set_hero(m.slot, Vector3.ZERO, Vector3.ZERO, false)
		run.horde.set_hero(m.slot + 4, Vector3.ZERO, Vector3.ZERO, false)
		m.queue_free()
		mates.erase(id)



func start(seed_: int, ways: Dictionary, met: Dictionary, stage_i: int = 0) -> void:
	for id: int in players:
		players[id]["in"] = true
	_room()
	var how: Dictionary = {"seed": seed_, "ways": ways, "met": met, "stage": stage_i, "level": level, "late": false}
	for id: int in players:
		if id != me:
			wire.call(id, "begin", [how], true)
	begin_.emit(how)


func _let_in(id: int) -> void:
	players[id]["in"] = true
	_room()
	var used: Array = []
	for k: int in run.things.size():
		if run.things[k]["used"] and run.things[k]["kind"] in ["shrine", "gong", "smallbell"]:
			used.append(k)
	wire.call(id, "begin", [{"seed": run.seed_, "ways": run.ways, "met": run.met, "stage": run.stage_i, "level": level, "late": true, "friends": run.choir.friends, "loops": run.loops, "trail": run.trail, "time": run.time, "stage_time": run.stage_time, "team": run.level, "boss_kind": run.boss_kind, "bosses": run.boss_kills, "used": used, "called": run.called, "leg": leg}], true)
	if run.boss != null:
		wire.call(id, "boss", [run.boss_kind, run.boss.id, run.world.gong_at], true)
	elif run.gate.has("node"):
		wire.call(id, "bossdown", [run.world.gong_at, run.gates_list, true], true)
	run.say("%s fell asleep too" % players[id]["name"])


func on_begin(_from: int, how: Dictionary) -> void:
	_starting = true
	_early.clear()
	begin_.emit(how)



func dream(r: Run, how: Dictionary, perks: Dictionary, dares: Dictionary) -> void:
	r.co = self
	r.ways = how["ways"]
	r.met = how["met"]
	r.stage_i = how["stage"]
	if how["late"]:
		r.loops = how["loops"]
		r._old_friends = how["friends"]
		r.trail = (how["trail"] as PackedStringArray).slice(0, -1)
	attach(r)
	r.start(players[me]["hero"], Db.LEVELS[clampi(how["level"], 0, Db.LEVELS.size() - 1)], perks, dares, how["seed"])
	r.rng.seed = hash([how["seed"], me])
	if how["late"]:
		r.time = how["time"]
		r.stage_time = how["stage_time"]
		r.boss_kind = how["boss_kind"]
		r.called = how["called"]
		for k: int in how["used"]:
			r.things[k]["used"] = true
			r.night.bells += int(r.things[k]["kind"] == "smallbell")
		r.catch_up(how["team"], how["bosses"])
		leg = how["leg"]
	_starting = false
	for m: Array in _early:
		got(m[0], m[1], m[2])
	_early.clear()


func attach(r: Run) -> void:
	run = r
	_pick_t = 0.0
	_dead.clear()
	woke.clear()
	_woke_at.clear()
	watching = 0
	_ended = false

	leg = 0
	prey = me
	leaving = 0.0
	mates.clear()
	run.horde.set_role(not host, host)
	run.horde.set_sharing(true)


func detach() -> void:
	run = null
	for id: int in mates:
		if is_instance_valid(mates[id]):
			(mates[id] as Mate)._tag.visible = false
	mates.clear()
	if host:
		for id: int in players:
			players[id]["in"] = false
		_room()





var _closed_t: float = 99.0

func _picking(dt: float) -> void:
	if run.pending < _pend_was:
		_page_t = 0.0
	_pend_was = run.pending
	if run.offers.is_empty():
		_closed_t += dt
		if _closed_t >= 1.0:
			_pick_t = 0.0
			_page_t = 0.0
		return
	_closed_t = 0.0
	_pick_t += dt
	_page_t += dt
	if _pick_t < CHAIN_SAFE:
		run.hero.cover(Ward.AFTER)
	if _page_t > PICKING:
		_page_t = 0.0
		run.pick_for_me(true)


func pick_left() -> float:
	return maxf(0.0, PICKING - _page_t)


func step(dt: float) -> void:
	_picking(dt)
	for id: int in mates:
		(mates[id] as Mate).step(dt)
	_wake(dt)
	if host:
		_hunt(dt)
		if leaving > 0.0:
			leaving -= dt
			if leaving <= 0.0:
				_leave()
				return
	_beat -= dt
	if _beat <= 0.0:
		_beat += BEAT
		if _beat < - BEAT:
			_beat = 0.0
		_talk()


func _talk() -> void:
	var h: Hero = run.hero
	var loaf: Variant = run._loaf["at"] if not run._loaf.is_empty() else null
	var looks: Array = [h.pos, h.vel, h.yaw, h.hp / maxf(1.0, run.stat["hp"]), (1 if h.alive else 0) | (2 if h.sliding or h.act in ["fish2", "sloth2", "tuck", "tuck2"] else 0) | (4 if h.grounded else 0) | (8 if h.smashing else 0) | (32 if h.shield > 0.0 else 0) | (64 if h.act in ["mole", "wick2"] else 0) | (128 if h.barrier > 0.0 else 0), h._big, loaf, run.fx.take_shared(), run.horde.take_thrown(), run.quirk.train.many() + 100 * run.quirk.flock.many]
	if host:
		var tape: PackedByteArray = run.horde.take_tape()
		var dead: PackedByteArray = run.horde.take_deaths()
		if not tape.is_empty():
			_all("replay", [leg, tape])
		if not dead.is_empty():
			_all("dead", [leg, dead])
		for b: PackedByteArray in run.horde.snaps(1130):
			_all("crowd", [leg, b], false)
		_all("clock", [run.time, run.stage_time, run.xp, run.level, prey, leaving, run.boss.told() if run.boss != null else [], run.extra], false)
		_all("mate", [me, leg, looks], false)
		if _earned > 0.0:
			on_earn(me, _earned)
	else:
		var hits: PackedByteArray = run.horde.take_reports()
		var tape: PackedByteArray = run.horde.take_tape()
		if not hits.is_empty():
			_tell(1, "hits", [leg, hits])
		if not tape.is_empty():
			_tell(1, "tape", [leg, tape])
		if _earned > 0.0:
			_tell(1, "earn", [_earned])
		_tell(1, "mate", [me, leg, looks], false)
	_earned = 0.0




func on_crowd(_from: int, where: int, b: PackedByteArray) -> void:
	if run != null and where == leg and not host and not run.over:
		run.horde.read_snap(b)
func on_replay(_from: int, where: int, b: PackedByteArray) -> void:
	if run != null and where == leg and not host:
		run.horde.play_tape(b)
func on_dead(_from: int, where: int, b: PackedByteArray) -> void:
	if run != null and where == leg and not host:
		run.horde.read_deaths(b)
func on_hits(from: int, where: int, b: PackedByteArray) -> void:
	if run != null and where == leg and host and players.has(from):
		run.horde.read_reports(b)
func on_tape(from: int, where: int, b: PackedByteArray) -> void:
	if run != null and where == leg and host and players.has(from):
		run.horde.play_tape(b)


func on_clock(_from: int, time: float, stage_time: float, xp: float, _lvl: int, after: int, left: float, boss: Array, extra: float) -> void:
	if run == null or host:
		return
	run.time = time
	run.stage_time = stage_time
	run.extra = extra
	run.xp = xp
	prey = after
	leaving = left
	if run.boss != null and not boss.is_empty():
		run.boss.hear(boss)



func on_mate(from: int, id: int, where: int, l: Array) -> void:
	if run == null or id == me or not players.has(id) or not players[id]["in"] or l.size() != 10 or not (l[0] is Vector3 and l[1] is Vector3):
		return
	if host:
		if id != from:
			return
		for other: int in players:
			if other != me and other != id and players[other]["in"]:
				wire.call(other, "mate", [id, where, l], false)
	elif from != 1:
		return
	if where != leg or run.over:
		return
	if not mates.has(id):
		var used: Array = mates.values().map(func(x: Mate) -> int: return x.slot)
		var slot: int = 1
		while used.has(slot):
			slot += 1
		if slot > 3:
			return
		var n: = Mate.new()
		n.setup(run, players[id], slot, color(id))
		run.add_child(n)
		mates[id] = n
	(mates[id] as Mate).hear(l)




func earn(x: float) -> void:
	_earned += x


func on_earn(from: int, x: float) -> void:
	if not host or run == null or not players.has(from) or not is_finite(x):
		return
	run.xp += maxf(0.0, x)
	_fill()



func _fill() -> void:
	var l: int = run.level
	while run.xp >= _cost(l):
		run.xp -= _cost(l)
		l += 1
	if l == run.level:
		return
	_all("level", [l])
	on_level(me, l)


func _cost(l: int) -> float:
	return Db.need(l) * (1.7 if l >= Run.LEAP else 1.0) * run.dearer() * share()


func on_level(_from: int, l: int) -> void:

	if run == null:
		return
	run.level_up(l)



func moon(l: Array) -> void:
	_all("moon", [me, leg, l], str(l[0]) == "yawn")


func on_moon(from: int, id: int, where: int, l: Array) -> void:
	if run == null or id == me or not players.has(id) or where != leg:
		return
	if host:
		if id != from:
			return
		for other: int in players:
			if other != me and other != id and players[other]["in"]:
				wire.call(other, "moon", [id, where, l], str(l[0] if not l.is_empty() else "") == "yawn")

	elif from != 1:
		return
	run.moon.hear(id, l)



func stir(secs: float) -> void:
	_tell(1, "stir", [secs])


func on_stir(from: int, secs: float) -> void:
	if host and run != null and players.has(from) and is_finite(secs):
		run.extra = maxf(- run.time, run.extra + clampf(secs, -75.0, 75.0))




func caught() -> void:
	_tell(1, "caught", [])


func on_caught(from: int) -> void:
	if not host or run == null or not players.has(from) or not players[from]["in"]:
		return
	var who: String = players[from]["name"]
	if run.time - float(_woke_at.get(from, -99.0)) < BLAME:
		run.blamed.emit(who, int(woke.get(from, 0)))
		return
	_woke_at[from] = run.time
	var n: int = int(woke.get(from, 0)) + 1
	woke[from] = n
	run.blamed.emit(who, n)
	var more: String = "" if n == 1 else " That is %d times tonight" % n
	for id: int in players:
		if not players[id]["in"]:
			continue
		var small: String = ("You did." if id == from else "%s did." % who) + more
		if id == me:
			run.shouted.emit("Who woke the moon?", small)
		else:
			wire.call(id, "shouted", ["Who woke the moon?", small], true)




func _hunt(dt: float) -> void:
	_prey_t -= dt
	var at: Vector3 = run.boss.at if run.boss != null else run.hero.pos
	if _prey_t > 0.0 and _pos(prey) != Vector3.INF:
		return
	_prey_t = 5.0
	var best: float = 1000000000.0
	for id: int in players:
		var p: Vector3 = _pos(id)
		if p != Vector3.INF and p.distance_to(at) < best:
			best = p.distance_to(at)
			prey = id



func _pos(id: int) -> Vector3:
	if id == me:
		return run.hero.pos if run.hero.alive else Vector3.INF
	return mates[id].pos if mates.has(id) and mates[id].alive else Vector3.INF


func prey_pos() -> Vector3:
	var p: Vector3 = _pos(prey)
	return p if p != Vector3.INF else run.hero.pos
func prey_vel() -> Vector3:
	return run.hero.vel if prey == me or not mates.has(prey) else (mates[prey] as Mate).vel



func anyone() -> int:
	var up: Array = players.keys().filter(func(id: int) -> bool: return players[id]["in"] and _pos(id) != Vector3.INF)
	return up[run.rng.randi() % up.size()] if not up.is_empty() else me



func share() -> float:
	return crowd() * (1.0 + SHARE * (count() - 1))


func crowd() -> float:
	return 1.0 + 0.35 * (count() - 1)
func tough() -> float:
	return 1.0 + 0.6 * (count() - 1)


func fell() -> void:
	_tell(1, "down", [])



func bed() -> void:
	if run == null:
		return
	if host:
		_all("over", [])
	else:
		_tell(1, "slept", [])


func on_slept(from: int) -> void:
	if not host or not players.has(from) or from == me:
		return
	players[from]["in"] = false
	_out(from, "%s went to bed" % players[from]["name"])



func _out(id: int, words: String) -> void:
	_dead.erase(id)
	_forget(id)
	_room()
	if run != null and not run.over:
		run.say(words)
		_all_down()



func again() -> void:
	_tell(1, "again", [])


func on_again(from: int) -> void:
	if host and players.has(from) and not players[from]["in"] and run != null and not run.over:
		_let_in(from)


func on_down(from: int) -> void:
	if not host or not players.has(from) or run == null:
		return
	_dead[from] = true
	if from != me and count() > 1:
		Sfx.friend_down()
		run.shouted.emit("%s nodded off" % players[from]["name"], "Stand next to them to wake them")
	_all_down()


func _all_down() -> void:
	for id: int in players:
		if players[id]["in"] and not _dead.has(id):
			return
	_all("over", [])
	on_over(me)


func on_over(_from: int) -> void:
	if run != null and not _ended:
		_ended = true
		run.finally_()



func _wake(dt: float) -> void:
	var who: int = 0
	var best: float = NEAR
	if run.hero.alive:
		for id: int in mates:
			var m: Mate = mates[id]
			if not m.alive and m.pos.distance_to(run.hero.pos) < best:
				best = m.pos.distance_to(run.hero.pos)
				who = id
	if who == 0:
		waking = maxf(0.0, waking - dt * 2.0)
		return
	if waking >= 0.0 and int(waking / 0.3) != int((waking + dt) / 0.3):
		Sfx.climb("tick", int(waking / WAKE * 8.0), -6.0, 7)
	waking += dt
	(mates[who] as Mate).stirring = waking / WAKE
	run.prompt = "Waking %s...  %d%%" % [players[who]["name"], clampi(int(waking / WAKE * 100.0), 0, 99)]
	run.prompt_ok = true
	if waking >= WAKE:
		waking = -1.0
		Sfx.play("choir2", Sfx.tuned(), -4.0)
		wakes += 1
		run.heard.emit("wake", wakes)
		_tell(1, "woke", [who])


func on_woke(from: int, who: int) -> void:
	if not host or not players.has(from) or not players.has(who) or not _dead.has(who):
		return
	_dead.erase(who)
	_tell(who, "up", [str(players[from]["name"])])


func on_up(_from: int, by: String) -> void:
	if run != null and not run.hero.alive:
		run.get_up(0.4)
		run.said.emit("%s woke you" % by)





func use(t: Dictionary) -> void:
	_tell(1, "use", [run.things.find(t), str(t.get("to", ""))])


func on_use(from: int, k: int, to: String) -> void:
	if not host or run == null or not players.has(from):
		return
	var who: String = players[from]["name"]
	if not to.is_empty():
		if leaving <= 0.0 and (run.gates_list.has(to) and run.gate.has("node") or to == "over" and run.boss == null):
			going = to
			leaving = NAP if count() > 1 else 0.05
			if count() > 1:
				shout("%s jumped over the moon" % who if to == "over" else "%s opened a gate" % who, "Everybody leaves in %d seconds" % int(NAP))
		return
	if k < 0 or k >= run.things.size() or run.things[k]["used"]:
		return
	var t: Dictionary = run.things[k]
	if t["kind"] == "gong" and not run.called:
		_all("used", [k])
		run._use(t)
		_all("boss", [run.boss_kind, run.boss.id, t["at"]])
	elif t["kind"] == "shrine" and run._fight.is_empty():
		_all("used", [k])
		run._use(t)
	elif t["kind"] == "friend":
		_all("used", [k])
		run._use(t)
	elif t["kind"] == "smallbell" and not run.called and not t["used"]:
		_all("used", [k])
		run._use(t)


func on_used(_from: int, k: int) -> void:
	if run != null and k >= 0 and k < run.things.size():
		if run.things[k]["kind"] == "smallbell" and not run.things[k]["used"]:
			run.night.ring(run.things[k]["at"])
		elif run.things[k]["kind"] == "friend":
			run.choir.join(run.things[k])
		run.things[k]["used"] = true


func on_boss(_from: int, kind: int, id: int, at: Vector3) -> void:
	if run != null and not host:
		run.boss_comes(kind, at, id)


func boss_down(at: Vector3, list: PackedStringArray) -> void:
	_all("bossdown", [at, list, false])


func on_bossdown(_from: int, at: Vector3, list: PackedStringArray, late: bool) -> void:
	if run != null and not host:
		run.boss_goes(at, list, late)


func fight_won(at: Vector3) -> void:
	_all("fightwon", [at])
func on_fightwon(_from: int, at: Vector3) -> void:
	if run != null and not host:
		run.fight_won(at)


func shout(a: String, b: String) -> void:
	run.shouted.emit(a, b)
	_all("shouted", [a, b])
func on_shouted(_from: int, a: String, b: String) -> void:
	if run != null:
		run.shouted.emit(a, b)




func _leave() -> void:
	leaving = 0.0
	_dead.clear()
	_all("place", [going])
	run.leave_for(going)


func on_place(_from: int, id: String) -> void:
	if run != null and not host:
		run.leave_for(id)



func arrived() -> void:
	for id: int in mates:
		(mates[id] as Mate).alive = false
	if not run.hero.alive:
		run.get_up(0.5)
	leg += 1
	run.horde.set_role(not host, host)
	run.horde.set_sharing(true)
