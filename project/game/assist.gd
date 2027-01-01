extends RefCounted
# Dream helper (X-3): an opt-in assist that grows a little each time a night ends early (Hades God Mode).
# Solo plain nights only: co-op, the daily and Strange Nights always play without it.
# Load it with preload("res://game/assist.gd"); build_dev.sh does not rebuild the global class list.


const LESS: float = 0.15
const GROW: float = 0.02
const MOST: float = 0.4
const LOSSES_MAX: int = 13
const BOSS: PackedFloat32Array = [1.0, 0.75]
const OFFER_AFTER: int = 3
const DEFAULTS: Dictionary = {"helper": false, "helper_moon": true, "helper_boss": 0}
const ROWS: Array = [
	["helper", "Dream helper", ["Off", "On"]],
	["helper_moon", "Moon catches cost health", ["On", "Off"]],
	["helper_boss", "Boss health", ["100%", "75%"]],
]
const LINE: String = "You take %d%% less damage. It grows a little each time a night ends early. Helped nights don't count for the Sleepless ladder or the daily record."
const OFFER: String = "Boss 1 is tough. Want the Dream helper? You can change it any time in Settings"
const OFFER_BUTTON: String = "Turn it on"

static var losses: int = 0
static var eased: int = 0
static var _offered: int = 0
static var _lab: Dictionary = {}
static var _read: bool = false



static func _lab_args() -> void:
	if _read:
		return
	_read = true
	var a: PackedStringArray = OS.get_cmdline_user_args()
	if a.has("--assist"):
		_lab["helper"] = true
		_lab["losses"] = 0
	var i: int = a.find("--assist-losses")
	if i >= 0 and i + 1 < a.size():
		_lab["helper"] = true
		_lab["losses"] = clampi(int(a[i + 1]), 0, LOSSES_MAX)
	if a.has("--assist-boss"):
		_lab["helper_boss"] = 1
	if a.has("--assist-moon-off"):
		_lab["helper_moon"] = false
	if not _lab.is_empty():
		print("ASSIST lab %s" % JSON.stringify(_lab))


static func opt(k: String) -> Variant:
	_lab_args()
	if _lab.has(k):
		return _lab[k]
	var v: Variant = Options.values.get(k, DEFAULTS[k])
	return v if typeof(v) == typeof(DEFAULTS[k]) else DEFAULTS[k]


static func lab() -> bool:
	_lab_args()
	return not _lab.is_empty()



static func plain(run: Run) -> bool:
	if run == null or run.co != null or not run.night.day.is_empty():
		return false
	var s: Variant = run.night.get("strange")
	return s == null or str(s).is_empty()


static func _used(run: Run) -> void:
	if "helped" in run and not bool(run.get("helped")):
		run.set("helped", true)


static func _losses() -> int:
	return int(_lab["losses"]) if _lab.has("losses") else losses


static func less() -> float:
	return minf(MOST, LESS + GROW * float(_losses()))



static func taken_mul(run: Run) -> float:
	if not bool(opt("helper")) or not plain(run):
		return 1.0
	_used(run)
	eased += 1
	if eased == 1 and lab():
		print("ASSIST eased first hit x%.2f at t=%.1f" % [1.0 - less(), run.time])
	return 1.0 - less()


static func moon_hurts(run: Run) -> bool:
	if bool(opt("helper_moon")) or not plain(run):
		return true
	_used(run)
	return false


static func boss_hp_mul(run: Run) -> float:
	if not plain(run):
		return 1.0
	var m: float = BOSS[clampi(int(opt("helper_boss")), 0, BOSS.size() - 1)]
	if m < 1.0:
		_used(run)
	return m


static func helped(run: Run, progress: Progress = null) -> bool:
	if progress != null:
		sync(progress)
	eased = 0
	return plain(run) and (bool(opt("helper")) or not bool(opt("helper_moon")) or int(opt("helper_boss")) != 0)


static func counts(run: Run) -> bool:
	return not ("helped" in run and bool(run.get("helped")))



static func _int(progress: Progress, k: String) -> int:
	var v: Variant = progress.get(k)
	return int(v) if v != null else 0


static func _put(progress: Progress, k: String, n: int) -> void:
	if k in progress:
		progress.set(k, n)


static func sync(progress: Progress) -> void:
	losses = clampi(_int(progress, "helper_losses"), 0, LOSSES_MAX)


static func ended(run: Run, progress: Progress) -> void:
	if run == null or progress == null or not plain(run):
		return
	sync(progress)
	if run.boss_kills > 0:
		_put(progress, "early_losses", 0)
		return
	_put(progress, "early_losses", _int(progress, "early_losses") + 1)
	if bool(opt("helper")):
		losses = mini(losses + 1, LOSSES_MAX)
		_put(progress, "helper_losses", losses)



static func offer(run: Run, progress: Progress) -> bool:
	if _offered != 0:
		return run != null and _offered == run.get_instance_id() and not bool(opt("helper"))
	if bool(opt("helper")) or not plain(run) or run.boss_kills > 0 or progress == null or _int(progress, "early_losses") < OFFER_AFTER:
		return false
	_offered = run.get_instance_id()
	return true


static func turn_on() -> void:
	Options.set_value("helper", true)



static func pick(k: String) -> int:
	match k:
		"helper": return int(bool(Options.values.get(k, false)))
		"helper_moon": return 0 if bool(Options.values.get(k, true)) else 1
		"helper_boss": return clampi(int(Options.values.get(k, 0)), 0, BOSS.size() - 1)
	return 0


static func choose(k: String, i: int) -> void:
	match k:
		"helper": Options.set_value(k, i == 1)
		"helper_moon": Options.set_value(k, i == 0)
		"helper_boss": Options.set_value(k, clampi(i, 0, BOSS.size() - 1))


static func line(progress: Progress = null) -> String:
	if progress != null:
		sync(progress)
	var words: String = LINE % roundi(less() * 100.0)
	return words if bool(opt("helper")) else "When on: " + words.left(1).to_lower() + words.substr(1)
