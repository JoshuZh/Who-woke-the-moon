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
const GAP: Dictionary = {"fuse": 500, "splash": 300, "bang": 200, "hurt": 140, "slam": 200, "roar": 500, "warn": 400, "whoosh": 200, "boing": 200, "shrine": 300}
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


func _ready() -> void:
	me = self
	process_mode = Node.PROCESS_MODE_ALWAYS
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


static func play(sound: String, pitch: float = 1.0, db: float = 0.0) -> void:
	if me != null and me._busy < 14 and me._fresh(sound):
		me._play(sound, pitch, db)




static func busy(sound: String, pitch: float = 1.0, db: float = 0.0, at: Vector3 = Vector3.INF) -> void:
	if me == null or DisplayServer.get_name() == "headless":
		return
	var down: float = me.room(sound, Time.get_ticks_msec() * 0.001)
	if down > -90.0:
		me._voices += 1
		if at == Vector3.INF:
			me._play(sound, pitch, db + down, "Weapons")
		else:
			me._place(sound, at, pitch, db + down, "Weapons")




const HITS: PackedStringArray = ["hit", "hit2", "hit3"]
var _turn_of_hit: int = 0
const TAP: int = 125
var _tap_at: int = 0
var _tap_n: int = 0
var _thud_at: int = 0
static func land_hits(n: int) -> void:
	if me == null or DisplayServer.get_name() == "headless":
		return
	me._tap_n += n
	var now: int = Time.get_ticks_msec()
	if now - me._tap_at < TAP:
		return
	me._tap_at = now
	var big: float = clampf(me._tap_n / 14.0, 0.0, 1.0)
	me._tap_n = 0
	me._turn_of_hit = (me._turn_of_hit + 1 + randi() % 2) % HITS.size()
	me._play("crit" if big > 0.75 else HITS[me._turn_of_hit], lerpf(1.1, 0.84, big) * randf_range(0.95, 1.06), lerpf(-9.0, -3.0, big), "Hits")
	if big > 0.18 and now - me._thud_at > 270:
		me._thud_at = now
		me._play("thud", randf_range(0.9, 1.06), lerpf(-6.0, 0.0, big), "Hits")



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
	if me == null or DisplayServer.get_name() == "headless" or me._busy >= 16:
		return
	var now: int = Time.get_ticks_msec()
	if now - int(me._last.get("climb " + sound, -999)) < 55:
		return
	me._last["climb " + sound] = now
	me._play(sound, tuned(step, note), db)



var _runs: Dictionary = {}
static func pickup(sound: String, note: int, db: float) -> void:
	if me == null or DisplayServer.get_name() == "headless":
		return
	var now: int = Time.get_ticks_msec()
	var r: Array = me._runs.get(sound, [-1, -9999])
	var step: int = 0 if now - int(r[1]) > 900 else int(r[0]) + 1
	if now - int(r[1]) < 85:
		return
	me._runs[sound] = [step, now]
	step = step if step <= 10 else 7 + (step - 7) % 4
	if me._busy < 16:
		me._play(sound, tuned(step, note), db - 2.5 * float(step > 10) - minf(3.0, me._din * 0.35), "Weapons")



static func reveal(rank: int, db: float = 0.0) -> void:
	if me == null or me._busy >= 16:
		return
	if rank >= 1:
		me._hush()
	me._play("reveal%d" % clampi(rank, 0, 3), tuned(), db)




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
	var i: int = AudioServer.get_bus_index("Weapons")
	if i < 0:
		return
	if _hush_tw != null:
		_hush_tw.kill()
	var full: float = linear_to_db(maxf(0.0001, float(Options.get_value("weapons"))))
	AudioServer.set_bus_volume_db(i, full - 8.0)
	_hush_tw = create_tween()
	_hush_tw.tween_interval(0.45)
	_hush_tw.tween_method(func(db: float) -> void: AudioServer.set_bus_volume_db(i, db), full - 8.0, full, 0.5)



func _fresh(sound: String) -> bool:
	var now: int = Time.get_ticks_msec()
	if now - int(_last.get(sound, -999)) < int(GAP.get(sound, 90)):
		return false
	if not LOUD.has(sound) and not sound in ["click", "hover", "card", "no"]:
		_left = minf(3.0, _left + (now - _left_at) * 0.001 * OTHERS)
		_left_at = now
		if _left < 1.0:
			return false
		_left -= 1.0
	_last[sound] = now
	if LOUD.has(sound):
		_hush()
	return true


func _play(sound: String, pitch: float, db: float, bus: String = "Sfx") -> void:
	_busy += 1
	var p: = AudioStreamPlayer.new()
	p.stream = _bank[sound]
	p.pitch_scale = pitch
	p.volume_db = db
	p.bus = bus
	p.finished.connect(_done.bind(p, bus))
	add_child(p)
	p.play()



static func play_at(sound: String, at: Vector3, pitch: float = 1.0, db: float = 0.0) -> void:
	if me != null and me._busy < 14 and DisplayServer.get_name() != "headless" and me._fresh(sound):
		me._place(sound, at, pitch, db)




func _place(sound: String, at: Vector3, pitch: float, db: float, bus: String = "Sfx") -> void:
	var cam: Camera3D = get_viewport().get_camera_3d()
	var to: Vector3 = cam.global_basis.inverse() * (at - cam.global_position) if cam != null else Vector3.ZERO
	var far: float = to.length()
	if far > 80.0:
		_voices -= int(bus == "Weapons")
		return
	var side: float = to.x / maxf(4.0, far)
	_play(sound, pitch, db + 4.0 + minf(3.0, linear_to_db(9.0 / maxf(1.0, far))), bus + ("L" if side < -0.35 else "R" if side > 0.35 else ""))


func _done(p: Node, bus: String) -> void:
	_voices -= int(bus.begins_with("Weapons"))
	_busy -= 1
	p.queue_free()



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
