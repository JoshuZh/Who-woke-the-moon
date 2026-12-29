class_name Warm
extends ColorRect




signal ready_

const WORDS: PackedStringArray = ["Fluffing the pillows", "Counting the sheep", "Hanging up the stars", "Tucking in the hills", "Dimming the moon"]
static var _keep: Array = []
var stand: Node3D
var cam: Camera3D
var _bar: = ColorRect.new()
var _word: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	color = Color("170e2b")
	mouse_filter = MOUSE_FILTER_STOP
	var box: = VBoxContainer.new()
	box.set_anchors_and_offsets_preset(PRESET_CENTER)
	box.grow_horizontal = GROW_DIRECTION_BOTH
	box.grow_vertical = GROW_DIRECTION_BOTH
	add_child(box)
	theme = Kit.theme()
	_word = Kit.text(box, WORDS[0], 34, Kit.PAPER)
	_word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var back: = ColorRect.new()
	back.color = Color("2b2148")
	back.custom_minimum_size = Vector2(320, 10)
	box.add_child(back)
	_bar.color = Kit.GOLD
	_bar.size = Vector2(0, 10)
	back.add_child(_bar)


func _show(k: float) -> void:
	_bar.size.x = 320.0 * k
	_word.text = WORDS[mini(int(k * WORDS.size()), WORDS.size() - 1)]


func go() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var names: PackedStringArray = []
	for f: String in ResourceLoader.list_directory("res://art/models"):
		names.append(f.get_basename())
	var t: int = Time.get_ticks_msec()
	for i: int in names.size():
		World.warm([names[i]])
		World.low(names[i])
		World.low(names[i], true)
		if Time.get_ticks_msec() - t > 25:
			_show(0.4 * i / names.size())
			await get_tree().process_frame
			t = Time.get_ticks_msec()
	for s: Dictionary in Db.STAGES:
		_keep.append(load("res://art/ways/%s.jpg" % s["id"]))
	for i: int in Hud.PAINTS.size():
		var r: = ColorRect.new()
		r.material = Hud.paint(i)
		r.size = Vector2(4, 4)
		r.show_behind_parent = true
		add_child(r)
	var all: Array[Node3D] = _samples()
	for i: int in all.size():
		_show(0.4 + 0.6 * i / all.size())
		stand.add_child(all[i])
		all[i].global_position = cam.global_transform * Vector3(-0.6 + 0.1 * (i % 13), 0.0, -4.0)
		await get_tree().process_frame
	_show(1.0)
	await get_tree().process_frame
	await get_tree().process_frame
	for n: Node3D in all:
		n.queue_free()
	ready_.emit()
	var tw: Tween = create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.35)
	tw.tween_callback(queue_free)



func _samples() -> Array[Node3D]:
	var o: Array[Node3D] = []
	var w: World = stand.get("world")
	var ball: = SphereMesh.new()
	ball.radius = 0.1
	ball.height = 0.2

	var foe: ShaderMaterial = World.skin("sheep").duplicate()
	o.append(_many(World.model("sheep"), foe, GeometryInstance3D.SHADOW_CASTING_SETTING_ON))
	o.append(_many(World.low("sheep", true), foe, GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY))
	var shot: ShaderMaterial = World.skin("star").duplicate()
	shot.shader = preload("res://art/shot.gdshader")
	o.append(_many(World.model("star"), shot))
	for s: Shader in [preload("res://art/glow.gdshader"), preload("res://art/glow_over.gdshader"), preload("res://art/skybeam.gdshader"), preload("res://art/skybeam_over.gdshader")]:
		o.append(_many(ball, _paint(s)))
	var quad: = QuadMesh.new()
	quad.size = Vector2.ONE * 0.2
	for s: Shader in [preload("res://art/bit.gdshader"), preload("res://art/number.gdshader")]:
		var m: ShaderMaterial = _paint(s)
		if s == preload("res://art/number.gdshader"):
			m.set_shader_parameter("digits", preload("res://art/digits.png"))
			m.render_priority = 5
		o.append(_many(quad, m))
	for s: Shader in [preload("res://art/flat.gdshader"), preload("res://art/flat_over.gdshader")]:
		var m: ShaderMaterial = Fx.flat_material(w, 0)
		m.shader = s
		m.set_shader_parameter("one", false)
		o.append(_many(Fx.disc(), m))

	o.append(World.single("chest"))
	var one: MeshInstance3D = World.single("spoon")
	(one.material_override as ShaderMaterial).shader = preload("res://art/shot.gdshader")
	o.append(one)
	for s: Shader in [preload("res://art/halo_mask.gdshader"), preload("res://art/through.gdshader"), preload("res://art/halo_dark.gdshader"), preload("res://art/halo.gdshader")]:
		var m: ShaderMaterial = World.skin("goose").duplicate()
		m.shader = s
		m.set_shader_parameter("one", true)
		o.append(_one(World.model("goose"), m))
	for s: Shader in [preload("res://art/bolt.gdshader"), preload("res://art/torch.gdshader")]:
		o.append(_one(Fx.ribbon(), _paint(s)))
	o.append(_one(Fx.disc(), Fx.flat_material(w, 1)))
	for s: Shader in [preload("res://art/hem.gdshader"), preload("res://art/gaze.gdshader"), preload("res://art/way.gdshader")]:
		o.append(_one(ball, _paint(s)))
	for s: Shader in [preload("res://art/moon.gdshader"), preload("res://art/sun.gdshader")]:
		var mi: MeshInstance3D = _one(ball, _paint(s))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		o.append(mi)
	o.append(_one(ball, Hero.dome_paint()))
	o.append(_one(ball, Ward.paint(Color.WHITE)))
	o.append(Mate.tag("Zz", Color.WHITE))
	for n: Node3D in o:
		if n is GeometryInstance3D and (n as GeometryInstance3D).material_override != null:
			_keep.append((n as GeometryInstance3D).material_override)
	return o


func _paint(s: Shader) -> ShaderMaterial:
	var m: = ShaderMaterial.new()
	m.shader = s
	return m


func _one(mesh: Mesh, m: Material) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.scale = Vector3.ONE * 0.1
	return mi


func _many(mesh: Mesh, m: Material, shadow: int = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF) -> MultiMeshInstance3D:
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D(Basis().scaled(Vector3.ONE * 0.1), Vector3.ZERO))
	mm.set_instance_color(0, Color.WHITE)
	var mi: = MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.cast_shadow = shadow as GeometryInstance3D.ShadowCastingSetting
	return mi
