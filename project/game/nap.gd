class_name Nap
extends Node3D


const FLOP: float = 0.34

const LIES: Dictionary = {"goose": 0.0, "knight": 0.0, "frog": PI, "nan": 1.3, "raccoon": -1.3, "fish": 0.0, "sloth": 1.3, "mole": PI, "octo": 0.0, "bill": 0.0, "bruno": 0.0, "toot": 0.0, "ben": -1.3, "shep": PI, "wick": 0.0, "tuck": PI}
var t: float = 0.0
var _out: float = 1.0
var _roll: float = 0.0
var _pillow: MeshInstance3D
var _quilt: MeshInstance3D
var _cap: MeshInstance3D
var _zeds: Array[MeshInstance3D] = []


func _init(id: String) -> void:
	_roll = LIES.get(id, 0.0)
	visible = false


func _things() -> void:
	_pillow = Oddments._own("bigpillow")
	_quilt = Oddments._own("i_starquilt")
	_cap = Oddments._own("i_nightcap")
	for n: Node in [_pillow, _quilt, _cap]:
		add_child(n)
	for k: int in 2:
		_zeds.append(World.single("zed", 0.0))
		add_child(_zeds[k])



func show_(on: bool, delta: float, body: MeshInstance3D, puppet: Puppet, yaw: float, big: float) -> bool:
	if on and _out >= 1.0:
		t = 0.0
		puppet.kick(4.0)
	_out = move_toward(_out, 0.0 if on else 1.0, delta * (20.0 if on else 7.0))
	if _out >= 1.0:
		visible = false
		return false
	if _pillow == null:
		_things()
	visible = true
	var was: float = t
	t += delta
	if was < FLOP and t >= FLOP:
		puppet.kick(-7.0)
	var up: float = 1.0 - _out * _out * (3.0 - 2.0 * _out)
	var fly: float = clampf(t / FLOP, 0.0, 1.0)
	var lie: float = up * fly * fly
	var after: float = maxf(0.0, t - FLOP)
	var bounce: float = absf(sin(after * 13.0)) * maxf(0.0, 1.0 - after * 2.4) * 0.22
	var snore: float = sin(after * 2.6)
	var box: AABB = body.mesh.get_aabb()
	var tall: float = box.end.y * big
	var deep: float = minf(0.5, (box.size.z if absf(_roll) < 0.5 or absf(_roll) > 3.0 else box.size.x) * 0.5) * big
	var puff: float = 1.0 + 0.09 * snore * clampf(after * 2.0, 0.0, 1.0)
	body.basis = body.basis * Basis(Vector3.RIGHT, - PI * 0.5 * lie) * Basis(Vector3.UP, _roll * lie) * Basis.from_scale(Vector3(lerpf(1.0, puff, lie), 1.0, lerpf(1.0, puff, lie)))
	body.position.y += (deep * 0.92 + bounce) * lie + sin(fly * PI) * 0.75 * up
	basis = Basis(Vector3.UP, yaw)
	var pop: float = up * clampf((t - 0.1) / 0.18, 0.0, 1.0)
	_pillow.position = Vector3(0, -0.02, - tall * 0.86)
	_pillow.scale = Vector3(1.0, 1.0 - 0.5 * clampf(bounce * 4.0, 0.0, 1.0), 1.0) * maxf(0.01, pop * (1.0 + 0.25 * sin(pop * PI))) * maxf(0.9, big)
	var cover: float = up * smoothstep(FLOP, FLOP + 0.22, t)
	_quilt.visible = cover > 0.01
	_quilt.basis = Basis(Vector3.UP, 0.12) * Basis(Vector3.RIGHT, - PI * 0.5) * Basis.from_scale(Vector3(1.5, 1.05, 3.6) * maxf(0.01, cover) * big)
	_quilt.position = Vector3(0.05, deep * 1.3 + 0.16 * snore * deep + (1.0 - cover) * 1.6, - tall * 0.3)
	_cap.visible = pop > 0.2
	_cap.basis = Basis(Vector3.RIGHT, - PI * 0.5 + 0.22 + 0.1 * snore) * Basis.from_scale(Vector3.ONE * 1.25 * maxf(0.01, pop) * big)
	_cap.position = Vector3(0, deep * 1.05 + bounce, - tall * 0.93)
	for k: int in _zeds.size():
		var c: float = fmod(after * 0.42 + k * 0.5, 1.0)
		_zeds[k].visible = after > 0.4 and on
		_zeds[k].position = Vector3(sin(c * 6.0) * 0.35, 1.0 + c * 2.0, - tall * 0.8)
		_zeds[k].scale = Vector3.ONE * maxf(0.01, sin(c * PI)) * (0.8 + c * 0.7)
		_zeds[k].rotation.y = (get_viewport().get_camera_3d().rotation.y if is_inside_tree() and get_viewport().get_camera_3d() != null else 0.0) - yaw
	return true
