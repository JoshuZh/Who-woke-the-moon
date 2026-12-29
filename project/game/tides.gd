class_name Tides
extends RefCounted



const LONELY: PackedStringArray = ["nurse", "crown", "coupon", "wishbone", "bookmark", "nightcap", "horns", "stardust", "ticket", "oddbutton", "attickey", "butterfingers", "leftover", "bubblewrap", "penny", "snooze", "gluestick", "glasses"]

var run: Run
var horde: Horde
var _t: float = 0.0
var _sum: Dictionary = {}
var _hops: int = 0
var _hopped: int = 0
var midnight: float = 0.0
var shaken: float = 0.0
var _bites: int = 0
var _burn: float = 0.0


func setup(r: Run) -> void:
	run = r
	horde = r.horde


func n(id: String) -> int:
	return run.much(id)


func held() -> bool:
	return run.moon != null and run.moon.looking()





func _now() -> Dictionary:
	var h: Hero = run.hero
	var o: Dictionary = {}
	var down: bool = held()
	if n("espresso") > 0 and down:
		o["haste"] = 0.15 * n("espresso")
	if n("fizz") > 0:
		o["haste"] = float(o.get("haste", 0.0)) + 0.05 * n("fizz") * mini(h.hops, 24 if run.pairs.has("soda") else 12)
	if n("wellies") > 0:
		o["speed"] = minf(3.0, 0.12 * n("wellies") * (horde.tower() / 2 * 2))
	if n("tea") > 0 and not h.grounded:
		o["regen"] = 0.8 * n("tea")
	if n("lid") > 0 and down:
		o["armor"] = 13.0 * n("lid")
	if n("monocle") > 0:
		o["crit"] = 0.03 * n("monocle") * floorf(clampf(h.pos.y - horde.ground(h.pos.x, h.pos.z) - 1.0, 0.0, 10.0))
	if n("lightsleep") > 0 and not h.grounded:
		o["evade"] = Db.odds("lightsleep", n("lightsleep"))
	if n("whistle") > 0 and shaken > 0.0:
		o["boss"] = 0.5 * n("whistle")
	return o


func add_to(s: Dictionary) -> void:
	for k: String in _sum:
		s[k] += float(_sum[k])
	if run.moon != null:
		s["hp"] += 4.0 * n("sponge") * run.moon.pulls
	if run.items.has("wolfpelt"):
		s["crit"] += 0.08 * run.moods() * n("wolfpelt")


func power() -> float:
	var p: float = run.moon.sneak() if run.moon != null else 1.0
	if run.items.has("cheese") and run.moon != null:
		p += (0.1 if run.pairs.has("diet") else 0.05) * n("cheese") * mini(run.moon.pulls, 10)
	if run.items.has("lasttoast") and hungry():
		p += 0.32 * n("lasttoast")
	if run.items.has("slippers") and midnight <= 0.0:
		p *= 1.0 + 0.8 * n("slippers")
	return p


func hungry() -> bool:
	return run.hero.hp < run.stat["hp"] * 0.5



func reach() -> float:
	var x: float = 1.0
	if run.items.has("sparebatt"):
		x += 0.25 * n("sparebatt")
	if run.items.has("lasttoast") and hungry():
		x += 2.0
	return x




func step(dt: float) -> void:
	var h: Hero = run.hero
	shaken -= dt
	if midnight > 0.0:
		midnight -= dt
		if midnight <= 0.0 and run.items.has("slippers"):
			run.fx.ring(h.pos, 2.5, Color("bff4ff"), 0.4)
			Sfx.busy("shrine", 2.0, -8.0)
	if h.hops > _hops and n("seconds") > 0:
		_hopped += 1
		if _hopped % 3 == 0:
			for k: int in mini(n("seconds"), run.arms.slots.size()):
				run.arms.later(0.05 + 0.06 * k, run.arms.fire.bind(run.arms.slots[(_hopped / 3 + k) % run.arms.slots.size()]))
	_hops = h.hops
	_t -= dt
	if _t <= 0.0:
		_t = 0.25
		var now: Dictionary = _now()
		if now != _sum:
			_sum = now
			run.recount()
	if held():
		_under(dt)



func _under(dt: float) -> void:
	var m: Gaze = run.moon
	if n("bathplug") > 0:
		horde.pull(m.at, 20.0 + 2.0 * n("bathplug"), 60.0 * dt)
	_burn -= dt
	if _burn <= 0.0:
		_burn = 0.5
		if n("vacuum") > 0:
			horde.vacuum_near(run.hero.pos, 14.0 + 3.0 * n("vacuum"))
		var hot: int = n("shades") + n("bathplug")
		if hot > 0:
			horde.area(m.at, m.radius() + 1.0, (16.0 + 18.0 * hot) * run.item_power(), 60, 0.0)
	var got: int = m.count - _bites
	if got > 0:
		_bites = m.count
		if n("dentures") > 0:
			run.hero.heal(minf(got * 0.34 * n("dentures") * (3.0 if run.pairs.has("snack") else 1.0), run.stat["hp"] * 0.015))
		if n("piggy") > 0:
			run.coins += got * 0.15 * n("piggy") * run.stat["coins"]



func opened() -> void:
	_bites = 0
	if n("cuckoo") > 0:
		var h: Hero = run.hero
		var many: int = 5 + 3 * n("cuckoo")
		for k: int in many:
			var a: float = TAU * k / many
			horde.fire(h.pos + Vector3(0, 1.8, 0), Vector3(sin(a) * 12.0, 8.0, cos(a) * 12.0), {"r": 0.45, "dmg": 26.0 * run.item_power(), "life": 3.0, "flags": 1, "kind": 8, "weapon": 41, "knock": 3.0, "scale": 0.8, "pierce": 1})



func fooled() -> void:
	var h: Hero = run.hero
	if n("blanket") > 0:
		h.shield = run.stat["hp"] * run.stat["shield"]
		run.fx.ring(h.pos, 3.0, Color("9ac8ff"), 0.5)
	if n("speaker") > 0:
		horde.daze(h.pos, 14.0, 1.2 + 0.5 * n("speaker"), 0.0)
		run.fx.ring(h.pos, 14.0, Color("d8b0ff"), 0.6)
	if n("whistle") > 0 and run.boss != null:
		shaken = 8.0
	run.recount()


func hurt() -> void:
	if n("slippers") > 0:
		if midnight <= 0.0:
			run.say("Midnight. The slippers are gone for a while")
			Sfx.busy("gong", 1.6, -8.0)
		midnight = 8.0
	if n("bubblewrap") > 0:
		horde.area(run.hero.pos, 3.2, 6.0 * n("bubblewrap") * run.item_power(), 41, 10.0)
