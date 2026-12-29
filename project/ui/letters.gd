class_name Letters
extends Control


var words: String
var size_: int
var color: Color
var sleepy: bool
var _t: float = 0.0
var _at: PackedFloat32Array = []


static func put(parent: Node, text: String, big: int, c: Color, tired: bool) -> Letters:
	var l: = Letters.new()
	l.words = text
	l.size_ = big
	l.color = c
	l.sleepy = tired
	l.mouse_filter = MOUSE_FILTER_IGNORE
	l.custom_minimum_size.y = big * 1.15
	parent.add_child(l)
	return l


func _ready() -> void:
	var x: float = 0.0
	for k: int in words.length():
		_at.append(x)
		x = Kit.fat.get_string_size(words.left(k + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, size_).x
	_at.append(x)


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var left: float = (size.x - _at[-1]) * 0.5
	for pass_: int in 2:
		for k: int in words.length():
			var t: float = clampf((_t - 0.15 - k * 0.045) / 0.55, 0.0, 1.0)
			if t <= 0.0:
				continue
			var y: float = -300.0 * (1.0 - _bounce(t))
			var turn: float = (1.0 - t) * (0.6 if k % 2 == 0 else -0.6)
			if sleepy:
				y += t * (sin(_t * 1.7 - k * 0.35) * 3.0 + 2.0)
				turn += t * sin(k * 2.3) * 0.07
			else:
				y -= maxf(0.0, sin(_t * 4.0 - k * 0.45)) * 7.0 * t
			var wide: float = _at[k + 1] - _at[k]
			draw_set_transform(Vector2(left + _at[k] + wide * 0.5, size_ * 0.62 + y).round(), turn)
			var at: = Vector2(- wide * 0.5, size_ * 0.28)
			if pass_ == 0:
				draw_string_outline(Kit.fat, at + Vector2(0, 5), words[k], HORIZONTAL_ALIGNMENT_LEFT, -1, size_, 14, Kit.INK)
			else:
				draw_string(Kit.fat, at, words[k], HORIZONTAL_ALIGNMENT_LEFT, -1, size_, color)


static func _bounce(x: float) -> float:
	if x < 0.55:
		return (x / 0.55) * (x / 0.55)
	if x < 0.85:
		var a: float = (x - 0.7) / 0.15
		return 0.88 + 0.12 * a * a
	var b: float = (x - 0.925) / 0.075
	return 0.97 + 0.03 * b * b
