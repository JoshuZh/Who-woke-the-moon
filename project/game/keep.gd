class_name Keep
extends RefCounted



const PATH: String = "user://tonight.cfg"
const OF: Dictionary = {
	"run": ["perks", "opened", "level_def", "charms", "items", "pairs", "sets", "sold", "extra", "only", "ease_", "fell", "fell_twice", "savings", "bought", "level", "xp", "coins", "zeds", "pending", "skips", "time", "stage_i", "loops", "kills", "kills_minute", "boss_kills", "chests", "shrines", "evolved", "longest_air", "trail", "paid", "_priced", "_came_with", "_spent", "stage_time"],
	"night": ["add", "mul", "wished", "seen", "doors", "quick", "_more"],
	"vow": ["alone", "lit_up"],
	"quirk": ["streak", "grudge", "coal"],
	"choir": ["friends"],
	"gadget": ["id", "used"],
	"moon": ["pulls", "caught_total"],
	"tides": ["_bites", "_hopped"],
	"odd": ["_paid", "_walked", "_change"],
}



static func pack(run: Run) -> Dictionary:
	var d: Dictionary = {"version": Edition.version(), "hero": run.hero.data["id"], "seed": run.seed_, "rng": run.rng.state, "dice": run.night.rng.state, "hp": run.hero.hp, "cars": run.quirk.train.cars, "lambs": run.quirk.flock.many, "best_speed": run.hero.best_speed}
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
	return d if d is Dictionary and (d as Dictionary).get("version", "") == Edition.version() and Db.HEROES.any(func(h: Dictionary) -> bool: return h["id"] == d["hero"]) else {}


static func drop() -> void:
	for p: String in [PATH, PATH + ".bak"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
