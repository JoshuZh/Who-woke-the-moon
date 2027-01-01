class_name Progress
extends RefCounted


signal dared(id: String)
signal paged(id: String)

const PATH: String = "user://progress.cfg"
const KEYS: PackedStringArray = ["zs", "heroes", "perks", "sky", "dares", "kills", "runs", "wins", "best_time", "best_kills", "best_level", "hero", "level", "loops", "found", "beaten", "ways", "slain", "pages", "told", "sleepless", "daily", "endless", "real_zs", "cheaper", "daily_first", "real_perks", "real_heroes", "bests", "pinned", "dreams", "strange", "met_twists", "rules_on", "tints", "wear", "marks", "helper_losses", "early_losses"]
const RENAMED: Dictionary = {"KILLS_300_MIN": "KILLS_200_MIN", "DEALS_3": "DEALS_2", "DEVIL_4": "DEVIL_2", "ROGUES_22": "ROGUES_ALL"}
const MARKS: Array = [["boss1", "Beat the first boss"], ["place2", "Beat the boss of a second place"], ["moon", "Put the Moon back to sleep"], ["terror", "Put the Moon back to sleep on Night Terror"], ["rung1", "Beat the last boss on the Sleepless ladder"], ["rung5", "Beat the last boss on Sleepless 5 or higher"], ["daily", "Finish a Dream of the Day while this hero is awake"], ["strange", "Finish this hero's Strange Night"]]
const MARK_NAMES: PackedStringArray = ["Boss 1", "Place 2", "Moon", "Terror", "Ladder", "Ladder 5", "Daily", "Strange"]
const NUDGE: PackedStringArray = ["KILLS_1000", "KILLS_20000", "ROGUES_10", "ROGUES_ALL", "PAGES_ALL", "DAILY_7", "DAILY_30"]

var zs: int = 0
var endless: bool = false
var cheaper: bool = false
var real_zs: int = 0
var real_perks: Dictionary = {}
var real_heroes: Dictionary = {}
var helper_losses: int = 0
var early_losses: int = 0
var heroes: Dictionary = {"goose": true, "knight": true}
var perks: Dictionary = {}
var sky: bool = false
var back: int = 0
var dares: Dictionary = {}
var kills: int = 0
var runs: int = 0
var wins: int = 0
var best_time: float = 0.0
var best_kills: int = 0
var best_level: int = 0
var loops: int = 0
var beaten: Dictionary = {}
var slain: Dictionary = {}
var ways: Dictionary = {}
var found: Dictionary = {}
var pages: Dictionary = {}
var sleepless: int = 0
var daily: Dictionary = {}
var daily_new: bool = false
var daily_first: Dictionary = {}
var told: Dictionary = {}
var _news: PackedStringArray = []
var hero: String = "goose"
var level: int = 0
var saving: bool = true
var fresh: PackedStringArray = []
var bests: Dictionary = {}
var pinned: String = ""
var dreams: int = 0
var strange: Dictionary = {}
var met_twists: Dictionary = {}
var rules_on: PackedStringArray = []
var tints: Dictionary = {}
var wear: Dictionary = {}
var marks: Dictionary = {}
var read_as: int = MAIN
var notice: String = ""
var dare_zs: int = 0
var strange_zs: int = 0
var woke: PackedStringArray = []
var _before: Dictionary = {}
var _nudged: Dictionary = {}


func load_all() -> void:
	var was: bool = saving
	var dirty: bool = false
	saving = false
	var c: = ConfigFile.new()
	read_as = take(c, PATH)
	if read_as == BROKEN or read_as == BACKUP:
		_set_aside()
	if read_as >= NONE:
		sky = true
		cheaper = true
		saving = was
		if read_as == BROKEN:
			save()
		return
	for k: String in KEYS:
		var v: Variant = c.get_value("me", k, get(k))
		if typeof(v) == typeof(get(k)):
			set(k, v)
	for o: String in RENAMED:
		if dares.has(o):
			dares.erase(o)
			dares[RENAMED[o]] = true
	dreams = maxi(dreams, daily.size())
	for k: String in daily:
		for t: String in Nights.daily(k)["twists"]:
			met_twists[t] = true
	if marks.is_empty() and dares.has("BOSS_1"):
		marks[hero] = {"boss1": true}
	var had: int = dares.size() + heroes.size()
	_wake_by_dares()
	dirty = dirty or dares.size() + heroes.size() != had
	level = clampi(level, 0, levels() - 1)
	if endless and not c.has_section_key("me", "real_perks"):
		real_perks = perks.duplicate()
		real_heroes = heroes.duplicate()
	if not sky:
		back = Stars.old_money(perks)
		zs += back
		perks = {}
		sky = true
		dirty = true
	if not cheaper:
		zs += Stars.over_paid(perks)
		cheaper = true
		dirty = true
	if not heroes.has(hero):
		hero = "goose"
	for d: Array in [["BOSS_2", "dunes"], ["BOSS_3", "bog"], ["BOSS_4", "far"]]:
		if dares.has(d[0]) and not beaten.has(d[1]):
			beaten[d[1]] = 1
	if slain.is_empty():
		for id: String in beaten:
			slain[Db.FOES[Db.STAGES[Db.stage_at(id)]["bosses"][0]]["id"]] = int(beaten[id])
	open_ways([])
	saving = was
	if read_as == BACKUP or dirty:
		save()


func _set_aside() -> void:
	if not FileAccess.file_exists(PATH):
		return
	var to: String = "progress.broken-%d.cfg" % int(Time.get_unix_time_from_system())
	DirAccess.rename_absolute(ProjectSettings.globalize_path(PATH), ProjectSettings.globalize_path("user://" + to))
	if read_as == BACKUP:
		notice = "Your save could not be read, so the backup was used. The last night or two may be missing."
	else:
		notice = "Your save could not be read. It is kept safe as %s, and you are on a new save." % to



func open_ways(trail: PackedStringArray) -> PackedStringArray:
	var new_: PackedStringArray = []
	for s: Dictionary in Db.STAGES:
		if s.has("how") and not ways.has(s["id"]) and Db.opens_way(s["id"], beaten, trail, dares):
			ways[s["id"]] = true
			new_.append(s["name"])
	return new_



func levels() -> int:
	if Edition.demo():
		return Edition.DEMO_LEVELS
	var ladder: bool = dares.has("HARD_WIN") or sleepless > 0 or level >= Db.LEVELS.size()
	var terror: bool = ladder or dares.has("BOSS_2") or level >= 2
	return 2 + int(terror) + (mini(sleepless + 1, Nights.RUNGS.size()) if ladder else 0)


func save() -> void:
	if endless:
		zs = PLENTY
	if not saving:
		return
	var c: = ConfigFile.new()
	for k: String in KEYS:
		c.set_value("me", k, get(k))
	put(c, PATH)


const MAIN: int = 0
const BACKUP: int = 1
const NONE: int = 2
const BROKEN: int = 3


static func _reads(path: String) -> bool:
	var c: = ConfigFile.new()
	return c.load(path) == OK and not c.get_sections().is_empty()


static func take(c: ConfigFile, path: String) -> int:
	if c.load(path) == OK and not c.get_sections().is_empty():
		return MAIN
	var there: bool = FileAccess.file_exists(path)
	if there:
		push_warning("%s could not be read. It is left as it is, and saves go to %s.bak" % [path, path])
	c.clear()
	if c.load(path + ".bak") == OK and not c.get_sections().is_empty():
		push_warning("Loaded the backup %s.bak" % path)
		return BACKUP
	c.clear()
	return BROKEN if there else NONE


static func put(c: ConfigFile, path: String) -> Error:
	var bad: bool = FileAccess.file_exists(path) and not _reads(path)
	var to: String = path + ".bak" if bad else path
	var e: Error = c.save(to + ".tmp")
	if e != OK:
		push_warning("Could not save %s (%s)" % [to, error_string(e)])
		return e
	if not bad and FileAccess.file_exists(path):
		DirAccess.copy_absolute(ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(path + ".bak"))
	e = DirAccess.rename_absolute(ProjectSettings.globalize_path(to + ".tmp"), ProjectSettings.globalize_path(to))
	if e != OK:
		push_warning("Could not save %s (%s)" % [to, error_string(e)])
	return e


func dare(id: String) -> void:
	if endless or dares.has(id):
		return
	dares[id] = true
	fresh.append(id)
	var z: int = Db.dare_zs(id)
	zs += z
	dare_zs += z
	woke.append_array(_wake_by_dares())
	_news.append_array(open_ways([]))
	save()
	SteamLink.achieve(id)
	dared.emit(id)



func _wake_by_dares() -> PackedStringArray:
	var out: PackedStringArray = []
	for h: Dictionary in Db.HEROES:
		if h.has("dare") and dares.has(h["dare"]) and not heroes.has(h["id"]) and Edition.has_hero(h["id"]):
			heroes[h["id"]] = true
			out.append(h["name"])
			if pinned == "hero:" + str(h["id"]):
				pinned = ""
	if not out.is_empty() and heroes.size() >= Db.HEROES.size():
		dare("ALL_HEROES")
	return out



static func opens(id: String, k: String = "name") -> String:
	var d: Dictionary = Db.opened_by(id)
	if d.is_empty():
		return ""
	if d.has("bosses") and k == "id":
		return Db.FOES[d["bosses"][0]]["id"]
	return d[k]



func _best(id: String, n: float) -> void:
	if n > float(bests.get(id, 0.0)):
		bests[id] = n


func _counts(run: Run) -> bool:
	return not endless and run.get("helped") != true


func _mark(run: Run, m: String) -> void:
	_mark_as(str(run.hero.data["id"]), m)


func _mark_as(h: String, m: String) -> void:
	var mine: Dictionary = marks.get(h, {})
	if mine.has(m):
		return
	mine[m] = true
	marks[h] = mine
	if mine.size() >= MARKS.size():
		var t: Dictionary = tints.get(h, {})
		t["gold"] = true
		tints[h] = t


func heard(what: String, n: float, run: Run) -> void:
	var dream: bool = not run.night.day.is_empty()
	match what:
		"kills_minute":
			_best("KILLS_200_MIN", n)
			if n >= Db.DARE_NEED["KILLS_200_MIN"]: dare("KILLS_200_MIN")
		"level":
			_best("LEVEL_30", n)
			_best("LEVEL_60", n)
			if n >= 30: dare("LEVEL_30")
			if n >= 60: dare("LEVEL_60")
		"evolve":
			_best("EVOLVE_4", n)
			dare("EVOLVE_1")
			if n >= 4: dare("EVOLVE_4")
		"items":
			_best("ITEMS_25", n)
			if n >= 25: dare("ITEMS_25")
		"chests":
			_best("CHESTS_12", n)
			if n >= 12: dare("CHESTS_12")
		"noon":
			_best("NOON_25", n)
			if n >= 25: dare("NOON_25")
		"grudge":
			if n >= 0.99: dare("GRUDGE_FULL")
		"ring":
			_best("RING_30", n)
			if n >= 30: dare("RING_30")
		"nerve": dare("NERVE_FULL")
		"flock":
			_best("FLOCK_24", n)
			if n >= Flock.MOST: dare("FLOCK_24")
		"thief":
			_best("THIEF_3", n)
			if n >= 3: dare("THIEF_3")
		"heap":
			_best("HEAP_25", n)
			if n >= 25: dare("HEAP_25")
		"golden": dare("MOONCHEST")
		"wake":
			_best("WAKE_5", n)
			if n >= 5: dare("WAKE_5")
		"top":
			if not dream: dare("TOP_STEP")
		"doors":
			_best("DOORS_5", n)
			if n >= 5: dare("DOORS_5")
		"shrines":
			_best("SHRINES_4", n)
			if n >= 4: dare("SHRINES_4")
		"boss":
			var who: String = Db.FOES[run.boss_kind]["id"]
			slain[who] = int(slain.get(who, 0)) + 1
			if slain.size() >= 10: dare("ROGUES_10")
			if slain.size() >= Db.bosses().size(): dare("ROGUES_ALL")
			if dream:
				if Db.STAGES[int(n) - 1].has("end"):
					run.night.ended_route()
				save()
				return
			dare("BOSS_%d" % int(n))
			if run.co != null and run.co.count() > 1: dare("PARTY_BOSS")
			if run.quirk.id == "wick" and run.hero.alive and run.hero.hp < run.stat["hp"] / 3.0: dare("SHORT_WICK")
			var id: String = Db.STAGES[int(n) - 1]["id"]
			beaten[id] = int(beaten.get(id, 0)) + 1
			_news.append_array(open_ways(run.trail))
			run.news = _news
			_news = []
			run.relics = dares.has("BOSS_15")
			if id == "under": page("last")
			if Db.STAGES.all(func(s: Dictionary) -> bool: return not s.has("end") or beaten.has(s["id"])): dare("ALL_ENDS")
			if run.co == null and run.loops == 0:
				if run.trail.size() == 1: _mark(run, "boss1")
				if run.trail.size() >= 2: _mark(run, "place2")
			if int(n) == 4: _mark(run, "moon")
			_strange_goal(run)
			save()
			var skill: bool = _counts(run)
			if n == 4 and run.level_def["id"] == "terror" and skill:
				dare("HARD_WIN")
				_mark(run, "terror")
			if run.night.bells >= 2 and run.night.twists.is_empty(): dare("BELLS_2")
			if Db.STAGES[int(n) - 1].has("end") and int(run.level_def.get("rung", 0)) > 0 and skill:
				sleepless = maxi(sleepless, int(run.level_def["rung"]))
				dare("SLEEPLESS_1")
				_mark(run, "rung1")
				if int(run.level_def["rung"]) >= 5: _mark(run, "rung5")
				if sleepless >= Nights.RUNGS.size(): dare("SLEEPLESS_10")
				save()
		"smash":
			_best("SMASH_25", n)
			if n >= 25: dare("SMASH_25")
		"toys":
			_best("TOYS_4", n)
			if n >= 4: dare("TOYS_4")
		"shop":
			_best("SHOP_8", n)
			if n >= 8: dare("SHOP_8")
		"deals":
			_best("DEALS_2", n)
			if n >= 2: dare("DEALS_2")
		"bargains":
			_best("DEVIL_2", n)
			if n >= 2: dare("DEVIL_2")
		"blessings":
			_best("ANGEL_2", n)
			if n >= 2: dare("ANGEL_2")
		"page":
			if not dream: page(Db.STAGES[int(n) - 1]["id"])
		"set": dare("SET_1")
		"pair":
			_best("PAIRS_3", n)
			if n >= 3: dare("PAIRS_3")
		"clean_boss": dare("NO_HIT_BOSS")
		"stage4":
			if dream:
				return
			dare("STAGE_4")
			if not run.trail.has("dunes") and not run.trail.has("bog") and run.trail.size() > 3: dare("SCENIC")
		"choir":
			_best("CHOIR_4", n)
			if n >= 4: dare("CHOIR_4")
		"lullaby":
			if not dream: dare("LULLABY")
		"moon":
			_best("MOON_60", n)
			if n >= 60: dare("MOON_60")
		"moons":
			_best("MOON_5", n)
			if n >= 5: dare("MOON_5")
		"loop":
			dare("LOOP")
			loops = maxi(loops, int(n))



func _strange_goal(run: Run) -> void:
	var sid: String = run.night.strange
	if sid.is_empty() or strange.has(sid) or endless:
		return
	var d: Dictionary = Nights.strange(sid)
	if d.is_empty() or run.loops == 0 and run.trail.size() < int(d["goal"]):
		return
	strange[sid] = true
	zs += Nights.STRANGE_ZS
	strange_zs += Nights.STRANGE_ZS
	_mark(run, "strange")
	var h: String = str(d["hero"])
	var t: Dictionary = tints.get(h, {})
	t["moon"] = true
	tints[h] = t
	for k: String in d["twists"]:
		met_twists[k] = true
	run.shouted.emit("Strange night done", "%s. +%d Zs" % [d["name"], Nights.STRANGE_ZS])
	if strange.size() >= 4: dare("STRANGE_4")
	if strange.size() >= Nights.STRANGE.size(): dare("STRANGE_ALL")


func page(id: String) -> void:
	if pages.has(id) or not Story.PAGES.has(id):
		return
	pages[id] = true
	paged.emit(id)
	if pages.size() >= Story.PAGES.size():
		dare("PAGES_ALL")
	save()



func watch(run: Run) -> void:
	_best("SLIDER", run.hero.slid)
	_best("AIRTIME", run.longest_air)
	_best("MOOD_4", run.mood())
	_best("MOOD_7", run.mood())
	_best("KILLS_200_MIN", run.kills_minute)
	if run.kills_minute >= Db.DARE_NEED["KILLS_200_MIN"]: dare("KILLS_200_MIN")
	var all: int = kills + run.kills - (run.banked_kills if run.banked_pay >= 0 else 0)
	if all >= Db.DARE_NEED["KILLS_1000"]: dare("KILLS_1000")
	if all >= Db.DARE_NEED["KILLS_20000"]: dare("KILLS_20000")
	if run.hero.slid >= 1500.0: dare("SLIDER")
	if run.longest_air >= 6.0: dare("AIRTIME")
	if run.mood() >= 4.0: dare("MOOD_4")
	if run.mood() >= 7.0: dare("MOOD_7")
	_nudge(run)


func _nudge(run: Run = null) -> void:
	var first: bool = _nudged.is_empty()
	for id: String in NUDGE:
		var m: Vector2 = meter(id, run)
		if dares.has(id) or m.y <= 0.0:
			continue
		var q: int = clampi(int(m.x * 4.0 / m.y), 0, 3)
		if first:
			_nudged[id] = q
		elif q > int(_nudged.get(id, 0)):
			_nudged[id] = q
			if not endless:
				SteamLink.nudge(id, int(m.x), int(m.y))
	_nudged["-"] = 0



func begin_night() -> void:
	fresh = []
	woke = []
	dare_zs = 0
	strange_zs = 0
	_before = {}
	for id: String in Db.DARES:
		var m: Vector2 = meter(id)
		if m.y > 0.0:
			_before[id] = m.x
	if _nudged.is_empty():
		_nudge()


func meter(id: String, run: Run = null) -> Vector2:
	var need: int = Db.dare_need(id)
	if need <= 0:
		return Vector2.ZERO
	var have: float = 0.0
	match id:
		"KILLS_1000", "KILLS_20000": have = kills + (run.kills if run != null else 0)
		"ROGUES_10", "ROGUES_ALL": have = slain.size()
		"PAGES_ALL": have = pages.size()
		"ALL_HEROES": have = heroes.size()
		"DAILY_7": have = daily.size()
		"DAILY_30": have = dreams
		"SLEEPLESS_10": have = sleepless
		"ALL_ENDS": have = Db.STAGES.filter(func(s: Dictionary) -> bool: return s.has("end") and beaten.has(s["id"])).size()
		"STRANGE_4", "STRANGE_ALL": have = strange.size()
		_:
			have = float(bests.get(id, 0.0))
			if run != null:
				have = maxf(have, _live(id, run))
	return Vector2(minf(floorf(have * 10.0) / 10.0, need), need)


func _live(id: String, run: Run) -> float:
	match id:
		"LEVEL_30", "LEVEL_60": return run.level
		"CHESTS_12": return run.chests
		"SLIDER": return run.hero.slid
		"AIRTIME": return run.longest_air
		"PAIRS_3": return run.pairs.size()
		"MOOD_4", "MOOD_7": return run.mood()
		"DOORS_5": return run.night.doors
		"EVOLVE_4": return run.evolved
	return 0.0


func moved(id: String) -> float:
	return meter(id).x - float(_before.get(id, meter(id).x))


func goal_line(id: String, run: Run = null) -> Array:
	if id.begins_with("hero:"):
		var d: Dictionary = Db.hero(id.substr(5))
		if heroes.has(d["id"]):
			return []
		return ["Saving for %s" % d["name"] if zs < int(d["cost"]) else "Enough Zs to wake %s" % d["name"], float(mini(zs, int(d["cost"]))), float(d["cost"]), 0.0, d["id"]]
	if not Db.DARES.has(id) or dares.has(id):
		return []
	var m: Vector2 = meter(id, run)
	return [Db.DARES[id][0], m.x, m.y, moved(id) if run == null else 0.0, id]


func next_goals(most: int = 3) -> Array:
	var out: Array = []
	if not pinned.is_empty():
		var p: Array = goal_line(pinned)
		if not p.is_empty():
			out.append(p)
	var near: Array = []
	for id: String in Db.DARES:
		if id == pinned or dares.has(id) or Db.SECRET_DARES.has(id):
			continue
		var m: Vector2 = meter(id)
		if m.y > 0.0 and m.x < m.y and (m.x > 0.0 or moved(id) > 0.0):
			near.append([id, m.x / m.y])
	near.sort_custom(func(a: Array, b: Array) -> bool: return float(a[1]) > float(b[1]))
	for e: Array in near:
		if out.size() >= most:
			break
		out.append(goal_line(e[0]))
	return out



func finish(run: Run, won: bool) -> int:
	var pay: int = run.pay()
	watch(run)
	zs += pay
	kills += run.kills
	runs += 1
	wins += int(won)
	best_time = maxf(best_time, run.time)
	best_kills = maxi(best_kills, run.kills)
	best_level = maxi(best_level, run.level)
	dare("FIRST_NIGHT")
	if not run.night.day.is_empty() and run.get("helped") != true:
		if not daily_first.has(run.night.day):
			daily_first[run.night.day] = [run.night.score(), run.trail.size(), run.moon.caught_total, roundi(run.mood())]
		pay += _dreamt(run.night.day, run.night.score(), run)
	if endless:
		real_zs += pay
	preload("res://game/assist.gd").ended(run, self)
	save()
	return pay + dare_zs + strange_zs



func top_up(run: Run) -> int:
	if run.banked_pay < 0:
		return 0
	var now: int = run.pay()
	var more: int = maxi(0, now - run.banked_pay)
	watch(run)
	zs += more
	if endless:
		real_zs += more
	kills += maxi(0, run.kills - run.banked_kills)
	best_time = maxf(best_time, run.time)
	best_kills = maxi(best_kills, run.kills)
	best_level = maxi(best_level, run.level)
	run.banked_pay = maxi(now, run.banked_pay)
	run.banked_kills = run.kills
	save()
	return more



func _dreamt(day: String, score: int, run: Run = null) -> int:
	var first: bool = not daily.has(day)
	daily_new = score > int(daily.get(day, -1))
	daily[day] = maxi(score, int(daily.get(day, 0)))
	var days: Array = daily.keys()
	days.sort()
	while days.size() > 31:
		daily.erase(days.pop_front())
	for k: String in daily_first.keys():
		if not daily.has(k):
			daily_first.erase(k)
	for t: String in Nights.daily(day)["twists"]:
		met_twists[t] = true
	if run != null:
		for h: String in heroes:
			_mark_as(h, "daily")
	if daily.size() >= 7: dare("DAILY_7")
	if first:
		dreams += 1
		zs += Nights.DAILY_ZS
	if dreams >= 30: dare("DAILY_30")
	return Nights.DAILY_ZS if first else 0


func buy_hero(id: String) -> bool:
	var c: int = Db.hero(id)["cost"]
	if heroes.has(id) or zs < c:
		return false
	zs -= c
	heroes[id] = true
	if pinned == "hero:" + id:
		pinned = ""
	if heroes.size() >= Db.HEROES.size():
		dare("ALL_HEROES")
	save()
	return true


func buy_tint(h: String, id: String) -> bool:
	var d: Dictionary = Db.tint(id)
	var mine: Dictionary = tints.get(h, {})
	if d.is_empty() or not heroes.has(h):
		return false
	if not mine.has(id):
		if zs < int(d["cost"]) or endless:
			return false
		zs -= int(d["cost"])
		mine[id] = true
		tints[h] = mine
	wear[h] = id
	save()
	return true


func tint_of(h: String) -> Color:
	var id: String = str(wear.get(h, ""))
	if id.is_empty() or not (tints.get(h, {}) as Dictionary).has(id):
		return Color.WHITE
	return Db.tint(id).get("color", Color.WHITE)


func rules() -> PackedStringArray:
	return PackedStringArray(Array(rules_on).filter(func(t: String) -> bool: return met_twists.has(t)).slice(0, 3))


func perk_price(id: String) -> int:
	return Stars.price(id, int(perks.get(id, 0)))


const PLENTY: int = 999999
const SECRET: int = 2518419834


func wish() -> void:
	endless = not endless
	if endless:
		real_zs = zs
		real_perks = perks.duplicate()
		real_heroes = heroes.duplicate()
	else:
		zs = real_zs
		perks = real_perks.duplicate()
		heroes = real_heroes.duplicate()
		if not heroes.has(hero):
			hero = "goose"
	save()



func dim() -> void:
	zs += Stars.spent(perks)
	perks = {}
	save()


func buy_perk(id: String) -> bool:
	var c: int = perk_price(id)
	if c < 0 or zs < c or not Stars.open(id, perks):
		return false
	zs -= c
	perks[id] = int(perks.get(id, 0)) + 1
	save()
	return true
