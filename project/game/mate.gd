class_name Mate
extends Node3D


var run: Run
var slot: int = 1
var name_: String = ""
var hero: String = "goose"
var color: Color
var pos: Vector3
var vel: Vector3
var yaw: float = 0.0
var hp: float = 1.0
var alive: bool = true
var choosing: bool = false
var _ward: Ward
var sliding: bool = false
var grounded: bool = true
var stirring: float = 0.0
var _age: float = 0.0
var _big: float = 1.0
var _lie: float = 0.0
var _turned: float = 0.0
var _vy: float = 0.0
var _flew: float = 0.0
var _body: MeshInstance3D
var _mat: ShaderMaterial
var _wounds: Wounds
var _tag: Label3D
var _ring: MeshInstance3D
var _loaf: MeshInstance3D
var _train: Train
var _flock: Flock
var _puppet: Puppet
var _at: Vector3


func setup(r: Run, who: Dictionary, slot_: int, c: Color) -> void:
	run = r
	slot = slot_
	name_ = who["name"]
	hero = who["hero"]
	color = c
	_body = World.single(hero, 0.0)
	_mat = _body.material_override
	_wounds = Wounds.new(_mat, hero)
	_puppet = Puppet.new(_body, hero)
	add_child(_body)
	_tag = tag(name_, c)
	add_child(_tag)
	_ward = Ward.new(c)
	add_child(_ward)


static func tag(words: String, c: Color) -> Label3D:
	var l: = Label3D.new()
	l.text = words
	l.font = Kit.plain
	l.font_size = 44
	l.outline_size = 14
	l.pixel_size = 0.011
	l.modulate = c
	l.outline_modulate = Color("1c1430")
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.render_priority = 4
	l.outline_render_priority = 3
	return l


func hear(l: Array) -> void:
	var first: bool = _age == 0.0 and pos == Vector3.ZERO
	pos = l[0]
	vel = (l[1] as Vector3).limit_length(80.0)
	yaw = float(l[2])
	hp = clampf(float(l[3]), 0.0, 1.0)
	var f: int = int(l[4])
	alive = f & 1
	if f & 128 and not choosing:
		Sfx.play("bubble", 0.6, -12.0)
	choosing = f & 128 and alive
	sliding = f & 2
	if not first and not grounded and f & 4:
		_puppet.kick(-6.0)
	grounded = f & 4
	_big = clampf(float(l[5]), 0.5, 2.0)
	_age = 0.0
	if alive:
		stirring = 0.0
	if first or _at.distance_to(pos) > 12.0:
		_at = pos
	run.horde.set_hero(slot, pos, vel, alive)
	if l[6] is Vector3:
		run.horde.set_hero(slot + 4, l[6], Vector3.ZERO, true)
		if _loaf == null:
			_loaf = World.single("i_t_goose")
			run.add_child(_loaf)
		_loaf.position = l[6]
	elif _loaf != null:
		_loaf.queue_free()
		_loaf = null
		run.horde.set_hero(slot + 4, Vector3.ZERO, Vector3.ZERO, false)
	_body.visible = not f & 64
	if l[7] is Array:
		for x: Variant in l[7]:
			if x is Array and x.size() == 4 and x[0] is Vector3 and x[2] is Color:
				run.fx.ring(x[0], clampf(float(x[1]), 0.0, 60.0), Color(x[2], 0.5), clampf(float(x[3]), 0.05, 2.0), false)
	var cars: int = clampi(int(l[9]) % 100, 0, Train.MOST)
	if cars > 0 and _train == null:
		_train = Train.new()
		_train.setup(run, false)
		run.add_child(_train)
	if _train != null:
		_train.cars = cars
	var lambs: int = clampi(int(l[9]) / 100, 0, Flock.MOST)
	if lambs > 0 and _flock == null:
		_flock = Flock.new()
		_flock.setup(run, false)
		run.add_child(_flock)
	if _flock != null:
		_flock.many = lambs
	if l[8] is PackedByteArray:
		run.horde.read_thrown(l[8], slot)


func step(dt: float) -> void:
	_age += dt
	if alive and _age < 0.5:
		run.horde.set_hero(slot, pos + vel * minf(_age + 0.1, 0.3), vel, true)
	elif alive and _age > 4.0:
		run.horde.set_hero(slot, pos, Vector3.ZERO, false)


func draw(delta: float) -> void:
	var goal: Vector3 = pos + (vel * minf(_age, 0.2) if alive else Vector3.ZERO)
	_at = _at.lerp(goal, 1.0 - exp(- delta * 14.0)) if _at.distance_to(goal) < 14.0 else goal
	position = _at
	if _train != null:
		_train.walk(_at)
		_train.draw(delta)
	if _flock != null:
		_flock.step(delta, _at, alive)
		_flock.draw(delta)
	_ward.show_(choosing, false, delta)
	_lie = move_toward(_lie, 0.0 if alive else 1.0, delta * 2.5)
	_turned = lerp_angle(_turned, yaw, 1.0 - exp(- delta * 14.0))
	_puppet.big = _big
	if vel.y > 6.0 and _vy < 1.0 and not grounded and _flew > 0.12:
		_puppet.turn_over()
	_vy = vel.y
	_flew = 0.0 if grounded else _flew + delta
	_puppet.show(delta, {"vel": vel if alive else Vector3.ZERO, "yaw": _turned, "grounded": grounded or not alive, "sliding": sliding and alive})
	if _lie > 0.0:
		_puppet.still()
		_body.basis = (Basis(Vector3.UP, _turned) * Basis(Vector3.RIGHT, - PI * 0.5 * _lie * _lie)).scaled(Vector3.ONE * _big)
		_body.position.y = 0.42 * _lie * _lie + (absf(sin(Time.get_ticks_msec() * 0.02)) * 0.12 if stirring > 0.05 and not alive else 0.0)
	_wounds.show(hp if alive else 1.0, delta, run.horde, position)
	_mat.set_shader_parameter("tint", Color.WHITE if alive else Color(0.75, 0.75, 1.0))
	_tag.position = Vector3(0, 3.0 * _big if alive else 2.0, 0)
	_tag.text = "%s\nZzz" % name_ if not alive else "%s\nchoosing" % name_ if choosing else name_


func _exit_tree() -> void:
	if _train != null:
		_train.queue_free()
	if _flock != null:
		_flock.queue_free()
	if _loaf != null:
		_loaf.queue_free()
