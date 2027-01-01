class_name Keep
extends RefCounted



const PATH: String = "user://tonight.cfg"
const FORMAT: int = 1
const NEEDS: PackedStringArray = ["hero", "seed", "rng", "dice", "hp", "cars", "lambs", "best_speed", "run", "arms"]
const RUN_NEEDS: PackedStringArray = ["level", "stage_i", "level_def"]
const OF: Dictionary = {
	"run": ["perks", "opened", "level_def", "charms", "items", "pairs", "sets", "sold", "extra", "only", "ease_", "fell", "fell_twice", "savings", "bought", "level", "xp", "coins", "zeds", "pending", "skips", "time", "stage_i", "loops", "kills", "kills_minute", "boss_kills", "chests", "shrines", "evolved", "longest_air", "trail", "paid", "_priced", "_came_with", "_spent", "stage_time", "pages", "banked_pay", "banked_kills"],
	"night": ["add", "mul", "wished", "seen", "doors", "quick", "_more", "twists", "custom"],
	"vow": ["alone", "lit_up"],
	"quirk": ["streak", "grudge", "coal"],
	"choir": ["friends"],
	"gadget": ["id", "used"],
	"moon": ["pulls", "caught_total"],
	"tides": ["_bites", "_hopped"],
	"odd": ["_paid", "_walked", "_change"],
}



static func pack(run: Run) -> Dictionary:
	var d: Dictionary = {"format": FORMAT, "version": Edition.version(), "pay": run.pay(), "hero": run.hero.data["id"], "seed": run.seed_, "rng": run.rng.state, "dice": run.night.rng.state, "hp": run.hero.hp, "cars": run.quirk.train.cars, "lambs": run.quirk.flock.many, "best_speed": run.hero.best_speed}
	for who: String in OF:
		var from: Object = run if who == "run" else run.get(who)
		var some: Dictionary = {}
		for k: String in OF[who]:
			some[k] = from.get(k)
		d[who] = some.duplicate(true)
	d["arms"] = run.arms.slots.map(func(w: Dictionary) -> Dictionary: return {"id": w["id"], "level": w["level"], "evo": w["evo"], "s": (w["s"] as Dictionary).duplicate(), "more": w.get("more", 1.0), "taught": w.get("taught", 1.0), "knacks": (w.get("knacks", []) as Array).duplicate()})
	return d



static func unpack(run: Run, d: Dictionary) -> void:
	for who: String in OF:
		var to: Object = run if who == "run" else run.get(who)
		for k: String in d.get(who, {}):
			if not k in ["perks", "opened"] and (OF[who] as Array).has(k):
				to.set(k, d[who][k])
	run.arms.slots.clear()
	for w: Dictionary in d["arms"]:
		run.arms.add(w["id"])
		run.arms.slots[-1].merge({"level": w["level"], "evo": w["evo"], "s": w["s"], "knacks": w.get("knacks", []), "taught": w.get("taught", 1.0)}, true)
		if w["more"] != 1.0:
			run.arms.slots[-1]["more"] = w["more"]
	run.quirk.train.cars = d["cars"]
	run.quirk.flock.many = d["lambs"]
	run.hero.best_speed = d["best_speed"]
	run.rng.state = d["rng"]
	run.night.rng.state = d["dice"]
	run.recount()
	run.hero.hp = clampf(float(d["hp"]), 1.0, run.stat["hp"])


static func write(d: Dictionary) -> void:
	var c: = ConfigFile.new()
	c.set_value("night", "all", d)
	Progress.put(c, PATH)



static func read() -> Dictionary:
	var c: = ConfigFile.new()
	if Progress.take(c, PATH) >= Progress.NONE:
		return {}
	var d: Variant = c.get_value("night", "all", {})
	if not d is Dictionary or (d as Dictionary).is_empty():
		return {}
	if int((d as Dictionary).get("format", 0)) > FORMAT:
		return {}
	if not fits(d):
		stale = true
		drop()
		return {}
	return d


static func fits(d: Dictionary) -> bool:
	for k: String in NEEDS:
		if not d.has(k):
			return false
	if not d["run"] is Dictionary or not d["arms"] is Array:
		return false
	for k: String in RUN_NEEDS:
		if not (d["run"] as Dictionary).has(k):
			return false
	if not Db.HEROES.any(func(h: Dictionary) -> bool: return h["id"] == str(d["hero"])):
		return false
	return int(d["run"]["stage_i"]) >= 0 and int(d["run"]["stage_i"]) < Db.STAGES.size()


static var stale: bool = false


static func drop() -> void:
	for p: String in [PATH, PATH + ".bak"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
