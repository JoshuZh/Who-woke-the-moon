class_name Knacks
extends RefCounted



const FROM: int = 4
const ALL: Array[Dictionary] = [
	{"id": "encore", "name": "Encore", "what": "Every third time, it goes off twice"},
	{"id": "giant", "name": "Big Finish", "what": "Every fifth time, it is huge and hits three times as hard"},
	{"id": "thump", "name": "Bad Landing", "what": "Goes off twice, at once, whenever you smash down"},
	{"id": "temper", "name": "Bad Temper", "what": "Twice as fast while you are under half your health"},
	{"id": "showoff", "name": "Show-off", "what": "A third bigger and stronger while you are going fast"},
	{"id": "payback", "name": "Payback", "what": "Goes off three times when something hurts you"},
	{"id": "crowd", "name": "Stage Fright", "what": "Hits harder the more foes stand round you, up to double"},
	{"id": "nemesis", "name": "Boss Allergy", "what": "Hits twice as hard while a boss is awake"},
]


static func named(id: String) -> Dictionary:
	return ALL[maxi(0, Db.at(ALL, id))]


static func has(w: Dictionary, id: String) -> bool:
	return (w.get("knacks", []) as Array).has(id)



static func ready_for(w: Dictionary) -> bool:
	return (w.get("knacks", []) as Array).size() < (2 if w["evo"] else 1 if int(w["level"]) >= FROM else 0)



static func pick(w: Dictionary, rng: RandomNumberGenerator) -> String:
	var a: Array = ALL.filter(func(d: Dictionary) -> bool: return not has(w, d["id"]))
	return a[rng.randi() % a.size()]["id"]



static func words(w: Dictionary) -> String:
	return ". ".join((w.get("knacks", []) as Array).map(func(id: String) -> String: return "%s: %s" % [named(id)["name"], (named(id)["what"] as String).to_lower()]))



static func might(w: Dictionary, run: Run) -> float:
	var m: float = float(w.get("swell", 1.0))
	for id: String in w.get("knacks", []):
		match id:
			"showoff": m *= 1.33 if run.hero.v_flat() > float(run.stat["speed"]) * 1.12 else 1.0
			"crowd": m *= 1.0 + minf(1.0, run.horde.nearest_n(run.hero.pos, 7.0, 16).size() / 16.0)
			"nemesis": m *= 2.0 if run.boss != null else 1.0
	return m


static func reach(w: Dictionary, run: Run) -> float:
	return (1.5 if float(w.get("swell", 1.0)) > 1.0 else 1.0) * (1.33 if has(w, "showoff") and run.hero.v_flat() > float(run.stat["speed"]) * 1.12 else 1.0)
