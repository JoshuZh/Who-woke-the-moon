class_name Tonight
extends RefCounted



const DICE_HALF_WIN: float = 0.45
const DICE_HALF_PAYS: float = 2.0
const DICE_ALL_WIN: float = 0.25
const DICE_ALL_PAYS: float = 3.5

signal asks(page: String)

var run: Run
var rng: = RandomNumberGenerator.new()
var add: Dictionary = {}
var mul: Dictionary = {}
var wishes: PackedStringArray = []
var wished: String = ""
var visit: Dictionary = {}
var answer: String = ""
var seen: PackedStringArray = []
var doors: int = 0
var bells: int = 0
var day: String = ""
var twists: PackedStringArray = []
var strange: String = ""
var custom: int = 0
var final_score: int = -1
var quick: float = 1.0
var _more: int = 0
var _exam: PackedInt32Array = []
var _party: Vector3 = Vector3.INF
var _rules: Array[Dictionary] = []


func setup(r: Run) -> void:
	run = r
	rng.seed = r.seed_ * 17 + (r.co.me if r.co != null else 0) * 131
	_rules = []
	for k: int in int(r.level_def.get("rung", 0)):
		_rules.append(Nights.RUNGS[k])
	for id: String in twists:
		_rules.append(Nights.TWISTS[Db.at(Nights.TWISTS, id)])
	if sum("awake") > 0.0:
		r.extra += sum("awake") * Db.MOOD_MIN * 60.0 / float(r.level_def["pace"])



func rule(k: String) -> float:
	if _rules.is_empty():
		return 1.0
	var x: float = 1.0
	for d: Dictionary in _rules:
		x *= float(d.get(k, 1.0))
	return x


func sum(k: String) -> float:
	var x: float = 0.0
	for d: Dictionary in _rules:
		x += float(d.get(k, 0.0))
	return x



func arms() -> int:
	var n: int = 4
	for d: Dictionary in _rules:
		n = mini(n, int(d.get("arms", 4)))
	return n



func recount(s: Dictionary) -> void:
	for d: Dictionary in [{"add": add, "mul": mul}] + _rules:
		for k: String in d.get("add", {}):
			s[k] += float(d["add"][k])
	for d: Dictionary in [{"add": add, "mul": mul}] + _rules:
		for k: String in d.get("mul", {}):
			s[k] *= float(d["mul"][k])


func more(k: String, x: float) -> void:
	add[k] = float(add.get(k, 0.0)) + x
	run.recount()


func times(k: String, x: float) -> void:
	mul[k] = float(mul.get(k, 1.0)) * x
	run.recount()



func arrived() -> void:
	bells = int(sum("bells"))
	_party = Vector3.INF




func offer_wish(runs: int = 99) -> void:
	var free: Array = Nights.WISHES.filter(func(d: Dictionary) -> bool: return not d.has("catch") and _fits(d))
	var dear: Array = Nights.WISHES.filter(func(d: Dictionary) -> bool: return d.has("catch") and _fits(d))
	wishes = []
	for k: int in 2:
		wishes.append(free.pop_at(rng.randi() % free.size())["id"])
	var last: Array = free if runs < 3 and not free.is_empty() else dear
	wishes.append(last[rng.randi() % last.size()]["id"])
	asks.emit("wish")


func _fits(d: Dictionary) -> bool:
	return not (d.has("solo") and run.co != null) and (d.has("demo") or not Edition.demo())


func make_wish(i: int) -> void:
	if i < 0 or i >= wishes.size() or not wished.is_empty():
		return
	var d: Dictionary = Nights.wish(wishes[i])
	wished = d["id"]
	wishes = []
	for k: String in d.get("add", {}):
		add[k] = float(add.get(k, 0.0)) + float(d["add"][k])
	for k: String in d.get("mul", {}):
		mul[k] = float(mul.get(k, 1.0)) * float(d["mul"][k])
	run.recount()
	match wished:
		"pillow": run.give(run.random_item(1))
		"pocket": run.coins += run.chest_price() * 4 + 2
		"headstart": _levels(2)
		"gadget":
			quick = 1.3
			var some: Array = Db.GADGETS.filter(func(g: Dictionary) -> bool: return Edition.has_gadget(g["id"]))
			var g: Dictionary = some[rng.randi() % some.size()]
			run.gadget.take(g["id"])
			run.noted.emit("g_" + str(g["id"]), g["name"], "%s. Use it with %s" % [g["what"], LocalInput.name_of("gadget")])
		"second": _weapon()
		"legend":
			run.extra += Db.MOOD_MIN * 60.0 / float(run.level_def["pace"])
			run.give(_of(3))
		"secret":
			var some: PackedStringArray = run.vow.offer(Db.DEVIL)
			if not some.is_empty():
				run.give(some[0])
		"swap":
			run.arms.slots.clear()
			_weapon()
			_weapon()
		"early":
			run.give(_of(2))
			run.give(_of(2))
		"supper":
			for k: int in 4:
				run.give(_of(0))
	run.hero.hp = run.stat["hp"]
	Sfx.play("evolve", 1.2, -4.0)



func _levels(n: int) -> void:
	for k: int in n:
		run._leveled()
	run.more_cards()


func _of(r: int) -> String:
	var bag: Array = Db.ITEMS.filter(func(d: Dictionary) -> bool: return d["r"] == r and run.can_have(d))
	return bag[rng.randi() % bag.size()]["id"]


func _weapon() -> void:
	var bag: Array = Db.WEAPONS.filter(func(d: Dictionary) -> bool: return run.can_have(d) and Edition.has_weapon(d["id"]) and run.arms.find(d["id"]).is_empty() and d["id"] != run.hero.data["weapon"])
	if not bag.is_empty() and run.arms.slots.size() < arms():
		run.arms.add(bag[rng.randi() % bag.size()]["id"])
		run.recount()





func knock(id: String = "") -> void:
	var bag: Array = Nights.VISITS.filter(func(d: Dictionary) -> bool: return _fits(d) and not seen.has(d["id"]))
	if bag.is_empty():
		seen.clear()
		bag = Nights.VISITS.filter(_fits)
	visit = bag[rng.randi() % bag.size()] if id.is_empty() else Nights.visit(id)
	seen.append(visit["id"])
	answer = ""
	doors += 1
	run.heard.emit("doors", doors)
	if visit["id"] == "exam":
		var right: int = run.kills
		var off: int = maxi(7, right / 9)
		_exam = [right, maxi(0, right - off - rng.randi() % off) if right > 0 else 3, right + off + rng.randi() % off]
		for k: int in 3:
			var j: int = rng.randi() % 3
			var x: int = _exam[k]
			_exam[k] = _exam[j]
			_exam[j] = x
		_exam.append(_exam.find(right))
	asks.emit("visit")



func choices() -> Array:
	var a: Array = []
	var costs: Array = visit.get("costs", [0.0, 0.0, 0.0])
	for i: int in (visit["do"] as Array).size():
		var words: String = visit["do"][i][0]
		var what: String = visit["do"][i][1]
		var cost: int = _cost(i)
		if visit["id"] == "exam":
			words = "\"%d\"" % _exam[i]
		if float(costs[i]) > 0.0:
			what += ". Costs %d coins" % cost
		a.append([words, what, _can(i, cost)])
	return a


func _cost(i: int) -> int:
	return int(run.chest_price() * float(visit.get("costs", [0.0, 0.0, 0.0])[i]))


func _can(i: int, cost: int) -> bool:
	if run.coins < cost:
		return false
	match "%s %d" % [visit["id"], i]:
		"crying 0", "lost 0": return not run._worst().is_empty()
		"mirror 0": return not _doubles().is_empty()
		"dice 0", "dice 1": return run.coins >= 4.0
		"party 0": return run._fight.is_empty() and run.boss == null
	return true



func _doubles() -> Array:
	return run.items.keys().filter(func(i: String) -> bool: return int(Db.item(i)["r"]) <= 3 and not Db.item(i).has("toy") and not Db.item(i).has("trick"))


func choose(i: int) -> void:
	if visit.is_empty() or not answer.is_empty() or i < 0 or i >= (visit["do"] as Array).size() or not _can(i, _cost(i)):
		return
	run.coins -= _cost(i)
	answer = _do("%s %d" % [visit["id"], i], i)



func leave() -> void:
	visit = {}
	answer = ""
	run.hero.safe = maxf(run.hero.safe, 0.7)


func _gift(id: String) -> String:
	run.give(id)
	return Db.item(id)["name"]



func _ouch(part: float) -> void:
	run.hero.hp = maxf(1.0, run.hero.hp - run.hero.hp * part)


func _wakes(secs: float) -> void:
	if run.co != null:
		run.co.stir(secs)
	else:
		run.extra = maxf(- run.time, run.extra + secs)


func _do(what: String, i: int) -> String:
	match what:
		"tooth 0":
			more("hp", -8.0)
			var c: int = run.chest_price() * 4
			run.coins += c
			return "It did not even hurt. Well. %d coins." % c
		"tooth 1":
			more("hp", -20.0)
			return "Pop! For that one she gives you: %s." % _gift(_of(2))
		"tooth 2":
			run.hero.heal(run.stat["hp"] * 0.2)
			return "It is a very good biscuit."
		"crying 0":
			var w: String = run._worst()
			var r: int = mini(3, int(Db.item(w)["r"]) + (2 if rng.randf() < 0.35 else 1))
			run.spend_item(w)
			return "It hugs your %s and stops crying. You get its favourite thing: %s." % [Db.item(w)["name"], _gift(_of(r))]
		"crying 1":
			more("skill", 0.15)
			return "It even knows the second verse."
		"crying 2": return "\"Thank you,\" says the wardrobe."
		"mirror 0":
			var a: Array = _doubles()
			_wakes(35.0)
			return "You pull out: %s. Behind you, the moon stirs." % _gift(a[rng.randi() % a.size()])
		"mirror 1":
			add["dmg"] = float(add.get("dmg", 0.0)) + 0.12
			more("luck", -0.1)
			return "Crash! You feel stronger, and a bit unlucky."
		"mirror 2": return "You are fairly sure that was you."
		"dice 0", "dice 1":
			var all: bool = i == 1
			var bet: float = floorf(run.coins * (1.0 if all else 0.5))
			if rng.randf() < (DICE_ALL_WIN if all else DICE_HALF_WIN):
				var won: float = bet * (DICE_ALL_PAYS if all else DICE_HALF_PAYS)
				run.coins += won - bet
				Sfx.play("coin", 1.0, 0.0)
				return "You win! They push %d coins across the table." % won
			run.coins -= bet
			Sfx.play("no", 0.9, -3.0)
			return "\"Oh dear,\" say the sandmen. You lose %d coins." % bet
		"dice 2": return "\"Goodnight,\" they say, and deal the next round."
		"soup 0":
			match rng.randi() % 4:
				0:
					more("hp", 30.0)
					run.hero.heal(30.0)
					return "Chicken soup! +30 health."
				1:
					more("dmg", 0.14)
					return "So much pepper that you breathe fire. +14% damage."
				2:
					more("haste", 0.1)
					return "That was not soup, that was coffee! +10% attack speed."
			more("hp", -12.0)
			return "That was not soup, that was bath water. 12 less health."
		"soup 1":
			run.hero.heal(run.stat["hp"] * 0.5)
			return "Warm all the way down."
		"soup 2": return "\"Rude,\" says the pot."
		"clock 0":
			_ouch(0.25)
			_wakes(-60.0 / float(run.level_def["pace"]))
			return "It takes all your strength, but up in the sky an eye falls shut again."
		"clock 1":
			_wakes(60.0 / float(run.level_def["pace"]))
			run._offer_items(1)
			return "Cuckoo! The little door opens, and something falls out."
		"clock 2": return "It is still ten past three."
		"party 0":
			_party = run.hero.pos
			run.start_fight(_party, 6, 7)
			return "Six teddies stand up at the same time."
		"party 1":
			run.hero.heal(run.stat["hp"])
			var c: float = floorf(run.coins / 3.0)
			run.coins -= c
			return "The tea is lovely. On the way out you notice that %d coins are missing." % c
		"party 2": return "Do not turn round. Do not turn round."
		"lost 0":
			var w: String = run._worst()
			var r: int = Db.item(w)["r"]
			run.spend_item(w)
			var one: String = _gift(_of(r))
			return "\"One %s, thank you.\" In return you get: %s, and %s." % [Db.item(w)["name"], one, _gift(_of(r))]
		"lost 1":
			_wakes(25.0)
			return "You run off with: %s. Behind you, an alarm goes off." % _gift(_of(1))
		"lost 2": return "\"One visitor. Just looking,\" writes the moth."
		"barber 0":
			add["armor"] = float(add.get("armor", 0.0)) - 6.0
			more("speed", 0.81)
			return "Snip. Your ears are cold, and you are very fast."
		"barber 1":
			add["armor"] = float(add.get("armor", 0.0)) + 12.0
			more("speed", -0.36)
			return "It is as hard as a helmet."
		"barber 2":
			more("hp", 10.0)
			return "\"Very smart,\" says the barber."
		"busker 0":
			more("haste", 0.09)
			return "It gets stuck in your head. Your weapons keep the beat."
		"busker 1":
			more("regen", 0.5)
			return "A lullaby. You feel better already."
		"busker 2":
			run.hero.heal(run.stat["hp"] * 0.1)
			return "They play a small tune just for you, and bow."
		"busker 3":
			more("luck", -0.05)
			var c: int = maxi(3, run.chest_price() / 2)
			run.coins += c
			return "%d coins. Behind you, somebody plays a very sad song." % c
		"parcel 0":
			if rng.randf() < 0.667:
				var one: String = _gift(run.random_item())
				return "Two presents: %s, and %s." % [one, _gift(run.random_item())]
			_ouch(0.35)
			run.shake(0.8)
			Sfx.play("bang", 0.8, 0.0)
			return "BOOM! It was a bomb."
		"parcel 1":
			var c: int = int(run.chest_price() * 1.6)
			run.coins += c
			return "\"Thank you for being honest.\" You get %d coins." % c
		"parcel 2": return "Tick, tick, tick, goes the parcel."
		"exam 0", "exam 1", "exam 2":
			if i == _exam[3]:
				return "\"Correct,\" says the teacher. You win the school prize: %s." % _gift(_of(2))
			return "\"%d,\" says the teacher. \"It was %d.\" Everybody laughs at your pyjamas." % [_exam[i], _exam[_exam[3]]]
		"tomorrow 0":
			_levels(2)
			return "\"Keep moving, and eat something!\" You feel wiser."
		"tomorrow 1":
			more("shield", 0.1)
			return "It fits perfectly. Of course it does."
		"tomorrow 2":
			run.hero.heal(run.stat["hp"] * 0.34)
			return "They laugh until they cry, and so do you."
		"moth 0":
			more("jumps", 1.0)
			return "It blows moth dust on your feet. They feel lighter."
		"moth 1":
			if rng.randf() < 0.5:
				times("hp", 1.1)
				return "Yum. It likes you! +10% health."
			_ouch(0.2)
			return "Ouch! It bit you."
		"moth 2": return "The moth waves you goodbye."
	return "Nothing happens."



func fight_won(at: Vector3) -> bool:
	if _party == Vector3.INF or at.distance_to(_party) > 1.0:
		return false
	_party = Vector3.INF
	run.give(_of(3 if rng.randf() < 0.22 else 2))
	return true




func ring(at: Vector3) -> void:
	bells += 1
	run.heard.emit("bells", bells)
	Sfx.play("gong", 1.9, -3.0)
	run.fx.ring(at, 12.0, Color("ff9a5a"), 0.8)
	run.shouted.emit("Ding", "The boss wakes up angrier, and leaves %s" % ("one item more" if bells == 1 else "%d items more" % bells))


func boss_hp() -> float:
	return rule("boss") * (1.0 + Nights.BELL_HP * bells) * preload("res://game/assist.gd").boss_hp_mul(run)
func boss_dmg() -> float:
	return 1.0 + Nights.BELL_DMG * bells


func boss_beaten() -> void:
	_more = bells



func picked() -> void:
	if _more > 0 and not run.over:
		_more -= 1
		run._offer_items(1)



func lines() -> Array:
	var a: Array = []
	for id: String in twists:
		var t: Dictionary = Nights.TWISTS[Db.at(Nights.TWISTS, id)]
		a.append([t["pic"], t["name"], t["what"], Color("8ff0ff")])
	for k: int in int(run.level_def.get("rung", 0)):
		a.append(["shrine", "Sleepless %d" % (k + 1), Nights.RUNGS[k]["what"], Color("ff9a9a")])
	if not wished.is_empty():
		var w: Dictionary = Nights.wish(wished)
		a.append([w["pic"], "Your wish: " + str(w["name"]), w["what"] + (". The catch: " + str(w["catch"]) if w.has("catch") else ""), Color("ffe9a0")])
	return a



func score() -> int:
	return final_score if final_score >= 0 else score_now()


func ended_route() -> void:
	if final_score < 0 and run.loops == 0 and not day.is_empty():
		final_score = score_now() + 2000
		print("DAILY score final %d" % final_score)


func score_now() -> int:
	return run.kills * 2 + run.boss_kills * 1500 + (run.trail.size() - 1 + run.loops * 4) * 1000 + run.level * 25
