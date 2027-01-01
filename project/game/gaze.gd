class_name Gaze
extends Node3D





const YAWN: float = 2.6
const LOOKS: float = 5.0
const EVERY: float = 72.0
const WAKES: float = 14.0
const STILL: float = 0.18
const HURTS: float = 0.2
const HEARS: float = 3.0
const AGAIN: float = 1.5
const AGAIN_HARSH: float = 3.0
const FLOOR: float = 0.15
const QUIET: float = 0.45
const LET_GO: float = 0.5
const BACK_OFF: float = 2.5
const HARSH_LOOK: float = 3.5
const HARSH_GAIN: float = 0.5
const FOOLED: float = 0.7
const STRUCK_ANGRY: float = 8.0
const STRUCK_SNEAK: float = 2.0
const SHORT_LOOK: float = 3.0
const PACE_LOW: float = 0.8
const PACE_HIGH: float = 1.25
const AFTER_LOOK: float = 1.5

var run: Run
var horde: Horde
var charge: float = 0.3
var state: String = ""
var t: float = 0.0
var at: Vector3
var vel: Vector3
var size: float = 4.5
var count: int = 0
var pulls: int = 0
var napping: bool = false
var caught: bool = false
var times: int = 0
var caught_total: int = 0
var noise: float = 0.0
var rested: float = 0.0
var _still: float = 0.0
var _in: float = 0.0
var _hop: float = 0.0
var _long: float = LOOKS
var _kills: int = 0
var _daze: float = 0.0
var _dim: float = 0.0
var _side: float = 1.0
var _disc: MeshInstance3D
var _shaft: MeshInstance3D
var _missed: bool = false
var _quiet: float = 0.0
var _cues: Array = []


var looks: int = 0
var looks_in_boss: int = 0
var looks_cut: int = 0
var multi_catch_looks: int = 0
var deaths_10s_after_catch: int = 0
var caught_at: float = -INF
var _boss_look: bool = false
var _died_at: float = -INF


var _owl: bool = false
var _dice: RandomNumberGenerator
var _pace_k: float = 1.0
var _free: int = 0
var _all_still: bool = false
var _look_end: float = -INF
var short_looks: int = 0
var free_catches: int = 0


func setup(r: Run) -> void:
	run = r
	horde = r.horde
	charge = 0.3 if not run.lesson else 0.0
	_dice = RandomNumberGenerator.new()
	_dice.seed = run.seed_ + 77
	_pace_k = 1.0
	_free = 1
	_look_end = -INF



func gather() -> void:
	_over(false)
	_owl = false
	charge = minf(charge, 0.35)
	_kills = run.kills
	if run.hero != null and not run.hero.died.is_connected(_on_died):
		run.hero.died.connect(_on_died)
	if not run.downed.is_connected(_on_died):
		run.downed.connect(_on_died)
	for n: Node in [_disc, _shaft]:
		if n != null:
			n.queue_free()
	_disc = MeshInstance3D.new()
	_disc.mesh = Fx.disc()
	_disc.material_override = Fx.flat_material(run.world, 9)
	_shaft = MeshInstance3D.new()
	var c: = CylinderMesh.new()
	c.top_radius = 0.55
	c.bottom_radius = 1.0
	c.height = 1.0
	c.radial_segments = 22
	c.rings = 1
	c.cap_top = false
	c.cap_bottom = false
	_shaft.mesh = c
	var m: = ShaderMaterial.new()
	m.shader = preload("res://art/gaze.gdshader")
	_shaft.material_override = m
	for n: MeshInstance3D in [_disc, _shaft]:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.visible = false
		add_child(n)


func looking() -> bool:
	return state == "look"


func down() -> bool:
	return not state.is_empty()


func since_look() -> float:
	return run.time - _look_end


func every() -> float:
	return EVERY * _pace_k



func due() -> float:
	return (1.0 - charge) * every() / maxf(0.2, run.stat["moon"] * run.tides.reach())



func harsh() -> bool:
	return str(run.level_def.get("id", "")) == "terror" or int(run.level_def.get("rung", 0)) >= 3


func nap() -> bool:
	return str(run.level_def.get("id", "")) == "nap"



func off() -> bool:
	return run.boss != null and (run.boss.kind in [15, 20] or run.boss.state == "turn" or run.boss.hp() <= 0.0 or not harsh())


func yawn_len() -> float:
	return YAWN + 0.5 * run.star("yawn") + (1.0 if nap() else 0.0)


func again() -> float:
	return AGAIN_HARSH if harsh() else AGAIN


func most() -> int:
	return 2 if harsh() else 1



static func still_input(input: Dictionary) -> Vector2:
	return input.get("move", Vector2.ZERO)


static func moving(input: Dictionary) -> bool:
	if still_input(input).length() > 0.02:
		return true
	for k: String in ["jump_now", "jump", "slide", "skill_now", "skill2_now", "smash_now", "gadget_now", "fire"]:
		if bool(input.get(k, false)):
			return true
	return false



func moonstruck() -> bool:
	return run.items.has("moonstruck")



static var _assist: Variant = null

func moon_hurts() -> bool:
	if _assist == null:
		_assist = load("res://game/assist.gd") if ResourceLoader.exists("res://game/assist.gd") else false
	if _assist is Script and (_assist as Script).has_method("moon_hurts"):
		return bool((_assist as Script).call("moon_hurts", run))
	return true



static func _buzz(weak: float, strong: float, secs: float, gap_ms: int = 0) -> void:
	var s: Script = LocalInput
	if s.has_method("buzz"):
		s.call("buzz", weak, strong, secs, gap_ms)


func _later(secs: float, f: Callable) -> void:
	_cues.append([secs, f])


func _cue(dt: float) -> void:
	if _cues.is_empty():
		return
	for c: Array in _cues.duplicate():
		c[0] = float(c[0]) - dt
		if float(c[0]) <= 0.0:
			_cues.erase(c)
			(c[1] as Callable).call()


func _on_died() -> void:
	if run.time - _died_at < 1.0:
		return
	_died_at = run.time
	if run.time - caught_at <= 10.0:
		deaths_10s_after_catch += 1


func worth_now() -> float:
	if run.has_method("worth_now"):
		return float(run.call("worth_now"))
	if run.called and run.boss == null and not run.lesson and run.gate.has("node"):
		return lerpf(1.0, 0.18, smoothstep(12.0, 55.0, run._thin))
	return 1.0



func sneak() -> float:
	return 1.0 if state != "look" or caught or napping else (1.0 + 0.6 * run.stat["moon"] + 0.25 * run.tides.n("bowling") + 0.1 * run.star("sleeper") + 0.15 * run.star("lamp")) * (STRUCK_SNEAK if moonstruck() else 1.0)


func radius() -> float:
	return size * pow(0.87, run.tides.n("tophat"))



func hush(secs: float) -> void:
	horde.daze(run.hero.pos, 60.0, secs, 0.0)
	run.fx.ring(run.hero.pos, 20.0, Color("a9a4ff"), 0.7)


func begin() -> void:
	if down() or run.hero.arriving > 0.0:
		return
	state = "yawn"
	t = 0.0
	charge = 0.0
	caught = false
	times = 0
	noise = 0.0
	rested = 0.0
	_in = 0.0
	count = 0
	_missed = false
	_quiet = 0.0
	_boss_look = false
	_long = LOOKS + 2.0 * run.tides.n("elastic")
	if run.boss != null:
		_long = minf(_long, HARSH_LOOK)
	_side = 1.0 if run.rng.randf() < 0.5 else -1.0
	Sfx.play("lullaby", 0.9, -4.0)
	_heartbeat(1.0)
	_later(1.1, _heartbeat.bind(0.7))
	if run.co != null and run.co.host:
		run.co.moon(["yawn", run.hero.pos, size])


func step(dt: float, input: Dictionary) -> void:
	var now: int = run.kills
	var h: Hero = run.hero
	_hop = _hop + dt if not h.grounded else 0.0
	_cue(dt)
	if state.is_empty():
		_kills = now
		if run.lesson or off() or not h.alive and (run.co == null or run.co.count() <= 1) or run.co != null and not run.co.host:

			return
		charge = minf(1.0, charge + dt / every() * run.stat["moon"] * run.tides.reach() * (HARSH_GAIN if run.boss != null else 1.0))
		if charge >= 1.0:
			begin()
		return
	t += dt
	var busy: bool = moving(input)
	_quiet = 0.0 if busy else _quiet + dt
	var own: bool = not h.act.is_empty() and h.act != "nan"
	var drift: bool = not h.grounded or h.v_flat() > 3.0 and run.quirk.id != "toot"
	_still = 0.0 if busy or own or drift and _quiet < QUIET else _still + dt
	if state == "look" and own and _quiet > LET_GO and h.act != "mole":
		h.cut_short()
	var was: bool = napping
	napping = h.alive and _still > STILL
	if napping:
		horde.pull(h.pos, 3.4, -9.0 if not was else -22.0 * dt)
	if state == "yawn":
		if off():
			_over(false)
			charge = 0.85
		elif t >= yawn_len():
			_open()
		return
	count += now - _kills
	_kills = now
	if off():
		if not _boss_look and run.boss != null:
			looks_cut += 1
		_over(true)
		return
	if run.boss != null and not _boss_look:
		_boss_look = true
		looks_in_boss += 1
	_daze -= dt
	if _daze <= 0.0:
		_daze = 0.4
		horde.daze(h.pos, 95.0, 0.75, 0.0)
	noise = clampf(noise + (dt / HEARS if _still <= 0.0 else - dt * 1.6), 0.0, 1.0)
	if not napping and t > 0.3:
		_all_still = false
	if napping:
		rested += dt
		h.heal(run.stat["hp"] * 0.022 * (1.0 + 0.25 * run.star("nap")) * dt)
	_hunt(dt)
	if run.co == null and _all_still and count == 0 and not caught and t >= SHORT_LOOK and _long > SHORT_LOOK:
		short_looks += 1
		_over(true)
	elif t >= _long:
		_over(true)


func _open() -> void:
	state = "look"
	t = 0.0
	size = 4.2 + 0.25 * run.moods()
	_kills = run.kills
	_daze = 0.0
	_all_still = true
	var h: Hero = run.hero
	horde.clear_bolts(h.pos + Vector3(0, 1, 0), 60.0)
	var ahead: Vector3 = Vector3(h.look.x, 0, h.look.z).normalized()
	at = h.pos + (ahead * 0.75 + ahead.cross(Vector3.UP) * _side).normalized() * 27.0
	vel = Vector3.ZERO
	Sfx.play("gong", 1.5, -8.0)
	_buzz(0.3, 0.55, 0.3)
	looks += 1
	run.tides.opened()
	run.recount()



func _hunt(dt: float) -> void:
	var h: Hero = run.hero
	var to: Vector3 = h.pos - at
	to.y = 0.0
	var fast: float = 7.0 + 0.75 * t + 0.5 * run.moods()
	var want: Vector3
	var away: bool = caught and not harsh()
	if away:
		want = - to.normalized() * 8.0
	elif not h.alive or caught and napping:
		want = - to.normalized() * 6.0
	elif napping:
		want = Vector3(sin(t * 1.3 * _side), 0, cos(t * 1.7)) * 5.0 + to.limit_length(1.0) * 1.5
	else:
		want = to.normalized() * lerpf(fast, maxf(fast, h.v_flat() + 10.0), noise * noise)
	vel = vel.lerp(want, 1.0 - exp(- dt * lerpf(1.7, 4.5, noise)))
	at += vel * dt
	at.y = horde.ground(at.x, at.z)
	var out: bool = _hop > 0.0 and _hop < 1.0 and run.items.has("pogo")
	if not away and to.length() < radius() and h.alive and not napping and not out and h.act != "mole":
		_in += dt
		if _in > 0.22:
			_catch()
	else:
		_in = move_toward(_in, 0.0, dt)


func _catch() -> void:
	var h: Hero = run.hero
	if times >= most():
		_in = 0.0
		return
	if run.items.has("penny") and not _missed and run.rng.randf() < minf(0.75, 0.25 * run.tides.n("penny")):
		_missed = true
		_in = -1.5
		run.say("Heads! She did not see you")
		return
	if run.full("owl") and not _owl:
		_owl = true
		_in = -2.5
		run.say("Who, me? She looked right past you")
		return
	caught = true
	times += 1
	_in = 0.22 - again()
	_daze = 2.6
	var calm: bool = bool(Options.get_value("calm"))
	var soft: bool = times > 1
	run.shake(0.2 if calm else 0.35 if soft else 0.6)
	Sfx.play("roar", 1.1, -6.0 if soft else -3.0)
	_buzz(0.6, 0.85, 0.4)
	run.fx.ring(at, radius(), Color("ff7a6a", 0.45 if calm else 1.0), 0.6)
	h.shield = 0.0
	var hurt: bool = false
	var free: bool = _free > 0 and (run.early or float(run.level_def.get("dmg", 1.0)) < 0.6)
	if free:
		_free -= 1
		free_catches += 1
	if free or run.star("beam2") > 0:
		pass
	elif run.quirk.id == "ben":
		run.quirk.nerve = 0
		run.quirk._whole = 0.0
	elif moonstruck():
		if "_angry" in run:
			run.set("_angry", STRUCK_ANGRY)
	elif not moon_hurts():
		pass
	else:
		var was: float = h.hp
		var dmg: float = run.stat["hp"] * HURTS * (0.65 if nap() else 1.0) * (1.0 - 0.25 * run.star("liar"))
		var floor_: float = maxf(1.0, minf(h.hp, run.stat["hp"] * FLOOR))
		h.hp = maxf(floor_, h.hp - dmg)
		hurt = was > h.hp
		if hurt:
			run.note_hit(was - h.hp, "the moon's light")
	if not harsh():
		_long = minf(_long, t + BACK_OFF)
	h.flinch()
	caught_total += 1
	caught_at = run.time
	if times == 2:
		multi_catch_looks += 1
	run.moon_caught.emit(times)

	if free and run.co == null:
		run.shouted.emit("Caught!", "This one is free. Lie still when her eyes open")
	elif caught_total == 1 and run.co == null:
		run.shouted.emit("Caught!", "Moving in her light costs health, and she wakes sooner" if hurt else "Moving in her light wakes her sooner")
	if times == 1:
		run.heard.emit("caught", 1)
	if free:
		if run.co != null:
			run.co.caught()
	elif run.star("back") > 0:
		pass
	elif run.co != null:
		run.co.stir(WAKES)
		run.co.caught()

	else:
		run.extra += WAKES


func _over(well: bool) -> void:
	var was: String = state
	state = ""
	t = 0.0
	napping = false
	_still = 0.0
	if was == "look":
		_look_end = run.time
		if _dice != null:
			_pace_k = _dice.randf_range(PACE_LOW, PACE_HIGH)
	if was == "look" and run.stat.has("hp"):
		run.recount()
		run.moonlit = 12.0
	if was != "look" or not well or not run.hero.alive:
		return
	if caught:
		return
	pulls += 1
	run.tides.fooled()
	run.heard.emit("moons", pulls)
	run.heard.emit("moon", count)
	var amount: float = run.need() * 0.2 + minf(count, 60.0) * FOOLED * run.stat["xp"]
	if run.co == null:
		run.moon_xp += amount
		var each: float = amount / 8.0 / maxf(0.0001, Run.WORTH * float(run.stat["xp"]) * worth_now())
		for k: int in 8:
			var a: float = TAU * k / 8.0
			horde.pick(1, run.hero.pos + Vector3(sin(a) * 3.5, 1.2, cos(a) * 3.5), each, 1)
	else:
		run.learn(amount)
	if count > 0:
		run.say("The moon saw nothing. %d beaten in their sleep" % count)
	else:
		run.say("The moon saw nothing. You feel rested" if rested > 2.0 else "The moon saw nothing")
	_payoff()


func _payoff() -> void:
	var top: int = mini(4, count / 10)
	for k: int in top + 1:
		_later(0.07 * k, Sfx.climb.bind("star", k, -9.0))
	_later(0.07 * (top + 1), func() -> void: Sfx.play("shrine", Sfx.tuned(), -5.0))
	if count >= 60:
		_later(0.07 * (top + 1), Sfx.reveal.bind(3, -4.0))
	elif count >= 30:
		_later(0.07 * (top + 1), Sfx.reveal.bind(2, -6.0))
	_buzz(0.3, 0.0, 0.06)
	_later(0.12, _buzz.bind(0.3, 0.0, 0.06))


func _heartbeat(k: float) -> void:
	_buzz(0.0, 0.35 * k, 0.12)
	_later(0.25, _buzz.bind(0.0, 0.25 * k, 0.10))



func hear(who: int, l: Array) -> void:
	if l.is_empty() or str(l[0]) != "yawn" or run.co == null or run.co.host or who != 1:
		return
	begin()




func draw(_alpha: float, delta: float) -> void:
	var on: float = 0.0
	if state == "yawn":
		on = smoothstep(0.3, yawn_len(), t) * 0.8
	elif state == "look":
		on = 1.0
	_dim = move_toward(_dim, on, delta * 1.6)
	run.world.dim(_dim * 0.34)
	if _dim > 0.0:
		RenderingServer.global_shader_parameter_set("moon_open", lerpf(clampf(run.mood() / 7.0, 0.0, 1.0), 1.0 if state == "look" else 0.55 + 0.2 * sin(run.time * 9.0), _dim))
	if _disc == null:
		return
	_disc.visible = state == "look"
	_shaft.visible = state == "look"
	if state != "look":
		return
	var open: float = smoothstep(0.0, 0.5, t) * smoothstep(0.0, 0.4, _long - t)
	var r: float = maxf(0.05, radius() * open)
	var c: Color = Color("ff8a7a") if caught else Color("ffe9a0").lerp(Color("ffb070"), noise)
	_disc.transform = Transform3D(Basis.from_scale(Vector3(r, 1, r)), at)
	var m: ShaderMaterial = _disc.material_override
	m.set_shader_parameter("tint", Color(c, 0.9))
	m.set_shader_parameter("t", clampf(_in / 0.22, 0.0, 1.0))
	var up: Vector3 = Vector3(0.0, 0.62, -0.78).normalized()
	var x: Vector3 = Vector3.RIGHT
	_shaft.transform = Transform3D(Basis(x * r, up * 90.0, x.cross(up) * r), at + up * 45.0)
	(_shaft.material_override as ShaderMaterial).set_shader_parameter("tint", c)
	(_shaft.material_override as ShaderMaterial).set_shader_parameter("on", open)
