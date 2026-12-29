class_name Wounds
extends RefCounted


const FROM: float = 0.88
const LAST: float = 0.12

const HOW: Dictionary = {
	"ben": [1, Color("ffb52e"), Color("4a3444"), 0.75, [1, Color("fff6e6"), 0.22, 3.0]],
	"goose": [2, Color("f2a0a8"), Color("c8707e"), 0.0, [0, Color(1, 1, 1, 0.9), 0.55, 1.6]],
	"knight": [2, Color("a8542a"), Color("5a2a22"), 0.0, [2, Color("ffcf3f"), 0.16, 5.0]],
	"frog": [2, Color("c8c878"), Color("6a5a9a"), 0.0, [2, Color("8fd8ff"), 0.16, 3.5]],
	"nan": [4, Color("8a3a5a"), Color("3a1c3a"), 0.0, [1, Color("ff8fb5"), 0.14, 2.5]],
	"raccoon": [2, Color("1c1622"), Color("ff7a2a"), 0.9, [0, Color(0.22, 0.2, 0.26, 0.8), 0.8, 1.2]],
	"fish": [1, Color("9fe8ff"), Color("eafcff"), 0.5, [2, Color("6ac8ff"), 0.18, 4.0]],
	"sloth": [5, Color("ff7f9f"), Color("fff6dc"), 0.0, [0, Color(0.72, 0.78, 0.55, 0.8), 0.5, 1.0]],
	"mole": [3, Color("5a3a2a"), Color("8a5c3c"), 0.0, [1, Color("6a4632"), 0.18, 3.0]],
	"octo": [3, Color("1a1430"), Color("4a3a8a"), 0.0, [2, Color("2a2050"), 0.22, 2.6]],
	"bill": [2, Color("b8783c"), Color("6a3c1c"), 0.0, [1, Color("d8a050"), 0.16, 3.6]],
	"bruno": [5, Color("f4cf9c"), Color("ffffff"), 0.0, [2, Color("8fd8ff"), 0.15, 3.5]],
	"toot": [6, Color("ff5a1e"), Color("ffd23e"), 0.85, [0, Color(0.2, 0.18, 0.24, 0.85), 1.0, 2.4]],
	"shep": [5, Color("ff9f1c"), Color("fff6dc"), 0.0, [0, Color(1, 1, 1, 0.9), 0.5, 1.6]],
	"tuck": [4, Color("fff6e4"), Color("8a5c3c"), 0.0, [0, Color(1, 0.98, 0.92, 0.9), 0.5, 1.8]],
	"wick": [6, Color("ffd9a0"), Color("ff9a3a"), 0.8, [2, Color("ffb52e"), 0.16, 2.6]],
}

var hurt: float = 0.0
var _mat: ShaderMaterial
var _how: Array
var _t: float = 0.0


func _init(mat: ShaderMaterial, who: String) -> void:
	_mat = mat
	_how = HOW.get(who, [0, Color.WHITE, Color.WHITE, 0.0, []])
	mat.set_shader_parameter("wound", _how[0])
	mat.set_shader_parameter("wound_a", _how[1])
	mat.set_shader_parameter("wound_b", _how[2])
	mat.set_shader_parameter("wound_glow", _how[3])



func show(part: float, delta: float, horde: Horde, at: Vector3) -> void:
	var want: float = clampf((FROM - part) / (FROM - LAST), 0.0, 1.0)
	if not is_equal_approx(want, hurt):
		hurt = lerpf(hurt, want, 1.0 - exp(- delta * 7.0)) if absf(want - hurt) > 0.004 else want
		_mat.set_shader_parameter("hurt", hurt)
	if hurt < 0.35 or _how[4].is_empty():
		return
	_t -= delta * (0.6 + 2.6 * hurt)
	if _t <= 0.0:
		_t = 1.0
		var b: Array = _how[4]
		horde.burst(at + Vector3(randf_range(-0.3, 0.3), randf_range(0.7, 1.4), randf_range(-0.3, 0.3)), b[0], 1 + int(hurt > 0.7), b[3], b[1], b[2], 0.8)
