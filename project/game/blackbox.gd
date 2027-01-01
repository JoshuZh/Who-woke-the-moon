extends Logger
# Error log and "closed suddenly" report (AD-54). Kept small: a 40-line ring under a Mutex, written out from the main thread.
# Never used headless or in lab nights. Load it with preload("res://game/blackbox.gd").


const PATH: String = "user://errors.txt"
const RUNNING: String = "user://running"
const RING: int = 40
const KEEP: int = 200

static var box: Logger = null
static var crashed: bool = false

var _lock: = Mutex.new()
var _ring: PackedStringArray = []
var _at: int = 0
var _new: PackedStringArray = []



func _init() -> void:
	_ring.resize(RING)


func _log_error(function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
	_add("%s %s (%s:%d %s)" % [["ERROR", "WARNING", "SCRIPT ERROR", "SHADER ERROR"][clampi(error_type, 0, 3)], rationale if not rationale.is_empty() else code, file.get_file(), line, function])


func _log_message(message: String, error: bool) -> void:
	if error:
		_add(message.strip_edges())


func _add(s: String) -> void:
	_lock.lock()
	var t: String = Time.get_time_string_from_system() + " " + s.left(300)
	_ring[_at] = t
	_at = (_at + 1) % RING
	if _new.size() < RING:
		_new.append(t)
	_lock.unlock()


func flush() -> void:
	_lock.lock()
	var some: PackedStringArray = _new
	_new = []
	_lock.unlock()
	if some.is_empty():
		return
	var old: PackedStringArray = []
	if FileAccess.file_exists(PATH):
		old = FileAccess.get_file_as_string(PATH).split("\n", false)
	old.append_array(some)
	if old.size() > KEEP:
		old = old.slice(old.size() - KEEP)
	var f: FileAccess = FileAccess.open(PATH, FileAccess.WRITE)
	if f != null:
		f.store_string("\n".join(old) + "\n")



static func start(host: Node) -> void:
	if box != null or DisplayServer.get_name() == "headless":
		return
	box = (load("res://game/blackbox.gd") as GDScript).new()
	OS.add_logger(box)
	crashed = FileAccess.file_exists(RUNNING)
	var f: FileAccess = FileAccess.open(RUNNING, FileAccess.WRITE)
	if f != null:
		f.store_string("%s %d" % [Edition.version(), int(Time.get_unix_time_from_system())])
		f = null
	var t: = Timer.new()
	t.wait_time = 1.0
	t.autostart = true
	t.process_mode = Node.PROCESS_MODE_ALWAYS
	t.timeout.connect(func() -> void: box.call("flush"))
	host.add_child(t)
	host.tree_exiting.connect(stop)
	host.get_window().close_requested.connect(stop)


static func stop() -> void:
	if box != null:
		box.call("flush")
	if FileAccess.file_exists(RUNNING):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RUNNING))


static func report(in_coop: bool) -> String:
	if box != null:
		box.call("flush")
	var lines: PackedStringArray = []
	lines.append("Who Woke the Moon? %s" % Edition.version())
	lines.append("%s %s, %s" % [OS.get_name(), OS.get_version(), RenderingServer.get_video_adapter_name()])
	var o: PackedStringArray = []
	for k: String in ["looks", "pixels", "fps", "words", "calm"]:
		if Options.values.has(k):
			o.append("%s %s" % [k, str(Options.values[k])])
	lines.append("Settings: " + ", ".join(o))
	lines.append("Playing with friends: %s" % ("yes" if in_coop else "no"))
	lines.append("Closed suddenly last time: %s" % ("yes" if crashed else "no"))
	var errs: PackedStringArray = FileAccess.get_file_as_string(PATH).split("\n", false) if FileAccess.file_exists(PATH) else PackedStringArray()
	lines.append("Last errors (%d):" % mini(errs.size(), RING))
	lines.append_array(errs.slice(maxi(0, errs.size() - RING)))
	return "\n".join(lines)


static func copy(in_coop: bool) -> void:
	DisplayServer.clipboard_set(report(in_coop))
