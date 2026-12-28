class_name Lids
extends ColorRect


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	var m: = ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = "shader_type canvas_item;\nuniform float shut = 0.0;\nvoid fragment() {\n\tvec2 q = (UV - 0.5) * vec2(1.778, 1.0);\n\tfloat open = (1.0 - shut) * 1.25;\n\tfloat edge = open * (1.0 - q.x * q.x * 0.55) - abs(q.y + 0.04);\n\tvec3 lid = mix(vec3(0.98, 0.86, 0.60), vec3(0.16, 0.10, 0.30), smoothstep(-0.02, -0.05, edge));\n\tlid = mix(lid, vec3(0.09, 0.055, 0.17), smoothstep(-0.03, -0.35, edge));\n\tCOLOR = vec4(lid, step(edge, 0.0) * step(0.001, shut));\n}"









	material = m


var dozing: Tween



func doze(middle: Callable) -> void:
	dozing = create_tween().set_ignore_time_scale(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	dozing.tween_interval(0.55)
	for k: Array in [[0.0, 0.45, 0.6], [0.45, 0.18, 0.4], [0.18, 0.7, 0.65], [0.7, 0.46, 0.3], [0.46, 1.0, 0.6]]:
		dozing.tween_method(set_shut, k[0], k[1], k[2])
	dozing.tween_callback(middle)
	dozing.tween_interval(0.25)
	dozing.tween_method(set_shut, 1.0, 0.0, 0.7).set_trans(Tween.TRANS_CUBIC)


func set_shut(x: float) -> void:
	(material as ShaderMaterial).set_shader_parameter("shut", x)



func blink(middle: Callable, opening: Callable) -> void:
	var tw: Tween = create_tween()
	tw.tween_method(set_shut, 0.0, 1.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	await get_tree().process_frame
	await get_tree().process_frame
	middle.call()
	var from: int = Time.get_ticks_msec()
	var good: int = 0
	while good < 3 and Time.get_ticks_msec() - from < 1500:
		await get_tree().process_frame
		good = good + 1 if get_process_delta_time() < 0.035 else 0
	opening.call()
	create_tween().tween_method(set_shut, 1.0, 0.0, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
