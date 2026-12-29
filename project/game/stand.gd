class_name Stand
extends Node3D


var cam: Camera3D
var world: World
var horde: = Horde.new()
var hero: MeshInstance3D
var sheep: Array[MeshInstance3D] = []
var t: float = 0.0
var friends: Array[MeshInstance3D] = []
var at: Vector3
var hop: float = 0.0
var _puppets: Array[Puppet] = []
var _clock: float = 0.0
var _was: float = 0.0


func setup(c: Camera3D, id: String) -> void:
	cam = c
	world = World.new()
	add_child(world)
	world.open_view = true
	world.build(Db.STAGES[0], 20261223, horde)
	at = Vector3(0, horde.ground(0, 0), 0)
	RenderingServer.global_shader_parameter_set("moon_open", 0.0)
	for i: int in 9:
		var s: MeshInstance3D = World.single("sheep")
		(s.material_override as ShaderMaterial).set_shader_parameter("bounce", 0.1)
		add_child(s)
		sheep.append(s)
	show_hero(id)
	_process(0.0)



func show_party(ids: PackedStringArray) -> void:
	for f: MeshInstance3D in friends:
		f.queue_free()
	friends.clear()
	_puppets.resize(1)
	for i: int in ids.size():
		var f: MeshInstance3D = World.single(ids[i], 0.0)
		add_child(f)
		var p: Vector3 = at + [Vector3(2.25, 0, -0.9), Vector3(-1.6, 0, -1.3), Vector3(3.3, 0, -1.9)][i]
		f.set_meta("at", Vector3(p.x, horde.ground(p.x, p.z), p.z))
		friends.append(f)
		_puppets.append(Puppet.new(f, ids[i]))


func show_hero(id: String) -> void:
	if hero != null:
		hero.queue_free()
	hero = World.single(id, 0.0)
	add_child(hero)
	if _puppets.is_empty():
		_puppets.resize(1)
	_puppets[0] = Puppet.new(hero, id)
	_puppets[0].kick(5.0)
	_puppets[0].turn_over()
	hop = 1.0


func _process(delta: float) -> void:
	t += delta
	hop = maxf(0.0, hop - delta * 2.2)
	_clock += delta
	RenderingServer.global_shader_parameter_set("game_time", _clock)
	for i: int in _puppets.size():
		var up: float = hop if i == 0 else 0.0
		var body: MeshInstance3D = hero if i == 0 else friends[i - 1]
		var from: Vector3 = at if i == 0 else body.get_meta("at")
		_puppets[i].show(delta, {"vel": Vector3(0, cos(up * PI) * -5.0 if up > 0.0 else 0.0, 0), "yaw": 0.35 + sin(t * 0.5) * 0.08 if i == 0 else float([0.1, 0.55, 0.0][i - 1]), "grounded": up <= 0.0, "sliding": false})
		if i == 0 and up <= 0.0 and _was > 0.0:
			_puppets[0].kick(-8.0)
		body.position += from + Vector3(0, sin(up * PI) * 0.9, 0)
	_was = hop
	for i: int in sheep.size():
		var k: float = fposmod(t * 1.5 + i * 5.2 + sin(i * 9.1) * 1.4, 47.0) - 23.5
		var z: float = -9.0 - fposmod(i * 3.7, 11.0)
		var y: float = absf(sin(t * 5.0 + i)) * 0.25
		sheep[i].position = Vector3(k, horde.ground(k, z) + y, z)
		sheep[i].rotation.y = - PI / 2 if false else PI / 2
		(sheep[i].material_override as ShaderMaterial).set_shader_parameter("pose", Vector4(t * 5.0 + i, 1, 0, 0))
	cam.fov = 52.0
	cam.position = at + Vector3(-1.75 + sin(t * 0.2) * 0.08, 1.25, 4.9)
	cam.rotation = Vector3(0.1 + sin(t * 0.17) * 0.006, 0, 0)
