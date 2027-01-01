class_name Hero
extends Node3D


signal died
signal landed(speed: float)
signal dodged

const GRAVITY: float = 26.0
const FALL: float = 1.22
const HOP: float = 0.13
const HOP_CAP: float = 2.5
const TOP: float = 46.0
const DOWNHILL: float = 50.0
const SMASH_WAIT: float = 0.8
const SMASH_FULL: float = 1.8
const SMASH_FALL: float = 64.0
const SMASH_REST: float = 4.0
const FLOW: float = 0.3
const RUSH_NAMES: PackedStringArray = ["", "Fidgety", "Bouncy", "Zippy", "ZOOMIES!"]
const CLOSE: float = 2.6

var run: Run
var horde: Horde
var data: Dictionary
var pos: Vector3
var old: Vector3
var vel: Vector3
var yaw: float = 0.0
var hp: float = 100.0
var shield: float = 0.0
var grounded: bool = true
var sliding: bool = false
var gliding: bool = false
var jumps_left: int = 0
var air_time: float = 0.0
var slid: float = 0.0
var safe: float = 0.0
var breath: float = BREATH
var _winded: bool = false
var barrier: float = 0.0
var _ward: Ward
var _keep_off: float = 0.0
var waits: PackedFloat32Array = [0.0, 0.0, 0.0]
var left: PackedInt32Array = [1, 1, 1]
var skill_on: float = 0.0
var skill_full: float = 0.0
var skill_which: int = 0
var _on_was: float = 0.0
var act: String = ""
var smashing: bool = false
var look: = Vector3(0, 0, -1)
var _wind: float = 0.0
var _keep: float = 0.0
var _from: Vector3
var _bare: float = 0.0
var _guarded: bool = false
var _since: float = 9.0
var heavy: float = 1.0
var _bounce: float = 0.0
var _hat: MeshInstance3D
var _big: float = 1.0
var calm: float = 9.0
var alive: bool = true
var chilled: float = 0.0
var gravity: float = 1.0
var top_y: float = 0.0
var face: = Vector3(0, 0, -1)
var hops: int = 0
var best_speed: float = 0.0
var speed_now: float = 0.0
var flow: float = 0.0
var tier: int = 0
var perfect_n: int = 0
var perfect_at: float = -9.0
var _smash_punch: float = -99.0
var _coast: float = 0.0
var _close_wait: float = 0.0
var asleep: float = 0.0
var _pillow: MeshInstance3D
var _zeds: Array[MeshInstance3D] = []
var _landed: float = 9.0
var _held: bool = false
var _low: bool = false
var _aired: float = 0.0
var _climb: float = 0.0
var _slide_time: float = 0.0
var _dust: float = 0.0
var _coyote: float = 0.0
var _want_jump: float = 0.0
var _boost_wait: float = 0.0
var _slide_hit: float = 0.0
var _skid: float = 0.0
var _dir: = Vector3.ZERO
var _body: MeshInstance3D
var _mat: ShaderMaterial
var wounds: Wounds
var _shade: Array[ShaderMaterial] = []
var _flash: float = 0.0
var _dome: MeshInstance3D
var _ride: MeshInstance3D
var _step_at: float = 0.0
var puppet: Puppet
var _soon: Array[Dictionary] = []
var _slaps: int = 0
var _nap: Nap
var _curl: float = 0.0
var arriving: float = 0.0
var may_skip: bool = true
var _soft: float = INF
var _bed: MeshInstance3D
var _beats: int = 0


func setup(r: Run, d: Dictionary) -> void:
	run = r
	horde = r.horde
	data = d
	_body = World.single(d["id"], 0.0)
	_mat = _body.material_override
	puppet = Puppet.new(_body, d["id"])
	wounds = Wounds.new(_mat, d["id"])
	var over: ShaderMaterial = _mat
	for s: Shader in [preload("res://art/halo_mask.gdshader"), preload("res://art/through.gdshader"), preload("res://art/halo_dark.gdshader"), preload("res://art/halo.gdshader")]:
		var m: = ShaderMaterial.new()
		m.shader = s
		m.render_priority = 90 + _shade.size()
		m.set_shader_parameter("one", true)
		m.set_shader_parameter("skin", _mat.get_shader_parameter("skin"))
		for u: Dictionary in _mat.shader.get_shader_uniform_list():
			if _mat.get_shader_parameter(u["name"]) != null:
				m.set_shader_parameter(u["name"], _mat.get_shader_parameter(u["name"]))
		over.next_pass = m
		over = m
		_shade.append(m)
	add_child(_body)
	if d["id"] == "sloth":
		_ride = World.single("pillow", 0.0)
		_ride.visible = false
		add_child(_ride)
	_dome = MeshInstance3D.new()
	var s: = SphereMesh.new()
	s.radius = 1.0
	s.height = 2.0
	_dome.mesh = s
	_dome.material_override = dome_paint()
	_dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_dome.visible = false
	add_child(_dome)


func put(at: Vector3) -> void:
	pos = at
	old = at
	vel = Vector3.ZERO
	top_y = at.y
	safe = 2.0
	_soft = INF


func stat(k: String) -> float:
	return run.stat[k]




func step(dt: float, input: Dictionary) -> void:
	old = pos
	if not alive:
		input = {"move": Vector2.ZERO, "yaw": yaw, "jump_now": false, "jump": false, "skill_now": false, "slide": false}
		sliding = false
		smashing = false
		_held = false
	if arriving > 0.0:
		if arriving > 0.3 and may_skip and (input["jump_now"] or input["skill_now"]):
			arrived()
		input = {"move": Vector2.ZERO, "yaw": yaw + PI, "jump_now": false, "jump": false, "skill_now": false, "slide": false}
	if act in ["sloth", "mole"] and skill_on > 0.0:
		if input["jump_now"]:
			skill_on = minf(skill_on, 0.001)
		input = {"move": input["move"] if act == "mole" else Vector2.ZERO, "yaw": input["yaw"], "pitch": input.get("pitch", -0.2), "jump_now": false, "jump": false, "skill_now": input["skill_now"], "skill2_now": input.get("skill2_now", false), "slide": false}
	_timers(dt)
	_later(dt)
	var m: Vector2 = input["move"]
	var cam: float = input["yaw"]
	_dir = (Basis(Vector3.UP, cam) * Vector3(m.x, 0, m.y)).limit_length(1.0)
	if m.length() < 0.1 and arriving <= 0.0 and alive and run.items.has("redshoes"):
		_dir = face * 0.55
	_dir = run.quirk.drive(_dir)
	if input["jump_now"]:
		_want_jump = 0.13
	look = Basis.from_euler(Vector3(float(input.get("pitch", -0.2)), cam, 0)) * Vector3(0, 0, -1)
	if input["skill_now"]:
		use_skill()
	if input.get("skill2_now", false):
		use_second()
	if input.get("smash_now", false):
		smash()
	var speed: float = stat("speed") * (0.6 if chilled > 0.0 else 1.0) * (1.25 if run.whee > 0.0 else 1.0) * run.quirk.pace()
	var flat: = Vector3(vel.x, 0, vel.z)
	var n: Vector3 = _slope() if grounded and pos.y < horde.ground(pos.x, pos.z) + 0.1 else Vector3.UP
	var was_sliding: bool = sliding
	_low = input["slide"]
	_held = bool(input["jump"]) and bool(Options.get_value("autohop"))
	if grounded and _held and _landed < dt * 1.5:
		_want_jump = maxf(_want_jump, dt)
	sliding = grounded and _low and flat.length() > speed * (0.45 if was_sliding else 0.6) and skill_on <= 0.0
	_slide_time = _slide_time + dt if sliding else 0.0
	if smashing:
		_smash_step(dt)
		flat = Vector3(vel.x, 0, vel.z)
	elif act in ["knight", "raccoon"]:
		_dash(dt, flat)
		flat = Vector3(vel.x, 0, vel.z)
	elif act in ["sloth", "tuck2"]:
		flat = flat.lerp(Vector3.ZERO, minf(1.0, dt * 9.0))
	elif act == "mole":
		flat = flat.lerp((_dir if _dir.length() > 0.1 else face) * maxf(17.0, speed * 1.7), minf(1.0, dt * 8.0))
		vel.y = minf(vel.y, 0.0)
	elif act == "tuck":
		flat = run.quirk.tuck.fly(dt, flat, _dir)
	elif act in ["fish2", "sloth2", "ben", "wick2"]:
		flat = _surf(dt, flat, 23.0 if act == "fish2" else 26.0 if act == "ben" else 21.0 if act == "wick2" else 20.0)
	elif act == "frog2":
		_reel()
		flat = Vector3(vel.x, 0, vel.z)
	elif sliding:
		flat = _slide(dt, flat, n, speed, was_sliding)
	elif grounded:
		if flat.length() > speed * 1.02 and _dir.length() > 0.1 and flat.dot(_dir) > 0.0:
			flat = _bend(flat, _dir, 7.0 * dt) * (1.0 if _landed < HOP else move_toward(flat.length(), speed, 6.5 * dt) / flat.length())
		elif _landed >= HOP or flat.length() <= speed or _dir.length() < 0.1:
			flat = _walk(dt, flat, speed)
	elif _dir.length() > 0.05:
		flat = _steer(dt, flat, speed)
	flat = flat.limit_length(TOP)
	vel.x = flat.x
	vel.z = flat.z
	if not smashing:
		_jumping(input, speed)
	gliding = not smashing and data["id"] == "goose" and not grounded and vel.y < 0.0 and bool(input["jump"]) and (air_time > 1.0 or hops == 0 and air_time > 0.6)
	var g: float = GRAVITY * gravity * (FALL if vel.y <= 0.0 else 0.62 if bool(input["jump"]) and hops == 0 else 0.86)
	if hops == 0 and not smashing and bool(input["jump"]) and absf(vel.y) < 2.2:
		g *= 0.72
	vel.y -= g * dt * (0.0 if act == "frog2" else 1.0)
	if gliding:
		vel.y = maxf(vel.y, -2.6)
	vel.y = maxf(vel.y, -42.0 if not smashing else - SMASH_FALL)
	_move(dt)
	if _dir.length() > 0.1:
		face = _dir.normalized()
		yaw = lerp_angle(yaw, atan2(face.x, face.z), 1.0 - exp(- dt * 16.0))
	speed_now = Vector2(vel.x, vel.z).length()
	best_speed = maxf(best_speed, speed_now)
	_flowing(dt)
	if grounded and _landed > 0.3 and not sliding:
		hops = 0
	horde.set_hero(0, pos, vel, alive)



func _slope() -> Vector3:
	var e: float = 1.3
	return (horde.normal(pos.x, pos.z) * 2.0 + horde.normal(pos.x + e, pos.z) + horde.normal(pos.x - e, pos.z) + horde.normal(pos.x, pos.z + e) + horde.normal(pos.x, pos.z - e)).normalized()



func _flowing(dt: float) -> void:
	var fast: float = speed_now / maxf(1.0, stat("speed"))
	_close_wait -= dt
	_coast -= dt
	if not alive:
		flow = 0.0
	elif fast > 1.15:
		flow = minf(1.0, flow + clampf((fast - 1.0) * 0.2, 0.04, 0.2) * (1.5 if not grounded or sliding else 1.0) * dt)
		_coast = 1.0
	elif _coast <= 0.0 and not _moon_held():
		flow = maxf(0.0, flow - (0.1 if fast > 0.7 else 0.25) * (1.0 + 0.15 * rush()) * dt)
	var was: int = tier
	var r: int = rush()
	tier = r if r > tier or flow < tier * 0.25 - 0.05 else tier
	if tier > was and alive:
		Sfx.play("star", Sfx.tuned(tier * 2), -8.0)


func _moon_held() -> bool:
	var m: Gaze = run.moon
	return m != null and (m.looking() or m.down() or m.since_look() < Gaze.AFTER_LOOK)


func rush() -> int:
	return clampi(int(flow * 4.0 + 0.001), 0, 4)



func near_miss(at: Vector3, r: float) -> void:
	var off: float = Vector2(pos.x - at.x, pos.z - at.z).length() - r
	if _close_wait > 0.0 or not alive or safe > 0.0 or calm < 0.1 or off > CLOSE or absf(pos.y - at.y) > 9.0 or speed_now < stat("speed") * 0.7:
		return
	_close_wait = 1.0
	flow = minf(1.0, flow + 0.22)
	_coast = 1.2
	for k: int in 2:
		if left[k] < charges(k):
			waits[k] -= 1.0
	Sfx.play("whoosh", 1.7, -9.0)
	dodged.emit()



static func _bend(flat: Vector3, to: Vector3, angle: float) -> Vector3:
	var off: float = flat.signed_angle_to(to, Vector3.UP)
	return flat.rotated(Vector3.UP, clampf(off, - angle, angle))



func _walk(dt: float, flat: Vector3, speed: float) -> Vector3:
	var v: float = flat.length()
	if _dir.length() < 0.1:
		return flat.move_toward(Vector3.ZERO, (34.0 + v * 4.0) * dt)
	if v > speed * 0.35 and flat.dot(_dir) > -0.35 * v:
		flat = _bend(flat, _dir, 13.0 * dt)
		return flat.move_toward(_dir * speed, (48.0 + 50.0 * absf(flat.normalized().cross(_dir.normalized()).y)) * dt)
	if v > speed * 0.6 and flat.dot(_dir) < -0.35 * v and _skid <= 0.0:
		_skid = 0.4
		horde.burst(pos, 0, 6, 4.0, Color(1, 0.98, 0.92, 0.7), 0.5, 0.4)
		Sfx.play("slide", 1.3, -14.0)
	return flat.move_toward(_dir * speed, 95.0 * dt)



func _slide(dt: float, flat: Vector3, n: Vector3, speed: float, was: bool) -> Vector3:
	if not was and _boost_wait <= 0.0:
		flat = flat.normalized() * (flat.length() + 5.5 * clampf(1.6 - 0.6 * flat.length() / speed, 0.15, 1.0))
		_boost_wait = 1.1
		Sfx.play("slide", clampf(0.8 + flat.length() * 0.012, 0.9, 1.3), -7.0)
		horde.burst(pos, 0, 7, 4.0, Color(1, 0.98, 0.92, 0.7), 0.55, 0.4)
	flat += Vector3(n.x, 0, n.z) * (DOWNHILL if flat.x * n.x + flat.z * n.z > 0.0 else 40.0) * dt
	flat = flat.normalized() * maxf(0.0, flat.length() - (1.3 + 0.13 * flat.length()) * dt)
	if _dir.length() > 0.1:
		if flat.dot(_dir) > -0.4 * flat.length():
			flat = _bend(flat, _dir, minf(3.2, 34.0 / maxf(flat.length(), 1.0)) * dt)
		else:
			flat = flat.move_toward(Vector3.ZERO, 16.0 * dt)
	slid += flat.length() * dt
	_slide_through(dt, flat)
	return flat



func _steer(dt: float, flat: Vector3, speed: float) -> Vector3:
	var d: Vector3 = _dir.normalized()
	var v: float = flat.length()
	if v < speed * 0.9:
		return (flat + _dir * 42.0 * dt).limit_length(speed)
	if flat.dot(d) < -0.35 * v:
		return flat.move_toward(d * speed, 30.0 * dt)
	var off: float = absf(flat.signed_angle_to(d, Vector3.UP))
	flat = _bend(flat, d, 2.7 * dt)
	if off > 0.12:
		flat *= 1.0 + 7.0 * minf(1.0, off * 1.6) * maxf(0.0, 1.0 - v / (speed * HOP_CAP)) * dt / maxf(v, 1.0)
	elif v < speed:
		flat = flat.normalized() * minf(speed, v + 42.0 * dt)
	return flat



func cover(secs: float) -> void:
	if not alive:
		return
	if barrier <= 0.0:
		_keep_off = 0.0
		Sfx.play("bubble", 0.6, -4.0)
	barrier = maxf(barrier, secs)


func _warded(dt: float) -> void:
	_took = maxf(0.0, _took - stat("hp") * 0.075 * dt)
	_gasp -= dt
	if barrier <= 0.0:
		return
	barrier -= dt
	if not alive or barrier <= 0.0:
		barrier = 0.0
		return
	safe = maxf(safe, 0.1)
	_keep_off -= dt
	if _keep_off <= 0.0:
		_keep_off = 0.2
		horde.pull(pos, Ward.PUSH, -14.0)


func _timers(dt: float) -> void:
	safe -= dt
	_warded(dt)
	calm += dt
	chilled -= dt
	_bounce -= dt
	_bare -= dt
	_since += dt
	breath = minf(BREATH, breath + BREATH_BACK * dt)
	for k: int in 3:
		if left[k] < charges(k):
			waits[k] -= dt * float(k == 2 or act.is_empty() or act == "nan" or act == "frog")
			if waits[k] <= 0.0:
				left[k] += 1
				waits[k] = cooldown(k)
				if k < 2 and waits[k] > 4.0:
					Sfx.play("ready", Sfx.tuned(k * 2), -13.0)
		else:
			left[k] = charges(k)
			waits[k] = 0.0
	_boost_wait -= dt
	_want_jump -= dt
	_slide_hit -= dt
	_skid -= dt
	_landed += dt
	_coyote = 0.1 if grounded else _coyote - dt
	hp = minf(stat("hp"), hp + stat("regen") * (1.0 if tier == 4 and calm > 0.5 else smoothstep(1.5, 3.5, calm)) * run.quirk.mend() * dt * (0.0 if hp <= 0.0 else 1.0))
	var cap: float = stat("shield") * stat("hp")
	if calm > 8.0 and shield < cap:
		shield = minf(cap, shield + cap * dt * 0.2)
	shield = minf(shield, cap)
	if skill_on > _on_was + 0.001:
		skill_full = skill_on
	if skill_on > 0.0:
		skill_on -= dt
		_skill_tick(dt)
		if skill_on <= 0.0:
			act = ""
	_on_was = maxf(0.0, skill_on)


func _jumping(input: Dictionary, speed: float) -> void:
	if _want_jump <= 0.0 or act in ["frog", "frog2"]:
		return
	if act == "sloth2":
		cut_short()
	var f: = Vector3(vel.x, 0, vel.z)
	if _coyote > 0.0:
		if f.length() > speed * 0.7 and (_landed < HOP and _aired > 0.2 or sliding and _slide_time > 0.05):
			hops += 1
			if run.full("speed"):
				horde.pull(pos, 4.0, -9.0)
			if sliding:
				run.odd.slid_out()
			var give: float = (2.8 if bool(input["jump_now"]) or _want_jump > 0.03 else 1.8) + (0.7 if sliding else 0.0)
			if give >= 2.8:
				Sfx.play("star", 1.45 + 0.03 * mini(hops, 10), -11.0)
				horde.burst(pos, 0, 6, 3.0, Color(1, 0.95, 0.6, 0.9), 0.4, 0.25)
				flow = minf(1.0, flow + 0.04)
				perfect_n += 1
				perfect_at = run.time
			f += f.normalized() * give * maxf(0.0, 1.0 - f.length() / (speed * HOP_CAP))
			vel.x = f.x
			vel.z = f.z
			horde.burst(pos, 0, 4, 3.5, Color(1, 0.98, 0.92, 0.7), 0.45, 0.3)
		elif f.length() < speed * 0.7 or _landed >= HOP:
			hops = 0
		vel.y = stat("jump") * (0.92 if hops > 0 else 1.0) * (1.4 if _bounce > 0.0 else 1.0)
		vel.y = minf(maxf(vel.y + maxf(0.0, _climb) * 0.55, _climb + stat("jump") * 0.6), stat("jump") + 11.0)
		puppet.kick(3.5)
		Sfx.play("jump", 0.95 + 0.04 * mini(hops, 10) + randf_range(0.0, 0.05), -9.0)
	elif jumps_left > 0:
		if vel.y < 0.0 and pos.y + vel.y * HOP < horde.stand(pos, 0.55):
			return
		jumps_left -= 1
		vel.y = stat("jump") * 0.96
		puppet.turn_over()
		puppet.kick(4.0)
		if _dir.length() > 0.2:
			f = _dir.normalized() * maxf(f.length() * (1.0 if f.dot(_dir) > 0.0 else 0.8), stat("speed"))
			vel.x = f.x
			vel.z = f.z
		horde.burst(pos, 0, 6, 3.0, Color(1, 1, 1, 0.8), 0.5, 0.35)
		Sfx.play("jump", randf_range(1.2, 1.3), -8.0)
		run.air_jumped()
		run.nov.jumped()
	else:
		return
	_want_jump = 0.0
	_coyote = 0.0
	_climb = 0.0
	grounded = false
	sliding = false
	top_y = pos.y


var _lift: = Vector3.ZERO


func _move(dt: float) -> void:
	var was: bool = grounded
	if was:
		_lift = run.movers.carry(pos)
		pos += _lift
	elif _lift != Vector3.ZERO:
		vel += (_lift / dt).limit_length(12.0)
		_lift = Vector3.ZERO
	var from: float = pos.y
	var next: Vector3 = pos + vel * dt

	var hit: bool = false
	for k: int in 3:
		if not _wall(next):
			break
		hit = true
		_climb = 0.0
		if k == 2:
			next = Vector3(pos.x, next.y, pos.z)
			vel.x *= 0.5
			vel.z *= 0.5
			break
		var n: Vector3 = horde.normal(next.x, next.z)
		_glance(Vector3(n.x, 0, n.z).normalized())
		next = pos + vel * dt
	var free: Vector3 = next
	if _lift == Vector3.ZERO:
		next = horde.push_out(next, 0.38, 1.6)
	if vel.y > 0.0 and not grounded and free.distance_to(next) > 0.05:
		var under: = Vector3(free.x, pos.y, free.z)
		if horde.push_out(under, 0.38, 1.6).distance_to(under) < 0.02:
			next = under
			free = under
			vel.y = 0.0
			puppet.kick(-3.0)
	var push: = Vector3(next.x - free.x, 0, next.z - free.z)
	if push.length() > 0.002:
		_glance(push.normalized())
	var r: = Vector2(next.x, next.z)
	if r.length() > World.EDGE:
		r = r.normalized() * World.EDGE
		next.x = r.x
		next.z = r.y
	next = run.movers.board(next)
	var floor_: float = horde.stand(Vector3(next.x, maxf(next.y, from), next.z), 0.55)
	var bed: float = run.movers.top(Vector3(next.x, maxf(next.y, from), next.z))
	floor_ = bed if _lift != Vector3.ZERO and bed > - INF else maxf(floor_, bed)
	var rise: float = (floor_ - from) / dt
	if was and sliding and not hit and vel.y <= 0.0 and _climb > 4.5 and rise < _climb * 0.3 and _top(next, rise * dt / maxf(0.01, Vector2(vel.x, vel.z).length() * dt)):
		vel.y = minf(_climb * 0.8, 12.0)
		next.y = maxf(from + vel.y * dt, floor_ + 0.01)
		_climb = 0.0
	if next.y <= floor_ or (was and vel.y <= 0.0 and next.y - floor_ < minf(1.0 if sliding else 0.65, 0.25 + Vector2(next.x - pos.x, next.z - pos.z).length() * 1.7)):
		next.y = floor_
		if not was:
			_aired = air_time
			_touch(next)
			if smashing:
				pos = next
				_smashed()
			else:
				_land(- vel.y)
		_climb = _rise(next) if not hit else 0.0
		grounded = true
		jumps_left = int(stat("jumps"))
		vel.y = _spring
		_spring = 0.0
		air_time = 0.0
		top_y = next.y

		var gn: Vector3 = horde.normal(next.x, next.z)
		if gn.y < 0.62 and next.y < horde.ground(next.x, next.z) + 0.1:
			var slip: float = 40.0 * smoothstep(0.62, 0.5, gn.y)
			vel.x += gn.x * slip * dt
			vel.z += gn.z * slip * dt
	else:
		grounded = false
		air_time += dt
		top_y = maxf(top_y, next.y)
		run.longest_air = maxf(run.longest_air, air_time)
	pos = next



func _wall(next: Vector3) -> bool:
	var gy: float = horde.ground(next.x, next.z)
	if gy <= next.y + 0.02 or gy <= pos.y:
		return false
	var fast: float = Vector2(vel.x, vel.z).length()
	var run_: float = Vector2(next.x - pos.x, next.z - pos.z).length()
	var most: float = 1.35 + clampf(fast / 12.0 - 0.75, 0.0, 1.0) * 0.9
	if not grounded:
		return gy - maxf(horde.ground(pos.x, pos.z), next.y) > run_ * most + 0.02 and gy - next.y > 0.25
	return gy - horde.ground(pos.x, pos.z) > run_ * most + 0.02 and _ledge(gy)



func _ledge(gy: float) -> bool:
	var d: Vector3 = Vector3(vel.x, 0, vel.z).normalized()
	return horde.ground(pos.x + d.x * 1.3, pos.z + d.z * 1.3) - pos.y > 1.5 or gy - pos.y > 0.9



func _top(at: Vector3, slope: float) -> bool:
	var d: Vector3 = Vector3(vel.x, 0, vel.z).normalized() * 1.6
	return horde.ground(at.x + d.x, at.z + d.z) - at.y < maxf(0.25, slope * 1.6 + 0.25)



func _rise(at: Vector3) -> float:
	if at.y > horde.ground(at.x, at.z) + 0.1:
		return 0.0
	var n: Vector3 = horde.normal(at.x, at.z)
	if n.y < 0.42:
		return 0.0
	return clampf(- (n.x * vel.x + n.z * vel.z) / maxf(n.y, 0.4), -20.0, 20.0)



func _glance(out: Vector3) -> void:
	var flat: = Vector3(vel.x, 0, vel.z)
	var into: float = flat.dot(out)
	if into >= 0.0:
		return
	var along: Vector3 = flat - out * into
	if along.length() > flat.length() * 0.4:
		along = along.normalized() * maxf(along.length(), flat.length() * 0.94)
	vel.x = along.x
	vel.z = along.z



func _touch(at: Vector3) -> void:
	_landed = 0.0
	if not (_low or _held or _want_jump > 0.0) or at.y > horde.ground(at.x, at.z) + 0.1:
		return
	var n: Vector3 = horde.normal(at.x, at.z)
	var on: Vector3 = vel - n * vel.dot(n)
	var v: float = Vector2(vel.x, vel.z).length()
	var w: float = Vector2(on.x, on.z).length()
	if n.y < 0.985 and w > v:
		var k: float = minf(w, v + 7.0) / w
		vel.x = on.x * k
		vel.z = on.z * k


func _land(speed: float) -> void:
	puppet.kick(- clampf(speed * 0.42, 2.0, 12.0))
	if speed > 9.0:
		horde.burst(pos, 0, int(clampf(speed * 0.5, 3, 14)), 4.0, Color(1, 0.98, 0.92, 0.7), 0.6, 0.4)
		Sfx.play("land", randf_range(0.9, 1.1), clampf(speed - 26.0, -14.0, -3.0))
	var drop: float = top_y - pos.y
	if data["id"] == "frog" and drop > 1.2:
		horde.area(pos, 2.6 * stat("size"), 14.0 * run.power(), 40, 6.0)
		run.fx.ring(pos, 2.6 * stat("size"), Color("8dff6a"), 0.3)
	if run.items.get("piano", 0) > 0 and drop > 3.2:
		var r: float = (3.4 + drop * 0.18) * stat("size")
		horde.area(pos, r, (30.0 + drop * 11.0) * run.much("piano") * run.item_power(), 41, 11.0)
		run.fx.ring(pos, r, Color("c9a0ff"), 0.45)
		Sfx.play("piano", randf_range(0.9, 1.1), -4.0)
		run.shake(0.35)
	landed.emit(speed)


func _slide_through(dt: float, flat: Vector3) -> void:
	if _slide_hit > 0.0:
		return
	_slide_hit = 0.16
	var pads: int = run.much("kneepads")
	horde.area(pos + Vector3(0, 0.5, 0), 1.3, (5.0 + flat.length() * 0.4) * (1.0 + pads * 1.5) * run.power(), 42, 4.0 + pads * 5.0)
	horde.burst(pos, 0, 2, 2.0, Color(1, 0.97, 0.9, 0.6), 0.45, 0.35)




func smash() -> void:
	if left[2] <= 0 or not alive or smashing:
		return
	cut_short()
	_spend(2)
	smashing = true
	_guarded = _bare <= 0.0
	heavy = 1.0 if run.sets.has("feet") else clampf(0.35 + 0.65 * _since / SMASH_FULL, 0.35, 1.0)
	if _guarded:
		_bare = SMASH_REST
	sliding = false
	_keep = Vector2(vel.x, vel.z).length()
	_wind = 0.06
	if grounded:
		vel.y = 15.0
		_wind = 0.24
	grounded = false
	_coyote = 0.0
	top_y = pos.y
	Sfx.play("whoosh", 1.2, -4.0)


func _smash_step(dt: float) -> void:
	_wind -= dt
	if _wind > 0.0:
		return
	vel = Vector3(vel.x * (1.0 - 5.0 * dt), - SMASH_FALL, vel.z * (1.0 - 5.0 * dt))
	if _guarded:
		safe = maxf(safe, 0.1)
	run.fx.beam(pos + Vector3(0, 4.5, 0), pos + Vector3(0, 0.8, 0), 0.9, Color(1, 0.95, 0.7, 0.5), 0.12)


func _smashed() -> void:
	smashing = false
	left[2] = 0
	waits[2] = SMASH_WAIT
	_since = 0.0
	var drop: float = clampf(top_y - pos.y, 1.0, 40.0)
	top_y = pos.y
	var n: int = run.much("anvil")
	var r: float = (3.6 + drop * 0.24) * stat("size") * (1.0 + 0.15 * n)
	var hit: int = horde.area(pos, r, (24.0 + drop * 9.0) * (1.0 + 0.5 * n) * heavy * run.power(), 44, 13.0)
	puppet.kick(-13.0)
	_landed = 0.0
	_bounce = 0.28
	if _guarded:
		safe = maxf(safe, 0.25)
	var d: Vector3 = _dir.normalized() if _dir.length() > 0.1 else face
	vel.x = d.x * _keep
	vel.z = d.z * _keep
	run.fx.ring(pos, r, Color("ffe9b0"), 0.4)
	run.fx.ring(pos, r * 0.6, data["color"], 0.3)
	horde.burst(pos, 0, 22, 6.0 + drop * 0.6, Color(1, 0.97, 0.9, 0.85), 0.9, 0.5)
	horde.burst(pos + Vector3(0, 0.4, 0), 1, 10, 7.0 + drop * 0.4, Color("b08ad8"), 0.22, 0.8)
	Sfx.play("slam", clampf(1.25 - drop * 0.02, 0.75, 1.25), minf(1.0, -5.0 + drop * 0.4))
	run.shake(clampf(0.25 + drop * 0.035, 0.25, 0.9))
	if hit >= 5:
		flow = minf(1.0, flow + 0.12)
	if hit >= 8 and heavy > 0.99 and run.time - _smash_punch >= 3.0:
		_smash_punch = run.time
		run.punch(clampi(35 + hit, 45, 90))
	run.smashed(hit, r, drop)



func crowd_here() -> int:
	return horde.nearest_n(pos, 4.0, 12).size()





func spring(up: float) -> void:
	_spring = up



func lasts(k: int) -> float:
	return clampf(skill_on / skill_full, 0.0, 1.0) if k == skill_which and skill_on > 0.0 and skill_full > 0.7 else 0.0


func charges(k: int) -> int:
	return 1 + (int(stat("charges")) if k < 2 else 0)


func cooldown(k: int) -> float:
	if k == 2:
		return SMASH_WAIT
	return float(data["cd" if k == 0 else "cd2"]) / minf(2.6, stat("skill"))


const BREATH: float = 3.2
const BREATH_BACK: float = 0.28

func guard(secs: float) -> void:
	var more: float = maxf(0.0, secs - maxf(0.0, safe))
	var got: float = minf(more, breath)
	breath -= got
	safe = maxf(0.0, safe) + got
	if got < more * 0.5 and more > 0.4 and not _winded:
		_winded = true
		run.say("Out of breath: the skill still works, but it does not keep you safe")


func _spend(k: int) -> void:
	if left[k] >= charges(k):
		waits[k] = cooldown(k)
	left[k] -= 1


func refill() -> void:
	for k: int in 2:
		left[k] = charges(k)


func _ready_for(k: int) -> bool:
	if left[k] <= 0 or not alive or smashing:
		return false
	cut_short()
	if not run.free_skill():
		_spend(k)
	if skill_on <= 0.0:
		skill_which = k
		_on_was = 0.0
	return true



func cut_short() -> void:
	if act in ["", "nan"]:
		return
	skill_on = 0.0
	_slide_hit = 1.0
	_skill_tick(0.0)
	act = ""
	skill_on = 0.0
	_slide_hit = 0.0


func use_second() -> void:
	if not _ready_for(1):
		return
	run.skill_used(1)
	puppet.throw()
	Sfx.play("skill", 1.2, -3.0)
	var p: float = run.skill_power()
	var flat: = Vector3(look.x, 0, look.z).normalized()
	var mid: Vector3 = pos + Vector3(0, 0.9, 0)
	match str(data["id"]):
		"goose": run.loaf(pos + flat * 7.0)
		"knight":
			horde.fire(mid, flat * 30.0, {"r": 1.15 * stat("size"), "dmg": 55.0 * p, "life": 2.8, "flags": 8, "kind": 10, "weapon": 43, "knock": 14.0, "scale": 1.15 * stat("size"), "dist": 30.0})
			Sfx.play("whoosh", 0.8, -3.0)
		"frog":
			_from = _grab()
			act = "frog2"
			skill_on = 0.8
			grounded = false
			guard(0.5)
			Sfx.play("gulp", 1.5, -2.0)
		"nan":
			var r: float = 7.0 * stat("size")
			for x: float in [4.0, 10.0]:
				horde.daze(pos + flat * x, r, 3.0, 4.0)
				horde.area(pos + flat * x, r, 9.0 * p, 43, 0.0)
				run.fx.ring(pos + flat * x, r, Color("a9a4ff"), 0.7)
			horde.burst(mid + flat * 5.0, 0, 20, 7.0, Color(0.75, 0.72, 1.0, 0.8), 0.9, 1.0)
			Sfx.play("shrine", 1.3, -3.0)
		"raccoon":
			horde.fire(mid, Vector3(look.x * 17.0, clampf(look.y * 17.0 + 7.0, -8.0, 16.0), look.z * 17.0), {"r": 0.6, "dmg": 80.0 * p, "life": 3.0, "grav": 24.0, "blast": 5.4 * stat("size"), "flags": 16, "kind": 11, "weapon": 43, "knock": 16.0, "scale": 1.1, "plain": true})
			Sfx.play("lob", 0.7, -2.0)
		"fish":
			act = "fish2"
			skill_on = 1.5 * stat("dur")
			guard(0.4)
			Sfx.play("splash", 1.2, -2.0)
		"sloth":
			act = "sloth2"
			skill_on = 1.5 * stat("dur")
			guard(0.6)
			Sfx.play("roll", 0.7, 0.0)
		"mole":
			for k: int in 7:
				_soon.append({"what": "hill", "t": 0.06 + 0.085 * k, "at": pos + flat * (3.0 + 3.1 * k)})
			Sfx.play("roll", 1.3, -2.0)
		"octo":
			act = "octo2"
			skill_on = 0.96
			_slaps = 0
		_:
			run.quirk.second()



func _grab() -> Vector3:
	var eye: Vector3 = pos + Vector3(0, 1.2, 0)
	var best: float = 0.8
	var at: = Vector3.INF
	for id: int in horde.nearest_n(eye, 26.0, 60):
		var to: Vector3 = horde.foe_pos(id) - eye
		var k: float = to.normalized().dot(look) + minf(0.0, to.length() - 6.0) * 0.04
		if k > best:
			best = k
			at = horde.foe_pos(id)
	if at != Vector3.INF:
		return at
	for k: int in range(3, 27):
		at = eye + look * k
		if at.y < horde.stand(Vector3(at.x, at.y + 3.0, at.z), 0.5) or horde.push_out(at, 0.2, 0.2).distance_to(at) > 0.01:
			break
	return at + Vector3(0, 0.6, 0)


func _reel() -> void:
	var to: Vector3 = _from - (pos + Vector3(0, 0.8, 0))
	run.fx.beam(pos + Vector3(0, 1.0, 0), _from, 0.35, Color("ff6fa8"), 0.06)
	if to.length() < 2.4 or skill_on < 0.05:
		act = ""
		skill_on = 0.0
		var r: float = 3.8 * stat("size")
		horde.area(pos, r, 48.0 * run.skill_power(), 43, 10.0)
		run.fx.ring(pos, r, Color("ff6fa8"), 0.35)
		Sfx.play("slam", 1.4, -5.0)
		vel = Vector3(vel.x * 0.55, 10.5, vel.z * 0.55)
		jumps_left = int(stat("jumps"))
		return
	vel = to.normalized() * 38.0



func _let_roll() -> void:
	var flat: = Vector3(face.x, 0, face.z).normalized()
	var big: float = 3.2 * stat("size")
	horde.fire(pos + Vector3(0, 0.9 * stat("size"), 0) + flat * 1.5, flat * 24.0, {"r": 1.55 * stat("size"), "dmg": 62.0 * run.skill_power(), "life": 2.2, "grav": 24.0, "pierce": 99, "flags": Arsenal.H["ROLL"], "kind": Arsenal.SHOTS.find("pillow"), "weapon": 43, "knock": 15.0, "scale": big, "tick": 0.4, "plain": true})
	Sfx.play("roll", 0.9, -3.0)



func _surf(dt: float, flat: Vector3, top: float) -> Vector3:
	var want: Vector3 = _dir.normalized() if _dir.length() > 0.1 else face
	flat = (flat if flat.length() > 1.0 else want * 6.0)
	return _bend(flat, want, 4.2 * dt).normalized() * move_toward(flat.length(), maxf(top, stat("speed") * 1.9), 70.0 * dt)


func use_skill() -> void:
	if not _ready_for(0):
		return
	act = str(data["id"]) if data["id"] in ["knight", "frog", "nan", "raccoon", "sloth", "mole"] else act
	run.skill_used(0)
	puppet.throw()
	Sfx.play("skill", 1.0, -3.0)
	var p: float = run.skill_power()
	match str(data["id"]):
		"goose":
			vel = Vector3(face.x * 17.0, 13.0, face.z * 17.0)
			grounded = false
			guard(0.6)
			_coyote = 0.0
			jumps_left = int(stat("jumps"))
			horde.area(pos, 6.0 * stat("size"), 38.0 * p, 43, 16.0)
			run.fx.ring(pos, 6.0 * stat("size"), Color("bfeaff"), 0.45)
			horde.burst(pos, 0, 26, 9.0, Color(1, 1, 1, 0.9), 0.7, 0.6)
			Sfx.play("honk", 0.8, -2.0)
		"knight":
			skill_on = 0.55
			guard(0.85)
		"frog":
			skill_on = 3.0
			vel = Vector3(face.x * 12.0, 19.0, face.z * 12.0)
			grounded = false
			_coyote = 0.0
			guard(0.5)
		"nan":
			skill_on = maxf(skill_on, 0.0) + 4.0 * stat("dur")
			_dome.position = Vector3.ZERO
		"raccoon":
			skill_on = 1.25 * minf(1.5, stat("dur"))
			guard(skill_on)
			vel.y = 7.0
			grounded = false
		"fish":
			run.whirlpool(pos + face * 9.0)
		"sloth":
			skill_on = 2.6
			guard(2.9)
			smashing = false
		"mole":
			skill_on = 1.7 * minf(1.4, stat("dur"))
			guard(skill_on + 0.5)
			_soil(pos, 16)
			Sfx.play("land", 0.6, 0.0)
		"octo":
			var back: Vector3 = _dir.normalized() if _dir.length() > 0.1 else Vector3(- look.x, 0, - look.z).normalized()
			vel = Vector3(back.x * 21.0, 9.5, back.z * 21.0)
			grounded = false
			_coyote = 0.0
			guard(1.4)
			for k: int in 8:
				_soon.append({"what": "ink", "t": 0.02 + 0.45 * k, "at": pos})
			run.fx.ring(pos, 7.0 * stat("size"), Color("4a2a7a"), 0.6)
			Sfx.play("splash", 0.6, 0.0)
		_:
			run.quirk.first()



func _later(dt: float) -> void:
	for s: Dictionary in _soon.duplicate():
		s["t"] = float(s["t"]) - dt
		if s["t"] > 0.0:
			continue
		_soon.erase(s)
		var at: Vector3 = s["at"]
		var size: float = stat("size")
		if s["what"] == "hill":
			if Vector2(at.x, at.z).length() > World.EDGE:
				continue
			at.y = horde.ground(at.x, at.z)
			horde.area(at + Vector3(0, 0.5, 0), 3.2 * size, 44.0 * run.skill_power(), 43, 4.0)
			horde.toss(at, 3.2 * size, 10.0)
			run.fx.ring(at, 3.2 * size, Color("ffcf8a"), 0.3)
			_soil(at, 12)
			run.shake(0.18)
			Sfx.busy("slam", randf_range(1.2, 1.5), -7.0, at)
		else:
			horde.daze(at, 7.0 * size, 0.7, 1.2)
			horde.area(at, 7.0 * size, 9.0 * run.skill_power(), 43, 0.0)
			horde.clear_bolts(at, 6.0 * size)
			for k: int in 5:
				var a: float = randf() * TAU
				horde.burst(at + Vector3(sin(a), 0.25, cos(a)) * randf_range(0.5, 5.5) * size, 0, 3, 1.4, Color(0.26, 0.13, 0.45, 0.92), 1.5, 0.9)


func _soil(at: Vector3, n: int) -> void:
	horde.burst(at + Vector3(0, 0.3, 0), 1, n, 9.0, Color("9a6a48"), 0.34, 0.8)
	horde.burst(at + Vector3(0, 0.3, 0), 0, 5, 3.0, Color(0.72, 0.56, 0.46, 0.8), 0.8, 0.6)


func _dash(dt: float, flat_: Vector3) -> void:
	var want: Vector3 = face if _dir.length() < 0.1 else flat_.normalized().lerp(_dir.normalized(), minf(1.0, dt * 6.0)).normalized()
	var v: float = 31.0 if data["id"] == "knight" else 27.0
	vel.x = want.x * v
	vel.z = want.z * v
	if data["id"] == "raccoon":
		vel.y = maxf(vel.y, -1.0)


func _skill_tick(dt: float) -> void:
	var p: float = run.skill_power()
	match act:
		"sloth":
			hp = minf(stat("hp"), hp + stat("hp") * 0.11 * dt)
			if _slide_hit <= 0.0:
				_slide_hit = 0.5
				horde.burst(pos + Vector3(0, 1.4, 0), 0, 2, 1.0, Color(0.72, 0.82, 1.0, 0.8), 0.7, 1.3)
			if skill_on <= 0.0:
				var r: float = 9.5 * stat("size")
				guard(0.6)
				horde.area(pos, r, 105.0 * p, 43, 18.0)
				horde.daze(pos, r, 1.2, 0.0)
				run.fx.ring(pos, r, Color("8ff0dc"), 0.55)
				run.fx.ring(pos, r * 0.6, Color("ffffff"), 0.4)
				horde.burst(pos + Vector3(0, 1, 0), 0, 26, 10.0, Color(1, 1, 1, 0.9), 0.8, 0.7)
				run.shake(0.6)
				Sfx.play("roar", 0.7, -3.0)
		"mole":
			if _slide_hit <= 0.0:
				_slide_hit = 0.09
				_soil(pos, 4)
				horde.area(pos, 1.8 * stat("size"), 10.0 * p, 43, 6.0)
			if skill_on <= 0.0:
				var r: float = 6.5 * stat("size")
				vel.y = 17.0
				grounded = false
				_coyote = 0.0
				jumps_left = int(stat("jumps"))
				guard(0.5)
				horde.area(pos, r, 88.0 * p, 43, 8.0)
				horde.toss(pos, r, 13.0)
				run.fx.ring(pos, r, Color("ffcf8a"), 0.45)
				_soil(pos, 34)
				run.shake(0.5)
				puppet.kick(9.0)
				puppet.turn_over()
				Sfx.play("slam", 1.0, -1.0)
		"octo2":
			if _slide_hit <= 0.0 and _slaps < 8:
				_slide_hit = 0.11
				_slaps += 1
				var last: bool = _slaps == 8
				var r: float = (7.5 if last else 5.6) * stat("size")
				var ahead: = Vector3(look.x, 0, look.z).normalized()
				horde.cone(pos + Vector3(0, 0.6, 0), ahead, r, 0.05 if last else 0.35, (60.0 if last else 16.0) * p, 43, 22.0 if last else 3.0)
				run.fx.cone(pos, Basis(Vector3.UP, 0.0 if last else (0.4 if _slaps % 2 == 0 else -0.4)) * ahead, r, 0.05 if last else 0.6, Color("ff7ab0") if _slaps % 2 == 0 else Color("ffd8c0"), 0.2)
				puppet._throw = 1.0
				Sfx.busy("swing", 1.0 + 0.09 * _slaps, -4.0)
				if last:
					run.shake(0.4)
					Sfx.play("slam", 1.4, -3.0)
		"fish2":
			if _slide_hit <= 0.0:
				_slide_hit = 0.1
				var mid: Vector3 = pos + Vector3(0, 1.0, 0)
				var way: = Vector3(vel.x, 0, vel.z).normalized()
				var to: Vector3 = mid - way * 11.0
				to.y = maxf(horde.ground(to.x, to.z) + 0.4, mid.y - 2.5)
				horde.beam(mid, to, 1.6 * stat("size"), 15.0 * p, 43, 12.0)
				horde.area(pos + way * 1.2 + Vector3(0, 0.6, 0), 2.7 * stat("size"), 17.0 * p, 43, 14.0)
				run.fx.beam(mid, to, 1.5 * stat("size"), Color("7fd8ff"), 0.16)
				horde.burst(pos + way * 0.8, 2, 5, 7.0, Color("c8f4ff"), 0.32, 0.4)
				horde.burst(to, 0, 3, 5.0, Color(0.85, 0.96, 1.0, 0.8), 0.6, 0.5)
		"sloth2":
			if _slide_hit <= 0.0:
				_slide_hit = 0.12
				horde.area(pos + Vector3(0, 0.6, 0), 3.0 * stat("size"), 22.0 * p, 43, 15.0)
				horde.burst(pos + Vector3(0, 0.3, 0), 0, 3, 4.0, Color(1, 1, 1, 0.8), 0.6, 0.5)
			if skill_on <= 0.0:
				_let_roll()
		"knight":
			if _slide_hit <= 0.0:
				_slide_hit = 0.1
				horde.area(pos + Vector3(0, 0.6, 0), 2.6 * stat("size"), 30.0 * p, 43, 15.0)
				horde.burst(pos + Vector3(0, 0.8, 0), 2, 4, 7.0, Color("ffe45c"), 0.22, 0.3)
		"raccoon":
			if _slide_hit <= 0.0:
				_slide_hit = 0.14
				var at: Vector3 = pos - face * 1.6
				horde.area(at, 3.0 * stat("size"), 20.0 * p, 43, 9.0)
				run.fx.ring(at, 3.0 * stat("size"), Color("ff9a3a"), 0.3)
				horde.burst(at, 2, 10, 9.0, Color("ffb52e"), 0.3, 0.4)
				Sfx.play("bang", randf_range(1.2, 1.5), -12.0)
			if skill_on <= 0.0:
				vel = Vector3(vel.x * 0.5, 9.0, vel.z * 0.5)
		"frog":
			if grounded or skill_on <= 0.0:
				skill_on = 0.0
				var r: float = 7.0 * stat("size")
				horde.area(pos, r, 85.0 * p, 43, 13.0)
				horde.daze(pos, r, 1.3, 0.0)
				run.fx.ring(pos, r, Color("ff4fa0"), 0.5)
				run.fx.ring(pos, r * 0.6, Color("5ff0e4"), 0.35)
				horde.burst(pos, 0, 30, 10.0, Color(1, 0.95, 0.9, 0.8), 0.9, 0.6)
				Sfx.play("slam", 1.1, -1.0)
				run.shake(0.6)
			elif vel.y < 3.0:
				vel.y -= 90.0 * dt
		"nan":
			hp = minf(stat("hp"), hp + stat("hp") * 0.05 * dt)
			horde.clear_bolts(pos, 5.2 * stat("size"))
			if _slide_hit <= 0.0:
				_slide_hit = 0.3
				horde.daze(pos, 5.4 * stat("size"), 0.0, 0.8)
				horde.area(pos, 5.2 * stat("size"), 5.0 * p, 43, 5.0)
		_:
			run.quirk.tick(act, dt)




const LOT: float = 0.38
const SPARED: float = 0.34
var _spring: float = 0.0
const SOAKS: float = 0.5
var _gasp: float = 0.0
var _took: float = 0.0

func hurt(dmg: float, kind: int, from: Vector3) -> void:
	if not alive or safe > 0.0 or run.moon != null and run.moon.looking() and run.moon.napping:
		return
	if randf() < stat("evade"):
		return
	var a: float = maxf(0.0, stat("armor"))
	var d: float = dmg * 100.0 / (100.0 + (minf(a, 70.0) + maxf(0.0, a - 70.0) * 0.4) * 1.6)
	d *= preload("res://game/assist.gd").taken_mul(run)
	if act == "nan":
		d *= 0.4
	d *= run.keystone_taken_mul()
	d = run.nov.taken(run.vow.taken(d, not grounded))
	if d <= 0.0:
		return
	d = run.quirk.taken(d, dmg, kind)
	if run.star("held") > 0 and hp < stat("hp") * 0.35:
		d *= 0.67
	if run.boss != null and run.deep() > 0 and kind in [2, 4, 6]:
		d = maxf(d, stat("hp") * (0.1 if run.boss.kind == 15 else 0.05) * minf(1.2, float(run.level_def.get("later", 1.0))))
	var lot: float = stat("hp") * LOT
	if _took > lot:
		d *= (SPARED if float(run.level_def["dmg"]) < 1.2 else 0.5) * (1.0 if _took < stat("hp") * 0.62 else 0.55)
	_took += d
	calm = 0.0
	flow *= 0.4
	run.was_hurt(kind, from)
	safe = maxf(safe, run.quirk.rest())
	_flash = 1.0
	if shield > 0.0:
		var k: float = minf(shield, d * SOAKS)
		shield -= k
		d -= k
	d = minf(d, stat("hp") * run.hit_cap())
	if run.quirk.id != "ben":
		d = minf(d, stat("hp") * (0.42 if float(run.level_def["dmg"]) < 1.1 else 0.48))
	var well: bool = hp > stat("hp") * 0.3
	hp -= d
	run.note_hit(d)
	run.warn.hit_from(from, d)
	if run.quirk.id != "ben" and hp < stat("hp") * 0.25 and run.nov.rewind():
		return
	if well and hp > 0.0 and hp < stat("hp") * 0.3 and _gasp <= 0.0 and run.quirk.id != "ben":
		_gasp = 25.0
		safe = maxf(safe, 1.3 if float(run.level_def["dmg"]) < 1.1 else 0.8)
		run.fx.ring(pos, 3.0, Color("fff0a0"), 0.5)
	if run.quirk.id == "ben" and hp < Quirk.SHELL - 0.1:
		hp = 0.0
	if kind == 3:
		chilled = 1.6
	Sfx.play("hurt", randf_range(0.92, 1.08), -5.0)
	LocalInput.hurt_buzz(d / stat("hp"), hp <= 0.0)
	run.shake(clampf(d / stat("hp") * 2.2, 0.12, 0.7))
	horde.burst(pos + Vector3(0, 0.9, 0), 2, 5, 5.0, Color("ff6a7a"), 0.2, 0.35)
	if d > stat("hp") * 0.12:
		run.chain = int(run.chain * 0.5)
	if hp <= 0.0:
		if run.full("hp") and (not run.fell or run.star("sleepk") > 0 and not run.fell_twice):
			run.fell_twice = run.fell
			run.fell = true
			hp = stat("hp") * 0.35
			safe = 3.0
			horde.area(pos, 9.0, 60.0 * run.skill_power(), 41, 18.0)
			run.fx.ring(pos, 9.0, Color("ffd86a"), 0.7)
			run.say("Knocked down, not out. That works once a night" if run.star("sleepk") == 0 else "Knocked down, not out. That was the first of two" if not run.fell_twice else "Knocked down, not out. That was the last one")
			return
		var by_light: bool = run.vow.gets_up()
		if by_light or run.items.get("nurse", 0) > 0:
			if not by_light:
				run.spend_item("nurse")
				run.say("The Night Nurse sang everybody to sleep")
				run.moon.hush(6.0)
			hp = stat("hp") * 0.6
			safe = 3.0
			horde.area(pos, 14.0, 200.0 * run.skill_power(), 41, 20.0)
			run.fx.ring(pos, 14.0, Color("ff8fb5"), 0.8)
			Sfx.play("evolve")
		else:
			hp = 0.0
			alive = false
			horde.set_hero(0, pos, vel, false)
			horde.burst(pos + Vector3(0, 0.8, 0), 1, 24, 9.0, data["color"], 0.3, 1.2)
			died.emit()



func wear(set_: Dictionary) -> void:
	if _hat != null:
		_hat.queue_free()
	_hat = World.single(set_["hat"], 0.0)
	(_hat.material_override as ShaderMaterial).set_shader_parameter("bounce", 0.0)
	_hat.scale = Vector3.ONE * float(set_["hat_size"])
	var box: AABB = _body.mesh.get_aabb()
	_hat.position = Vector3(0, box.end.y - 0.1 - _hat.mesh.get_aabb().position.y * float(set_["hat_size"]) * 0.7, box.get_center().z * 0.2)
	_body.add_child(_hat)



func flinch() -> void:
	_flash = 1.0
	calm = 0.0
	puppet.kick(8.0)


func heal(x: float) -> void:
	hp = minf(stat("hp"), hp + x * run.night.rule("healing"))



func wake(with: float) -> void:
	alive = true
	hp = with
	safe = 3.0
	asleep = 0.0
	calm = 0.0
	vel = Vector3.ZERO
	_body.rotation = Vector3.ZERO
	_body.position = Vector3.ZERO
	if _pillow != null:
		_pillow.queue_free()
		_pillow = null
	for z: MeshInstance3D in _zeds:
		z.queue_free()
	_zeds.clear()





func doze(delta: float) -> void:
	asleep += delta
	if _ward != null:
		_ward.visible = false
	_body.visible = true
	_dome.visible = false
	puppet.still()
	arrived()
	var t: float = asleep
	var fall: float = clampf((t - 0.55) / 0.55, 0.0, 1.0)
	fall = fall * fall
	var bump: float = maxf(0.0, 1.0 - (t - 1.1) * 3.0) if t > 1.1 else 0.0
	_body.rotation.x = - PI * 0.5 * fall + sin(minf(t, 0.55) / 0.55 * TAU) * 0.1 * (1.0 - fall) + bump * absf(sin((t - 1.1) * 14.0)) * 0.16
	_body.rotation.z = sin(t * 13.0) * 0.16 * (1.0 - fall)
	_body.position.y = 0.42 * fall + bump * absf(sin((t - 1.1) * 14.0)) * 0.25
	_mat.set_shader_parameter("tint", _tint())
	var breath: float = sin(t * 1.9) * 0.035 * float(t > 1.8)
	_body.scale = Vector3(1.0 + breath * 0.5, 1.0 + breath * 0.3, 1.0 + breath * 1.6) * _big
	if _pillow == null:
		_pillow = World.single("bigpillow", 0.0)
		add_child(_pillow)
		for k: int in 3:
			var z: MeshInstance3D = World.single("zed", 0.0)
			add_child(z)
			_zeds.append(z)
	var back: Vector3 = - Vector3(sin(yaw), 0, cos(yaw))
	var tall: float = _body.mesh.get_aabb().end.y * _big
	var puff: float = clampf((t - 0.75) / 0.25, 0.0, 1.0)
	_pillow.visible = puff > 0.0
	_pillow.position = back * tall * 0.78 + Vector3(0, 0.02 - fall * 0.05, 0)
	_pillow.rotation.y = yaw
	_pillow.scale = Vector3(1, 1.0 - bump * 0.45, 1) * maxf(0.01, puff * (1.0 + sin(puff * PI) * 0.3)) * maxf(1.0, _big)
	for k: int in 3:
		var c: float = fmod((t - 1.7) / 3.0 + k / 3.0, 1.0) if t > 1.7 + k else 0.0
		_zeds[k].visible = c > 0.0
		_zeds[k].position = back * tall * 0.8 + Vector3(sin(c * 7.0) * 0.35, 0.9 + c * 2.6, cos(c * 7.0) * 0.1)
		_zeds[k].scale = Vector3.ONE * maxf(0.01, sin(c * PI)) * (0.7 + c * 0.9)
		_zeds[k].rotation.y = get_viewport().get_camera_3d().rotation.y + sin(t * 2.0 + k) * 0.3 if is_inside_tree() else 0.0




var _ring: MeshInstance3D
var _ring_w: World


func _draw_ring() -> void:
	var on: bool = alive and act != "mole" and run.moon != null and not run.moon.looking() and bool(Options.get_value("ring"))
	if not on:
		if _ring != null:
			_ring.visible = false
		return
	if _ring == null or _ring_w != run.world:
		if _ring != null:
			_ring.queue_free()
		_ring_w = run.world
		_ring = MeshInstance3D.new()
		_ring.mesh = Fx.disc()
		_ring.material_override = Fx.flat_material(run.world, 5)
		_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_ring.top_level = true
		add_child(_ring)
	var g: float = horde.ground(position.x, position.z)
	var top: bool = grounded and position.y - g > 0.6
	var c: Color = Color("fff0a0") if run.co == null else run.co.color(run.co.me).lightened(0.35)
	var m: ShaderMaterial = _ring.material_override
	m.set_shader_parameter("tint", Color(c, 0.32 * (1.0 if top else clampf(1.0 - (position.y - g) / 8.0, 0.25, 1.0))))
	m.set_shader_parameter("conform", 0.0 if top else 1.0)
	var r: float = 0.95 * stat("size")
	_ring.global_transform = Transform3D(Basis.from_scale(Vector3(r, 1.0, r)), Vector3(position.x, (position.y if top else g) + 0.04, position.z))
	_ring.visible = true


func _tint() -> Color:
	var t: Variant = get("base_tint")
	return t if t is Color else Color.WHITE


func draw(alpha: float, delta: float) -> void:
	position = old.lerp(pos, alpha)

	_soft = position.y if _soft == INF or not grounded or _lift != Vector3.ZERO or absf(_soft - position.y) > 1.2 else lerpf(_soft, position.y, 1.0 - exp(- delta * 20.0))
	position.y = _soft
	_draw_ring()
	RenderingServer.global_shader_parameter_set("hero_at", position)
	var v: float = Vector2(vel.x, vel.z).length()
	_flash = maxf(0.0, _flash - delta * 5.0)
	_mat.set_shader_parameter("tint", _tint().lerp(Color(1.0, 0.35, 0.35), minf(_flash, 0.4 if Options.get_value("calm") else 1.0)) if chilled <= 0.0 else Color(0.6, 0.85, 1.0))
	if arriving > 0.0:
		_arrive(delta)
		return
	wounds.show(clampf(hp / maxf(1.0, stat("hp")), 0.0, 1.0) if alive else 1.0, delta, horde, position)
	puppet.big = _big
	puppet.show(delta, {"vel": vel, "yaw": yaw, "grounded": grounded, "sliding": sliding, "dash": act in ["knight", "raccoon"], "surf": act == "fish2", "belly": act in ["sloth2", "tuck"], "dive": act == "raccoon", "smash": smashing})
	if act == "ben" and alive:
		var mid: = Vector3(0, 0.85, 0)
		var b: = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, run.quirk.spin)
		_body.position = mid - b * mid
		_body.basis = b.scaled(Vector3.ONE * _big)
	for k: String in ["tint", "pose", "air_pose", "lean", "gait", "flex", "tuck"]:
		for m: ShaderMaterial in _shade:
			m.set_shader_parameter(k, _mat.get_shader_parameter(k))
	if _ride != null:
		_ride.visible = act == "sloth2" and alive
		if _ride.visible:
			var sway: float = sin(skill_on * 13.0) * 0.06
			_ride.basis = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, sway - 0.08) * Basis.from_scale(Vector3.ONE * 1.9 * stat("size"))
			_ride.position = Vector3(0, 0.45, 0)
			_body.position.y += 0.75
	_dust += delta * clampf(v - 12.0, 0.0, 14.0)
	if _dust > 1.0 and grounded and alive:
		_dust = 0.0
		horde.burst(position, 0, 1, 1.5, Color(1, 0.98, 0.92, 0.55), 0.5, 0.4)
	_big = lerpf(_big, (float(Db.SETS[run.sets.keys()[0]]["scale"]) if run.sets.size() == 1 else 1.28 if run.sets.has("breakfast") else 1.0) * run.quirk.tall(), 1.0 - exp(- delta * 5.0))
	_curl = move_toward(_curl, float(act == "sloth" and alive), delta * 6.0)
	if _curl > 0.0:
		_body.basis = _body.basis * Basis(Vector3.RIGHT, -1.42 * _curl)
		_body.position.y += (0.45 + 0.05 * sin(skill_on * 5.0)) * _curl
	if _nap == null:
		_nap = Nap.new(data["id"])
		add_child(_nap)
	var bed: bool = _nap.show_(run.moon != null and run.moon.napping and alive, delta, _body, puppet, yaw, _big)
	if bed == (_mat.next_pass != null):
		_mat.next_pass = null if bed else _shade[0]
	_body.visible = not alive or not act in ["mole", "wick2", "tuck", "tuck2"] and (safe <= 0.3 or skill_on > 0.0 or fmod(safe, 0.16) < 0.1 or safe > 1.9)
	if barrier > 0.0 and _ward == null:
		_ward = Ward.new(run.co.color(run.co.me) if run.co != null else Color("ffd8f0"))
		add_child(_ward)
	if _ward != null:
		_ward.show_(barrier > 0.0, barrier < Ward.AFTER - 0.4, delta)
	_dome.visible = act in ["nan", "sloth"]
	_dome.scale = Vector3.ONE * (5.2 * stat("size") if act == "nan" else 2.3 + 0.15 * sin(skill_on * 5.0)) * clampf(skill_on * 3.0, 0.0, 1.0)
	if grounded and not sliding and v > 2.0:
		_step_at += v * delta
		if _step_at > 2.6:
			_step_at = 0.0
			Sfx.play("step", randf_range(0.85, 1.15), -20.0)


func v_flat() -> float:
	return Vector2(vel.x, vel.z).length()


static func dome_paint() -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_color = Color(0.72, 0.8, 1.0, 0.09)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.disable_fog = true
	m.rim_enabled = true
	return m




const LANDS: float = 0.4
const STANDS: float = 0.9
const READY: float = 1.2



func arrive() -> void:
	arriving = 0.001
	_beats = 0
	safe = maxf(safe, READY + 1.0)


func arrived() -> void:
	arriving = 0.0
	if _bed != null:
		_bed.queue_free()
		_bed = null
	_body.position = Vector3.ZERO



func rise() -> float:
	return _body.position.y


func _beat(k: int, at: float) -> bool:
	if _beats == k and arriving >= at:
		_beats += 1
		return true
	return false


func _arrive(delta: float) -> void:
	arriving += delta
	var t: float = arriving
	if _bed == null:
		_bed = World.single("bigpillow", 0.0)
		add_child(_bed)
	var up: float = 0.0
	var s: Dictionary = {"vel": Vector3.ZERO, "yaw": yaw, "grounded": false, "sliding": false}
	var fall: float = clampf(t / LANDS, 0.0, 1.0)
	if t < LANDS:
		up = 17.0 * (1.0 - fall * fall)
		s["vel"] = Vector3(0, -6.0, 0)
		s["yaw"] = yaw + (1.0 - fall) * 5.0
		_bed.scale = Vector3(0.94, 1.12, 0.94)
		if delta > 0.0:
			horde.burst(position + Vector3(0, up + 0.8, 0), 0, 1, 1.5, Color(1, 1, 1, 0.8), 0.5, 0.5)
	else:
		var q: float = t - LANDS
		_bed.scale = Vector3.ONE * clampf(1.0 - (t - 0.72) * 7.0, 0.01, 1.0) * Vector3(1.0 + 0.35 * exp(- q * 6.0) * cos(q * 24.0), 1.0 - 0.6 * exp(- q * 6.0) * cos(q * 24.0), 1.0 + 0.35 * exp(- q * 6.0) * cos(q * 24.0))
		var a: float = clampf(q / (STANDS - LANDS), 0.0, 1.0)
		up = 0.5 * (1.0 - a) + sin(a * PI) * 2.4
		s["vel"] = Vector3(0, cos(a * PI) * 9.0, 0)
		if t >= STANDS:
			up = 0.0
			s["vel"] = Vector3.ZERO
			s["grounded"] = true
	_bed.position = Vector3(0, up if t < LANDS else 0.0, 0)
	_bed.rotation.y = s["yaw"]
	if _beat(0, LANDS):
		horde.burst(position + Vector3(0, 0.6, 0), 0, 30, 10.0, Color(1, 1, 1, 0.95), 0.7, 1.1)
		run.fx.ring(position, 6.0, Color("fff0e0"), 0.5)
		run.shake(0.45)
		Sfx.play("land", 0.8, 0.0)
		Sfx.play("boing", 0.9, -3.0)
		puppet.kick(-9.0)
		puppet.turn_over()
	if _beat(1, 0.74):
		horde.burst(position + Vector3(0, 0.5, 0), 0, 16, 6.0, Color(1, 0.96, 1.0, 0.9), 0.6, 0.8)
		Sfx.play("pop", 0.8, -4.0)
	if _beat(2, STANDS):
		puppet.kick(-9.5)
		horde.burst(position, 0, 12, 5.0, Color(1, 0.98, 0.92, 0.8), 0.6, 0.45)
		horde.burst(position + Vector3(0, 1.2, 0), 2, 14, 7.0, data["color"], 0.28, 0.6)
		Sfx.play("land", 1.15, -2.0)
	if t > STANDS + 0.05 and t < READY - 0.12:
		puppet.throw()
	puppet.big = _big
	puppet.show(delta, s)
	_body.position.y += up + (0.75 if t < LANDS else 0.0)
	_body.visible = true
	_dome.visible = false
	if t >= READY:
		arrived()
