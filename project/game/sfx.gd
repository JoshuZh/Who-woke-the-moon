class_name Sfx
extends Node3D


const SOUNDS: PackedStringArray = ["honk", "swing", "bass", "needle", "lob", "bang", "bubble", "cymbal", "spark", "whoosh", "roll", "steam", "disco", "hit", "crit", "thud", "pop", "hurt", "jump", "land", "slide", "step", "star", "coin", "zed", "heart",
	"level", "card", "evolve", "item", "chest", "gong", "boss", "roar", "slam", "warn", "shoot", "fuse", "gate", "shrine", "boing", "gulp", "die", "win", "click", "hover", "no", "skill", "dare", "splash", "piano", "hum", "choir1", "choir2", "choir3", "choir4", "lullaby",
	"knock", "hit2", "hit3", "crunch", "tick", "reveal0", "reveal1", "reveal2", "reveal3", "levelup", "bossdown", "ready"]
const SONGS: PackedStringArray = ["menu", "downs", "dunes", "bog", "far", "boss", "toybox", "kitchen", "cloud", "drawer", "day", "bath", "attic", "globe", "funfair", "library", "under", "laundry", "garden", "school", "fishbowl", "board", "over"]

static var me: Sfx
var _bank: Dictionary = {}
var _songs: Dictionary = {}
var _song: String = ""
var _busy: int = 0
var _last: Dictionary = {}
const PER_SECOND: float = 3.6
const PURSE: float = 2.6
const VOICES: int = 5
const OTHERS: float = 5.0
const LOUD: PackedStringArray = ["hurt", "warn", "roar", "boss", "gong", "level", "evolve", "chest", "item", "win", "die", "dare", "lullaby", "reveal2", "reveal3", "levelup", "bossdown"]
const GAP: Dictionary = {"fuse": 350, "splash": 300, "bang": 200, "hurt": 140, "slam": 200, "roar": 500, "warn": 400, "whoosh": 200, "boing": 200, "shrine": 300}
const DANGER: PackedStringArray = ["warn", "fuse", "roar", "boss", "gong", "lullaby", "hurt", "slam"]
const POOL: int = 32
const CAP: int = 24
const ROUTINE_CAP: int = 20
const KILL_TAP: int = 90
const LAP_EVERY: int = 11000
var _heat: Dictionary = {}
var _din: float = 0.0
var _din_at: float = 0.0
var _purse: float = PURSE
var _voices: int = 0
var _left: float = 3.0
var _left_at: int = 0
var _hush_tw: Tween
var _wind: AudioStreamPlayer
var _scrape: AudioStreamPlayer
var _pool: Array[AudioStreamPlayer] = []
var _tier: PackedInt32Array = []
var _from: PackedInt64Array = []
var _ends: PackedInt64Array = []
var _bus_of: PackedStringArray = []
var _ducks: Dictionary = {}
var _rng: = RandomNumberGenerator.new()
var _log: bool = false
var _sim: bool = false
var lab: Variant = null
var _mins: Dictionary = {}
var _lab_t: int = 0
static var _fixed: float = -1.0


func _ready() -> void:
	me = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	var a: PackedStringArray = OS.get_cmdline_user_args()
	_log = a.has("--audiolog") or a.has("--buzzlog")
	_sim = _log and DisplayServer.get_name() == "headless"
	if a.has("--audiolog"):
		lab = {"minutes": 0.0, "players": 0, "busy_peak": 0, "danger": 0, "danger_refusals": 0, "danger_gapped": 0, "loud": 0, "full_refusals": 0, "busy_refused": 0, "stolen": 0,
			"weapons_accepted": 0, "weapons_dropped": 0, "weapons_per_s": 0.0, "weapons_max_per_s": 0.0, "hits": 0, "hits_refused": 0,
			"kills": 0, "kill_batches": 0, "kill_batches_per_s": 0.0, "kill_batches_max_per_s": 0.0, "crunches": 0, "thuds": 0, "pops": 0,
			"pickups": 0, "wraps": 0, "laps": 0, "laps_per_min": 0.0, "milestones": 0, "drops": 0, "marks": 0, "friend": 0}
	for i: int in POOL:
		var p: = AudioStreamPlayer.new()
		add_child(p)
		p.finished.connect(_release.bind(i))
		_pool.append(p)
	_tier.resize(POOL)
	_tier.fill(-1)
	_from.resize(POOL)
	_ends.resize(POOL)
	_bus_of.resize(POOL)
	for s: String in SOUNDS:
		_bank[s] = load("res://audio/%s.ogg" % s)
	_wind = _loop("wind")
	_scrape = _loop("scrape")
	for s: String in SONGS:
		var p: = AudioStreamPlayer.new()
		p.stream = load("res://audio/music_%s.ogg" % s)
		(p.stream as AudioStreamOggVorbis).loop = true
		(p.stream as AudioStreamOggVorbis).loop_offset = Tunes.AT[s][0]
		p.bus = "Music"
		p.volume_db = -60.0
		add_child(p)
		_songs[s] = p


func _loop(f: String) -> AudioStreamPlayer:
	var p: = AudioStreamPlayer.new()
	p.stream = load("res://audio/%s.ogg" % f)
	(p.stream as AudioStreamOggVorbis).loop = true
	p.bus = "Sfx"
	p.volume_db = -80.0
	add_child(p)
	return p



func rush(wind: float, scrape: float, delta: float) -> void:
	for l: Array in [[_wind, wind, -13.0], [_scrape, scrape, -15.0]]:
		var p: AudioStreamPlayer = l[0]
		var now: float = move_toward(db_to_linear(p.volume_db), float(l[1]) * db_to_linear(l[2]), delta * 1.2)
		var db: float = linear_to_db(maxf(now, 0.0001))
		if absf(db - p.volume_db) > 0.05:
			p.volume_db = db
		p.pitch_scale = 0.8 + 0.5 * float(l[1])
		if now > 0.001 and not p.playing:
			p.play(randf() * 1.5)
		elif now <= 0.001 and p.playing:
			p.stop()




static func ms() -> int:
	if _fixed < 0.0:
		_fixed = 60.0 if DisplayServer.get_name() == "headless" or OS.get_cmdline_user_args().has("--lab") else 0.0
	if _fixed > 0.0:
		return int(Engine.get_process_frames() * 1000.0 / _fixed)
	return Time.get_ticks_msec()


static func on() -> bool:
	return me != null and (me._log or DisplayServer.get_name() != "headless")


static func play(sound: String, pitch: float = 1.0, db: float = 0.0) -> void:
	if me == null:
		return
	if sound == "whoosh" and pitch == 0.7 and db == -3.0:
		me._runs.erase("star")
	var big: bool = DANGER.has(sound) or LOUD.has(sound)
	if not big and me._busy >= 14:
		me._bump("busy_refused")
		return
	if me._fresh(sound) and me._play(sound, pitch, db):
		me._feel(sound, pitch, db, -1.0)


static func play_at(sound: String, at: Vector3, pitch: float = 1.0, db: float = 0.0) -> void:
	if not on():
		return
	var big: bool = DANGER.has(sound) or LOUD.has(sound)
	if not big and me._busy >= 14:
		me._bump("busy_refused")
		return
	if me._fresh(sound):
		var far: float = me._place(sound, at, pitch, db)
		if far >= 0.0:
			me._feel(sound, pitch, db, far)




static func busy(sound: String, pitch: float = 1.0, db: float = 0.0, at: Vector3 = Vector3.INF) -> void:
	if not on():
		return
	var down: float = me.room(sound, ms() * 0.001)
	if down > -90.0:
		me._voices += 1
		var ok: bool = me._play(sound, pitch, db + down, "Weapons") if at == Vector3.INF else me._place(sound, at, pitch, db + down, "Weapons") >= 0.0
		if ok:
			me._tally("weapons_accepted")
			return
	me._bump("weapons_dropped")




const HITS: PackedStringArray = ["hit", "hit2", "hit3"]
var _turn_of_hit: int = 0
const TAP: int = 125
var _tap_at: int = 0
var _tap_n: int = 0
var _thud_at: int = 0
static func land_hits(n: int) -> void:
	if not on():
		return
	me._tap_n += n
	var now: int = ms()
	if now - me._tap_at < TAP:
		return
	me._tap_at = now
	var big: float = clampf(me._tap_n / 14.0, 0.0, 1.0)
	me._tap_n = 0
	me._turn_of_hit = (me._turn_of_hit + 1 + me._rng.randi() % 2) % HITS.size()
	if me._play("crit" if big > 0.75 else HITS[me._turn_of_hit], lerpf(1.1, 0.84, big) * me._rng.randf_range(0.95, 1.06), lerpf(-9.0, -3.0, big), "Hits"):
		me._bump("hits")
	if big > 0.18 and now - me._thud_at > 270:
		me._thud_at = now
		me._play("thud", me._rng.randf_range(0.9, 1.06), lerpf(-6.0, 0.0, big), "Hits")



var _kill_n: int = 0
var _kill_at: int = 0
var _kill_pos: Vector3 = Vector3.INF
var _streak: int = 0
var _streak_at: int = 0
var _crunch_at: int = 0


static func kill(at: Vector3) -> void:
	if not on():
		return
	me._kill_n += 1
	me._kill_pos = at
	me._bump("kills")


func _flush_kills(now: int) -> void:
	var n: int = _kill_n
	_kill_n = 0
	_kill_at = now
	_streak = _streak + 1 if now - _streak_at < 600 else 0
	_streak_at = now
	_tally("kill_batches")
	var rp: float = _rng.randf_range(0.97, 1.03)
	var rv: float = _rng.randf_range(-1.5, 1.5)
	if n >= 4 and now - _crunch_at > 180:
		_crunch_at = now
		var big: float = clampf((n - 4) / 12.0, 0.0, 1.0)
		if _place("crunch", _kill_pos, lerpf(1.06, 0.86, big) * rp, -4.0 + 2.0 * big + rv, "Hits") >= 0.0:
			_bump("crunches")
		if n >= 10 and _play("thud", _rng.randf_range(0.9, 1.04), -6.0 + 3.0 * big, "Hits"):
			_bump("thuds")
		if n >= 12:
			LocalInput.buzz(0.12 + 0.1 * big, 0.0, 0.04, 2000, "kill")
	if n < 2 and now - _tap_at < 40:
		return
	if _place("pop", _kill_pos, clampf(tuned(mini(_streak, 4), 7) * 0.9, 0.7, 1.7) * rp, -9.0 + rv, "Hits") >= 0.0:
		_bump("pops")


static func milestone(step: int) -> void:
	if not on():
		return
	me._streak = 4
	me._streak_at = ms()
	me._play("star", tuned(mini(step, 10)), -7.0, "Hits")
	me._bump("milestones")
	LocalInput.buzz(0.3, 0.15, 0.1, 0, "milestone")


static func drop(big: bool = true) -> void:
	if not on():
		return
	if not big:
		duck(0.6)
		LocalInput.buzz(0.4, 0.7, 0.3, 0, "break")
		return
	me._bump("drops")
	me._duck("Hits", 30.0, 0.45, 0.4)
	me._duck("Weapons", 30.0, 0.45, 0.4)
	duck(1.6)
	play("bossdown", 1.0, 1.0)
	me._after(0.55, func() -> void:
		play("win", tuned())
		me._play("choir2", tuned(), -8.0))
	for k: int in 6:
		me._after(0.62 + 0.07 * k, func() -> void: me._play("star", tuned(k), -10.0, "Hits"))


func mark_at(p: Vector3, r: float) -> void:
	if not on() or _busy >= 14:
		return
	var now: int = ms()
	if now - int(_last.get("mark", -9999)) < 250:
		return
	_last["mark"] = now
	var cam: Camera3D = get_viewport().get_camera_3d()
	var behind: bool = cam != null and (- cam.global_basis.z).dot(p - cam.global_position) < 0.0
	if _place("whoosh", p, lerpf(1.4, 0.8, clampf(r / 8.0, 0.0, 1.0)), -10.0 + (3.0 if behind else 0.0)) >= 0.0:
		_bump("marks")


static func friend_down() -> void:
	if not on():
		return
	me._bump("friend")
	play("zed", 0.7, -2.0)
	play("warn", 0.6, -8.0)


static func joined() -> void:
	if on():
		play("gate", tuned(), -6.0)


static func blame() -> void:
	if not on():
		return
	play("roar", 1.4, -10.0)
	me._after(0.25, func() -> void: play("boing", 0.8, -6.0))


func _after(secs: float, f: Callable) -> void:
	create_tween().tween_callback(f).set_delay(secs)



const KEY: Dictionary = {"menu": 0, "downs": 0, "dunes": 2, "bog": 9, "far": 11, "boss": 9, "toybox": 5, "kitchen": 10, "cloud": 7, "drawer": 5, "day": 2, "bath": 4, "attic": 7, "globe": 6, "funfair": 1, "library": 8, "under": 2, "laundry": 3, "garden": 2, "school": 10, "fishbowl": 5, "board": 9, "over": 4}
const SAD: PackedStringArray = ["dunes", "bog", "far", "kitchen", "drawer", "attic", "globe", "funfair", "library", "under", "school", "board", "boss"]

const SCALE: PackedInt32Array = [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24]
const SAD_SCALE: PackedInt32Array = [0, 3, 5, 7, 10, 12, 15, 17, 19, 22, 24]



static func tuned(step: int = 0, note: int = 0) -> float:
	var song: String = me._song if me != null else "downs"
	var up: int = posmod(int(KEY.get(song, 0)) - note + 5, 12) - 5
	var s: PackedInt32Array = SAD_SCALE if SAD.has(song) else SCALE
	return pow(2.0, (up + s[clampi(step, 0, s.size() - 1)]) / 12.0)



static func climb(sound: String, step: int, db: float = 0.0, note: int = 0) -> void:
	if not on() or me._busy >= 16:
		return
	var now: int = ms()
	if now - int(me._last.get("climb " + sound, -999)) < 55:
		return
	me._last["climb " + sound] = now
	if me._play(sound, tuned(step, note), db) and sound == "tick":
		LocalInput.buzz(0.10 + 0.03 * step, 0.0, 0.03, 150, "tick")



var _runs: Dictionary = {}
var _lap_at: int = -99999
static func pickup(sound: String, note: int, db: float) -> void:
	if not on():
		return
	var now: int = ms()
	var r: Array = me._runs.get(sound, [-1, -99999])
	if now - int(r[1]) < 85:
		return
	var step: int = 0 if now - int(r[1]) > 1100 else int(r[0]) + 1
	if step > 10:
		step = 4
		me._bump("wraps")
		if now - me._lap_at > LAP_EVERY:
			me._lap_at = now
			if me._play("reveal0", tuned(0, note), -16.0, "Weapons"):
				me._bump("laps")
	me._runs[sound] = [step, now]
	if me._busy < 16 and me._play(sound, tuned(step, note), db - minf(3.0, me._din * 0.35), "Weapons"):
		me._bump("pickups")



static func reveal(rank: int, db: float = 0.0) -> void:
	if not on() or me._busy >= 16:
		return
	if rank >= 1:
		me._hush()
	var r: int = clampi(rank, 0, 3)
	if me._play("reveal%d" % r, tuned(), db):
		LocalInput.buzz(0.2 + 0.12 * r, 0.15 + 0.15 * r, 0.15 + 0.05 * r, 0, "reveal")




func room(sound: String, now: float) -> float:
	var passed: float = maxf(0.0, now - _din_at)
	_din_at = now
	_din *= exp(- passed / 1.5)
	_purse = minf(PURSE, _purse + passed * PER_SECOND)
	var h: Array = _heat.get(sound, [0.0, -9.0])
	var since: float = now - float(h[1])
	var heat: float = float(h[0]) * exp(- since / 2.5)
	if since < minf(1.0, 0.1 + heat * 0.085) or _purse < 1.0 + minf(1.5, heat * 0.3) or _voices >= VOICES:
		return -99.0
	_purse -= 1.0
	_din += 1.0
	_heat[sound] = [heat + 1.0, now]
	return - minf(9.0, heat * 1.2) - minf(3.5, _din * 0.5) - 1.5



func _hush() -> void:
	_duck("Weapons", 8.0, 0.45, 0.5)


func _duck(bus: String, depth: float, hold: float, ease_: float) -> void:
	if not on():
		return
	var i: int = AudioServer.get_bus_index(bus)
	if i < 0:
		return
	var now: int = ms()
	var d: Array = _ducks.get(bus, [0.0, -1, null])
	if now < int(d[1]) and float(d[0]) > depth:
		return
	if d[2] is Tween and (d[2] as Tween).is_valid():
		(d[2] as Tween).kill()
	var full: float = linear_to_db(maxf(0.0001, float(Options.get_value("weapons" if bus == "Weapons" else "sfx"))))
	AudioServer.set_bus_volume_db(i, full - depth)
	var tw: Tween = create_tween()
	tw.tween_interval(hold)
	tw.tween_method(func(db: float) -> void: AudioServer.set_bus_volume_db(i, db), full - depth, full, ease_)
	_ducks[bus] = [depth, now + int((hold + ease_ * 0.5) * 1000.0), tw]
	if bus == "Weapons":
		_hush_tw = tw



func _fresh(sound: String) -> bool:
	var now: int = ms()
	var danger: bool = DANGER.has(sound)
	if now - int(_last.get(sound, -99999)) < int(GAP.get(sound, 90)):
		if danger:
			_bump("danger_gapped")
		return false
	if not LOUD.has(sound) and not danger and not sound in ["click", "hover", "card", "no"]:
		_left = minf(3.0, _left + (now - _left_at) * 0.001 * OTHERS)
		_left_at = now
		if _left < 1.0:
			return false
		_left -= 1.0
	_last[sound] = now
	if LOUD.has(sound):
		_hush()
		_bump("loud")
	if danger:
		_bump("danger")
		_duck("Hits", 4.0, 0.4, 0.4)
		if sound == "fuse":
			_duck("Weapons", 4.0, 0.4, 0.4)
	return true


func _play(sound: String, pitch: float, db: float, bus: String = "Sfx") -> bool:
	var weapons: bool = bus.begins_with("Weapons")
	if not _bank.has(sound):
		_voices -= int(weapons)
		return false
	if not _log and DisplayServer.get_name() == "headless":
		_voices -= int(weapons)
		return true
	var now: int = ms()
	_expire(now)
	var tier: int = 2 if DANGER.has(sound) or LOUD.has(sound) else 0 if weapons or bus.begins_with("Hits") else 1
	var i: int = -1
	if tier == 0 and _busy >= ROUTINE_CAP:
		_voices -= int(weapons)
		_bump("hits_refused" if bus.begins_with("Hits") else "full_refusals")
		return false
	if _busy < CAP:
		i = _tier.find(-1)
	if i < 0:
		i = _steal(tier)
		if i < 0:
			_voices -= int(weapons)
			_bump("danger_refusals" if tier == 2 else "full_refusals")
			return false
		_release(i)
		_bump("stolen")
	var p: AudioStreamPlayer = _pool[i]
	var s: AudioStream = _bank[sound]
	_tier[i] = tier
	_from[i] = now
	_ends[i] = now + int(maxf(0.05, s.get_length() / maxf(0.05, pitch)) * 1000.0)
	_bus_of[i] = bus
	_busy += 1
	if lab is Dictionary and _busy > int(lab["busy_peak"]):
		lab["busy_peak"] = _busy
	if not _sim:
		p.stream = s
		p.pitch_scale = pitch
		p.volume_db = db
		p.bus = bus
		p.play()
	return true


func _steal(tier: int) -> int:
	var best: int = -1
	for i: int in POOL:
		if _tier[i] == 0 or tier == 2 and _tier[i] == 1:
			if best < 0 or _tier[i] < _tier[best] or _tier[i] == _tier[best] and _from[i] < _from[best]:
				best = i
	return best


func _release(i: int) -> void:
	if _tier[i] < 0:
		return
	_tier[i] = -1
	_busy -= 1
	_voices -= int(_bus_of[i].begins_with("Weapons"))
	if not _sim and _pool[i].playing:
		_pool[i].stop()


func _expire(now: int) -> void:
	for i: int in POOL:
		if _tier[i] >= 0 and now >= _ends[i] and (_sim or not _pool[i].playing):
			_release(i)


func _process(_d: float) -> void:
	if not on():
		return
	var now: int = ms()
	if _kill_n > 0 and now - _kill_at >= KILL_TAP:
		_flush_kills(now)
	if now - _lab_t >= 1000:
		_lab_t = now
		_expire(now)
		if lab is Dictionary:
			_sum(now)


func _bump(k: String) -> void:
	if lab is Dictionary:
		lab[k] = int(lab.get(k, 0)) + 1


func _tally(k: String) -> void:
	if not lab is Dictionary:
		return
	_bump(k)
	var m: int = ms() / 60000
	var by: Dictionary = _mins.get(k, {})
	by[m] = int(by.get(m, 0)) + 1
	_mins[k] = by


func _sum(now: int) -> void:
	var secs: float = maxf(1.0, now / 1000.0)
	lab["minutes"] = snappedf(secs / 60.0, 0.01)
	lab["players"] = get_child_count()
	for k: String in ["weapons_accepted", "kill_batches"]:
		var by: Dictionary = _mins.get(k, {})
		var top: int = 0
		for m: int in by:
			top = maxi(top, int(by[m]))
		var name_: String = "weapons" if k == "weapons_accepted" else k
		lab[name_ + "_per_s"] = snappedf(int(lab[k]) / secs, 0.01)
		lab[name_ + "_max_per_s"] = snappedf(top / 60.0, 0.01)
	lab["laps_per_min"] = snappedf(int(lab["laps"]) / (secs / 60.0), 0.01)


func _feel(sound: String, pitch: float, db: float, far: float) -> void:
	match sound:
		"levelup":
			LocalInput.buzz(0.5, 0.3, 0.25, 0, "level")
		"level":
			LocalInput.buzz(0.35, 0.15, 0.12, 250, "level")
		"die":
			if far < 0.0 and pitch == 1.0:
				LocalInput.buzz(0.6, 1.0, 0.7, 0, "death")
		"gong":
			if far < 0.0 and pitch == 1.0 and db >= 1.0:
				LocalInput.buzz(0.2, 0.6, 0.5, 0, "boss")
		"evolve":
			if far < 0.0 and pitch == 1.0 and db == 0.0:
				LocalInput.buzz(0.5, 0.5, 0.35, 0, "evolve")
		"bossdown":
			LocalInput.buzz(0.7, 1.0, 0.45, 0, "bossdown")
			_after(0.55, LocalInput.buzz.bind(0.3, 0.45, 0.35, 0, "bossdown"))
		"slam", "bang":
			if far < 0.0:
				if sound == "slam" and db >= -1.0:
					LocalInput.buzz(0.25, clampf(0.45 + db * 0.06, 0.3, 0.85), 0.16, 200, "smash")
			else:
				var s: float = clampf(0.75 - far * 0.025, 0.0, 0.75)
				if s >= 0.08:
					LocalInput.buzz(s * 0.4, s, 0.2, 150, "slam")
		"fuse":
			if far >= 0.0 and far < 16.0:
				LocalInput.buzz(0.18, 0.0, 0.06, 300, "fuse")
		"whoosh":
			if far < 0.0 and pitch == 1.7 and db == -9.0:
				LocalInput.buzz(0.3, 0.0, 0.05, 1500, "near")




func _place(sound: String, at: Vector3, pitch: float, db: float, bus: String = "Sfx") -> float:
	var cam: Camera3D = get_viewport().get_camera_3d()
	var to: Vector3 = cam.global_basis.inverse() * (at - cam.global_position) if cam != null else Vector3.ZERO
	var far: float = to.length()
	if far > 80.0 or not at.is_finite():
		_voices -= int(bus == "Weapons")
		return -1.0
	var side: float = to.x / maxf(4.0, far)
	return far if _play(sound, pitch, db + 4.0 + minf(3.0, linear_to_db(9.0 / maxf(1.0, far))), bus + ("L" if side < -0.35 else "R" if side > 0.35 else "")) else -1.0


static func duck(secs: float) -> void:
	if me == null or not me._songs.has(me._song):
		return
	var p: AudioStreamPlayer = me._songs[me._song]
	var tw: Tween = me.create_tween()
	tw.tween_property(p, "volume_db", -17.0, 0.35)
	tw.tween_interval(secs)
	tw.tween_property(p, "volume_db", -4.0, 0.9)



func music(song: String, awake: int = 0) -> void:
	if song == _song:
		return
	_song = song
	for s: String in _songs:
		var p: AudioStreamPlayer = _songs[s]
		var tw: Tween = create_tween()
		if s == song:
			if not p.playing:
				var marks: Array = Tunes.AT[s][1]
				p.play(float(marks[clampi(awake, 0, marks.size() - 1)]))
			tw.tween_property(p, "volume_db", -4.0, 0.8)
		else:
			tw.tween_property(p, "volume_db", -60.0, 1.0)
			tw.tween_callback(p.stop)
