class_name Progress
extends RefCounted


signal dared(id: String)
signal paged(id: String)

const PATH: String = "user://progress.cfg"
const KEYS: PackedStringArray = ["zs", "heroes", "perks", "sky", "dares", "kills", "runs", "wins", "best_time", "best_kills", "best_level", "hero", "level", "loops", "found", "beaten", "ways", "slain", "pages", "told", "sleepless", "daily", "endless", "real_zs", "cheaper", "daily_first"]

var zs: int = 0
var endless: bool = false
var cheaper: bool = false
var real_zs: int = 0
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


func load_all() -> void:
	var c: = ConfigFile.new()
	if take(c, PATH) >= NONE:
		sky = true
		cheaper = true
		return
	for k: String in KEYS:
		var v: Variant = c.get_value("me", k, get(k))
		if typeof(v) == typeof(get(k)):
			set(k, v)
	level = clampi(level, 0, levels() - 1)
	if not sky:
		back = Stars.old_money(perks)
		zs += back
		perks = {}
		sky = true
		save()
	if not cheaper:
		zs += Stars.over_paid(perks)
		cheaper = true
		save()
	if not heroes.has(hero):
		hero = "goose"
	for d: Array in [["BOSS_2", "dunes"], ["BOSS_3", "bog"], ["BOSS_4", "far"]]:
		if dares.has(d[0]) and not beaten.has(d[1]):
			beaten[d[1]] = 1
	if slain.is_empty():
		for id: String in beaten:
			slain[Db.FOES[Db.STAGES[Db.stage_at(id)]["bosses"][0]]["id"]] = int(beaten[id])
	open_ways([])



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
	return Db.LEVELS.size() + (mini(sleepless + 1, Nights.RUNGS.size()) if dares.has("BOSS_4") else 0)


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
	if dares.has(id):
		return
	dares[id] = true
	fresh.append(id)
	_news.append_array(open_ways([]))
	save()
	SteamLink.achieve(id)
	dared.emit(id)



static func opens(id: String, k: String = "name") -> String:
	var d: Dictionary = Db.opened_by(id)
	if d.is_empty():
		return ""
	if d.has("bosses") and k == "id":
		return Db.FOES[d["bosses"][0]]["id"]
	return d[k]


func heard(what: String, n: float, run: Run) -> void:
	match what:
		"kills_minute": dare("KILLS_300_MIN")
		"level":
			if n >= 30: dare("LEVEL_30")
			if n >= 60: dare("LEVEL_60")
		"evolve":
			dare("EVOLVE_1")
			if n >= 4: dare("EVOLVE_4")
		"items":
			if n >= 25: dare("ITEMS_25")
		"chests":
			if n >= 12: dare("CHESTS_12")
		"noon":
			if n >= 25: dare("NOON_25")
		"grudge":
			if n >= 0.99: dare("GRUDGE_FULL")
		"ring":
			if n >= 30: dare("RING_30")
		"nerve": dare("NERVE_FULL")
		"flock":
			if n >= Flock.MOST: dare("FLOCK_24")
		"thief":
			if n >= 3: dare("THIEF_3")
		"heap":
			if n >= 25: dare("HEAP_25")
		"golden": dare("MOONCHEST")
		"wake":
			if n >= 5: dare("WAKE_5")
		"top":
			dare("TOP_STEP")
		"doors":
			if n >= 5: dare("DOORS_5")
		"shrines":
			if n >= 4: dare("SHRINES_4")
		"boss":
			dare("BOSS_%d" % int(n))
			if run.co != null and run.co.count() > 1: dare("PARTY_BOSS")
			if run.quirk.id == "wick" and run.hero.alive and run.hero.hp < run.stat["hp"] / 3.0: dare("SHORT_WICK")
			var id: String = Db.STAGES[int(n) - 1]["id"]
			beaten[id] = int(beaten.get(id, 0)) + 1
			var who: String = Db.FOES[run.boss_kind]["id"]
			slain[who] = int(slain.get(who, 0)) + 1
			if slain.size() >= 10: dare("ROGUES_10")
			if slain.size() >= Db.bosses().size(): dare("ROGUES_22")
			_news.append_array(open_ways(run.trail))
			run.news = _news
			_news = []
			run.relics = dares.has("BOSS_15")
			if id == "under": page("last")
			if Db.STAGES.all(func(s: Dictionary) -> bool: return not s.has("end") or beaten.has(s["id"])): dare("ALL_ENDS")
			save()
			if n == 4 and run.level_def["id"] == "terror": dare("HARD_WIN")
			if run.night.bells >= 2 and run.night.twists.is_empty(): dare("BELLS_2")
			if Db.STAGES[int(n) - 1].has("end") and int(run.level_def.get("rung", 0)) > 0:
				sleepless = maxi(sleepless, int(run.level_def["rung"]))
				dare("SLEEPLESS_1")
				if sleepless >= Nights.RUNGS.size(): dare("SLEEPLESS_10")
				save()
		"smash":
			if n >= 25: dare("SMASH_25")
		"toys":
			if n >= 4: dare("TOYS_4")
		"shop":
			if n >= 8: dare("SHOP_8")
		"deals":
			if n >= 2: dare("DEALS_3")
		"bargains":
			if n >= 2: dare("DEVIL_4")
		"blessings":
			if n >= 2: dare("ANGEL_2")
		"page": page(Db.STAGES[int(n) - 1]["id"])
		"set": dare("SET_1")
		"pair":
			if n >= 3: dare("PAIRS_3")
		"clean_boss": dare("NO_HIT_BOSS")
		"stage4":
			dare("STAGE_4")
			if not run.trail.has("dunes") and not run.trail.has("bog") and run.trail.size() > 3: dare("SCENIC")
		"choir":
			if n >= 4: dare("CHOIR_4")
		"lullaby": dare("LULLABY")
		"moon":
			if n >= 60: dare("MOON_60")
		"moons":
			if n >= 5: dare("MOON_5")
		"loop":
			dare("LOOP")
			loops = maxi(loops, int(n))


func page(id: String) -> void:
	if pages.has(id) or not Story.PAGES.has(id):
		return
	pages[id] = true
	paged.emit(id)
	if pages.size() >= Story.PAGES.size():
		dare("PAGES_ALL")
	save()



func watch(run: Run) -> void:
	if kills + run.kills >= 1000: dare("KILLS_1000")
	if kills + run.kills >= 20000: dare("KILLS_20000")
	if run.hero.slid >= 1500.0: dare("SLIDER")
	if run.longest_air >= 6.0: dare("AIRTIME")
	if run.mood() >= 4.0: dare("MOOD_4")
	if run.mood() >= 7.0: dare("MOOD_7")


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
	if not run.night.day.is_empty():
		if not daily_first.has(run.night.day):
			daily_first[run.night.day] = [run.night.score(), run.trail.size(), run.moon.caught_total, roundi(run.mood())]
		pay += _dreamt(run.night.day, run.night.score())
	save()
	return pay



func _dreamt(day: String, score: int) -> int:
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
	if daily.size() >= 7: dare("DAILY_7")
	if first:
		zs += Nights.DAILY_ZS
	return Nights.DAILY_ZS if first else 0


func buy_hero(id: String) -> bool:
	var c: int = Db.hero(id)["cost"]
	if heroes.has(id) or zs < c:
		return false
	zs -= c
	heroes[id] = true
	if heroes.size() >= Db.HEROES.size():
		dare("ALL_HEROES")
	save()
	return true


func perk_price(id: String) -> int:
	return Stars.price(id, int(perks.get(id, 0)))


const PLENTY: int = 999999
const SECRET: int = 2518419834


func wish() -> void:
	endless = not endless
	if endless:
		real_zs = zs
	else:
		zs = real_zs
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
