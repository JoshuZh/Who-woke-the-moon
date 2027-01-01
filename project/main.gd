extends Node



var run: Run
var stand: Stand
var cam: = Camera3D.new()
var hud: = Hud.new()
var menus: = Menus.new()
var lids: = Lids.new()
var inp: = LocalInput.new()
var sfx: = Sfx.new()
var progress: = Progress.new()
var link: = Link.new()
var co: Coop
var args: PackedStringArray = OS.get_cmdline_user_args()

var stopped: bool = false
var won: bool = false
var counted: bool = false
var _left: float = 0.0
var _dist: float = 7.5
var _lift: float = 0.0
var _late: Array[String] = []
var _cam_y: float = 0.0
var _drag: = Vector3.ZERO
var _seen: Vector3
var _nod: float = 0.0
var _pace: float = 1.0 / 60.0
var _slow: float = 0.0
var _busy_air: float = 0.0
var _game_time: float = 0.0
var _kick: float = 0.0
var _watch: float = 0.0
var _busy: bool = false
var _dark: bool = false
var _tips: Array = []
var lesson: Lesson
var _tip: int = 0
var _tip_on: float = -1.0
var _tip_gap: float = 0.0
var _moon_tips: int = 0
var _moon_on: bool = false
var _down: float = 0.0
var _from: = Transform3D()
var _tilt: float = 0.0
var _done: bool = false
var day: String = ""
var _why: String = ""
var _close: String = ""
var _again_seed: int = 0
var _away: float = 0.0
const STILL: Dictionary = {"move": Vector2.ZERO, "yaw": 0.0, "jump": false, "slide": false, "jump_now": false, "skill_now": false, "use_now": false}


func _ready() -> void:
	add_to_group("main")
	if args.has("--pad"):
		inp = (load("res://tools/pad_input.gd") as GDScript).new()
	process_mode = Node.PROCESS_MODE_ALWAYS
	if args.has("--fresh") or args.has("--hitch") or args.has("--shots") or args.has("--bench") or args.has("--weigh"):
		progress.saving = false
		Options.saving = false
	else:
		Options.load_all()
		progress.load_all()
		if args.has("--zs"):
			progress.zs = int(arg("--zs", "0"))
		if args.has("--wish"):
			progress.wish()
	if args.has("--runs"):
		progress.runs = int(arg("--runs", "0"))
	SteamLink.start()
	_wire_steam_meta()
	link.name = "Link"
	add_child(link)
	link.ready_.connect(_linked)
	link.left.connect(func(id: int) -> void:
		if co != null:
			co.gone(id))
	link.got.connect(func(from: int, what: String, l: Array) -> void:
		if co != null:
			co.got(from, what, l))
	link.lost.connect(_cut_off)
	link.invited.connect(_invited)
	menus.invite_yes.connect(_take_invite)
	menus.invite_no.connect(_stay)
	add_child(sfx)
	add_child(inp)
	cam.far = 420.0
	cam.near = 0.12
	add_child(cam)
	cam.current = true
	var layer: = CanvasLayer.new()
	add_child(layer)
	hud.theme = Kit.theme()
	layer.add_child(hud)
	hud.cam = cam
	hud.visible = false
	menus.progress = progress
	menus.link = link
	layer.add_child(menus)
	layer.add_child(lids)
	menus.play.connect(func(h: String, l: int) -> void:
		day = ""
		_blink(begin.bind(h, l)))
	menus.learn.connect(func() -> void: _blink(learn))
	menus.daily.connect(func(d: String) -> void:
		day = d
		_blink(begin.bind(Nights.daily(d)["hero"], 1)))
	menus.resume.connect(_resume)
	menus.give_up.connect(func() -> void: finish())
	menus.go_on.connect(func() -> void:
		var d: Dictionary = Keep.read()
		if not d.is_empty():
			day = ""
			_blink(func() -> void: begin(d["hero"], 0, {"kept": d})))
	menus.put_down.connect(_put_down)
	menus.again.connect(func() -> void: _blink((begin.bind(progress.hero, progress.level) if day.is_empty() else begin.bind(Nights.daily(day)["hero"], 1)) if co == null else go_home))
	menus.again_same.connect(func() -> void:
		if run != null and co == null and day.is_empty():
			_again_seed = run.seed_
			_blink(begin.bind(progress.hero, progress.level)))
	menus.play_together.connect(_play_together)
	menus.leave_party.connect(func() -> void:
		_part()
		menus.open("friends"))
	menus.party_start.connect(func() -> void: co.start(_seed(), progress.ways, progress.slain, int(arg("--stage", "1")) - 1))
	menus.rejoin.connect(func() -> void: co.again())
	menus.home.connect(func() -> void:
		day = ""
		_part()
		go_home())
	menus.stay_up.connect(_resume)
	menus.show_hero.connect(func(id: String) -> void:
		if stand != null:
			stand.show_hero(id))
	progress.dared.connect(func(id: String) -> void:
		if hud.visible:
			hud.dare_card(id))
	progress.paged.connect(func(id: String) -> void:
		if hud.visible:
			hud.card("page", Story.PAGES[id][0], "A page of the Storybook. %d of %d" % [progress.pages.size(), Story.PAGES.size()], Kit.GOLD)
			if co == null and lesson == null:
				menus.found = id
				_ask("found"))
	apply_options()
	get_window().size_changed.connect(func() -> void: Options.pixels(get_window()))
	get_window().focus_exited.connect(func() -> void:
		if not args.has("--autopilot") and co == null:
			pause())
	_wire_input_pause()
	if args.has("--shots") or args.has("--bench") or args.has("--weigh"):
		var s: Node = (load("res://tools/shooter.gd") as GDScript).new()
		s.set("main", self)
		add_child(s)
	elif args.has("--hitch"):
		var w: Node = (load("res://tools/hitch.gd") as GDScript).new()
		w.set("main", self)
		add_child(w)
	elif args.has("--host") or args.has("--join"):
		if args.has("--name") and args.has("--autopilot"):
			Options.values["name"] = arg("--name", "Sleeper")

		go_home()
		_play_together("network" if args.has("--host") else arg("--join", "127.0.0.1"))
		if args.has("--lab"):
			var lb: Node = (load("res://tools/lab.gd") as GDScript).new()
			lb.set("main", self)
			add_child(lb)

	elif args.has("--labpages"):
		go_home()
		var lp: Node = (load("res://tools/labpages.gd") as GDScript).new()
		lp.set("main", self)
		add_child(lp)
	elif args.has("--autopilot"):
		begin(arg("--hero", "goose"), int(arg("--level", "1")))
		if args.has("--resumeprobe"):
			var rp: Node = (load("res://tools/resumeprobe.gd") as GDScript).new()
			rp.set("main", self)
			add_child(rp)
		if args.has("--lab"):
			var lb: Node = (load("res://tools/lab.gd") as GDScript).new()
			lb.set("main", self)
			add_child(lb)
		if args.has("--tgwatch"):
			var au: Node = (load("res://tools/telegraph_watch.gd") as GDScript).new()
			au.set("main", self)
			add_child(au)
		if args.has("--film"):
			var f: Node = (load("res://tools/film.gd") as GDScript).new()
			f.set("main", self)
			add_child(f)
	else:
		if args.has("--pad"):
			var p: Node = (load("res://tools/pad.gd") as GDScript).new()
			p.set("main", self)
			add_child.call_deferred(p)
		go_home()
		await _warm()
		var id: int = Link.lobby_from(OS.get_cmdline_args())
		if id != 0:
			menus.open("friends")
			link.join_lobby(id)



func _wire_steam_meta() -> void:
	SteamLink.sync(progress.dares, progress.endless)
	if progress.saving and not args.has("--autopilot"):
		preload("res://game/blackbox.gd").start(self)


func _warm() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var w: = Warm.new()
	w.stand = stand
	w.cam = cam
	lids.get_parent().add_child(w)
	await w.go()


func arg(k: String, or_: String) -> String:
	var i: int = args.find(k)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else or_


func apply_options() -> void:
	if run != null and not _done and run.hero.alive:
		_pace_()
	Options.apply(get_tree())
	cam.fov = lerpf(56.0, 92.0, float(Options.get_value("fov")))
	RenderingServer.global_shader_parameter_set("solid", float(Options.get_value("shots")))
	var mark: int = clampi(int(Options.get_value("marks")), 0, Options.MARKS.size() - 1)
	var c: Color = Options.MARKS[mark].srgb_to_linear()
	if mark == 0 and int(Options.get_value("cvd")) > 0:
		c = (Options.MARKS[3] if int(Options.get_value("cvd")) == 1 else Options.MARKS[1]).srgb_to_linear()
	RenderingServer.global_shader_parameter_set("warn", Vector4(c.r, c.g, c.b, 1.0 if mark > 0 or int(Options.get_value("cvd")) > 0 else 0.0))
	Fx.tune_flats()
	if run != null:
		run.tune_layers()
	if hud != null and hud.has_method("lay_out"):
		hud.lay_out()
	Options.ease_to(get_tree(), Options.eased)


func _blink(what: Callable) -> void:
	if _busy:
		return
	_busy = true
	stopped = true
	lids.blink(func() -> void:
		_dark = true
		what.call()
		_busy = false, func() -> void: _dark = false)



func _blink_soon(what: Callable) -> void:
	while _busy:
		await get_tree().process_frame
	_blink(what)




func _play_together(how: String) -> void:
	_part()
	if how == "steam":
		link.host_steam()
	elif how == "network":
		link.host()
	else:
		link.join(how)



var _invite: int = 0
var _invite_from: String = ""

func _invited(id: int) -> void:
	while _busy:
		await get_tree().process_frame
	var night: bool = run != null and not _done
	_invite = id
	if not night and co == null:
		if run == null:
			_invite = 0
			link.join_lobby(id)
		else:
			_take_invite()
		return

	if menus.page == "invite":
		return
	menus.invite_night = night
	_invite_from = menus.page
	if night:
		if not menus.page.is_empty():
			_late.push_front(menus.page)
		stopped = true
		inp.blocked = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		hud.visible = false
	menus.open("invite")


func _take_invite() -> void:
	var id: int = _invite
	_invite = 0
	if id == 0:
		return
	_blink_soon(func() -> void:
		if lesson == null and run != null and not _done:
			finish()
		_part()
		go_home()
		menus.open("friends")
		link.join_lobby(id))


func _stay() -> void:
	_invite = 0
	if run != null and not _done:
		_resume()
	else:
		menus.open(_invite_from if not _invite_from in ["", "invite"] else "party" if co != null else "title")


func _linked() -> void:

	co = Coop.new()
	co.begin_.connect(func(how: Dictionary) -> void: _blink_soon(func() -> void:
		if co != null:
			day = ""
			begin(progress.hero, how["level"], how)))
	co.lost.connect(_cut_off)
	co.room_changed.connect(_room)
	menus.co = co
	if args.has("--autopilot") and args.has("--hero") and Db.at(Db.HEROES, arg("--hero", "goose")) >= 0:
		progress.hero = arg("--hero", "goose")
		progress.heroes[progress.hero] = true
	if args.has("--autopilot") and args.has("--level"):
		progress.level = int(arg("--level", "1"))
	if not progress.heroes.has(progress.hero) or not Edition.has_hero(progress.hero):

		progress.hero = "goose"
	co.setup(link.send, link.is_host(), link.me(), SteamLink.my_name(), progress.hero)
	if co.host:
		progress.level = clampi(progress.level, 0, Db.LEVELS.size() - 1)
		co.set_level(progress.level if Edition.has_level(progress.level) else 0)


func _room() -> void:
	if co == null:
		return
	if run == null and menus.page in ["title", "friends", "party"] and co.players.has(co.me):
		menus.open("party")
	if stand != null:
		var ids: PackedStringArray = []
		for id: int in co.players:
			if id != co.me:
				ids.append(co.players[id]["hero"])
		stand.show_party(ids)
	if args.has("--host") and args.has("--autopilot") and run == null and co.host and co.players.size() >= int(arg("--host", "2")) and not co.players[1]["in"]:
		menus.party_start.emit.call_deferred()



func _part() -> void:
	link.close()
	link.status = ""
	co = null
	menus.co = null
	if stand != null:
		stand.show_party([])



func _cut_off(why: String) -> void:
	if co != null and run != null and not _done:
		link.close()
		_why = why
		co.detach()
		run.co = null
		co = null
		menus.co = null
		finish()
		return
	_part()
	link.status = why
	if menus.page in ["friends", "party", "title"]:
		menus.open("friends")




func go_home() -> void:
	Options.flush()
	_clear()
	stand = Stand.new()
	add_child(stand)
	stand.setup(cam, progress.hero)
	hud.visible = false
	inp.blocked = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	menus.open("party" if co != null else "title" if progress.told.has("begin") or args.has("--fresh") or args.has("--shots") else "begin")
	_room()
	sfx.music("menu")


func _clear() -> void:
	Engine.time_scale = 1.0
	hud.modulate.a = 1.0
	for n: Node in [run, stand]:
		if n != null:
			remove_child(n)
			n.queue_free()
	run = null
	stand = null
	if lesson != null:
		lesson.queue_free()
		lesson = null
	hud.run = null
	menus.run = null


func begin(hero_id: String, level: int, how: Dictionary = {}) -> void:
	_clear()
	_done = false
	_close = ""
	_late.clear()
	won = false
	counted = false
	progress.begin_night()
	var sid: String = str(how.get("strange", arg("--strange", "") if args.has("--autopilot") and how.is_empty() else ""))
	var odd: Dictionary = Nights.strange(sid) if co == null and day.is_empty() else {}
	if not odd.is_empty():
		hero_id = odd["hero"]
		level = 1
	run = Run.new()
	add_child(run)
	run.offers_ready.connect(func() -> void: _ask("cards"))
	run.pick_ready.connect(func() -> void: _ask("picks"))
	run.dump_ready.connect(func() -> void: _ask("dump"))
	run.night.asks.connect(_ask)
	run.ended.connect(_ended)
	run.downed.connect(func() -> void: _from = cam.global_transform)
	run.hurried.connect(func() -> void:
		_late.erase("cards")
		if menus.page == "cards":
			_resume())
	run.stage_left.connect(func() -> void: _blink_soon(func() -> void:
		run.next_stage(run.to)
		if _keeps():
			run.kept_["won"] = won
			Keep.write(run.kept_)
		_arrive()))
	run.heard.connect(func(w: String, n: float) -> void:
		if lesson == null:
			progress.heard(w, n, run))
	run.paired.connect(func(p: Dictionary) -> void:
		progress.found[p["id"]] = true
		progress.heard("pair", run.pairs.size(), run))
	run.turned.connect(func(d: Dictionary) -> void:
		progress.found[Db.SETS.find_key(d)] = true
		progress.heard("set", 1, run))
	run.boss_came.connect(func(_a: String, _b: String) -> void:
		sfx.music("boss", run.deep())
		if inp.bot == null:
			_turn = 1.6 if bool(Options.values.get("bossturn", true)) else 0.0
			_turned = inp.yaw)
	run.boss_gone.connect(func() -> void: sfx.music(Db.STAGES[run.stage_i]["music"], 8))
	run.redealt.connect(func() -> void: if menus.page == "cards": menus.redeal_now())
	menus.run = run
	run.ways = progress.ways
	run.met = progress.slain
	run.first_nights = progress.runs < 5
	run.pages = progress.pages
	run.relics = progress.dares.has("BOSS_15")
	run.only_boss = arg("--boss", "")
	if args.has("--ways"):
		for d: Dictionary in Db.STAGES:
			run.ways[d["id"]] = true
	run.stage_i = int(arg("--stage", "1")) - 1
	if co == null and not day.is_empty():
		var d: Dictionary = Nights.daily(day)
		run.night.day = day
		run.night.twists = PackedStringArray(d["twists"])
		run.met = {}
		run.ways = {}
		for s: Dictionary in Db.STAGES:
			run.ways[s["id"]] = true
		run.start(hero_id, Nights.level(level), {}, Db.DARES, d["seed"])
	elif co == null:
		var kept: Dictionary = how.get("kept", {})
		won = kept.get("won", false)
		if not odd.is_empty():
			run.night.strange = sid
			run.night.twists = PackedStringArray(odd["twists"])
		elif not kept.is_empty():
			run.night.twists = PackedStringArray(kept.get("night", {}).get("twists", []))
			run.night.custom = int(kept.get("night", {}).get("custom", 0))
		elif not how.has("lesson") and level < Db.LEVELS.size():
			run.night.twists = progress.rules() if not args.has("--autopilot") else PackedStringArray(OS.get_environment("WWM_RULES").split(",", false))
			run.night.custom = run.night.twists.size()
		run.start(hero_id, Nights.level(level) if kept.is_empty() else kept["run"]["level_def"], progress.perks, progress.dares, (_again_seed if _again_seed != 0 else _seed()) if kept.is_empty() else int(kept["seed"]), kept)
		run.kept_ = kept
		counted = run.banked_pay >= 0
		if progress.runs == 0 and kept.is_empty() and not how.has("lesson") and not progress.told.has("learned") and (not args.has("--autopilot") or args.has("--tips")):
			run.moon.charge = 0.0
	else:
		co.dream(run, how, progress.perks, progress.dares)
	run.helped = preload("res://game/assist.gd").helped(run, progress)
	_again_seed = 0
	menus.typed_seed = 0
	if "base_tint" in run.hero:
		run.hero.set("base_tint", progress.tint_of(hero_id) if co == null and day.is_empty() else Color.WHITE)
	hud.progress = progress
	hud.start(run, progress.runs if _early(how) else 99)
	_tip = -1
	_tip_on = -1.0
	_tip_gap = 0.0
	_moon_on = false
	var tips_: bool = progress.runs <= 1 and not how.has("kept") and not how.has("lesson") and (inp.bot == null and not args.has("--autopilot") or args.has("--tips"))
	_tips = _first_words() if tips_ else []
	_moon_tips = 0 if not tips_ or progress.told.has("learned") else 2 if progress.runs == 0 else 1
	hud.shout(Db.STAGES[run.stage_i]["name"], Db.STAGES[run.stage_i]["line"])
	if args.has("--autopilot"):
		inp.bot = Bot.new()
	_arrive()
	if how.has("lesson"):
		lesson = Lesson.new()
		hud.add_child(lesson)
		lesson.setup(run)
		_pace_()
		lesson.over_.connect(func() -> void: _blink_soon(_taught))
	elif not odd.is_empty():
		run.night.wishes = PackedStringArray([odd["wish"]])
		run.night.make_wish(0)
		if not run.night.twists.is_empty():
			hud.toast("Strange night: %s. Beat the boss of place %d" % [odd["name"], odd["goal"]], 4.0)
	elif not how.has("kept") and (progress.runs > 0 or inp.bot != null) and not args.has("--shots") and not args.has("--bench") and not args.has("--weigh"):
		run.night.offer_wish(progress.runs if inp.bot == null else 99)
	if run.night.custom > 0:
		hud.toast("Rules: " + ", ".join(Array(run.night.twists).map(func(t: String) -> String: return Nights.TWISTS[Db.at(Nights.TWISTS, t)]["name"])), 4.0)



func learn() -> void:
	day = ""
	begin("goose", 0, {"lesson": true})


func _taught(done: bool = true) -> void:
	progress.told["lesson"] = true
	if done:
		progress.told["learned"] = true
	progress.save()
	go_home()
	menus.open("heroes")


func _seed() -> int:
	var s: int = int(arg("--seed", "0"))
	if s == 0 and menus.typed_seed > 0:
		s = clampi(menus.typed_seed, 1, 9999999)
	return s if s != 0 else randi() % 1000000 + 1


func strange_night(id: String) -> void:
	var d: Dictionary = Nights.strange(id)
	if d.is_empty() or co != null:
		return
	day = ""
	_blink(begin.bind(d["hero"], 1, {"strange": id}))



func _early(how: Dictionary) -> bool:
	return co == null and day.is_empty() and not how.has("lesson") and not args.has("--shots") and (inp.bot == null and not args.has("--autopilot") or args.has("--early"))


func _first_words() -> Array:
	var n: Callable = LocalInput.name_of
	var walk: String = "the left stick" if LocalInput.on_pad else "%s %s %s %s" % [n.call("up"), n.call("left"), n.call("down"), n.call("right")]
	var known: bool = progress.told.has("learned")
	var h: Hero = run.hero
	var lv: int = run.level
	var all: Array = []
	if progress.runs == 0:
		if not known:
			all.append(_tip_of(3.0, "Move with %s. Your weapon fires by itself: walk over the stars it leaves to grow stronger" % walk, func(_on: float) -> bool: return run.level > lv))
			all.append(_tip_of(14.0, ("Hold %s to slide. Hold %s to keep hopping: every hop adds speed" % [n.call("slide"), n.call("jump")]) if Options.get_value("autohop") else "Hold %s to slide. Jump just as you land to hop: every hop adds speed" % n.call("slide"), func(_on: float) -> bool: return h.hops >= 2))
			all.append(_tip_of(26.0, "%s: %s. %s" % [n.call("skill"), h.data["skill"], h.data.get("skill_what", "")], func(_on: float) -> bool: return h.left[0] < h.charges(0)))
			all.append(_tip_of(45.0, "%s: %s. %s" % [n.call("skill2"), h.data["skill2"], h.data.get("skill2_what", "")], func(_on: float) -> bool: return h.left[1] < h.charges(1)))
		all.append(_tip_of(30.0, "You have enough coins for a chest. Walk up to one and press %s" % n.call("use"), func(_on: float) -> bool: return run.chests >= 1, func() -> bool: return run.coins >= run.chest_price()))
		all.append(_tip_of(30.0, "You picked up a gadget. Use it with %s" % n.call("gadget"), func(on: float) -> bool: return on >= 6.0, func() -> bool: return not run.gadget.id.is_empty()))
		all.append(_tip_of(90.0, "Ring the gong when you feel ready: its boss guards the way on. The longer you wait, the more awake the moon gets", func(_on: float) -> bool: return run.called, func() -> bool: return not run.called))
	else:
		if not known:
			all.append(_tip_of(35.0, "%s smashes down on the crowd. The higher you start, the harder it hits" % n.call("smash"), func(_on: float) -> bool: return h.smashing))
		all.append(_tip_of(60.0, "The higher you are above them, the harder you hit, so they climb on each other to reach you", func(on: float) -> bool: return on >= 8.0))
		all.append(_tip_of(0.0, "Going fast makes your weapons faster: that is the gold bar under your speed", func(on: float) -> bool: return on >= 8.0, func() -> bool: return h.flow > 0.3))
		all.append(_tip_of(0.0, "Beat enough bad dreams, or the boss fast, and more than one gate opens. The count is under the moon", func(on: float) -> bool: return on >= 8.0, func() -> bool: return run.ways_open() >= 2 and not run.called))
	return all


func _tip_of(after: float, words: String, done: Callable, when: Callable = Callable()) -> Dictionary:
	return {"after": after, "words": words, "done": done, "when": when}


func moon_tip() -> String:
	if LocalInput.on_pad:
		return "The moon is opening her eyes. Let go of the left stick and every button, and lie still until she closes them. You can still look around. Moving in her light costs health."
	return "The moon is opening her eyes. Let go of every key and lie still until she closes them. Moving in her light costs health."


func _tip_say(words: String, again: bool = false) -> void:
	hud.tip(words)
	if args.has("--tips"):
		print("%s %.1f %s" % ["TIPBACK" if again else "TIP", run.time, words])


func _tip_off(why: String) -> void:
	hud.tip_off()
	if args.has("--tips"):
		print("TIPOFF %.1f %s" % [run.time, why])


func _tick_tips(dt: float) -> void:
	if _moon_on:
		if not run.moon.down():
			_moon_on = false
			_moon_tips -= 1
			_tip_gap = 2.5
			_tip_off("moon up")
		return
	if _moon_tips > 0 and run.moon.state == "yawn" and run.hero.alive:
		if _tip >= 0 and _tip_on >= 0.0:
			_tip_on = -1.0 - _tip_on
		_moon_on = true
		_tip_say(moon_tip())
		return
	_tip_gap -= dt
	var clear: bool = run.boss == null and not run.moon.down() and menus.page.is_empty() and run.hero.alive and run.hero.arriving <= 0.0
	if _tip >= 0:
		var t: Dictionary = _tips[_tip]
		if not clear:
			if _tip_on >= 0.0:
				_tip_on = -1.0 - _tip_on
				_tip_off("wait")
			return
		if _tip_on < 0.0:
			if _tip_gap > 0.0:
				return
			_tip_on = -1.0 - _tip_on
			_tip_say(t["words"], true)
		_tip_on += dt
		if _tip_on >= 5.0 and t["done"].call(_tip_on) or _tip_on >= 12.0:
			_tips.remove_at(_tip)
			_tip = -1
			_tip_on = -1.0
			_tip_gap = 2.5
			_tip_off("done")
		return
	if _tip_gap > 0.0 or not clear:
		return
	for i: int in _tips.size():
		var t: Dictionary = _tips[i]
		if run.time < float(t["after"]) or t["when"].is_valid() and not t["when"].call():
			continue
		if t["done"].call(0.0):
			_tips.remove_at(i)
			return
		_tip = i
		_tip_on = 0.0
		_tip_say(t["words"])
		return


func _arrive() -> void:
	menus.close()
	_pace_()
	hud.visible = true
	inp.yaw = 0.0
	inp.pitch = -0.24
	_dist = 7.5
	_cam_y = run.hero.pos.y
	apply_options()
	sfx.music(Db.STAGES[run.stage_i]["music"], mini(6, int(run.mood()) + run.deep()))
	stopped = false
	_seen = run.hero.pos
	_drag = Vector3.ZERO
	if inp.bot == null and not args.has("--shots") and not args.has("--bench") and not args.has("--weigh") or args.has("--intro"):
		run.hero.arrive()
		run.hero.may_skip = inp.bot == null
	_grab()
	_late.erase("picks")
	_late.erase("won")
	if not _late.is_empty():
		stopped = true
		_next_page()



func _pace_() -> void:
	Engine.time_scale = Options.SPEEDS[clampi(int(Options.get_value("speed")), 0, Options.SPEEDS.size() - 1)] if run != null and co == null and day.is_empty() and lesson == null else 1.0


func _grab() -> void:
	inp.blocked = false
	inp.clear()
	if inp.bot == null and DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


var _turn: float = 0.0
var _turned: float = 0.0

func _ask(page: String) -> void:
	if not run.hero.alive and co == null:
		return
	if inp.bot != null:
		if page == "cards":
			run.choose(inp.bot.pick(run))
		elif page == "picks" and not run.picks.is_empty():
			run.pick_item(inp.bot.pick_item(run))
		elif page == "wish":
			run.night.make_wish(inp.bot.pick_wish(run))
		elif page == "visit":
			run.night.choose(randi() % 3)
			run.night.choose(2)
			run.night.leave()
		return
	if stopped and not (co != null and page == "cards" and menus.page in ["pause", "map", "book", "tale", "settings", "sure"]):
		_late.append(page)
		return
	stopped = true
	_late.push_front(page)
	_next_page()


func _next_page() -> void:
	_unfreeze()
	if _late[0] == "done":
		finish()
		return
	inp.blocked = true
	LocalInput.hush_buzz()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hud.visible = false
	menus.open(_late.pop_front())


const COVER_PAUSE: int = 2000
const COVER_GAP: int = 20000
var _paused_at: int = -1
var _covered_at: int = -100000


func _resume() -> void:
	var now: int = Time.get_ticks_msec()
	if run != null and menus.page == "pause" and co == null and day.is_empty() and run.hero.alive and _paused_at >= 0 and now - _paused_at >= COVER_PAUSE and now - _covered_at >= COVER_GAP:
		run.hero.cover(1.0)
		_covered_at = now
	if menus.page == "pause":
		_paused_at = -1
	if run != null and run.pending > 0 and not _late.has("cards"):
		run.more_cards()
	if not _late.is_empty():
		_next_page()
		return
	menus.close()
	hud.visible = true
	stopped = false
	_grab()


func pause() -> void:
	LocalInput.hush_buzz()
	if run == null or stopped or not run.hero.alive and co == null or _busy or inp.bot != null:
		return
	stopped = true
	_paused_at = Time.get_ticks_msec()
	_unfreeze()
	_late.push_front("pause")
	_next_page()


func _ended(yes: bool) -> void:
	_unfreeze()
	if yes and co == null and _keeps() and not counted and run.time > 20.0:
		won = true
		var paid: int = run.pay()
		progress.finish(run, true)
		counted = true
		run.banked_pay = paid
		run.banked_kills = run.kills
		_mid_pack(true)
	elif not yes and co == null and _keeps():
		Keep.drop()
		run.kept_ = {}
	if yes:
		won = true
		if inp.bot == null:
			if co == null and run.here()["id"] == "far" and not Edition.demo():
				menus.night_over()
				_late.append("ending")
			_late.append("won" if not Edition.demo() else "done")
	elif co != null and run.hero.alive:
		_blink_soon(finish)
	else:
		if run.boss != null and not run.hero.alive and _close.is_empty():
			_close = "%s had %d%% left" % [run.boss.f()["name"], clampi(ceili(run.boss.hp() * 100.0), 1, 100)]
		if co != null and stopped:
			menus.close()
			stopped = false
		_down = 1.8
		if inp.bot == null:
			_down = 0.0
			_busy = true
			if co == null:
				_from = cam.global_transform
			_late.clear()
			sfx.music("menu")
			Engine.time_scale = 0.45
			var fade: Tween = hud.create_tween().set_ignore_time_scale(true)
			fade.tween_property(hud, "modulate:a", 0.0, 0.5)
			lids.doze(func() -> void:
				_busy = false
				finish())



func _keeps() -> bool:
	return progress.saving and co == null and lesson == null and day.is_empty() and inp.bot == null and not Edition.demo() and (run == null or run.night.strange.is_empty())



const AUTOSAVE: float = 120.0
var _saved_t: float = 0.0
var _saved_run: Node = null


func _mid_pack(force: bool = false) -> bool:
	if not _keeps() or run == null or run.hero == null or not run.hero.alive or _done or not force and not run.can_put_down():
		return false
	var d: Dictionary = Keep.pack(run)
	d["mid"] = true
	d["place"] = run.place_pack()
	d["cleared"] = run.called and run.boss == null
	d["won"] = won
	Keep.write(d)
	run.kept_ = d
	_saved_t = 0.0
	return true


func _put_down() -> void:
	if not _mid_pack():
		finish()
		return
	_blink(go_home)


func _autosave(delta: float) -> void:
	if run != _saved_run:
		_saved_run = run
		_saved_t = 0.0
	if run == null or stopped or _done or not run.can_put_down() or not run.hero.alive:
		return
	_saved_t += delta
	if _saved_t >= AUTOSAVE:
		if not _mid_pack():
			_saved_t = 0.0


func bank() -> void:
	if run != null and not run.kept_.is_empty() and _keeps() and not _done and run.hero.alive:
		progress.save()
	elif run != null and not counted and lesson == null and run.time > 20.0:
		counted = true
		progress.finish(run, won)
	elif run != null and counted and run.banked_pay >= 0 and not _done:
		progress.top_up(run)
	else:
		progress.save()



func finish() -> void:
	if lesson != null:
		_blink_soon(_taught.bind(false))
		return
	if _done or run == null:
		return
	_done = true
	stopped = true
	if _keeps() and not run.kept_.is_empty():
		Keep.drop()
	if co != null:
		co.bed()
		co.detach()
	Engine.time_scale = 1.0
	hud.modulate.a = 1.0
	_late.clear()
	var dealt: Array = run.arms.shares()
	var pay: int = 0 if counted else progress.finish(run, won)
	if counted and run.banked_pay >= 0:
		progress.top_up(run)
		pay = run.pay() + progress.dare_zs + progress.strange_zs
	counted = true
	hud.visible = false
	inp.blocked = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var head: String = ("The lullaby" if run.choir.lulled else "Goodnight, Moon" if run.here()["id"] == "far" else str(run.here()["end"][0]) if run.here().has("end") else "Goodnight") if won else "Fast asleep" if not run.hero.alive else "Early night"
	var line: String = "%s, %s." % [run.hero.data["name"], Db.STAGES[run.stage_i]["name"]]
	var icon: String = ""
	if not run.hero.alive and not run.hurt_by.is_empty():
		var by: String = "the " + run.hurt_by.substr(4) if run.hurt_by.begins_with("The ") else run.hurt_by
		var moon: float = 0.0
		var all: float = 0.0
		var end: float = float(run.hits.back()[0]) if not run.hits.is_empty() else run.time
		for h: Array in run.hits:
			if end - float(h[0]) <= 6.0:
				all += float(h[2])
				moon += float(h[2]) if str(h[1]) == "the moon's light" else 0.0
		line = "%s was put to bed by %s in %s%s." % [run.hero.data["name"], by, run.here()["name"].replace("The ", "the "), ", just after a moon catch" if run.hurt_by != "the moon's light" and all > 0.0 and moon >= 0.35 * all else ""]
		if run.killer >= 0 and run.hurt_by.contains(str(Db.FOES[run.killer]["name"])) and ResourceLoader.exists("res://art/ui/icons/%s.png" % Db.FOES[run.killer]["id"]):
			icon = Db.FOES[run.killer]["id"]
	if won and Edition.demo():
		head = "The Baaron is down"
		line = "That is the whole demo. Sixteen more places on branching paths, and a very angry moon, are in the full game."
	var cut: bool = not _why.is_empty()
	if cut:
		head = "Early night"
		line = _why
		_why = ""
	var r: Dictionary = {"party": co != null, "won": won, "head": head, "line": line, "pay": pay, "dealt": dealt, "dares": progress.fresh}
	if not icon.is_empty() and not cut:
		r["killer_icon"] = icon
	if not run.hero.alive:
		var recap: String = _recap()
		if not recap.is_empty():
			r["recap"] = recap
		if not _close.is_empty():
			r["close"] = _close
	var next: Dictionary = {}
	for d: Dictionary in Wheel.heroes():
		if not progress.heroes.has(d["id"]) and Edition.has_hero(d["id"]):
			next = d
			break
	if not next.is_empty():
		r["next"] = "%d more Zs and %s wakes up" % [int(next["cost"]) - progress.zs, next["name"]] if progress.zs < int(next["cost"]) else "You have enough Zs to wake %s" % next["name"]
	r["same"] = co == null and day.is_empty() and not won and not Edition.demo() and not cut and run.night.strange.is_empty()
	if args.has("--tips"):
		for k: String in ["recap", "close", "next"]:
			if r.has(k):
				print(k.to_upper() + " " + str(r[k]).replace("\n", " / "))
	menus.results(r)


func _recap() -> String:
	var sums: Dictionary = {}
	var big: Array = []
	var end: float = float(run.hits.back()[0]) if not run.hits.is_empty() else run.time
	for h: Array in run.hits:
		if end - float(h[0]) > 6.0:
			continue
		var who: String = _who(h[1])
		sums[who] = float(sums.get(who, 0.0)) + float(h[2])
		if big.is_empty() or float(h[2]) > float(big[1]):
			big = [who, h[2]]
	if sums.is_empty():
		return ""
	var top: Array = sums.keys()
	top.sort_custom(func(a: String, b: String) -> bool: return float(sums[a]) > float(sums[b]))
	var parts: PackedStringArray = []
	for w: String in top.slice(0, 3):
		parts.append("%s %d" % [w, maxi(1, roundi(float(sums[w])))])
	return "In the last seconds: %s\nBiggest hit: %s, %d of your %d health" % [", ".join(parts), big[0], maxi(1, roundi(float(big[1]))), roundi(float(run.stat["hp"]))]


func _who(by: String) -> String:
	if by.is_empty():
		return "Something"
	var w: String = by.trim_prefix("an ") if by.begins_with("an ") else by.trim_prefix("a ")
	return w.left(1).to_upper() + w.substr(1)




var _freeze_ms: int = 0
var frozen: int = 0
var _tail_for: float = 0.0
var _tail_t: float = 0.0
var _tail_acc: float = 0.0
var _tail_rate: float = 1.0


func punch(ms: int, slow: float = -1.0) -> void:
	if slow < 0.0:
		slow = run.punch_tail if run != null else 0.0
	if run == null or co != null or inp.bot != null and not args.has("--feeltest") or lesson != null or stopped or _busy or not run.hero.alive or Time.get_ticks_msec() < _freeze_ms:
		return
	if not bool(Options.values.get("hitstop", true)) or bool(Options.get_value("calm")) or float(Options.values.get("motion", 1.0)) < 0.05:
		return
	_freeze_ms = Time.get_ticks_msec() + clampi(ms, 0, 150)
	_tail_for = clampf(slow, 0.0, 0.6)
	_tail_t = 0.0
	_tail_acc = 0.0
	_tail_rate = 0.4
	frozen += 1


func _unfreeze() -> void:
	_freeze_ms = 0
	_tail_for = 0.0
	_tail_acc = 0.0


func _alpha() -> float:
	if _freeze_ms > 0:
		return 1.0
	if _tail_for > 0.0:
		return clampf(_tail_acc + _tail_rate * Engine.get_physics_interpolation_fraction(), 0.0, 1.0)
	return Engine.get_physics_interpolation_fraction()


func _physics_process(dt: float) -> void:
	if run == null or stopped and (co == null or _busy or _done) or args.has("--shots") or args.has("--bench") or args.has("--weigh") or _dark and co == null:
		return
	if not run.punched.is_connected(punch):
		run.punched.connect(punch)
		if args.has("--feeltest"):
			run.punched.connect(func(ms: int) -> void: print("FEEL punch %d at %.1f tail %.2f frozen %d" % [ms, run.time, run.punch_tail, frozen]))
			var t: Timer = Timer.new()
			t.wait_time = 5.0
			t.timeout.connect(func() -> void:
				if run != null and is_instance_valid(run):
					print("FEEL t %.0f tier %d flow %.2f perfect %d hops %d chain %d best %d miles %d frozen %d" % [run.time, run.hero.tier, run.hero.flow, run.hero.perfect_n, run.hero.hops, run.chain, run.best_chain, run.miles, frozen]))
			run.add_child(t)
			t.start()
	if _freeze_ms > 0:
		if Time.get_ticks_msec() < _freeze_ms:
			return
		_freeze_ms = 0
	if _tail_for > 0.0:
		_tail_t += dt
		_tail_rate = lerpf(0.4, 1.0, clampf(_tail_t / _tail_for, 0.0, 1.0))
		_tail_acc += _tail_rate
		if _tail_t >= _tail_for:
			_tail_for = 0.0
			_tail_acc = 0.0
		elif _tail_acc < 1.0:
			return
		else:
			_tail_acc -= 1.0
	tick(dt)


func tick(dt: float) -> void:
	if stopped and menus.page in ["cards", "picks", "won", "dump", "wish", "visit"]:
		_away = 0.0 if menus.page == "cards" else _away + dt
		if _away < Coop.PICKING and (co == null or co._pick_t < Coop.SAFE):
			run.hero.cover(Ward.AFTER)

	else:
		_away = 0.0
	var said: Dictionary = inp.sample(run) if not stopped else STILL.merged({"yaw": inp.yaw}, true)
	if co != null and not run.hero.alive:
		if said.get("skill_now", false) or said.get("skill2_now", false):
			_next_friend(1 if said.get("skill_now", false) else -1)
		said["skill_now"] = false
		said["skill2_now"] = false
	run.step(dt, said)
	if _down > 0.0:
		_down -= dt
		if _down <= 0.0:
			finish()
			return
	if lesson != null:
		lesson.step(dt)
	if not _tips.is_empty() or _moon_tips > 0 or _moon_on:
		_tick_tips(dt)
	if run.hero.alive:
		_watch -= dt
		if _watch <= 0.0:
			_watch = 1.0
			if lesson == null:
				progress.watch(run)


const MENU_FPS: int = 30
const AWAY_FPS: int = 10
var _muted_away: bool = false

func _process(delta: float) -> void:
	if DisplayServer.get_name() != "headless" and not args.has("--autopilot") and not args.has("--labpages"):
		var user: int = Options.FPS[clampi(int(Options.get_value("fps")), 0, Options.FPS.size() - 1)]
		var focus: bool = get_window().has_focus()
		var want: int = user
		if co == null and not focus:
			want = AWAY_FPS
		elif co == null and (run == null or stopped or not menus.page.is_empty()):
			want = mini(user if user > 0 else 999, MENU_FPS)
		if Engine.max_fps != want:
			Engine.max_fps = want
		var hush: bool = bool(Options.values.get("mute_away", false)) and not focus
		if hush != _muted_away:
			_muted_away = hush
			AudioServer.set_bus_mute(0, hush or float(Options.get_value("master")) <= 0.001)
	if run == null:
		_last_ms = 0
		return
	_keep_up(delta)
	_autosave(delta)
	view(_alpha() if not stopped or co != null and not _done else 1.0, delta if not _dark else 0.0)



const IDLE_PAUSE: float = 30.0
var _fast: float = 0.0
var _idle: float = 0.0
var _idle_look: Vector2 = Vector2.ZERO
var _last_ms: int = 0

func _keep_up(delta: float) -> void:
	var now_ms: int = Time.get_ticks_msec()
	var gap: float = (now_ms - _last_ms) / 1000.0 if _last_ms > 0 else 0.0
	_last_ms = now_ms
	if maxf(gap, delta) > 2.0 and co == null and not stopped and not _dark and run.hero.alive and not args.has("--autopilot"):
		pause()
		return
	if co == null and not stopped and run.hero.alive and inp.bot == null and not args.has("--autopilot") and DisplayServer.get_name() != "headless":
		var look: = Vector2(inp.yaw, inp.pitch)
		var moved: bool = Input.is_anything_pressed() or not look.is_equal_approx(_idle_look) or run.moon != null and run.moon.looking()
		for p: int in Input.get_connected_joypads():
			for ax: int in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y, JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y]:
				moved = moved or absf(Input.get_joy_axis(p, ax)) > 0.35
		_idle_look = look
		_idle = 0.0 if moved else _idle + delta
		if _idle >= IDLE_PAUSE:
			_idle = 0.0
			pause()
			return
	else:
		_idle = 0.0
	if not Options.get_value("auto"):
		if Options.eased > 0:
			Options.ease_to(get_tree(), 0)
		return
	if stopped or _dark or delta > 0.1 or not get_window().has_focus() or DisplayServer.get_name() == "headless":
		_slow = 0.0
		_fast = 0.0
		return
	var cap: float = float(Options.FPS[clampi(int(Options.get_value("fps")), 0, Options.FPS.size() - 1)])
	var hz: float = DisplayServer.screen_get_refresh_rate()
	var lim: float = cap if cap > 0.0 else (hz if Options.get_value("vsync") and hz > 0.0 else 0.0)
	var floor_fps: float = 48.0 if lim <= 0.0 or lim >= 56.0 else lim / 1.15
	if SteamLink.on_deck():
		floor_fps = minf(floor_fps, 28.0)
	_pace = lerpf(_pace, delta, 1.0 - exp(- delta * 1.5))
	_slow = maxf(0.0, _slow + (delta if _pace > 1.0 / floor_fps else - delta * 2.0))
	_fast = _fast + delta if _pace < 0.75 / floor_fps else 0.0
	if _slow > 3.0 and Options.eased < Options.EASIEST:
		_slow = 0.0
		_fast = 0.0
		_pace = 1.0 / 60.0
		Options.ease_to(get_tree(), Options.eased + 1)
	elif _fast > 20.0 and Options.eased > 0:
		_fast = 0.0
		Options.ease_to(get_tree(), Options.eased - 1)


func view(alpha: float, delta: float) -> void:
	_look(alpha, delta)
	run.crowd(alpha, 0.0 if stopped and (co == null or _done) else delta, cam)


func _look(alpha: float, delta: float) -> void:
	var d: float = 0.0 if stopped and (co == null or _done) else delta
	_game_time = fmod(_game_time + d, 3600.0)
	RenderingServer.global_shader_parameter_set("game_time", _game_time)
	_busy_air = lerpf(_busy_air, maxf(clampf((run.horde.shot_count() * maxf(1.0, float(run.stat["size"]) * 0.6) - 12.0) / 60.0, 0.0, 1.0), run.loud), 1.0 - exp(- d * 2.0))
	var calm: float = maxf(_busy_air, 0.45) if Options.get_value("thin") else 0.0
	RenderingServer.global_shader_parameter_set("busy", calm)
	run.horde.set_hush(calm)
	run.draw(alpha, d)
	var h: Hero = run.hero
	var at: Vector3 = h.position if h.alive else h.old.lerp(h.pos, alpha)
	if not h.alive:
		h.doze(delta)
		_over_bed(_watch_spot(at, h.asleep, delta), h.asleep, delta)
		return
	_spot = Vector3.INF
	if co != null:
		co.watching = 0
	_cam_y = lerpf(_cam_y, at.y, 1.0 - exp(- delta * (14.0 if absf(at.y - _cam_y) > 3.0 else 8.0)))
	var fast: float = Vector2(h.vel.x, h.vel.z).length()
	var mo: float = clampf(float(Options.values.get("motion", 1.0)), 0.0, 1.0)
	var want: float = 7.4 + clampf((fast - 9.0) * 0.13, 0.0, 2.4) * mo + (1.6 if run.boss != null else 0.0)
	var step: = Vector3(at.x - _seen.x, 0, at.z - _seen.z)
	_seen = at
	if d > 0.0:
		_drag = ((_drag - step) * exp(- d * 9.0)).limit_length(1.1) if step.length() < 5.0 else Vector3.ZERO
	var pivot: = Vector3(at.x, _cam_y + 2.1, at.z) + _drag * mo
	if _turn > 0.0 and delta > 0.0:
		_turn -= delta
		if run.boss == null or not is_equal_approx(inp.yaw, _turned) or run.quirk.gun:
			_turn = 0.0
		else:
			var to_: Vector3 = run.boss.at - at
			var off: float = wrapf(atan2(- to_.x, - to_.z) - inp.yaw, - PI, PI)
			if absf(off) > 0.45:
				inp.yaw = wrapf(inp.yaw + off * (1.0 - exp(- delta * 3.5)), - PI, PI)
			_turned = inp.yaw
	_follow(h, fast, mo, delta)
	var yaw_: float = inp.yaw
	var pitch_: float = inp.pitch
	if run.quirk.gun and h.arriving <= 0.0:
		pivot += Basis(Vector3.UP, yaw_).x * 1.15
	if h.arriving > 0.0:
		var k: float = 1.0 - smoothstep(Hero.LANDS, Hero.READY, h.arriving)
		yaw_ += PI * 0.5 * k * mo
		pitch_ = lerpf(pitch_, 0.1, k)
		pivot.y += lerpf(0.0, clampf(h.rise() - 1.0, -0.9, 14.0), k)
		want = lerpf(want, 5.6, k)

	var above: float = maxf(0.0, pitch_ - 0.1)
	want = lerpf(want, 4.6, clampf(above * 1.1, 0.0, 1.0))
	pivot.y += 0.5 * clampf(above, 0.0, 1.0)
	var dir: Vector3 = Basis.from_euler(Vector3(minf(pitch_, 0.1 + 0.22 * above), yaw_, 0)) * Vector3(0, 0, 1)
	cam.basis = Basis.from_euler(Vector3(pitch_, yaw_, 0))

	var free: float = 1.0
	for o: Vector2 in [Vector2.ZERO, Vector2(-0.35, 0.2), Vector2(0.35, 0.2), Vector2(0, -0.3)]:
		free = minf(free, run.world.sight(pivot, pivot + dir * want + cam.basis.x * o.x + cam.basis.y * o.y))
	free = maxf(minf(4.4, want), want * free - 0.3)

	while free > 2.6 and _over(pivot + dir * free) > 2.6:
		free -= 0.3
	_dist = lerpf(_dist, free, 1.0 - exp(- delta * (12.0 if free < _dist else 4.0)))
	var up: float = maxf(0.0, _over(pivot + dir * _dist))
	_lift = maxf(up - 0.35, lerpf(_lift, up, 1.0 - exp(- delta * (18.0 if up > _lift else 5.0))))
	cam.position = pivot + dir * _dist + Vector3(0, _lift, 0)
	cam.rotate_object_local(Vector3.RIGHT, - atan2(_lift, _dist) * 0.85 * (1.0 - clampf(above * 3.0, 0.0, 1.0)))
	var across: float = h.vel.dot(cam.basis.x) * clampf((fast - 10.0) * 0.1, 0.0, 1.0)
	_tilt = lerpf(_tilt, clampf(across * -0.0035, -0.06, 0.06) * mo, 1.0 - exp(- delta * 6.0))
	cam.rotate_object_local(Vector3.BACK, _tilt)
	sfx.rush(clampf((fast - 13.0) / 16.0, 0.0, 1.0) if not stopped else 0.0, clampf(fast / 22.0, 0.3, 1.0) if h.sliding and not stopped else 0.0, delta)
	run.quirk.eye = cam.global_transform
	run.quirk.seen = true
	var s: float = run.take_shake(delta) * float(Options.get_value("shake")) if not stopped else 0.0
	if s > 0.0:
		var t: float = Time.get_ticks_msec() * 0.001
		cam.rotate_object_local(Vector3.RIGHT, sin(t * 61.0) * 0.035 * s)
		cam.rotate_object_local(Vector3.BACK, sin(t * 47.0) * 0.04 * s)
	cam.fov = lerpf(cam.fov, lerpf(56.0, 92.0, float(Options.get_value("fov"))) + clampf((fast - 10.5) * 1.0, 0.0, 17.0) * mo, 1.0 - exp(- delta * 5.0))



const FOLLOW: PackedFloat32Array = [0.0, 0.8, 1.6]
var _stick_idle: float = 0.0


func _follow(h: Hero, fast: float, mo: float, delta: float) -> void:
	var stick: float = 0.0
	for p: int in Input.get_connected_joypads():
		stick = maxf(stick, Vector2(Input.get_joy_axis(p, JOY_AXIS_RIGHT_X), Input.get_joy_axis(p, JOY_AXIS_RIGHT_Y)).length())
	_stick_idle = _stick_idle + delta if stick < 0.15 else 0.0
	var rate: float = FOLLOW[clampi(int(Options.values.get("follow", 0)), 0, 2)]
	if rate <= 0.0 or mo < 0.05 or not LocalInput.on_pad or inp.bot != null or stopped or delta <= 0.0 or _stick_idle < 0.4 or fast < 6.0 or _turn > 0.0 or run.quirk.gun or h.arriving > 0.0:
		return
	var off: float = wrapf(atan2(- h.vel.x, - h.vel.z) - inp.yaw, - PI, PI)
	if absf(off) > deg_to_rad(120.0):
		return
	inp.yaw = wrapf(inp.yaw + clampf(off, - rate * delta, rate * delta) * smoothstep(6.0, 14.0, fast), - PI, PI)


const WATCH_AFTER: float = 3.0
var _spot: Vector3 = Vector3.INF

func _awake_friends() -> Array:
	return co.mates.keys().filter(func(id: int) -> bool: return is_instance_valid(co.mates[id]) and (co.mates[id] as Mate).alive) if co != null else []


func _next_friend(way: int) -> void:
	var up: Array = _awake_friends()
	if up.size() < 2 or run.hero.asleep < WATCH_AFTER:
		return
	var i: int = up.find(co.watching)
	co.watching = up[posmod(i + way, up.size())] if i >= 0 else up[0]


func _watch_spot(bed: Vector3, t: float, delta: float) -> Vector3:
	if co == null or t < WATCH_AFTER:
		_spot = Vector3.INF
		if co != null:
			co.watching = 0
		return bed
	var up: Array = _awake_friends()
	if not up.has(co.watching):
		co.watching = 0
		var best: float = INF
		for id: int in up:
			var d: float = (co.mates[id] as Mate).position.distance_to(bed)
			if d < best:
				best = d
				co.watching = id
	var goal: Vector3 = (co.mates[co.watching] as Mate).position if co.watching != 0 else bed
	_spot = bed.lerp(goal, 1.0 - exp(- delta * 3.0)) if _spot == Vector3.INF else _spot.lerp(goal, 1.0 - exp(- delta * 3.0)) if _spot.distance_to(goal) < 60.0 else goal
	return _spot


func _over_bed(at: Vector3, t: float, delta: float) -> void:

	var turn: float = inp.yaw + t * 0.12
	var pivot: Vector3 = at + Vector3(0, 0.7, 0)
	var to: Vector3 = Basis.from_euler(Vector3(-0.62, turn, 0)) * Vector3(0, 0, 1)
	var p: Vector3 = pivot + to * maxf(2.4, 6.4 * run.world.sight(pivot, pivot + to * 6.4))
	p.y += maxf(0.0, _over(p))
	if t < 3.0:
		run.horde.pull(p, 3.5, -12.0)
	var goal: Transform3D = Transform3D(Basis.IDENTITY, p).looking_at(pivot, Vector3.UP)
	cam.global_transform = _from.interpolate_with(goal, smoothstep(0.0, 1.5, t))
	cam.fov = lerpf(cam.fov, 55.0, 1.0 - exp(- delta * 3.0))
	sfx.rush(0.0, 0.0, delta)



func _over(p: Vector3) -> float:
	var g: float = -999.0
	for o: Vector2 in [Vector2.ZERO, Vector2(0.5, 0), Vector2(-0.5, 0), Vector2(0, 0.5), Vector2(0, -0.5)]:
		g = maxf(g, run.horde.ground(p.x + o.x, p.z + o.y))
	return g + 0.45 - p.y


func _unhandled_input(e: InputEvent) -> void:
	if not e.is_pressed() or e.is_echo():
		return
	if run != null and not run.hero.alive and not stopped and lids.dozing != null and lids.dozing.is_running():
		lids.dozing.set_speed_scale(5.0)
		return
	var esc: bool = e is InputEventKey and (e as InputEventKey).physical_keycode == KEY_ESCAPE
	var start: bool = e is InputEventJoypadButton and (e as InputEventJoypadButton).button_index == JOY_BUTTON_START
	var b: bool = e is InputEventJoypadButton and (e as InputEventJoypadButton).button_index == JOY_BUTTON_B
	var sheet: bool = e is InputEventKey and (e as InputEventKey).physical_keycode == Options.keys["sheet"] or e is InputEventJoypadButton and (e as InputEventJoypadButton).button_index == Options.pads["sheet"]
	if e is InputEventKey and (e as InputEventKey).physical_keycode == KEY_F11:
		Options.set_value("fullscreen", not Options.get_value("fullscreen"))
		apply_options()
	elif not menus.page.is_empty():
		if esc or b or (start or sheet) and menus.page == "pause":
			menus.go_back()
	elif esc or start or sheet:
		pause()


func _wire_input_pause() -> void:
	Input.joy_connection_changed.connect(_pad_changed)
	if SteamLink.ready_ok and SteamLink.steam.has_signal("overlay_toggled"):
		SteamLink.steam.connect("overlay_toggled", _overlaid)


func _pad_changed(_dev: int, on: bool) -> void:
	LocalInput.hush_buzz()
	if on:
		return
	var was_pad: bool = LocalInput.on_pad
	if Input.get_connected_joypads().is_empty():
		LocalInput.on_pad = false
		LocalInput.show_pointer()
	if not was_pad or run == null or args.has("--autopilot"):
		return
	if co == null:
		pause()
	elif run.hero.alive:
		run.shouted.emit("Controller lost", "Your hero stands still until it is back")


func _overlaid(on: bool, _user: bool = false, _app: int = 0) -> void:
	if on:
		LocalInput.hush_buzz()
		if co == null and not args.has("--autopilot"):
			pause()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		LocalInput.hush_buzz()
		_mid_pack()
		if not args.has("--autopilot") and co == null:
			pause()
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		Options.flush()
		_mid_pack()
		bank()
