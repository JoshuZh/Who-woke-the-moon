extends RefCounted
# A test player that plays like a person (R2-5 section 6): it sees only what the camera shows, notices threats late
# or not at all, holds a few threats in mind at once, re-plans a few times a second, and has stick and aim noise.
# Used by Bot when the lab runs with --profile novice|regular|veteran|looter|speedrunner|casual.

const PROFILES: Dictionary = {
	"novice": {"base": 0.33, "hick": 0.15, "clutter": 0.006, "miss": 0.10, "k": 2, "antic": 0.85, "antic_after": 3, "orient": 0.9, "plan": 0.22, "ang": 35.0, "habit": 0.30, "flee_boss": 0.25, "freeze": 0.12, "iframe": 0.30, "edge": 6.0, "turn": 360.0, "noise": 8.0, "cap": 60, "cone": 50.0, "near": 4.0, "useful": 20.0, "periph": 0.12, "audio": 0.45, "still": 0.15, "greed": 0.20, "kite": "back", "ring": 270.0, "ring_sd": 60.0, "moon": "freeze", "twitch": 0.20, "twitch_later": 0.08, "moon_panic": 0.5, "yawn": 1.0, "yawn_sd": 0.4, "yawn_miss": 0.15, "skill1": 0.3, "skill2": 0.15, "smash_gap": 120.0, "gadget": 0.4, "wr": 1.5, "evolve": 6.0, "new": 3.5, "new_full": 3.5, "likes": 0.3, "pair": 0.5, "pair_read": 0.3, "plan_b": 0.0, "econ": 0.0, "temp": 1.6, "catch": 0.1, "look_boss": 0.35, "read": 1.2, "stare_err": 0.40, "stare_err2": 0.10, "jump_err": 0.25, "trail_late": 6.0, "cam": 0.03, "slide": 0.1, "aim_err": 0.12, "detour": 0.3, "dens": 0.0, "hop": 0.0, "reroll": 0.0, "banish": 0.0, "deal": 0.15, "angel": 1.0},
	"regular": {"base": 0.28, "hick": 0.10, "clutter": 0.004, "miss": 0.04, "k": 3, "antic": 0.7, "antic_after": 3, "orient": 0.6, "plan": 0.15, "ang": 20.0, "habit": 0.0, "flee_boss": 0.0, "freeze": 0.04, "iframe": 0.60, "edge": 10.0, "turn": 540.0, "noise": 4.0, "cap": 120, "cone": 53.0, "near": 5.0, "useful": 30.0, "periph": 0.08, "audio": 0.35, "still": 0.06, "greed": 0.10, "kite": "orbit", "ring": 200.0, "ring_sd": 40.0, "moon": "mixed", "twitch": 0.05, "twitch_later": 0.05, "moon_panic": 0.2, "yawn": 0.5, "yawn_sd": 0.2, "yawn_miss": 0.03, "skill1": 0.7, "skill2": 0.6, "smash_gap": 0.0, "gadget": 0.7, "wr": 1.0, "evolve": 9.0, "new": 2.0, "new_full": 0.0, "likes": 1.2, "pair": 2.0, "pair_read": 1.0, "plan_b": 1.0, "econ": 0.5, "temp": 0.8, "catch": 0.2, "look_boss": 0.7, "read": 0.7, "stare_err": 0.0, "stare_err2": 0.0, "jump_err": 0.10, "trail_late": 0.0, "cam": 0.04, "slide": 0.6, "aim_err": 0.06, "detour": 0.5, "dens": 1.5, "hop": 0.0, "reroll": 0.05, "banish": 0.0, "deal": 0.35, "angel": 1.0},
	"veteran": {"base": 0.23, "hick": 0.05, "clutter": 0.002, "miss": 0.015, "k": 4, "antic": 0.6, "antic_after": 1, "orient": 0.4, "plan": 0.10, "ang": 10.0, "habit": 0.0, "flee_boss": 0.0, "freeze": 0.0, "iframe": 0.90, "edge": 14.0, "turn": 900.0, "noise": 2.0, "cap": 200, "cone": 53.0, "near": 6.0, "useful": 45.0, "periph": 0.04, "audio": 0.25, "still": 0.03, "greed": 0.05, "kite": "loop", "ring": 180.0, "ring_sd": 20.0, "moon": "sneak", "twitch": 0.02, "twitch_later": 0.02, "moon_panic": 0.05, "yawn": 0.3, "yawn_sd": 0.1, "yawn_miss": 0.01, "skill1": 1.0, "skill2": 1.0, "smash_gap": 0.0, "gadget": 1.0, "wr": 0.6, "evolve": 9.0, "new": 1.0, "new_full": -2.0, "likes": 2.5, "pair": 3.0, "pair_read": 1.0, "plan_b": 2.5, "econ": 1.5, "temp": 0.35, "catch": 0.5, "look_boss": 0.9, "read": 0.3, "stare_err": 0.0, "stare_err2": 0.0, "jump_err": 0.03, "trail_late": 0.0, "cam": 0.06, "slide": 0.8, "aim_err": 0.03, "detour": 0.7, "dens": 2.5, "hop": 0.0, "reroll": 0.15, "banish": 1.0, "deal": 0.6, "angel": 1.0},
}
# Extra personas built on a base profile.
const EXTRA: Dictionary = {
	"looter": ["regular", {"greed": 0.35, "ring": 320.0, "ring_sd": 30.0, "detour": 1.0, "econ": 1.5}],
	"speedrunner": ["veteran", {"ring": 120.0, "ring_sd": 10.0, "detour": 0.0, "greed": 0.0}],
	"casual": ["novice", {"base": 0.39, "cap": 45, "plan": 0.26, "temp": 2.0, "skill1": 0.25}],
}
# Which skill (0 or 1) keeps the hero safe, per hero.
const ESCAPE: Dictionary = {"goose": 0, "bill": 0, "knight": 0, "frog": 0, "raccoon": 0, "sloth": 0, "mole": 0, "octo": 0, "toot": 0, "ben": 0, "wick": 1, "tuck": 1, "fish": 1}

var name: String = "regular"
var p: Dictionary = {}
var bot: Object
var rng: = RandomNumberGenerator.new()

var seen: Dictionary = {}
var _born_seen: Dictionary = {}
var _habit_of: Dictionary = {}
var _greedy: Dictionary = {}
var _met_src: Dictionary = {}
var _recent: Array = []
var _next_plan: float = 0.0
var _dir: = Vector3.ZERO
var _aim_dir: = Vector3.ZERO
var _jump_was: bool = false
var _tokens: float = 3.0
var _slide_t: float = 0.0
var _slide_on: bool = false
var _token_t: float = 0.0
var _mv: = Vector3.ZERO
var _yaw: float = 0.0
var _freeze: float = -1.0
var _orient: float = -1.0
var _side: float = 1.0
var _side_t: float = 0.0
var _still_until: float = -1.0
var _still_check: float = 0.0
var _stuck: float = 0.0
var _last: = Vector3.ZERO
var _decisions: Array = []
var _boss_was: bool = false
var _stage_was: int = -1
var _shout_n: int = 0
var _trail: Array = []
var _trail_t: float = 0.0
var _look_boss: bool = true
var _look_t: float = 0.0
var _moon_was: String = ""
var _moon_seen: float = INF
var _moon_twitch: float = -1.0
var _moon_panic: bool = false
var _moon_hp: float = 0.0
var _looks: int = 0
var _ready_was: Array = [false, false]
var _will: Array = [false, false]
var _reroll: Array = [0.0, 0.0]
var _smash_t: float = -999.0
var _gadget_t: float = 0.0
var _jump_t: float = 0.0
var _panic_t: float = 0.0
var _escape_due: bool = false
var _stare_skip: Dictionary = {}
# r3 knobs (AD-01). They draw from their own generator so the r2 decisions keep their random stream.
var rng2: = RandomNumberGenerator.new()
var _calm_t: float = 0.0
var _hop_on: bool = false
var _hop_t: float = 0.0
var _hop_kick: float = 0.0
var _visit_want: Dictionary = {}
var _quiet: Dictionary = {}
var _lv_was: Dictionary = {}

var stats: Dictionary = {"perceived": 0, "missed": 0, "late": 0, "delay_sum": 0.0, "freezes": 0, "habit": 0, "flee_boss": 0, "skill1": 0, "skill2": 0, "escape_skill": 0, "smash": 0, "gadget": 0, "jumps": 0, "turns": 0, "capped": 0, "plans": 0, "cards": 0, "items": 0, "wish": "", "overwhelm": 0.0, "skill_idle": 0.0, "moon_twitch": 0, "moon_missed": 0, "moon_panic": 0, "picks": [], "hop_starts": 0, "hop_time": 0.0, "visitors": 0, "deals": 0, "angels": 0, "rerolls": 0, "banishes": 0, "keystone": ""}


func _init(n: String, b: Object, seed_: int) -> void:
	bot = b
	name = n
	if EXTRA.has(n):
		p = (PROFILES[EXTRA[n][0]] as Dictionary).duplicate()
		p.merge(EXTRA[n][1], true)
	else:
		p = (PROFILES.get(n, PROFILES["regular"]) as Dictionary).duplicate()
	for kv: String in OS.get_environment("WWM_P").split(",", false):
		var two: PackedStringArray = kv.split("=")
		if two.size() == 2 and p.has(two[0]):
			p[two[0]] = type_convert(two[1], typeof(p[two[0]]))
	rng.seed = hash(n) ^ seed_
	rng2.seed = hash([n, seed_, "knobs"])
	bot.ring_at = maxf(60.0, float(p["ring"]) + rng.randfn(0.0, float(p["ring_sd"])))


func _now(run: Run) -> float:
	return run.time


func _fwd() -> Vector3:
	return Vector3(- sin(_yaw), 0, - cos(_yaw))


# Can the player see this point now? The camera sits behind the hero and looks along _yaw.
func _visible(h: Hero, at: Vector3) -> bool:
	var o: Vector3 = at - h.pos
	o.y = 0.0
	if o.length() < float(p["near"]):
		return true
	var cam: Vector3 = h.pos - _fwd() * 7.0
	var v: Vector3 = at - cam
	v.y = 0.0
	return v.length() < 70.0 and rad_to_deg(_fwd().angle_to(v.normalized())) < float(p["cone"])


func _angle_off(h: Hero, at: Vector3) -> float:
	var v: Vector3 = at - (h.pos - _fwd() * 7.0)
	v.y = 0.0
	return rad_to_deg(_fwd().angle_to(v.normalized())) if v.length() > 0.1 else 0.0


func _load(run: Run, foes_seen: int) -> float:
	var near: int = 0
	for t: Dictionary in run.threats:
		if run.time - float(t["born"]) < 1.0:
			near += 1
	return minf(2.5, 1.0 + foes_seen / 40.0 + near / 10.0)


# Perception: each new threat gets a time at which the player notices it, or INF if never.
func _sense(run: Run, foes_seen: int) -> void:
	var h: Hero = run.hero
	var now: float = run.time
	var fresh: Array = []
	for t: Dictionary in run.threats:
		var id: int = t["id"]
		if seen.has(id):
			continue
		if t["shape"] == "stare":
			var known: bool = _met_src.has(str(t["src"]))
			var rd: float = 0.0 if name in ["veteran", "speedrunner"] and run.met.has(run.boss.born() if run.boss != null else "") else float(p["read"])
			rd *= rng.randf_range(0.8, 1.25)
			seen[id] = float(t["born"]) + rd
			var err: float = float(p["stare_err"] if not known else p["stare_err2"])
			_stare_skip[id] = rng.randf() < err
			_met_src[str(t["src"])] = true
			continue
		var vis: bool = _visible(h, t["p"])
		if t["shape"] == "beam":
			vis = vis or Vector2(h.pos.x - t["p"].x, h.pos.z - t["p"].z).length() < 30.0
		var loud: bool = bool(t.get("loud", false))
		if not vis and not loud:
			if now > float(t["until"]):
				seen[id] = INF
				stats["missed"] += 1
			continue
		fresh.append(t)
	if fresh.is_empty():
		return
	var ld: float = _load(run, foes_seen)
	var k: int = fresh.size()
	for t: Dictionary in fresh:
		var id: int = t["id"]
		stats["perceived"] += 1
		if rng.randf() < float(p["miss"]) * ld:
			seen[id] = INF
			stats["missed"] += 1
			continue
		var d: float = float(p["base"]) + float(p["hick"]) * minf(2.0, log(float(k)) / log(2.0))
		var alike: int = 0
		for o: Dictionary in run.threats:
			if o != t and Vector2(o["p"].x - t["p"].x, o["p"].z - t["p"].z).length() < 6.0:
				alike += 1
		d += float(p["clutter"]) * mini(alike + foes_seen / 6, 40)
		var vis: bool = _visible(h, t["p"])
		if not vis:
			d += float(p["audio"])
		elif _angle_off(h, t["p"]) > float(p["useful"]):
			d += float(p["periph"])
		if bool(t.get("loud", false)):
			d -= 0.03
		var src: String = str(t["src"])
		var met: int = int(_met_src.get(src, 0))
		if met >= int(p["antic_after"]):
			d *= float(p["antic"])
		_met_src[src] = met + 1
		d *= exp(rng.randfn(0.0, 0.25))
		var at: float = maxf(now, float(t["born"])) + d
		seen[id] = at
		stats["delay_sum"] += d
		if at > float(t["fire"]) - 0.25:
			stats["late"] += 1
		_recent.append(at)
		_greedy[id] = rng.randf() < float(p["greed"])
		_habit_of[id] = rng.randf() < float(p["habit"])
	_recent = _recent.filter(func(x: float) -> bool: return x > now - 0.5)
	if _recent.size() >= 3 and rng.randf() < float(p["freeze"]) and _freeze < now:
		_freeze = now + rng.randf_range(0.2, 0.4)
		stats["freezes"] += 1
		_recent.clear()


func known(run: Run) -> Array:
	var now: float = run.time
	var out: Array = []
	for t: Dictionary in run.threats:
		if t["shape"] == "stare" or not run.threat_danger(t):
			continue
		if float(seen.get(t["id"], INF)) <= now and now <= float(t["until"]) + 0.05:
			out.append(t)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["fire"]) < float(b["fire"]))
	var room: int = int(p["k"])
	var kept: Array = []
	for t: Dictionary in out:
		var cost: int = 2 if t["shape"] in ["sweep", "beam"] or float(t["fire"]) - now < 0.4 and float(t["r"]) < 2.5 else 1
		if room - cost < 0:
			break
		room -= cost
		kept.append(t)
	if out.size() > kept.size():
		stats["overwhelm"] += 1.0 / 60.0
	return kept


func perceived(id: int, fire: float) -> String:
	var s: float = float(seen.get(id, INF))
	if s == INF:
		return "never"
	return "late" if s > fire - 0.25 else "seen"


func _stare_on(run: Run) -> bool:
	for t: Dictionary in run.threats:
		if t["shape"] == "stare" and run.time >= float(seen.get(t["id"], INF)) and run.time <= float(t["until"]) and not _stare_skip.get(t["id"], false):
			return true
	return false


# Decisions (big turns, skill presses, jumps) come from a bucket that refills at the profile's rate per minute,
# so a burst of a few is fine but a person can not keep up more than that rate.
func _decide(now: float) -> bool:
	_tokens = minf(3.0, _tokens + (now - _token_t) * float(p["cap"]) / 60.0)
	_token_t = now
	_decisions = _decisions.filter(func(x: float) -> bool: return x > now - 60.0)
	if _tokens < 1.0:
		stats["capped"] += 1
		return false
	_tokens -= 1.0
	_decisions.append(now)
	return true


func _foes(run: Run) -> Array:
	var h: Hero = run.hero
	var out: Array = []
	for id: int in run.horde.nearest_n(h.pos + Vector3(0, 0.8, 0), 9.0, 24):
		var at: Vector3 = run.horde.foe_pos(id)
		if _visible(h, at):
			out.append(at)
	return out


func _speed(h: Hero) -> float:
	return maxf(5.0, h.stat("speed"))


func _plan(run: Run, foes: Array, threats: Array) -> void:
	var h: Hero = run.hero
	var now: float = run.time
	stats["plans"] += 1
	var away: = Vector3.ZERO
	for at: Vector3 in foes:
		var v: Vector3 = h.pos - at
		v.y = 0.0
		var d: float = maxf(0.6, v.length())
		away += v.normalized() * (7.0 / (d * d + 1.5))
	if run.boss != null:
		var bv: Vector3 = h.pos - run.boss.at
		bv.y = 0.0
		away += bv.normalized() * clampf(8.0 - bv.length(), -4.0, 9.0) * 0.4
	if run.co != null:
		for m: Mate in run.co.mates.values():
			if not m.alive and m.pos.distance_to(h.pos) < 7.0:
				away *= 0.15
	if now > _side_t:
		_side_t = now + (rng.randf_range(4.0, 9.0) if p["kite"] == "orbit" else rng.randf_range(3.0, 6.0))
		_side = - _side if rng.randf() < 0.5 else _side
	var goal: Vector3 = bot._want(run)
	var gift: Vector3 = _visit(run)
	if gift != Vector3.INF:
		goal = gift
	bot.goal = goal
	var to: Vector3 = goal - h.pos
	to.y = 0.0
	var want: Vector3 = to.normalized() * (1.0 if to.length() > 1.2 else 0.0) + away * 0.7
	if away.length() > 1.2 and p["kite"] != "back":
		want += away.cross(Vector3.UP).normalized() * _side * 0.8
	if foes.is_empty() and run.boss == null and to.length() > 1.2 and now > _still_check:
		_still_check = now + 3.0
		if rng.randf() < float(p["still"]):
			_still_until = now + 3.0
	if now < _still_until and foes.is_empty() and threats.is_empty():
		_dir = Vector3.ZERO
		_aim_dir = Vector3.ZERO
		return
	var spd: float = _speed(h)
	var edge: float = World.EDGE - float(p["edge"])
	var cur: Vector3 = _mv if _mv.length() > 0.1 else want.normalized()
	var best: = Vector3.ZERO
	var best_s: float = - INF
	var stay_s: float = 0.0
	var steps: bool = run.boss != null and run.boss.state == "sign_steps" and not (not run.met.has(run.boss.born()) and run.boss.own != null and run.boss.own.age < float(p["trail_late"]))
	var habit: bool = false
	var flee: bool = false
	var l: Vector3 = run.horde.loot_near(h.pos, 9.0)
	var for_loot: bool = goal != Vector3.INF and l.y > -900.0 and l.distance_to(goal) < 1.5 and to.length() < 8.0
	for t: Dictionary in threats:
		if _habit_of.get(t["id"], false):
			habit = true
	for i: int in 17:
		var dir: Vector3 = Vector3.ZERO if i == 16 else Vector3(sin(TAU * i / 16.0), 0, cos(TAU * i / 16.0))
		var s: float = dir.dot(want.normalized()) * minf(2.0, want.length() + 0.5) if i < 16 else -0.4
		for t: Dictionary in threats:
			if for_loot and _greedy.get(t["id"], false):
				continue
			var at_t: float = maxf(0.05, float(t["fire"]) - now)
			var hit: bool = false
			for x: float in [minf(at_t, 1.3), minf(at_t, 1.3) + 0.25]:
				var q: Vector3 = h.pos + dir * spd * x
				if run.threat_inside(t, q, now + x, 0.7):
					hit = true
					break
			if hit:
				s -= 100.0 if float(t["hurts"]) > 0.0 or t["shape"] != "disc" else 60.0
		if i < 16 and float(p["dens"]) > 0.0:
			var crowd_s: float = 0.0
			for x: float in [0.3, 0.6]:
				var q: Vector3 = h.pos + dir * spd * x
				for f: Vector3 in foes:
					var fq: Vector3 = f + (h.pos - f).normalized() * 5.0 * x
					var dd: float = Vector2(q.x - fq.x, q.z - fq.z).length_squared()
					crowd_s += 1.0 / (1.0 + dd / 1.5)
			s -= crowd_s * float(p["dens"])
		var ahead: Vector3 = h.pos + dir * 8.0
		if Vector2(ahead.x, ahead.z).length() > edge:
			s -= 3.0
		if steps and i < 16:
			var q2: Vector3 = h.pos + dir * 2.0
			for c: Array in _trail:
				if now - float(c[1]) > 1.0 and now - float(c[1]) < 10.0 and Vector2(q2.x - c[0].x, q2.z - c[0].z).length() < 1.4:
					s -= 8.0
					break
		if i == 16:
			stay_s = s
		if s > best_s:
			best_s = s
			best = dir
	var dodging: bool = not threats.is_empty() and stay_s < -50.0 or best_s < -50.0
	if habit and dodging and cur.length() > 0.1 and rad_to_deg(cur.angle_to(best)) > 60.0:
		best = cur
		stats["habit"] += 1
	elif dodging and run.boss != null and rng.randf() < float(p["flee_boss"]):
		var fb: Vector3 = h.pos - run.boss.at
		fb.y = 0.0
		if fb.length() > 0.5:
			best = fb.normalized()
			flee = true
			stats["flee_boss"] += 1
	if best_s < -50.0:
		_escape_due = rng.randf() < float(p["iframe"])
	# A person holds a heading until the wanted one is clearly different; each clear change is one decision.
	var turn: float = rad_to_deg(_aim_dir.angle_to(best)) if _aim_dir.length() > 0.1 and best.length() > 0.1 else 180.0
	if (_aim_dir.length() > 0.1) == (best.length() > 0.1) and turn <= 30.0:
		return
	if turn > 60.0:
		if not _decide(now):
			return
		stats["turns"] += 1
	_aim_dir = best
	if best.length() > 0.1 and not flee:
		best = best.rotated(Vector3.UP, deg_to_rad(rng.randfn(0.0, float(p["ang"]) if dodging else float(p["ang"]) * 0.3)))
	_dir = best


func think(run: Run, inp: LocalInput) -> Dictionary:
	var h: Hero = run.hero
	var dt: float = 1.0 / 60.0
	var now: float = run.time
	var foes: Array = _foes(run)
	_sense(run, foes.size())
	if (run.boss != null) != _boss_was or run.stage_i != _stage_was:
		_boss_was = run.boss != null
		_stage_was = run.stage_i
		_orient = now + float(p["orient"])
	if now > _trail_t:
		_trail_t = now + 0.25
		_trail.append([h.pos, now])
		if _trail.size() > 60:
			_trail.pop_front()
	var threats: Array = known(run)
	if now >= _next_plan and now >= _orient:
		_next_plan = now + float(p["plan"]) * rng.randf_range(0.8, 1.2)
		_plan(run, foes, threats)
	# Motor: limited turn rate and stick noise.
	if _dir.length() < 0.1:
		_mv = Vector3.ZERO
	else:
		if _mv.length() < 0.1:
			_mv = _dir
		var a: float = _mv.signed_angle_to(_dir, Vector3.UP)
		var most: float = deg_to_rad(float(p["turn"])) * dt
		_mv = _mv.rotated(Vector3.UP, clampf(a, - most, most)).normalized()
	var mv: Vector3 = _mv.rotated(Vector3.UP, deg_to_rad(rng.randfn(0.0, float(p["noise"])))) if _mv.length() > 0.1 else Vector3.ZERO
	var out: = Vector2(h.pos.x, h.pos.z)
	if out.length() > World.EDGE - float(p["edge"]) and mv.length() > 0.1:
		mv = (mv - Vector3(out.x, 0, out.y).normalized() * 1.4).normalized()
	_stuck = _stuck + dt if h.pos.distance_to(_last) < 0.05 and mv.length() > 0.1 else maxf(0.0, _stuck - dt)
	_last = h.pos
	if _stuck > 1.2:
		mv = mv.rotated(Vector3.UP, 1.8 * _side)
	# Camera.
	if now > _look_t:
		_look_t = now + rng.randf_range(2.0, 4.0)
		_look_boss = rng.randf() < float(p["look_boss"])
	var see: Vector3 = mv if mv.length() > 0.1 else _fwd()
	if run.boss != null and _look_boss and run.boss.at.distance_to(h.pos) < 50.0:
		see = run.boss.at - h.pos
	if see.length() > 0.1:
		_yaw = lerp_angle(_yaw, atan2(- see.x, - see.z), float(p["cam"]))
	var gun: Vector3 = bot._aim(run) if run.quirk.gun else Vector3.INF
	inp.pitch = -0.3
	if gun != Vector3.INF:
		var v: Vector3 = gun - (h.pos + Vector3(0, 2.1, 0))
		_yaw = lerp_angle(_yaw, atan2(- v.x, - v.z) + rng.randfn(0.0, float(p["aim_err"])), 0.22)
		inp.pitch = clampf(atan2(v.y, Vector2(v.x, v.z).length()), -1.2, 0.5)
	inp.yaw = _yaw
	var none: Dictionary = {"move": Vector2.ZERO, "yaw": _yaw, "pitch": inp.pitch, "fire": false, "jump": false, "slide": false, "jump_now": false, "skill_now": false, "skill2_now": false, "gadget_now": false, "smash_now": false, "use_now": false}
	if _moon(run, dt):
		return none
	if _stare_on(run) or now < _freeze:
		return none
	var crowd: int = 0
	for at: Vector3 in foes:
		if at.distance_to(h.pos) < 6.0:
			crowd += 1
	var to: Vector3 = bot.goal - h.pos if bot.goal != Vector3.INF else Vector3.ZERO
	to.y = 0.0
	var use: bool = to.length() < 2.8 and not run.prompt.is_empty() and run.prompt_ok
	if use and not _means_gong(run) and _prompt_kind(run) == "gong":
		use = false
	# Skills.
	var s1: bool = false
	var s2: bool = false
	var esc: int = int(ESCAPE.get(str(h.data["id"]), -1))
	for k: int in 2:
		var ready: bool = h.alive and h.left[k] > 0
		if ready and (not _ready_was[k] or now > _reroll[k]) and not _will[k]:
			_reroll[k] = now + 4.0
			_will[k] = rng.randf() < float(p["skill1" if k == 0 else "skill2"]) and not (k == 1 and name in ["novice", "casual"] and run.time < 180.0 and run.first_nights)
		_ready_was[k] = ready
		if ready and crowd >= 4:
			stats["skill_idle"] += dt
	var panic: bool = h.hp < float(run.stat["hp"]) * 0.35
	if _escape_due and esc >= 0 and h.left[esc] > 0:
		if esc == 0:
			s1 = true
		else:
			s2 = true
		stats["escape_skill"] += 1
	_escape_due = false
	for k: int in 2:
		var calm_threats: bool = threats.filter(func(t: Dictionary) -> bool: return float(t["fire"]) - now < 2.0).is_empty()
		if not (h.alive and h.left[k] > 0) or k == esc and name in ["veteran", "speedrunner"] and not panic and not (crowd >= 6 and calm_threats and run.boss == null):
			continue
		var go: bool = false
		match p["moon"]:
			"freeze":
				go = _will[k] and crowd >= 1 or panic and now > _panic_t
			"mixed":
				go = _will[k] and crowd >= 4 or panic and k == esc
			_:
				go = crowd >= 4 or panic and k == esc
		if go:
			if k == 0:
				s1 = true
			else:
				s2 = true
	if panic and s1 or panic and s2:
		_panic_t = now + 1.0
	if (s1 or s2) and not _decide(now):
		s1 = false
		s2 = false
	if s1:
		stats["skill1"] += 1
		_will[0] = false
	if s2:
		stats["skill2"] += 1
		_will[1] = false
	var smash: bool = false
	if p["smash_gap"] > 0.0:
		smash = crowd > 5 and now - _smash_t > float(p["smash_gap"])
	elif name in ["veteran", "speedrunner"]:
		smash = crowd >= 5 and threats.filter(func(t: Dictionary) -> bool: return float(t["fire"]) - now < 1.5).is_empty()
	else:
		smash = crowd >= 7
	if smash:
		if now - _smash_t > 0.5:
			stats["smash"] += 1
		_smash_t = now
	var gadget: bool = false
	if now > _gadget_t and (crowd >= 3 or run.boss != null and h.hp < float(run.stat["hp"]) * 0.6):
		_gadget_t = now + 3.0
		gadget = rng.randf() < float(p["gadget"])
		if gadget:
			stats["gadget"] += 1
	# Jumps: when stuck, at sheep rows, and (novices) in a panic.
	var jump: bool = _stuck > 0.25
	if run.boss != null and run.boss.state == "sign_stampede" and run.boss.own != null and now > _jump_t:
		for m: MeshInstance3D in run.boss.own._props:
			if m.visible and Vector2(m.position.x - h.pos.x, m.position.z - h.pos.z).length() < 2.6:
				if rng.randf() >= float(p["jump_err"]):
					jump = true
				_jump_t = now + 0.6
				break
	if p["moon"] == "freeze" and crowd >= 6 and now > _jump_t and rng.randf() < 3.0 / 60.0 * float(p["plan"]):
		jump = true
		_jump_t = now + 1.0
	if jump and not _stuck > 0.25 and not _jump_was:
		if not _decide(now):
			jump = false
	if jump and not _jump_was:
		stats["jumps"] += 1
	_jump_was = jump
	var m3: Vector3 = Basis(Vector3.UP, - _yaw) * mv.limit_length(1.0)
	var far: bool = to.length() > 9.0 and crowd < 2
	var near_boss: bool = run.boss != null and run.boss.at.distance_to(h.pos) < 26.0
	if now > _slide_t:
		_slide_t = now + 2.0
		_slide_on = rng.randf() < float(p["slide"])
	var slide: bool = far and _slide_on and foes.size() < 3 and not (near_boss and name in ["veteran", "speedrunner"])
	var hop: bool = _hopping(run, threats, mv, use)
	if hop:
		slide = false
		stats["hop_time"] += dt
		if h.grounded and h.hops == 0 and not jump and now > _hop_kick:
			_hop_kick = now + 0.5
			if _decide(now):
				jump = true
				stats["hop_starts"] += 1
	return {"move": Vector2(m3.x, m3.z), "yaw": _yaw, "pitch": inp.pitch, "fire": gun != Vector3.INF, "jump": h.vel.y > 0.0 and not slide or hop, "slide": slide, "jump_now": jump, "skill_now": s1, "skill2_now": s2, "gadget_now": gadget, "smash_now": smash, "use_now": use}


# Knob hop: chain hops (autohop, jump held) when no threat has been known for 2 s and the moon is not yawning or looking.
# Off in every profile (it made r2 regulars die to the moon and early crowds, so baselines stay E0-comparable);
# turn it on for movement sweeps with WWM_P="hop=0.6" (the chance that each 2 s calm window is hopped).
# The thing the use prompt belongs to, found the way run._things finds it (nearest unused thing within its reach).
func _prompt_kind(run: Run) -> String:
	var h: Vector3 = run.hero.pos
	var kind: String = ""
	var bd: float = 99.0
	for t: Dictionary in run.things:
		if t["used"] or t["kind"] in ["page", "friend", "moonspring", "trampoline"]:
			continue
		var d: float = Vector2(t["at"].x - h.x, t["at"].z - h.z).length()
		if d < run._reach(str(t["kind"])) and absf(t["at"].y - h.y) < 4.0 and d < bd:
			bd = d
			kind = str(t["kind"])
	return kind


# r2's ring logic (bot._want): the bot means to ring the gong once the stage has run ring_at seconds and no boss was called.
func _means_gong(run: Run) -> bool:
	return run.stage_time > float(bot.ring_at) and not run.called


func _hopping(run: Run, threats: Array, mv: Vector3, use: bool) -> bool:
	var now: float = run.time
	if not threats.is_empty():
		_calm_t = now
	if now > _hop_t:
		_hop_t = now + 2.0
		_hop_on = rng2.randf() < float(p.get("hop", 0.0))
	return _hop_on and now - _calm_t >= 2.0 and mv.length() > 0.1 and run.hero.alive and not use and run.moon.state.is_empty()


# Knob deals: walk to a devil deal (deal chance per profile) or an angel (always) once it shows at the gates.
func _visit(run: Run) -> Vector3:
	if run.boss != null:
		return Vector3.INF
	for t: Dictionary in run.things:
		var k: String = str(t["kind"])
		if not k in ["deal", "angel"]:
			continue
		var key: String = "%s %d %d" % [k, roundi(t["at"].x * 10.0), roundi(t["at"].z * 10.0)]
		if not _visit_want.has(key):
			_visit_want[key] = rng2.randf() < float(p.get(k, 0.0))
			stats["visitors"] += 1
		if t["used"]:
			if _visit_want[key] and _visit_want[key] is bool:
				stats["deals" if k == "deal" else "angels"] += 1
				_visit_want[key] = 2
			continue
		if _visit_want[key] is bool and _visit_want[key]:
			return t["at"]
	return Vector3.INF


# A card's score without chance (the pair line counts at its read rate). Used by the knobs only.
func _score(run: Run, o: Dictionary) -> float:
	var kind: String = str(o["kind"])
	var id: String = str(o["id"])
	var weapons: int = run.arms.slots.size()
	var s: float = float(o["rarity"]) * float(p["wr"])
	match kind:
		"evolve": s += float(p["evolve"])
		"new":
			s += float(p["new"]) if weapons < (4 if name in ["regular", "looter"] else 3) else float(p["new_full"])
		"weapon": s += 2.0
		"charm": s += 1.2
		"habit": s += 1.4
		"knack": s += 2.0
	var wk: String = str(Db.WEAPON_KIND.get(id, Db.kind(id)))
	if not wk.is_empty() and run._likes.has(wk):
		s += float(p["likes"])
	var lines: Array = o["lines"] as Array if o["lines"] is Array else Array(o["lines"])
	if lines.any(func(l: String) -> bool: return l.contains(" needs this to become ")):
		s += float(p["pair"]) * float(p["pair_read"])
	if kind == "new" and name in ["veteran", "speedrunner"] and weapons >= 3 and not run._likes.has(wk):
		s -= 2.0
	return s


# Knob reroll (AD-21): the card page asks this before pick(). Novice never, regular 5%, veteran 15%, only when no card scores above 2.
func wants_reroll(run: Run) -> bool:
	if float(p.get("reroll", 0.0)) <= 0.0 or run.offers.is_empty():
		return false
	for o: Dictionary in run.offers:
		if _score(run, o) > 2.0:
			return false
	if rng2.randf() < float(p["reroll"]):
		stats["rerolls"] += 1
		return true
	return false


# Knob banish (AD-22): once the weapon slots are full, a weapon not levelled in the last 6 card pages. "" for none.
func wants_banish(run: Run) -> String:
	if float(p.get("banish", 0.0)) <= 0.0 or run.arms.slots.size() < run.night.arms():
		return ""
	for w: Dictionary in run.arms.slots:
		var id: String = str(w["id"])
		if int(_quiet.get(id, 0)) >= 6 and rng2.randf() < float(p["banish"]):
			_quiet.erase(id)
			stats["banishes"] += 1
			return id
	return ""


func _count_quiet(run: Run) -> void:
	for w: Dictionary in run.arms.slots:
		var id: String = str(w["id"])
		var lv: int = int(w["level"]) + (100 if bool(w.get("evo", false)) else 0)
		_quiet[id] = 0 if int(_lv_was.get(id, -1)) != lv else int(_quiet.get(id, 0)) + 1
		_lv_was[id] = lv


func _is_key(id: String) -> bool:
	var i: int = Db.at(Db.ITEMS, id)
	return i >= 0 and bool(Db.ITEMS[i].get("keystone", false))


# Knob keystones (PD5-8): only one of the kinds the hero likes, and never Featherweight.
func _keystone_ok(run: Run, id: String) -> bool:
	return id != "featherweight" and run._likes.has(Db.kind(id))


# The moon: true when the player holds still this frame.
func _moon(run: Run, _dt: float) -> bool:
	var m: Gaze = run.moon
	var h: Hero = run.hero
	var now: float = run.time
	if m.state != _moon_was:
		if _moon_was.is_empty() and m.state == "yawn":
			_looks += 1
			var miss: float = float(p["yawn_miss"]) if run.first_nights and _looks <= 2 else float(p["yawn_miss"]) * 0.33
			if rng.randf() < miss:
				_moon_seen = INF
				stats["moon_missed"] += 1
			else:
				_moon_seen = now + maxf(0.1, rng.randfn(float(p["yawn"]), float(p["yawn_sd"])))
			var tw: float = float(p["twitch"]) if _looks <= 2 else float(p["twitch_later"])
			_moon_twitch = now + rng.randf_range(3.0, 9.0) if rng.randf() < tw else -1.0
			_moon_panic = false
			_moon_hp = h.hp
		_moon_was = m.state
	if not m.down():
		return false
	if m.caught and _moon_seen == INF:
		_moon_seen = now + float(p["base"])
	if now < _moon_seen:
		return false
	if _moon_twitch > 0.0 and now >= _moon_twitch and now < _moon_twitch + 0.15:
		if now - _moon_twitch < 0.02:
			stats["moon_twitch"] += 1
		return false
	if h.hp < _moon_hp - 0.5 and not _moon_panic:
		_moon_panic = true
		if rng.randf() < float(p["moon_panic"]):
			stats["moon_panic"] += 1
			_moon_seen = INF
			return false
	_moon_hp = h.hp
	var d: float = Movers.d2(m.at, h.pos)
	match p["moon"]:
		"freeze":
			return true
		"mixed":
			return not (h.hp > float(run.stat["hp"]) * 0.8 and m.state == "look" and d > m.radius() + 12.0 and m.noise < 0.6 and not m.caught)
		_:
			var soon: float = Movers.d2(m.at + m.vel * 0.3, h.pos)
			return m.state == "yawn" or m.caught or m.noise >= 0.4 or soon < m.radius() + 10.0 or d < m.radius() + 6.0
	return true


func pick(run: Run) -> int:
	stats["cards"] += 1
	_count_quiet(run)
	var scores: Array = []
	var weapons: int = run.arms.slots.size()
	for o: Dictionary in run.offers:
		var kind: String = str(o["kind"])
		var id: String = str(o["id"])
		var s: float = float(o["rarity"]) * float(p["wr"])
		match kind:
			"evolve": s += float(p["evolve"])
			"new":
				s += float(p["new"]) if weapons < (4 if name in ["regular", "looter"] else 3) else float(p["new_full"])
			"weapon": s += 2.0
			"charm": s += 1.2
			"habit": s += 1.4
			"knack": s += 2.0
		var wk: String = str(Db.WEAPON_KIND.get(id, Db.kind(id)))
		if not wk.is_empty() and run._likes.has(wk):
			s += float(p["likes"])
		var lines: Array = o["lines"] as Array if o["lines"] is Array else Array(o["lines"])
		if lines.any(func(l: String) -> bool: return l.contains(" needs this to become ")) and rng.randf() < float(p["pair_read"]):
			s += float(p["pair"])
		if not run._lead.is_empty() and (id == run._lead or kind == "charm" and lines.any(func(l: String) -> bool: return l.contains(" needs this to become "))):
			s += float(p["plan_b"])
		if run.time < 300.0 and id in ["magnet", "bigears", "piggy", "xp", "coins"]:
			s += float(p["econ"])
		if kind == "new" and name in ["veteran", "speedrunner"] and weapons >= 3 and not run._likes.has(wk):
			s -= 2.0
		scores.append(s)
	var mx: float = -INF
	for s: float in scores:
		mx = maxf(mx, s)
	var sum: float = 0.0
	var w: Array = []
	for s: float in scores:
		var e: float = exp((s - mx) / float(p["temp"]))
		w.append(e)
		sum += e
	var x: float = rng.randf() * sum
	var best: int = 0
	for i: int in w.size():
		x -= float(w[i])
		if x <= 0.0:
			best = i
			break
	if (stats["picks"] as Array).size() < 80:
		stats["picks"].append([snappedf(run.time, 1.0), run.offers.map(func(o: Dictionary) -> String: return "%s:%s" % [o["kind"], o["id"]]), best])
	return best


func pick_item(run: Run) -> String:
	stats["items"] += 1
	for id: String in run.picks:
		if _is_key(id) and _keystone_ok(run, id):
			stats["keystone"] = id
			return id
	var plain: Array = Array(run.picks).filter(func(id: String) -> bool: return not _is_key(id))
	if plain.size() < run.picks.size() and not plain.is_empty():
		if name in ["novice", "casual"]:
			return plain[0] if rng.randf() < 0.5 else plain[rng.randi() % plain.size()]
		for id: String in plain:
			if run.fits(id):
				return id
		return plain[0]
	if name in ["novice", "casual"]:
		return run.picks[0] if rng.randf() < 0.5 else run.picks[rng.randi() % run.picks.size()]
	var best: String = run.picks[0]
	for id: String in run.picks:
		var a: bool = run.fits(id)
		var b: bool = run.fits(best)
		if a and not b or a == b and not run.goes_with(id).is_empty() and run.goes_with(best).is_empty():
			best = id
	return best


func pick_wish(run: Run) -> int:
	var ws: PackedStringArray = run.night.wishes
	var free: Array = []
	var dear: Array = []
	for i: int in ws.size():
		if Nights.wish(ws[i]).has("catch"):
			dear.append(i)
		else:
			free.append(i)
	var i: int = 0
	if not dear.is_empty() and (free.is_empty() or rng.randf() < float(p["catch"])):
		i = dear[rng.randi() % dear.size()]
	elif not free.is_empty():
		i = free[0] if name in ["novice", "casual"] and rng.randf() < 0.6 else free[rng.randi() % free.size()]
	stats["wish"] = ws[i] if i < ws.size() else ""
	stats["wishes_offered"] = Array(ws)
	return i


func report(run: Run) -> Dictionary:
	var out: Dictionary = stats.duplicate()
	var n: int = maxi(1, int(stats["perceived"]) - int(stats["missed"]))
	out["profile"] = name
	out["mean_delay"] = snappedf(float(stats["delay_sum"]) / n, 0.001)
	out["decisions_per_min"] = snappedf(_decisions.size(), 0.1)
	out["overwhelm_per_min"] = snappedf(float(stats["overwhelm"]) / maxf(1.0, run.time / 60.0), 0.01)
	out["skill_idle_share"] = snappedf(float(stats["skill_idle"]) / maxf(1.0, run.time), 0.001)
	out.erase("delay_sum")
	return out
