class_name Movers
extends Node3D



const WHAT: Dictionary = {
	"downs": [1, 1, 1, 0, ""], "dunes": [0, 4, 1, 0, ""], "bog": [1, 0, 1, 0, ""], "far": [0, 2, 0, 1, "rollmoon"],
	"toybox": [0, 0, 1, 3, "rollmarble"], "kitchen": [1, 0, 0, 2, "rollcheese"], "cloud": [4, 5, 0, 0, ""], "drawer": [0, 0, 1, 2, "rollyarn"],
	"day": [2, 0, 0, 1, "rollball"], "bath": [0, 3, 0, 1, "rollball"], "attic": [1, 1, 2, 0, ""], "globe": [0, 1, 0, 3, "rollsnow"],
	"funfair": [3, 0, 1, 2, "rollball"], "library": [3, 0, 1, 0, ""], "under": [0, 0, 2, 1, "rollmoon"],
	"garden": [1, 1, 1, 2, "rollball"], "laundry": [2, 3, 1, 0, ""], "school": [1, 0, 1, 2, "rollball"],
	"fishbowl": [1, 4, 1, 0, ""], "board": [1, 0, 1, 2, "rollmarble"], "over": [2, 1, 0, 1, "rollmoon"],
}

const TIPS: Dictionary = {
	"downs": "A bed is flying about here. Ride it up to the islands", "dunes": "The hot winds here will throw you into the sky", "bog": "Follow the lights, and ride the bed over the mud",
	"far": "Hardly any weight up here. Mind the rolling moons", "toybox": "Somebody left the marbles out. They flatten everybody", "kitchen": "The cheese is loose. Let it roll over them, not over you",
	"cloud": "Trampolines, jumps and speed take you to the top", "drawer": "Balls of yarn are rolling down the drawer", "day": "The beds are made and ready to fly", "bath": "Steam lifts you out of the tub",
	"attic": "Two chests up here have legs. Run them down", "globe": "It is shaking again: snowballs", "funfair": "All rides are free tonight. The beds as well", "library": "Beds over the shelves, and please be quiet", "under": "Things run about down here, chests too",
	"garden": "Somebody left the ball out. It is still rolling", "laundry": "The dryers blow hot air: they will throw you up", "school": "It is break time, and somebody has kicked the ball",
	"fishbowl": "You float down here. The bubbles will carry you up", "board": "Two marbles from another game are rolling through this one", "over": "You weigh next to nothing. Jump as high as you like",
}
const FLY: float = 9.0
const REST: float = 4.0
const TOP: float = 1.0
const BIG: float = 3.0
const SLOT: float = 21.0
const ROLL: float = 14.0

var run: Run
var horde: Horde
var beds: Array[Dictionary] = []
var winds: Array[Dictionary] = []
var chests: Array[Dictionary] = []
var rolls: Array[Dictionary] = []
var _rng: = RandomNumberGenerator.new()
var perch: = Vector3.INF
var _ouch: float = 0.0
var _crush: float = 0.0


func setup(r: Run) -> void:
	run = r
	horde = r.horde



func gather() -> void:
	for l: Array in [beds, winds, chests, rolls]:
		for m: Dictionary in l:
			(m["node"] as Node).queue_free()
		l.clear()
	perch = Vector3.INF
	if run.lesson:
		return
	_rng.seed = hash([run.seed_, run.stage_i, run.loops, "movers"])
	var n: Array = WHAT.get(run.here()["id"], [0, 0, 0, 0, ""])
	var high: Array[Vector3] = run.world.islets.duplicate()
	if run.world.tiers.size() > 0:
		high = [run.world.tiers[0][0], run.world.tiers[0][3], run.world.tiers[1][1], run.world.tiers[1][3]]
	for k: int in n[0]:
		_bed(high)
	if run.world.tiers.size() > 0:
		perch = run.world.tiers[3][0]
	for k: int in n[1]:
		winds.append({"node": _model("whirl", 1.7), "a": _rng.randf() * TAU, "b": _rng.randf() * TAU, "r": _rng.randf_range(38.0, 88.0), "w": _rng.randf_range(0.035, 0.06), "at": Vector3.ZERO, "was": Vector3.ZERO})
	for k: int in n[2]:
		var p: Vector3 = run.world.place(2.0, 30.0, 95.0, 0.9)
		if p != Vector3.INF:
			chests.append({"node": _model("legchest", 1.25), "at": p, "was": p, "yaw": 0.0, "breath": 5.0, "puff": 0.0, "go": 0.0, "seen": false})
	for k: int in n[3]:
		rolls.append({"node": _model(n[4], BIG), "k": k, "slot": -1, "at": Vector3(0, -99, 0), "was": Vector3(0, -99, 0), "from": Vector3.ZERO, "dir": Vector3.FORWARD, "turn": Basis.IDENTITY})
	step(0.0)


func _model(what: String, size: float) -> MeshInstance3D:
	var m: MeshInstance3D = World.single(what)
	m.scale = Vector3.ONE * size
	(m.material_override as ShaderMaterial).set_shader_parameter("bounce", 0.0)
	add_child(m)
	return m



func _bed(high: Array[Vector3]) -> void:
	var stops: PackedVector3Array = []
	for k: int in 5:
		var p: = Vector3.INF
		if k % 2 == 1 and not high.is_empty():
			p = high.pop_at(_rng.randi() % high.size())
			if run.world.tiers.is_empty():
				run.lift_up(p)
				perch = p + Vector3(-0.6, 0, -3.6)
				p += Vector3(-4.0, 0, 0)
		else:
			p = run.world.place(4.0, 16.0, 98.0, 0.9)
		if p != Vector3.INF:
			stops.append(p + Vector3(0, 0.12, 0))
	if stops.size() < 2:
		return
	if not run.world.tiers.is_empty():
		var ring: Array = Array(stops)
		ring.sort_custom(func(a: Vector3, b: Vector3) -> bool: return atan2(a.x, a.z) < atan2(b.x, b.z))
		stops = PackedVector3Array(ring)
	var legs: Array = _legs(stops)
	while (not run.world.tiers.is_empty() or not run.world.stair.is_empty()) and stops.size() > 2 and _steepest(legs) > 60.0:
		var best: Array = legs
		var out: PackedVector3Array = stops
		for k: int in stops.size():
			var fewer: PackedVector3Array = stops.duplicate()
			fewer.remove_at(k)
			var l: Array = _legs(fewer)
			if k == 0 or _steepest(l) < _steepest(best):
				best = l
				out = fewer
		legs = best
		stops = out
	var all: float = float(legs[-1][4]) + REST + float(legs[-1][3])
	beds.append({"node": _model("flybed", 1.0), "legs": legs, "all": all, "off": _rng.randf() * all, "at": stops[0], "was": stops[0], "yaw": 0.0, "yaw_was": 0.0})



func _legs(stops: PackedVector3Array) -> Array:
	var legs: Array = []
	var all: float = 0.0
	for k: int in stops.size():
		var a: Vector3 = stops[k]
		var b: Vector3 = stops[(k + 1) % stops.size()]
		var up: float = 4.0
		var side: Vector3 = Vector3(b.x - a.x, 0, b.z - a.z).normalized().cross(Vector3.UP) * 2.2
		for i: int in range(3, 118):
			var x: float = (i / 3) / 40.0
			var p: Vector3 = _over(a, b, x) + side * (i % 3 - 1)
			up = maxf(up, (horde.stand(Vector3(p.x, 1000, p.z), 0.0) + 2.0 - p.y) / maxf(0.3, _arch(x)))
		var secs: float = maxf(3.0, a.distance_to(b) / FLY)
		legs.append([a, b, minf(up, 90.0 if run.world.tiers.size() > 0 or not run.world.stair.is_empty() else 45.0), secs, all])
		all += REST + secs
	return legs


static func _steepest(legs: Array) -> float:
	return legs.reduce(func(most: float, l: Array) -> float: return maxf(most, l[2]), 0.0)


static func _over(a: Vector3, b: Vector3, x: float) -> Vector3:
	var f: float = smoothstep(0.12, 0.88, x)
	return Vector3(lerpf(a.x, b.x, f), lerpf(a.y, b.y, smoothstep(0.3, 0.8, x)), lerpf(a.z, b.z, f))



static func _arch(x: float) -> float:
	return smoothstep(0.0, 0.3, x) * smoothstep(1.0, 0.7, x)


func _bed_at(b: Dictionary, t: float) -> Vector3:
	var x: float = fposmod(t + float(b["off"]), b["all"])
	for l: Array in b["legs"]:
		var since: float = x - float(l[4])
		if since < REST + float(l[3]):
			var f: float = smoothstep(0.0, 1.0, (since - REST) / float(l[3]))
			return _over(l[0], l[1], f) + Vector3(0, _arch(f) * float(l[2]), 0)
	return b["at"]



func step(dt: float) -> void:
	_ouch -= dt
	_crush -= dt
	var h: Hero = run.hero
	for b: Dictionary in beds:
		b["was"] = b["at"]
		b["yaw_was"] = b["yaw"]
		b["at"] = _bed_at(b, run.stage_time)
		var go: Vector3 = b["at"] - b["was"]
		if Vector2(go.x, go.z).length() > 0.02:
			b["yaw"] = lerp_angle(b["yaw"], atan2(go.x, go.z), minf(1.0, dt * 2.0))
	for w: Dictionary in winds:
		var t: float = run.stage_time * float(w["w"])
		var p: = Vector3(sin(t * 2.0 + w["a"]), 0, sin(t * 3.0 + w["b"])) * float(w["r"])
		w["was"] = w["at"]
		w["at"] = Vector3(p.x, horde.ground(p.x, p.z), p.z)
		var off: Vector3 = h.pos - w["at"]
		if h.alive and Vector2(off.x, off.z).length() < 3.0 and off.y > -1.0 and off.y < 13.0:
			if h.grounded:
				Sfx.play("whoosh", 0.8, -3.0)
				run.fx.ring(h.pos, 3.0, Color("dff2ff"), 0.4)
			h.grounded = false
			h.vel.y = minf(maxf(h.vel.y, 6.0) + 85.0 * dt, 29.0)
			h.jumps_left = int(run.stat["jumps"])
			h.top_y = h.pos.y
			run.whee = maxf(run.whee, 2.5)
	for c: Dictionary in chests.duplicate():
		_chest(c, dt)
		if c["at"].y < -50.0:
			chests.erase(c)
	for r: Dictionary in rolls:
		_roll(r, dt)
	if _crush <= 0.0:
		_crush = 0.2



func top(p: Vector3, step_up: float = 0.7) -> float:
	for b: Dictionary in beds:
		var q: Vector3 = (p - (b["at"] as Vector3)).rotated(Vector3.UP, - float(b["yaw"]))
		if absf(q.x) < 1.75 and absf(q.z) < 2.5 and p.y + step_up >= b["at"].y + _quilt(q):
			return b["at"].y + _quilt(q)
	return - INF



static func _quilt(q: Vector3) -> float:
	var on: float = 1.0 - pow((q.z + 1.75) / 0.6, 2.0) - pow(q.x / 1.22, 4.0)
	return TOP + (0.3 if q.z > 2.28 else 0.04 + 0.23 * sqrt(maxf(0.0, on)))



func carry(p: Vector3) -> Vector3:
	for b: Dictionary in beds:
		var was: Vector3 = b["was"]
		var q: Vector3 = (p - was).rotated(Vector3.UP, - float(b["yaw_was"]))
		if absf(q.x) < 1.95 and absf(q.z) < 2.7 and absf(p.y - was.y - _quilt(q)) < 0.35:
			return (b["at"] as Vector3) + (p - was).rotated(Vector3.UP, wrapf(float(b["yaw"]) - float(b["yaw_was"]), - PI, PI)) - p
	return Vector3.ZERO



func board(p: Vector3) -> Vector3:
	for b: Dictionary in beds:
		var q: Vector3 = (p - (b["at"] as Vector3)).rotated(Vector3.UP, - float(b["yaw"]))
		if absf(q.x) < 1.85 and q.z < -1.95 and q.z > -2.75 and q.y > -0.8 and q.y < 1.95:
			q.z = -1.95 if q.z > -2.35 else -2.75
			return (b["at"] as Vector3) + q.rotated(Vector3.UP, float(b["yaw"]))
	return p



func _chest(c: Dictionary, dt: float) -> void:
	var h: Hero = run.hero
	var at: Vector3 = c["at"]
	c["was"] = at
	var off: = Vector3(at.x - h.pos.x, 0, at.z - h.pos.z)
	var d: float = off.length()
	c["puff"] = float(c["puff"]) - dt
	var speed: float = 0.0
	if d < 13.0 and c["puff"] <= 0.0 and h.alive:
		if not c["seen"]:
			c["seen"] = true
			run.say("That chest has legs! Catch it")
			Sfx.play_at("chest", at, 1.7, 0.0)
		c["breath"] = float(c["breath"]) - dt
		speed = 11.0
		if c["breath"] <= 0.0:
			c["breath"] = 4.5
			c["puff"] = 2.6
			Sfx.play_at("gulp", at, 1.5, 0.0)
	elif d > 20.0:
		c["breath"] = 4.5
	if speed > 0.0:
		var best: Vector3 = Vector3.ZERO
		var most: float = - INF
		for k: int in 9:
			var dir: Vector3 = (off / maxf(d, 0.1)).rotated(Vector3.UP, (k - 4) * 0.35)
			var p: Vector3 = at + dir * 3.0
			var worth: float = 1.0 - absf(k - 4) * 0.16 - maxf(0.0, Vector2(p.x, p.z).length() - World.EDGE + 14.0) * 0.25
			if absf(horde.ground(p.x, p.z) - at.y) > 2.6 or horde.push_out(p, 0.6, 1.5).distance_to(p) > 0.05:
				worth -= 2.0
			if worth > most:
				most = worth
				best = dir
		c["yaw"] = lerp_angle(c["yaw"], atan2(best.x, best.z), minf(1.0, dt * 9.0))
		at += Vector3(sin(c["yaw"]), 0, cos(c["yaw"])) * speed * dt
		at = horde.push_out(at, 0.6, 1.5)
		c["go"] = float(c["go"]) + dt
	at.y = horde.ground(at.x, at.z)
	c["at"] = at
	if h.alive and d < 1.9 and absf(at.y - h.pos.y) < 2.6:
		run.fx.ring(at, 5.0, Color("ffd23e"), 0.5)
		horde.burst(at + Vector3(0, 1, 0), 2, 16, 8.0, Color("ffd23e"), 0.35, 0.7)
		Sfx.play("chest", 1.2, 0.0)
		run.coins += 6 + run.trail.size() * 4
		run.give(run.random_item(1))
		run.heard.emit("caught", 1)
		(c["node"] as Node).queue_free()
		c["at"] = Vector3(0, -99, 0)



func _roll(r: Dictionary, dt: float) -> void:
	var t: float = run.stage_time + int(r["k"]) * SLOT / maxf(1.0, rolls.size()) - 12.0
	var slot: int = int(floor(t / SLOT))
	if slot != r["slot"]:
		r["slot"] = slot
		_way(r, slot)
	var x: float = (t - slot * SLOT) * ROLL - World.EDGE - 8.0
	var p: Vector3 = (r["from"] as Vector3) + (r["dir"] as Vector3) * x
	var out: bool = slot < 0 or Vector2(p.x, p.z).length() > World.EDGE + 6.0
	var dir: Vector3 = r["dir"]
	r["was"] = r["at"]
	if out:
		r["at"] = Vector3(p.x, -99, p.z)
		return
	var y: float = - INF
	for o: Vector3 in [Vector3.ZERO, dir * 1.5, - dir * 1.5]:
		y = maxf(y, horde.ground(p.x + o.x, p.z + o.z) + BIG * (1.0 if o == Vector3.ZERO else 0.86))
	if r["was"].y > -50.0:
		y = clampf(y, r["was"].y - 16.0 * dt, r["was"].y + 22.0 * dt)
	p.y = y
	r["at"] = p
	r["turn"] = Basis(Vector3.UP.cross(dir).normalized(), ROLL * dt / BIG) * (r["turn"] as Basis)
	var h: Hero = run.hero
	var off: Vector3 = h.pos + Vector3(0, 0.6, 0) - p
	if h.alive and off.length() < BIG + 0.5:
		if off.y > BIG * 0.55 and h.vel.y <= 1.0:
			h.vel.y = 21.0
			h.grounded = false
			h.jumps_left = int(run.stat["jumps"])
			run.whee = maxf(run.whee, 2.0)
			Sfx.play("boing", 0.7, -1.0)
		elif _ouch <= 0.0 and off.y <= BIG * 0.55:
			_ouch = 1.0
			run.hurt_by = "something rolling"
			h.hurt(float(run.stat["hp"]) * 0.12, 0, p)
			h.vel += (Vector3(off.x, 0, off.z).normalized() + dir) * 9.0
			h.vel.y = 9.0
			h.grounded = false
	if _crush <= 0.0 and (run.co == null or run.co.host):
		horde.area(p, BIG + 0.6, 45.0 * run.power() * (1.0 + run.trail.size() * 0.5), 41, 14.0)
	if d2(h.pos, p) < 34.0 and int(run.stage_time * 3.0) != int((run.stage_time - dt) * 3.0):
		Sfx.busy("land", 0.55, -9.0, p)
		if d2(h.pos + h.vel, p) < 26.0 and int(run.stage_time * 1.5) != int((run.stage_time - dt) * 1.5):
			run.fx.lane(p - Vector3(0, BIG, 0) + dir * BIG, atan2(dir.x, dir.z), 20.0, BIG * 1.8, 0.7)


static func d2(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()



func _way(r: Dictionary, slot: int) -> void:
	var own: = RandomNumberGenerator.new()
	own.seed = hash([run.seed_, run.stage_i, run.loops, slot, r["k"]])
	var least: float = INF
	for k: int in 14:
		var a: float = own.randf() * TAU
		var dir: = Vector3(sin(a), 0, cos(a))
		var from: Vector3 = dir.cross(Vector3.UP) * own.randf_range(-60.0, 60.0)
		var bad: float = 0.0
		var last: float = 0.0
		for i: int in 60:
			var p: Vector3 = from + dir * (i - 30) * World.EDGE / 30.0
			if Vector2(p.x, p.z).length() > World.EDGE:
				continue
			var y: float = horde.ground(p.x, p.z)
			var stuff: float = horde.stand(Vector3(p.x, y + 5.0, p.z), 0.0) - y
			var pushed: float = horde.push_out(Vector3(p.x, y + 0.5, p.z), 2.0, 3.0).distance_to(Vector3(p.x, y + 0.5, p.z))
			bad += minf(2.0, stuff + pushed) + maxf(0.0, absf(y - last) - 3.0) * 0.5
			last = y
		if bad < least:
			least = bad
			r["from"] = from
			r["dir"] = dir


func draw(alpha: float, delta: float) -> void:
	for b: Dictionary in beds:
		var m: MeshInstance3D = b["node"]
		m.position = (b["was"] as Vector3).lerp(b["at"], alpha)
		m.rotation.y = lerp_angle(b["yaw_was"], b["yaw"], alpha)
		_pose(m, run.stage_time * 7.0)
	for w: Dictionary in winds:
		(w["node"] as Node3D).position = (w["was"] as Vector3).lerp(w["at"], alpha)
		_pose(w["node"], run.stage_time * 9.0)
	for c: Dictionary in chests:
		if c["at"].y < -50.0:
			continue
		var m: MeshInstance3D = c["node"]
		var run_: bool = c["was"].distance_to(c["at"]) > 0.03
		m.position = (c["was"] as Vector3).lerp(c["at"], alpha) + Vector3(0, absf(sin(float(c["go"]) * 14.0)) * 0.35 if run_ else 0.0, 0)
		m.rotation = Vector3(0.0, c["yaw"], sin(run.stage_time * 22.0) * 0.06 if c["puff"] > 0.0 else 0.0)
		m.scale.y = 1.25 * (1.0 + 0.1 * sin(run.stage_time * 9.0) * float(c["puff"] > 0.0))
		_pose(m, float(c["go"]) * 16.0)
	for r: Dictionary in rolls:
		var m: MeshInstance3D = r["node"]
		m.visible = r["at"].y > -50.0 and r["was"].y > -50.0
		if m.visible:
			m.position = (r["was"] as Vector3).lerp(r["at"], alpha)
			m.basis = (r["turn"] as Basis).orthonormalized() * Basis(Vector3.UP, atan2(r["dir"].x, r["dir"].z)) * Basis.from_scale(Vector3.ONE * BIG)


func _pose(m: MeshInstance3D, t: float) -> void:
	(m.material_override as ShaderMaterial).set_shader_parameter("pose", Vector4(t, 0, 0, 0))
