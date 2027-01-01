class_name SkyTree
extends Control



signal spent

const SIZE: = Vector2(1280, 720)
const MOON: = Vector2(640, 336)
const DARK: = Color("8f8cc8")
const TURN: float = 0.62

var progress: Progress
var first: Button
var _at: = Vector2.ZERO
var _big: float = 1.0
var _now: String = ""
var _t: float = 0.0
var _pop: Dictionary = {}
var _stars: Dictionary = {}
var _pics: Dictionary = {}
var page: int = 0
var _papers: Array[Texture2D] = []
var _title: Label
var _story: Label
var _told: String = ""
var _prev: Button
var _next: Button
var _leaf: Control
var _shot: Texture2D
var _turn: float = -1.0
var _way: int = 1
var _icon: TextureRect
var _name: Label
var _what: Label
const GAP: float = 0.86
var _plates: Dictionary = {}
var _steps: Label
var _pips: Control
var _price: Label
var _hint: Label
var _names: Dictionary = {}
var _dim: Button
var _sure: bool = false


func _init(p: Progress) -> void:
	progress = p
	mouse_filter = MOUSE_FILTER_IGNORE


func _ready() -> void:
	for p: Array in Stars.PAGES:
		_papers.append(load("res://art/sky/%s.webp" % p[2]))
	_title = _line(24, Kit.GOLD, Kit.bold)
	_story = _line(16, Kit.PAPER)
	_story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for f: String in Stars.FIGURES:
		_pics[f] = load("res://art/sky/%s.webp" % f)
		var l: Label = Kit.text(self, "", 16, Stars.FIGURES[f][3], Kit.bold)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = MOUSE_FILTER_IGNORE
		l.add_theme_color_override("font_outline_color", Color("120f38"))
		l.add_theme_constant_override("outline_size", 6)
		_names[f] = l
	for id: String in Stars.ALL:
		var b: = Button.new()
		b.name = id
		b.flat = true
		b.focus_mode = FOCUS_ALL
		for s: String in ["normal", "hover", "pressed", "focus", "disabled"]:
			b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
		b.custom_minimum_size = Vector2(42, 42)
		b.pressed.connect(_light.bind(id))
		b.focus_entered.connect(_look.bind(id))
		b.mouse_entered.connect(_look.bind(id))
		add_child(b)
		_stars[id] = b
	_prev = _corner("<", -1)
	_next = _corner(">", 1)
	_bar()
	_leaf = Control.new()
	_leaf.mouse_filter = MOUSE_FILTER_IGNORE
	_leaf.visible = false
	_leaf.draw.connect(_fold)
	add_child(_leaf)
	resized.connect(_lay)
	while page < Stars.PAGES.size() - 1 and Stars.done(page, progress.perks) and not Edition.demo():
		page += 1
	_lay()
	first = _stars[_easy()]
	_look(first.name)



func _line(big: int, c: Color, f: Font = null) -> Label:
	var l: Label = Kit.text(self, "", big, c, f)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = MOUSE_FILTER_IGNORE
	l.add_theme_color_override("font_outline_color", Color("120f38"))
	l.add_theme_constant_override("outline_size", 6)
	return l


func _corner(words: String, by: int) -> Button:
	var b: Button = Kit.button(self, words, flip.bind(by))
	b.name = "prev" if by < 0 else "next"
	b.add_theme_font_size_override("font_size", 30)
	return b



func _easy() -> String:
	var here: Array = Stars.ALL.keys().filter(func(id: String) -> bool: return Stars.page(id) == page)
	for id: String in here:
		if Stars.open(id, progress.perks) and progress.perk_price(id) >= 0:
			return id
	return here[0]


func _input(e: InputEvent) -> void:
	if not is_visible_in_tree() or not e.is_pressed() or e.is_echo():
		return
	var by: int = 0
	if e is InputEventJoypadButton:
		by = {JOY_BUTTON_LEFT_SHOULDER: -1, JOY_BUTTON_RIGHT_SHOULDER: 1}.get((e as InputEventJoypadButton).button_index, 0)
	elif e is InputEventKey:
		by = {KEY_Q: -1, KEY_PAGEUP: -1, KEY_E: 1, KEY_PAGEDOWN: 1}.get((e as InputEventKey).physical_keycode, 0)
	if by != 0:
		get_viewport().set_input_as_handled()
		flip(by)



func flip(by: int) -> void:
	if _turn >= 0.0 or page + by < 0 or page + by >= Stars.PAGES.size():
		return
	var img: Image = get_viewport().get_texture().get_image() if DisplayServer.get_name() != "headless" else null
	_shot = ImageTexture.create_from_image(img) if img != null else null
	page += by
	_told = ""
	_way = by
	_turn = 0.0 if _shot != null else -1.0
	_leaf.visible = _shot != null
	Sfx.play("whoosh", 1.5, -7.0)
	_now = _easy()
	_lay()
	_leaf.queue_redraw()
	if Stars.opened(page, progress.perks):
		_stars[_now].grab_focus()
	else:
		(_prev if _prev.visible else _next).grab_focus()



func _bar() -> void:
	var p: = PanelContainer.new()
	p.name = "bar"
	p.mouse_filter = MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", Kit.box(Color("15123fea"), Color("6f66c4"), 2, 6, Vector2(16, 8)))
	add_child(p)
	var h: HBoxContainer = Kit.row(p, 14)
	_icon = Kit.icon(h, "zed", 56)
	var c: VBoxContainer = Kit.col(h, -2)
	c.size_flags_horizontal = SIZE_EXPAND_FILL
	c.size_flags_vertical = SIZE_SHRINK_CENTER
	var top: HBoxContainer = Kit.row(c, 12)
	_name = Kit.text(top, "", 24, Kit.PAPER, Kit.bold)
	_pips = Control.new()
	_pips.mouse_filter = MOUSE_FILTER_IGNORE
	_pips.size_flags_vertical = SIZE_SHRINK_CENTER
	_pips.draw.connect(_beads)
	top.add_child(_pips)
	_steps = Kit.text(top, "", 20, Kit.PAPER, Kit.bold)
	_steps.size_flags_vertical = SIZE_SHRINK_CENTER
	_what = Kit.text(c, "", 19, Kit.TEAL)
	var r: VBoxContainer = Kit.col(h, -2)
	r.size_flags_vertical = SIZE_SHRINK_CENTER
	r.custom_minimum_size.x = 230
	_price = Kit.text(r, "", 26, Kit.TEAL, Kit.bold)
	_hint = Kit.text(r, "", 16, Kit.SOFT)
	for l: Label in [_price, _hint]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_dim = Kit.button(self, "Take back my stars", _start_over)
	_dim.mouse_exited.connect(_calm)
	_dim.focus_exited.connect(_calm)
	_dim.focus_entered.connect(func() -> void: _hint.text = "Get every Z back")


func _lay() -> void:
	_at = ((size - SIZE) * 0.5).floor()
	_big = maxf(1.0, maxf(size.x / SIZE.x, size.y / SIZE.y)) * 1.06
	var free: bool = Stars.opened(page, progress.perks)
	for id: String in _stars:
		_stars[id].visible = free and Stars.page(id) == page
		(_stars[id] as Button).position = _at + Stars.place(id) - Vector2(21, 21)
		(_stars[id] as Button).size = Vector2(42, 42)
	for f: String in _names:
		var wide: float = 320.0 if f in ["book", "owl"] else 370.0
		_names[f].visible = (Stars.PAGES[page][3] as Array).has(f)
		_names[f].position = _at + (Stars.FIGURES[f][1] as Vector2) + Vector2(0, {"book": -20.0, "owl": 166.0, "clock": 237.0, "pillow": 242.0}.get(f, 242.0 if page == 0 or Stars.FIGURES[f][1].y < 200.0 else 252.0))
		_names[f].size = Vector2(wide, 20)
	var bar: Control = get_node("bar")
	bar.position = _at + Vector2(210, 622)
	bar.size = Vector2(860, 80)
	_dim.size = Vector2(maxf(150.0, _dim.get_combined_minimum_size().x), 44)
	_dim.position = _at + Vector2(1238.0 - _dim.size.x, 663)
	_title.position = _at + Vector2(340, 4 if page == 0 else 14)
	_title.size = Vector2(600, 30)
	_prev.position = _at + Vector2(6, 290)
	_next.position = _at + Vector2(1228, 290)
	_prev.size = Vector2(46, 92)
	_next.size = Vector2(46, 92)
	_prev.visible = page > 0
	_next.visible = page < Stars.PAGES.size() - 1
	_leaf.size = size
	_words()
	queue_redraw()



func tell(words: String) -> void:
	_told = words
	_words()


func _calm() -> void:
	if _sure:
		_sure = false
		_dim.text = "Take back my stars"


func _start_over() -> void:
	if progress.perks.is_empty():
		Sfx.play("no", 1.0, -4.0)
		return
	if not _sure:
		_sure = true
		_dim.text = "Sure?"
		return
	_calm()
	progress.dim()
	Sfx.play("whoosh", 0.6, -2.0)
	spent.emit()
	page = 0
	_now = _easy()
	_lay()


func _look(id: String) -> void:
	_now = id
	_words()


func _words() -> void:
	for f: String in _names:
		_names[f].text = "%s  %d%%" % [Stars.FIGURES[f][0], roundi(Stars.lit(f, progress.perks) * 100.0)] if _shut(f) == false else "In the full game"
	var free: bool = Stars.opened(page, progress.perks)
	var n: Vector2i = Stars.count(page, progress.perks)
	_title.text = "The Night Sky, %d of %d:  %s" % [page + 1, Stars.PAGES.size(), Stars.PAGES[page][0]]
	_story.text = _told if not _told.is_empty() else Stars.PAGES[page][1] if free else "This page only comes in the full game." if Edition.demo() else "The pages stick together. Light two stars in five on page %d and this one comes loose." % page
	_story.add_theme_color_override("font_color", Kit.GOLD if not _told.is_empty() else Kit.PAPER)
	_story.add_theme_font_size_override("font_size", 16 if page == 0 else 21)
	_story.position = _at + (Vector2(300, 33) if page == 0 else Vector2(452, 76))
	_story.size = Vector2(680, 22) if page == 0 else Vector2(376, 150)
	_dim.visible = free and not progress.perks.is_empty()
	for f: String in _names:
		_names[f].visible = free and (Stars.PAGES[page][3] as Array).has(f)
	if not free:
		var was: Vector2i = Stars.count(page - 1, progress.perks)
		_icon.texture = Kit.pic("page")
		_name.text = "Not yet"
		_steps.text = ""
		_pips.visible = false
		_what.text = "In the full game" if Edition.demo() else "Stars on page %d: %d of %d" % [page, was.x, was.y]
		_price.text = ""
		_hint.text = ""
		return
	if _now.is_empty():
		return
	var s: Array = Stars.ALL[_now]
	var have: int = int(progress.perks.get(_now, 0))
	var cost: int = progress.perk_price(_now)
	var open: bool = Stars.open(_now, progress.perks)
	_icon.texture = Kit.pic(s[6])
	_name.text = s[1]
	var many: bool = int(s[3]) > 1
	_pips.visible = many
	_pips.custom_minimum_size = Vector2(24.0 * int(s[3]), 16)
	_pips.queue_redraw()
	_steps.text = "" if not many else "Max level" if cost < 0 else "Level %d of %d" % [have, s[3]]
	_steps.add_theme_color_override("font_color", Kit.GOLD if cost < 0 else Kit.PAPER)
	_what.text = s[2] + (" each level" if many else "")
	_price.text = ("Maxed" if many else "Lit") if cost < 0 else "%d Zs" % cost
	_price.add_theme_color_override("font_color", Kit.GOLD if cost < 0 else Kit.TEAL if open and cost <= progress.zs else Kit.SOFT)
	if cost < 0 and n.x >= n.y:
		_price.text = "Page finished"
		_hint.text = "The end. The moon says thank you" if page == Stars.PAGES.size() - 1 else "In the full game there are more" if Edition.demo() else "Turn the page"
		return
	_hint.text = (Stars.FIGURES[s[0]][4] if Stars.lit(s[0], progress.perks) >= 1.0 else "") if cost < 0 else "In the full game" if _shut(s[0]) else "Light a star next to it first" if not open else "Not enough Zs yet" if cost > progress.zs else ("Press" if LocalInput.on_pad else "Click") + (" for level %d" % (have + 1) if many else " to light it")
	var save_for: Array = progress.goal_line(progress.pinned) if progress.pinned.begins_with("hero:") else []
	if not save_for.is_empty() and cost >= 0 and open and cost <= progress.zs:
		_hint.text = "Saving for %s: %d of %d Zs" % [Db.hero(save_for[4])["name"], progress.zs, save_for[2]]
		if _spend_ok == "!" + _now:
			_price.text = "Spends %s's Zs. Press again" % Db.hero(save_for[4])["name"]


func _shut(f: String) -> bool:
	return Edition.demo() and not Stars.DEMO.has(f)


var _spend_ok: String = ""


func _light(id: String) -> void:
	_look(id)
	var save_for: Array = progress.goal_line(progress.pinned) if progress.pinned.begins_with("hero:") else []
	var cost: int = progress.perk_price(id)
	if not save_for.is_empty() and cost >= 0 and cost <= progress.zs and progress.zs - cost < int(save_for[2]) and _spend_ok != id:
		_spend_ok = "!" + id
		_words()
		_spend_ok = id
		Sfx.play("click", 0.8, -6.0)
		return
	_spend_ok = ""
	if not progress.buy_perk(id):
		Sfx.play("no", 1.0, -4.0)
		return
	_pop[id] = 0.0
	Sfx.play("item", 1.0 + 0.09 * int(progress.perks[id]), -4.0)
	if Stars.lit(Stars.figure(id), progress.perks) >= 1.0:
		Sfx.play("evolve", 1.1, -4.0)
	if Stars.done(page, progress.perks):
		Sfx.play("win", 1.0, -3.0)
	spent.emit()
	_words()


func _process(delta: float) -> void:
	_t += delta
	for id: String in _pop.keys():
		_pop[id] += delta
		if _pop[id] > 0.8:
			_pop.erase(id)
	if _turn >= 0.0:
		_turn += delta / TURN
		if _turn >= 1.0:
			_turn = -1.0
			_shot = null
			_leaf.visible = false
		_leaf.queue_redraw()
	if _next.visible and Stars.done(page, progress.perks):
		_next.modulate = Color.WHITE.lerp(Color(1.5, 1.35, 0.8), 0.5 + 0.5 * sin(_t * 4.0))
	else:
		_next.modulate = Color.WHITE
	queue_redraw()




func _draw() -> void:
	draw_texture_rect(_papers[page], Rect2(_at + MOON * (1.0 - _big), SIZE * _big), false)
	_book()
	var mine: Dictionary = progress.perks
	var free: bool = Stars.opened(page, mine)
	for f: String in Stars.PAGES[page][3]:
		var on: float = Stars.lit(f, mine)
		var pic: Texture2D = _pics[f]
		var c: = Color(1, 1, 1, 0.13 if _shut(f) or not free else lerpf(0.3, 0.95, sqrt(on)))
		if on >= 1.0:
			c = Color(1.18, 1.18, 1.18, 0.95 + 0.05 * sin(_t * 2.0))
		draw_texture_rect(pic, Rect2(_at + (Stars.FIGURES[f][1] as Vector2), pic.get_size() * 0.5), false, c)
	if not free:
		return
	var here: Array = Stars.ALL.keys().filter(func(id: String) -> bool: return Stars.page(id) == page and not _shut(Stars.figure(id)))
	for id: String in here:
		for o: String in Stars.ALL[id][7]:
			if o.is_empty() or o < id:
				_thread(id, o)
	for id: String in here:
		_star(id)



func _book() -> void:
	var mid: float = _at.x + MOON.x
	for y: Vector2 in [Vector2(0, _at.y + MOON.y - 90.0), Vector2(size.y, _at.y + MOON.y + 90.0)]:
		var dark: = Color(0.02, 0.01, 0.08, 0.38)
		var none: = Color(dark, 0.0)
		for s: float in [-1.0, 1.0]:
			draw_polygon(PackedVector2Array([Vector2(mid, y.x), Vector2(mid + 46.0 * s, y.x), Vector2(mid, y.y)]), PackedColorArray([dark, none, none]))
		draw_polyline_colors(PackedVector2Array([Vector2(mid, y.x), Vector2(mid, y.y)]), PackedColorArray([Color(dark, 0.6), none]), 1.5)
	var last: int = Stars.PAGES.size() - 1
	for side: int in 2:
		for k: int in 2 + 3 * (page if side == 0 else last - page):
			var x: float = 1.5 + k * 2.6
			draw_line(Vector2(x if side == 0 else size.x - x, 3 + k), Vector2(x if side == 0 else size.x - x, size.y - 3 - k), Color("f3e3c0", 0.62 if k % 2 == 0 else 0.3), 1.3)
	var r: = Rect2(34, 10, size.x - 68, size.y - 20)
	draw_rect(r, Color("f3dfae", 0.2), false, 1.4)
	for c: Vector2 in [r.position, r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y)]:
		var to: Vector2 = (r.get_center() - c).sign()
		draw_polyline(PackedVector2Array([c + to * Vector2(26, 0), c + to * Vector2(17, 17), c + to * Vector2(0, 26)]), Color("f3dfae", 0.34), 1.4, true)
		draw_circle(c + to * 8.0, 2.4, Color("f3dfae", 0.45))



func _fold() -> void:
	if _turn < 0.0 or _shot == null:
		return
	var t: float = smoothstep(0.0, 1.0, minf(1.0, _turn / 0.86))
	var gone: float = 1.0 - smoothstep(0.86, 1.0, _turn)
	var mid: float = _at.x + MOON.x
	var wide: float = size.x - mid if _way > 0 else mid
	var other: float = size.x - wide

	var u0: float = 0.0 if _way > 0 else mid / size.x
	_leaf.draw_texture_rect_region(_shot, Rect2(0.0 if _way > 0 else mid, 0, other, size.y), Rect2(u0 * _shot.get_width(), 0, other / size.x * _shot.get_width(), _shot.get_height()), Color(1, 1, 1, gone))
	var n: int = 26
	var x: float = 0.0
	var z: float = 0.0
	var paper: Texture2D = _papers[page]
	var cy: float = size.y * 0.5
	for k: int in n:
		var u: float = float(k) / n
		var a: float = clampf(t * PI + 1.1 * sin(t * PI) * (0.5 - u), 0.0, PI)
		var x2: float = x + cos(a) * wide / n
		var z2: float = z + sin(a) * wide / n
		var h1: float = cy * (1.0 + z / size.x * 0.36)
		var h2: float = cy * (1.0 + z2 / size.x * 0.36)
		var pts: = PackedVector2Array([Vector2(mid + x * _way, cy - h1), Vector2(mid + x2 * _way, cy - h2), Vector2(mid + x2 * _way, cy + h2), Vector2(mid + x * _way, cy + h1)])
		var front: bool = cos(a) > 0.0
		var lit: float = 0.55 + 0.45 * absf(cos(a))
		var c: = Color(lit, lit, lit, gone)
		if absf(x2 - x) > 0.05:
			var ua: float = (mid + _way * u * wide) / size.x if front else (mid - _way * u * wide) / size.x
			var ub: float = (mid + _way * (u + 1.0 / n) * wide) / size.x if front else (mid - _way * (u + 1.0 / n) * wide) / size.x
			_leaf.draw_polygon(pts, PackedColorArray([c, c, c, c]), PackedVector2Array([Vector2(ua, 0), Vector2(ub, 0), Vector2(ub, 1), Vector2(ua, 1)]), _shot if front else paper)
		x = x2
		z = z2
	for k: int in 6:
		_leaf.draw_line(Vector2(mid + x * _way + _way * k * 4.0, 0), Vector2(mid + x * _way + _way * k * 4.0, size.y), Color(0, 0, 0.05, 0.16 * (1.0 - k / 6.0) * sin(t * PI)), 5.0)



func _thread(id: String, o: String) -> void:
	var b: Vector2 = _at + Stars.place(id)
	var a: Vector2 = _at + Stars.place(o) if not o.is_empty() else _at + MOON + (Stars.place(id) - MOON).normalized() * 96.0
	var way: Vector2 = (b - a).normalized()
	b -= way * 15.0
	a += way * (15.0 if not o.is_empty() else 0.0)
	if a.distance_to(b) < 4.0 or (b - a).dot(way) < 0.0:
		return
	var mine: Dictionary = progress.perks
	var on_a: bool = o.is_empty() or int(mine.get(o, 0)) > 0
	var on_b: bool = int(mine.get(id, 0)) > 0
	var col: Color = Stars.FIGURES[Stars.figure(id)][3]
	if on_a and on_b:
		draw_line(a, b, Color(col, 0.28), 7.0, true)
		draw_line(a, b, Color(col.lightened(0.55), 0.95), 2.0, true)
		var k: float = fposmod(_t * 0.35 + b.x * 0.01, 1.0)
		draw_circle(a.lerp(b, k), 2.6, Color(1, 1, 1, sin(k * PI)))
	else:
		draw_dashed_line(a, b, Color(1, 0.96, 0.86, 0.6 if on_a or on_b else 0.24), 1.6, 6.0, true, true)


func _star(id: String) -> void:
	var at: Vector2 = _at + Stars.place(id)
	var s: Array = Stars.ALL[id]
	var have: int = int(progress.perks.get(id, 0))
	var full: float = float(have) / int(s[3])
	var open: bool = Stars.open(id, progress.perks)
	var rule: bool = int(s[3]) == 1
	var col: Color = Stars.FIGURES[s[0]][3]
	var r: float = (15.0 if rule else 11.5) + 1.2 * sin(_t * 2.3 + at.x) * float(have > 0)
	if _pop.has(id):
		var k: float = _pop[id] / 0.8
		r *= 1.0 + 0.9 * sin(minf(1.0, k * 1.6) * PI) * (1.0 - k)
		draw_arc(at, 14.0 + 46.0 * k, 0, TAU, 40, Color(col.lightened(0.4), 1.0 - k), 3.0 * (1.0 - k) + 0.5, true)
	draw_circle(at, 15.0 if rule else 12.0, Color("14113c", 0.8))
	if have > 0:
		for k: int in 3:
			draw_circle(at, r * (1.2 + 0.4 * k), Color(col, 0.1 + 0.08 * full))
	var ink: Color = col.lightened(0.62) if have > 0 else Color("fff3d8") if open else DARK
	var pts: PackedVector2Array = _points(at, r, 8 if rule else 5)
	if have > 0:
		draw_colored_polygon(pts, col.lerp(ink, 0.35 + 0.65 * full))
	elif open and progress.perk_price(id) <= progress.zs:
		draw_colored_polygon(pts, Color(1, 0.95, 0.8, 0.22 + 0.16 * sin(_t * 3.4)))
	pts.append(pts[0])
	draw_polyline(pts, Color(ink, 1.0 if have > 0 or open else 0.75), 1.8, true)
	if id == _now:
		for k: int in 4:
			var a: float = _t * 0.5 + k * PI / 2.0
			draw_arc(at, 25.0 + sin(_t * 4.0), a, a + 0.95, 10, Kit.GOLD, 2.6, true)
	if int(s[3]) > 1:
		var n: int = int(s[3])
		var from: float = PI * 0.5 + GAP
		var each: float = (TAU - GAP * 2.0) / n
		for k: int in n:
			var a: float = from + each * k + 0.07
			var b: float = from + each * (k + 1) - 0.07
			draw_arc(at, 19.5, a - 0.03, b + 0.03, 10, Color("14113c", 0.9), 7.0, true)
			draw_arc(at, 19.5, a, b, 10, (Kit.GOLD if have >= n else col.lightened(0.45)) if k < have else Color(ink, 0.42 if open or have > 0 else 0.22), 4.4 if k < have else 2.4, true)
		var words: String = "MAX" if have >= n else "%d/%d" % [have, n]
		var plate: = Rect2(at + Vector2(-17, 13), Vector2(34, 16))
		draw_style_box(_plate(have >= n, open or have > 0), plate)
		draw_string(Kit.bold, plate.position + Vector2(0, 13), words, HORIZONTAL_ALIGNMENT_CENTER, 34, 14, Kit.INK if have >= n else Kit.PAPER if open or have > 0 else Color(Kit.PAPER, 0.55))



func _plate(full: bool, near: bool) -> StyleBoxFlat:
	var key: int = int(full) * 2 + int(near)
	if not _plates.has(key):
		var b: = StyleBoxFlat.new()
		b.bg_color = Kit.GOLD if full else Color("15123f", 0.94)
		b.border_color = Color("fff3c0") if full else Color("8f86e6", 1.0 if near else 0.4)
		b.set_border_width_all(1)
		b.set_corner_radius_all(7)
		_plates[key] = b
	return _plates[key]



func _beads() -> void:
	if _now.is_empty():
		return
	var n: int = int(Stars.ALL[_now][3])
	var have: int = int(progress.perks.get(_now, 0))
	for k: int in n:
		var at: = Vector2(10.0 + 24.0 * k, 8.0)
		_pips.draw_circle(at, 9.0, Kit.INK)
		_pips.draw_circle(at, 7.0, (Kit.GOLD if have >= n else Kit.TEAL) if k < have else Color("3a3570"))
		if k == have and Stars.open(_now, progress.perks):
			_pips.draw_arc(at, 7.0, 0, TAU, 20, Kit.PAPER, 1.8, true)


static func _points(at: Vector2, r: float, n: int) -> PackedVector2Array:
	var out: PackedVector2Array = []
	for k: int in n * 2:
		var a: float = - PI / 2.0 + PI * k / n
		var far: float = r if k % 2 == 0 else r * (0.5 if n == 5 else 0.62)
		if n == 8 and k % 4 == 2:
			far = r * 0.78
		out.append(at + Vector2(cos(a), sin(a)) * far)
	return out
