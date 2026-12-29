class_name Run
extends Node3D


signal offers_ready
signal dump_ready
signal pick_ready
signal stirred
signal said(words: String)
signal shouted(words: String, small: String)
signal got_item(id: String)
signal paired(pair: Dictionary)
signal turned(set_: Dictionary)
signal boss_came(name_: String, title: String)
signal boss_gone
signal ended(won: bool)
signal stage_left
signal downed
signal woken
signal hurried
signal heard(what: String, n: float)
signal moon_caught(times: int)
signal blamed(who: String, n: int)


const RARE_W: PackedFloat32Array = [73.0, 22.4, 4.0, 0.6]
const BIG_W: PackedFloat32Array = [0.0, 70.0, 25.0, 5.0]
const GOLD: float = 0.38
const GOLD_COST: float = 7.5
const BURNS: float = 0.33
const BOLTS: int = 6

var horde: = Horde.new()
var world: World
var hero: Hero
var arms: Arsenal
var fx: Fx
var boss: Boss
var rng: = RandomNumberGenerator.new()
var level_def: Dictionary = Db.LEVELS[1]
var perks: Dictionary = {}
var opened: Dictionary = {}
var seed_: int = 1

var stat: Dictionary = {}
var charms: Array[Dictionary] = []
var items: Dictionary = {}
var pairs: Dictionary = {}
var sets: Dictionary = {}
var gifts: Dictionary = {}
var sold: int = 0
var _basket: Vector3 = Vector3.ZERO
var visitor: String = ""
var loud: float = 0.0
var night: = Tonight.new()
var vow: Bargains
var extra: float = 0.0
var pages: Dictionary = {}
var relics: bool = false
var pals: Pals
var _old_friends: PackedStringArray = []
var movers: Movers
var moon: Gaze
var tides: Tides
var paid: int = 0
var _likes: PackedStringArray = []
var only: String = ""
var high: float = 0.0
var _tip: float = -1.0
var _bye: float = 0.0
var _left: Callable
var _hands: float = 2.0
var ease_: float = 0.0
var _rival: float = 6.0
var _heard_good: bool = false
var first_nights: bool = false
var _told: bool = false
var fell_twice: bool = false
var _lead: String = ""
var moonlit: float = 0.0
var _encore: float = 0.0
var fell: bool = false
var _reel: float = 60.0
var kept_: Dictionary = {}
var _slept: bool = false
var _thin: float = 0.0
var _tip2: float = -1.0
var _shade_left: float = 0.0
var choir: Choir
var toys: Toys
var odd: Oddments
var quirk: Quirk
var nov: Novelties
var pests: Pests
var tune: float = 0.0
var savings: int = 0
var bought: int = 0
var offers: Array[Dictionary] = []
var picks: PackedStringArray = []
var level: int = 1
var xp: float = 0.0
var coins: float = 0.0
var zeds: float = 0.0
var pending: int = 0
var skips: int = 3

var time: float = 0.0
var stage_i: int = 0
var stage_time: float = 0.0
var loops: int = 0
var kills: int = 0
var kills_minute: int = 0
var gates_list: PackedStringArray = []
var gadget: Gadget
var _stands: int = 0
var kills_here: int = 0
var boss_time: float = 0.0
var boss_kills: int = 0
var chests: int = 0
var shrines: int = 0
var evolved: int = 0
var longest_air: float = 0.0
var hurt_in_boss: bool = false
var over: bool = false
var lesson: bool = false
var hurt_by: String = ""
var _woke: int = 0
var trail: PackedStringArray = []
var ways: Dictionary = {}
var news: PackedStringArray = []
var co: Coop
var boss_kind: int = 12
var met: Dictionary = {}
var only_boss: String = ""
var to: String = ""
var whee: float = 0.0
var things: Array[Dictionary] = []
var prompt: String = ""
var prompt_ok: bool = true
var gate: Dictionary = {}
var called: bool = false
var hits_seen: int = 0

var _spawn: float = 0.0
var _event: float = 95.0
var _minute: float = 0.0
var _shake: float = 0.0
var _cuckoo: float = 0.0
var _plug: float = 0.0
var _snooze: float = 0.0
var _hits: float = 0.0
var _fight: Dictionary = {}
var _pool: Dictionary = {}
var _discs: Array = []
var _open_t: float = 0.0
var _kazoo: float = 0.0
var _crank: float = 0.0
var _net: float = 0.0
var _shine: float = 0.0
var _snow: float = 0.0
var _note: float = 0.0
var _sting: float = 0.0
var _trail_t: float = 0.0
var _loaf: Dictionary = {}


func start(hero_id: String, lvl: Dictionary, own_perks: Dictionary, own_open: Dictionary, s: int, kept: Dictionary = {}) -> void:
	seed_ = s
	rng.seed = s
	level_def = lvl
	perks = own_perks
	opened = own_open
	skips = 3 + star("skip") + star("basket")
	for i: int in Db.FOES.size():
		horde.define(i, Db.FOES[i])
	hero = Hero.new()
	hero.setup(self, Db.hero(hero_id))
	add_child(hero)
	hero.died.connect(_dead)
	arms = Arsenal.new()
	arms.setup(self)
	add_child(arms)
	movers = Movers.new()
	movers.setup(self)
	add_child(movers)
	moon = Gaze.new()
	moon.setup(self)
	add_child(moon)
	choir = Choir.new()
	choir.setup(self)
	choir.friends = _old_friends
	add_child(choir)
	pals = Pals.new()
	pals.setup(self)
	add_child(pals)
	gadget = Gadget.new()
	gadget.setup(self)
	add_child(gadget)
	toys = Toys.new()
	toys.setup(self)
	vow = Bargains.new()
	vow.setup(self)
	odd = Oddments.new()
	odd.setup(self)
	add_child(odd)
	quirk = Quirk.new()
	quirk.setup(self)
	add_child(quirk)
	tides = Tides.new()
	tides.setup(self)
	nov = Novelties.new()
	nov.setup(self)
	pests = Pests.new()
	pests.setup(self)
	add_child(nov)
	add_child(toys)
	night.setup(self)
	arms.add(hero.data["weapon"], 3 if star("eye2") > 0 and not lesson else 1)
	if kept.is_empty() and not lesson:
		if star("two") > 0:
			_second_weapon()
		coins += 8.0 * star("purse")
		if star("charm") > 0:
			var bag: Array = Db.CHARMS.filter(func(c: Dictionary) -> bool: return not c.has("dare") or opened.has(c["dare"]))
			_charm(bag[rng.randi() % bag.size()]["id"])
	recount()
	if star("tailf") > 0 and kept.is_empty() and not lesson and only.is_empty():
		give(random_item())
	hero.hp = stat["hp"]
	if co == null and kept.is_empty() and not lesson:
		pending += int(full("haste")) + 2 * star("downhill")
		if full("dmg"):
			(arms.slots[0]["knacks"] as Array).append(Knacks.pick(arms.slots[0], rng))
	World.warm(["angel", "deal", "gate"] + Array(Db.STAGES).map(func(d: Dictionary) -> String: return "gate_" + str(d["id"])))
	if not kept.is_empty():
		Keep.unpack(self, kept)
	_stage()



func _second_weapon() -> void:
	var bag: Array = Db.WEAPONS.filter(func(d: Dictionary) -> bool: return can_have(d) and Edition.has_weapon(d["id"]) and d["id"] != hero.data["weapon"])
	if not bag.is_empty():
		arms.add(bag[rng.randi() % bag.size()]["id"])




func _stage() -> void:
	if world != null:
		world.queue_free()
		remove_child(world)
		fx.queue_free()
		remove_child(fx)
	for t: Dictionary in things:
		(t["node"] as Node).queue_free()
	things.clear()
	gate = {}
	called = false
	_heard_good = false
	_said.clear()
	if boss != null:
		boss.own.gone()
	boss = null
	_fight = {}
	_pool = {}
	_loaf_gone(false)
	if co != null:
		horde.set_role(false, false)
	horde.clear_foes(true)
	horde.vacuum()
	horde.seed(seed_ * 31 + stage_i + loops * 7)
	world = World.new()
	add_child(world)
	world.build(Db.STAGES[stage_i], seed_ * 13 + stage_i * 101 + loops * 977, horde)
	fx = Fx.new()
	add_child(fx)
	fx.setup(world)
	_layers()
	_stands = 0
	_leap = INF
	for s: Dictionary in world.spots:
		var t: Dictionary = _thing(s["kind"], s["at"], s["yaw"])
		if s.get("free", false):
			t["free"] = true
		if (world.tiers.size() > 0 or not world.stair.is_empty()) and s["at"].y > horde.ground(s["at"].x, s["at"].z) + 6.0:
			t["high"] = true
	if world.spring_at != Vector3.INF and not Edition.demo() and here()["id"] != "over":
		_thing("moonspring", world.spring_at, atan2(- world.spring_at.x, - world.spring_at.z))
	_thing("gong", world.gong_at, atan2(- world.gong_at.x, - world.gong_at.z))
	if not pages.has(here()["id"]):
		_thing("page", world.page_at, 0.0)
	if world.door_at != Vector3.INF:
		_thing("oddoor", world.door_at, atan2(- world.door_at.x, - world.door_at.z))
	movers.gather()
	choir.gather()
	moon.gather()
	hero.gravity = float(here().get("gravity", 1.0)) * night.rule("gravity")
	hero.put(Vector3(0, horde.ground(0, 0), 0))
	horde.set_hero(0, hero.pos, Vector3.ZERO, true)
	toys.gather()
	odd.gather()
	quirk.gather()
	nov.gather()
	pests.gather()
	gadget.gather()
	arms.gather()
	vow.arrived()
	night.arrived()
	if co != null:
		co.arrived()
	if savings > 0:
		coins += savings
		say("The pig pays you back: %d coins" % savings)
		savings = 0
	_price()
	stage_time = 0.0
	kills_here = 0
	boss_time = 0.0
	_told = false
	if trail.size() > 0 or loops > 0:
		if full("regen"):
			hero.hp = float(stat["hp"])
		if full("xp") and co == null:
			pending += 1
			level += 1
	if full("coins"):
		nov.free_left += 1
	boss_kind = _who()
	_tip = 5.0 if not trail.has(here()["id"]) and not lesson else -1.0
	_tip2 = -1.0
	_shade_left = 15.0
	_slept = false
	_thin = 0.0
	_bye = 4.0 if trail.size() > 0 or loops > 0 else 0.0
	_left = Callable()
	_event = 50.0 if trail.size() > 0 or loops > 0 else 95.0
	trail.append(Db.STAGES[stage_i]["id"])
	shouted.emit(Db.STAGES[stage_i]["name"], Db.STAGES[stage_i]["line"])



func _who() -> int:
	var hat: PackedInt32Array = []
	for k: int in here()["bosses"]:
		if Db.FOES[k]["id"] == only_boss:
			return k
		hat.append(k)
		if not met.has(Db.FOES[k]["id"]):
			hat.append(k)
	return hat[0] if Edition.demo() else hat[absi(hash([seed_, stage_i, loops])) % hat.size()]


func here() -> Dictionary:
	return Db.STAGES[stage_i]




func ways_on() -> PackedStringArray:
	var a: PackedStringArray = []
	for id: String in here()["next"]:
		if (not Db.STAGES[Db.stage_at(id)].has("how") or ways.has(id)) and not trail.has(id):
			a.append(id)
	if a.is_empty():
		a = _elsewhere()
	if here()["id"] == "far" and sold >= 1 and not trail.has("under"):
		a.append("under")
	if a.is_empty():
		a.append("again")
	return a



func _elsewhere() -> PackedStringArray:
	var known: Array[String] = []
	var strange: Array[String] = []
	for s: Dictionary in Db.STAGES:
		if not trail.has(s["id"]) and not s.has("secret"):
			(strange if s.has("how") and not ways.has(s["id"]) else known).append(s["id"])
	var from: Array[String] = known if not known.is_empty() else strange
	from.sort_custom(func(x: String, y: String) -> bool: return hash([x, seed_, trail.size()]) < hash([y, seed_, trail.size()]))
	return PackedStringArray(from.slice(0, 3))




func gates_for(list: PackedStringArray) -> PackedStringArray:
	var ways_: Array = Array(list).filter(func(id: String) -> bool: return not id in ["again", "under"])
	if ways_.size() < 2 or Edition.demo():
		return list
	for k: int in range(ways_.size() - 1, 0, -1):
		var j: int = rng.randi() % (k + 1)
		var x: String = ways_[k]
		ways_[k] = ways_[j]
		ways_[j] = x
	var free: int = 1 + int(was_fast()) + int(was_crowd())
	var out: PackedStringArray = []
	for k: int in ways_.size():
		if k < free:
			out.append(ways_[k])
		elif k == 1 + int(was_fast()) and not was_crowd() or was_fast():
			out.append(ways_[k] + ":crowd")
		else:
			out.append(ways_[k] + ":fast")
	for id: String in ["under", "again"]:
		if list.has(id):
			out.append(id)
	return out



func ways_open() -> int:
	return Array(ways_on()).filter(func(id: String) -> bool: return not id in ["again", "under"]).size()



func fast_goal() -> float:
	return FAST[mini(trail.size() - 1, FAST.size() - 1)]
func crowd_need() -> int:
	return roundi(CROWD[mini(trail.size() - 1, CROWD.size() - 1)] * (co.crowd() if co != null else 1.0) / 10.0) * 10
func was_fast() -> bool:
	return boss_time <= fast_goal()
func was_crowd() -> bool:
	return kills_here >= crowd_need()


func next_stage(id: String = "") -> void:
	if id.is_empty():
		id = ways_on()[0]
	to = ""
	if id == "again":
		stage_i = 0
		loops += 1
		trail = []
	else:
		stage_i = Db.stage_at(id)
	over = false
	hero.heal(stat["hp"] * 0.5)
	kept_ = Keep.pack(self) if co == null else {}
	_stage()
	if here()["id"] == "far":
		heard.emit("stage4", 1)



func _layers() -> void:
	for d: Node in _discs:
		d.queue_free()
	_discs.clear()
	for i: int in Db.FOES.size():
		if Db.FOES[i]["id"] in ["moon", "sun"]:
			continue
		var m: ShaderMaterial = World.skin(Db.FOES[i]["id"]).duplicate()
		m.set_shader_parameter("bounce", Db.FOES[i].get("bounce", 0.06))
		m.set_shader_parameter("rolls", Db.FOES[i]["move"] == Db.Mv.ROLLER and not Db.FOES[i].has("slides"))
		m.set_shader_parameter("swing", 0.55 if Db.FOES[i]["move"] == Db.Mv.BOSS else 0.75)
		var few: Mesh = World.low(Db.FOES[i]["id"])
		_layer(1100 + i, World.model(Db.FOES[i]["id"]) if few == null or Db.FOES[i]["move"] == Db.Mv.BOSS or not Options.get_value("light") else few, m, few == null)
		_layer(1300 + i, few, m, false)
		_layer(1500 + i, World.low(Db.FOES[i]["id"], true) if Options.get_value("shadows") else null, m, true, true)
	for i: int in Arsenal.SHOTS.size():
		var n: String = Arsenal.SHOTS[i]
		if CLOUDS.has(n):
			var s: ShaderMaterial = Fx.flat_material(world, 4)
			s.set_shader_parameter("one", false)
			s.set_shader_parameter("tint", CLOUDS[n])
			_layer(100 + i, Fx.disc(), s, false)
		else:
			var m: ShaderMaterial = World.skin(n).duplicate()
			m.shader = preload("res://art/shot.gdshader")
			m.set_shader_parameter("hum", 1.0)
			_layer(100 + i, World.model(n), m, false)
	for i: int in BOLTS:
		var m: = ShaderMaterial.new()
		m.shader = preload("res://art/glow.gdshader")
		m.set_shader_parameter("long", 1.5 if i == 0 or i == 2 else 1.0)
		_over(m, preload("res://art/glow_over.gdshader"))
		_layer(200 + i, Fx.burr(), m, false)
	var small: PackedStringArray = ["star", "star", "star", "coin", "heart", "magnet", "zed"]
	for i: int in small.size():
		var m: ShaderMaterial = World.skin(small[i]).duplicate()
		m.set_shader_parameter("hum", 1.0)
		if i in [1, 2]:
			m.set_shader_parameter("tint", [Color(0.75, 1.15, 0.6), Color(1.7, 0.62, 0.95)][i - 1])
		_layer(300 + i, World.model(small[i]), m, false)
	var quad: = QuadMesh.new()
	for i: int in 3:
		if i == 1:
			var m: ShaderMaterial = World.skin("chunk").duplicate()
			m.set_shader_parameter("hum", 1.0)
			_layer(401, World.model("chunk"), m, false)
			continue
		var m: = ShaderMaterial.new()
		m.shader = preload("res://art/bit.gdshader")
		m.set_shader_parameter("kind", i)
		_layer(400 + i, quad, m, false)
	var nm: = ShaderMaterial.new()
	nm.shader = preload("res://art/number.gdshader")
	nm.set_shader_parameter("digits", preload("res://art/digits.png"))
	nm.render_priority = 5
	_layer(500, quad if Options.get_value("numbers") else null, nm, false)
	var z: ShaderMaterial = Fx.flat_material(world, 0)
	z.set_shader_parameter("one", false)
	z.render_priority = 2
	_over(z, preload("res://art/flat_over.gdshader"))
	_layer(600, Fx.disc(), z, false)
	var pole: = CylinderMesh.new()
	pole.top_radius = 1.0
	pole.bottom_radius = 1.0
	pole.height = 1.0
	pole.radial_segments = 20
	pole.rings = 1
	pole.cap_top = false
	pole.cap_bottom = false
	var orb: = SphereMesh.new()
	orb.radial_segments = 24
	orb.rings = 14
	orb.radius = 1.0
	orb.height = 2.0
	for i: int in 2:
		var m: = ShaderMaterial.new()
		m.shader = preload("res://art/skybeam.gdshader")
		m.set_shader_parameter("ball", i == 1)
		m.render_priority = 2
		_over(m, preload("res://art/skybeam_over.gdshader"))
		_layer(601 + i, pole if i == 0 else orb, m, false)



func _over(m: ShaderMaterial, shader: Shader) -> void:
	var o: ShaderMaterial = m.duplicate()
	o.shader = shader
	o.render_priority = 3
	m.next_pass = o


func _layer(n: int, mesh: Mesh, m: Material, shadow: bool, only: bool = false) -> void:
	if mesh == null:
		horde.set_mesh(n, RID(), RID())
		return
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.custom_aabb = AABB(Vector3(-240, -50, -240), Vector3(480, 200, 480))
	var mi: = MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if only:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	add_child(mi)
	_discs.append(mi)
	horde.set_mesh(n, mm.get_rid(), mi.get_instance())






func full(perk: String) -> bool:
	return star("f_" + perk) > 0



func star(id: String) -> int:
	return int(perks.get(id, 0))


func deep() -> int:
	return maxi(0, trail.size() - 1)
func steep(by: float) -> float:
	return pow(1.0 + by * float(level_def.get("later", 1.0)), deep())
func minutes() -> float:
	return maxf(0.0, time + extra) / 60.0 * float(level_def["pace"]) * night.rule("pace")
func mood() -> float:
	return minutes() / Db.MOOD_MIN + loops * 1.5

func moods() -> int:
	return int(mood())
func rouse(by: float) -> float:
	return pow(1.0 + by * lerpf(1.0, float(level_def.get("later", 1.0)), 0.5), moods())
func mood_name() -> String:
	if boss != null and here()["id"] == "far":
		return "Furious"
	return Db.MOODS[mini(int(mood()), Db.MOODS.size() - 1)]
func foe_hp() -> float:
	var m: float = minutes()
	return (0.96 + m * 0.19 + m * m * 0.054 + m * m * m * 0.0075) * float(level_def["hp"]) * pow(2.1, loops) * steep(0.3) * rouse(0.14) * night.rule("hp") * (co.tough() if co != null else 1.0) * (1.35 if items.has("wrongname") else 1.0)
func foe_dmg() -> float:
	return bite() * (1.0 + 0.15 * ease_) * (lerpf(0.78, 1.0, clampf(time / 300.0, 0.0, 1.0)) if float(level_def["dmg"]) > 1.1 else 1.0)

func bite() -> float:
	return (0.8 + minutes() * 0.085) * float(level_def["dmg"]) * (1.0 + loops * 0.5) * steep(0.21) * rouse(0.1) * night.rule("dmg")



func power() -> float:
	var p: float = stat["dmg"] * (tides.power() if tides != null else 1.0)
	if items.has("flipflops"):
		p *= 1.0 + much("flipflops") * (0.024 if pairs.has("odd") else 0.012) * hero.v_flat() * (2.0 if hero.vel.y < -1.5 and hero.grounded else 1.0)
	if star("gallop") > 0:
		p *= 1.0 + 0.01 * minf(20.0, hero.v_flat())
	if star("giant") > 0:
		p *= 1.0 + stat["hp"] / 1500.0
	if star("beam") > 0 and moonlit > 0.0:
		p *= 1.3
	return p * odd.power() * vow.power() * gadget.power() * quirk.power() * nov.power() if nov != null else p



func item_power() -> float:
	return power() * 0.75



func skill_power() -> float:
	return power() * 0.88



func recount() -> void:
	_likes = likes()
	var s: Dictionary = Db.BASE.duplicate()
	for k: String in hero.data["stats"]:
		s[k] += float(hero.data["stats"][k])
	for p: String in perks:
		if Stars.has(p) and not str(Stars.ALL[p][8]).is_empty():
			s[Stars.ALL[p][8]] += float(Stars.ALL[p][9]) * int(perks[p])
	s["jumps"] += star("bit")
	s["hp"] += 15.0 * star("lunch") * maxi(0, trail.size() - 1)
	for c: Dictionary in charms:
		var d: Dictionary = Db.charm(c["id"])
		s[d["stat"]] += c["sum"]
		if d.has("extra"):
			s[d["extra"][0]] += c["sum"] * float(d["extra"][1])
	for i: String in items:
		var add: Dictionary = Db.item(i).get("add", {})
		for k: String in add:
			s[k] += float(add[k]) * worth(i)
	if items.has("oddbutton"):
		var all: int = 0
		for i: String in items:
			all += int(int(items[i]) == 1)
		s["dmg"] += 0.02 * much("oddbutton") * all
	if items.has("growth"):
		s["hp"] += 2.0 * level * much("growth")
		s["size"] += 0.005 * level * much("growth")
	if items.has("pancakes"):
		s["hp"] += 3.0 * much("pancakes") * mini(kills / 60, 40)
	_together(s)
	for i: String in items:
		var mul: Dictionary = Db.item(i).get("mul", {})
		for k: String in mul:
			var by: float = mul[k]
			s[k] *= by if by < 1.0 else 1.0 + (by - 1.0) * much(i)
	if vow != null:
		vow.recount(s)
	night.recount(s)
	if quirk != null:
		quirk.recount(s)
	if choir != null:
		choir.add_to(s)
	if tides != null:
		tides.add_to(s)
	if items.has("wolfpelt"):
		s["armor"] = 0.0
		s["shield"] = 0.0
		s["evade"] = 0.0
	if items.has("badteeth"):
		s["regen"] = 0.0
	s["hp"] = maxf(10.0, s["hp"])
	s["speed"] = minf(s["speed"], 22.0)
	s["regen"] = minf(s["regen"], 1.5) + maxf(0.0, s["regen"] - 1.5) * 0.35
	s["haste"] = minf(s["haste"], 9.0)
	s["size"] = minf(s["size"], 5.0)
	s["evade"] = minf(s["evade"], 0.6)
	s["shield"] = minf(s["shield"], 0.3)
	var had: float = stat.get("hp", s["hp"])
	stat = s
	if hero != null:
		hero.hp = hero.hp + s["hp"] - had if s["hp"] > had else minf(hero.hp, s["hp"])
	var n: Callable = func(id: String) -> int: return much(id)
	var odds: Callable = func(id: String) -> float: return Db.odds(id, much(id))
	var held: bool = tides != null and tides.held()
	horde.set_mods({"crit": s["crit"], "critmul": s["critmul"], "burn": minf(0.9, 0.04 * star("heat") + (1.0 - pow(0.92, n.call("matches"))) * (3.0 if held else 1.0) + (0.15 if pairs.has("movie") else 0.0)), "burn_dps": 9.0 * s["dmg"], "chill": minf(0.9, 0.04 * star("ice") + odds.call("lolly") * (2.0 if held else 1.0) + (0.15 if pairs.has("freeze") else 0.0)), "stun": (0.08 if pairs.has("stage") else 0.0),
		"spark": 0.04 * star("bolt") + odds.call("jumper"), "spark_mul": 0.6, "spark_n": 3 + n.call("jumper") / 2 + (3 if pairs.has("freeze") else 0), "boom": 0.1 * star("bang") + odds.call("popcorn"), "boom_mul": (1.0 + 0.3 * n.call("popcorn")) * (2.0 if pairs.has("movie") else 1.0),
		"shot_home": 1.0 if held and n.call("fridge") > 0 else 1.0 - pow(0.5, n.call("fridge")), "shot_bounce": star("loop") + n.call("superball") + (2 if pairs.has("pinball") else 0), "shot_grow": 0.55 * n.call("yeast"), "shot_boom": minf(0.9, odds.call("pepper") * (2.0 if pairs.has("lava") else 1.0) * (2.0 if held else 1.0)),
		"fresh": 0.4 * star("scare"), "skewer": minf(1.0, 0.35 * n.call("cocktail")), "boss": s["boss"], "execute": minf(0.25, 0.03 * star("boo") + 0.1 * n.call("vinyl")), "coin": 0.15 * WORTH, "coin_mul": s["coins"], "heart": 0.0012, "fork": minf(0.95, 0.12 * star("swarm") + odds.call("prism") * (3.0 if held else 1.0) * (2.0 if pairs.has("salad") else 1.0)), "magnet": s["magnet"] * (2.6 if gate.has("node") and boss == null else 1.0), "knock": s["knock"]})
	if pals != null:
		pals.recount()
	if toys != null:
		toys.recount()
	if odd != null:
		odd.recount()



func likes() -> PackedStringArray:
	var o: PackedStringArray = PackedStringArray(Db.LIKES.get(hero.data["id"], []))
	var w: String = _kind_of_weapon()
	if not w.is_empty() and not o.has(w):
		o.append(w)
	return o


func _grown(w: Dictionary) -> int:
	return int(w["level"]) + 20 * int(w["evo"])


func _kind_of_weapon() -> String:
	var best: Dictionary = {}
	if arms != null:
		for w: Dictionary in arms.slots:
			if best.is_empty() or _grown(w) > _grown(best):
				best = w
		var was: Dictionary = arms.find(_lead)
		if not was.is_empty() and not best.is_empty() and _grown(best) < _grown(was) + 4:
			best = was
		_lead = "" if best.is_empty() else str(best["id"])
	return "" if best.is_empty() else str(Db.WEAPON_KIND.get(best["id"], ""))


func fits(id: String) -> bool:
	return only.is_empty() and _likes.has(Db.kind(id)) and Db.can_double(id)



func much(id: String) -> int:
	var n: int = int(items.get(id, 0))
	return n * 2 if n > 0 and fits(id) else n



func worth(id: String) -> float:
	var n: float = much(id)
	return n if n <= 2.0 else 2.0 + (n - 2.0) * 0.35


func has(id: String) -> bool:
	return items.has(id) or has_charm(id) or arms != null and not arms.find(id).is_empty()



func _together(s: Dictionary) -> void:
	gifts = {}
	for p: Dictionary in Db.PAIRS:
		if not (has(p["a"]) and has(p["b"])):
			pairs.erase(p["id"])
			continue
		if not pairs.has(p["id"]):
			pairs[p["id"]] = true
			paired.emit.call_deferred(p)
		for k: String in p.get("add", {}):
			s[k] += float(p["add"][k])
		if p.has("w"):
			var g: Dictionary = gifts.get(p["b"], {})
			for k: String in p["w"]:
				g[k] = float(g.get(k, 0.0)) + float(p["w"][k]) if k == "count" else float(g.get(k, 1.0)) * float(p["w"][k])
			gifts[p["b"]] = g
	for id: String in Db.SETS:
		var d: Dictionary = Db.SETS[id]
		if set_count(id) < 3 and not sets.has(id):
			continue
		if not sets.has(id):
			sets[id] = true
			turned.emit.call_deferred(d)
			hero.wear(d)
		for k: String in d.get("add", {}):
			s[k] += float(d["add"][k])


func set_count(id: String) -> int:
	var n: int = 0
	for i: String in Db.SETS[id]["of"]:
		n += int(items.has(i))
	return n




func crowded() -> bool:
	return boss != null or horde.crowd() > 3


func hurry() -> float:
	return 1.0 + (0.28 * much("kazoo") if _kazoo > 0.0 else 0.0) + (0.5 if tune > 0.0 else 0.0) + (0.18 * much("restless") if items.has("restless") and hero.v_flat() > stat["speed"] * 1.12 else 0.0) + Hero.FLOW * hero.flow + quirk.hurry() + (0.3 if _encore > 0.0 else 0.0)




func step(dt: float, input: Dictionary) -> void:
	if over:
		return
	time += dt
	stage_time += dt
	if moods() > _woke:
		_woke = moods()
		if hero.alive and not over:
			stirred.emit()
			say("The moon is %s. Its dreams hit harder" % mood_name().to_lower())
			Sfx.play("gong", 0.75, -8.0)
	whee -= dt
	_encore -= dt
	moonlit -= dt
	_snooze -= dt
	if full("magnet"):
		_reel -= dt
		if _reel <= 0.0:
			_reel = 60.0
			horde.vacuum()
	_hands = minf(2.0, _hands + dt / 7.0)
	if _bye > 0.0:
		_bye -= dt
		if _bye <= 0.0 and _left.is_valid():
			_left.call()
	if deep() > 0 and hero.alive:
		var part: float = hero.hp / float(stat["hp"])
		ease_ = clampf(ease_ + (dt / 90.0 if part > 0.9 else - dt / 3.0 if part < 0.8 else 0.0), 0.0, 0.9)
		if ease_ > 0.5 and not _heard_good:
			_heard_good = true
			say("The bad dreams heard you were good. More are coming")
	fx.sharing = co != null
	if _tip > 0.0:
		_tip -= dt
		if _tip <= 0.0 and Movers.TIPS.has(here()["id"]):
			say(Movers.TIPS[here()["id"]])
			_tip2 = 9.0
	if _tip2 > 0.0:
		_tip2 -= dt
		if _tip2 <= 0.0 and not called:
			if things.any(func(t: Dictionary) -> bool: return t["kind"] == "page" and not t["used"]):
				say("A torn page of the Storybook lies somewhere in here. It glows")
			elif not choir.lost().is_empty():
				say("A little one is lost in here. Follow the golden light")
	movers.step(dt)
	hero.step(dt, input)
	quirk.step(dt, input)
	moon.step(dt, input)
	_heights(dt)
	pals.step(dt)
	choir.step(dt)
	toys.step(dt)
	odd.step(dt)
	nov.step(dt)
	_over_the_moon()
	pests.step(dt)
	tides.step(dt)
	vow.step(dt)
	_paid(dt)
	if hero.alive and not moon.napping:
		arms.step(dt)
	if bool(input.get("gadget_now", false)):
		gadget.use()
	gadget.step(dt)
	_items(dt)
	fx.sharing = false
	if co == null or co.host:
		_director(dt)
	if boss != null:
		boss.step(dt)
		boss_time += dt
		_scratch()
		horde.set_prize(prize())
	_fighting(dt)
	_whirl(dt)
	_things(dt, bool(input["use_now"]) and hero.alive)
	horde.step(dt)
	_events()
	_gather()
	if co != null:
		co.step(dt)
	horde.set_leap(clampf(minutes() * 0.05 - 0.03, 0.0, 0.6))
	loud = lerpf(loud, clampf(maxf((horde.take_beats() / dt - 40.0) / 160.0, (horde.crowd() - 14.0) / 40.0), 0.0, 1.0), 1.0 - exp(- dt * 1.2))
	_minute += dt
	if _minute >= 60.0:
		_minute -= 60.0
		kills_minute = 0



func _heights(dt: float) -> void:
	var up: float = hero.pos.y - horde.ground(hero.pos.x, hero.pos.z)
	high = lerpf(high, clampf((up - 1.2) * 0.06, 0.0, 0.6), minf(1.0, dt * 8.0))
	horde.set_high(high)
	horde.set_stack(0.0 if lesson else clampf(0.3 + minutes() * 0.07, 0.0, 1.0))
	var near: bool = moon.looking()
	horde.set_light(0.42 if near else 1.0)
	hero.gravity = float(here().get("gravity", 1.0)) * night.rule("gravity") * (0.66 if near else 1.0)


func _events() -> void:
	var close: Array[Array] = []
	for e: Array in horde.take_events():
		match str(e[0]):
			"hurt":
				_blame(int(e[4]))
				hero.hurt(e[2], int(e[4]) % 16, e[1])
			"die": _died(e)
			"spark": fx.path(e[1], Color("fff6ea"), 0.35)
			"shotblast":
				fx.ring(e[1], e[2], Color("ffb04a"), 0.32, false)
				horde.burst(e[1], 2, 9, 9.0, Color("ffcf4a"), 0.28, 0.4)
				horde.burst(e[1], 0, 4, 4.0, Color(1, 0.92, 0.85, 0.8), e[2] * 0.42, 0.4)
				Sfx.busy("bang", randf_range(0.9, 1.2), -7.0, e[1])
				if int(e[3]) == 11:
					var off: Vector3 = hero.pos + Vector3(0, 1.0, 0) - Vector3(e[1])
					shake(0.5)
					if off.length() < 6.5 and hero.alive:
						hero.vel += Vector3(off.x, 0, off.z).normalized() * 13.0
						hero.vel.y = 17.0
						hero.grounded = false
						hero.jumps_left = int(stat["jumps"])
						hero.safe = maxf(hero.safe, 0.3)
			"blast":
				fx.ring(e[1], e[2], Color("ff5a4a"), 0.4, false)
				horde.burst(e[1], 2, 14, 10.0, Color("ff8a4a"), 0.32, 0.5)
				horde.burst(e[1], 0, 6, 5.0, Color(1, 0.85, 0.8, 0.85), e[2] * 0.4, 0.5)
				Sfx.play_at("bang", e[1], randf_range(0.7, 0.85), -3.0)
				shake(clampf(0.5 - hero.pos.distance_to(e[1]) * 0.03, 0.0, 0.4))
			"boom":
				fx.ring(e[1], e[2], Color("ffe08a"), 0.3, false)
				Sfx.busy("pop", randf_range(0.6, 0.8), -5.0, e[1])
			"zone":
				var up: int = int(e[4])
				close.append([e[1], e[2]])
				if up & 16:
					horde.burst(e[1], 2, 10, 9.0, Color("ffe9b0"), 0.3, 0.4)
					horde.burst(e[1], 0, 5, 6.0, Color(1, 0.95, 0.9, 0.8), 0.9, 0.4)
					Sfx.busy("pop", randf_range(0.5, 0.65), -5.0, e[1])
				else:
					horde.burst(e[1] + Vector3(0, 0.3, 0), 0, 6, 5.0, Color(1, 0.95, 0.85, 0.8), 0.8, 0.45)
					if up & 8:
						horde.burst(e[1] + Vector3(0, 0.4, 0), 2, 10, 11.0, Color("fff0b0"), 0.3, 0.5)
						Sfx.busy("spark", randf_range(0.55, 0.7), -5.0, e[1])
					Sfx.busy("slam", randf_range(1.2, 1.5), -9.0, e[1])
			"spit": Sfx.busy("shoot", randf_range(0.85, 1.2), -9.0, e[1])
			"topple":
				Sfx.play_at("boing", e[1], 0.55, -2.0)
			"rush": _warn_rush(e[1], e[2], e[3], int(e[4]) / 100 * 0.01 * 2.2, int(e[4]) % 100 * 0.01)
			"fuse": Sfx.play_at("fuse", e[1], randf_range(0.95, 1.05), -4.0)
			"land":
				if boss != null:
					boss.landed(e[1])
			"pick":
				match int(e[4]):
					4:
						hero.heal(0.0 if items.has("badteeth") else quirk.heart(stat["hp"] * HEART) * (1.0 + 0.2 * star("hearts")))
						Sfx.play("heart", 1.0, -4.0)
					5: Sfx.play("whoosh", 0.7, -3.0)
					6: Sfx.play("zed", randf_range(0.95, 1.1), -4.0)
	for z: Array in close:
		hero.near_miss(z[0], z[1])


var _heap: float = 0.0
var _heap_at: float = 0.0
var _scraps: float = 0.0
func _died(e: Array) -> void:
	kills += 1
	kills_here += 1
	kills_minute += 1
	if items.has("leftover") and kills % 30 == 0 and time >= _scraps:
		_scraps = time + 40.0 / (1.0 + 0.3 * (much("leftover") - 1))
		horde.pick(4, e[1], 1, 1)
	odd.died(e[1])
	quirk.died()
	vow.died()
	var code: int = int(e[3])
	if kills_minute == 200 and _minute < 60.0:
		heard.emit("kills_minute", 200)
	_heap = _heap * exp(- (time - _heap_at) / 0.22) + 1.0
	_heap_at = time
	if _heap > 9.0:
		_heap = -6.0
		Sfx.busy("crunch", randf_range(0.92, 1.08), -3.0, e[1])
	else:
		Sfx.busy("pop", randf_range(0.8, 1.3), -8.0, e[1])
	if code >= 100 and boss != null and not horde.foe_alive(boss.id) and (co == null or co.host):
		_boss_down(e[1])


func _gather() -> void:
	var g: PackedFloat32Array = horde.take_got()
	if called and boss == null and not lesson and gate.has("node"):
		var was: float = _thin
		_thin += 1.0 / 60.0
		var worth_: float = lerpf(1.0, 0.18, smoothstep(12.0, 55.0, _thin))
		for k: int in 4:
			g[k] *= worth_
		if was < 40.0 and _thin >= 40.0:
			say("Hardly any stars left in here. Time to go")
	var stars: float = (g[0] + g[1] + g[2]) * WORTH
	if stars > 0.0:
		if co == null:
			xp += stars * stat["xp"]
		else:
			co.earn(stars * stat["xp"])
		Sfx.pickup("star", 7, -17.0)
		nov.starry = true
	if g[3] > 0.0:
		g[3] /= 1.0 + pow(coins / maxf(1.0, chest_price() * 12.0), 2.0)
		coins += g[3]
		odd.paid(g[3])
		Sfx.pickup("coin", 4, -15.0)
	zeds += g[6]
	if co == null and xp >= need() and hero.alive and _hands >= 1.0:
		xp += reel_in()
		while xp >= need() and _hands >= 1.0:
			xp -= need()
			_hands -= 1.0
			_leveled()
	var landed: int = horde.take_hits()
	if landed > 0:
		Sfx.land_hits(landed)
	if items.has("dentures"):
		_hits += landed
		var h: int = int(_hits / 30.0)
		_hits -= h * 30.0
		hero.heal(minf(h * stat["leech"], stat["hp"] * 0.01))
	_cards()




func need() -> float:
	return Db.need(level) * (1.7 if level >= LEAP else 1.0) * dearer() * (co.share() if co != null else 1.0)


func dearer() -> float:
	var k: int = deep() + loops * 4
	return pow(1.46, mini(k, 5)) * (1.0 + 0.4 * maxi(0, k - 5))



func reel_in() -> float:
	horde.reel_in()
	var g: PackedFloat32Array = horde.take_got()
	coins += g[3]
	zeds += g[6]
	return (g[0] + g[1] + g[2]) * float(stat["xp"])


func _leveled() -> void:
	level += 1
	pending += 1
	heard.emit("level", level)
	var wide: float = 11.0 if star("spout") > 0 else 5.5
	horde.area(hero.pos, wide, (60.0 if star("spout") > 0 else 6.0) * power(), 41, 14.0)
	fx.ring(hero.pos, wide, Color("fff0a0"), 0.5)
	if star("sugar") > 0:
		hero.heal(float(stat["hp"]) * 0.04 * star("sugar"))
	odd.leveled()
	nov.leveled()



func more_cards() -> void:
	_cards()


const BREATHER: float = 20.0
var _picked: float = -99.0
var _fanfare: int = 10

func _cards() -> void:
	if pending > 0 and offers.is_empty() and boss != null and co == null and time - _picked < BREATHER:
		return
	if pending > 0 and offers.is_empty() and (hero.alive or co != null) and _bye <= 0.0:
		_deal()
		if offers.is_empty():
			_no_cards()
		else:
			if level >= _fanfare:
				_fanfare = (level / 10 + 1) * 10
				Sfx.play("levelup", Sfx.tuned(), -2.0)
			else:
				Sfx.play("level", Sfx.tuned(), -3.0)
			offers_ready.emit()




var _told_full: bool = false
func _no_cards() -> void:
	coins += 10 * pending
	if not _told_full:
		_told_full = true
		say("Nothing left to learn. %d coins instead" % (10 * pending))
	pending = 0


func roll_rarity(low: int = 0, odds: PackedFloat32Array = RARE_W) -> int:
	var w: PackedFloat32Array = odds.duplicate()
	var sum: float = 0.0
	for r: int in 4:
		w[r] = 0.0 if r < low else w[r] * rise(r)
		sum += w[r]
	var x: float = rng.randf() * sum
	for r: int in 4:
		x -= w[r]
		if x <= 0.0:
			return r
	return low




func rise(r: int) -> float:
	var l: float = maxf(0.0, float(stat["luck"]))
	return (1.0 + 0.09 * r * mini(deep() + loops * 4, 10)) * (1.0 + 0.45 * r * l / (1.0 + 2.0 * l))


func can_have(d: Dictionary) -> bool:
	return not d.has("toy") and not d.has("trick") and (not d.has("dare") or opened.has(d["dare"]))



func _habit() -> String:
	var a: Array = Db.ITEMS.filter(func(d: Dictionary) -> bool: return only.is_empty() and d.has("trick") and int(items.get(d["id"], 0)) < 3 and (not d.has("dare") or opened.has(d["dare"])))
	return a[rng.randi() % a.size()]["id"] if not a.is_empty() else ""


func _evo_line(id: String) -> String:
	var x: float = 1.5 * float(Arsenal.EVEN.get(id, 1.0)) * (1.0 + 0.1 * star("eye"))
	if x >= 1.1:
		return "+%d%% damage" % roundi((x - 1.0) * 100.0)
	return "Same damage, far more hits" if x >= 0.85 else "Softer hits, but far more of them"


func hand() -> int:
	return 4 if items.has("wishbone") else 3


func _deal() -> void:
	offers = []
	for w: Dictionary in arms.slots:
		if not w["evo"] and w["level"] >= 7 and has_charm(w["def"]["charm"]):
			offers.append({"kind": "evolve", "id": w["id"], "rarity": 3, "name": w["def"]["evo"], "lines": [w["def"]["evo_what"], _evo_line(w["id"]) + ". Your other weapons gain a level"], "tag": "ALL NEW"})
	var bag: Array = []
	for w: Dictionary in arms.slots:
		if w["level"] < 40:
			bag.append([3.0, "weapon", w["id"]])
	for c: Dictionary in charms:
		if c["level"] < 25:
			bag.append([2.2, "charm", c["id"]])
	if arms.slots.size() < night.arms():
		for d: Dictionary in Db.WEAPONS:
			if arms.find(d["id"]).is_empty() and can_have(d) and Edition.has_weapon(d["id"]):
				bag.append([(2.8 if arms.slots.size() < 2 else 2.0) * seldom(d["r"]), "weapon", d["id"]])
	if charms.size() < 4:
		for d: Dictionary in Db.CHARMS:
			if not has_charm(d["id"]) and can_have(d):
				var fits: bool = arms.slots.any(func(w: Dictionary) -> bool: return w["def"]["charm"] == d["id"])
				bag.append([(1.8 if fits else 0.7) * seldom(d["r"]), "charm", d["id"]])
	var able: Array = arms.slots.filter(Knacks.ready_for)
	if not able.is_empty():
		var who_: Dictionary = able[rng.randi() % able.size()]
		bag.append([2.4, "knack", who_["id"]])
	var habit: String = _habit()
	if not habit.is_empty() and level > 2:
		bag.append([1.9, "habit", habit])
	while offers.size() < hand() and not bag.is_empty():
		var sum: float = 0.0
		for b: Array in bag:
			sum += b[0]
		var x: float = rng.randf() * sum
		for b: Array in bag:
			x -= b[0]
			if x <= 0.0:
				bag.erase(b)
				offers.append(_card(b[1], b[2]))
				break



func learn(stars: float) -> void:
	moon_xp += stars
	if co == null:
		xp += stars
	else:
		co.earn(stars)



func seldom(r: int) -> float:
	return [1.0, 0.62, 0.34, 0.16][r] * rise(r)


func has_charm(id: String) -> bool:
	return charms.any(func(c: Dictionary) -> bool: return c["id"] == id)



var moon_xp: float = 0.0
const LEAP: int = 15

func _strides() -> int:
	return 2 if level >= LEAP else 1


func _card(kind: String, id: String) -> Dictionary:
	if kind == "knack":
		var on: Dictionary = arms.find(id)
		var k: Dictionary = Knacks.named(Knacks.pick(on, rng))
		return {"kind": kind, "id": id, "knack": k["id"], "rarity": 2, "name": k["name"], "lines": [k["what"]], "tag": "NEW TRICK FOR %s" % str(on["def"]["evo"] if on["evo"] else on["def"]["name"]).to_upper()}
	if kind == "habit":
		var h: Dictionary = Db.item(id)
		var n: int = int(items.get(id, 0))
		return {"kind": kind, "id": id, "rarity": int(h["r"]), "name": h["name"], "lines": [words_of(id, true)], "tag": "NEW HABIT" if n == 0 else "HABIT %d" % (n + 1)}
	if kind == "charm":
		var d: Dictionary = Db.charm(id)
		var lines: PackedStringArray = [Db.amount({"by": float(d["by"]) * _strides(), "fmt": d["fmt"], "words": d["words"]})]
		var pair: Array = Db.WEAPONS.filter(func(w: Dictionary) -> bool: return w["charm"] == id and not arms.find(w["id"]).is_empty() and not arms.find(w["id"])["evo"])
		var have: Array = charms.filter(func(c: Dictionary) -> bool: return c["id"] == id)
		if not pair.is_empty():
			var at: int = int(arms.find(pair[0]["id"])["level"])
			lines.append("Your %s needs this to become %s. It is level %d of 7" % [pair[0]["name"], pair[0]["evo"], at] if at < 7 else "Your %s can become %s now" % [pair[0]["name"], pair[0]["evo"]])
		return {"kind": kind, "id": id, "rarity": int(d["r"]), "name": d["name"], "lines": lines, "tag": "NEW CHARM" if have.is_empty() else "LEVEL %d" % (int(have[0]["level"]) + _strides())}
	var def: Dictionary = Db.weapon(id)
	var w: Dictionary = arms.find(id)
	var r: int = def["r"]
	if w.is_empty():
		var from: int = 1 + _behind(0) + 2 * star("wheel")
		return {"kind": "new", "id": id, "rarity": r, "name": def["name"], "lines": [def["what"], arms.words(id, from)], "tag": "NEW WEAPON" if from < 2 else "NEW WEAPON, LEVEL %d" % from, "from": from}
	var by: int = _strides() + _behind(int(w["level"]))
	var ups: Array = (def["up"] as Array).filter(func(u: Array) -> bool: return u[0] != "count" or w["s"]["count"] < 9.0 and rng.randf() < 0.36 + 0.06 * r)
	var got: Array = []
	var lines: PackedStringArray = []
	for k: int in 2:
		var u: Array = ups.pop_at(rng.randi() % ups.size())
		var whole: bool = u[2] == "+"
		var v: float = float(u[1]) * (1.0 if whole else [1.0, 1.05, 1.15, 1.25][r])
		got.append([u[0], v, u[2]])
		if not whole and by > 1:
			v = pow(1.0 + v, by) - 1.0
			got[-1][1] = v
		lines.append("+%d %s" % [int(v), u[3]] if whole else "+%d%% %s" % [roundi(v * 100), u[3]])
		if whole and by < 2:
			break
	if not w["evo"] and int(w["level"]) < 7 and int(w["level"]) + by >= 7:
		lines.append("Ready to become %s" % def["evo"] if has_charm(def["charm"]) else "Level 7: with %s it becomes %s" % [Db.charm(def["charm"])["name"], def["evo"]])
	return {"kind": kind, "id": id, "rarity": r, "name": def["evo"] if w["evo"] else def["name"], "lines": lines, "ups": got, "by": by, "tag": "LEVEL %d" % (int(w["level"]) + by) if by <= _strides() else "LEVEL %d, CATCHING UP" % (int(w["level"]) + by)}



func _behind(now: int) -> int:
	var best: int = 0
	for w: Dictionary in arms.slots:
		best = maxi(best, int(w["level"]))
	return clampi((best - now - 2) / 3, 0, 4)


func choose(i: int) -> void:
	var o: Dictionary = offers[i]
	match str(o["kind"]):
		"new":
			arms.add(o["id"], int(o.get("from", 1)))
		"weapon":
			var w: Dictionary = arms.find(o["id"])
			w["level"] += int(o.get("by", 1))
			for u: Array in o["ups"]:
				match str(u[2]):
					"+": w["s"][u[0]] += u[1]
					"x": w["s"][u[0]] *= 1.0 + float(u[1])
					"/": w["s"][u[0]] /= 1.0 + float(u[1])
		"evolve":
			arms.find(o["id"])["evo"] = true
			arms.lift(o["id"])
			evolved += 1
			heard.emit("evolve", evolved)
			shouted.emit(o["name"], "Turned all the way up")
			shake(0.5)
			Sfx.play("evolve")
		"charm":
			for k: int in _strides():
				_charm(o["id"])
		"knack": (arms.find(o["id"])["knacks"] as Array).append(o["knack"])
		"habit": give(o["id"])
	_taken()


func _charm(id: String) -> void:
	var v: float = Db.charm(id)["by"]
	for c: Dictionary in charms:
		if c["id"] == id:
			c["level"] += 1
			c["sum"] += v
			return
	charms.append({"id": id, "level": 1, "sum": v})


func skip() -> void:
	if skips > 0:
		skips -= 1
		if full("skip"):
			hero.heal(float(stat["hp"]) * 0.25)
		coins += 8.0 + minutes() * 2.0
		_taken()


func _taken() -> void:
	pending -= 1
	_picked = time if pending <= 0 else -99.0
	offers = []
	hero.safe = maxf(hero.safe, 0.7)
	recount()
	horde.pull(hero.pos, 5.0, -16.0)




func random_item(low: int = 0, odds: PackedFloat32Array = RARE_W) -> String:
	if not only.is_empty():
		return only
	var r: int = roll_rarity(low, odds)
	var bag: Array = Db.ITEMS.filter(func(d: Dictionary) -> bool: return d["r"] == r and can_have(d))
	if rng.randf() < 0.3:
		var fits: Array = bag.filter(func(d: Dictionary) -> bool: return not items.has(d["id"]) and not goes_with(d["id"]).is_empty())
		if not fits.is_empty():
			bag = fits
	if bag.is_empty():
		bag = Db.ITEMS.filter(func(d: Dictionary) -> bool: return d["r"] == low and can_have(d))
	return bag[rng.randi() % bag.size()]["id"]



func goes_with(id: String) -> Dictionary:
	for p: Dictionary in Db.PAIRS:
		if not pairs.has(p["id"]) and (p["a"] == id and has(p["b"]) or p["b"] == id and has(p["a"])):
			return p
	return {}



func fit_words(id: String) -> String:
	if not fits(id):
		return ""
	if (Db.LIKES.get(hero.data["id"], []) as Array).has(Db.kind(id)):
		return "Made for %s: every one counts double" % hero.data["name"]
	for w: Dictionary in arms.slots:
		if str(Db.WEAPON_KIND.get(w["id"], "")) == _kind_of_weapon():
			return "Made for your %s: every one counts double" % Db.named(w["id"])
	return ""



func hint(id: String) -> String:
	var p: Dictionary = goes_with(id)
	if not p.is_empty():
		var with_: String = Db.named(p["b"] if p["a"] == id else p["a"])
		return "Makes %s with your %s: %s" % [p["name"], with_, str(p["what"]).trim_prefix(with_ + ": ")]
	for k: String in Db.SETS:
		if (Db.SETS[k]["of"] as Array).has(id) and not sets.has(k) and not items.has(id) and set_count(k) > 0:
			return "Makes %d of 3 for %s" % [set_count(k) + 1, Db.SETS[k]["name"]]
	return ""


func give(id: String) -> void:
	if id == "stamp":
		if only.is_empty():
			_stamp()
		else:
			_stamp_more()
		return
	if not only.is_empty():
		id = only
	items[id] = int(items.get(id, 0)) + 1
	if id == "coupon":
		nov.free_left += 1
	if id == "doubles":
		for i: String in items.keys():
			if int(Db.item(i)["r"]) <= 1 and not Db.item(i).has("toy"):
				items[i] = int(items[i]) + 1
	recount()
	if id == "firstegg":
		for k: int in 6:
			_leveled()
	got_item.emit(id)
	var r: int = Db.item(id)["r"]
	if r == Db.DEVIL:
		Sfx.play("item", 0.7, -2.0)
	elif not _drawing:
		Sfx.reveal([0, 0, 1, 2, 3, 0, 2][r], -3.0)
	if r == Db.DEVIL:
		heard.emit("bargains", vow.count(r))
	elif r == Db.ANGEL:
		heard.emit("blessings", vow.count(r))
	var n: int = 0
	for i: String in items:
		n += int(items[i])
	heard.emit("items", n)



func _stamp() -> void:
	var many: int = 1
	for i: String in items:
		many += int(items[i])
	var bag: Array = Db.ITEMS.filter(func(d: Dictionary) -> bool: return int(d["r"]) < 4 and not d.has("toy") and not d["id"] in Tides.LONELY and (not d.has("dare") or opened.has(d["dare"])))
	only = bag[rng.randi() % bag.size()]["id"]
	items = {only: many}
	picks = []
	recount()
	got_item.emit(only)
	Sfx.play("item", 0.6, 0.0)
	Sfx.play("slam", 0.8, 0.0)
	shake(0.6)
	shouted.emit("%s x%d" % [Db.item(only)["name"], many], "Stamped. There is nothing else now")
	heard.emit("items", many)



func _stamp_more() -> void:
	items[only] = int(items[only]) + stamp_adds()
	recount()
	got_item.emit(only)
	Sfx.play("item", 0.6, 0.0)
	Sfx.play("slam", 0.8, 0.0)
	shake(0.4)
	shouted.emit("%s x%d" % [Db.item(only)["name"], items[only]], "Stamped again")
	heard.emit("items", int(items[only]))


func stamp_adds() -> int:
	return maxi(2, ceili(int(items[only]) * 0.25))



func words_of(id: String, next: bool = false) -> String:
	if id == "stamp" and not only.is_empty():
		return "Stamps %d more copies of %s: %d > %d" % [stamp_adds(), Db.item(only)["name"], items[only], int(items[only]) + stamp_adds()]
	var have: int = int(items.get(id, 0))
	var by: int = 2 if fits(id) else 1
	return Copies.words(id, (have + 1) * by, have * by) if next else Copies.words(id, maxi(1, have) * by)


func spend_item(id: String) -> void:
	items[id] = int(items[id]) - 1
	if items[id] <= 0:
		items.erase(id)
	recount()


func pick_item(id: String) -> void:
	picks = []
	if int(Db.item(id)["r"]) == Db.ANGEL:
		vow.lit_up += 1
	if int(Db.item(id)["r"]) == Db.DEVIL:
		sold += 1
		heard.emit("deals", sold)
		if sold == 1:
			shouted.emit("Knock, knock, knock", "Something under the bed heard you")
	give(id)
	hero.safe = maxf(hero.safe, 0.7)
	night.picked()



func decline() -> void:
	picks = []
	hero.safe = maxf(hero.safe, 0.7)



func _offer_special(r: int) -> void:
	picks = vow.offer(r) if only.is_empty() else PackedStringArray()
	if picks.is_empty():
		_offer_items(2)
	else:
		pick_ready.emit()



func _offer_items(low: int, n: int = 3, odds: PackedFloat32Array = RARE_W) -> void:
	picks = []
	if not only.is_empty():
		picks = [only]
		pick_ready.emit()
		return
	for k: int in 30:
		var id: String = random_item(low, odds)
		if not picks.has(id):
			picks.append(id)
		if picks.size() == n:
			break
	if relics and low > 0 and rng.randf() < 0.05:
		var r: PackedStringArray = vow.offer(Db.RELIC)
		if not r.is_empty():
			picks[2] = r[0]
	if low == 1 and not Edition.demo() and items.size() >= 5 and rng.randf() < 0.025:
		picks[2] = "stamp"
	pick_ready.emit()


func _items(dt: float) -> void:
	if items.has("cuckoo"):
		_cuckoo -= dt
		if _cuckoo <= 0.0:
			_cuckoo = 6.0 / stat["haste"] * (0.5 if pairs.has("rush") else 1.0)
			for k: int in 2 + much("cuckoo"):
				var a: float = TAU * k / (2.0 + much("cuckoo"))
				horde.fire(hero.pos + Vector3(0, 1.6, 0), Vector3(sin(a) * 9.0, 7.0, cos(a) * 9.0) * 1.2, {"r": 0.45, "dmg": 26.0 * power(), "life": 3.0, "flags": 1, "kind": 8, "weapon": 41, "knock": 3.0, "scale": 0.8, "pierce": 1})
	if items.has("plughole"):
		_plug -= dt
		if _plug <= 0.0:
			_plug = 9.0
			var id: int = horde.any(hero.pos, 14.0)
			if id >= 0:
				whirlpool(horde.foe_pos(id), (0.6 + 0.4 * much("plughole")) * (2.0 if pairs.has("horizon") else 1.0), 1.4 if not pairs.has("horizon") else 2.8)
				if pairs.has("horizon"):
					horde.clear_bolts(_pool["at"], 12.0)
	_trophies(dt)
	_sets(dt)



func _trophies(dt: float) -> void:
	if items.has("crank"):
		_crank -= dt
		if _crank <= 0.0:
			var id: int = horde.nearest(hero.pos, 12.0)
			if id >= 0:
				_crank = 6.0 / stat["haste"]
				var at: Vector3 = horde.foe_pos(id)
				horde.area(at, 5.0 * stat["size"], (90.0 + 50.0 * much("crank")) * power(), 41, 16.0)
				horde.toss(at, 5.0 * stat["size"], 11.0)
				fx.ring(at, 5.0 * stat["size"], Color("ff5a78"), 0.45)
				horde.burst(at, 1, 14, 9.0, Color("ffd23e"), 0.3, 0.8)
				Sfx.busy("boing", 1.2, -4.0, at)
	if items.has("dreamnet"):
		_net -= dt
		if _net <= 0.0:
			_net = 10.0 / (1.0 + 0.4 * (much("dreamnet") - 1))
			horde.clear_bolts(hero.pos, 14.0)
			fx.ring(hero.pos, 14.0, Color("f4e4ff"), 0.6)
			Sfx.busy("shrine", 1.6, -12.0)
	if items.has("shaker"):
		_snow -= dt
		if _snow <= 0.0:
			_snow = 14.0 / (1.0 + 0.3 * (much("shaker") - 1))
			horde.daze(hero.pos, 15.0 * stat["size"], 1.6, 5.0)
			fx.ring(hero.pos, 15.0 * stat["size"], Color("e8f4ff"), 0.8)
			for k: int in 30:
				var p: Vector3 = hero.pos + Vector3(rng.randf_range(-13, 13), 7.0, rng.randf_range(-13, 13))
				horde.burst(p, 0, 1, 1.0, Color(1, 1, 1, 0.9), 0.35, 1.6)
			Sfx.busy("shrine", 1.9, -8.0)
	if items.has("shades"):
		_shine -= dt
		if _shine <= 0.0:
			_shine = 0.5
			horde.area(hero.pos, (4.5 + 0.8 * much("shades")) * stat["size"], (16.0 + 12.0 * much("shades")) * power(), 60, 0.0)


func _sets(dt: float) -> void:
	_kazoo -= dt
	if pairs.has("money"):
		var c: float = 0.0005 * minf(coins, 600.0)
		if absf(c - float(gifts.get("money", 0.0))) > 0.02:
			gifts["money"] = c
			horde.set_mods_crit(stat["crit"] + c)
	if sets.has("bed"):
		horde.daze(hero.pos, 5.5, 0.0, 0.15)
	if sets.has("band"):
		_note -= dt
		if _note <= 0.0 and horde.nearest(hero.pos, 8.0) >= 0:
			_note = 3.0
			horde.area(hero.pos, 8.0 * stat["size"], 32.0 * power(), 41, 12.0)
			fx.ring(hero.pos, 8.0 * stat["size"], [Color("ff4fa0"), Color("5ff0e4"), Color("ffe45c")][rng.randi() % 3], 0.45)
			Sfx.busy("cymbal", 0.7, -5.0)
			Sfx.busy("bass", 1.3, -4.0)
	if pairs.has("pins") and hero.shield > 1.0:
		_sting -= dt
		if _sting <= 0.0 and horde.nearest(hero.pos, 3.2) >= 0:
			_sting = 0.5
			horde.area(hero.pos, 3.4, 16.0 * power(), 41, 5.0)
			fx.ring(hero.pos, 3.4, Color("8fe0ff"), 0.25)
	if pairs.has("rug") and hero.sliding:
		_trail_t -= dt
		if _trail_t <= 0.0:
			_trail_t = 0.18
			horde.fire(hero.pos, Vector3.ZERO, {"r": 1.5, "dmg": 7.0 * power(), "life": 2.2, "flags": 64, "kind": 7, "weapon": 42, "tick": 0.4})
			horde.burst(hero.pos + Vector3(0, 0.3, 0), 2, 3, 3.0, Color("ff8a3a"), 0.3, 0.5)
	if not _loaf.is_empty():
		_loaf["t"] -= dt
		var at: Vector3 = _loaf["at"]
		(_loaf["node"] as Node3D).position = at + Vector3(0, 0.6 + absf(sin(time * 7.0)) * 0.35, 0)
		(_loaf["node"] as Node3D).rotation.y = time * 2.0
		if _loaf["t"] <= 0.0:
			var r: float = 6.5 * stat["size"]
			horde.area(at, r, 90.0 * power(), 43, 16.0)
			fx.ring(at, r, Color("ffd08a"), 0.5)
			horde.burst(at + Vector3(0, 0.8, 0), 1, 30, 11.0, Color("e8b070"), 0.3, 1.0)
			Sfx.play_at("bang", at, 0.8, 1.0)
			_loaf_gone(true)





func loaf(at: Vector3) -> void:
	_loaf_gone(true)
	at.y = horde.stand(at + Vector3(0, 3, 0), 0.5)
	var mi: MeshInstance3D = World.single("i_t_goose")
	add_child(mi)
	mi.position = at
	_loaf = {"at": at, "t": 5.0 * stat["dur"], "node": mi}
	horde.set_hero(4, at, Vector3.ZERO, true)
	fx.ring(at, 16.0, Color("ffd08a"), 0.7)
	Sfx.busy("honk", 1.5, -4.0)


func _loaf_gone(_yes: bool) -> void:
	if not _loaf.is_empty():
		(_loaf["node"] as Node).queue_free()
	_loaf = {}
	horde.set_hero(4, Vector3.ZERO, Vector3.ZERO, false)


func free_skill() -> bool:
	return pairs.has("solo") and rng.randf() < 0.3


func smashed(hit: int, r: float, drop: float) -> void:
	heard.emit("smash", hit)
	var at: Vector3 = hero.pos
	odd.smashed(at, r, drop)
	var full: bool = hero.heavy > 0.99
	if full:
		arms.answer("thump", 2)
	if items.has("snowglobe") and full:
		horde.daze(at, r + 2.0, 0.8 + 0.4 * much("snowglobe"), 4.0)
		fx.ring(at, r + 2.0, Color("c8f4ff"), 0.7)
		horde.burst(at + Vector3(0, 0.6, 0), 0, 18, 8.0, Color(0.9, 0.98, 1.0, 0.9), 0.5, 1.2)
	if items.has("piano") and drop > 3.2 and full:
		_piano(at, drop)
	if pairs.has("moving") and full:
		for k: int in 3:
			arms.later(0.3 + k * 0.28, func() -> void: _piano(at + Vector3(sin(k * 2.1), 0, cos(k * 2.1)) * 4.0, 4.0))
	if items.has("crown") and hit >= maxi(3, 10 - 2 * much("crown")) and full:
		hero.refill()
		say("Both skills are back")


func _piano(at: Vector3, drop: float) -> void:
	var r: float = (3.4 + drop * 0.18) * stat["size"]
	horde.area(at, r, (30.0 + drop * 11.0) * much("piano") * power(), 41, 11.0)
	fx.ring(at, r, Color("c9a0ff"), 0.45)
	Sfx.busy("piano", randf_range(0.9, 1.1), -4.0)


func air_jumped() -> void:
	if items.has("whoopee"):
		var n: float = 14.0 * much("whoopee") * (3.0 if pairs.has("ripe") else 1.0)
		var at: = Vector3(hero.pos.x, horde.ground(hero.pos.x, hero.pos.z), hero.pos.z)
		horde.area(at, 3.6 * stat["size"], n * power(), 41, 7.0)
		horde.burst(hero.pos, 0, 12, 5.0, Color(0.7, 0.95, 0.45, 0.8), 0.8, 0.6)
		fx.ring(at, 3.6 * stat["size"], Color("b8f06a"), 0.3)
		Sfx.busy("honk", 0.45, -8.0)
	if pairs.has("slush"):
		horde.area(hero.pos, 5.0 * stat["size"], 30.0 * power(), 44, 10.0)
		fx.ring(hero.pos, 5.0 * stat["size"], Color("ff9ad0"), 0.3)


func whirlpool(at: Vector3, strength: float = 1.0, life: float = 2.2) -> void:
	at.y = horde.ground(at.x, at.z)
	_pool = {"at": at, "t": life, "tick": 0.0, "k": strength}
	Sfx.play_at("splash", at, 0.8, 0.0)


func _whirl(dt: float) -> void:
	if _pool.is_empty():
		return
	_pool["t"] -= dt
	_pool["tick"] -= dt
	var at: Vector3 = _pool["at"]
	var r: float = 7.5 * stat["size"]
	horde.pull(at, r, 70.0 * dt)
	if _pool["tick"] <= 0.0:
		_pool["tick"] = 0.22
		horde.area(at, r * 0.7, 7.0 * power() * float(_pool["k"]), 43, 0.0)
		fx.ring(at, r * randf_range(0.6, 1.0), Color("6fd4ff"), 0.4)
	if _pool["t"] <= 0.0:
		horde.area(at, r, 70.0 * power() * float(_pool["k"]), 43, 12.0)
		fx.ring(at, r, Color("bff4ff"), 0.5)
		horde.burst(at + Vector3(0, 0.6, 0), 2, 30, 12.0, Color("8fe8ff"), 0.35, 0.6)
		Sfx.play_at("splash", at, 1.1, 2.0)
		_pool = {}


func skill_used(_k: int = 0) -> void:
	heard.emit("skill", 1)
	vow.skill()
	if star("encore") > 0:
		_encore = 4.0
	if items.has("kazoo"):
		_kazoo = 4.0
		Sfx.busy("honk", 1.7, -7.0)
	if sets.has("bed"):
		hero.safe = maxf(hero.safe, 1.2)
	if items.has("confetti"):
		var n: int = 2 + much("confetti")
		n *= 2 if pairs.has("fulltime") else 1
		var big: PackedVector3Array = horde.dots(1) if pairs.has("fulltime") else PackedVector3Array()
		for k: int in n:
			var a: float = TAU * k / n + randf()
			var v: = Vector3(sin(a) * 9.0, 9.0, cos(a) * 9.0)
			if not big.is_empty():
				var to: Vector3 = big[k % big.size()] - hero.pos
				if to.length() < 26.0:
					v = Vector3(to.x / 0.9, to.y / 0.9 + 9.9, to.z / 0.9)
			horde.fire(hero.pos + Vector3(0, 1.2, 0), v, {"r": 0.35, "dmg": 24.0 * power(), "life": 2.0, "grav": 22.0, "blast": 2.8 * stat["size"], "flags": 16, "kind": 1, "weapon": 41, "knock": 6.0, "scale": 1.0})



func _warn_rush(at: Vector3, yaw: float, far: float, width: float, secs: float) -> void:
	_rushes = _rushes.filter(func(t: float) -> bool: return t > stage_time)
	var to: = Vector2(hero.pos.x - at.x, hero.pos.z - at.z)
	var dir: = Vector2(sin(yaw), cos(yaw))
	if _rushes.size() >= 3 or to.length() > 24.0 or absf(to.cross(dir)) > 2.5 + width or to.dot(dir) < -1.0:
		return
	_rushes.append(stage_time + secs)
	fx.lane(at, yaw, minf(far, 24.0), maxf(width, 1.8), secs)


var _rushes: Array = []


func _blame(code: int) -> void:
	if code % 16 in [0, 1, 3]:
		var f: Dictionary = Db.FOES[code >> 4]
		var n: String = f["name"]
		hurt_by = n if f.has("title") or n.begins_with("Your ") else ("an " if n.left(1) in "AEIOU" else "a ") + n
	elif boss != null and (code % 16 in [2, 6] or code % 16 in [4, 5] and time <= boss_shot + 0.5):
		hurt_by = boss.f()["name"]
	else:
		hurt_by = {4: "a shot from the crowd", 5: "a puddle", 2: "a big bang", 6: "a beam of light"}.get(code % 16, "a very bad dream")


var hits: Array = []
var boss_shot: float = -99.0


func note_hit(d: float, by: String = "") -> void:
	hits.append([time, hurt_by if by.is_empty() else by, d])
	if hits.size() > 16:
		hits.pop_front()


func shot_by_boss(life: float) -> void:
	boss_shot = maxf(boss_shot, time + life)


func was_hurt(kind: int, from: Vector3) -> void:
	if boss != null:
		hurt_in_boss = true
	if items.has("hedgehog") and kind in [0, 1, 3]:
		var id: int = horde.nearest(from, 2.0)
		if id >= 0:
			horde.strike(id, stat["thorns"] * 10.0 * foe_dmg() * power(), 41, 8.0)
			horde.toss(from, 2.0, 13.0)
	if star("touch") > 0 and kind in [0, 1, 3]:
		var by: int = horde.nearest(from, 2.0)
		if by >= 0:
			horde.strike(by, star("touch") * 6.0 * foe_dmg() * power(), 41, 8.0)
	arms.answer("payback", 3)
	odd.hurt()
	nov.hurt()
	tides.hurt()
	if items.has("snooze") and _snooze <= 0.0:
		_snooze = 4.0 if pairs.has("snowday") else 8.0
		if pairs.has("snowday"):
			horde.daze(hero.pos, 9.0, 2.2, 5.0)
		horde.daze(hero.pos, 7.0 + much("snooze"), 1.4 + 0.4 * much("snooze"), 2.5)
		fx.ring(hero.pos, 7.0 + much("snooze"), Color("a9a4ff"), 0.6)




const SETTLE: float = 170.0


const THIN: float = 0.68
const WORTH: float = 1.36
const HEART: float = 0.12

func crowd_goal() -> float:
	var g: float = (26.0 + minutes() * 25.0 + minf(stage_time, 40.0) * 0.35) * (1.0 + loops * 0.3) * minf(1.8, steep(0.1)) * rouse(0.06) * night.rule("crowd") * THIN * float(level_def.get("crowd", 1.0))
	g *= lerpf(0.32, 1.0, smoothstep(0.0, SETTLE, time)) if loops == 0 else 1.0
	g *= lerpf(0.35, 1.0, smoothstep(2.0, 32.0, stage_time)) if deep() > 0 else 1.0
	return minf(g * (1.0 + 0.25 * ease_) * (0.45 if boss != null else 1.0) * (co.crowd() if co != null else 1.0), 360.0)


func ring_spot(near: float, far: float) -> Vector3:
	var a: float = rng.randf() * TAU
	var mid: Vector3 = hero.pos
	var v: Vector3 = hero.vel
	if co != null:
		var who: int = co.anyone()
		if co.mates.has(who):
			mid = co.mates[who].pos
			v = co.mates[who].vel
	if Vector2(v.x, v.z).length() > 5.0 and rng.randf() < 0.55:
		a = atan2(v.x, v.z) + rng.randf_range(-0.9, 0.9)
	var p: Vector3 = mid + Vector3(sin(a), 0, cos(a)) * rng.randf_range(near, far)
	var r: = Vector2(p.x, p.z)
	if r.length() > World.EDGE:
		r = r.normalized() * (World.EDGE - 2.0)
	return Vector3(r.x, horde.ground(r.x, r.y), r.y)



func who() -> Array:
	return (here()["foes"] as Array) + (here().get("crew", {}) as Dictionary).get(boss_kind, [])


func pick_foe() -> int:
	var sum: float = 0.0
	var t: float = stage_time / 60.0 + (99.0 if loops > 0 else 0.0)
	var list: Array = who()
	for f: Array in list:
		sum += f[2] if t >= f[1] else 0.0
	var x: float = rng.randf() * sum
	for f: Array in list:
		if t >= f[1]:
			x -= f[2]
			if x <= 0.0:
				return f[0]
	return list[0][0]



func prey_pos() -> Vector3:
	return co.prey_pos() if co != null else hero.pos
func prey_vel() -> Vector3:
	return co.prey_vel() if co != null else hero.vel


func add_foe(type: int, at: Vector3, elite: int = 0) -> int:
	var k: float = [1.0, 4.5, 4.5, 4.5, 3.0, 9.0][elite]
	return horde.spawn(type, at, foe_hp() * k, foe_dmg() * (1.0 if elite == 0 else 1.4), minf(1.85, 1.07 + minutes() * 0.018 + 0.035 * deep() + 0.03 * moods()) * (1.5 if elite == 4 else 1.0), 1.0 if elite == 0 else (1.9 if elite == 5 else 1.35), elite, false)


func _director(dt: float) -> void:
	if lesson or gate.has("node") and boss == null and here().has("end"):
		return
	_spawn -= dt
	if _spawn <= 0.0:
		_spawn = 0.35
		var gap: float = crowd_goal() - horde.foe_count()
		for k: int in clampi(int(gap / 9.0) + 1, 0, 16) if gap > 0.0 else 0:
			var elite: int = 0
			if minutes() > 1.3 and rng.randf() < minf(0.01 + minutes() * 0.003, 0.075) * minf(2.0, steep(0.14)) * minf(2.5, rouse(0.15)) * night.rule("elites") * (1.0 + 1.0 * ease_):
				elite = 1 + rng.randi() % 5
			add_foe(pick_foe(), ring_spot(27.0, 40.0), elite)
	_rival -= dt * float(ease_ > 0.5 and _fight.is_empty())
	if _rival <= 0.0 and boss == null and _fight.is_empty() and co == null and not gate.has("node"):
		_rival = 38.0
		_rivals()
	_event -= dt
	if _event <= 0.0 and boss == null:
		_event = rng.randf_range(75.0, 100.0) / float(level_def["pace"]) * night.rule("events")
		_swarm()




func _call_out(a: String, b: String) -> void:
	if co == null and gate.has("node"):
		say("%s. %s" % [a, b])
	elif co != null:
		co.shout(a, b)
	else:
		shouted.emit(a, b)



func _rivals() -> void:
	_call_out(["They heard you were good", "Somebody disagrees", "Three volunteers"][rng.randi() % 3], "Beat all three for an item")
	Sfx.play("warn", 0.8, -2.0)
	var mid: Vector3 = ring_spot(17.0, 20.0)
	_fight = {"left": 3, "at": mid, "ids": [], "until": time + 50.0}
	for k: int in 3:
		var p: Vector3 = mid + Vector3(sin(k * TAU / 3.0), 0, cos(k * TAU / 3.0)) * 3.0
		p.y = horde.ground(p.x, p.z)
		var id: int = horde.spawn(pick_foe(), p, foe_hp() * (10.0 + 14.0 * ease_), foe_dmg() * 1.5, 1.9, 1.9 if k == 0 else 1.5, 5 if k == 0 else 1 + k, false)
		(_fight["ids"] as Array).append(id)



func _scratch() -> void:
	if _told or boss == null or boss_time < 22.0 or co != null:
		return
	_told = true
	if boss.part() > 0.88:
		_call_out("You barely scratch it", "Keep out of the red, and pick up stars: every level helps")
		for k: int in 6:
			var p: Vector3 = ring_spot(6.0, 11.0)
			horde.pick(1, p + Vector3(0, 1.0, 0), need() * 0.35, 1)


func _swarm() -> void:
	var n: int = mini(60, int((13 + minutes() * 3.0) * float(level_def.get("crowd", 1.0))))
	Sfx.play("warn", 1.0, -4.0)
	var mid: Vector3 = hero.pos
	if co != null and co.mates.has(co.anyone()):
		mid = co.prey_pos()
	match rng.randi() % 3:
		0:
			_call_out("Surrounded", "Find the gap")
			var gap: float = rng.randf() * TAU
			for k: int in n:
				var a: float = TAU * k / n
				if absf(angle_difference(a, gap)) > 0.35:
					var p: Vector3 = mid + Vector3(sin(a), 0, cos(a)) * 18.0
					add_foe(Db.STAGES[stage_i]["foes"][0][0], Vector3(p.x, horde.ground(p.x, p.z), p.z))
		1:
			_call_out("Stampede", "Do not be where it is going")
			var a: float = rng.randf() * TAU
			var d: = Vector3(sin(a), 0, cos(a))
			for k: int in n:
				var p: Vector3 = mid + d * rng.randf_range(24.0, 38.0) + d.cross(Vector3.UP) * rng.randf_range(-7.0, 7.0)
				horde.spawn(0, Vector3(p.x, horde.ground(p.x, p.z), p.z), foe_hp() * 0.7, foe_dmg(), 1.75, 1.0, 0, false)
		2:
			_call_out("Somebody important", "And friends")
			var p: Vector3 = ring_spot(20.0, 24.0)
			add_foe(7 if minutes() < 8.0 else pick_foe(), p, 5 if minutes() > 5.0 else 1)
			for k: int in n / 2:
				add_foe(pick_foe(), p + Vector3(rng.randf_range(-4, 4), 0, rng.randf_range(-4, 4)))






var _priced: float = 13.0
var _came_with: float = 0.0
var _spent: float = 0.0
const A_STAY: float = 5.0
const A_HAUL: float = 9.0


func _price() -> void:
	if trail.is_empty() and loops == 0:
		_priced = 13.0
	else:
		var rate: float = maxf(0.0, coins - _came_with + _spent) / maxf(1.5, stage_time / 60.0)
		var usual: float = 13.0 * (1.0 + minutes() * 0.28 + minutes() * minutes() * 0.05) * pow(1.32, mini(deep() + 1, 8))
		_priced = clampf((coins * 0.3 + rate * A_STAY * 1.35) / A_HAUL, maxf(_priced * 0.8, usual * 0.3), usual * 3.0)
	_came_with = coins
	_spent = 0.0


func chest_price(big: bool = false) -> int:
	return int(_priced * (1.0 if not big else 2.46) * (1.0 - 0.04 * star("cheap") - 0.04 * star("south") - 0.05 * star("shaft")) * pow(0.88, much("attickey")) * (2.0 if items.has("badpenny") else 1.0) * night.rule("prices"))


func cost_of(t: Dictionary) -> int:
	var x3: float = 3.0 if items.has("doubles") else 1.0
	match str(t["kind"]):
		"chest": return 0 if nov.free_left > 0 or t.has("free") else maxi(3, int(chest_price() * 0.85 * x3))
		"moonchest": return int(chest_price() * GOLD_COST * x3)
		"bigchest": return 0 if nov.free_left > 0 or t.has("free") else int(chest_price(true) * x3)
		"gumball": return maxi(2, int(chest_price() * 0.55 * (1.0 + int(t["n"]) * 0.35)))
		"ware": return int(chest_price() * float([1.2, 1.8, 3.2, 7.0][int(Db.item(t["item"])["r"])]))
		"well": return int(chest_price() * 2.2 * pow(1.6, int(t["n"])))
		"milkbar": return maxi(3, int(chest_price() * 0.6 * (1.0 + int(t["n"]) * 0.5)))
		"jukebox": return maxi(4, int(chest_price() * 0.8 * (1.0 + int(t["n"]) * 0.4)))
		"piggybank": return int(chest_price() * 2.0)
		"nightstand": return 0 if int(t["n"]) > 0 else int(chest_price() * 0.9)
	if Toys.SIZE.has(t["kind"]):
		return int(chest_price() * (1.7 if t["kind"] in ["sentry", "tintank"] else 2.3) * (1.0 + 0.6 * int(items.get(t["kind"], 0))))
	return 0



static func _short(s: String) -> String:
	return s if s.length() < 190 else s.substr(0, s.rfind(" ", 186)) + "..."



func _paid(dt: float) -> void:
	if tune > 0.0:
		tune -= dt
		if fmod(tune, 1.0) < dt:
			horde.burst(hero.pos + Vector3(0, 2.2, 0), 2, 4, 5.0, Color("ff8fd0"), 0.25, 0.8)
		if tune <= 0.0:
			say("The song is over")


func _bought() -> void:
	bought += 1
	heard.emit("shop", bought)
	Sfx.play("coin", 0.8, 0.0)


const CLOUDS: Dictionary = {"steam": Color("ffe3d8"), "yolk": Color("ffb52e"), "lava": Color("ff5a3a")}
const DOORWAY: PackedStringArray = ["downs", "bog", "far", "toybox", "bath", "globe", "library", "garden", "school", "board"]
const FAST: PackedFloat32Array = [65.0, 50.0, 42.0]
const CROWD: PackedInt32Array = [700, 2700, 5400, 6800]



func _gate(to_: String, at: Vector3, yaw: float) -> Dictionary:
	var shut: bool = to_.contains(":")
	var id: String = to_.get_slice(":", 0)
	var t: Dictionary = _thing("gate", at, yaw, "gate" if id == "again" else "gate_" + id)
	t["to"] = id
	t["shut"] = to_.get_slice(":", 1) if shut else ""
	var there: Dictionary = Db.STAGES[0 if id == "again" else Db.stage_at(id)]
	var w: = MeshInstance3D.new()
	var q: = QuadMesh.new()
	q.size = Vector2(5.4, 6.2)
	w.mesh = q
	w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m: = ShaderMaterial.new()
	m.shader = preload("res://art/way.gdshader")
	m.set_shader_parameter("view", load("res://art/ways/%s.jpg" % there["id"]))
	m.set_shader_parameter("dream", preload("res://art/dream.png"))
	m.set_shader_parameter("glow", (there["rim"] as Color).lerp(there["bloom"], 0.35))
	m.set_shader_parameter("deep", there["sky"][0])
	m.set_shader_parameter("arch", DOORWAY.has(id))
	m.set_shader_parameter("open", 0.0)
	w.material_override = m
	w.position = Vector3(0, 2.9, 0)
	(t["node"] as Node3D).add_child(w)
	t["view"] = m
	t["grow"] = 0.0
	if shut:
		((t["node"] as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("tint", Color(0.42, 0.4, 0.56))
	return t


func _thing(kind: String, at: Vector3, yaw: float, looks: String = "") -> Dictionary:
	var toy: bool = Toys.SIZE.has(kind)
	var mi: MeshInstance3D = World.single("i_" + kind if toy else looks if not looks.is_empty() else kind)
	mi.position = at
	mi.rotation.y = yaw
	var s: float = 1.25 if kind in ["chest", "bigchest", "moonchest", "gumball", "bench", "hamper"] else 1.35 if toy else 1.0
	mi.scale = Vector3.ONE * s
	(mi.material_override as ShaderMaterial).set_shader_parameter("bounce", 0.0)
	add_child(mi)
	world.block(kind, at, yaw, s)
	var t: Dictionary = {"kind": kind, "at": at, "node": mi, "used": false, "wait": 0.0, "n": 0}
	things.append(t)
	if kind == "stall":
		for k: int in 3:
			_ware(t, k)
	elif kind == "nightstand":
		_lay(t, Gadget.on_stand(seed_ + loops * 31, stage_i, _stands))
		_stands += 1
	return t



func _to_the_moon(from: Vector3) -> void:
	if boss != null:
		say("Not in the middle of a fight. It might follow you")
		return
	hero.vel = Vector3(0, sqrt(2.0 * Hero.GRAVITY * hero.gravity * (OVER + 22.0)), 0)
	hero.grounded = false
	hero.jumps_left = int(stat["jumps"])
	hero.guard(3.0)
	_leap = from.y + OVER
	whee = 4.0
	Sfx.play("boing", 0.55, 0.0)
	Sfx.play("evolve", 1.5, -6.0)
	fx.ring(from, 7.0, Color("e8f0ff"), 0.6)
	fx.ring(from, 12.0, Color("ffe9a0"), 0.9)


const OVER: float = 44.0
var _leap: float = INF


func _over_the_moon() -> void:
	if hero.grounded and hero.vel.y <= 0.0:
		_leap = INF
	if _leap == INF or hero.pos.y < _leap or not hero.alive:
		return
	_leap = INF
	if trail.has("over"):
		say("You have been up here tonight. The view is still nice")
		return
	shouted.emit("Over the moon", "Nobody is supposed to come up here")
	Sfx.play("win", 1.0, -4.0)
	if co != null:
		co.use({"to": "over"})
	else:
		Sfx.play("gate")
		leave_for("over")



func lift_up(at: Vector3) -> void:
	var t: Dictionary = _thing("chest", at + Vector3(0.3, 0, 3.8), atan2(- at.x, - at.z))
	t["free"] = true



func _lay(t: Dictionary, id: String) -> void:
	if t.has("toy"):
		(t["toy"] as Node).queue_free()
	var mi: MeshInstance3D = World.single("i_g_" + id)
	(mi.material_override as ShaderMaterial).set_shader_parameter("bounce", 0.0)
	mi.position = Vector3(0, 1.95, 0)
	mi.scale = Vector3.ONE * 0.95
	(t["node"] as Node3D).add_child(mi)
	t["toy"] = mi
	t["holds"] = id



func _ware(stall: Dictionary, k: int) -> void:
	var id: String = ""
	for tries: int in 20:
		id = random_item(mini(k, 1))
		if not things.any(func(t: Dictionary) -> bool: return t.get("item", "") == id):
			break
	var turn: = Basis(Vector3.UP, (stall["node"] as Node3D).rotation.y)
	var mi: MeshInstance3D = World.single("i_" + id)
	mi.position = stall["at"] + turn * Vector3(-1.15 + 1.15 * k, 1.78, 0.42)
	mi.rotation.y = (stall["node"] as Node3D).rotation.y
	mi.scale = Vector3.ONE * 0.62
	(mi.material_override as ShaderMaterial).set_shader_parameter("bounce", 0.0)
	add_child(mi)
	things.append({"kind": "ware", "item": id, "at": stall["at"] + turn * Vector3(-1.15 + 1.15 * k, 0.0, 1.5), "node": mi, "used": false, "wait": 0.0, "n": 0, "stall": stall})


func _reach(kind: String) -> float:
	return {"gong": 5.5, "gate": 4.6, "bigchest": 3.6, "moonchest": 3.6, "trampoline": 1.5, "ware": 2.4, "stall": 0.0}.get(kind, 3.0)


func _things(dt: float, use: bool) -> void:
	prompt = ""
	prompt_ok = true
	var best: Dictionary = {}
	var bd: float = 99.0
	for t: Dictionary in things:
		t["wait"] = float(t["wait"]) - dt
		var d: float = Vector2(t["at"].x - hero.pos.x, t["at"].z - hero.pos.z).length()
		if t.has("toy"):
			(t["toy"] as Node3D).rotation.y += dt * 1.1
		if t["kind"] == "moonchest" and not t["used"] and d < 60.0 and t["wait"] <= 0.0:
			t["wait"] = 0.55
			horde.burst(t["at"] + Vector3(randf_range(-0.8, 0.8), 2.0, randf_range(-0.8, 0.8)), 2, 2, 2.0, Color("ffd75a"), 0.42, 1.6)
		if t["kind"] == "ware":
			(t["node"] as Node3D).rotation.y += dt * 0.9
		if t["kind"] == "page":
			var leaf: Node3D = t["node"]
			leaf.rotation.y += dt * 1.2
			leaf.position.y = t["at"].y + 0.7 + sin(time * 2.0) * 0.18
			if not t["used"] and d < 2.4 and absf(t["at"].y - hero.pos.y) < 3.5 and hero.alive:
				_read(t)
			continue
		if t["kind"] == "friend":
			if not t["used"] and d < 2.6 and absf(t["at"].y - hero.pos.y) < 3.5 and hero.alive and t["wait"] <= 0.0:
				t["wait"] = 1.0
				if co != null:
					co.use(t)
				else:
					_use(t)
			continue
		if t["kind"] == "moonspring":
			if d < 2.2 and absf(hero.pos.y - t["at"].y) < 1.6 and t["wait"] <= 0.0 and hero.alive:
				t["wait"] = 1.0
				heard.emit("top", 1)
				_to_the_moon(t["at"])
			elif t["wait"] <= 0.0:
				t["wait"] = 0.3
				horde.burst(t["at"] + Vector3(randf_range(-1.6, 1.6), 0.6, randf_range(-1.6, 1.6)), 2, 1, 3.0, Color("e8f0ff"), 0.3, 1.4)
			continue
		if t["kind"] == "trampoline":
			if d < 1.5 and hero.pos.y < t["at"].y + 1.2 and hero.pos.y > t["at"].y - 1.0 and t["wait"] <= 0.0 and hero.alive:
				t["wait"] = 0.4
				hero.vel.y = 23.0 + minf(4.0, stat["jump"] * 0.2)
				hero.grounded = false
				hero.jumps_left = int(stat["jumps"])
				whee = 2.5
				vow.bounced(t["at"])
				Sfx.play("boing", randf_range(0.95, 1.1), -3.0)
				fx.ring(t["at"], 3.0, Color("5ff0e4"), 0.3)
			continue
		if not t["used"] and d < _reach(t["kind"]) and absf(t["at"].y - hero.pos.y) < 4.0 and d < bd:
			bd = d
			best = t
	if best.is_empty():
		return
	if best["kind"] == "ware" and _shade_left > 0.0 and boss == null:
		_shade_left -= dt
		hero.cover(0.3)
	var cost: int = cost_of(best)
	match str(best["kind"]):
		"chest": prompt = "Open the chest: a surprise"
		"bigchest": prompt = "Open the big chest: better things, pick 1 of 3"
		"moonchest": prompt = "Open the moon chest: one of the very best things"
		"gumball": prompt = "Try your luck"
		"shrine": prompt = "Wake the stone sleeper: win a fight for a good item"
		"bench":
			var w: String = _worst()
			prompt = "Brew your %s into something better. 1 time in 3 it burns" % Db.item(w)["name"] if not w.is_empty() else "Bring an item to brew"
			prompt_ok = not w.is_empty()
		"oddoor": prompt = "A door in the middle of nowhere. Knock"
		"smallbell":
			prompt = "Ring the small bell: a harder boss, and one more item" if not called else ""
		"deal": prompt = "Make a deal with the devil: a strong item, but it is cursed"
		"angel": prompt = "Touch the night light: a free gift from the angel"
		"hamper":
			prompt = "Throw away an item you do not want, for a few coins" if not spare().is_empty() else "The laundry basket. You have nothing to throw away"
			prompt_ok = not spare().is_empty()
		"ware": prompt = "%s: %s" % [Db.item(best["item"])["name"], _short(words_of(best["item"], true))]
		"milkbar":
			prompt = "Warm milk: heals half your health" if hero.hp < stat["hp"] - 0.5 else "Warm milk. Come back when you are hurt"
			prompt_ok = hero.hp < stat["hp"] - 0.5
			if not prompt_ok:
				cost = 0
		"well": prompt = "The wishing well: every weapon you have goes up a level. Each wish costs more"
		"jukebox":
			prompt = "Play your song: you attack 50% faster for 30 seconds" if tune <= 0.0 else ""
		"piggybank": prompt = "Feed the pig: it gives you %d back in the next place" % int(cost * 2.2)
		"nightstand":
			var g: Dictionary = Db.gadget(best["holds"])
			prompt = "%s: %s" % [g["name"] if gadget.id.is_empty() else "Swap for " + g["name"], _short(g["what"])]
		"gong":
			prompt = "Ring the gong and the boss will come" if not called else ""
		"gate" when not str(best["shut"]).is_empty():
			prompt = "%s is shut: %s" % [Db.STAGES[Db.stage_at(best["to"])]["name"], {"fast": "the boss took you too long", "crowd": "too few bad dreams beaten here"} [best["shut"]]]
			prompt_ok = false
		"gate": prompt = "You have been everywhere. Start all over, much harder" if best["to"] == "again" else "Crawl under the bed" if best["to"] == "under" else "Go to " + Db.STAGES[Db.stage_at(best["to"])]["name"].replace("The ", "the ")
		_: prompt = "%s: %s" % [Db.item(best["kind"])["name"], _short(words_of(best["kind"], true))]
	if prompt.is_empty():
		return
	if cost > 0:
		prompt += "|%d" % cost
		prompt_ok = coins >= cost
	if not use or prompt.is_empty():
		return
	if not prompt_ok:
		Sfx.play("no", 1.0, -4.0)
		if cost > 0 and coins < cost:
			say("You need %d more %s" % [ceili(cost - coins), "coin" if ceili(cost - coins) == 1 else "coins"])
		return
	coins -= cost
	_spent += cost
	paid = cost
	if co != null and best["kind"] in ["gong", "gate", "shrine", "smallbell"]:
		co.use(best)
	else:
		_use(best)


func _use(t: Dictionary) -> void:
	var at: Vector3 = t["at"]
	if lesson and str(t["kind"]) != "chest":
		say("Not during the lesson")
		return
	match str(t["kind"]):
		"friend": choir.join(t)
		"chest":
			_open(t)
			nov.free_left = maxi(0, nov.free_left - 1)
			chests += 1
			heard.emit("chests", chests)
			odd.butter(at)
			for k: int in 2 * much("badpenny"):
				give(random_item())
			if star("point") > 0 and chests % 4 == 0:
				give(random_item())
			_out_of(at, random_item(2 if full("luck") and chests == 1 else 0))
		"bigchest":
			_open(t)
			nov.free_left = maxi(0, nov.free_left - 1)
			chests += 1
			heard.emit("chests", chests)
			odd.butter(at)
			_offer_items(1, 3, BIG_W)
		"moonchest":
			_open(t)
			chests += 1
			heard.emit("chests", chests)
			heard.emit("golden", 1)
			fx.ring(at, 9.0, Color("ffcf4a"), 0.8)
			horde.burst(at + Vector3(0, 1.4, 0), 2, 46, 13.0, Color("ffd75a"), 0.34, 1.2)
			Sfx.play("evolve", 0.8, 0.0)
			_out_of(at, random_item(3))
		"nightstand":
			t["n"] = int(t["n"]) + 1
			var g: Dictionary = Db.gadget(t["holds"])
			var was: String = gadget.take(t["holds"])
			if was.is_empty():
				(t["toy"] as Node).queue_free()
				t.erase("toy")
				t["used"] = true
			else:
				_lay(t, was)
			shouted.emit(g["name"], "%s. Use it with %s" % [g["what"], LocalInput.name_of("gadget")])
			Sfx.play("item", 1.1, -1.0)
			fx.ring(at, 3.0, Color("b48aff"), 0.4)
		"gumball":
			t["n"] = int(t["n"]) + 1
			var x: float = rng.randf() - stat["luck"] * 0.12
			Sfx.play("gulp", randf_range(0.9, 1.1), -2.0)
			if x < 0.4:
				give(random_item())
			elif x < 0.55:
				horde.pick(4, at + Vector3(0, 1.5, 0), 1, 1)
				say("A heart")
			elif x < 0.7:
				horde.pick(1, at + Vector3(0, 1.5, 0), Db.need(level) * 0.12, 5)
				say("Stars!")
			else:
				say("Bad luck. Nothing came out")
			if int(t["n"]) >= 4:
				t["used"] = true
				say("The machine is empty")
		"ware":
			t["used"] = true
			(t["node"] as Node3D).visible = false
			horde.burst((t["node"] as Node3D).position, 2, 14, 5.0, Color("ffd8f0"), 0.22, 0.6)
			_bought()
			give(t["item"])
			t["stall"]["n"] = int(t["stall"]["n"]) + 1
			t["stall"]["used"] = int(t["stall"]["n"]) >= 3
		"well":
			t["n"] = int(t["n"]) + 1
			_bought()
			arms.lift()
			recount()
			fx.ring(at, 7.0, Color("8fdcff"), 0.6)
			horde.burst(at + Vector3(0, 1.6, 0), 2, 26, 8.0, Color("fff0a8"), 0.28, 0.9)
			Sfx.play("splash", 1.1, -4.0)
			Sfx.play("evolve", 1.35, -7.0)
			say(["All your weapons are one level up", "Heard you. One level up for all of them", "Splash. Another level for every weapon"][(int(t["n"]) - 1) % 3])
		"milkbar":
			t["n"] = int(t["n"]) + 1
			t["used"] = int(t["n"]) >= 5
			_bought()
			hero.heal(stat["hp"] * 0.5)
			Sfx.play("gulp", 1.0, 0.0)
			fx.ring(hero.pos, 4.0, Color("fff0f6"), 0.5)
			horde.burst(hero.pos + Vector3(0, 1.0, 0), 2, 16, 5.0, Color("ffc0d8"), 0.26, 0.7)
			if t["used"]:
				say("The machine is empty")
		"jukebox":
			t["n"] = int(t["n"]) + 1
			tune = 30.0
			_bought()
			Sfx.play("disco", 1.0, 0.0)
			fx.ring(at, 12.0, Color("ff7ab0"), 0.8)
			say("They are playing your song")
		"piggybank":
			t["used"] = true
			savings = int(chest_price() * 2.0) * 22 / 10
			_bought()
			say("The pig keeps it safe for you")
		"shrine":
			t["used"] = true
			start_fight(at, 5 + int(minutes() * 0.7))
			shouted.emit("The stone sleeper woke up", "Beat them all for an item")
		"bench":
			var w: String = _worst()
			var r: int = Db.item(w)["r"]
			t["used"] = true
			spend_item(w)
			if rng.randf() < BURNS:
				shouted.emit("It burned", "The pot ate your %s" % Db.item(w)["name"])
				horde.burst(at + Vector3(0, 1.4, 0), 0, 16, 5.0, Color(0.42, 0.36, 0.5, 0.9), 1.1, 0.9)
				Sfx.play("no", 0.8, -1.0)
				Sfx.play("steam", 0.8, -2.0)
			else:
				horde.burst(at + Vector3(0, 1.4, 0), 2, 24, 8.0, Color("8fe88a"), 0.28, 0.7)
				give(random_item(mini(3, r + 1)))
		"oddoor":
			t["used"] = true
			Sfx.play("gate", 1.4, -5.0)
			create_tween().tween_property(t["node"], "scale", Vector3(1, 0.02, 1), 0.5).set_delay(0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
			horde.burst(at + Vector3(0, 1.4, 0), 2, 18, 6.0, Color("ffd98a"), 0.25, 0.8)
			night.knock()
		"smallbell":
			t["used"] = true
			night.ring(at)
		"hamper":
			_basket = at
			Sfx.play("chest", 0.8, -4.0)
			dump_ready.emit()
		"deal":
			t["used"] = true
			_other_gone("angel")
			Sfx.play("roar", 1.5, -3.0)
			fx.ring(at, 6.0, Color("ff5a7a"), 0.6)
			_offer_special(Db.DEVIL)
		"angel":
			t["used"] = true
			_other_gone("deal")
			Sfx.play("evolve", 1.3, -2.0)
			fx.ring(at, 8.0, Color("fff6d0"), 0.9)
			_offer_special(Db.ANGEL)
		"gong":
			t["used"] = true
			called = true
			Sfx.play("gong", 1.0, 2.0)
			shake(0.6)
			fx.ring(at, 26.0, Color("ffe08a"), 1.1)
			boss_comes(boss_kind, at)
		"gate":
			t["used"] = true
			Sfx.play("gate")
			to = t["to"]
			_onward()
			over = true
			stage_left.emit()
		_:
			t["used"] = true
			(t["node"] as Node3D).visible = false
			toys.bought_at(at)
			_bought()
			give(t["kind"])
			fx.ring(at, 5.0, Color("ffcf3f"), 0.5)
			heard.emit("toys", Toys.SIZE.keys().filter(func(id: String) -> bool: return items.has(id)).size())



func _other_gone(kind: String) -> void:
	for t: Dictionary in things:
		if t["kind"] == kind and not t["used"]:
			t["used"] = true
			(t["node"] as Node3D).visible = false
			horde.burst(t["at"] + Vector3(0, 1.2, 0), 0, 18, 5.0, Color("fff6e0") if kind == "angel" else Color(0.42, 0.3, 0.6, 0.9), 0.9, 0.8)



func _read(t: Dictionary) -> void:
	t["used"] = true
	(t["node"] as Node3D).visible = false
	horde.burst((t["node"] as Node3D).position, 2, 20, 6.0, Color("fff0b0"), 0.24, 0.8)
	fx.ring(t["at"], 4.0, Color("fff0b0"), 0.5)
	Sfx.play("card", 0.8, 0.0)
	heard.emit("page", stage_i + 1)



func spare() -> PackedStringArray:
	var a: PackedStringArray = []
	for i: String in items:
		if int(Db.item(i)["r"]) != Db.RELIC:
			a.append(i)
	return a


func scrap_of(id: String) -> int:
	return maxi(1, int(chest_price() * float([0.15, 0.3, 0.6, 1.2, 0.5, 0.5][mini(int(Db.item(id)["r"]), 5)])))



func dump(id: String) -> void:
	if not spare().has(id):
		return
	coins += scrap_of(id)
	spend_item(id)
	horde.burst(_basket + Vector3(0, 1.6, 0), 2, 14, 6.0, Color("ffd8f0"), 0.26, 0.7)
	Sfx.play("gulp", randf_range(0.8, 0.95), 0.0)


func _worst() -> String:
	var w: String = ""
	for i: String in items:
		if int(Db.item(i)["r"]) < 3 and not Db.item(i).has("toy") and not Db.item(i).has("trick") and (w.is_empty() or Db.item(i)["r"] < Db.item(w)["r"]):
			w = i
	return w



func start_fight(at: Vector3, n: int, kind: int = -1) -> void:
	_fight = {"left": 0, "at": at, "ids": []}
	for k: int in n:
		var a: float = TAU * k / n
		var p: Vector3 = at + Vector3(sin(a), 0, cos(a)) * 9.0
		p.y = horde.ground(p.x, p.z)
		(_fight["ids"] as Array).append(add_foe(kind if kind >= 0 else 7 if k == 0 else pick_foe(), p, 1 + k % 5 if k < 3 else 0))
	Sfx.play("shrine")


func _open(t: Dictionary) -> void:
	t["used"] = true
	var m: ShaderMaterial = (t["node"] as MeshInstance3D).material_override
	create_tween().tween_method(func(x: float) -> void: m.set_shader_parameter("pose", Vector4(1.05, 0, x * 3.99, 0)), 0.0, 0.99, 0.25)
	horde.burst(t["at"] + Vector3(0, 1.0, 0), 2, 22, 8.0, Color("ffe08a"), 0.25, 0.7)
	Sfx.play("chest", 1.0, -2.0)




const DRAW: float = 0.62
var _drawing: bool = false
func _out_of(at: Vector3, id: String) -> void:
	_drawing = true
	give(id)
	_drawing = false
	var r: int = int(Db.item(id)["r"])
	var mi: MeshInstance3D = World.single("i_" + Db.item(id).get("pic", id))
	(mi.material_override as ShaderMaterial).set_shader_parameter("bounce", 0.0)
	mi.position = at + Vector3(0, 3.0, 0)
	mi.visible = false
	add_child(mi)
	var others: Array = Db.ITEMS.filter(func(d: Dictionary) -> bool: return int(d["r"]) <= 3 and d["id"] != id)
	var last: MeshInstance3D = null
	var t: float = 0.0
	var many: int = 6
	var w: Tween = create_tween()
	for k: int in many:
		var d: Dictionary = others[randi() % others.size()]
		var o: MeshInstance3D = World.single("i_" + str(d.get("pic", d["id"])))
		(o.material_override as ShaderMaterial).set_shader_parameter("bounce", 0.0)
		o.position = at + Vector3(0, 0.8 + 2.2 * sqrt((k + 1.0) / many), 0)
		o.rotation.y = TAU * 0.13 * k
		o.scale = Vector3.ONE * lerpf(0.5, 1.15, (k + 1.0) / many)
		o.visible = false
		add_child(o)
		var before: MeshInstance3D = last
		w.tween_callback(func() -> void:
			if before != null:
				before.queue_free()
			o.visible = true
			Sfx.climb("tick", k, -5.0, 7))
		var wait: float = DRAW * (0.6 + 0.8 * k / (many - 1.0)) / many
		w.tween_interval(wait)
		t += wait
		last = o
	w.tween_callback(func() -> void:
		last.queue_free()
		mi.visible = true
		horde.burst(mi.position, 2, 8 + 9 * mini(r, 3), 6.0 + 2.0 * mini(r, 3), Db.RARITY_COLOR[r].lightened(0.3), 0.22, 0.7)
		Sfx.reveal([0, 0, 1, 2, 3, 0, 2][r], -2.0))
	w.tween_property(mi, "scale", Vector3.ONE * (1.5 + 0.2 * mini(r, 3)), 0.28).from(Vector3.ONE * 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	w.tween_property(mi, "rotation:y", TAU * (0.7 + 0.2 * r), 0.9 + 0.2 * mini(r, 3))
	w.tween_property(mi, "scale", Vector3.ONE * 0.05, 0.2)
	w.tween_callback(mi.queue_free)


func _fighting(dt: float) -> void:
	if _fight.is_empty():
		return
	_open_t -= dt
	if _open_t > 0.0:
		return
	_open_t = 0.25
	var left: int = 0
	for id: int in _fight["ids"]:
		left += int(horde.foe_alive(id))
	_fight["left"] = left
	if left > 0 and time > float(_fight.get("until", INF)):
		for id: int in _fight["ids"]:
			if horde.foe_alive(id):
				horde.foe_leave(id)
		_fight = {}
		_rival = maxf(_rival, 60.0)
		say("The three got bored and went home")
		return
	if left == 0:
		var at: Vector3 = _fight["at"]
		if _fight.has("until"):
			_rival = maxf(_rival, 60.0)
		_fight = {}
		if co != null:
			co.fight_won(at)
		fight_won(at)


func fight_won(at: Vector3) -> void:
	shrines += 1
	heard.emit("shrines", shrines)
	fx.ring(at, 9.0, Color("9cff9a"), 0.7)
	if not night.fight_won(at):
		give(random_item(1))



func boss_comes(kind: int, at: Vector3, id: int = -1) -> void:
	called = true
	_bye = 0.0
	horde.lift_rocks(world.gong_at, 2.6)
	for t: Dictionary in things:
		if t["kind"] == "gong":
			t["used"] = true
			create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN).tween_property(t["node"], "position:y", (t["node"] as Node3D).position.y - 9.0, 0.7)
	boss_kind = kind
	boss = (Boss if kind < 16 else PathBoss if kind < 21 else BiomeBoss).new(self, kind, at)
	if id >= 0:
		boss.id = id
		Sfx.play("gong", 1.0, 2.0)
	hurt_in_boss = false
	boss_came.emit(Db.FOES[kind]["name"], Db.FOES[kind]["title"])
	_event = maxf(_event, 20.0)
	hero.safe = maxf(hero.safe, 1.5)
	pests._next = maxf(pests._next, 20.0)



func prize() -> float:
	return (Db.need(level) + Db.need(level + 1)) * (1.7 if level >= LEAP else 1.0) * dearer()


func fight_left() -> int:
	return int(_fight.get("left", 0)) if not _fight.is_empty() else 0


func _boss_down(at: Vector3) -> void:
	boss_goes(at, [])



func boss_goes(at: Vector3, list: PackedStringArray, late: bool = false) -> void:
	if boss != null:
		boss.gone()
	boss = null
	called = true
	if late:
		_gates(list)
		return
	boss_kills += 1
	boss_gone.emit()
	_event = maxf(_event, 25.0)
	_rival = maxf(_rival, 30.0)
	pests._next = maxf(pests._next, 25.0)
	shake(1.0)
	Sfx.play("bossdown", 1.0, 1.0)
	arms.later(0.55, func() -> void: Sfx.play("win", Sfx.tuned()))
	heard.emit("boss", stage_i + 1)
	if not hurt_in_boss:
		heard.emit("clean_boss", 1)
	horde.clear_bolts(at, 300.0)
	night.boss_beaten()
	horde.pick(6, at, 3.0 * float(level_def["zs"]), 5 + trail.size() * 2)
	horde.pick(4, at, 1, 1)
	for k: int in 5:
		fx.ring(at, 5.0 + k * 6.0, Color("fff0a0"), 0.5 + k * 0.18)
	var ends: bool = here().has("end")
	_slept = here()["id"] == "far"
	if ends:
		horde.clear_foes(true)
	if co == null or co.host:
		list = gates_for(ways_on())
		if co != null:
			co.boss_down(at, list)
	horde.daze(at, 60.0, FAREWELL, 0.0)
	_bye = FAREWELL
	var clean: bool = not hurt_in_boss
	if co != null:
		_gates(list, clean)
	else:
		hero.safe = maxf(hero.safe, FAREWELL + 0.5)
	_left = func() -> void:
		if co == null:
			_gates(list, clean)
		_leaves(ends, list)


const FAREWELL: float = 2.8


func _leaves(ends: bool, list: PackedStringArray) -> void:
	if star("point2") > 0:
		give(random_item(1))
	if here()["id"] == "under":
		_offer_special(Db.RELIC)
	else:
		_offer_items(1)
	if not news.is_empty():
		shouted.emit("A new way is open", " and ".join(news))
	if ends or Edition.demo():
		ended.emit(true)
	elif Array(list).filter(func(w: String) -> bool: return not w.contains(":")).size() > 1:
		say("The gates are open. Pick a way, or stay for more loot while the moon wakes up" + _guest_words())
	else:
		say("The gate is open. Leave, or stay for more loot while the moon wakes up" + _guest_words())


func _guest_words() -> String:
	return {"deal": ". Something dark is waiting there too", "angel": ". And somebody left a light on for you"}.get(visitor, "")



func _gates(list: PackedStringArray, clean: bool = false) -> void:
	gates_list = list
	visitor = ""
	horde.lift_rocks(world.gong_at, 2.6)
	var mid: float = atan2(- world.gong_at.x, - world.gong_at.z)
	var far: float = maxf(9.0, list.size() * 3.4)
	var step_: float = 9.0 / far
	var put: Callable = func(kind: String, k: float) -> Dictionary:
		var a: float = mid + k * step_
		var p: Vector3 = world.gong_at + Vector3(sin(a), 0, cos(a)) * far
		p.y = horde.ground(p.x, p.z)
		return _thing(kind, p, a)
	var half: float = (list.size() - 1) * 0.5
	for k: int in list.size():
		var a: float = mid + (k - half) * step_
		var p: Vector3 = world.gong_at + Vector3(sin(a), 0, cos(a)) * far
		p.y = horde.ground(p.x, p.z)
		var t: Dictionary = _gate(list[k], p, a)
		if gate.is_empty():
			gate = t
	recount()
	if not here().has("end") and not Edition.demo():
		visitor = vow.visitor(clean)
		if visitor == "angel" and night.sum("dark") > 0.0:
			visitor = "deal"
		if not visitor.is_empty():
			put.call(visitor, half + 0.85 if visitor == "deal" else - half - 0.85)
		put.call("well", - half - 0.85 if visitor != "angel" else half + 0.85)




const COOL: float = 60.0
const ALWAYS: PackedStringArray = ["You need", "Not ", "The machine is empty", "saw nothing", "Heads!", "Who, me?", "Caught", "Hardly any stars", "Knocked down", "reeling you in", "shell left"]
var _said: Dictionary = {}
func say(w: String) -> void:
	var key: String = w.get_slice(".", 0).get_slice(":", 0).get_slice("!", 0).left(24)
	if not Array(ALWAYS).any(func(a: String) -> bool: return w.contains(a)) and time - float(_said.get(key, -999.0)) < COOL:
		return
	_said[key] = time
	said.emit(w)


func shake(x: float) -> void:
	_shake = minf(1.2, maxf(_shake, x))


func take_shake(delta: float) -> float:
	_shake = maxf(0.0, _shake - delta * 1.7)
	return _shake * _shake


func _dead() -> void:
	Sfx.play("die")
	shake(1.0)
	if co != null:
		downed.emit()
		co.fell()
	else:
		ended.emit(false)





func finally_() -> void:
	if not over:
		ended.emit(false)



func get_up(part: float) -> void:
	hero.wake(stat["hp"] * part)
	horde.set_hero(0, hero.pos, Vector3.ZERO, true)
	horde.area(hero.pos, 9.0, 60.0 * power(), 41, 24.0)
	fx.ring(hero.pos, 9.0, Color("ff8fb5"), 0.7)
	Sfx.play("evolve")
	woken.emit()


func level_up(l: int) -> void:
	while level < l:
		_leveled()
	if pending <= 0:
		_leveled()
		level = l
	_cards()



func pick_for_me() -> void:
	var b: = Bot.new()
	for k: int in 200:
		if pending <= 0:
			break
		if offers.is_empty():
			_deal()
			if offers.is_empty():
				_no_cards()
				break
		choose(b.pick(self))
	hurried.emit()



func catch_up(team: int, places: int) -> void:
	pending = team - 1
	level = team
	pick_for_me()
	for k: int in places * 3:
		give(random_item())
	coins = chest_price() * 4.0


func leave_for(id: String) -> void:
	to = id
	if not picks.is_empty():
		if int(Db.item(picks[0])["r"]) == Db.DEVIL:
			decline()
		else:
			pick_item(picks[0])
	_onward()
	over = true
	stage_left.emit()



func _onward() -> void:
	if here().has("end"):
		heard.emit("loop", loops * 17 + Array(trail).filter(func(id: String) -> bool: return Db.STAGES[Db.stage_at(id)].has("end")).size())




func change() -> int:
	return int(sqrt(maxf(0.0, coins)) * 0.45)


func pay() -> int:
	return change() + int((kills * 0.022 + boss_kills * 20.0 + (trail.size() - 1 + loops * 4) * 8.0 + level * 1.0 + zeds + 10.0) * float(level_def["zs"]) * (1.0 + 0.05 * star("zs") + 0.05 * star("seat")) * (1.5 if first_nights else 1.0))



func crowd(alpha: float, delta: float, cam: Camera3D = null) -> void:
	if cam != null:
		var s: Vector2 = get_viewport().get_visible_rect().size if is_inside_tree() else Vector2(16, 9)
		horde.look(cam.global_transform if cam.is_inside_tree() else cam.transform, tan(deg_to_rad(cam.fov) * 0.5), s.x / maxf(1.0, s.y))
	horde.draw(alpha, delta)


func draw(alpha: float, delta: float) -> void:
	hero.draw(alpha, delta)
	world.sink_moon(hero.position.y - world.stair_at.y if world.stair_at != Vector3.INF else 0.0)
	pals.draw(delta)
	movers.draw(alpha, delta)
	choir.draw(delta)
	moon.draw(alpha, delta)
	toys.draw(delta)
	odd.draw(delta)
	quirk.draw(delta)
	nov.draw(delta)
	gadget.draw(delta)
	if boss != null:
		boss.draw(alpha, delta)
	if co != null:
		for m: Mate in co.mates.values():
			m.draw(delta)
	if not moon.down():
		RenderingServer.global_shader_parameter_set("moon_open", 0.0 if _slept else clampf(mood() / 7.0, 0.0, 1.0))
	for t: Dictionary in things:
		if t["kind"] in ["gong", "gate"]:
			((t["node"] as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("pose", Vector4(time * 1.5, 0, 0, 0))
		if t["kind"] == "gate" and t["grow"] < 1.0:
			t["grow"] = minf(1.0, t["grow"] + delta / 1.8)
			var up: float = 1.0 - clampf(t["grow"] * 1.8, 0.0, 1.0)
			(t["node"] as Node3D).position.y = t["at"].y - 7.4 * up * up * up
			if t["shut"] == "":
				(t["view"] as ShaderMaterial).set_shader_parameter("open", smoothstep(0.55, 1.0, t["grow"]))
		elif t["kind"] == "gong" and gate.has("node") and (t["node"] as Node3D).visible:
			var n: Node3D = t["node"]
			n.position.y -= delta * 5.0
			n.visible = n.position.y > t["at"].y - 7.0
