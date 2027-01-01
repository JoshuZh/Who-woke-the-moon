class_name Options
extends RefCounted


const PATH: String = "user://settings.cfg"
const DEFAULTS: Dictionary = {"master": 0.8, "music": 0.55, "sfx": 0.8, "weapons": 0.8, "fullscreen": true, "vsync": true, "shadows": true, "grass": true, "pixels": 1, "fov": 0.5,
	"shake": 1.0, "rumble": true, "numbers": true, "look": 0.5, "pad_look": 0.5, "invert": false, "autohop": true, "lines": true, "shots": 0.8, "thin": true, "auto": true, "looks": -1, "smooth": true, "light": false, "marks": 0, "speed": 0, "words": 0, "dots": true, "calm": false, "name": "", "address": "", "ring": true, "helper": false, "helper_moon": true, "helper_boss": 0,
	"cvd": 0, "numsize": 1, "numfew": false, "hud_size": 1, "simple": false, "corner": 0, "rim": true,
	"hitstop": true, "motion": 1.0, "bossturn": true, "follow": 0, "follow_set": false,
	"rumble_power": 0.7, "pad_words": 0, "dead": 0.33, "pad_look_y": 0.5, "swap": false, "fps": 0, "fps_show": false, "scale": 0, "mute_away": false}
const ACTIONS: PackedStringArray = ["up", "down", "left", "right", "jump", "slide", "smash", "skill", "skill2", "gadget", "use", "sheet", "ping", "fire"]
const ACTION_NAMES: PackedStringArray = ["Forward", "Back", "Left", "Right", "Jump", "Slide", "Smash down", "First skill", "Second skill", "Use your gadget", "Open, ring, wake", "See what you have", "Point it out (with friends)", "Shoot (Bill)"]

const KEYS: Dictionary = {"up": KEY_W, "down": KEY_S, "left": KEY_A, "right": KEY_D, "jump": KEY_SPACE, "slide": KEY_SHIFT, "smash": KEY_CTRL, "skill": - MOUSE_BUTTON_RIGHT, "skill2": KEY_Q, "gadget": KEY_F, "use": KEY_E, "sheet": KEY_TAB, "ping": - MOUSE_BUTTON_MIDDLE, "fire": - MOUSE_BUTTON_LEFT}
const TRIG_L: int = 1000
const TRIG_R: int = 1001
const PADS: Dictionary = {"jump": JOY_BUTTON_A, "slide": TRIG_L, "smash": JOY_BUTTON_B, "skill": JOY_BUTTON_RIGHT_SHOULDER, "skill2": JOY_BUTTON_LEFT_SHOULDER, "gadget": JOY_BUTTON_Y, "use": JOY_BUTTON_X, "sheet": JOY_BUTTON_BACK, "ping": JOY_BUTTON_DPAD_UP}
const PAD_WORDS: Dictionary = {
	"xbox": {JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB", TRIG_L: "LT", TRIG_R: "RT",
		JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3", JOY_BUTTON_BACK: "View", JOY_BUTTON_START: "Menu"},
	"ps": {JOY_BUTTON_A: "Cross", JOY_BUTTON_B: "Circle", JOY_BUTTON_X: "Square", JOY_BUTTON_Y: "Triangle", JOY_BUTTON_LEFT_SHOULDER: "L1", JOY_BUTTON_RIGHT_SHOULDER: "R1", TRIG_L: "L2", TRIG_R: "R2",
		JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3", JOY_BUTTON_BACK: "Create", JOY_BUTTON_START: "Options"},
	"deck": {JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_LEFT_SHOULDER: "L1", JOY_BUTTON_RIGHT_SHOULDER: "R1", TRIG_L: "L2", TRIG_R: "R2",
		JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3", JOY_BUTTON_BACK: "View", JOY_BUTTON_START: "Menu"},
	"nin": {JOY_BUTTON_A: "B", JOY_BUTTON_B: "A", JOY_BUTTON_X: "Y", JOY_BUTTON_Y: "X", JOY_BUTTON_LEFT_SHOULDER: "L", JOY_BUTTON_RIGHT_SHOULDER: "R", TRIG_L: "ZL", TRIG_R: "ZR",
		JOY_BUTTON_LEFT_STICK: "L stick", JOY_BUTTON_RIGHT_STICK: "R stick", JOY_BUTTON_BACK: "Minus", JOY_BUTTON_START: "Plus"},
}
const PAD_MORE: Dictionary = {JOY_BUTTON_DPAD_UP: "D-pad up", JOY_BUTTON_DPAD_DOWN: "D-pad down", JOY_BUTTON_DPAD_LEFT: "D-pad left", JOY_BUTTON_DPAD_RIGHT: "D-pad right"}
const PAD_WORD_NAMES: PackedStringArray = ["Auto", "Xbox", "PlayStation", "Steam Deck", "Nintendo"]
const FPS: PackedInt32Array = [0, 30, 40, 60, 90, 120, 144]
const FPS_NAMES: PackedStringArray = ["Off", "30", "40", "60", "90", "120", "144"]
const SCALES: PackedFloat32Array = [1.0, 0.85, 0.7, 0.5]
const SCALE_NAMES: PackedStringArray = ["100%", "85%", "70%", "50%"]


const MARKS: Array[Color] = [Color.WHITE, Color("ff2436"), Color("ffe600"), Color("2f8cff"), Color("ffffff")]
const MARK_NAMES: PackedStringArray = ["Several reds", "One red", "Yellow", "Blue", "White"]
const CVD_NAMES: PackedStringArray = ["Off", "Red-green help", "Blue-yellow help"]
const DANGER: Color = Color(1.0, 0.25, 0.10)
const SAFE: Color = Color(0.25, 0.95, 0.80)
const SAFE_CVD: Color = Color(0.30, 0.70, 1.0)
const CAUTION: Color = Color(1.0, 0.72, 0.16)
const NUM_SIZES: PackedFloat32Array = [0.85, 1.0, 1.3]
const NUM_NAMES: PackedStringArray = ["Small", "Big", "Huge"]
const HUD_SIZES: PackedFloat32Array = [0.85, 1.0, 1.15]
const HUD_NAMES: PackedStringArray = ["Small", "Normal", "Big"]
const CORNER_NAMES: PackedStringArray = ["None", "Top left", "Top right", "Bottom left", "Bottom right"]


static func safe_col() -> Color:
	var m: int = int(values["marks"])
	var v: int = int(values["cvd"])
	return Color(1, 1, 1) if v == 2 else SAFE_CVD if v == 1 or m in [2, 4] else SAFE


static func safe_ui() -> Color:
	return Color("8fd8ff") if int(values["cvd"]) > 0 else Color("9ff0c0")


const SPEEDS: PackedFloat32Array = [1.0, 0.85, 0.7, 1.15]
const SPEED_NAMES: PackedStringArray = ["Normal", "Slower", "Slowest", "Faster"]
const WORDS: PackedFloat32Array = [1.0, 1.15, 1.3, 1.5]
const WORD_NAMES: PackedStringArray = ["Normal", "Large", "Very large", "Huge"]

static var values: Dictionary = DEFAULTS.duplicate()
static var keys: Dictionary = KEYS.duplicate()
static var pads: Dictionary = PADS.duplicate()
static var saving: bool = true
static var _sync: int = -1



const LOOKS: Array[Dictionary] = [
	{"pixels": 2, "smooth": false, "shadows": false, "grass": false, "light": true},
	{"pixels": 1, "smooth": false, "shadows": true, "grass": true, "light": true},
	{"pixels": 1, "smooth": true, "shadows": true, "grass": true, "light": false},
	{"pixels": 1, "smooth": false, "shadows": true, "grass": false, "light": true, "auto": true},
]
const LOOK_NAMES: PackedStringArray = ["Low", "Medium", "High", "Handheld"]


static func looks(n: int) -> void:
	values["looks"] = n
	values.merge(LOOKS[n], true)
	save()



static func looks_now() -> int:
	return LOOKS.find_custom(func(l: Dictionary) -> bool: return l.keys().all(func(k: String) -> bool: return values[k] == l[k]))



static func guess(chip: String, cores: int) -> int:
	var c: String = chip.to_lower()
	for w: String in ["llvmpipe", "softpipe", "swiftshader", "basic render", "gdi generic", "hd graphics", "gma", "svga", "virtualbox", "mali", "adreno", "gt 7", "gt 6", "geforce 2", "geforce 3", "geforce 4", "radeon r2", "radeon r3", "radeon r4", "radeon r5", "radeon hd"]:
		if c.contains(w):
			return 0
	for w: String in ["iris", "intel(r) graphics", "intel graphics", "arc(tm) graphics", "radeon(tm) graphics", "radeon graphics", "vega", "mx1", "mx2", "mx3", "mx4", "gtx 6", "gtx 7", "gtx 9", "gtx 1050", "rx 5", "van gogh", "vangogh", "0932", "sephiroth", "custom gpu 0405"]:
		if c.contains(w) and not c.contains("rx 5700") and not c.contains("rx 5600") and not c.contains("rx 5500"):
			return 1
	return 1 if cores <= 4 else 2


static func get_value(k: String) -> Variant:
	return values[k]


static func set_value(k: String, v: Variant) -> void:
	values[k] = v
	if k == "follow":
		values["follow_set"] = true
	save()


static var _dirty: bool = false
static var _pad_looked: bool = false


static func set_later(k: String, v: Variant) -> void:
	values[k] = v
	_dirty = true


static func flush() -> void:
	if _dirty:
		save()


const FORMAT: int = 3


static func load_all() -> void:
	var c: = ConfigFile.new()
	if Progress.take(c, PATH) >= Progress.NONE:
		first_look()
		first_launch()
		return
	for k: String in DEFAULTS:
		var v: Variant = c.get_value("settings", k, DEFAULTS[k])
		values[k] = v if typeof(v) == typeof(DEFAULTS[k]) else DEFAULTS[k]
	if c.has_section_key("settings", "follow") and not c.has_section_key("settings", "follow_set"):
		values["follow_set"] = true
	var look: Variant = c.get_value("settings", "look", 1)
	var fmt: int = int(c.get_value("settings", "format", 2 if typeof(look) == TYPE_INT and int(look) >= 2 or typeof(look) == TYPE_FLOAT else 1))
	if int(values["looks"]) < 0:
		first_look()
	for k: String in KEYS:
		keys[k] = int(c.get_value("keys", k, KEYS[k]))
	for k: String in PADS:
		pads[k] = int(c.get_value("pads", k, PADS[k]))
	if fmt < FORMAT:
		migrate(fmt)
		save()


static func migrate(fmt: int) -> void:
	const PADS_36: Dictionary = {"jump": JOY_BUTTON_A, "slide": JOY_BUTTON_B, "smash": JOY_BUTTON_Y, "skill": JOY_BUTTON_RIGHT_SHOULDER, "skill2": JOY_BUTTON_LEFT_SHOULDER, "gadget": JOY_BUTTON_RIGHT_STICK, "use": JOY_BUTTON_X, "sheet": JOY_BUTTON_BACK}
	if fmt < 2:
		values["pixels"] = DEFAULTS["pixels"]
	if fmt < 3:
		values["dots"] = true
		if values.has("motion"):
			values["motion"] = clampf(float(values["shake"]), 0.0, 1.0)
		if PADS_36.keys().all(func(k: String) -> bool: return int(pads.get(k, -1)) == int(PADS_36[k])):
			pads = PADS.duplicate()



static func first_look() -> void:
	if DisplayServer.get_name() != "headless":
		var n: int = guess(RenderingServer.get_video_adapter_name(), OS.get_processor_count())
		if n < 2:
			looks(n)
		values["looks"] = n


static func first_launch() -> void:
	if DisplayServer.get_name() == "headless":
		return
	values["fullscreen"] = true
	var deck: bool = SteamLink.on_deck()
	if deck or DisplayServer.screen_get_size().y <= 800:
		values["words"] = maxi(1, int(values["words"]))
	if deck:
		looks(3)
		values["hud_size"] = 2
	save()


static func save() -> void:
	if not saving:
		return
	_dirty = false
	var c: = ConfigFile.new()
	for k: String in values:
		c.set_value("settings", k, values[k])
	c.set_value("settings", "format", FORMAT)
	for k: String in keys:
		c.set_value("keys", k, keys[k])
	for k: String in pads:
		c.set_value("pads", k, pads[k])
	Progress.put(c, PATH)


static func reset_bindings() -> void:
	keys = KEYS.duplicate()
	pads = PADS.duplicate()
	save()



static func bind(table: Dictionary, action: String, code: int) -> void:
	for k: String in table:
		if table[k] == code:
			table[k] = table[action]
	table[action] = code
	save()


static func key_name(code: int) -> String:
	if code < 0:
		return {MOUSE_BUTTON_LEFT: "Left click", MOUSE_BUTTON_RIGHT: "Right click", MOUSE_BUTTON_MIDDLE: "Middle click"}.get(- code, "Mouse %d" % - code)
	return OS.get_keycode_string(DisplayServer.keyboard_get_keycode_from_physical(code) if DisplayServer.get_name() != "headless" else code)


static func pad_name(code: int) -> String:
	var words: Dictionary = PAD_WORDS.get(LocalInput.family, PAD_WORDS["xbox"])
	return str(words.get(code, PAD_MORE.get(code, "Button %d" % code)))



static func _mix(bus: String) -> void:
	var i: int = AudioServer.get_bus_index(bus)
	if bus == "Sfx":
		var cut: = AudioEffectHighPassFilter.new()
		cut.cutoff_hz = 60.0
		cut.resonance = 0.4
		cut.db = AudioEffectFilter.FILTER_12DB
		AudioServer.add_bus_effect(i, cut)
		var shelf: = AudioEffectLowShelfFilter.new()
		shelf.cutoff_hz = 240.0
		shelf.gain = 0.8
		shelf.resonance = 0.4
		AudioServer.add_bus_effect(i, shelf)
		var hold: = AudioEffectCompressor.new()
		hold.threshold = -20.0
		hold.ratio = 4.0
		hold.attack_us = 4000.0
		hold.release_ms = 160.0
		hold.gain = 1.5
		AudioServer.add_bus_effect(i, hold)
	elif bus == "Hits":
		var fist: = AudioEffectCompressor.new()
		fist.threshold = -14.0
		fist.ratio = 3.0
		fist.attack_us = 9000.0
		fist.release_ms = 90.0
		fist.gain = 2.5
		AudioServer.add_bus_effect(i, fist)
	elif bus == "Music":
		var dip: = AudioEffectCompressor.new()
		dip.sidechain = "Hits"
		dip.threshold = -26.0
		dip.ratio = 3.0
		dip.attack_us = 2000.0
		dip.release_ms = 170.0
		AudioServer.add_bus_effect(i, dip)
		var low: = AudioEffectLowShelfFilter.new()
		low.cutoff_hz = 130.0
		low.gain = 0.75
		low.resonance = 0.4
		AudioServer.add_bus_effect(i, low)
		var step: = AudioEffectCompressor.new()
		step.sidechain = "Sfx"
		step.threshold = -22.0
		step.ratio = 2.0
		step.attack_us = 15000.0
		step.release_ms = 350.0
		AudioServer.add_bus_effect(i, step)
		var top: = AudioEffectHardLimiter.new()
		top.ceiling_db = -1.0
		top.release = 0.12
		AudioServer.add_bus_effect(0, top)



const BUSES: Dictionary = {"Hits": "Master", "Music": "Master", "Sfx": "Master", "Weapons": "Sfx", "SfxL": "Sfx", "SfxR": "Sfx", "WeaponsL": "Weapons", "WeaponsR": "Weapons"}

static func apply(tree: SceneTree) -> void:
	for bus: String in BUSES:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for bus: String in BUSES:
		var k: int = AudioServer.get_bus_index(bus)
		if AudioServer.get_bus_send(k) != BUSES[bus] or AudioServer.get_bus_effect_count(k) == 0 and bus != "Weapons":
			AudioServer.set_bus_send(k, BUSES[bus])
			if bus.right(1) in ["L", "R"]:
				var side: = AudioEffectPanner.new()
				side.pan = 0.55 if bus.ends_with("R") else -0.55
				AudioServer.add_bus_effect(k, side)
			_mix(bus)
	for pair: Array in [["Master", "master"], ["Music", "music"], ["Sfx", "sfx"], ["Weapons", "weapons"], ["Hits", "sfx"]]:
		var i: int = AudioServer.get_bus_index(pair[0])
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(0.0001, float(values[pair[1]]))))
		AudioServer.set_bus_mute(i, float(values[pair[1]]) <= 0.001)
	if not Input.get_connected_joypads().is_empty():
		LocalInput.pick_family(Input.get_connected_joypads()[0])
	if not _pad_looked:
		_pad_looked = true
		if not Input.get_connected_joypads().is_empty() or SteamLink.on_deck():
			LocalInput.on_pad = true
			if Input.get_connected_joypads().is_empty() and int(values["pad_words"]) == 0:
				LocalInput.family = "deck"
			LocalInput.show_pointer()
			if not bool(values.get("follow_set", true)) and int(values["follow"]) == 0:
				values["follow"] = 1
	if DisplayServer.get_name() == "headless":
		return
	tree.root.content_scale_factor = maxf(1.0, tree.root.content_scale_size.x / 1280.0) * WORDS[clampi(int(values["words"]), 0, WORDS.size() - 1)]
	Engine.max_fps = FPS[clampi(int(values["fps"]), 0, FPS.size() - 1)]
	var full: bool = values["fullscreen"]
	var now: DisplayServer.WindowMode = DisplayServer.window_get_mode()
	if full != (now == DisplayServer.WINDOW_MODE_FULLSCREEN):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if full else DisplayServer.WINDOW_MODE_WINDOWED)
		_framed = false
	if not full and not _framed and now != DisplayServer.WINDOW_MODE_MAXIMIZED:
		_framed = true
		into_frame(tree)
	var sync: DisplayServer.VSyncMode = DisplayServer.VSYNC_ENABLED if values["vsync"] else DisplayServer.VSYNC_DISABLED
	if sync != _sync:
		_sync = sync
		DisplayServer.window_set_vsync_mode(sync)
	pixels(tree.root)


static var _framed: bool = false



static func into_frame(tree: SceneTree) -> void:
	var w: Window = tree.root
	w.min_size = Vector2i(640, 360)
	for k: int in 2:
		if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED:
			return
		var free: Rect2i = DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
		var edge: Vector2i = (DisplayServer.window_get_size_with_decorations() - DisplayServer.window_get_size()).clamp(Vector2i.ZERO, Vector2i(80, 120))
		var size: Vector2i = framed(free.size, edge)
		w.size = size
		var top: Vector2i = (DisplayServer.window_get_position() - DisplayServer.window_get_position_with_decorations()).clamp(Vector2i.ZERO, Vector2i(80, 120))
		w.position = free.position + (free.size - size - edge) / 2 + top
		await tree.create_timer(0.25, true, false, true).timeout


static func framed(free: Vector2i, edge: Vector2i) -> Vector2i:
	var room: Vector2 = Vector2(free - edge)
	var wide: float = minf(minf(room.x * 0.98, room.y * 0.96 * 16.0 / 9.0), maxf(1280.0, free.x * 0.75))
	return Vector2i(int(wide), int(wide * 9.0 / 16.0))




static var eased: int = 0
const EASIEST: int = 5
static var _fine: int = 0


static func ease_to(tree: SceneTree, n: int) -> void:
	eased = clampi(n, 0, EASIEST)
	var fine: int = 1024 if eased >= 4 else 2048 if eased >= 1 or values["light"] else 3072
	if fine != _fine:
		_fine = fine
		RenderingServer.directional_shadow_atlas_set_size(fine, true)
	tree.call_group("grass", "set", "visible", bool(values["grass"]) and eased < 3)
	tree.call_group("sun", "set", "shadow_enabled", bool(values["shadows"]))
	tree.call_group("sun", "set", "directional_shadow_max_distance", 26.0 if eased >= 4 else 75.0)
	pixels(tree.root)



static func pixels(w: Window) -> void:
	var lines: float = [99999.0, 540.0, 360.0][clampi(int(values["pixels"]), 0, 2)]
	var cut: float = SCALES[clampi(int(values.get("scale", 0)), 0, SCALES.size() - 1)]
	var mode: Viewport.Scaling3DMode = Viewport.SCALING_3D_MODE_BILINEAR if eased >= 5 or cut < 1.0 and int(values["pixels"]) == 0 else Viewport.SCALING_3D_MODE_NEAREST
	var size: float = clampf(1.0 / maxf(1.0, roundf(w.size.y / (lines * cut))) * (cut if int(values["pixels"]) == 0 else 1.0), 0.1, 1.0) * (0.72 if eased >= 5 else 1.0)
	var smooth: Viewport.MSAA = Viewport.MSAA_DISABLED if int(values["pixels"]) > 1 or not values["smooth"] or eased >= 2 else Viewport.MSAA_2X if int(values["pixels"]) == 1 else Viewport.MSAA_4X
	if w.scaling_3d_mode != mode:
		w.scaling_3d_mode = mode
	if not is_equal_approx(w.scaling_3d_scale, size):
		w.scaling_3d_scale = size
	if w.msaa_3d != smooth:
		w.msaa_3d = smooth
