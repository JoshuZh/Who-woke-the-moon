extends RefCounted


const GREEN: = Color("5fd068")
const RED: = Color("ff6a5a")
const BLUE: = Color("5aa8ff")
const YELLOW: = Color("ffd84a")
const GREY: = Color("8c90b4")
const FACE: PackedInt32Array = [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_X, JOY_BUTTON_Y]


static func width(code: int, r: float) -> float:
	if code in FACE or code in [JOY_BUTTON_LEFT_STICK, JOY_BUTTON_RIGHT_STICK]:
		return 2.0 * r
	if code in [JOY_BUTTON_BACK, JOY_BUTTON_START]:
		return 1.8 * r
	if code in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER, Options.TRIG_L, Options.TRIG_R]:
		return 2.6 * r
	return maxf(2.0 * r, Kit.bold.get_string_size(Options.pad_name(code), HORIZONTAL_ALIGNMENT_LEFT, -1, int(r * 1.1)).x + r)


static func draw(ci: CanvasItem, mid: Vector2, code: int, r: float, alpha: float = 1.0) -> void:
	var fam: String = LocalInput.family
	var ink: Color = Color(Kit.INK, alpha)
	var paper: Color = Color(Kit.PAPER, alpha)
	if code in FACE:
		var k: int = FACE.find(code)
		var tint: Color = [GREEN, RED, BLUE, YELLOW][k] if fam == "xbox" else Color(0.94, 0.94, 0.98) if fam == "ps" else GREY
		ci.draw_circle(mid, r, ink)
		ci.draw_circle(mid, r - 2.0, Color(Color("2c3060") if fam == "ps" else tint.darkened(0.55), alpha))
		if fam == "ps":
			var w: float = maxf(2.0, r * 0.18)
			var s: float = r * 0.48
			var c: Color = Color([Color("7fc8ff"), Color("ff7a8a"), Color("ff9ad8"), Color("6fe0b0")][k], alpha)
			match code:
				JOY_BUTTON_A:
					ci.draw_line(mid + Vector2(- s, - s), mid + Vector2(s, s), c, w)
					ci.draw_line(mid + Vector2(- s, s), mid + Vector2(s, - s), c, w)
				JOY_BUTTON_B:
					ci.draw_arc(mid, s * 1.05, 0.0, TAU, 24, c, w)
				JOY_BUTTON_X:
					ci.draw_rect(Rect2(mid - Vector2(s, s) * 0.9, Vector2(s, s) * 1.8), c, false, w)
				_:
					ci.draw_polyline([mid + Vector2(0, - s * 1.05), mid + Vector2(s * 1.05, s * 0.75), mid + Vector2(- s * 1.05, s * 0.75), mid + Vector2(0, - s * 1.05)], c, w)
			return
		_letter(ci, mid, Options.pad_name(code), r * 1.3, Color(tint.lightened(0.15), alpha), ink)
		return
	if code in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER, Options.TRIG_L, Options.TRIG_R]:
		var half: Vector2 = Vector2(1.3 * r, 0.72 * r)
		var box: Rect2 = Rect2(mid - half, half * 2.0)
		ci.draw_rect(box.grow(2.0), ink)
		ci.draw_rect(box, Color(Color("3a3f78"), alpha))
		if code >= Options.TRIG_L:
			ci.draw_arc(mid + Vector2(0, - half.y + 1.0), half.x - 1.0, PI, TAU, 16, Color(Kit.SOFT, alpha), 2.0)
		_letter(ci, mid, Options.pad_name(code), r * 1.35, paper, ink)
		return
	if code in [JOY_BUTTON_LEFT_STICK, JOY_BUTTON_RIGHT_STICK]:
		ci.draw_circle(mid, r, ink)
		ci.draw_circle(mid, r - 2.0, Color(Color("3a3f78"), alpha))
		ci.draw_circle(mid, r * 0.55, Color(Color("23264a"), alpha))
		_letter(ci, mid + Vector2(0, - r * 0.05), "L" if code == JOY_BUTTON_LEFT_STICK else "R", r * 1.0, paper, ink)
		ci.draw_colored_polygon([mid + Vector2(- r * 0.3, r * 0.62), mid + Vector2(r * 0.3, r * 0.62), mid + Vector2(0, r * 0.95)], paper)
		return
	if code in [JOY_BUTTON_BACK, JOY_BUTTON_START]:
		var half: Vector2 = Vector2(0.9 * r, 0.62 * r)
		ci.draw_rect(Rect2(mid - half, half * 2.0).grow(2.0), ink)
		ci.draw_rect(Rect2(mid - half, half * 2.0), Color(Color("3a3f78"), alpha))
		if code == JOY_BUTTON_START:
			for i: int in 3:
				var y: float = mid.y + (i - 1) * r * 0.32
				ci.draw_line(Vector2(mid.x - r * 0.45, y), Vector2(mid.x + r * 0.45, y), paper, 2.0)
		else:
			ci.draw_rect(Rect2(mid + Vector2(- r * 0.5, - r * 0.32), Vector2(r * 0.55, r * 0.42)), paper, false, 2.0)
			ci.draw_rect(Rect2(mid + Vector2(- r * 0.15, - r * 0.05), Vector2(r * 0.55, r * 0.42)), paper, false, 2.0)
		return
	var words: String = Options.pad_name(code)
	var w2: float = width(code, r)
	ci.draw_rect(Rect2(mid - Vector2(w2 * 0.5, r * 0.62), Vector2(w2, r * 1.24)).grow(2.0), ink)
	ci.draw_rect(Rect2(mid - Vector2(w2 * 0.5, r * 0.62), Vector2(w2, r * 1.24)), Color(Color("3a3f78"), alpha))
	_letter(ci, mid, words, r * 1.1, paper, ink)


static func _letter(ci: CanvasItem, mid: Vector2, words: String, size_: float, col: Color, ink: Color) -> void:
	var s: int = maxi(8, int(size_))
	var w: float = Kit.bold.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
	var at: Vector2 = Vector2(mid.x - w * 0.5, mid.y + s * 0.34)
	ci.draw_string_outline(Kit.bold, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, s, 4, ink)
	ci.draw_string(Kit.bold, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, s, col)


static func footer(ci: CanvasItem, right_mid: Vector2, pairs: Array, r: float = 12.0, size_: int = 18) -> void:
	var x: float = right_mid.x
	for k: int in range(pairs.size() - 1, -1, -1):
		var code: int = int(pairs[k][0])
		var words: String = str(pairs[k][1])
		var w: float = Kit.bold.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size_).x
		var at: Vector2 = Vector2(x - w, right_mid.y + size_ * 0.34)
		ci.draw_string_outline(Kit.bold, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, 6, Kit.INK)
		ci.draw_string(Kit.bold, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, Kit.SOFT)
		x -= w + 8.0
		var gw: float = width(code, r)
		draw(ci, Vector2(x - gw * 0.5, right_mid.y), code, r)
		x -= gw + 22.0


static func icon(code: int, r: float = 11.0) -> Control:
	var c: = Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.custom_minimum_size = Vector2(width(code, r) + 4.0, 2.0 * r + 4.0)
	c.draw.connect(func() -> void: draw(c, c.size * 0.5, code, r))
	return c
