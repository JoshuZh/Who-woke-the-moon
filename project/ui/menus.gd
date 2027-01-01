class_name Menus
extends Control


signal learn
signal play(hero: String, level: int)
signal resume
signal give_up
signal go_on
signal put_down
signal again
signal again_same
signal home
signal stay_up
signal show_hero(id: String)
signal play_together(how: String)
signal leave_party
signal party_start
signal rejoin
signal daily(day: String)
signal invite_yes
signal invite_no

var progress: Progress
var nights: = NightPages.new(self)
var link: Link
var co: Coop
var _status: Label
var run: Run
var page: String = ""
var _back: String = ""
var _root: Control
var _first: Control
var _wait: Array = []
var _shade: ColorRect
var _dealt: bool = true
const CARDS: PackedStringArray = ["cards", "picks", "wish", "visit"]
const CURSE: String = "The catch: "
const CALM: int = 450
var _open_at: int = 0
var _tab: int = 0
var _result: Dictionary = {}
var _show: Tween
var _quick: bool = false
var _typed: String = ""
var _zs: Label
var _fitted: Vector2 = Vector2.ZERO
var _fresh: int = 0
var _auto: Label



func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	theme = Kit.theme()
	_shade = ColorRect.new()
	_shade.mouse_filter = MOUSE_FILTER_IGNORE
	var m: = ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = "shader_type canvas_item; uniform vec4 left : source_color = vec4(0.07,0.04,0.16,0.9); uniform float all = 0.0; void fragment() { float k = max(smoothstep(0.62, 0.0, UV.x - (UV.y - 0.5) * 0.12), all); COLOR = vec4(left.rgb, left.a * k); }"
	_shade.material = m
	add_child(_shade)
	_shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_shade.visible = false


func close() -> void:
	page = ""
	_wait = []
	if _root != null:
		_root.queue_free()
		_root = null
	_shade.visible = false


func open(p: String) -> void:
	var same: bool = p == page
	if not p in ["heroes", "party"] and _look != "":
		_look = ""
		show_hero.emit(progress.hero)
	close()
	page = p
	_open_at = Time.get_ticks_msec()
	_first = null
	_fitted = Vector2.ZERO
	_root = Control.new()
	_root.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_root)
	_root.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_shade.visible = true
	(_shade.material as ShaderMaterial).set_shader_parameter("all", {"title": 0.0, "heroes": 0.0, "friends": 0.0, "party": 0.0, "cards": 0.5, "picks": 0.5, "wish": 0.35, "visit": 0.6, "dream": 0.0, "results": 0.42, "begin": 0.0 if _panel == 0 else 0.86}.get(p, 0.78))
	if nights.has_method(p):
		nights.call(p)
	else:
		call("_page_" + p)
	_dealt = true
	if _first != null and (LocalInput.on_pad or not p in CARDS):
		_first.grab_focus.call_deferred()
	if not same:
		_root.modulate.a = 0.0
		_root.position.x = -24.0
		var tw: Tween = _root.create_tween().set_parallel()
		tw.tween_property(_root, "modulate:a", 1.0, 0.14)
		tw.tween_property(_root, "position:x", 0.0, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func go_back() -> void:
	Options.flush()
	if page == "settings":
		_focus_key = ""
	match page:
		"heroes", "shop", "dares", "friends", "dream", "lesson": open("title")
		"party": leave_party.emit()
		"map", "book", "tale", "settings": open("pause" if _back == "pause" and run != null else "title")
		"credits": open("settings")
		"rules": open("heroes")
		"sure": open("pause")
		"sure_new", "quit_sure": open("title")
		"invite": invite_no.emit()
		"pause", "dump": resume.emit()
		"begin": _began()
		"bye": open("title")


func _frame(margin: Vector2 = Vector2(56, 36)) -> VBoxContainer:
	var m: = MarginContainer.new()
	m.mouse_filter = MOUSE_FILTER_IGNORE
	for s: String in ["left", "right"]:
		m.add_theme_constant_override("margin_" + s, int(margin.x))
	for s: String in ["top", "bottom"]:
		m.add_theme_constant_override("margin_" + s, int(margin.y))
	_root.add_child(m)
	m.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	return Kit.col(m, 14)


func _head(v: Node, words: String, zs: bool = false) -> void:
	var h: HBoxContainer = Kit.row(v, 12)
	Kit.shout(h, words, 42)
	Kit.push(h).size_flags_vertical = SIZE_FILL
	if zs:
		var purse: HBoxContainer = Kit.row(Kit.panel(h, Kit.TEAL, Vector2(14, 2)), 10)
		Kit.icon(purse, "zed", 40)
		_zs = Kit.text(purse, str(progress.zs), 32, Kit.TEAL)


func _scroll(v: Node) -> VBoxContainer:
	var s: = ScrollContainer.new()
	s.size_flags_vertical = SIZE_EXPAND_FILL
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.follow_focus = true
	v.add_child(s)
	var m: = MarginContainer.new()
	m.size_flags_horizontal = SIZE_EXPAND_FILL
	for e: String in ["left", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + e, 8)
	m.add_theme_constant_override("margin_right", 18)
	s.add_child(m)
	return Kit.col(m, 10)




func _page_title() -> void:
	_back = "title"
	var v: VBoxContainer = _frame(Vector2(64, 40))
	var logo: = TextureRect.new()
	logo.texture = load("res://art/ui/logo.png") if ResourceLoader.exists("res://art/ui/logo.png") else null
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	logo.custom_minimum_size = Vector2(500, 215)
	logo.size_flags_horizontal = SIZE_SHRINK_BEGIN
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	v.add_child(logo)
	Kit.push(v)
	var b: VBoxContainer = Kit.col(v, 9)
	b.size_flags_horizontal = SIZE_SHRINK_BEGIN
	b.custom_minimum_size.x = 270
	var kept: Dictionary = Keep.read() if progress.saving else {}
	if not kept.is_empty():
		_first = Kit.button(b, "Go on with last night", func() -> void: go_on.emit(), true)
		Kit.text(b, (PLACE_MID if kept.get("mid", false) else PLACE_GATE) % [Db.hero(kept["hero"])["name"], kept["run"]["level"], str(Db.STAGES[kept["run"]["stage_i"]]["name"]).replace("The ", "the ")], 17, Kit.SOFT)
	var play_: Button = Kit.button(b, "Play" if kept.is_empty() else "Start a new night", func() -> void: open("sure_new" if not kept.is_empty() else "heroes" if progress.runs > 0 or progress.told.has("lesson") else "lesson"), kept.is_empty())
	if kept.is_empty():
		_first = play_
	var aim: String = _title_goal()
	if not aim.is_empty():
		Kit.text(b, aim, 16, Kit.TEAL)
	Kit.button(b, "Play with friends", func() -> void: open("friends"))
	if not Edition.demo() and progress.runs > 0:
		Kit.button(b, "Dream of the Day", func() -> void: open("dream"))
	Kit.button(b, "Night Sky", func() -> void: open("shop"))
	var two: HBoxContainer = Kit.row(b, 9)
	var also: HBoxContainer = Kit.row(b, 9)
	if progress.runs > 0 or progress.told.has("lesson"):
		Kit.button(two, "Dares", func() -> void: open("dares"))
		Kit.button(two, "Synergies", func() -> void: open("book"))
		if not Edition.demo():
			Kit.button(also, "Dream map", func() -> void: open("map"))
		Kit.button(also, "Storybook", func() -> void: open("tale"))
	two.visible = two.get_child_count() > 0
	also.visible = also.get_child_count() > 0
	var end: HBoxContainer = Kit.row(b, 9)
	if progress.runs > 0 or progress.told.has("lesson"):
		Kit.button(b, "How to play", func() -> void: learn.emit())
		b.move_child(b.get_child(-1), 2)
	Kit.button(end, "Settings", func() -> void: open("settings"))
	if Edition.demo():
		Kit.button(b, "Get the full game", SteamLink.store_page)
	Kit.button(end, "Quit", func() -> void: open("bye" if Edition.demo() else "quit_sure"))
	for x: Node in two.get_children() + also.get_children() + end.get_children():
		(x as Control).size_flags_horizontal = SIZE_EXPAND_FILL
	if progress.endless:
		Kit.wrap(b, "Endless Zs is on: dares, the ladder and Steam are off. Type it again to go back.", 17, Kit.PINK)
	var said: PackedStringArray = []
	if Blackbox.crashed and not _told_crash:
		_told_crash = true
		said.append("Last time the game closed suddenly. Settings can copy a report for us.")
	if Keep.stale:
		Keep.stale = false
		said.append("Your unfinished night could not be read, so it could not go on.")
	for w: String in said:
		Kit.wrap(b, w, 16, Kit.SOFT)
	if not progress.notice.is_empty():
		_whisper(progress.notice)
		progress.notice = ""
	var h: HBoxContainer = Kit.row(v, 16)
	if progress.runs > 0:
		var st: VBoxContainer = Kit.col(h, 0)
		Kit.text(st, "Longest night %s      Highest level %d      %s bad dreams beaten" % [Kit.clock(progress.best_time), progress.best_level, Kit.many(progress.kills)], 17, Kit.SOFT)
		Kit.text(st, "Dares %d/%d  \u00B7  Pages %d/%d  \u00B7  Bosses %d/%d" % [progress.dares.size(), Db.DARES.size(), progress.pages.size(), Story.PAGES.size(), progress.slain.size(), Db.bosses().size()], 17, Kit.SOFT)
	Kit.push(h).size_flags_vertical = SIZE_FILL
	Kit.text(h, "Version " + Edition.version(), 17, Color(1, 1, 1, 0.85), Kit.bold).size_flags_vertical = SIZE_SHRINK_END



const Blackbox = preload("res://game/blackbox.gd")
var _told_crash: bool = false
var typed_seed: int = 0
const PLACE_MID: String = "%s, level %d, in %s"
const PLACE_GATE: String = "%s, level %d, at the gate to %s"


func _page_sure_new() -> void:
	var v: VBoxContainer = _frame()
	Kit.push(v)
	var kept: Dictionary = Keep.read() if progress.saving else {}
	if kept.is_empty():
		open("heroes" if progress.runs > 0 or progress.told.has("lesson") else "lesson")
		return
	var zs_: int = int(kept.get("pay", 0))
	Kit.shout(v, "Start a new night?", 42).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var words: String = "You have an unfinished night: %s, level %d. Start a new one? That night ends" % [Db.hero(kept["hero"])["name"], int(kept["run"]["level"])]
	words += (", and you keep its %d Zs." % zs_) if kept.has("pay") else "."
	Kit.wrap(v, words, 20, Kit.SOFT).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var h: HBoxContainer = Kit.row(v, 14)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	_first = Kit.button(h, "Go back", go_back)
	Kit.button(h, "Start a new one", func() -> void:
		var now: Dictionary = Keep.read()
		if not now.is_empty():
			var banked: int = int((now["run"] as Dictionary).get("banked_pay", -1))
			progress.zs += maxi(0, int(now.get("pay", 0)) - maxi(0, banked))
			progress.kills += maxi(0, int((now["run"] as Dictionary).get("kills", 0)) - (int((now["run"] as Dictionary).get("banked_kills", 0)) if banked >= 0 else 0))
			progress.save()
			Keep.drop()
		open("heroes" if progress.runs > 0 or progress.told.has("lesson") else "lesson"))
	Kit.push(v)


func _page_quit_sure() -> void:
	var v: VBoxContainer = _frame()
	Kit.push(v)
	Kit.shout(v, "Quit the game?", 42).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var h: HBoxContainer = Kit.row(v, 14)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	_first = Kit.button(h, "Go back", go_back)
	Kit.button(h, "Quit", func() -> void: get_tree().quit())
	Kit.push(v)


func redeal_now() -> void:
	_redeal(false)


func _title_goal() -> String:
	if progress.runs == 0:
		return ""
	var g: Array = progress.goal_line(progress.pinned) if not progress.pinned.is_empty() else []
	if not g.is_empty():
		return "Next: %s, %s / %s" % [g[0], Kit.many(g[1]), Kit.many(g[2])]
	for d: Dictionary in Wheel.heroes():
		if not progress.heroes.has(d["id"]) and Edition.has_hero(d["id"]):
			return "%d more Zs and %s wakes up" % [int(d["cost"]) - progress.zs, d["name"]] if progress.zs < int(d["cost"]) else "You have enough Zs to wake %s" % d["name"]
	return ""


func copy_report() -> void:
	Blackbox.copy(co != null)
	_whisper("Copied. Paste it in a message to us")


func _page_lesson() -> void:
	var v: VBoxContainer = _frame(Vector2(120, 60))
	Kit.push(v)
	Kit.shout(v, "First night awake?", 46).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var l: Label = Kit.wrap(v, "Dennis can show you how to run, slide, fight and open things. It takes a few minutes, and you cannot lose.", 23)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	Kit.push(v).custom_minimum_size.y = 20
	var low: HBoxContainer = Kit.row(v, 14)
	low.alignment = BoxContainer.ALIGNMENT_CENTER
	var soft: HBoxContainer = Kit.row(v, 0)
	soft.alignment = BoxContainer.ALIGNMENT_CENTER
	_switches(soft, 2, [["Softer lights and flashes", "calm"]])
	var still: = CheckButton.new()
	still.text = "Calm camera"
	still.add_theme_font_size_override("font_size", 21)
	still.button_pressed = float(Options.values.get("motion", 1.0)) <= 0.3 and not bool(Options.values.get("bossturn", true))
	still.toggled.connect(func(on: bool) -> void:
		Sfx.play("click", 1.0, -6.0)
		Options.values["motion"] = 0.3 if on else 1.0
		Options.values["bossturn"] = not on
		_change("shake", 0.3 if on else 1.0))
	soft.add_child(still)
	var eyes: HBoxContainer = Kit.row(v, 0)
	eyes.alignment = BoxContainer.ALIGNMENT_CENTER
	_choices(eyes, [["Colour-blind help", Options.CVD_NAMES, "cvd"]])
	Kit.text(v, "Bigger words and a slower game are in Settings.", 19, Kit.SOFT).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_first = Kit.button(low, "Show me how", func() -> void: learn.emit(), true)
	Kit.button(low, "I know how this works", func() -> void:
		progress.told["lesson"] = true
		progress.save()
		open("heroes")).size_flags_vertical = SIZE_SHRINK_CENTER
	Kit.push(v)




func _page_heroes() -> void:
	var v: VBoxContainer = _frame()
	_head(v, "Who can't sleep?", true)
	if not Edition.has_hero(progress.hero) or not progress.heroes.has(progress.hero):
		progress.hero = "goose"
	if _look.is_empty():
		_look = progress.hero
	var p: PanelContainer = Kit.panel(v, Kit.RIM, Vector2(18, 14))
	p.size_flags_horizontal = SIZE_SHRINK_BEGIN
	p.custom_minimum_size = Vector2(FACTS, 424)
	var opts: HBoxContainer = _night_options(v)
	Kit.push(v)
	var wheel: Wheel = _wheel(v)
	var bottom: HBoxContainer = Kit.row(v, 14)
	Kit.button(bottom, "Back", go_back).size_flags_vertical = SIZE_SHRINK_CENTER
	var more: Button = Kit.button(bottom, "Night options", func() -> void: pass)
	more.size_flags_vertical = SIZE_SHRINK_CENTER
	more.pressed.connect(func() -> void:
		_opts_open = not _opts_open
		opts.visible = _opts_open)
	progress.level = clampi(progress.level, 0, progress.levels() - 1)
	var lv: = VBoxContainer.new()
	lv.add_theme_constant_override("separation", 0)
	lv.custom_minimum_size = Vector2(420, 62)
	lv.alignment = BoxContainer.ALIGNMENT_CENTER
	lv.size_flags_vertical = SIZE_SHRINK_CENTER
	var a: Label = Kit.text(lv, "", 23, Kit.GOLD, Kit.bold)
	var b: Label = Kit.wrap(lv, "", 16, Kit.SOFT)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size.y = 42
	b.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	var turn: Callable = func(by: int) -> void:
		progress.level = posmod(progress.level + by, progress.levels())
		var l: Dictionary = Nights.level(progress.level)
		a.text = l["name"]
		a.add_theme_color_override("font_color", [Color("8fe6a0"), Kit.GOLD, Color("ff7a7a"), NightPages.LADDER][mini(progress.level, 3)])
		b.text = l["what"] + _level_more(progress.level)
	var nl: Label = Kit.wrap(lv, NIGHT_LENGTH, 16, Kit.SOFT)
	nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nl.custom_minimum_size.x = 420
	Kit.button(bottom, "<", turn.bind(-1)).size_flags_vertical = SIZE_SHRINK_CENTER
	bottom.add_child(lv)
	Kit.button(bottom, ">", turn.bind(1)).size_flags_vertical = SIZE_SHRINK_CENTER
	turn.call(0)
	Kit.push(bottom).size_flags_vertical = SIZE_FILL
	var go: Button = _wake_button(bottom, wheel, func() -> void:
		progress.save()
		play.emit(progress.hero, progress.level))
	var tell: Callable = func(id: String) -> void:
		_look = id
		if progress.heroes.has(id) and Edition.has_hero(id):
			progress.hero = id
		_facts(p, id)
		_wake_words(go, "Wake up")
		show_hero.emit(id)
	wheel.turned.connect(tell)
	tell.call(_look)
	_first = wheel


var _opts_open: bool = false
const NIGHT_LENGTH: String = "A full night is about 20 minutes. You can stop at any time and go on another day."


func _level_more(i: int) -> String:
	if Edition.demo():
		return ""
	if i == 1 and progress.levels() <= 2:
		return " Beat the Crumpled Dunes boss to open Night Terror."
	if i == 2 and progress.levels() <= 3 and not str(Nights.level(2)["what"]).contains("Sleepless"):
		return " Beat the Moon here to open the Sleepless ladder."
	return ""


func _night_options(v: Node) -> HBoxContainer:
	var h: HBoxContainer = Kit.row(v, 12)
	h.visible = _opts_open
	var seed_box: LineEdit = LineEdit.new()
	seed_box.placeholder_text = "Seed (leave empty for a new one)"
	seed_box.max_length = 7
	seed_box.custom_minimum_size.x = 330
	seed_box.text = str(typed_seed) if typed_seed > 0 else ""
	seed_box.text_changed.connect(func(t: String) -> void:
		var digits: String = ""
		for ch: String in t:
			if ch >= "0" and ch <= "9":
				digits += ch
		if digits != t:
			seed_box.text = digits
			seed_box.caret_column = digits.length()
		typed_seed = clampi(int(digits), 0, 9999999) if not digits.is_empty() else 0)
	seed_box.focus_entered.connect(func() -> void:
		if LocalInput.on_pad and SteamLink.ready_ok and SteamLink.steam.has_method("showFloatingGamepadTextInput"):
			var r: Rect2 = seed_box.get_global_rect()
			SteamLink.steam.showFloatingGamepadTextInput(2, int(r.position.x), int(r.position.y), int(r.size.x), int(r.size.y)))
	h.add_child(seed_box)
	Kit.text(h, "The same seed gives the same places and wishes", 15, Kit.SOFT).size_flags_vertical = SIZE_SHRINK_CENTER
	if not progress.met_twists.is_empty() and not Edition.demo():
		var ladder: bool = progress.level >= Db.LEVELS.size()
		var rb: Button = Kit.button(h, "Rules are off on the Sleepless ladder" if ladder else "Bedtime rules (%d)" % progress.rules().size(), func() -> void: open("rules"))
		rb.disabled = ladder
		rb.size_flags_vertical = SIZE_SHRINK_CENTER
	return h


func _page_rules() -> void:
	var v: VBoxContainer = _frame()
	_head(v, "Bedtime rules")
	Kit.wrap(v, "Rules from dreams you have had. Turn on up to three for your own nights. Hard rules pay 15% more Zs, easy ones 15% less, and dares still count.", 18, Kit.SOFT)
	var list: VBoxContainer = _scroll(v)
	var on: PackedStringArray = progress.rules()
	for t: Dictionary in Nights.TWISTS:
		if not progress.met_twists.has(t["id"]):
			continue
		var id: String = t["id"]
		var lit: bool = on.has(id)
		var b: Button = Kit.button(list, "", func() -> void:
			var now: PackedStringArray = progress.rules()
			if now.has(id):
				now.remove_at(now.find(id))
			elif now.size() < 3:
				now.append(id)
			else:
				Sfx.play("no")
				return
			progress.rules_on = now
			progress.save()
			Sfx.play("click", 1.1, -4.0)
			open("rules"))
		b.custom_minimum_size = Vector2(760, 64)
		b.size_flags_horizontal = SIZE_SHRINK_BEGIN
		var r: HBoxContainer = Kit.row(b, 12)
		r.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 8)
		r.mouse_filter = MOUSE_FILTER_IGNORE
		Kit.icon(r, t["pic"], 44)
		var c: VBoxContainer = Kit.col(r, 0)
		c.mouse_filter = MOUSE_FILTER_IGNORE
		var top: HBoxContainer = Kit.row(c, 14)
		top.mouse_filter = MOUSE_FILTER_IGNORE
		Kit.text(top, ("On:  " if lit else "Off:  ") + str(t["name"]), 20, Kit.TEAL if lit else Kit.PAPER, Kit.bold)
		var k_: String = "+15% Zs" if Run.HARD_RULES.has(id) else "-15% Zs" if Run.SOFT_RULES.has(id) else ""
		if not k_.is_empty():
			Kit.text(top, k_, 16, Kit.GOLD if Run.HARD_RULES.has(id) else Kit.SOFT).size_flags_vertical = SIZE_SHRINK_CENTER
		Kit.text(c, t["what"], 16, Kit.SOFT)
		if _first == null:
			_first = b
	var low: HBoxContainer = Kit.row(v, 14)
	var back: Button = Kit.button(low, "Back", go_back)
	Kit.text(low, "%d of 3 on" % on.size(), 18, Kit.SOFT).size_flags_vertical = SIZE_SHRINK_CENTER
	if _first == null:
		_first = back


func _page_credits() -> void:
	var v: VBoxContainer = _frame()
	_head(v, "Credits")
	var list: VBoxContainer = _scroll(v)
	Kit.text(list, "Who Woke the Moon?", 26, Kit.GOLD, Kit.bold)
	Kit.wrap(list, "Made by Josh.", 19)
	Kit.text(list, "Made with Godot Engine", 22, Kit.PAPER, Kit.bold)
	Kit.wrap(list, Engine.get_license_text(), 14, Kit.SOFT)
	Kit.text(list, "Parts of Godot Engine", 20, Kit.PAPER, Kit.bold)
	for info: Dictionary in Engine.get_copyright_info():
		var who: PackedStringArray = []
		for part: Dictionary in info.get("parts", []):
			for line: String in part.get("copyright", []):
				who.append(line)
		Kit.wrap(list, "%s: %s" % [info.get("name", ""), "; ".join(who.slice(0, 3))], 14, Kit.SOFT)
	Kit.text(list, "GodotSteam", 20, Kit.PAPER, Kit.bold)
	Kit.wrap(list, "GodotSteam is released under the MIT licence. Copyright (c) 2015-present GP Garcia, CoaguCo Industries and contributors.", 14, Kit.SOFT)
	_first = Kit.button(v, "Back", go_back)
	_first.size_flags_horizontal = SIZE_SHRINK_BEGIN


const FACTS: float = 690.0
const BRIEF: PackedStringArray = ["Five Minutes", "Dig Down", "Bucket Charge", "Roll Out", "Full Steam", "Blown Out"]
const BRIEF_: String = " (a few seconds at a time)"
var _look: String = ""


func _wheel(v: Node) -> Wheel:
	var h: HBoxContainer = Kit.row(v, 8)
	h.size_flags_horizontal = SIZE_SHRINK_BEGIN
	var w: = Wheel.new()
	Kit.button(h, "<", func() -> void: w.turn(-1)).size_flags_vertical = SIZE_SHRINK_CENTER
	h.add_child(w)
	Kit.button(h, ">", func() -> void: w.turn(1)).size_flags_vertical = SIZE_SHRINK_CENTER
	w.setup(progress, _look)
	return w



func _facts(p: PanelContainer, id: String) -> void:
	for n: Node in p.get_children():
		p.remove_child(n)
		n.queue_free()
	var d: Dictionary = Db.hero(id)
	p.add_theme_stylebox_override("panel", Kit.box(Kit.GLASS, d["color"], 2, 0, Vector2(18, 14)))
	var c: VBoxContainer = Kit.col(p, 3)
	Kit.shout(c, d["name"], 36, d["color"].lightened(0.25))
	Kit.wrap(c, d["what"], 19, Kit.SOFT)
	if id == "knight" and progress.runs < 3:
		Kit.text(c, "Hard to knock down: a good first hero", 18, Color("8fe6a0"))
	var w: Dictionary = Db.weapon(d["weapon"])
	_fact(c, w["id"], w["name"], w["what"])
	_fact(c, "s_" + id, d["skill"] + "  (" + LocalInput.name_of("skill") + ")", d["skill_what"] + (BRIEF_ if d["skill"] in BRIEF else ""))
	_fact(c, "t_" + id, d["skill2"] + "  (" + LocalInput.name_of("skill2") + ")", d["skill2_what"] + (BRIEF_ if d["skill2"] in BRIEF else ""))
	_fact(c, "star", "Twice as good with", "Items marked " + kinds_of(Db.LIKES[d["id"]]))
	_fact(c, "star", "Born with it", str(d["perk"]).format({"fire": LocalInput.name_of("fire")}))
	if d.has("dare") and not progress.heroes.has(id) and Edition.has_hero(id):
		Kit.wrap(c, "Or do a dare: %s" % Db.DARES[d["dare"]][1].to_lower(), 16, Kit.SOFT)
	var low: HBoxContainer = Kit.row(c, 6)
	var got: Dictionary = progress.marks.get(id, {})
	for mk: Array in Progress.MARKS:
		var pic: TextureRect = Kit.icon(low, "zed", 26)
		pic.modulate = Kit.GOLD if got.has(mk[0]) else Color(0.25, 0.22, 0.42)
		pic.tooltip_text = mk[1] + (" (done)" if got.has(mk[0]) else "")
		pic.mouse_filter = MOUSE_FILTER_PASS
	Kit.text(low, "%d of %d moon marks" % [got.size(), Progress.MARKS.size()], 15, Kit.SOFT).size_flags_vertical = SIZE_SHRINK_CENTER
	var names: HBoxContainer = Kit.row(c, 0)
	for k: int in Progress.MARKS.size():
		if k > 0:
			Kit.text(names, " \u00B7 ", 14, Kit.SOFT)
		Kit.text(names, Progress.MARK_NAMES[k], 14, Kit.GOLD if got.has(Progress.MARKS[k][0]) else Kit.SOFT).tooltip_text = Progress.MARKS[k][1]
	if progress.heroes.has(id) and (Stars.opened(3, progress.perks) or progress.dares.has("BOSS_4") or not (progress.tints.get(id, {}) as Dictionary).is_empty()):
		_tint_row(c, id)


var _tint_sure: String = ""


func _tint_row(c: Node, id: String) -> void:
	var row: HBoxContainer = Kit.row(c, 6)
	var on: String = str(progress.wear.get(id, ""))
	var say: Label = Kit.text(row, "Night-light: " + (Db.tint(on).get("name", "Plain") if not on.is_empty() else "Plain"), 15, Kit.SOFT)
	say.size_flags_vertical = SIZE_SHRINK_CENTER
	var mine: Dictionary = progress.tints.get(id, {})
	for t: Dictionary in [{"id": "", "name": "Plain", "color": Color.WHITE, "cost": 0}] + Db.TINTS:
		var tid: String = t["id"]
		var owned: bool = tid.is_empty() or mine.has(tid)
		var b: = Button.new()
		b.custom_minimum_size = Vector2(34, 30)
		b.focus_mode = FOCUS_ALL
		b.tooltip_text = t["name"] if owned else "%s, %s Zs" % [t["name"], Kit.many(t["cost"])]
		for st: String in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(st, Kit.box(Color(t["color"], 1.0 if owned else 0.35), Kit.GOLD if tid == on or st == "focus" else Kit.RIM, 3 if tid == on or st == "focus" else 1, 0, Vector2(4, 4)))
		row.add_child(b)
		b.pressed.connect(func() -> void:
			if tid.is_empty():
				progress.wear.erase(id)
				progress.save()
			elif not owned and _tint_sure != tid:
				_tint_sure = tid
				say.text = "%s for %s Zs. Press again" % [t["name"], Kit.many(t["cost"])] if progress.zs >= int(t["cost"]) else "%s costs %s Zs" % [t["name"], Kit.many(t["cost"])]
				return
			elif not progress.buy_tint(id, tid):
				Sfx.play("no")
				return
			_tint_sure = ""
			Sfx.play("evolve", 1.3, -6.0)
			if _zs != null and is_instance_valid(_zs):
				_zs.text = str(progress.zs)
			show_hero.emit(id)
			var p: Node = c.get_parent()
			if p is PanelContainer:
				_facts.call_deferred(p, id))
	row.move_child(say, -1)



var _wake_b: Button


func _wake_button(row: Node, wheel: Wheel, start: Callable) -> Button:
	var b: Button = Kit.button(row, "", func() -> void:
		if progress.heroes.has(_look):
			start.call()
		elif Edition.has_hero(_look) and progress.buy_hero(_look):
			Sfx.play("evolve", 1.0, -4.0)
			if _zs != null and is_instance_valid(_zs):
				_zs.text = str(progress.zs)
			wheel.fresh()
			wheel.turned.emit(_look)
		elif Edition.has_hero(_look):
			progress.pinned = "" if progress.pinned == "hero:" + _look else "hero:" + _look
			progress.save()
			Sfx.play("click", 1.1, -4.0)
			if _wake_b != null and is_instance_valid(_wake_b):
				_wake_words(_wake_b, "Wake up")
		else:
			Sfx.play("no"), true)
	b.custom_minimum_size.x = 370
	b.size_flags_vertical = SIZE_SHRINK_CENTER
	_wake_b = b
	b.add_theme_stylebox_override("disabled", Kit.box(Color("5a5078"), Kit.RIM, 3, 7, Vector2(26, 10), 0.12))
	return b


func _wake_words(b: Button, start: String) -> void:
	var d: Dictionary = Db.hero(_look)
	var mine: bool = progress.heroes.has(_look)
	var short: bool = progress.zs < int(d["cost"])
	var saving: bool = progress.pinned == "hero:" + _look
	b.text = start if mine else "In the full game" if not Edition.has_hero(_look) else "Wake %s for %d Zs" % [d["name"], d["cost"]] if not short else "Saving for %s: %d of %d" % [d["name"], progress.zs, d["cost"]] if saving else "Save for %s" % d["name"]
	b.add_theme_font_size_override("font_size", 36 if mine else 27 if not short else 24)
	b.disabled = not mine and not Edition.has_hero(_look)


func _fact(c: Node, pic: String, name_: String, what: String) -> void:
	var h: HBoxContainer = Kit.row(c, 12)
	Kit.icon(h, pic, 50)
	var v: VBoxContainer = Kit.col(h, 0)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.size_flags_vertical = SIZE_SHRINK_CENTER
	Kit.text(v, name_, 20, Kit.GOLD, Kit.bold)
	Kit.wrap(v, what, 17)




func _page_friends() -> void:
	var v: VBoxContainer = _frame()
	_head(v, "Play with friends")
	Kit.push(v)
	var p: PanelContainer = Kit.panel(v)
	p.size_flags_horizontal = SIZE_SHRINK_BEGIN
	p.custom_minimum_size.x = 545
	var c: VBoxContainer = Kit.col(p, 8)
	Kit.wrap(c, "Up to four sleepers in one dream. You share the stars and level up together. When somebody nods off, stand next to them to wake them.", 20, Kit.SOFT)
	if SteamLink.ready_ok:
		_first = Kit.button(c, "Invite Steam friends", func() -> void: play_together.emit("steam"), true)
		Kit.text(c, "Friends can also join you from their Steam friends list.", 17, Kit.SOFT)
	else:
		Kit.text(c, "Start the game through Steam to invite friends there.", 17, Kit.SOFT)
		var n: LineEdit = _field(c, "Your name", "name", "Sleeper")
		n.max_length = 16
	var net: Button = Kit.button(c, "Host on this network", func() -> void: play_together.emit("network"))
	if _first == null:
		_first = net
	var where: LineEdit = _field(c, "Join an address", "address", "192.168.0.10")
	var go: Callable = func() -> void:
		if where.text.strip_edges().is_empty():
			link.status = "Type in the address your friend sees on their screen"
			Sfx.play("no", 1.0, -4.0)
			where.grab_focus()
		else:
			play_together.emit(where.text)
	where.text_submitted.connect(func(_w: String) -> void: go.call())
	Kit.button(where.get_parent(), "Join", go)
	_status = Kit.text(v, "", 20, Kit.GOLD)
	Kit.push(v)
	Kit.button(v, "Back", go_back).size_flags_horizontal = SIZE_SHRINK_BEGIN


func _field(c: Node, words: String, key: String, hint: String) -> LineEdit:
	var h: HBoxContainer = Kit.row(c, 10)
	Kit.text(h, words, 19).custom_minimum_size.x = 140
	var e: = LineEdit.new()
	e.text = Options.get_value(key)
	e.placeholder_text = hint
	e.max_length = 60
	e.size_flags_horizontal = SIZE_EXPAND_FILL
	e.add_theme_stylebox_override("normal", Kit.box(Color("2c3060"), Color("6a72b0"), 2, 4, Vector2(10, 6)))
	e.add_theme_stylebox_override("focus", Kit.box(Color("2c3060"), Kit.GOLD, 2, 4, Vector2(10, 6)))
	e.text_changed.connect(func(w: String) -> void: Options.set_value(key, w))
	h.add_child(e)
	return e



func fit() -> void:
	if _root == null:
		return
	if _root.size != _fitted:
		_fitted = _root.size
		_fresh = 8
	_fresh = maxi(0, _fresh - 1)
	for m: Node in _root.get_children():
		if m is MarginContainer:
			var need: Vector2 = (m as Control).get_combined_minimum_size()
			var k: float = clampf(minf(_root.size.x / maxf(need.x, 1.0), _root.size.y / maxf(need.y, 1.0)), 0.4, 1.0)
			if _fresh == 0 and k > (m as Control).scale.x - 0.002:
				k = (m as Control).scale.x
			(m as Control).scale = Vector2.ONE * k
			(m as Control).position = Vector2.ZERO
			(m as Control).size = _root.size / k


func _process(_delta: float) -> void:
	fit()
	if link != null and page in ["friends", "party"] and is_instance_valid(_status):
		_status.text = link.status
	if page == "cards":
		_count_down()



func _page_party() -> void:
	var v: VBoxContainer = _frame()
	_head(v, "Who can't sleep?", true)
	var row: VBoxContainer = Kit.col(v, 7)
	row.size_flags_horizontal = SIZE_SHRINK_BEGIN
	for k: int in Link.MOST:
		var id: int = 0
		for i: int in co.players:
			if co.players[i]["slot"] == k:
				id = i
		var p: PanelContainer = Kit.panel(row, Coop.COLORS[k] if id != 0 else Color(1, 1, 1, 0.12), Vector2(12, 6))
		p.custom_minimum_size = Vector2(470, 66)
		var h: HBoxContainer = Kit.row(p, 12)
		if id == 0:
			Kit.text(h, "An empty pillow", 20, Color(Kit.SOFT, 0.6)).size_flags_vertical = SIZE_SHRINK_CENTER
			continue
		var who: Dictionary = co.players[id]
		Kit.icon(h, who["hero"], 50)
		var c: VBoxContainer = Kit.col(h, 0)
		c.size_flags_horizontal = SIZE_EXPAND_FILL
		c.size_flags_vertical = SIZE_SHRINK_CENTER
		Kit.text(c, str(who["name"]) + (" (you)" if id == co.me else ""), 22, Coop.COLORS[k].lightened(0.25), Kit.bold)
		Kit.text(c, Db.hero(who["hero"])["name"] + (", dreaming already" if who["in"] else ""), 17, Kit.SOFT)
	Kit.push(v)
	_status = Kit.text(v, "", 18, Kit.GOLD)
	if _look.is_empty():
		_look = progress.hero
	var line: Label = Kit.text(v, "", 19, Kit.PAPER)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.size_flags_horizontal = SIZE_SHRINK_BEGIN
	line.custom_minimum_size = Vector2(760, 62)
	var wheel: Wheel = _wheel(v)
	var wake: Button = _wake_button(wheel.get_parent(), wheel, func() -> void: pass)
	var tell: Callable = func(id: String) -> void:
		_look = id
		var d: Dictionary = Db.hero(id)
		line.text = "%s. %s\n%s: %s" % [d["name"], d["what"], Db.weapon(d["weapon"])["name"], Db.weapon(d["weapon"])["what"]]
		_wake_words(wake, "")
		wake.modulate.a = 0.0 if progress.heroes.has(id) else 1.0
		wake.focus_mode = FOCUS_NONE if progress.heroes.has(id) else FOCUS_ALL
		wake.mouse_filter = MOUSE_FILTER_IGNORE if progress.heroes.has(id) else MOUSE_FILTER_STOP
		if progress.heroes.has(id) and Edition.has_hero(id) and id != co.players[co.me]["hero"]:
			progress.hero = id
			progress.save()
			co.pick_hero.call_deferred(id)
		show_hero.emit(id)
	wheel.turned.connect(tell)
	tell.call(_look)
	var low: HBoxContainer = Kit.row(v, 14)
	Kit.button(low, "Leave", go_back).size_flags_vertical = SIZE_SHRINK_CENTER
	if co.host:
		Kit.button(low, "<", _harder.bind(-1)).size_flags_vertical = SIZE_SHRINK_CENTER
	var a: Label = Kit.text(low, Db.LEVELS[co.level]["name"], 23, [Color("8fe6a0"), Kit.GOLD, Color("ff7a7a")][co.level], Kit.bold)
	a.custom_minimum_size.x = 170
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	a.size_flags_vertical = SIZE_SHRINK_CENTER
	if co.host:
		Kit.button(low, ">", _harder.bind(1)).size_flags_vertical = SIZE_SHRINK_CENTER
	Kit.push(low).size_flags_vertical = SIZE_FILL
	if co.host:
		if link.lobby != 0:
			Kit.button(low, "Invite friends", link.invite).size_flags_vertical = SIZE_SHRINK_CENTER
		_first = Kit.button(low, "Wake up", func() -> void: party_start.emit(), true)
	elif co.players.has(1) and co.players[1]["in"]:
		_first = Kit.button(low, "Join the dream", func() -> void: rejoin.emit(), true)
	else:
		Kit.text(low, "The host starts the night", 20, Kit.SOFT).size_flags_vertical = SIZE_SHRINK_CENTER
		_first = wheel


func _harder(by: int) -> void:
	progress.level = posmod(co.level + by, Edition.DEMO_LEVELS if Edition.demo() else Db.LEVELS.size())
	co.set_level(progress.level)
	open("party")




func _page_shop() -> void:
	var sky: = SkyTree.new(progress)
	_root.add_child(sky)
	sky.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var v: VBoxContainer = _frame(Vector2(42, 12))
	v.mouse_filter = MOUSE_FILTER_IGNORE
	_head(v, "The Night Sky", true)
	Kit.push(v).mouse_filter = MOUSE_FILTER_IGNORE
	var back: Button = Kit.button(v, "Back", go_back)
	back.size_flags_horizontal = SIZE_SHRINK_BEGIN
	back.custom_minimum_size.x = 150
	sky.spent.connect(func() -> void: _zs.text = str(progress.zs))
	_first = sky.first
	if progress.back > 0:
		sky.tell("This is new. All %d Zs you spent before are back in your pocket" % progress.back)
		progress.back = 0




var dare_tab: int = 0


func _page_dares() -> void:
	var v: VBoxContainer = _frame()
	_head(v, "Dares")
	var secret: int = Db.SECRET_DARES.keys().filter(func(id: String) -> bool: return not progress.dares.has(id)).size()
	var all: int = Db.DARES.size()
	Kit.text(v, "%d of %d done (%d%%)%s. Some of them put new things in the chests and on the cards, or wake a hero." % [progress.dares.size(), all, roundi(100.0 * progress.dares.size() / all), ", %d still secret" % secret if secret > 0 else ""], 18, Kit.SOFT)
	var tabs: HBoxContainer = Kit.row(v, 8)
	for k: int in Db.DARE_KINDS.size():
		var t: Button = Kit.button(tabs, Db.DARE_KINDS[k], func() -> void:
			dare_tab = k
			open("dares"))
		t.add_theme_font_size_override("font_size", 18)
		if k == dare_tab:
			t.add_theme_stylebox_override("normal", Kit.box(Color(Kit.GOLD, 0.35), Kit.GOLD, 2, 0, Vector2(14, 6)))
	tab_keys(tabs, _dare_tab)
	var list: VBoxContainer = _scroll(v)
	var g: = GridContainer.new()
	g.columns = 2
	g.size_flags_horizontal = SIZE_EXPAND_FILL
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 8)
	list.add_child(g)
	var ids: Array = Db.DARES.keys().filter(func(id: String) -> bool: return dare_tab == 0 or dare_tab == 4 and Db.SECRET_DARES.has(id) or dare_tab != 4 and Db.dare_kind(id) == dare_tab)
	var rank: Callable = func(id: String) -> float:
		if id == progress.pinned:
			return 10.0
		if progress.dares.has(id):
			return -1.0
		var m: Vector2 = progress.meter(id)
		return 1.0 + m.x / m.y if m.y > 0.0 else 0.5 if not Db.SECRET_DARES.has(id) else 0.0
	ids.sort_custom(func(x: String, y: String) -> bool: return float(rank.call(x)) > float(rank.call(y)))
	var top: Control = null
	for id: String in ids:
		var on: bool = progress.dares.has(id)
		var hid: bool = not on and Db.SECRET_DARES.has(id)
		var pin: bool = progress.pinned == id
		var p: PanelContainer = Kit.panel(g, Kit.TEAL if pin else Kit.GOLD if on else Color(1, 1, 1, 0.12), Vector2(14, 8))
		p.size_flags_horizontal = SIZE_EXPAND_FILL
		p.focus_mode = FOCUS_ALL
		p.mouse_filter = MOUSE_FILTER_PASS
		p.custom_minimum_size.x = 540
		_focus_frame(p)
		if on:
			p.modulate = Color(1, 1, 1, 0.72)
		if top == null:
			top = p
		var h: HBoxContainer = Kit.row(p, 12)
		var prize: String = Progress.opens(id, "id") if not hid else ""
		Kit.icon(h, prize if not prize.is_empty() else "star" if on else "shrine", 52).modulate = Color.WHITE if on else Color(0.18, 0.16, 0.3) if hid else Color(0.3, 0.27, 0.46)
		var c: VBoxContainer = Kit.col(h, 0)
		c.size_flags_horizontal = SIZE_EXPAND_FILL
		var name_row: HBoxContainer = Kit.row(c, 8)
		Kit.text(name_row, "???" if hid else Db.DARES[id][0], 21, Kit.GOLD if on else Kit.PAPER, Kit.bold)
		if pin:
			Kit.icon(name_row, "wishstar", 24)
		var gives: String = Progress.opens(id)
		Kit.wrap(c, Db.SECRET_DARES[id] if hid else Db.DARES[id][1] + (". Opens %s" % gives if not gives.is_empty() else ""), 17, Kit.SOFT)
		var m: Vector2 = progress.meter(id) if not on and not hid else Vector2.ZERO
		if m.y > 0.0:
			var r: HBoxContainer = Kit.row(c, 8)
			var bar: = ProgressBar.new()
			bar.show_percentage = false
			bar.max_value = m.y
			bar.value = m.x
			bar.size_flags_horizontal = SIZE_EXPAND_FILL
			bar.size_flags_vertical = SIZE_SHRINK_CENTER
			bar.custom_minimum_size.y = 10
			bar.add_theme_stylebox_override("background", Kit.box(Color(1, 1, 1, 0.08), Color(0, 0, 0, 0), 0, 3, Vector2.ZERO))
			bar.add_theme_stylebox_override("fill", Kit.box(Kit.TEAL, Color(0, 0, 0, 0), 0, 3, Vector2.ZERO))
			r.add_child(bar)
			Kit.text(r, "%s / %s" % [Kit.many(m.x), Kit.many(m.y)], 16, Kit.TEAL)
		if not on:
			p.gui_input.connect(func(e: InputEvent) -> void:
				if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT or e.is_action_pressed("ui_accept"):
					progress.pinned = "" if progress.pinned == id else id
					progress.save()
					Sfx.play("click", 1.2 if progress.pinned == id else 0.9, -4.0)
					open("dares"))
	Kit.text(v, "Press a dare to follow it during the night. Press it again to stop.", 16, Kit.SOFT)
	_first = Kit.button(v, "Back", go_back)
	_first.size_flags_horizontal = SIZE_SHRINK_BEGIN
	if top != null and LocalInput.on_pad:
		_first = top


func tab_keys(row: HBoxContainer, go: Callable) -> void:
	for k: int in 2:
		var b: Button = Kit.button(row, ["<", ">"][k], go.bind(-1 if k == 0 else 1))
		b.focus_mode = FOCUS_NONE
		b.tooltip_text = "Q or LB" if k == 0 else "E or RB"
		var sc: = Shortcut.new()
		var key: = InputEventKey.new()
		key.physical_keycode = KEY_Q if k == 0 else KEY_E
		var pad: = InputEventJoypadButton.new()
		pad.button_index = JOY_BUTTON_LEFT_SHOULDER if k == 0 else JOY_BUTTON_RIGHT_SHOULDER
		pad.pressed = true
		sc.events = [key, pad]
		b.shortcut = sc
		b.shortcut_feedback = false
		if k == 0:
			row.move_child(b, 0)


func _dare_tab(by: int) -> void:
	dare_tab = posmod(dare_tab + by, Db.DARE_KINDS.size())
	open("dares")




func _page_book() -> void:
	var v: VBoxContainer = _frame()
	_head(v, "Synergies")
	Kit.text(v, "%d of %d found. Some things do more together. Three of a kind turn you into something." % [progress.found.size(), Db.PAIRS.size() + Db.SETS.size()], 18, Kit.SOFT)
	var list: VBoxContainer = _scroll(v)
	var g: = GridContainer.new()
	g.columns = 2
	g.size_flags_horizontal = SIZE_EXPAND_FILL
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 8)
	list.add_child(g)
	for k: String in Db.SETS:
		var d: Dictionary = Db.SETS[k]
		_pair(g, progress.found.has(k), (d["of"] as Array).slice(0, 3), d["name"], d["what"], "Three things like these turn you into something")
	for p: Dictionary in Db.PAIRS:
		_pair(g, progress.found.has(p["id"]), [p["a"], p["b"]], p["name"], p["what"], "%s and something else" % Db.named(p["a"]))
	_first = Kit.button(v, "Back", go_back)
	_first.size_flags_horizontal = SIZE_SHRINK_BEGIN





const PLACES: Dictionary = {"downs": Vector2i(0, 0), "toybox": Vector2i(1, 0), "dunes": Vector2i(1, 1), "bath": Vector2i(1, 2), "garden": Vector2i(1, 3), "kitchen": Vector2i(2, 0), "bog": Vector2i(2, 1), "attic": Vector2i(2, 2), "funfair": Vector2i(2, 3),
	"far": Vector2i(3, 0), "under": Vector2i(3, 2), "cloud": Vector2i(4, 0), "drawer": Vector2i(4, 1), "globe": Vector2i(4, 2), "library": Vector2i(4, 3), "laundry": Vector2i(3, -1), "day": Vector2i(5, 0), "school": Vector2i(5, 1), "fishbowl": Vector2i(3, 1), "board": Vector2i(5, 2), "over": Vector2i(0, -1)}
const IN_COLUMN: PackedInt32Array = [1, 4, 4, 2, 4, 3]
const COLUMN: float = 204.0
const ROW: float = 114.0
const HALF: float = 37.0


func _page_map() -> void:
	var v: VBoxContainer = _frame(Vector2(56, 24))
	_head(v, "Dream map")
	var c: Control = _map(v)
	var p: PanelContainer = Kit.panel(v)
	p.size_flags_vertical = SIZE_EXPAND_FILL
	var about: HBoxContainer = Kit.row(p, 14)
	for id: String in PLACES:
		var b: = Button.new()
		b.flat = true
		b.focus_mode = FOCUS_ALL
		for st: String in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		c.add_child(b)
		b.position = _spot(id) - Vector2(HALF, HALF)
		b.size = Vector2(HALF, HALF) * 2.0
		b.mouse_entered.connect(b.grab_focus)
		b.focus_entered.connect(_about.bind(about, id))
		if id == (run.here()["id"] if run != null else "downs"):
			_first = b
	Kit.button(v, "Back", go_back).size_flags_horizontal = SIZE_SHRINK_BEGIN


func _map(v: Node, k: float = 1.0) -> Control:
	var c: = Control.new()
	c.custom_minimum_size = Vector2(1140, 462) * k
	c.size_flags_horizontal = SIZE_SHRINK_CENTER
	c.mouse_filter = MOUSE_FILTER_IGNORE
	c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	c.draw.connect(func() -> void:
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2(k, k))
		_draw_map(c))
	v.add_child(c)
	return c


func _knows(id: String) -> bool:
	return not Db.STAGES[Db.stage_at(id)].has("how") or progress.ways.has(id) or run != null and run.trail.has(id)



func _about(h: Node, id: String) -> void:
	for n: Node in h.get_children():
		h.remove_child(n)
		n.queue_free()
	var s: Dictionary = Db.STAGES[Db.stage_at(id)]
	var open_: bool = _knows(id)
	for k: int in s["bosses"]:
		if open_:
			var t: TextureRect = Kit.icon(h, Db.FOES[k]["id"], 52)
			t.modulate = Color.WHITE if progress.slain.has(Db.FOES[k]["id"]) else Color(0.08, 0.05, 0.18)
	var v: VBoxContainer = Kit.col(h, 0)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	if not open_:
		Kit.text(v, "???", 21, Kit.PAPER)
		Kit.text(v, "They say somebody lives over the moon. You would have to climb very high, and jump." if id == "over" else "Nobody will tell you the way. They say it opens for those who make deals." if s.has("secret") else "To open it: %s%s" % [str(s["how"]).left(1).to_lower(), str(s["how"]).substr(1)], 18, Kit.TEAL)
		return
	Kit.text(v, "%s.  %s" % [s["name"], s["line"]], 21, Kit.GOLD)
	var who: PackedStringArray = []
	for k: int in s["bosses"]:
		if progress.slain.has(Db.FOES[k]["id"]):
			who.append(Db.FOES[k]["name"])
	var left: int = (s["bosses"] as Array).size() - who.size()
	var words: String = "you have beaten %s" % " and ".join(who) if left == 0 else "nobody has seen who comes" if who.is_empty() and left == 1 else "one of %s, and nobody has seen them yet" % ["two", "three", "four", "five"][clampi(left - 2, 0, 3)] if who.is_empty() else "%s, or %s you have not met" % [", ".join(who), "one more" if left == 1 else "%d others" % left]
	Kit.text(v, "Under the gong: %s.%s" % [words, "  One page of the Storybook is still there." if not progress.pages.has(id) else ""], 18, Kit.SOFT)


func _spot(id: String) -> Vector2:
	var p: Vector2i = PLACES[id]
	return Vector2(56.0 + p.x * COLUMN, 208.0 + (p.y - (IN_COLUMN[p.x] - 1) * 0.5) * ROW + ({"under": 14.0, "over": -18.0}.get(id, 0.0) as float)).round()



func _road(c: Control, a: Vector2, b: Vector2, col: Color, wide: float) -> void:
	var x: float = roundf(a.x + COLUMN * 0.5)
	for l: Array in [[Vector2(a.x + HALF, a.y), Vector2(x, a.y)], [Vector2(x, a.y), Vector2(x, b.y)], [Vector2(x, b.y), Vector2(b.x - HALF, b.y)]]:
		c.draw_rect(Rect2(l[0], l[1] - l[0]).abs().grow(wide), col)



func _step(c: Control, a: Vector2, b: Vector2, lane: float, col: Color, pass_: int) -> void:
	var x: float = roundf(a.x + COLUMN * 0.5 + lane)
	var y0: float = a.y + lane * 0.5
	var y1: float = b.y + lane * 0.5
	var bits: Array = [[Vector2(a.x + HALF, y0), Vector2(x, y0)], [Vector2(x, y0), Vector2(x, y1)], [Vector2(x, y1), Vector2(b.x - HALF, y1)]]
	for l: Array in bits:
		c.draw_rect(Rect2(l[0], l[1] - l[0]).abs().grow(6.0 if pass_ == 0 else 3.0), Kit.INK if pass_ == 0 else col)
	if pass_ == 1:
		var tip: = Vector2(b.x - HALF - 3.0, y1)
		for k: int in 2:
			var g: float = 5.0 if k == 0 else 0.0
			c.draw_colored_polygon(PackedVector2Array([tip + Vector2(g * 0.6, 0), tip + Vector2(-17 - g, -12 - g), tip + Vector2(-17 - g, 12 + g)]), Kit.INK if k == 0 else col)



func _lane_of(trail: PackedStringArray, i: int) -> int:
	var k: int = 0
	for j: int in i:
		if PLACES[trail[j]].x == PLACES[trail[i]].x:
			k += 1
	return mini(k, 4)



func _step_color(i: int, many: int) -> Color:
	return Color("ff9a5a").lerp(Color("ffe45c"), float(i + 1) / maxf(1.0, many))


func _draw_map(c: Control) -> void:
	var trail: PackedStringArray = run.trail if run != null else PackedStringArray()
	for k: int in 2:
		for pass_: int in 2:
			for s: Dictionary in Db.STAGES:
				for n: String in s["next"]:
					if s["id"] != "under" and int(_knows(n) and _knows(s["id"])) == k:
						_road(c, _spot(s["id"]), _spot(n), Kit.INK if pass_ == 0 else Color("454472") if k == 0 else Color("d9d2ea") if trail.size() < 2 else Color("8d88b4"), 4.0 if pass_ == 0 else 1.0 if trail.size() > 1 else 2.0)
	var many: int = trail.size() - 1
	for pass_: int in 2:
		for i: int in many:
			var a: Vector2 = _spot(trail[i])
			var z: Vector2 = _spot(trail[i + 1])
			if trail[i + 1] == "under" or trail[i + 1] == trail[i]:
				continue
			if (Db.STAGES[Db.stage_at(trail[i])]["next"] as Array).has(trail[i + 1]) and z.x > a.x:
				_step(c, a, z, [0.0, 14.0, -14.0, 28.0, -28.0][_lane_of(trail, i)], _step_color(i, many), pass_)
				continue
			var by: Vector2 = (a + z) * 0.5 + (z - a).orthogonal().normalized() * 46.0
			var n: int = maxi(3, int(a.distance_to(z) / 17.0))
			for j: int in range(1, n):
				var p: Vector2 = a.lerp(by, float(j) / n).lerp(by.lerp(z, float(j) / n), float(j) / n).round()
				c.draw_rect(Rect2(p, Vector2.ZERO).grow(5.0 if pass_ == 0 else 3.0), Kit.INK if pass_ == 0 else _step_color(i, many))
	var down: Vector2 = _spot("far")
	for y: int in range(int(down.y + HALF) + 30, int(_spot("under").y - HALF), 10):
		c.draw_rect(Rect2(down.x - 2, y, 4, 5), Kit.GOLD if trail.has("under") else Color("8a5ad0"))
	for s: Dictionary in Db.STAGES:
		var id: String = s["id"]
		var at: Vector2 = _spot(id)
		var open_: bool = _knows(id)
		var won_: bool = progress.beaten.has(id)
		var here: bool = run != null and run.here()["id"] == id
		var r: = Rect2(at - Vector2(HALF, HALF), Vector2(HALF, HALF) * 2.0)
		var col: Color = (s["grass"][0] as Color).lerp(s["bloom"], 0.25)
		c.draw_style_box(Kit.box(col if open_ else Color("1c1a38"), Color.WHITE if here else Kit.GOLD if won_ else Kit.RIM if open_ else Color("6a3ab0") if s.has("secret") else Color("4a4870"), 3), r)
		if open_:
			var who: Array = s["bosses"]
			for k: int in who.size():
				var b: String = Db.FOES[who[k]]["id"]
				var q: Rect2 = r.grow(-8) if who.size() == 1 else Rect2(r.position + (Vector2(5, 5) if k == 0 else Vector2(28, 27)), Vector2(42, 42))
				c.draw_texture_rect(Kit.pic(b), q, false, Color.WHITE if progress.slain.has(b) else Color(0.08, 0.05, 0.18, 0.85))
		else:
			c.draw_string(Kit.fat, at + Vector2(- HALF, 18), "?", HORIZONTAL_ALIGNMENT_CENTER, HALF * 2.0, 50, Color("6a68a0") if not s.has("secret") else Color("a070f0"))
		if s.has("end") and won_:
			c.draw_texture_rect(Kit.pic("star"), Rect2(Vector2(r.end.x - 22, r.position.y - 12), Vector2(32, 32)), false)
		if here:
			c.draw_texture_rect(Kit.pic(run.hero.data["id"]), Rect2(Vector2(r.end.x - 24, r.end.y - 26), Vector2(44, 44)), false)
		var at_x: float = r.position.x - 9.0
		for i: int in trail.size():
			if trail[i] == id:
				var num: String = str(i + 1)
				var wide: float = 24.0 if i < 9 else 34.0
				var plate: = Rect2(at_x, r.position.y - 11, wide, 28)
				c.draw_rect(plate.grow(3), Kit.INK)
				c.draw_rect(plate, _step_color(maxi(i, 1) - 1, many))
				c.draw_string(Kit.bold, Vector2(at_x, r.position.y + 11), num, HORIZONTAL_ALIGNMENT_CENTER, wide, 24, Kit.INK)
				at_x += wide + 1.0
		var name_: String = s["name"] if open_ else "???"
		var w: float = Kit.bold.get_string_size(name_, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 12.0
		c.draw_rect(Rect2(at.x - w * 0.5, at.y + HALF + 3, w, 23), Color(0.07, 0.045, 0.16, 0.92))
		c.draw_string(Kit.bold, Vector2(at.x - w * 0.5, at.y + HALF + 20), name_, HORIZONTAL_ALIGNMENT_CENTER, w, 20, Kit.PAPER if open_ else Color("8a88b8"))





func _page_tale() -> void:
	var v: VBoxContainer = _frame()
	_head(v, "Storybook")
	Kit.text(v, "%d of %d pages. There is a torn one lying about in most places, and one somewhere else." % [progress.pages.size(), Story.PAGES.size()], 18, Kit.SOFT)
	var h: HBoxContainer = Kit.row(v, 18)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	var left: = Control.new()
	left.custom_minimum_size.x = 370
	left.size_flags_vertical = SIZE_EXPAND_FILL
	h.add_child(left)
	var hold: VBoxContainer = Kit.col(left, 0)
	hold.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var list: VBoxContainer = _scroll(hold)
	var leaf: = PanelContainer.new()
	leaf.add_theme_stylebox_override("panel", Kit.box(Color("f6e8c4"), Color("c8924a"), 3, 0, Vector2(38, 26)))
	leaf.size_flags_horizontal = SIZE_EXPAND_FILL
	leaf.size_flags_vertical = SIZE_EXPAND_FILL
	h.add_child(leaf)
	var k: int = 0
	for id: String in Story.PAGES:
		k += 1
		var on: bool = progress.pages.has(id)
		var b: Button = Kit.button(list, "%d.  %s" % [k, Story.PAGES[id][0] if on else "???"], func() -> void: _leaf(leaf, id))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 20)
		b.clip_text = true
		b.focus_entered.connect(func() -> void: _leaf(leaf, id))
		if not on:
			b.add_theme_color_override("font_color", Color("8a88b8"))
		if _first == null and on:
			_first = b
	if _first == null:
		_first = list.get_child(0)
	_leaf(leaf, progress.pages.keys()[0] if not progress.pages.is_empty() else "downs")
	var low: HBoxContainer = Kit.row(v, 10)
	Kit.button(low, "Back", go_back)
	Kit.button(low, "How it began", func() -> void: open("begin"))


func _leaf(p: Node, id: String) -> void:
	for n: Node in p.get_children():
		p.remove_child(n)
		n.queue_free()
	var v: VBoxContainer = Kit.col(p, 14)
	var on: bool = progress.pages.has(id)
	var place: String = "far" if id == "last" else id
	if on:
		var pic: TextureRect = Kit.icon(v, "underbed" if id == "last" else Db.FOES[Db.STAGES[Db.stage_at(place)]["bosses"][0]]["id"], 120)
		pic.size_flags_horizontal = SIZE_SHRINK_BEGIN
		Kit.text(v, Story.PAGES[id][0], 38, Color("8a2a3c"), Kit.fat)
		Kit.wrap(v, Story.PAGES[id][1], 21, Color("3a2440"))
	else:
		Kit.text(v, "This page is missing", 38, Color("a08a78"), Kit.fat)
		var where: String = "It is where the last one lives. If there is a last one." if id in ["last", "under"] else "Nobody down here has ever seen it. It must be somewhere very high." if id == "over" and not _knows(id) else "It lies about in %s." % str(Db.STAGES[Db.stage_at(id)]["name"]).replace("The ", "the ") if _knows(id) else "It is in a place you have not been to."
		Kit.wrap(v, where, 21, Color("7a6460"))



var found: String = "downs"

func _page_found() -> void:
	var v: VBoxContainer = _frame(Vector2(40, 30))
	Kit.push(v)
	var leaf: = PanelContainer.new()
	leaf.add_theme_stylebox_override("panel", Kit.box(Color("f6e8c4"), Color("c8924a"), 3, 0, Vector2(38, 26)))
	leaf.custom_minimum_size = Vector2(760, 320)
	leaf.size_flags_horizontal = SIZE_SHRINK_CENTER
	v.add_child(leaf)
	_leaf(leaf, found)
	var low: Label = Kit.text(v, "Page %d of %d. They are all in the Storybook" % [progress.pages.size(), Story.PAGES.size()], 18, Kit.SOFT)
	low.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_first = Kit.button(v, "Go on", func() -> void:
		if Time.get_ticks_msec() - _open_at >= CALM:
			resume.emit(), true)
	_first.size_flags_horizontal = SIZE_SHRINK_CENTER
	Kit.push(v)


var _panel: int = 0
var _tale: Array[Array] = Story.INTRO



func night_over() -> void:
	_panel = 0
	_tale = Story.ENDING

func _page_ending() -> void:
	_page_begin()




func _page_begin() -> void:
	var v: VBoxContainer = _frame(Vector2(120, 60))
	Kit.push(v)
	var pics: HBoxContainer = Kit.row(v, 26)
	pics.alignment = BoxContainer.ALIGNMENT_CENTER
	var part: Array = _tale[_panel]
	if (part[0] as Array).is_empty():
		pics.custom_minimum_size.y = 230
	var many: int = (part[0] as Array).size()
	for i: int in many:
		var t: TextureRect = Kit.icon(pics, run.hero.data["id"] if part[0][i] == "you" else part[0][i], 230.0 if many < 3 else 180.0)
		t.pivot_offset = Vector2(115, 210)
		t.modulate.a = 0.0
		var tw: Tween = t.create_tween()
		tw.tween_interval(0.25 + i * 0.22)
		tw.tween_callback(func() -> void: Sfx.play("hover", 0.7 + i * 0.12, -8.0))
		tw.tween_property(t, "modulate:a", 1.0, 0.12)
		tw.parallel().tween_property(t, "scale", Vector2.ONE, 0.5).from(Vector2(0.7, 0.4)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(t, "rotation", 0.05, 1.6).set_trans(Tween.TRANS_SINE)
		tw.tween_property(t, "rotation", -0.05, 1.6).set_trans(Tween.TRANS_SINE)
		tw.tween_property(t, "rotation", 0.03, 1.6).set_trans(Tween.TRANS_SINE)
	if _panel == 2 and _tale == Story.INTRO:
		Sfx.play("gong", 0.9, -2.0)
	var l: Label = Kit.wrap(Kit.panel(v, Kit.RIM, Vector2(34, 16)), part[1], 25, Kit.PAPER)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	l.custom_minimum_size.y = 118
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.visible_ratio = 0.0
	l.create_tween().tween_property(l, "visible_ratio", 1.0, str(part[1]).length() * 0.018)
	Kit.push(v)
	var low: HBoxContainer = Kit.row(v, 12)
	low.alignment = BoxContainer.ALIGNMENT_CENTER
	var last: bool = _panel == _tale.size() - 1
	if not last:
		Kit.button(low, "Skip", _began)
	_first = Kit.button(low, "Next" if not last else "Off to bed" if page == "begin" else "Good night", func() -> void:
		if l.visible_ratio < 1.0:
			l.create_tween().tween_property(l, "visible_ratio", 1.0, 0.05)
		elif last:
			_began()
		else:
			_panel += 1
			open(page))


func _began() -> void:
	_panel = 0
	if page == "ending":
		_tale = Story.INTRO
		resume.emit()
		return
	if not progress.told.has("begin"):
		progress.told["begin"] = true
		progress.save()
		open("title")
	else:
		open("tale")


func _focus_frame(p: PanelContainer) -> void:
	var was: StyleBox = p.get_theme_stylebox("panel")
	var pad: = Vector2(was.content_margin_left, was.content_margin_top) if was != null else Vector2(14, 8)
	var lit: StyleBox = Kit.box(Kit.GLASS, Kit.GOLD, 3, 0, pad)
	p.focus_entered.connect(func() -> void: p.add_theme_stylebox_override("panel", lit))
	p.focus_exited.connect(func() -> void: p.add_theme_stylebox_override("panel", was))
	Kit.feel(p)


func _pair(g: Node, on: bool, pics: Array, name_: String, what: String, clue: String) -> void:
	var p: PanelContainer = Kit.panel(g, Kit.GOLD if on else Color(1, 1, 1, 0.12), Vector2(14, 8))
	p.size_flags_horizontal = SIZE_EXPAND_FILL
	p.focus_mode = FOCUS_ALL
	p.mouse_filter = MOUSE_FILTER_PASS
	p.custom_minimum_size.x = 540
	_focus_frame(p)
	var h: HBoxContainer = Kit.row(p, 8)
	for i: int in pics.size():
		var t: TextureRect = Kit.icon(h, pics[i], 44)
		if not on:
			t.modulate = Color(0.5, 0.45, 0.7) if i == 0 else Color(0.06, 0.04, 0.12)
	var c: VBoxContainer = Kit.col(h, 0)
	c.size_flags_horizontal = SIZE_EXPAND_FILL
	Kit.text(c, name_ if on else "???", 21, Kit.GOLD if on else Kit.PAPER, Kit.bold)
	Kit.wrap(c, what if on else clue, 17, Kit.SOFT)




const TABS: PackedStringArray = ["Sound and comfort", "Picture", "Words and screen", "Controller", "Buttons"]
var _leaf_: int = 0
var _focus_key: String = ""

func _page_settings() -> void:
	var v: VBoxContainer = _frame(Vector2(56, 24))
	_head(v, "Settings")
	var tabs: HBoxContainer = Kit.row(v, 10)
	_leaf_ = clampi(_leaf_, 0, TABS.size() - 1)
	for k: int in TABS.size():
		var b: Button = Kit.button(tabs, TABS[k], func() -> void:
			_leaf_ = k
			_focus_key = ""
			open("settings"))
		if k == _leaf_:
			b.add_theme_stylebox_override("normal", Kit.box(Color("4a5096"), Kit.GOLD, 3, 6, Vector2(18, 8)))
			b.add_theme_color_override("font_color", Kit.GOLD)
			_first = b
	var p: PanelContainer = Kit.panel(v)
	p.size_flags_horizontal = SIZE_SHRINK_BEGIN
	p.size_flags_vertical = SIZE_SHRINK_BEGIN
	p.custom_minimum_size.x = 860
	var c: VBoxContainer = Kit.col(p, 7)
	match _leaf_:
		0:
			for s: Array in [["Volume", "master"], ["Music", "music"], ["Effects", "sfx"], ["Weapon sounds", "weapons"], ["Screen shake", "shake"]]:
				_slider(c, s[0], s[1])
			_rows_feel(c)
			_choices(c, [["Game speed (alone)", Options.SPEED_NAMES, "speed"]])
			_switches(c, 2, [["Softer lights and flashes", "calm"], ["Hold jump to keep hopping", "autohop"], ["Quiet when the game is in the background", "mute_away"]])
			_helper_rows(c)
		1:
			var pr: HBoxContainer = Kit.row(c, 14)
			Kit.text(pr, "Looks", 21, Kit.PAPER)
			var how: = OptionButton.new()
			for w: String in Options.LOOK_NAMES:
				how.add_item(w)
			if Options.looks_now() < 0:
				how.add_item("My own")
			how.selected = Options.looks_now() if Options.looks_now() >= 0 else Options.LOOK_NAMES.size()
			how.set_meta("key", "looks")
			how.item_selected.connect(func(i: int) -> void:
				Sfx.play("click", 1.0, -6.0)
				_focus_key = "looks"
				if i < Options.LOOK_NAMES.size():
					Options.looks(i)
					get_tree().call_group("main", "apply_options")
				open.call_deferred("settings"))
			pr.add_child(how)
			Kit.text(pr, "Low is for computers that stutter", 18, Kit.SOFT)
			_choices(c, [["Pixels", PackedStringArray(["Off", "Fine", "Chunky"]), "pixels"]])
			_choices(c, [["Frame cap", Options.FPS_NAMES, "fps"], ["Render scale", Options.SCALE_NAMES, "scale"]])
			_choices(c, [["Marks of an attack", Options.MARK_NAMES, "marks"], ["Colour-blind help", Options.CVD_NAMES, "cvd"]])
			_slider(c, "Your shots", "shots").set_meta("key", "shots")
			_slider(c, "Field of view", "fov").set_meta("key", "fov")
			_switches(c, 3, [["Full screen", "fullscreen"], ["V-sync", "vsync"], ["Shadows", "shadows"], ["Grass", "grass"], ["Smooth edges", "smooth"], ["Simple crowd", "light"], ["Speed lines", "lines"], ["Auto detail", "auto"], ["Foe outlines", "rim"], ["Clear view when busy", "thin"], ["Show frames per second", "fps_show"]])
			Kit.wrap(c, "Auto detail draws less by itself when it gets slow; turn it off if you cap frames outside the game. A frame cap of 40 is smooth when the Deck's screen is set to 40 Hz. Below 100% render scale is faster and a little softer. \"Your shots\" makes your own weapons see-through. Colour-blind help changes safe places, marks and burrow rings to colours you can tell apart.", 18, Kit.SOFT)
		2:
			_choices(c, [["Size of words", Options.WORD_NAMES, "words"], ["Size of the HUD", Options.HUD_NAMES, "hud_size"]])
			_choices(c, [["Damage number size", Options.NUM_NAMES, "numsize"], ["Keep a corner free", Options.CORNER_NAMES, "corner"]])
			_switches(c, 2, [["Damage numbers", "numbers"], ["Only big hits", "numfew"], ["Simple HUD", "simple"], ["Rarity marks on cards", "dots"], ["Ring under your hero", "ring"]])
			Kit.wrap(c, "Simple HUD hides the speed meter, the foes-beaten count and the second goal line, and shows your items only when they change. \"Keep a corner free\" moves that corner's part of the HUD out of the way, for a camera when you stream. Damage numbers turn on or off in the next place.", 18, Kit.SOFT)
		3:
			_rows_pad(c)
		_:
			_slider(c, "Mouse speed", "look").set_meta("key", "look")
			_switches(c, 1, [["Look up and down the other way", "invert"]])
			var g: = GridContainer.new()
			g.columns = 3
			g.add_theme_constant_override("h_separation", 14)
			g.add_theme_constant_override("v_separation", 2)
			c.add_child(g)
			for title: String in ["", "Keyboard, mouse", "Gamepad"]:
				Kit.text(g, title, 18, Kit.SOFT)
			for i: int in Options.ACTIONS.size():
				var a: String = Options.ACTIONS[i]
				Kit.text(g, Options.ACTION_NAMES[i], 20).custom_minimum_size.x = 250
				_binder(g, Options.keys, a, Options.key_name)
				if Options.pads.has(a):
					_binder(g, Options.pads, a, Options.pad_name)
				else:
					Kit.text(g, LocalInput.trig_word(true) if a == "fire" else "Left stick", 18, Kit.SOFT)
			var foot: HBoxContainer = Kit.row(c, 14)
			Kit.button(foot, "Reset buttons", func() -> void:
				Options.reset_bindings()
				open("settings")).size_flags_horizontal = SIZE_SHRINK_BEGIN
			Kit.text(foot, "%s also uses your first skill (Bill shoots with it)." % LocalInput.trig_word(true), 18, Kit.SOFT)
	Kit.push(v)
	var low: HBoxContainer = Kit.row(v, 12)
	Kit.button(low, "Back", go_back).size_flags_horizontal = SIZE_SHRINK_BEGIN
	_rows_more(low)
	if not _focus_key.is_empty():
		var at: Control = _keyed(c, _focus_key)
		if at != null:
			_first = at


func _keyed(n: Node, k: String) -> Control:
	for ch: Node in n.get_children():
		if ch is Control and ch.has_meta("key") and str(ch.get_meta("key")) == k:
			return ch as Control
		var deep: Control = _keyed(ch, k)
		if deep != null:
			return deep
	return null


func _rows_feel(c: Node) -> void:
	_slider(c, "Camera motion", "motion").set_meta("key", "motion")
	_switches(c, 2, [["Hit pause", "hitstop"], ["Turn to face a boss", "bossturn"]])
	var h: HBoxContainer = Kit.row(c, 14)
	var calm: Button = Kit.button(h, "Calm camera", func() -> void:
		for kv: Array in [["motion", 0.3], ["bossturn", false], ["shake", 0.3], ["lines", false]]:
			Options.values[kv[0]] = kv[1]
		Options.save()
		_focus_key = "calm_camera"
		get_tree().call_group("main", "apply_options")
		open.call_deferred("settings"))
	calm.set_meta("key", "calm_camera")
	calm.size_flags_horizontal = SIZE_SHRINK_BEGIN
	calm.size_flags_vertical = SIZE_SHRINK_CENTER
	var l: Label = Kit.wrap(h, "Camera motion is how much the camera leans, zooms and turns by itself. Screen shake is separate.", 18, Kit.SOFT)
	l.size_flags_horizontal = SIZE_EXPAND_FILL


func _rows_pad(c: Node) -> void:
	for s: Array in [["Stick speed", "pad_look"], ["Stick up and down speed", "pad_look_y"], ["Stick dead zone", "dead"], ["Rumble strength", "rumble_power"]]:
		var sl: HSlider = _slider(c, s[0], s[1])
		sl.set_meta("key", s[1])
		(sl.get_parent().get_child(0) as Control).custom_minimum_size.x = 250
	_choices(c, [["Button names", Options.PAD_WORD_NAMES, "pad_words"], ["Camera follows on a pad", PackedStringArray(["Off", "Gentle", "Strong"]), "follow"]])
	_switches(c, 3, [["Rumble", "rumble"], ["Swap sticks", "swap"], ["Look up and down the other way", "invert"]])
	Kit.wrap(c, "Lower the dead zone if small moves feel slow. Raise it if your hero drifts or the moon sees you while you hold still.", 18, Kit.SOFT)


func _rows_more(row: Node) -> void:
	Kit.button(row, "Credits", func() -> void: open("credits")).size_flags_horizontal = SIZE_SHRINK_BEGIN
	Kit.button(row, "Copy a report", copy_report).size_flags_horizontal = SIZE_SHRINK_BEGIN


const Assist = preload("res://game/assist.gd")


func _helper_rows(c: Node) -> void:
	var box: VBoxContainer = Kit.col(Kit.panel(c, Color(1, 1, 1, 0.12), Vector2(14, 8)), 4)
	var h: HBoxContainer = Kit.row(box, 14)
	var r: Array = Assist.ROWS[0]
	_assist_pick(h, r)
	Kit.wrap(box, Assist.line(progress), 18, Kit.SOFT)
	var more: HBoxContainer = Kit.row(c, 14)
	for k: int in range(1, Assist.ROWS.size()):
		_assist_pick(more, Assist.ROWS[k])


func _assist_pick(h: Node, r: Array) -> void:
	Kit.text(h, r[1], 21, Kit.PAPER)
	var o: = OptionButton.new()
	for w: String in r[2]:
		o.add_item(w)
	o.selected = Assist.pick(r[0])
	o.set_meta("key", r[0])
	o.item_selected.connect(func(i: int) -> void:
		Sfx.play("click", 1.0, -6.0)
		Assist.choose(r[0], i)
		_focus_key = r[0]
		get_tree().call_group("main", "apply_options")
		if r[0] == "helper":
			open.call_deferred("settings"))
	h.add_child(o)


func _choices(c: Node, rows: Array) -> void:
	var h: HBoxContainer = Kit.row(c, 14)
	for r: Array in rows:
		Kit.text(h, r[0], 21, Kit.PAPER)
		var o: = OptionButton.new()
		for w: String in r[1]:
			o.add_item(w)
		o.selected = Options.get_value(r[2])
		o.set_meta("key", r[2])
		o.item_selected.connect(func(i: int) -> void:
			Sfx.play("click", 1.0, -6.0)
			_change(r[2], i))
		h.add_child(o)


func _switches(c: Node, columns: int, rows: Array) -> void:
	var two: = GridContainer.new()
	two.columns = columns
	two.add_theme_constant_override("h_separation", 22)
	c.add_child(two)
	for r: Array in rows:
		var t: = CheckButton.new()
		t.text = r[0]
		t.add_theme_font_size_override("font_size", 24)
		for f: String in ["font_pressed_color", "font_hover_pressed_color"]:
			t.add_theme_color_override(f, Kit.PAPER)
		t.add_theme_color_override("font_focus_color", Kit.GOLD)
		t.button_pressed = bool(Options.values.get(r[1], Options.DEFAULTS.get(r[1], false)))
		t.set_meta("key", r[1])
		t.toggled.connect(func(on: bool) -> void:
			Sfx.play("click", 1.0, -6.0)
			_change(r[1], on))
		two.add_child(t)


func _change(k: String, val: Variant) -> void:
	_focus_key = k
	Options.set_value(k, val)
	get_tree().call_group("main", "apply_options")


func _slider(parent: Node, label: String, key: String) -> HSlider:
	var h: HBoxContainer = Kit.row(parent, 10)
	Kit.text(h, label, 21, Kit.PAPER).custom_minimum_size.x = 170
	var s: = HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = Options.get_value(key)
	s.scrollable = false
	s.size_flags_horizontal = SIZE_EXPAND_FILL
	s.size_flags_vertical = SIZE_SHRINK_CENTER
	s.custom_minimum_size.y = 26
	h.add_child(s)
	var n: Label = Kit.text(h, "%d" % roundi(s.value * 100), 17, Kit.SOFT)
	n.custom_minimum_size.x = 36
	s.value_changed.connect(func(x: float) -> void:
		n.text = "%d" % roundi(x * 100)
		Options.set_later(key, x)
		get_tree().call_group("main", "apply_options")
		Sfx.play("click", 1.0, -8.0))
	return s


func _binder(g: Node, table: Dictionary, action: String, words: Callable) -> void:
	var b: = Button.new()
	b.text = words.call(table[action])
	b.custom_minimum_size = Vector2(158, 0)
	b.add_theme_font_size_override("font_size", 19)
	b.add_theme_stylebox_override("normal", Kit.box(Color("2c3060"), Color(1, 1, 1, 0.12), 1, 4, Vector2(8, 4)))
	Kit.feel(b)
	g.add_child(b)
	b.pressed.connect(func() -> void:
		b.text = "Press a button"
		_wait = [table, action, b])


func _input(e: InputEvent) -> void:

	if page == "results" and _show != null and _show.is_valid() and _show.is_running() and e.is_pressed() and not e.is_echo():
		_quick = true
		_show.custom_step(99.0)
		if not e is InputEventMouseButton:
			get_viewport().set_input_as_handled()
			return
	if not _wait.is_empty():
		_listen(e)
		return
	if page == "settings" and _settings_leaf(e):
		return
	if page == "pause" and e is InputEventKey and e.is_pressed() and not e.is_echo() and (e as InputEventKey).physical_keycode == Options.keys["sheet"]:
		get_viewport().set_input_as_handled()
		go_back()
		return
	if page == "title" and e is InputEventKey and e.is_pressed() and not e.is_echo():
		_typed = (_typed + char((e as InputEventKey).unicode).to_lower()).right(7)
		if _typed.hash() == Progress.SECRET:
			_typed = ""
			progress.wish()
			Sfx.play("evolve" if progress.endless else "whoosh", 1.0, -3.0)
			open("title")
			_whisper("Endless Zs" if progress.endless else "Back to your own Zs")
	if page in ["cards", "picks"] and _card_keys(e):
		get_viewport().set_input_as_handled()
		return
	if page in CARDS and _by_accident(e):
		get_viewport().set_input_as_handled()



func _whisper(words: String) -> void:
	var l: Label = Kit.text(_root, words, 30, Kit.GOLD, Kit.bold)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.set_anchors_and_offsets_preset(PRESET_TOP_WIDE, PRESET_MODE_MINSIZE, 24)
	var tw: Tween = l.create_tween()
	tw.tween_interval(2.0)
	tw.tween_property(l, "modulate:a", 0.0, 0.6)


func _listen(e: InputEvent) -> void:
	var pad: bool = is_same(_wait[0], Options.pads)
	if pad and e is InputEventJoypadMotion and (e as InputEventJoypadMotion).axis in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT] and (e as InputEventJoypadMotion).axis_value > 0.6:
		Options.bind(Options.pads, _wait[1], Options.TRIG_L if (e as InputEventJoypadMotion).axis == JOY_AXIS_TRIGGER_LEFT else Options.TRIG_R)
		_heard()
		return
	if e is InputEventMouseMotion or e is InputEventJoypadMotion or not e.is_pressed():
		return
	var code: int = 0
	if e is InputEventKey:
		if (e as InputEventKey).physical_keycode == KEY_ESCAPE:
			_heard()
			return
		if not pad:
			code = (e as InputEventKey).physical_keycode
	elif e is InputEventMouseButton and not pad and (e as InputEventMouseButton).button_index <= 9:
		code = - (e as InputEventMouseButton).button_index
	elif e is InputEventJoypadButton and pad and (e as InputEventJoypadButton).button_index != JOY_BUTTON_START:
		Options.bind(Options.pads, _wait[1], (e as InputEventJoypadButton).button_index)
		_heard()
		return
	if code != 0:
		Options.bind(Options.keys, _wait[1], code)
		_heard()


func _settings_leaf(e: InputEvent) -> bool:
	if not e.is_pressed() or e.is_echo():
		return false
	var way: int = 0
	if e is InputEventJoypadButton:
		var b: int = (e as InputEventJoypadButton).button_index
		way = -1 if b == JOY_BUTTON_LEFT_SHOULDER else 1 if b == JOY_BUTTON_RIGHT_SHOULDER else 0
	elif e is InputEventKey:
		var k: Key = (e as InputEventKey).physical_keycode
		way = -1 if k == KEY_PAGEUP else 1 if k == KEY_PAGEDOWN else 0
	if way == 0:
		return false
	get_viewport().set_input_as_handled()
	_leaf_ = posmod(_leaf_ + way, TABS.size())
	_focus_key = ""
	Sfx.play("click", 1.0, -6.0)
	open("settings")
	return true


func _heard() -> void:
	get_viewport().set_input_as_handled()
	_wait = []
	open.call_deferred("settings")





func _by_accident(e: InputEvent) -> bool:
	if e is InputEventKey:
		return not (e as InputEventKey).physical_keycode in [KEY_ESCAPE, KEY_F11]
	return (e is InputEventMouseButton or e is InputEventJoypadButton) and e.is_pressed() and Time.get_ticks_msec() - _open_at < CALM


var _banishing: bool = false
var _hold: Tween
var _hold_bar: ColorRect
var _tip_run: Object = null

func _card_keys(e: InputEvent) -> bool:
	var key: int = int((e as InputEventKey).physical_keycode) if e is InputEventKey else -1
	var pad: int = int((e as InputEventJoypadButton).button_index) if e is InputEventJoypadButton else -1
	if key < 0 and pad < 0 or run == null:
		return false
	var skip_key: bool = key >= 0 and key == int(Options.keys.get("gadget", KEY_F)) or pad >= 0 and pad == int(Options.pads.get("gadget", JOY_BUTTON_Y))
	if not e.is_pressed():
		if page == "cards" and skip_key:
			_let_go()
			return true
		return false
	if e.is_echo():
		return key >= 0 and key != KEY_ESCAPE and key != KEY_F11
	if page == "cards" and (key == KEY_ESCAPE or pad == JOY_BUTTON_B):
		if _banishing:
			_ban_mode(false)
			return true
		return pad == JOY_BUTTON_B
	if Time.get_ticks_msec() - _open_at < CALM:
		return false
	var n: int = run.offers.size() if page == "cards" else run.picks.size()
	var i: int = maxi([KEY_1, KEY_2, KEY_3, KEY_4].find(key), [KEY_KP_1, KEY_KP_2, KEY_KP_3, KEY_KP_4].find(key)) if key >= 0 else -1
	if i >= 0:
		if i < n:
			if page == "cards":
				_pick(i)
			else:
				_take(run.picks[i])
		return true
	if page != "cards":
		return false
	if key == KEY_R or pad == JOY_BUTTON_X:
		_reroll()
		return true
	if key == KEY_B or pad == JOY_BUTTON_LEFT_SHOULDER:
		_ban_mode(not _banishing)
		return true
	if skip_key:
		_hold_skip()
		return true
	return false


func _tool_word(key: String, pad: String) -> String:
	return pad if LocalInput.on_pad else key


func _page_cards() -> void:
	var v: VBoxContainer = _frame(Vector2(40, 30))
	Kit.push(v)
	var red: Color = Db.RARITY_COLOR[Db.DEVIL]
	var inside: VBoxContainer = _tall(v, red if _banishing else Kit.GOLD)
	var first: bool = run.level <= run.pending
	Kit.shout(inside, "For the road" if first else "Level up!", 52, Kit.GOLD).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var at: int = run.level - run.pending + 1
	var sub: String = "Pick one" if first else "Level %d. Pick one" % at
	if run.pending >= 2:
		sub = "Pick %d" % run.pending if first else "Levels %d and %d: pick 2" % [at, at + 1] if run.pending == 2 else "Levels %d to %d: pick %d" % [at, run.level, run.pending]
	if _banishing:
		sub = "Pick a card to banish for tonight"
	if run.offers.size() < 4 or run.pending >= 2 or _banishing:
		Kit.text(inside, sub, 18, red.lightened(0.3) if _banishing else Kit.SOFT).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if run.tools_shown() and progress != null and not progress.told.has("reroll"):
		progress.told["reroll"] = true
		_tip_run = run
	if _tip_run == run and not _banishing:
		Kit.wrap(inside, "New: Reroll deals again. Banish takes a card away for the rest of the night.", 16, Kit.GOLD).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_auto = null
	if run.co != null:
		_auto = Kit.text(inside, "", 18, Kit.SOFT)
		_auto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_count_down()
	var row: VBoxContainer = Kit.col(inside, 8)
	var gold: int = _gold(run.offers.map(func(o: Dictionary) -> String: return str(o["id"])), run.offers.map(func(o: Dictionary) -> int: return int(o["rarity"])))
	for i: int in run.offers.size():
		var o: Dictionary = run.offers[i]
		_big_card(row, i, o["id"], o["name"], o["tag"], Array(o["lines"]) + _hint(o["id"]), int(o["rarity"]), _pick.bind(i), _mark(o["id"]) if i == gold else [])
	if gold >= 0 and _dealt and not _banishing:
		row.create_tween().tween_callback(func() -> void: Sfx.reveal(2, -6.0)).set_delay(0.07 * run.offers.size() + 0.1)
	var low: HBoxContainer = Kit.row(v, 12)
	low.alignment = BoxContainer.ALIGNMENT_CENTER
	if run.tools_shown():
		var rb: Button = Kit.button(low, ("Reroll (%s): %d left" % [_tool_word("R", Options.pad_name(JOY_BUTTON_X)), run.rerolls_left]) if run.rerolls_left > 0 else ("Reroll (%s): %d coins" % [_tool_word("R", Options.pad_name(JOY_BUTTON_X)), run.reroll_price()]), _reroll)
		rb.name = "tool_R"
		rb.disabled = not run.can_reroll() or _banishing
		var bb: Button = Kit.button(low, ("Cancel (%s)" % _tool_word("B", Options.pad_name(JOY_BUTTON_LEFT_SHOULDER))) if _banishing else ("Banish (%s): %d left" % [_tool_word("B", Options.pad_name(JOY_BUTTON_LEFT_SHOULDER)), run.banishes_left]), func() -> void: _ban_mode(not _banishing))
		bb.name = "tool_B"
		bb.disabled = run.banishes_left <= 0 and not _banishing
	var sb: Button = Kit.button(low, "Skip (hold %s): +%d coins, %d left" % [_tool_word(Options.key_name(int(Options.keys.get("gadget", KEY_F))), Options.pad_name(int(Options.pads.get("gadget", JOY_BUTTON_Y)))), roundi(8.0 + run.minutes() * 2.0), run.skips], _skip_now)
	sb.name = "tool_F"
	sb.disabled = run.skips <= 0 or _banishing
	_hold_bar = ColorRect.new()
	_hold_bar.color = Color(Kit.GOLD, 0.55)
	_hold_bar.mouse_filter = MOUSE_FILTER_IGNORE
	sb.add_child(_hold_bar)
	_hold_bar.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	_hold_bar.offset_top = -5.0
	_hold_bar.scale.x = 0.0
	Kit.push(v)
	_mine(v)


func _ban_mode(on: bool) -> void:
	if on and (not run.tools_shown() or run.banishes_left <= 0):
		return
	if on == _banishing:
		return
	_banishing = on
	Sfx.play("click", 0.7 if on else 1.0, -6.0)
	_redeal(false)


func _reroll() -> void:
	if Time.get_ticks_msec() - _open_at < CALM or _banishing or not run.reroll():
		return
	Sfx.play("card", 1.25, -3.0)
	_redeal(true)
	_open_at = Time.get_ticks_msec() - CALM + 250


func _hold_skip() -> void:
	if run.skips <= 0 or _banishing or (_hold != null and _hold.is_valid() and _hold.is_running()):
		return
	_hold = _root.create_tween()
	if is_instance_valid(_hold_bar):
		_hold.tween_property(_hold_bar, "scale:x", 1.0, 0.5).from(0.0)
	else:
		_hold.tween_interval(0.5)
	_hold.tween_callback(func() -> void:
		_hold = null
		_skip_now())


func _let_go() -> void:
	if _hold != null and _hold.is_valid():
		_hold.kill()
	_hold = null
	if is_instance_valid(_hold_bar):
		_hold_bar.scale.x = 0.0


func _skip_now() -> void:
	if Time.get_ticks_msec() - _open_at < CALM or run.skips <= 0 or _banishing:
		return
	Sfx.play("card", 0.8, -4.0)
	run.skip()
	_next_card()


func _next_card() -> void:
	_let_go()
	_banishing = false
	if run.pending > 0:
		run.more_cards(true)
		if not run.offers.is_empty():
			_redeal(false)
			_open_at = Time.get_ticks_msec() - CALM + 250
			return
	resume.emit()


func _redeal(fresh: bool) -> void:
	if _root == null:
		return
	_let_go()
	for c: Node in _root.get_children():
		if c is CanvasItem:
			(c as CanvasItem).visible = false
		c.queue_free()
	_first = null
	_fitted = Vector2.ZERO
	_dealt = fresh
	_page_cards()
	_dealt = true
	if _first != null and LocalInput.on_pad:
		_first.grab_focus.call_deferred()
	if not fresh:
		_root.modulate.a = 0.45
		_root.create_tween().tween_property(_root, "modulate:a", 1.0, 0.12)


# AD-23: the one card on a page that finishes a pair or set you half hold (highest rarity wins). -1 for none.
func _gold(ids: Array, rares: Array) -> int:
	var best: int = -1
	for i: int in ids.size():
		if not _mark(ids[i]).is_empty() and (best < 0 or int(rares[i]) > int(rares[best])):
			best = i
	return best


func _mark(id: String) -> Array:
	var p: Dictionary = run.goes_with(id)
	if not p.is_empty() and not (run.has(id) and run.has(str(p["b"] if p["a"] == id else p["a"]))):
		return ["MAKES A PAIR: " + str(p["name"]).to_upper(), str(p["b"] if p["a"] == id else p["a"])]
	for k: String in Db.SETS:
		if (Db.SETS[k]["of"] as Array).has(id) and not run.sets.has(k) and not run.items.has(id) and run.set_count(k) > 0:
			return ["%d OF 3 FOR %s" % [run.set_count(k) + 1, str(Db.SETS[k]["name"]).to_upper()], ""]
	return []


func _count_down() -> void:
	if not is_instance_valid(_auto) or run == null or run.co == null:
		return
	var left: float = run.co.pick_left()
	_auto.text = "Picked for you in %d" % ceili(left)
	_auto.add_theme_color_override("font_color", Kit.PINK if left < 6.0 else Kit.SOFT)


func _tall(v: Node, edge: Color) -> VBoxContainer:
	var p: = PanelContainer.new()
	p.add_theme_stylebox_override("panel", Kit.box(Kit.GLASS, edge, 3, 0, Vector2(24, 14)))
	p.size_flags_horizontal = SIZE_SHRINK_CENTER
	v.add_child(p)
	return Kit.col(p, 8)


func _tool(low: Node, words: String, left: int, key: String, go: Callable) -> void:
	var b: Button = Kit.button(low, "%s: %d left" % [words, left], go)
	b.name = "tool_" + key
	b.disabled = left <= 0


func _pick(i: int) -> void:
	if Time.get_ticks_msec() - _open_at < CALM:
		return
	if _banishing:
		if run.banish(i):
			_banishing = false
			Sfx.play("whoosh", 0.9, -4.0)
			_redeal(false)
			_open_at = Time.get_ticks_msec() - CALM + 250
		return
	Sfx.play("card", 1.0, -2.0)
	run.choose(i)
	_next_card()



func _big_card(list: Node, i: int, pic: String, name_: String, tag: String, lines: Array, rare: int, go: Callable, mark: Array = []) -> void:
	var b: = Button.new()
	b.custom_minimum_size = Vector2(700, 104 if page == "cards" and run.offers.size() > 3 else 112)
	b.pressed.connect(go)
	var c: Color = Db.RARITY_COLOR[rare]
	if not mark.is_empty():
		c = Kit.GOLD
		tag = str(mark[0])
	var ban: bool = _banishing and page == "cards"
	if ban:
		c = Db.RARITY_COLOR[Db.DEVIL]
		b.disabled = not run.can_banish(i)
		if b.disabled:
			b.modulate = Color(1, 1, 1, 0.45)
	var fill: Color = Kit.fill(rare)
	b.add_theme_stylebox_override("normal", Kit.box(fill, c, 3))
	b.add_theme_stylebox_override("hover", Kit.box(fill.lightened(0.14), c.lightened(0.3), 3))
	b.add_theme_stylebox_override("pressed", Kit.box(fill.darkened(0.2), Color.WHITE, 3))
	b.add_theme_stylebox_override("focus", Kit.box(Color(c, 0.12), Color("fff0a0"), 3))
	Kit.feel(b)
	list.add_child(b)
	var h: HBoxContainer = Kit.row(b, 16)
	h.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 12)
	if page in ["cards", "picks"] and not LocalInput.on_pad and i < 4:
		var num: Label = Kit.text(h, str(i + 1), 22, Kit.SOFT, Kit.bold)
		num.size_flags_vertical = SIZE_SHRINK_CENTER
		num.custom_minimum_size.x = 16
	var slot: = PanelContainer.new()
	slot.mouse_filter = MOUSE_FILTER_IGNORE
	slot.size_flags_vertical = SIZE_SHRINK_CENTER
	slot.add_theme_stylebox_override("panel", Kit.box(Color("23264a"), c, 2, 0, Vector2(6, 6)))
	h.add_child(slot)
	Kit.icon(slot, pic, 72)
	var v: VBoxContainer = Kit.col(h, 0)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.size_flags_vertical = SIZE_SHRINK_CENTER
	var top: HBoxContainer = Kit.row(v, 10)
	var n: Label = Kit.text(top, name_, 25, Kit.PAPER)
	n.size_flags_vertical = SIZE_SHRINK_CENTER
	Kit.dots(top, rare)
	var small: Label = Kit.text(top, tag, 16, Kit.GOLD if not mark.is_empty() and not ban else c.lightened(0.35))
	small.size_flags_vertical = SIZE_SHRINK_CENTER
	small.size_flags_horizontal = SIZE_EXPAND_FILL
	small.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	small.custom_minimum_size.x = 120
	for l: Variant in lines:
		var up: bool = str(l).begins_with("Made for") or (str(l).contains(" become ") or str(l).contains(" becomes ")) or str(l).begins_with("Your ") or str(l).begins_with("Makes ")
		Kit.wrap(v, str(l), 18 if not up else 16, Kit.GOLD if up else Color("ffa0a0") if str(l).begins_with(CURSE) else Kit.PAPER).add_theme_constant_override("line_spacing", -4)
	if not mark.is_empty() and not str(mark[1]).is_empty():
		var with_: = PanelContainer.new()
		with_.mouse_filter = MOUSE_FILTER_IGNORE
		with_.size_flags_vertical = SIZE_SHRINK_CENTER
		with_.add_theme_stylebox_override("panel", Kit.box(Color("23264a"), Kit.GOLD, 2, 0, Vector2(4, 4)))
		h.add_child(with_)
		Kit.icon(with_, str(mark[1]), 36)
	var room: Callable = _room.bind(b, v)
	v.minimum_size_changed.connect(room)
	room.call_deferred()
	if i == 0:
		_first = b
	if not _dealt:
		return
	b.modulate.a = 0.0
	b.resized.connect(func() -> void: b.pivot_offset = b.size * 0.5)
	b.pivot_offset = Vector2(350, 56)
	b.scale = Vector2(0.7, 0.5)
	b.rotation = [-0.05, 0.05, -0.04, 0.04][i % 4]
	var tw: Tween = b.create_tween()
	tw.tween_interval(0.07 * i)
	tw.tween_callback(func() -> void: Sfx.play("hover", 0.8 + 0.12 * i, -8.0))
	tw.tween_property(b, "modulate:a", 1.0, 0.06)
	tw.parallel().tween_property(b, "scale", Vector2.ONE, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(b, "rotation", 0.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var pic_: Control = slot.get_child(0)
	pic_.pivot_offset = Vector2(36, 60)
	var hop: Callable = func() -> void:
		var h2: Tween = pic_.create_tween()
		h2.tween_property(pic_, "scale", Vector2(1.18, 0.74), 0.07)
		h2.tween_property(pic_, "scale", Vector2(0.84, 1.24), 0.1)
		h2.tween_property(pic_, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tw.tween_callback(hop)
	b.focus_entered.connect(hop)



func _room(b: Variant, v: Variant) -> void:
	if is_instance_valid(b) and is_instance_valid(v):
		(b as Button).custom_minimum_size.y = maxf((b as Button).custom_minimum_size.y, (v as Control).get_combined_minimum_size().y + 26.0)



func _mine(v: Node) -> void:
	var h: HBoxContainer = Kit.row(v, 8)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	for w: Dictionary in run.arms.slots:
		_small(h, w["id"], w["level"], w["evo"])
	for c: Dictionary in run.charms:
		_small(h, c["id"], c["level"], false)


func _small(h: Node, id: String, lvl: int, hot: bool) -> void:
	var p: PanelContainer = Kit.panel(h, Db.RARITY_COLOR[3] if hot else Color("6a72b0"), Vector2(4, 4))
	var t: TextureRect = Kit.icon(p, id, 44)
	var l: Label = Kit.text(t, str(lvl), 16, Kit.PAPER, Kit.bold)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Kit.INK)
	l.position = Vector2(2, 23)


func _page_picks() -> void:
	var v: VBoxContainer = _frame(Vector2(40, 30))
	Kit.push(v)
	var kind: int = int(Db.item(run.picks[-1] if run.picks[-1] != "stamp" else run.picks[0])["r"])
	var edge: Color = Db.RARITY_COLOR[kind] if kind > 3 else Kit.GOLD
	var inside: VBoxContainer = _tall(v, edge)
	Kit.shout(inside, {Db.DEVIL: "Sign here", Db.ANGEL: "Do not be afraid", Db.RELIC: "It kept these for you"}.get(kind, "Finders keepers"), 52, edge).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Kit.text(inside, {Db.DEVIL: "Strong, and cursed. You keep both", Db.ANGEL: "Pick one. It costs nothing"}.get(kind, "Pick one"), 18, Kit.SOFT).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var row: VBoxContainer = Kit.col(inside, 8)
	var best: int = 0
	var gold: int = _gold(Array(run.picks), Array(run.picks).map(func(id: String) -> int: return mini(int(Db.item(id)["r"]), 3)))
	for i: int in run.picks.size():
		var d: Dictionary = Db.item(run.picks[i])
		var have: int = int(run.items.get(d["id"], 0))
		best = maxi(best, int(d["r"]) if int(d["r"]) < 4 else 3)
		_big_card(row, i, d["id"], d["name"], _what_kind(d["id"]) + ("YOU HAVE %d" % have if have > 0 else "NEW"), [run.words_of(d["id"], true)] + ([CURSE + d["curse"]] if d.has("curse") else []) + _hint(d["id"]), int(d["r"]), _take.bind(d["id"]), _mark(d["id"]) if i == gold and kind < 4 else [])
	if kind != Db.DEVIL and _dealt:
		row.create_tween().tween_callback(func() -> void: Sfx.reveal(best, -4.0)).set_delay(0.07 * run.picks.size() + 0.1)
	if kind in [Db.DEVIL, Db.ANGEL]:
		Kit.button(inside, "No, thank you", func() -> void:
			if Time.get_ticks_msec() - _open_at >= CALM:
				run.decline()
				resume.emit()).size_flags_horizontal = SIZE_SHRINK_CENTER
	Kit.push(v)



func _what_kind(id: String) -> String:
	return "" if Db.kind(id).is_empty() else str(Db.KINDS[Db.kind(id)][0]).to_upper() + "   "


static func kinds_of(a: Array) -> String:
	return ", ".join(a.map(func(k: String) -> String: return Db.KINDS[k][0]))


func _hint(id: String) -> Array:
	var h: String = run.hint(id)
	var o: Array = [] if h.is_empty() else [h]
	var f: String = run.fit_words(id)
	if not f.is_empty():
		o.push_front(f)
	elif int(run.items.get(id, 0)) >= 2 and Db.item(id).has("add"):
		o.append("From the third on, one more adds about a third")
	return o


func _take(id: String) -> void:
	if Time.get_ticks_msec() - _open_at < CALM:
		return
	run.pick_item(id)
	resume.emit()




func _page_dump() -> void:
	var v: VBoxContainer = _frame()
	_head(v, "The laundry basket")
	Kit.text(v, "Pick what you do not want. It is gone for good, curses too, and you get a few coins for it.", 18, Kit.SOFT)
	var p: PanelContainer = Kit.panel(v)
	p.size_flags_vertical = SIZE_EXPAND_FILL
	var g: = GridContainer.new()
	g.columns = 2
	g.size_flags_horizontal = SIZE_EXPAND_FILL
	g.add_theme_constant_override("h_separation", 22)
	g.add_theme_constant_override("v_separation", 8)
	_scroll(p).add_child(g)
	for i: String in run.spare():
		var d: Dictionary = Db.item(i)
		var row: HBoxContainer = Kit.row(g, 8)
		row.size_flags_horizontal = SIZE_EXPAND_FILL
		_line(row, i, d["name"] + (" x%d" % run.items[i] if run.items[i] > 1 else ""), run.words_of(i) + (". " + CURSE + d["curse"] if d.has("curse") else ""), Db.RARITY_COLOR[d["r"]], "", d["r"])
		(row.get_child(0) as Control).size_flags_horizontal = SIZE_EXPAND_FILL
		Kit.button(row, "Throw in: %d" % run.scrap_of(i), func() -> void:
			if Time.get_ticks_msec() - _open_at < CALM:
				return
			run.dump(i)
			if run.spare().is_empty():
				resume.emit()
			else:
				open("dump")).size_flags_vertical = SIZE_SHRINK_CENTER
	_first = Kit.button(v, "Done", func() -> void: resume.emit())
	_first.size_flags_horizontal = SIZE_SHRINK_CENTER




func _page_pause() -> void:
	_back = "pause"
	var v: VBoxContainer = _frame()
	_head(v, "Five more minutes")
	if run.co != null:
		Kit.text(v, "The others play on while you look at this.", 18, Kit.SOFT)
	var h: HBoxContainer = Kit.row(v, 18)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	var b: VBoxContainer = Kit.col(h, 9)
	b.custom_minimum_size.x = 210
	_first = Kit.button(b, "Keep going", func() -> void: resume.emit())
	if not Edition.demo():
		Kit.button(b, "Dream map", func() -> void: open("map"))
	Kit.button(b, "Synergies", func() -> void: open("book"))
	Kit.button(b, "Storybook", func() -> void: open("tale"))
	Kit.button(b, "Settings", func() -> void: open("settings"))
	if run.co == null and not run.lesson and run.night.day.is_empty() and run.night.strange.is_empty() and not Edition.demo() and progress.saving and run.can_put_down():
		Kit.button(b, "Go on another day", func() -> void: put_down.emit())
		Kit.wrap(b, "You go on in this place, with what you have now. What you opened stays open", 15, Kit.SOFT).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Kit.button(b, "Leave the lesson" if run.lesson else "End this night" if run.co == null else "End it for all" if run.co.host else "Go to bed", func() -> void: open("sure"))
	_sheet(h)



func _work(g: GridContainer) -> void:
	var list: Array = run.arms.shares()
	var all: float = 0.0
	for s: Array in list:
		all += s[1]
	if all < 1.0:
		return
	Kit.text(g, "Who did the work", 18, Kit.GOLD, Kit.bold)
	Kit.text(g, "", 18)
	for s: Array in list.slice(0, 7):
		var w: Dictionary = run.arms.find(s[0])
		Kit.text(g, "Items and skills" if w.is_empty() else str(w["def"]["evo"] if w["evo"] else w["def"]["name"]) + (" (catching up)" if float(w.get("taught", 1.0)) > 1.25 else ""), 18, Kit.SOFT).size_flags_horizontal = SIZE_EXPAND_FILL
		Kit.text(g, "%d%%" % roundi(s[1] / all * 100.0), 18, Kit.PAPER, Kit.bold).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _page_sure() -> void:
	var v: VBoxContainer = _frame()
	Kit.push(v)
	var learning: bool = run.lesson
	Kit.shout(v, "Leave the lesson?" if learning else "End this night?" if run.co == null else "End it for everyone?" if run.co.host else "Go to bed?", 42).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Kit.text(v, "You can do it again any time: How to play, on the title page." if learning else "You keep the Zs you earned: %d so far. This night ends here." % run.pay(), 20, Kit.SOFT).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var h: HBoxContainer = Kit.row(v, 14)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	_first = Kit.button(h, "Keep learning" if learning else "Keep playing", func() -> void: resume.emit())
	Kit.button(h, "Leave" if learning else "End it", func() -> void: give_up.emit())
	Kit.push(v)


var invite_night: bool = false
func _page_invite() -> void:
	var v: VBoxContainer = _frame()
	Kit.push(v)
	Kit.shout(v, "A friend asked you to join", 42).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Kit.text(v, "Leave this night?" if invite_night else "Leave this room?", 20, Kit.SOFT).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var h: HBoxContainer = Kit.row(v, 14)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	Kit.button(h, "Join them", func() -> void: invite_yes.emit())
	_first = Kit.button(h, "Stay", func() -> void: invite_no.emit())
	Kit.push(v)


func _sheet(h: Node) -> void:

	var p: PanelContainer = Kit.panel(h)
	p.size_flags_horizontal = SIZE_EXPAND_FILL
	p.size_flags_vertical = SIZE_EXPAND_FILL
	var list: VBoxContainer = _scroll(p)
	for l: Array in run.night.lines():
		_line(list, l[0], l[1], l[2], l[3])
	if not run.only.is_empty():
		_line(list, "stamp", "Stamped: %s x%d" % [Db.item(run.only)["name"], run.items[run.only]], run.words_of(run.only), Color("ff6a7a"), run.only)
	if run.items.has("moonkey"):
		_line(list, "moonkey", "Key to the Moon", run.words_of("moonkey") if int(run.items["moonkey"]) > 1 else "Every weapon you have is in its strongest form, and so is every weapon you find", Kit.GOLD)
	for id: String in run.sets:
		_line(list, Db.SETS[id]["of"][0], Db.SETS[id]["name"], Db.SETS[id]["what"], Kit.PINK)
	for two: Dictionary in Db.PAIRS:
		if run.pairs.has(two["id"]):
			_line(list, two["a"], "Synergy: " + str(two["name"]), two["what"], Kit.GOLD, two["b"])
	for w: Dictionary in run.arms.slots:
		var d: Dictionary = w["def"]
		var pair: Dictionary = Db.charm(d["charm"])
		var next: String = d["evo_what"] if w["evo"] else "Changes at level 7 with %s" % pair["name"]
		if not (w["knacks"] as Array).is_empty():
			next = next.trim_suffix(".") + ". " + Knacks.words(w)
		_line(list, w["id"], "%s, level %d" % [d["evo"] if w["evo"] else d["name"], w["level"]], next, Kit.GOLD if w["evo"] else Kit.PAPER, "moonkey" if w["evo"] and run.items.has("moonkey") else "")
	for c: Dictionary in run.charms:
		var d: Dictionary = Db.charm(c["id"])
		_line(list, c["id"], "%s, level %d" % [d["name"], c["level"]], Db.amount({"by": c["sum"], "fmt": d["fmt"], "words": d["words"]}), Kit.PAPER)
	if not run.gadget.id.is_empty():
		var g: Dictionary = Db.gadget(run.gadget.id)
		_line(list, "g_" + run.gadget.id, "%s (%s)" % [g["name"], LocalInput.name_of("gadget")], "%s. Every %d seconds" % [g["what"], roundi(run.gadget.secs())], Color("c9a6ff"))
	_line(list, "star", "Made for you", "Items about %s work twice as well. Your hero likes two kinds, and your strongest weapon brings a third" % kinds_of(Array(run.likes())), Kit.GOLD)
	for i: String in run.items:
		if i in ["moonkey", run.only]:
			continue
		var d: Dictionary = Db.item(i)
		_line(list, i, d["name"] + (" x%d" % run.items[i] if run.items[i] > 1 else "") + ("  (%s%s)" % [Db.KINDS[Db.kind(i)][0], ", counts double" if run.fits(i) else ""] if not Db.kind(i).is_empty() else ""), run.words_of(i) + (". " + CURSE + d["curse"] if d.has("curse") else ""), Db.RARITY_COLOR[d["r"]], "", d["r"])
	var q: PanelContainer = Kit.panel(h)
	q.custom_minimum_size.x = 270
	q.size_flags_vertical = SIZE_SHRINK_BEGIN
	var g: = GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 18)
	g.add_theme_constant_override("v_separation", 1)
	q.add_child(g)
	var s: Dictionary = run.stat
	for r: Array in [["Damage", "%d%%" % roundi(run.power() * 100)], ["Attack speed", "%d%%" % roundi(s["haste"] * 100)], ["Size", "%d%%" % roundi(s["size"] * 100)], ["Extra shots", "+%d" % int(s["count"])], ["Crit chance", "%d%%" % roundi(s["crit"] * 100)],
			["Crit damage", "x%s" % String.num(s["critmul"], 1)], ["Health", "%d" % int(s["hp"])], ["Healing a second", String.num(s["regen"], 1)], ["Armour", "%d" % int(s["armor"])], ["Speed", String.num(s["speed"], 1)], ["Jumps", "%d" % int(s["jumps"])],
			["Pickup range", "%s m" % String.num(s["magnet"], 1)], ["Luck", "%d%%" % roundi(s["luck"] * 100)], ["Experience", "%d%%" % roundi(s["xp"] * 100)], ["Coins", "%d%%" % roundi(s["coins"] * 100)]]:
		Kit.text(g, r[0], 18, Kit.SOFT).size_flags_horizontal = SIZE_EXPAND_FILL
		Kit.text(g, r[1], 18, Kit.PAPER, Kit.bold).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_work(g)
	if not Edition.demo():
		var o: Array[float] = run.vow.odds_now()
		for r: Array in [["Devil deal, next gate", o[0], Db.RARITY_COLOR[Db.DEVIL]], ["Angel, next gate", o[1], Db.RARITY_COLOR[Db.ANGEL]]]:
			Kit.text(g, r[0], 18, r[2]).size_flags_horizontal = SIZE_EXPAND_FILL
			Kit.text(g, "%d%%" % roundi(r[1] * 100.0), 18, Kit.PAPER, Kit.bold).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _line(list: Node, pic: String, name_: String, what: String, c: Color, pic2: String = "", rare: int = -1) -> void:
	var h: HBoxContainer = Kit.row(list, 12)
	h.focus_mode = FOCUS_ALL
	for p: String in [pic, pic2]:
		if p.is_empty():
			continue
		var slot: = PanelContainer.new()
		slot.size_flags_vertical = SIZE_SHRINK_CENTER
		slot.mouse_filter = MOUSE_FILTER_IGNORE
		slot.add_theme_stylebox_override("panel", Kit.box(Kit.fill(rare).darkened(0.3) if rare >= 0 else Color("2c3060"), Db.RARITY_COLOR[rare] if rare >= 0 else Color("6a72b0"), 2, 0, Vector2(4, 4)))
		h.add_child(slot)
		Kit.icon(slot, p, 36)
	var v: VBoxContainer = Kit.col(h, 0)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	var top: HBoxContainer = Kit.row(v, 10)
	Kit.text(top, name_, 19, c, Kit.bold)
	Kit.dots(top, rare)
	Kit.wrap(v, what, 16, Kit.SOFT)




func _page_won() -> void:
	var v: VBoxContainer = _frame(Vector2(56, 16))
	Kit.push(v)
	Kit.shout(v, "The lullaby" if run.choir.lulled else run.here()["end"][0], 54, Kit.GOLD).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Kit.text(v, "Nobody is lost any more. They all sang, and it fell asleep." if run.choir.lulled else run.here()["end"][1], 22, Kit.PAPER).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if not run.news.is_empty():
		Kit.shout(v, "New way open: " + " and ".join(run.news), 34, Kit.TEAL).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var on: bool = Array(run.ways_on()).any(func(w: String) -> bool: return w != "again")
	Kit.text(v, "Stop here and count your Zs, or stay up and go on through a gate. It gets worse." if on else "Stop here and count your Zs, or stay up and go round again. It gets a lot worse.", 20, Kit.SOFT).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_map(v, 0.86)
	var h: HBoxContainer = Kit.row(v, 14)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	_first = Kit.button(h, "Goodnight" if run.co == null or not run.co.host else "Goodnight, everyone", func() -> void: give_up.emit(), true)
	Kit.button(h, "Stay up", func() -> void: stay_up.emit())
	Kit.push(v)


func results(r: Dictionary) -> void:
	_result = r
	open("results")


func _page_results() -> void:
	var v: VBoxContainer = _frame()
	var won: bool = _result["won"]
	_quick = false
	_show = _root.create_tween()
	_show.tween_interval(0.35)
	Letters.put(v, _result["head"], 72, Kit.GOLD if won else Kit.PINK, not won)
	var line: Label = Kit.text(v, _result["line"], 23, Kit.PAPER)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pop(line, 0.2)
	if not won:
		var bye: Label = Kit.text(v, "The moon: \"%s\"" % Story.goodnight(run, _result["party"]), 19, Color("ffe48a"))
		bye.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_pop(bye, 0.2)
	if not run.night.day.is_empty():
		var first: Array = progress.daily_first.get(run.night.day, [run.night.score()])
		var best: Label = Kit.text(v, "The Dream of the Day: %s points. First try: %s. Best today: %s. %d dreams in all" % [Kit.many(run.night.score()), Kit.many(int(first[0])), Kit.many(int(progress.daily.get(run.night.day, 0))), progress.dreams], 21, NightPages.EDGE)
		best.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_pop(best, 0.2)
		var soon: Label = Kit.text(v, Nights.tomorrow(run.night.day), 18, Kit.SOFT)
		soon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_pop(soon, 0.15)
	if not run.night.strange.is_empty():
		var sd: Dictionary = Nights.strange(run.night.strange)
		var did: bool = progress.strange_zs > 0
		var sl: Label = Kit.text(v, "Strange night: %s. %s" % [sd.get("name", ""), "Done! +%d Zs" % progress.strange_zs if did else "Done before" if progress.strange.has(run.night.strange) else "Not this time"], 21, NightPages.EDGE)
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_pop(sl, 0.2)
	if _result.has("recap"):
		var recap: Label = Kit.wrap(v, _result["recap"], 19, Kit.SOFT)
		recap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_pop(recap, 0.2)
	if _result.has("close"):
		var close_: Label = Kit.text(v, _result["close"], 21, Kit.GOLD)
		close_.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_pop(close_, 0.15)
	var h: HBoxContainer = Kit.row(v, 18)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	var p: PanelContainer = Kit.panel(h)
	p.custom_minimum_size.x = 330
	p.size_flags_vertical = SIZE_SHRINK_CENTER
	Kit.push(h).size_flags_vertical = SIZE_FILL
	var q: PanelContainer = Kit.panel(h)
	q.custom_minimum_size.x = 380
	q.size_flags_vertical = SIZE_SHRINK_CENTER
	var low: HBoxContainer = Kit.row(v, 14)
	low.alignment = BoxContainer.ALIGNMENT_CENTER
	var g: = GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 20)
	p.add_child(g)
	_pop(p, 0.12)
	var whole: Callable = func(x: float) -> String: return Kit.many(roundf(x))
	var tick_: int = 0
	var helped: bool = run.get("helped") == true
	for r: Array in [["Night", 1.0, func(_x: float) -> String: return str(run.level_def["name"]) + ("  \u00B7  Helped" if helped else "") + ("  \u00B7  %d rules" % run.night.custom if run.night.custom > 0 else "")], ["Stayed up for", run.time, func(x: float) -> String: return Kit.clock(x)], ["Bad dreams beaten", run.kills, whole], ["Level", run.level, whole], ["How awake the moon got", 1.0, func(_x: float) -> String: return run.mood_name()], ["Bosses", run.boss_kills, whole], ["Chests", run.chests, whole]]:
		Kit.text(g, r[0], 20, Kit.SOFT).size_flags_horizontal = SIZE_EXPAND_FILL
		_count(Kit.text(g, "", 22, Kit.PAPER, Kit.bold), r[1], r[2], 0.2, 1.0 + tick_ * 0.09)
		tick_ += 1
	Kit.text(g, "Zs earned", 22, Kit.TEAL, Kit.bold)
	var zs: Label = Kit.text(g, "", 34, Kit.TEAL)
	var kept: int = run.change()
	_count(zs, _result["pay"], func(x: float) -> String: return "+%d" % roundi(x), 0.7, 1.6, "zed")
	if run.first_nights:
		Kit.text(g, "Beginner's luck", 16, Kit.SOFT)
		Kit.text(g, "+50%", 16, Kit.SOFT).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if kept > 0:
		Kit.text(g, "for the coins you kept", 16, Kit.SOFT)
		var part: Label = Kit.text(g, "%d of them" % kept, 16, Kit.SOFT)
		part.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if progress.dare_zs > 0:
		Kit.text(g, "for dares done", 16, Kit.SOFT)
		Kit.text(g, "%d of them" % progress.dare_zs, 16, Kit.SOFT).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_next_panel(p.get_parent(), p, 2 if _result.has("recap") and _result.has("close") else 3)
	if run.night.day.is_empty():
		var seed_l: Label = Kit.text(g, "Seed %d" % run.seed_, 16, Kit.SOFT)
		seed_l.tooltip_text = "The same seed gives the same places and wishes"
		Kit.text(g, "", 16)
	var c: VBoxContainer = Kit.col(q, 7)
	_pop(q, 0.12)
	Kit.text(c, "Who did the damage", 18, Kit.SOFT, Kit.bold)
	var sums: Array = _result["dealt"]
	var most: float = 1.0
	for s: Array in sums:
		most = maxf(most, s[1])
	for s: Array in sums:
		var row: HBoxContainer = Kit.row(c, 10)
		Kit.icon(row, "goldstars" if s[0] == "rest" else s[0], 34)
		var w_: Dictionary = run.arms.find(s[0]) if s[0] != "rest" else {}
		var nm: Label = Kit.text(row, "Items and skills" if s[0] == "rest" else str(w_["def"]["evo"] if w_.get("evo", false) else w_["def"]["name"]) if not w_.is_empty() else Db.named(s[0]), 15, Kit.SOFT)
		nm.custom_minimum_size.x = 120
		nm.clip_text = true
		nm.size_flags_vertical = SIZE_SHRINK_CENTER
		var bar: = ProgressBar.new()
		bar.show_percentage = false
		bar.max_value = most
		bar.step = 0.0
		bar.size_flags_horizontal = SIZE_EXPAND_FILL
		bar.size_flags_vertical = SIZE_SHRINK_CENTER
		bar.custom_minimum_size.y = 16
		bar.add_theme_stylebox_override("background", Kit.box(Color(1, 1, 1, 0.08), Color(0, 0, 0, 0), 0, 3, Vector2.ZERO))
		bar.add_theme_stylebox_override("fill", Kit.box(Kit.PINK, Color(0, 0, 0, 0), 0, 3, Vector2.ZERO))
		row.add_child(bar)
		var n: Label = Kit.text(row, "", 18, Kit.PAPER, Kit.bold)
		n.custom_minimum_size.x = 64
		_count(n, s[1], whole, 0.16, 0.8)
		_show.parallel().tween_property(bar, "value", s[1], 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var done: PackedStringArray = _result["dares"]
	var news: int = done.size() + int(run.news.size() > 0) + progress.woke.size()
	var room: int = 5 - int(_result.has("recap")) - int(_result.has("close"))
	var into: VBoxContainer = c
	if news > room:
		var sc: = ScrollContainer.new()
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		sc.follow_focus = true
		sc.custom_minimum_size.y = maxf(2.0, float(room)) * 30.0
		c.add_child(sc)
		into = Kit.col(sc, 4)
		into.size_flags_horizontal = SIZE_EXPAND_FILL
	for id: String in done:
		var gives: String = Progress.opens(id)
		var d: Label = Kit.wrap(into, "Dare done: %s +%d Zs%s" % [Db.DARES[id][0], Db.dare_zs(id), " (opens %s)" % gives if not gives.is_empty() else ""], 19, Kit.GOLD)
		_pop(d, 0.15 if into == c else 0.05, "dare")
	if run.news.size() > 0:
		_pop(Kit.wrap(into, "New way open: %s" % " and ".join(run.news), 19, Kit.TEAL), 0.15, "gate")
	for who: String in progress.woke:
		_pop(Kit.wrap(into, "%s wakes up! Find them on the hero page" % who, 19, Kit.TEAL), 0.15, "dare")
	if run.night.day.is_empty() and not run.lesson:
		var left_: PackedStringArray = []
		for id: String in run.trail:
			if Story.PAGES.has(id) and not progress.pages.has(id) and Db.stage_at(id) >= 0:
				left_.append(str(Db.STAGES[Db.stage_at(id)]["name"]).replace("The ", "the "))
		if not left_.is_empty():
			_pop(Kit.wrap(c, "You left a page behind in %s" % " and ".join(left_), 17, Kit.SOFT), 0.12)
	if preload("res://game/assist.gd").offer(run, progress):
		var off: HBoxContainer = Kit.row(v, 12)
		off.alignment = BoxContainer.ALIGNMENT_CENTER
		Kit.text(off, preload("res://game/assist.gd").OFFER, 18, Kit.TEAL).size_flags_vertical = SIZE_SHRINK_CENTER
		var on_b: Button = Kit.button(off, preload("res://game/assist.gd").OFFER_BUTTON, func() -> void: pass)
		on_b.pressed.connect(func() -> void:
			preload("res://game/assist.gd").turn_on()
			Options.save()
			on_b.text = "It is on"
			on_b.disabled = true)
		on_b.size_flags_vertical = SIZE_SHRINK_CENTER
		v.move_child(off, low.get_index())
		_pop(off, 0.2)
	_first = Kit.button(low, "Go again" if not _result.get("party", false) else "Back to the room", func() -> void: again.emit(), true)
	if _result.get("same", false):
		Kit.button(low, "Same night again", func() -> void: again_same.emit()).size_flags_vertical = SIZE_SHRINK_CENTER
	if run.night.day.is_empty() and not _result.get("party", false):
		var cs: Button = Kit.button(low, "Copy seed", func() -> void: pass)
		cs.pressed.connect(func() -> void:
			DisplayServer.clipboard_set("Who Woke the Moon? seed %d, %s, %s" % [run.seed_, run.hero.data["name"], run.level_def["name"]])
			cs.text = "Copied")
		cs.size_flags_vertical = SIZE_SHRINK_CENTER
	if not run.night.day.is_empty() and progress.daily_first.has(run.night.day):
		copy_button(low, run.night.day)
	for b: Array in [["Spend Zs", func() -> void:
			home.emit()
			open("shop")], ["Home", func() -> void: home.emit()]]:
		Kit.button(low, b[0], b[1]).size_flags_vertical = SIZE_SHRINK_CENTER
	if Edition.demo():
		Kit.button(low, "Get the full game", SteamLink.store_page).size_flags_vertical = SIZE_SHRINK_CENTER
	_pop(low, 0.2)



func _next_panel(h: Node, after: Control, most: int) -> void:
	var rows: Array = progress.next_goals(most)
	if rows.size() < most and _result.has("next") and not progress.pinned.begins_with("hero:"):
		rows.append([_result["next"], -1.0, 0.0, 0.0, ""])
	if rows.is_empty():
		return
	var pn: PanelContainer = Kit.panel(h)
	h.move_child(pn, after.get_index() + 1)
	pn.size_flags_vertical = SIZE_SHRINK_CENTER
	var col: VBoxContainer = Kit.col(pn, 4)
	col.custom_minimum_size.x = 290
	Kit.text(col, "Next", 18, Kit.SOFT, Kit.bold)
	for r: Array in rows:
		var one: VBoxContainer = Kit.col(col, 0)
		var top: HBoxContainer = Kit.row(one, 8)
		var nm: Label = Kit.wrap(top, r[0], 17, Kit.PAPER if float(r[1]) >= 0.0 else Kit.TEAL)
		nm.size_flags_horizontal = SIZE_EXPAND_FILL
		if float(r[1]) < 0.0:
			_pop(one, 0.12)
			continue
		if float(r[3]) > 0.0:
			Kit.text(top, "+%s" % Kit.many(r[3]), 16, Kit.TEAL, Kit.bold)
		Kit.text(top, "%s / %s" % [Kit.many(r[1]), Kit.many(r[2])], 16, Kit.SOFT)
		var bar: = ProgressBar.new()
		bar.show_percentage = false
		bar.max_value = maxf(1.0, float(r[2]))
		bar.step = 0.0
		bar.custom_minimum_size.y = 8
		bar.add_theme_stylebox_override("background", Kit.box(Color(1, 1, 1, 0.08), Color(0, 0, 0, 0), 0, 3, Vector2.ZERO))
		bar.add_theme_stylebox_override("fill", Kit.box(Kit.TEAL, Color(0, 0, 0, 0), 0, 3, Vector2.ZERO))
		one.add_child(bar)
		_pop(one, 0.12)
		_show.parallel().tween_property(bar, "value", float(r[1]), 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func copy_button(row: Node, day: String) -> void:
	var b: Button = Kit.button(row, "Copy my result", func() -> void: pass)
	b.pressed.connect(func() -> void:
		DisplayServer.clipboard_set(Nights.brag(day, progress.daily_first[day], int(progress.daily.get(day, 0))))
		b.text = "Copied. Paste it anywhere")
	b.size_flags_vertical = SIZE_SHRINK_CENTER


func _pop(c: Control, secs: float, sound: String = "") -> void:
	c.modulate.a = 0.0
	if not sound.is_empty():
		_show.tween_callback(_blip.bind(sound, 1.0, -8.0))
	_show.tween_property(c, "modulate:a", 1.0, secs)



func _count(l: Label, to: float, words: Callable, secs: float, pitch: float, sound: String = "coin") -> void:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_show.tween_callback(_blip.bind(sound, pitch, -12.0))
	_show.tween_method(func(x: float) -> void: l.text = words.call(x), 0.0, to, secs).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _blip(sound: String, pitch: float, db: float) -> void:
	if not _quick:
		Sfx.play(sound, pitch, db)



func _page_bye() -> void:
	var v: VBoxContainer = _frame()
	_head(v, "Still awake?")
	Kit.wrap(v, "That was the first stage. The full game goes on to the far side of the moon, and past it.", 21)
	var g: = GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 40)
	g.add_theme_constant_override("v_separation", 10)
	v.add_child(g)
	for r: Array in [["nan", "%d heroes, each with their own weapon and two skills" % Db.HEROES.size()], ["disco", "%d weapons that change into something silly" % Db.WEAPONS.size()], ["gate", "%d more places on branching paths, and %d more bosses" % [Db.STAGES.size() - 2, Db.bosses().size() - 2]], ["piano", "%d items to stack" % Db.ITEMS.size()], ["gong", "The Moon itself, wide awake"], ["star", "Three difficulties, endless rounds and %d dares" % Db.DARES.size()]]:
		var h: HBoxContainer = Kit.row(g, 14)
		Kit.icon(h, r[0], 74)
		var l: Label = Kit.text(h, r[1], 21, Kit.PAPER, Kit.bold)
		l.size_flags_vertical = SIZE_SHRINK_CENTER
	Kit.push(v)
	var low: HBoxContainer = Kit.row(v, 14)
	_first = Kit.button(low, "Wishlist it on Steam", SteamLink.store_page, true)
	Kit.button(low, "Back", func() -> void: open("title")).size_flags_vertical = SIZE_SHRINK_CENTER
	Kit.button(low, "Quit", func() -> void: get_tree().quit()).size_flags_vertical = SIZE_SHRINK_CENTER
