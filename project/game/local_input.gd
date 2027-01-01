class_name LocalInput
extends Node


const Glyph = preload("res://ui/glyph.gd")

static var on_pad: bool = false
static var gun: bool = false
static var family: String = "xbox"
static var lab: Variant = null

var yaw: float = 0.0
var pitch: float = -0.28
var blocked: bool = false
var bot: Bot = null
var _taps: Dictionary = {}
var _trigger: Dictionary = {}

static var _pad_at: int = -99999
static var _mouse_at: int = -99999
static var _warped_at: int = -99999
static var _mouse_seen: bool = false
static var _forced: bool = false


static func name_of(action: String) -> String:
	if on_pad and action == "fire":
		return trig_word(true)
	return Options.pad_name(Options.pads[action]) if on_pad and Options.pads.has(action) else Options.key_name(Options.keys[action])


static func trig_word(right: bool) -> String:
	return Options.pad_name(Options.TRIG_R if right else Options.TRIG_L)


static func code_of(action: String) -> int:
	if action == "fire":
		return Options.TRIG_R
	return int(Options.pads.get(action, -1))


static func _trig(p: int, code: int) -> float:
	return Input.get_joy_axis(p, JOY_AXIS_TRIGGER_LEFT if code == Options.TRIG_L else JOY_AXIS_TRIGGER_RIGHT)


func _down(a: String) -> bool:
	var k: int = Options.keys[a]
	if k < 0 and Input.is_mouse_button_pressed(- k) or k > 0 and Input.is_physical_key_pressed(k):
		return true
	if a == "fire":
		return Input.get_connected_joypads().any(func(p: int) -> bool: return Input.get_joy_axis(p, JOY_AXIS_TRIGGER_RIGHT) > 0.4)
	if not Options.pads.has(a):
		return false
	var code: int = Options.pads[a]
	for p: int in Input.get_connected_joypads():
		var on: bool = _trig(p, code) > 0.5 if code >= Options.TRIG_L else Input.is_joy_button_pressed(p, code)
		if on or a == "skill" and not gun and not Options.pads.values().has(Options.TRIG_R) and Input.get_joy_axis(p, JOY_AXIS_TRIGGER_RIGHT) > 0.5 \
				or a == "slide" and not Options.pads.values().has(Options.TRIG_L) and Input.get_joy_axis(p, JOY_AXIS_TRIGGER_LEFT) > 0.5:
			return true
	return false


func _input(e: InputEvent) -> void:
	var now: int = Time.get_ticks_msec()
	if e is InputEventJoypadButton or e is InputEventJoypadMotion and absf((e as InputEventJoypadMotion).axis_value) > 0.4:
		_mouse_seen = false
		if not on_pad:
			on_pad = true
			pick_family(e.device)
			show_pointer()
		_pad_at = now
	elif _forced:
		pass
	elif e is InputEventKey or e is InputEventMouseButton and now - _pad_at > 1500:
		if on_pad:
			on_pad = false
			show_pointer()
	elif e is InputEventMouseMotion and (e as InputEventMouseMotion).relative.length() > 3.0 and now - _warped_at > 150:
		_mouse_at = now
		if Input.get_connected_joypads().is_empty():
			on_pad = false
		if Input.mouse_mode == Input.MOUSE_MODE_HIDDEN:
			_mouse_seen = true
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if blocked:
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var s: float = lerpf(0.0006, 0.006, float(Options.get_value("look")))
		_turn((e as InputEventMouseMotion).relative * s)


static func pick_family(dev: int) -> void:
	var o: int = clampi(int(Options.get_value("pad_words")), 0, 4)
	if o > 0:
		family = ["xbox", "xbox", "ps", "deck", "nin"][o]
		return
	var t: int = SteamLink.pad_type(dev)
	if t in [5, 12, 13]:
		family = "ps"
	elif t in [8, 9, 10]:
		family = "nin"
	elif t == 14:
		family = "deck"
	elif t in [2, 3]:
		family = "xbox"
	else:
		var n: String = Input.get_joy_name(dev).to_lower()
		if ["ps4", "ps5", "ps3", "dualsense", "dualshock", "playstation", "wireless controller", "sony"].any(func(w: String) -> bool: return n.contains(w)):
			family = "ps"
		elif ["nintendo", "pro controller", "joy-con", "switch"].any(func(w: String) -> bool: return n.contains(w)):
			family = "nin"
		elif n.contains("steam deck") or SteamLink.on_deck() and not n.contains("xbox") and not n.contains("x-box"):
			family = "deck"
		else:
			family = "xbox"


static func show_pointer() -> void:
	if DisplayServer.get_name() == "headless" or Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		return
	if on_pad and not _mouse_seen:
		if Input.mouse_mode != Input.MOUSE_MODE_HIDDEN:
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
			var tree: SceneTree = Engine.get_main_loop() as SceneTree
			if tree != null and tree.root != null:
				_warped_at = Time.get_ticks_msec()
				tree.root.warp_mouse(tree.root.get_visible_rect().size - Vector2(2, 2))
	elif Input.mouse_mode == Input.MOUSE_MODE_HIDDEN:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _turn(v: Vector2) -> void:
	yaw = wrapf(yaw - v.x, - PI, PI)
	pitch = clampf(pitch - v.y * (-1.0 if Options.get_value("invert") else 1.0), -1.25, 1.25)


static func dead_zone() -> float:
	return lerpf(0.05, 0.35, clampf(float(Options.get_value("dead")), 0.0, 1.0))


func _stick(p: int, right: bool) -> Vector2:
	if bool(Options.get_value("swap")):
		right = not right
	return Vector2(Input.get_joy_axis(p, JOY_AXIS_RIGHT_X), Input.get_joy_axis(p, JOY_AXIS_RIGHT_Y)) if right else Vector2(Input.get_joy_axis(p, JOY_AXIS_LEFT_X), Input.get_joy_axis(p, JOY_AXIS_LEFT_Y))


static func rescale(v: Vector2, dz: float) -> Vector2:
	var l: float = v.length()
	if l <= dz:
		return Vector2.ZERO
	return v / l * clampf((l - dz) / (0.95 - dz), 0.0, 1.0)


func _process(delta: float) -> void:
	_quiet = blocked
	if blocked and _buzz_until > 0:
		hush_buzz()
	if _overlay != null:
		_tend(delta)
	if blocked:
		return
	var look: = Vector2.ZERO
	var dz: float = dead_zone()
	for p: int in Input.get_connected_joypads():
		var v: Vector2 = rescale(_stick(p, true), dz)
		look += v * v.length()
	_turn(look * delta * lerpf(1.2, 5.5, float(Options.get_value("pad_look"))) * Vector2(1.0, lerpf(0.35, 1.05, float(Options.get_value("pad_look_y")))))
	for a: String in ["jump", "skill", "skill2", "gadget", "smash", "use", "ping"]:
		var d: bool = _down(a)
		if d and not _trigger.get(a, false):
			_taps[a] = true
		_trigger[a] = d


func sample(run: Run) -> Dictionary:
	_look_on = run.moon != null and run.moon.looking()
	if bot != null:
		return bot.think(run, self)
	var m: = Vector2(float(_down("right")) - float(_down("left")), float(_down("down")) - float(_down("up")))
	var dz: float = dead_zone()
	for p: int in Input.get_connected_joypads():
		m += rescale(_stick(p, false), dz)
	gun = run.quirk.gun
	var out: Dictionary = {"fire": gun and _down("fire"), "move": m.limit_length(1.0), "yaw": yaw, "pitch": pitch, "jump": _down("jump"), "slide": _down("slide"), "jump_now": _taps.has("jump"), "skill_now": _taps.has("skill"), "skill2_now": _taps.has("skill2"), "gadget_now": _taps.has("gadget"), "smash_now": _taps.has("smash"), "use_now": _taps.has("use"), "ping_now": _taps.has("ping")}
	_taps.clear()
	return out


func clear() -> void:
	_taps.clear()
	for a: String in ["jump", "skill", "skill2", "gadget", "smash", "use", "ping"]:
		_trigger[a] = true



static var _buzz_until: int = 0
static var _buzz_level: float = 0.0
static var _buzz_last: Dictionary = {}
static var _quiet: bool = false
static var _look_on: bool = false
static var _logging: int = -1
static var _cover: int = 0
static var _on_ms: int = 0
static var _recent: Array[int] = []
static var _recent_routine: Array[int] = []
const ROUTINE: PackedStringArray = ["hurt", "kill", "slam", "near", "fuse", "level", "smash"]
const ROUTINE_PER_S: int = 3
static var _routine_at: Array[int] = []


static func logging() -> bool:
	if _logging < 0:
		_logging = int(OS.get_cmdline_user_args().has("--buzzlog"))
		if _logging == 1:
			lab = {"pulses": 0, "by": {}, "per_min": 0.0, "motor_share": 0.0, "max_per_s": 0, "routine_max_per_s": 0, "look_pulses": 0, "look_other": 0, "look_refused": 0,
				"gap_refused": 0, "weaker_refused": 0, "routine_refused": 0, "page_refused": 0, "hushes": 0, "minutes": 0.0}
	return _logging == 1



static func buzz(weak: float, strong: float, secs: float, gap_ms: int = 0, why: String = "moon") -> void:
	var real: bool = on_pad and DisplayServer.get_name() != "headless"
	if not real and not logging():
		return
	if not bool(Options.get_value("rumble")):
		return
	var k: float = float(Options.get_value("rumble_power"))
	if k <= 0.02:
		return
	var l: Dictionary = lab if lab is Dictionary else {}
	if _quiet:
		l["page_refused"] = int(l.get("page_refused", 0)) + 1
		return
	if _look_on and why != "moon":
		l["look_refused"] = int(l.get("look_refused", 0)) + 1
		return
	var now: int = Sfx.ms()
	if gap_ms > 0 and now - int(_buzz_last.get(why, -99999)) < gap_ms:
		l["gap_refused"] = int(l.get("gap_refused", 0)) + 1
		return
	var lv: float = maxf(weak, strong) * k
	if now < _buzz_until and lv < _buzz_level * 1.5:
		l["weaker_refused"] = int(l.get("weaker_refused", 0)) + 1
		return
	if why in ROUTINE:
		while not _routine_at.is_empty() and now - _routine_at[0] >= 1000:
			_routine_at.pop_front()
		if _routine_at.size() >= ROUTINE_PER_S:
			l["routine_refused"] = int(l.get("routine_refused", 0)) + 1
			return
		_routine_at.append(now)
	_buzz_last[why] = now
	var ms: int = int(secs * 1000.0)
	_buzz_until = now + ms
	_buzz_level = lv
	if real:
		for p: int in Input.get_connected_joypads():
			Input.start_joy_vibration(p, clampf(weak * k, 0.0, 1.0), clampf(strong * k, 0.0, 1.0), secs)
	if lab is Dictionary:
		_count(now, ms, why)


static func _count(now: int, ms: int, why: String) -> void:
	var l: Dictionary = lab
	l["pulses"] = int(l["pulses"]) + 1
	(l["by"] as Dictionary)[why] = int((l["by"] as Dictionary).get(why, 0)) + 1
	if _look_on:
		l["look_pulses"] = int(l["look_pulses"]) + 1
		if why != "moon":
			l["look_other"] = int(l["look_other"]) + 1
	if _cover > now:
		_on_ms -= _cover - now
	_on_ms += ms
	_cover = now + ms
	for q: Array in [[_recent, "max_per_s"], [_recent_routine, "routine_max_per_s"]]:
		if q[1] == "routine_max_per_s" and not why in ROUTINE:
			continue
		var r: Array[int] = q[0]
		r.append(now)
		while not r.is_empty() and now - r[0] >= 1000:
			r.pop_front()
		l[q[1]] = maxi(int(l[q[1]]), r.size())
	var mins: float = maxf(1.0 / 60.0, now / 60000.0)
	l["minutes"] = snappedf(mins, 0.01)
	l["per_min"] = snappedf(float(l["pulses"]) / mins, 0.1)
	l["motor_share"] = snappedf(_on_ms / maxf(1.0, float(now)), 0.001)


const HURT_GAP: int = 600
const HURT_SMALL: float = 0.03


static func hurt_buzz(part: float, down: bool) -> void:
	if down:
		buzz(0.6, 0.9, 0.5, 0, "down")
		return
	if part < HURT_SMALL:
		return
	var f: float = clampf(part * 3.0, 0.0, 1.0)
	buzz(0.2 + 0.5 * f, 0.1 + 0.6 * f, 0.08 + 0.14 * f, HURT_GAP, "hurt")


static func hush_buzz() -> void:
	_buzz_until = 0
	_buzz_level = 0.0
	if lab is Dictionary:
		lab["hushes"] = int(lab["hushes"]) + 1
		var now: int = Sfx.ms()
		if _cover > now:
			_on_ms -= _cover - now
			_cover = now
	if DisplayServer.get_name() == "headless":
		return
	for p: int in Input.get_connected_joypads():
		Input.stop_joy_vibration(p)



var _overlay: Control
var _fps_words: String = ""
var _fps_t: float = 0.0
var _foot: bool = false


func _ready() -> void:
	logging()
	var a: PackedStringArray = OS.get_cmdline_user_args()
	if a.has("--padwords"):
		var i: int = a.find("--padwords")
		family = a[i + 1] if i + 1 < a.size() and a[i + 1] in ["xbox", "ps", "deck", "nin"] else "xbox"
		on_pad = true
		_forced = true
	if DisplayServer.get_name() == "headless":
		return
	var layer: = CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	_overlay = Control.new()
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_overlay)
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.draw.connect(_draw_overlay)
	get_viewport().gui_focus_changed.connect(_focused)
	Input.joy_connection_changed.connect(_joined)


func _joined(dev: int, on: bool) -> void:
	if on and on_pad:
		pick_family(dev)


func _main() -> Node:
	return get_parent() if get_parent() != null and get_parent().get("menus") != null else null


func _tend(delta: float) -> void:
	if on_pad and not _mouse_seen and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE and Time.get_ticks_msec() - _mouse_at > 400:
		show_pointer()
	var m: Node = _main()
	var menus: Control = m.get("menus") if m != null else null
	var page: String = str(menus.get("page")) if menus != null else ""
	if menus != null and page in ["cards", "picks"] and not Input.get_connected_joypads().is_empty() and get_viewport().gui_get_focus_owner() == null:
		var first: Variant = menus.get("_first")
		if first is Control and is_instance_valid(first) and (first as Control).is_visible_in_tree() and (first as Control).focus_mode != Control.FOCUS_NONE:
			(first as Control).grab_focus()
	var foot: bool = on_pad and not page.is_empty() and not page in ["cards", "picks", "begin"]
	_fps_t -= delta
	var hud: Variant = m.get("hud") if m != null else null
	var fps_on: bool = bool(Options.get_value("fps_show")) and hud is CanvasItem and (hud as CanvasItem).visible
	if fps_on and _fps_t <= 0.0:
		_fps_t = 0.5
		_fps_words = "%d fps" % roundi(Engine.get_frames_per_second())
		_overlay.queue_redraw()
	if foot != _foot or not fps_on and not _fps_words.is_empty():
		_foot = foot
		if not fps_on:
			_fps_words = ""
		_overlay.queue_redraw()


func _draw_overlay() -> void:
	var size_: Vector2 = _overlay.size
	if not _fps_words.is_empty():
		var at: Vector2 = Vector2(12.0, 20.0)
		_overlay.draw_string_outline(Kit.bold, at, _fps_words, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, 6, Kit.INK)
		_overlay.draw_string(Kit.bold, at, _fps_words, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Kit.SOFT)
	if _foot:
		Glyph.footer(_overlay, Vector2(size_.x - 28.0, size_.y - 26.0), [[JOY_BUTTON_A, "Choose"], [JOY_BUTTON_B, "Back"]])


func _focused(c: Control) -> void:
	if c is LineEdit and on_pad and SteamLink.on_deck():
		SteamLink.keyboard(c.get_global_rect())
