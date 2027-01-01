class_name Wheel
extends Control



signal turned(id: String)

const WIDE: float = 92.0
const SHOWN: float = 3.6
var ids: PackedStringArray = []
var at: float = 0.0
var to: int = 0
var progress: Progress
var _tiles: Array[Button] = []
static var _last: float = NAN



static func heroes() -> Array:
	var all: Array = Db.HEROES.duplicate()
	all.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return int(x["cost"]) < int(y["cost"]) or int(x["cost"]) == int(y["cost"]) and Db.HEROES.find(x) < Db.HEROES.find(y))
	return all


func setup(p: Progress, id: String) -> void:
	progress = p
	custom_minimum_size = Vector2(WIDE * 7.0, 112)
	clip_contents = true
	focus_mode = FOCUS_ALL
	var mine: Array = heroes().filter(func(d: Dictionary) -> bool: return p.heroes.has(d["id"]))
	var shut: Array = heroes().filter(func(d: Dictionary) -> bool: return not p.heroes.has(d["id"]) and Edition.has_hero(d["id"])) + heroes().filter(func(d: Dictionary) -> bool: return not p.heroes.has(d["id"]) and not Edition.has_hero(d["id"]))
	var left: Array = []
	for i: int in shut.size():
		if i % 2 == 0:
			mine.append(shut[i])
		else:
			left.push_front(shut[i])
	for d: Dictionary in mine + left:
		ids.append(d["id"])
		var b: Button = Kit.button(null, "", _to.bind(ids.size() - 1))
		b.focus_mode = FOCUS_NONE
		b.size = Vector2(84, 84)
		b.pivot_offset = Vector2(42, 42)
		add_child(b)
		Kit.icon(b, d["id"], 66).position = Vector2(9, 5)
		var l: Label = Kit.text(b, "", 16, Kit.TEAL, Kit.bold)
		l.add_theme_constant_override("outline_size", 7)
		l.add_theme_color_override("font_outline_color", Kit.INK)
		l.position = Vector2(0, 58)
		l.size.x = 84
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_tiles.append(b)
	to = maxi(0, ids.find(id))
	at = to if is_nan(_last) else _last
	at = to + wrapf(at - to, - ids.size() * 0.5, ids.size() * 0.5)
	fresh()


func id() -> String:
	return ids[posmod(to, ids.size())]



func fresh() -> void:
	for i: int in ids.size():
		var d: Dictionary = Db.hero(ids[i])
		var pic: TextureRect = _tiles[i].get_child(0)
		var l: Label = _tiles[i].get_child(1)
		var on: bool = i == posmod(to, ids.size())
		var mine: bool = progress.heroes.has(ids[i])
		pic.modulate = Color.WHITE if mine else Color(0.5, 0.43, 0.7) if Edition.has_hero(ids[i]) else Color(0.25, 0.2, 0.4)
		l.text = "" if mine else ("%d \u00B7 dare" % d["cost"] if d.has("dare") else "%d Zs" % d["cost"]) if Edition.has_hero(ids[i]) else "Full game"
		l.add_theme_color_override("font_color", Kit.TEAL if progress.zs >= int(d["cost"]) else Kit.SOFT)
		_tiles[i].add_theme_stylebox_override("normal", Kit.box(Color(0.13, 0.13, 0.27, 0.95), d["color"] if on else Kit.RIM, 4 if on else 2, 7, Vector2(6, 6)))
	_place()


func turn(by: int) -> void:
	to += by
	fresh()
	turned.emit(id())


func _to(i: int) -> void:
	var n: int = ids.size()
	var by: int = posmod(i - to, n)
	turn(by if by <= n / 2 else by - n)


func _process(delta: float) -> void:
	if absf(at - to) > 0.001:
		at = lerpf(at, to, 1.0 - exp(- delta * 14.0))
		_last = at
		_place()


func _place() -> void:
	var n: float = ids.size()
	for i: int in ids.size():
		var off: float = fposmod(i - at + n * 0.5, n) - n * 0.5
		var b: Button = _tiles[i]
		b.visible = absf(off) < SHOWN
		b.position = Vector2(size.x * 0.5 - 42.0 + off * WIDE + clampf(off, -1.0, 1.0) * 6.0, 14.0)
		b.scale = Vector2.ONE * lerpf(1.16, 0.88, clampf(absf(off), 0.0, 1.0))
		b.modulate.a = clampf((SHOWN - absf(off)) * 1.4, 0.0, 1.0)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and not ids.is_empty():
		_place()


func _gui_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_left", true):
		turn(-1)
	elif e.is_action_pressed("ui_right", true):
		turn(1)
	elif e is InputEventMouseButton and e.is_pressed() and (e as InputEventMouseButton).button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_LEFT]:
		turn(-1)
	elif e is InputEventMouseButton and e.is_pressed() and (e as InputEventMouseButton).button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_RIGHT]:
		turn(1)
	else:
		return
	accept_event()
