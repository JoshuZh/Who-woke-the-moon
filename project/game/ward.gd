class_name Ward
extends MeshInstance3D


const SIZE: float = 2.5
const AFTER: float = 1.5
const PUSH: float = 4.2
var on: bool = false
var _big: float = 0.0
var _mat: ShaderMaterial


func _init(c: Color = Color.WHITE) -> void:
	var s: = SphereMesh.new()
	s.radius = 1.0
	s.height = 2.0
	s.radial_segments = 28
	s.rings = 14
	mesh = s
	_mat = paint(c)
	material_override = _mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	position.y = 0.9
	visible = false


static func paint(c: Color) -> ShaderMaterial:
	var m: = ShaderMaterial.new()
	m.shader = preload("res://art/ward.gdshader")
	m.set_shader_parameter("tint", c)
	return m



func show_(up: bool, going: bool, delta: float) -> void:
	on = up
	_big = move_toward(_big, 1.0 if on else 0.0, delta * (4.0 if on else 6.0))
	visible = _big > 0.0
	if visible:
		var k: float = 1.0 - _big
		scale = Vector3.ONE * SIZE * maxf(0.01, 1.0 - k * k * (1.0 - 2.2 * _big))
		_mat.set_shader_parameter("going", 1.0 if going else 0.0)
