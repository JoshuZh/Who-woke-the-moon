class_name Lesson
extends PanelContainer



signal over_

const REST: float = 0.5
var run: Run
var at: int = -1
var steps: Array[Dictionary] = []
var _t: float = 0.0
var _won: float = -1.0
var _far: float = 0.0
var _was: Vector3
var _n: float = 0.0
var _flag: Dictionary = {}
var _head: Label
var _words: Label
var _bar: ProgressBar
var _count: Label


func setup(r: Run) -> void:
	run = r
	run.lesson = true
	mouse_filter = MOUSE_FILTER_IGNORE
	theme = Kit.theme()
	add_theme_stylebox_override("panel", Kit.box(Kit.GLASS, Kit.GOLD, 3, 0, Vector2(22, 12)))
	var c: VBoxContainer = Kit.col(self, 5)
	var h: HBoxContainer = Kit.row(c, 10)
	_head = Kit.shout(h, "", 30, Kit.GOLD)
	_head.size_flags_horizontal = SIZE_EXPAND_FILL
	_count = Kit.text(h, "", 19, Kit.SOFT, Kit.bold)
	_words = Kit.wrap(c, "", 20)
	_words.custom_minimum_size.y = 56
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.max_value = 1.0
	_bar.step = 0.0
	_bar.custom_minimum_size.y = 10
	_bar.add_theme_stylebox_override("background", Kit.box(Color(1, 1, 1, 0.12), Color(0, 0, 0, 0), 0, 3, Vector2.ZERO))
	_bar.add_theme_stylebox_override("fill", Kit.box(Kit.TEAL, Color(0, 0, 0, 0), 0, 3, Vector2.ZERO))
	c.add_child(_bar)
	anchor_left = 0.5
	anchor_right = 0.5
	offset_left = -330
	offset_right = 330
	offset_top = 92
	_plan()
	_next()


func _plan() -> void:
	var hero: Hero = run.hero
	_say("Get up", func() -> String: return "Move with %s. Look around with the %s." % [_walk(), "right stick" if LocalInput.on_pad else "mouse"],
		func() -> float: return _far / 9.0, func(_dt: float) -> void: _sheep(5))
	_say("Your weapon works alone", func() -> String: return "Bad dreams are coming. Your weapon fires by itself, so stay close, but don't let them touch you.",
		func() -> float: return (run.kills - _n) / 6.0, func(_dt: float) -> void: _sheep(12), func() -> void: _n = run.kills)
	_say("Jump", func() -> String: return "Press %s to jump. %s can jump again in the air." % [_key("jump"), hero.data["name"]],
		func() -> float: return _count_when("up", not hero.grounded and hero.vel.y > 4.0) / 2.0)
	_say("Slide", func() -> String: return "Hold %s to slide. Downhill it makes you very fast." % _key("slide"),
		func() -> float: return _n / 0.7, func(dt: float) -> void: _n += dt if hero.sliding else 0.0)
	_say("Keep hopping", func() -> String: return ("Hold %s while you run. Each hop as you land makes you faster." if Options.get_value("autohop") else "Press %s again just as you land, and again. Each hop makes you faster.") % _key("jump"),
		func() -> float: return _n / 3.0, func(_dt: float) -> void: _n = maxf(_n, hero.hops))
	_say("Pick up the stars", func() -> String: return "What you beat leaves stars behind. Enough of them and you pick a card: a weapon, a charm that helps your weapons, or a habit that helps you.",
		func() -> float: return 1.0 if run.level > _n and run.pending == 0 else minf(0.95, run.xp / run.need()), func(_dt: float) -> void: _sheep(12), func() -> void: _n = run.level)
	_say("Your two skills", func() -> String: return "%s %s: %s%s\n%s %s: %s%s" % [_key("skill"), hero.data["skill"], hero.data["skill_what"], "  (done)" if _flag.get("one", false) else "", _key("skill2"), hero.data["skill2"], hero.data["skill2_what"], "  (done)" if _flag.get("two", false) else ""],
		func() -> float: return (float(_seen("one", hero.left[0] < hero.charges(0))) + float(_seen("two", hero.left[1] < hero.charges(1)))) / 2.0, func(_dt: float) -> void: _sheep(4))
	_say("Smash down", func() -> String: return "Jump, then press %s. The higher you are, the harder you land." % _key("smash"),
		func() -> float: return float(_seen("smash", hero.smashing)), func(_dt: float) -> void: _sheep(5))
	_say("The moon opens its eyes", func() -> String: return "Now and then the moon looks, and everybody pretends to be asleep. Let go of everything and lie still. Or keep running and hit them while they can't fight back, but stay out of the light.",
		func() -> float: return 1.0 if run.moon.pulls > _n else 0.4 if run.moon.down() else 0.0, func(_dt: float) -> void:
			_sheep(12)
			if not run.moon.down():
				run.moon.begin(), func() -> void: _n = run.moon.pulls)
	_say("Open a chest", func() -> String: return "Coins open chests, and chests hold items. Walk up to the one in front of you and press %s." % _key("use"),
		func() -> float: return float(run.chests > _n and run.picks.is_empty()), func(_dt: float) -> void: run.coins = maxf(run.coins, run.chest_price() + 5.0), _chest)
	_say("Watch for red", func() -> String: return "Red marks on the ground show where a blow lands, red arrows where somebody will run. Red spiky shots are theirs, yours have a blue edge. Get out of two red circles.",
		func() -> float: return _n / 2.0, _circles)
	_say("The gong", func() -> String: return "In a real night you ring the gong when you feel strong. The boss comes, and beating it opens the way to the next dream. Don't wait too long: the moon wakes up slowly.",
		func() -> float: return _t / 5.0)


func _say(head: String, words: Callable, done: Callable, each: Callable = Callable(), start: Callable = Callable()) -> void:
	steps.append({"head": head, "words": words, "done": done, "each": each, "start": start})


func _key(a: String) -> String:
	return "[%s]" % LocalInput.name_of(a)


func _walk() -> String:
	return "the left stick" if LocalInput.on_pad else "[%s %s %s %s]" % ["up", "left", "down", "right"].map(func(a: String) -> String: return LocalInput.name_of(a))


func _next() -> void:
	at += 1
	_t = 0.0
	_n = 0.0
	_far = 0.0
	_won = -1.0
	_flag.clear()
	_was = run.hero.pos
	if at >= steps.size():
		run.lesson = false
		over_.emit()
		return
	if (steps[at]["start"] as Callable).is_valid():
		steps[at]["start"].call()
	_count.text = "%d of %d" % [at + 1, steps.size()]


func step(dt: float) -> void:
	if at >= steps.size():
		return
	var h: Hero = run.hero
	h.hp = maxf(h.hp, run.stat["hp"] * 0.4)
	_t += dt
	_far += Vector2(h.pos.x - _was.x, h.pos.z - _was.z).length()
	_was = h.pos
	var s: Dictionary = steps[at]
	if _won < 0.0:
		if (s["each"] as Callable).is_valid():
			s["each"].call(dt)
		_bar.value = clampf(s["done"].call(), 0.0, 1.0)
		if _bar.value >= 1.0 and _t > 0.6:
			_won = REST
			Sfx.play("dare", 1.0 + at * 0.03, -8.0)
	else:
		_won -= dt
		if _won < 0.0:
			_next()
			return
	_head.text = s["head"] if _won < 0.0 else "Well done"
	_head.add_theme_color_override("font_color", Kit.GOLD if _won < 0.0 else Kit.TEAL)
	_words.text = s["words"].call()



func _count_when(k: String, now: bool) -> float:
	if now and not _flag.get(k + "?", false):
		_flag[k] = int(_flag.get(k, 0)) + 1
	_flag[k + "?"] = now
	return float(_flag.get(k, 0))


func _seen(k: String, now: bool) -> bool:
	_flag[k] = _flag.get(k, false) or now
	return _flag[k]



func _sheep(n: int) -> void:
	if run.horde.foe_count() < n and int(_t * 60.0) % 12 == 0:
		var a: float = randf() * TAU
		var p: Vector3 = run.hero.pos + Vector3(sin(a), 0, cos(a)) * 12.0
		p = Vector3(p.x, 0, p.z).limit_length(World.EDGE - 4.0)
		run.add_foe(Db.at(Db.FOES, "sheep"), Vector3(p.x, run.horde.ground(p.x, p.z), p.z))


func _chest() -> void:
	_n = run.chests
	run.horde.clear_foes(true)
	var ahead: Vector3 = Vector3(run.hero.face.x, 0, run.hero.face.z).normalized()
	var p: Vector3 = run.hero.pos + ahead * 9.0
	for k: int in 24:
		var d: Vector3 = ahead.rotated(Vector3.UP, (k + 1) / 2 * (0.26 if k % 2 == 0 else -0.26))
		if range(1, 11).all(func(m: int) -> bool: return run.world.on_foot(run.hero.pos + d * m)):
			p = run.hero.pos + d * 9.0
			break
	p = Vector3(p.x, 0, p.z).limit_length(World.EDGE - 6.0)
	run.horde.lift_rocks(p, 2.4)
	run._thing("chest", Vector3(p.x, run.horde.ground(p.x, p.z), p.z), 0.0)


func _circles(_dt: float) -> void:
	var tick: int = int(_t * 60.0)
	if tick % 115 == 20:
		run.horde.zone(run.hero.pos, 3.2, 1.6, 0.25, 6.0, 0)
		_flag["from"] = run.hero.hp
		var a: float = randf() * TAU
		run.fx.lane(run.hero.pos + Vector3(sin(a), 0, cos(a)) * 5.0 - Vector3(cos(a), 0, - sin(a)) * 9.0, a + PI * 0.5, 18.0, 2.0, 1.6)
	if tick % 115 == 114 and _flag.has("from"):
		_n += 1.0 if run.hero.hp >= float(_flag["from"]) - 0.1 else 0.0
