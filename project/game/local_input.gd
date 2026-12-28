class_name LocalInput
extends Node


static var on_pad: bool = false
static var gun: bool = false

var yaw: float = 0.0
var pitch: float = -0.28
var blocked: bool = false
var bot: Bot = null
var _taps: Dictionary = {}
var _trigger: Dictionary = {}


static func name_of(action: String) -> String:
	if on_pad and action == "fire":
		return "RT"
	return Options.pad_name(Options.pads[action]) if on_pad and Options.pads.has(action) else Options.key_name(Options.keys[action])


func _down(a: String) -> bool:
	var k: int = Options.keys[a]
	if k < 0 and Input.is_mouse_button_pressed(- k) or k > 0 and Input.is_physical_key_pressed(k):
		return true
	if a == "fire":
		return Input.get_connected_joypads().any(func(p: int) -> bool: return Input.get_joy_axis(p, JOY_AXIS_TRIGGER_RIGHT) > 0.4)
	if not Options.pads.has(a):
		return false
	for p: int in Input.get_connected_joypads():
		if Input.is_joy_button_pressed(p, Options.pads[a]) or a == "skill" and not gun and Input.get_joy_axis(p, JOY_AXIS_TRIGGER_RIGHT) > 0.5 or a == "slide" and Input.get_joy_axis(p, JOY_AXIS_TRIGGER_LEFT) > 0.5:
			return true
	return false


func _input(e: InputEvent) -> void:
	if e is InputEventJoypadButton or e is InputEventJoypadMotion and absf((e as InputEventJoypadMotion).axis_value) > 0.4:
		on_pad = true
	elif e is InputEventKey or e is InputEventMouseButton or e is InputEventMouseMotion and (e as InputEventMouseMotion).relative.length() > 3.0:
		on_pad = false
	if blocked:
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var s: float = lerpf(0.0006, 0.006, float(Options.get_value("look")))
		_turn((e as InputEventMouseMotion).relative * s)


func _turn(v: Vector2) -> void:
	yaw = wrapf(yaw - v.x, - PI, PI)
	pitch = clampf(pitch - v.y * (-1.0 if Options.get_value("invert") else 1.0), -1.25, 1.25)


func _process(delta: float) -> void:
	if blocked:
		return
	var look: = Vector2.ZERO
	for p: int in Input.get_connected_joypads():
		var v: = Vector2(Input.get_joy_axis(p, JOY_AXIS_RIGHT_X), Input.get_joy_axis(p, JOY_AXIS_RIGHT_Y))
		if v.length() > 0.15:
			look += v * v.length()
	_turn(look * delta * lerpf(1.2, 5.5, float(Options.get_value("pad_look"))) * Vector2(1.0, 0.7))
	for a: String in ["jump", "skill", "skill2", "gadget", "smash", "use"]:
		var d: bool = _down(a)
		if d and not _trigger.get(a, false):
			_taps[a] = true
		_trigger[a] = d


func sample(run: Run) -> Dictionary:
	if bot != null:
		return bot.think(run, self)
	var m: = Vector2(float(_down("right")) - float(_down("left")), float(_down("down")) - float(_down("up")))
	for p: int in Input.get_connected_joypads():
		var v: = Vector2(Input.get_joy_axis(p, JOY_AXIS_LEFT_X), Input.get_joy_axis(p, JOY_AXIS_LEFT_Y))
		if v.length() > 0.2:
			m += v
	gun = run.quirk.gun
	var out: Dictionary = {"fire": gun and _down("fire"), "move": m.limit_length(1.0), "yaw": yaw, "pitch": pitch, "jump": _down("jump"), "slide": _down("slide"), "jump_now": _taps.has("jump"), "skill_now": _taps.has("skill"), "skill2_now": _taps.has("skill2"), "gadget_now": _taps.has("gadget"), "smash_now": _taps.has("smash"), "use_now": _taps.has("use")}
	_taps.clear()
	return out


func clear() -> void:
	_taps.clear()
	for a: String in ["jump", "skill", "skill2", "gadget", "smash", "use"]:
		_trigger[a] = true
