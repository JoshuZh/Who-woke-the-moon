class_name Choir
extends Node3D




const WHO: Dictionary = {
	"downs": ["Lambkin", "I lost count!"], "dunes": ["Fennel", "It was only a blanket all along"], "bath": ["Bubbles", "Is it still bath time?"],
	"toybox": ["Block", "Somebody forgot to put me away"], "bog": ["Glim", "I thought I was the only light here"], "kitchen": ["Crumb", "Do not tell anybody I was up"],
	"attic": ["Mothilda", "I only ate one jumper"], "funfair": ["Popcorn", "Last ride! Take me home"], "far": ["Little Crater", "It is so loud up here when it is awake"],
	"cloud": ["Nimbus", "I looked down"], "drawer": ["Button", "I knew somebody would open it"], "globe": ["Flurry", "Please stop shaking it"],
	"library": ["Dogear", "I only wanted to finish the chapter"], "day": ["Dawnling", "Am I early?"], "under": ["Dusty", "Nobody ever looks here"],
	"garden": ["Sprout", "I was only going to look at the snails"], "laundry": ["Suds", "It went round and round and round"], "school": ["Scribble", "Is it home time?"],
	"fishbowl": ["Bloop", "Have we met? Have we met?"], "board": ["Checkers", "I have been waiting for my turn since Tuesday"], "over": ["Dipper", "You can see everybody's window from here"],
}
const EVERY: float = 28.0
const HELP: float = 0.32
const VERSE: float = 14.0
const ROOTS: Dictionary = {"downs": 60, "dunes": 62, "bog": 57, "far": 59, "toybox": 65, "kitchen": 58, "cloud": 67, "drawer": 65, "day": 62, "bath": 64, "attic": 67, "globe": 66, "funfair": 61, "library": 68, "under": 62, "garden": 62, "laundry": 63, "school": 58, "fishbowl": 65, "board": 57, "over": 64}

var run: Run
var friends: PackedStringArray = []
var singing: float = -1.0
var lulled: bool = false
var _nodes: Array[MeshInstance3D] = []
var _wait: float = 12.0
var _mouth: float = 0.0
var _clock: float = 0.0
var _hum: float = 3.0
var _beam: MeshInstance3D
var _sung: int = 0
var _stage: int = -1


func setup(r: Run) -> void:
	run = r



func gather() -> void:
	singing = -1.0
	_stage = run.stage_i
	var id: String = run.here()["id"]
	if run.lesson or not WHO.has(id):
		return
	var at: Vector3 = run.movers.perch
	if at == Vector3.INF:
		at = run.world.place(3.0, 55.0, 100.0, 0.9)
	if at == Vector3.INF:
		at = run.world.place(1.5, 20.0, 115.0, 0.8)
	if at == Vector3.INF:
		at = Vector3(9, run.horde.ground(9, 9), 9)
	var t: Dictionary = run._thing("friend", at, atan2(- at.x, - at.z), "s_" + id)
	t["used"] = friends.has(id)
	if at == run.movers.perch:
		t["high"] = true
	(t["node"] as Node3D).scale = Vector3.ONE * 1.5
	(t["node"] as Node3D).visible = not t["used"]
	if not t["used"]:
		_beam = MeshInstance3D.new()
		_beam.mesh = Fx.ribbon()
		var s: = ShaderMaterial.new()
		s.shader = preload("res://art/bolt.gdshader")
		s.set_shader_parameter("tint", Color(1.0, 0.84, 0.45) * 0.55)
		s.set_shader_parameter("width", 1.1)
		_beam.material_override = s
		_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		(t["node"] as Node3D).get_parent().add_child(_beam)
		Fx.stretch(_beam, at + Vector3(0, 1.5, 0), at + Vector3(0, 60, 0))
	recount()



func lost() -> Dictionary:
	for t: Dictionary in run.things:
		if t["kind"] == "friend" and not t["used"]:
			return t
	return {}


func join(t: Dictionary) -> void:
	var id: String = run.here()["id"]
	t["used"] = true
	(t["node"] as Node3D).visible = false
	if _beam != null and is_instance_valid(_beam):
		_beam.queue_free()
	_beam = null
	if friends.has(id):
		return
	friends.append(id)
	recount()
	_nodes[-1].position = t["at"]
	run.recount()
	run.hero.heal(run.stat["hp"] * 0.25)
	run.shouted.emit("%s joins you" % WHO[id][0], "\"%s\"" % WHO[id][1])
	run.say("%s sings along: +5%% damage, +6 health. %d of %d found" % [WHO[id][0], friends.size(), places()])
	run.heard.emit("choir", friends.size())
	run.fx.ring(t["at"], 9.0, Color("ffe08a"), 0.8)
	run.horde.daze(t["at"], 16.0, 3.0, 0.0)
	run.horde.burst(t["at"] + Vector3(0, 1.2, 0), 2, 24, 8.0, Color("ffe08a"), 0.35, 0.9)
	Sfx.play("choir%d" % clampi(friends.size(), 1, 4), pitch(), 0.0)
	_mouth = 5.0
	_wait = EVERY



func places() -> int:
	var all: Dictionary = {}
	for id: String in run.trail:
		all[id] = true
	return all.size()


func full() -> bool:
	return friends.size() > 0 and Array(run.trail).all(func(id: String) -> bool: return friends.has(id))


func recount() -> void:
	while _nodes.size() < friends.size():
		var m: MeshInstance3D = World.single("s_" + friends[_nodes.size()])
		m.scale = Vector3.ONE * 1.15
		m.position = run.hero.pos if run.hero != null else Vector3.ZERO
		add_child(m)
		_nodes.append(m)


func add_to(s: Dictionary) -> void:
	s["dmg"] *= 1.0 + 0.05 * friends.size()
	s["hp"] += 6.0 * friends.size()



func pitch() -> float:
	return pow(2.0, (int(ROOTS.get(run.here()["id"], 65)) - 65) / 12.0)


func step(dt: float) -> void:
	_clock += dt
	_mouth -= dt
	var t: Dictionary = lost()
	if not t.is_empty():
		_hum -= dt
		if _hum <= 0.0:
			_hum = 7.0
			Sfx.play_at("hum", t["at"], pitch(), 4.0)
			run.fx.ring(t["at"], 4.0, Color("ffe08a"), 1.0)
	if friends.is_empty():
		return
	if singing >= 0.0:
		_lullaby(dt)
		return
	if run.boss != null and run.here().has("end") and not run.boss.state.begins_with("sign_") and (run.boss.second == null or run.boss.form == 1) and run.boss.state != "turn" and run.boss.hp() < 0.25 and run.boss.hp() > 0.0:
		singing = 0.0
		_sung = 0
		run.horde.foe_shield(run.boss.id, false)
		run.shouted.emit("Now, all together!", "The whole choir is here" if full() else ("%d of %d is here" if friends.size() == 1 else "%d of %d are here") % [friends.size(), places()])
		Sfx.play("lullaby", 1.0, 3.0)
		Sfx.duck(24.0)
		return
	_wait -= dt
	if _wait <= 0.0:
		_wait = 1.0
		if run.hero.alive and run.horde.nearest(run.hero.pos, 14.0) >= 0:
			_wait = EVERY
			_line()



func _line() -> void:
	var n: int = friends.size()
	Sfx.play("choir%d" % mini(n, 4), pitch(), -5.0)
	Sfx.duck(4.5)
	_mouth = 4.8
	run.horde.daze(run.hero.pos, 9.0 + n, 1.4 + 0.15 * n, 0.0)
	run.hero.heal(run.stat["hp"] * 0.02 * n)
	run.fx.ring(run.hero.pos, 9.0 + n, Color("ffe08a"), 0.9)



func _lullaby(dt: float) -> void:
	singing += dt
	_mouth = 1.0
	var b: Boss = run.boss
	if b == null:
		singing = -1.0
		_mouth = 6.0
		return
	var mine: bool = run.co == null or run.co.host
	var share: float = HELP / places()
	var due: int = int(singing / (VERSE / (friends.size() + 1.0)))
	if due > _sung and _sung < friends.size():
		var from: Vector3 = _nodes[_sung].position
		_sung += 1
		run.fx.beam(from, b.at + Vector3(0, float(b.f()["height"]) * 0.7, 0), 1.0, Color("ffe08a"), 0.7)
		run.fx.ring(b.at, 10.0, Color("ffe08a"), 0.9)
		run.horde.burst(b.at + Vector3(0, float(b.f()["height"]), 0), 2, 14, 7.0, Color("ffe08a"), 0.4, 0.9)
		run.horde.daze(b.at, 30.0, 2.0, 0.0)
		if mine and b.hp() > 0.02:
			run.horde.foe_heal(b.id, - minf(share, b.hp() - 0.01))
	if full():
		if mine and not b.state.begins_with("sky_") and singing > 1.0:
			b.state = "dizzy"
			b.t = 2.0
		if singing > VERSE and not lulled:
			lulled = true
			run.heard.emit("lullaby", 1)
			run.shouted.emit("The lullaby", "Everybody is here. It is asleep")
			if mine:
				run.horde.foe_shield(b.id, false)
				run.horde.strike(b.id, 1000000000.0, 0, 0.0)
		elif lulled and mine:
			run.horde.strike(b.id, 1000000000.0, 0, 0.0)
	elif singing > 26.0:
		singing = 999.0


func draw(delta: float) -> void:
	var k: float = 1.0 - exp(- delta * 9.0)
	for i: int in _nodes.size():
		var m: MeshInstance3D = _nodes[i]
		var up: bool = singing >= 0.0 and singing < 900.0 and run.boss != null
		if up:
			var b: Boss = run.boss
			var a: float = atan2(run.hero.pos.x - b.at.x, run.hero.pos.z - b.at.z) + (i - (_nodes.size() - 1) * 0.5) * minf(0.55, 3.6 / _nodes.size())
			var to: Vector3 = b.at + Vector3(sin(a) * 8.0, 2.6 + sin(_clock * 2.0 + i) * 0.4, cos(a) * 8.0)
			m.position = m.position.lerp(to, 1.0 - exp(- delta * 2.5))
			var look: Vector3 = run.hero.pos - m.position
			m.rotation = Vector3(0, atan2(look.x, look.z), sin(_clock * 4.0 + i) * 0.12)
		else:
			var goal: Vector3 = run.pals.behind(5 + i * 4)
			var was: Vector3 = m.position
			m.position = was.lerp(goal, k) if was.distance_to(goal) < 30.0 else goal
			var v: Vector3 = m.position - was
			if Vector2(v.x, v.z).length() > 0.004:
				m.rotation.y = lerp_angle(m.rotation.y, atan2(v.x, v.z), k)
			m.rotation.z = sin(_clock * 5.0 + i) * 0.16 if _mouth > 0.0 else 0.0
			m.position.y += absf(sin(_clock * 8.0 + i * 0.9)) * 0.1
		var sing: float = absf(sin(_clock * 5.0 + i * 0.7)) if _mouth > 0.0 else 0.0
		m.scale = Vector3(1.0 + 0.05 * sing, 1.0 + 0.12 * sing, 1.0 + 0.05 * sing) * (1.75 if up else 1.15)
		(m.material_override as ShaderMaterial).set_shader_parameter("tint", Color(1.35, 1.25, 1.0) if up and i < _sung else Color.WHITE)
		(m.material_override as ShaderMaterial).set_shader_parameter("pose", Vector4(_clock * (14.0 if _mouth > 0.0 else 8.0) + i, 0, 0, 0))
	var t: Dictionary = lost()
	if not t.is_empty():
		var s: Node3D = t["node"]
		s.rotation.z = sin(_clock * 2.4) * 0.12
		s.position.y = t["at"].y + absf(sin(_clock * 2.4)) * 0.15
