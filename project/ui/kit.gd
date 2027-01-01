class_name Kit
extends RefCounted


const INK: = Color("120a1c")
const GLASS: = Color(0.175, 0.185, 0.36, 0.95)
const RIM: = Color("a87a34")
const PAPER: = Color("fbf4e0")
const SOFT: = Color("b8bce0")
const GOLD: = Color("ffc93c")
const PINK: = Color("ff5f8f")
const TEAL: = Color("5fe3d0")

static var fat: Font = preload("res://fonts/GermaniaOne-Regular.ttf")
static var plain: Font = preload("res://fonts/Jersey15-Regular.ttf")
static var bold: Font = preload("res://fonts/Jersey15-Regular.ttf")


static var _pics: Dictionary = {}


static var _frames: Dictionary = {}



static func box(c: Color, edge: Color = RIM, w: int = 2, _r: int = 0, pad: Vector2 = Vector2(16, 12), _slant: float = 0.0) -> StyleBoxTexture:
	if edge.a > 0.0 and edge.a < 0.5 and edge.s < 0.1:
		edge = RIM
	var key: String = "%s %s %d" % [c.to_html(), edge.to_html(), w]
	if not _frames.has(key):
		_frames[key] = _frame(c, edge, w)
	var s: = StyleBoxTexture.new()
	s.texture = _frames[key]
	s.set_texture_margin_all(16.0 if w > 0 else 4.0)
	s.content_margin_left = pad.x
	s.content_margin_right = pad.x
	s.content_margin_top = pad.y
	s.content_margin_bottom = pad.y
	return s


static func _frame(c: Color, edge: Color, w: int) -> ImageTexture:
	var n: int = 24
	var im: = Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
	var rim: int = 0 if w <= 0 or edge.a <= 0.0 else 1 if w <= 2 else 2
	for y: int in n:
		for x: int in n:
			var ex: int = mini(x, n - 1 - x)
			var ey: int = mini(y, n - 1 - y)
			var d: int = mini(ex, ey)
			var out: Color = c
			if rim > 0:
				if ex + ey < 2:
					out = Color(0, 0, 0, 0)
				elif d == 0 or ex + ey == 2:
					out = INK
				elif d <= rim or ex + ey <= rim + 2:
					out = edge.lightened(0.45) if y <= rim else edge.darkened(0.35) if y >= n - 1 - rim else edge
				elif d == rim + 1:
					out = INK if c.a > 0.3 else Color(0, 0, 0, 0)
				elif d == rim + 2 and c.a > 0.3:
					out = c.lightened(0.14) if y < n / 2 else c.darkened(0.14)
			im.set_pixel(x, y, out)
	im.resize(n * 2, n * 2, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(im)


static func theme() -> Theme:
	var t: = Theme.new()
	t.default_font = plain
	t.default_font_size = 23
	t.set_color("font_color", "Label", PAPER)
	for k: String in ["Button", "CheckButton", "OptionButton"]:
		t.set_font("font", k, bold)
		t.set_font_size("font_size", k, 25)
		t.set_color("font_color", k, PAPER)
		t.set_color("font_hover_color", k, Color.WHITE)
		t.set_color("font_focus_color", k, Color.WHITE)
		t.set_color("font_pressed_color", k, GOLD)
		t.set_color("font_hover_pressed_color", k, GOLD)
		t.set_color("font_disabled_color", k, Color(1, 1, 1, 0.35))
	t.set_stylebox("normal", "Button", box(Color("3c4488"), Color("d8a83c"), 2, 5, Vector2(20, 9), 0.12))
	t.set_stylebox("hover", "Button", box(Color("5a68c8"), Color("ffe07a"), 2, 5, Vector2(20, 9), 0.12))
	t.set_stylebox("pressed", "Button", box(Color("2c3266"), GOLD, 2, 5, Vector2(20, 9), 0.12))
	t.set_stylebox("disabled", "Button", box(Color("33334a"), Color("5a5a70"), 2, 5, Vector2(20, 9), 0.12))
	var f: StyleBoxTexture = box(Color(0, 0, 0, 0), GOLD, 3, 6, Vector2(20, 9), 0.12)
	f.set_expand_margin_all(3)
	t.set_stylebox("focus", "Button", f)
	for s: String in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
		t.set_stylebox(s, "CheckButton", box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 3, Vector2(4, 3)))
	t.set_stylebox("focus", "CheckButton", box(Color(1, 1, 1, 0.06), GOLD, 2, 4, Vector2(4, 3)))
	for st: String in ["normal", "hover", "pressed", "focus"]:
		t.set_stylebox(st, "OptionButton", box(Color("3c4488"), GOLD if st == "focus" else Color("d8a83c"), 2, 0, Vector2(14, 4)))
	t.set_stylebox("panel", "PopupMenu", box(GLASS, Color("d8a83c"), 2, 0, Vector2(10, 8)))
	t.set_font_size("font_size", "PopupMenu", 23)
	t.set_stylebox("slider", "HSlider", box(Color(1, 1, 1, 0.15), Color(0, 0, 0, 0), 0, 4, Vector2(4, 4)))
	t.set_stylebox("grabber_area", "HSlider", box(PINK, Color(0, 0, 0, 0), 0, 4, Vector2(4, 4)))
	t.set_stylebox("grabber_area_highlight", "HSlider", box(GOLD, Color(0, 0, 0, 0), 0, 4, Vector2(4, 4)))
	t.set_stylebox("panel", "PanelContainer", box(GLASS))
	t.set_constant("separation", "HBoxContainer", 10)
	t.set_constant("separation", "VBoxContainer", 8)
	return t


static func text(parent: Node, words: String, size: int = 19, c: Color = PAPER, f: Font = null) -> Label:
	var l: = Label.new()
	l.text = words
	l.add_theme_font_size_override("font_size", size if f == fat else int(size * 1.24))
	l.add_theme_color_override("font_color", c)
	if f != null:
		l.add_theme_font_override("font", f)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if parent != null:
		parent.add_child(l)
	return l


static func wrap(parent: Node, words: String, size: int = 18, c: Color = PAPER) -> Label:
	var l: Label = text(parent, words, size, c)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l



static func shout(parent: Node, words: String, size: int = 34, c: Color = PAPER) -> Label:
	var l: Label = text(parent, words, size, c, fat)
	l.add_theme_constant_override("outline_size", maxi(6, size / 5))
	l.add_theme_color_override("font_outline_color", INK)
	l.add_theme_constant_override("line_spacing", -4)
	return l


static func col(parent: Node, gap: int = 8) -> VBoxContainer:
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(v)
	return v


static func row(parent: Node, gap: int = 10) -> HBoxContainer:
	var h: = HBoxContainer.new()
	h.add_theme_constant_override("separation", gap)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(h)
	return h


static func panel(parent: Node, edge: Color = RIM, pad: Vector2 = Vector2(16, 12)) -> PanelContainer:
	var p: = PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(GLASS, edge, 2, 0, pad))
	parent.add_child(p)
	return p


static func push(parent: Node) -> Control:
	var c: = Control.new()
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(c)
	return c


static func button(parent: Node, words: String, go: Callable, big: bool = false) -> Button:
	var b: = Button.new()
	b.text = words
	if big:
		b.add_theme_font_override("font", fat)
		b.add_theme_font_size_override("font_size", 36)
		b.add_theme_color_override("font_color", PAPER)
		for c: String in ["font_hover_color", "font_focus_color", "font_pressed_color"]:
			b.add_theme_color_override(c, Color.WHITE)
		b.add_theme_constant_override("outline_size", 6)
		b.add_theme_color_override("font_outline_color", INK)
		b.add_theme_stylebox_override("normal", box(Color("c8283c"), GOLD, 3, 7, Vector2(26, 10), 0.12))
		b.add_theme_stylebox_override("hover", box(Color("ea4450"), Color("fff0a0"), 3, 7, Vector2(26, 10), 0.12))
		b.add_theme_stylebox_override("pressed", box(Color("8e1a30"), GOLD, 3, 7, Vector2(26, 10), 0.12))
	b.pressed.connect(func() -> void:
		Sfx.play("click", 1.0, -6.0)
		go.call())
	feel(b)
	if parent != null:
		parent.add_child(b)
	return b



static func feel(b: Control) -> void:
	b.resized.connect(func() -> void: b.pivot_offset = b.size * 0.5)
	b.mouse_entered.connect(func() -> void:
		if not (b is Button and (b as Button).disabled):
			b.grab_focus())
	b.focus_entered.connect(func() -> void:
		Sfx.play("hover", 1.0, -14.0)
		b.pivot_offset = b.size * 0.5
		b.create_tween().tween_property(b, "scale", Vector2.ONE * 1.035, 0.07))
	b.focus_exited.connect(func() -> void: b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.09))



static func fill(r: int) -> Color:
	return [Color("50506a"), Color("1f6a3a"), Color("1a55b0"), Color("a4500e"), Color("6a2aa4"), Color("7c1228"), Color("3c7f96")][r]



static func dots(parent: Node, rare: int) -> void:
	if rare < 0 or rare > 6 or not Options.get_value("dots"):
		return
	var c: = Control.new()
	c.custom_minimum_size = Vector2(15.0 * (rare + 1) if rare <= 3 else 17.0, 16)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:
		var col: Color = Db.RARITY_COLOR[rare]
		var m: = Vector2(8, 8)
		if rare == 4:
			var star: = PackedVector2Array()
			for k: int in 10:
				star.append(m + Vector2.UP.rotated(k * PI / 5.0) * (8.0 if k % 2 == 0 else 3.6))
			c.draw_colored_polygon(star, col)
		elif rare == 5:
			c.draw_colored_polygon(PackedVector2Array([m + Vector2(-7, -6), m + Vector2(7, -6), m + Vector2(0, 7)]), col)
		elif rare == 6:
			c.draw_arc(m, 5.5, 0, TAU, 20, col, 3.0)
		else:
			for k: int in rare + 1:
				var at: = Vector2(7.0 + 15.0 * k, 8)
				c.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -7), at + Vector2(6, 0), at + Vector2(0, 7), at + Vector2(-6, 0)]), col))
	parent.add_child(c)


static func icon(parent: Node, id: String, size: float = 48.0) -> TextureRect:
	var t: = TextureRect.new()
	t.texture = pic(id)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(size, size)
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if size < 72.0 else CanvasItem.TEXTURE_FILTER_NEAREST
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if parent != null:
		parent.add_child(t)
	return t


static func pic(id: String) -> Texture2D:
	var file: String = {"crackers": "cracker", "spoon": "spoonpic", "banana": "bananas"}.get(id, id)
	if not _pics.has(file):
		var i: int = Db.at(Db.ITEMS, id)
		_pics[file] = load("res://art/ui/icons/%s.png" % (str(Db.ITEMS[i].get("pic", file)) if i >= 0 else file))
	return _pics[file]


static func clock(t: float) -> String:
	return "%d:%02d" % [int(t) / 60, int(t) % 60]


static func many(n: float) -> String:
	if n >= 999950000000.0:
		return "%.1fT" % (n / 1.0e12)
	if n >= 999950000.0:
		return "%.1fB" % (n / 1.0e9)
	if n >= 999950.0:
		return "%.1fM" % (n / 1.0e6)
	if n >= 10000.0:
		return "%.1fk" % (n / 1000.0)
	return str(int(n))
