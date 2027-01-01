class_name Bargains
extends RefCounted


const OWN: int = 41
const DEAL_BASE: float = 0.22
const DEAL_CLEAN: float = 0.20
const DEAL_FAST: float = 0.07
const DEAL_ALONE: float = 0.05
const DARK: = Vector2(7.0, 46.0)

var run: Run
var horde: Horde
var lit: int = 1
var _cards: float = 0.0
var _stolen: float = 0.0
var _t: Dictionary = {}


func setup(r: Run) -> void:
	run = r
	horde = r.horde


func has(id: String) -> bool:
	return run.items.has(id)



func count(r: int) -> int:
	var c: int = 0
	for i: String in run.items:
		c += int(int(Db.item(i)["r"]) == r)
	return c



func offer(r: int) -> PackedStringArray:
	var bag: Array = Db.ITEMS.filter(func(d: Dictionary) -> bool: return d["r"] == r and not d.has("scarce") and (not run.items.has(d["id"]) or run.rng.randf() < 0.35))
	var a: PackedStringArray = []
	if r == Db.DEVIL:
		for kind: int in 3:
			var some: Array = bag.filter(func(d: Dictionary) -> bool: return int(d.get("deal", 0)) == kind)
			if some.is_empty():
				continue
			var d: Dictionary = some[run.rng.randi() % some.size()]
			bag.erase(d)
			a.append(d["id"])
	while a.size() < 3 and not bag.is_empty():
		a.append(bag.pop_at(run.rng.randi() % bag.size())["id"])
	if r == Db.DEVIL and a.size() == 3 and run.rng.randf() < 0.15:
		a[2] = "stamp"
	return a


var alone: int = 0
var lit_up: int = 0



func chance(clean: bool, fast: bool = false) -> float:
	return DEAL_BASE + DEAL_CLEAN * float(clean) + DEAL_FAST * float(fast) + DEAL_ALONE * clampi(alone, -1, 4)



func odds_now() -> Array[float]:
	if Edition.demo() or run.here().has("end"):
		return [0.0, 0.0]
	var c: float = chance(run.boss != null and not run.hurt_in_boss, run.boss != null and run.boss_time <= run.fast_goal())
	var l: float = 0.0 if run.night.sum("dark") > 0.0 else light()
	return [c * (1.0 - l), c * l]



func visitor(clean: bool) -> String:
	if run.rng.randf() >= chance(clean, run.was_fast()):
		alone += 1
		return ""
	alone = -1
	return "angel" if run.rng.randf() < light() else "deal"



func light() -> float:
	return clampf(0.5 + 0.12 * (lit_up - run.sold), 0.15, 0.85)


func power() -> float:
	var p: float = 1.0
	if has("horns"):
		p += 0.16 * run.much("horns") * count(Db.DEVIL)
	if has("nightcap"):
		p += 0.02 * run.much("nightcap") * run.pages.size()
	if has("moonkey"):
		p += 0.25 * (run.much("moonkey") - 1)
	if has("cardhouse"):
		p += 1.4 * run.much("cardhouse") * built()
	if has("stolenhour") and _stolen > 0.0:
		p += 0.5 * run.much("stolenhour")
	if has("badteeth") and run.hero.hp >= run.stat["hp"] * 0.985:
		p += 0.6 * run.much("badteeth")
	return p



func built() -> float:
	return clampf(_cards / 30.0, 0.0, 1.0)



func recount(s: Dictionary) -> void:
	if has("stardust"):
		var c: int = count(Db.ANGEL) * run.much("stardust")
		s["hp"] *= 1.0 + 0.16 * c
		s["haste"] *= 1.0 + 0.1 * c
	if has("warmmilk"):
		s["regen"] += s["hp"] * 0.004 * run.much("warmmilk")
	if has("moonkey") and run.arms != null:
		for w: Dictionary in run.arms.slots:
			if not w["evo"]:
				w["evo"] = true
				run.evolved += 1
				run.heard.emit("evolve", run.evolved)
	dark()


func arrived() -> void:
	lit = maxi(1, run.much("nightlight"))
	if has("bookmark") and run.trail.size() > 0 and not run.resuming:
		run.skips += 2 * run.much("bookmark")
	dark()


func dark() -> void:
	if not has("blackcandle") or run.world == null:
		return
	var f: Vector4 = run.here()["fog_range"]
	RenderingServer.global_shader_parameter_set("fog_range", Vector4(DARK.x, DARK.y, maxf(f.z, 0.94), f.w))



func taken(d: float, air: bool) -> float:
	if has("crackedmirror"):
		d *= 1.5
	if has("cardhouse"):
		d *= 1.2
		if _cards > 8.0:
			run.say("The house of cards falls down")
			horde.burst(run.hero.pos + Vector3(0, 1.4, 0), 1, 18, 8.0, Color("fff6e4"), 0.24, 0.8)
		_cards = 0.0
	if has("wings") and air:
		d *= pow(0.5, run.much("wings"))
	return d



func gets_up() -> bool:
	if not has("nightlight") or lit <= 0:
		return false
	lit -= 1
	run.say("The night light was still on. Up you get")
	return true


func died() -> void:
	if has("badteeth") and run.hero.alive:
		run.hero.heal(1.0 * run.much("badteeth"))


func skill() -> void:
	if has("stolenhour"):
		stop(2.0 + run.much("stolenhour"))
		_stolen = 2.0 + run.much("stolenhour")



func stop(secs: float) -> void:
	horde.daze(run.hero.pos, 60.0, secs, secs + 0.5)
	horde.clear_bolts(run.hero.pos, 40.0)
	run.fx.ring(run.hero.pos, 34.0, Color("d8b0ff"), 1.0)
	Sfx.busy("gong", 0.6, -6.0)


func bounced(at: Vector3) -> void:
	if has("ticket"):
		var r: float = 7.0 * run.stat["size"]
		horde.area(at, r, 140.0 * run.much("ticket") * run.item_power(), OWN, 16.0)
		run.fx.ring(at, r, Color("ff9aa8"), 0.45)


func _due(id: String, dt: float, secs: float) -> bool:
	if not has(id):
		return false
	_t[id] = float(_t.get(id, secs * 0.5)) - dt
	if _t[id] > 0.0:
		return false
	_t[id] = secs
	return true


func step(dt: float) -> void:
	var h: Hero = run.hero
	if has("contract"):
		run.coins = maxf(0.0, run.coins - dt * (1.0 + run.coins * 0.006))
	if has("nightfuel"):
		if run.co == null or run.co.host:
			run.extra += dt * 0.5
		elif _due("nightfuel", dt, 4.0):
			run.co.stir(2.0)
	if not h.alive:
		return
	_stolen -= dt
	_cards += dt
	if _due("blackcandle", dt, 0.5):
		horde.area(h.pos, 9.0 * run.stat["size"], 26.0 * run.much("blackcandle") * run.item_power(), 60, 0.0)
		for k: int in 2:
			var a: float = randf() * TAU
			horde.burst(h.pos + Vector3(sin(a), 0.05, cos(a)) * randf_range(3.0, 9.0), 2, 2, 2.0, Color("b04aff"), 0.26, 0.7)
	if has("redshoes") and h.v_flat() > 5.0 and _due("redshoes", dt, 0.22):
		horde.area(h.pos, 2.5, 60.0 * run.much("redshoes") * run.item_power(), OWN, 7.0)
	if _due("buttondoll", dt, 1.0):
		for id: int in horde.nearest_n(h.pos, 18.0, 10 * run.much("buttondoll")):
			var at: Vector3 = horde.foe_pos(id)
			var pins: int = 3 * run.much("buttondoll") if run.boss != null and id == run.boss.id else 1
			horde.strike(id, 90.0 * pins * run.item_power(), OWN, 0.0)
			run.fx.path(PackedVector3Array([at + Vector3(0.3, 3.2, 0.2), at]), Color("ff4a6a"), 0.22)
	if _due("harp", dt, 5.0):
		horde.daze(h.pos, (8.0 + 4.0 * run.much("harp")) * run.stat["size"], 1.5, 2.5)
		run.fx.ring(h.pos, (8.0 + 4.0 * run.much("harp")) * run.stat["size"], Color("ffe9a0"), 0.8)
		Sfx.busy("shrine", 1.4, -9.0)
	if _due("choir", dt, 2.0):
		_light(h.pos)
	if _due("bedknob", dt, 20.0):
		stop(minf(10.0, 2.0 + 2.0 * run.much("bedknob")))
		run.say("The time stands still")



func _light(from: Vector3) -> void:
	var best: int = -1
	var most: float = 0.0
	for id: int in horde.nearest_n(from, 24.0, 40):
		var hp: float = horde.foe_left(id)
		if hp > most:
			most = hp
			best = id
	if best < 0:
		_t["choir"] = 0.3
		return
	var at: Vector3 = horde.foe_pos(best)
	horde.strike(best, 170.0 * run.much("choir") * run.item_power(), OWN, 0.0)
	horde.area(at, 3.0 * run.stat["size"], 60.0 * run.much("choir") * run.item_power(), OWN, 6.0)
	run.fx.path(PackedVector3Array([at + Vector3(0, 22, 0), at]), Color("fff4c0"), 0.4)
	run.fx.ring(at, 3.0 * run.stat["size"], Color("fff4c0"), 0.4)
	Sfx.busy("evolve", 1.8, -14.0)
