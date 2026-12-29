class_name Puppet
extends RefCounted



const HIP: float = 0.23

var body: MeshInstance3D
var mat: ShaderMaterial
var big: float = 1.0
var run: float = 0.0
var phase: float = 0.0
var flip: float = 1.0


const STYLE: Dictionary = {
	"goose": {"walk": Vector4(0.85, 0.8, 0.0, 0.8), "arms": Vector4(1.0, 0.45, 0.0, 0.09), "side": 0.2, "habit": 1, "flip": -1.0, "pace": 1.1, "lean": 0.05},
	"knight": {"walk": Vector4(0.8, 1.65, 0.0, 0.7), "arms": Vector4(1.25, 0.05, 0.0, 0.0), "side": 0.05, "habit": 2, "flip": 1.0, "pace": 0.92, "lean": -0.04},
	"frog": {"walk": Vector4(1.25, 1.2, 1.0, 1.9), "arms": Vector4(0.7, 0.3, 0.1, 0.0), "side": 0.0, "habit": 3, "flip": 2.0, "pace": 0.72, "lean": 0.08},
	"nan": {"walk": Vector4(0.6, 0.55, 0.0, 0.45), "arms": Vector4(0.45, 0.0, 0.45, 0.02), "side": 0.13, "habit": 4, "flip": -1.0, "pace": 1.4, "lean": 0.13},
	"raccoon": {"walk": Vector4(1.25, 1.0, 0.0, 1.15), "arms": Vector4(1.35, 0.0, 0.35, 0.0), "side": 0.07, "habit": 5, "flip": -2.0, "pace": 1.0, "lean": 0.3},
	"fish": {"walk": Vector4(1.15, 1.1, 0.0, 1.7), "arms": Vector4(0.6, 0.65, 0.0, 0.0), "side": 0.1, "habit": 6, "flip": 1.0, "pace": 0.68, "lean": 0.0},
	"sloth": {"walk": Vector4(0.75, 0.5, 0.0, 0.5), "arms": Vector4(0.55, 0.15, 0.75, 0.0), "side": 0.24, "habit": 7, "flip": 1.0, "pace": 0.82, "lean": 0.18},
	"mole": {"walk": Vector4(1.1, 1.5, 0.0, 1.0), "arms": Vector4(1.0, 0.75, 0.55, 0.0), "side": 0.15, "habit": 8, "flip": 2.0, "pace": 1.25, "lean": 0.16},
	"octo": {"walk": Vector4(1.35, 0.7, 0.0, 1.3), "arms": Vector4(1.5, 0.35, 0.3, 0.0), "side": 0.12, "habit": 9, "flip": -1.0, "pace": 0.95, "lean": 0.02},
	"bill": {"walk": Vector4(1.0, 0.7, 0.0, 0.9), "arms": Vector4(0.7, 0.55, 0.15, 0.1), "side": 0.18, "habit": 10, "flip": -2.0, "pace": 1.0, "lean": 0.04},
	"bruno": {"walk": Vector4(0.7, 0.9, 0.0, 1.5), "arms": Vector4(0.5, 0.15, 0.95, 0.0), "side": 0.16, "habit": 11, "flip": 1.0, "pace": 0.95, "lean": 0.12},
	"toot": {"walk": Vector4(1.4, 1.3, 0.0, 0.6), "arms": Vector4(1.9, 0.1, 0.5, 0.0), "side": 0.04, "habit": 12, "flip": 1.0, "pace": 1.35, "lean": 0.1},
	"ben": {"walk": Vector4(1.2, 0.8, 0.0, 1.1), "arms": Vector4(0.8, 0.75, 0.0, 0.0), "side": 0.26, "habit": 13, "flip": 2.0, "pace": 1.2, "lean": -0.03},
	"shep": {"walk": Vector4(1.0, 0.9, 0.0, 1.25), "arms": Vector4(1.1, 0.25, 0.25, 0.04), "side": 0.18, "habit": 5, "flip": 1.0, "pace": 1.05, "lean": 0.16},
	"wick": {"walk": Vector4(1.15, 0.65, 0.0, 0.8), "arms": Vector4(0.6, 0.6, 0.35, 0.0), "side": 0.22, "habit": 13, "flip": -1.0, "pace": 1.3, "lean": 0.0},
	"tuck": {"walk": Vector4(0.7, 0.75, 0.0, 0.7), "arms": Vector4(0.65, 0.35, 0.2, 0.05), "side": 0.28, "habit": 14, "flip": 1.0, "pace": 1.0, "lean": 0.14}}
const POSES: float = 8.0
const HOLD: float = 0.065

var style: Dictionary
var _pose: float = 0.0
var _held: float = 0.0
var _go: float = 0.0
var _slide: float = 0.0
var _air: float = 0.0
var _up: float = 0.0
var _lean: float = 0.0
var _roll: float = 0.0
var _turn: float = 0.0
var _throw: float = 0.0
var _idle: float = 0.0
var _s: float = 0.0
var _sv: float = 0.0
var _yaw: float = 0.0
var _was: float = 0.0
var _spin: float = 0.0


func _init(b: MeshInstance3D, id: String) -> void:
	body = b
	mat = b.material_override
	mat.set_shader_parameter("lively", true)
	style = STYLE.get(id, STYLE["knight"])
	mat.set_shader_parameter("walk", style["walk"])
	mat.set_shader_parameter("arms", style["arms"])
	mat.set_shader_parameter("walk_side", style["side"])
	mat.set_shader_parameter("habit", style["habit"])


func kick(x: float) -> void:
	_sv += x


func throw() -> void:
	if _throw < 0.35:
		_throw = 1.0


func turn_over() -> void:
	flip = 0.0



func show(delta: float, s: Dictionary) -> void:
	var vel: Vector3 = s["vel"]
	var v: float = Vector2(vel.x, vel.z).length()
	var on: bool = s["grounded"]
	var slide: bool = s["sliding"] or s.get("surf", false)
	var soft: Callable = func(a: float, b: float, k: float) -> float: return lerpf(a, b, 1.0 - exp(- delta * k))
	run = soft.call(run, clampf(v / 6.5, 0.0, 1.0) * (1.0 + clampf((v - 11.0) * 0.012, 0.0, 0.25)) if on and not slide else 0.0, 13.0)
	_slide = soft.call(_slide, float(slide), 15.0)
	_air = soft.call(_air, float((not on or s.get("dash", false) or s.get("belly", false)) and not slide), 18.0)
	_up = soft.call(_up, clampf(vel.y * 0.12, -1.0, 1.0) if not on else 0.0, 12.0)
	_idle = soft.call(_idle, float(on and v < 0.6), 6.0)
	_throw = maxf(0.0, _throw - delta * 5.5)
	phase = fmod(phase + (minf(0.6 + v * 0.92, 25.0) * float(style["pace"]) if v > 0.3 else 0.0)
			* delta * (1.0 if on and not slide else 0.35), TAU * 8.0)
	_held += delta
	var at_: float = roundf(phase / TAU * POSES) * TAU / POSES
	if _held >= HOLD and (at_ != _pose or v <= 0.4):
		_held = 0.0
		_pose = at_
		_go = run
	var yaw: float = s["yaw"]
	var rate: float = clampf(angle_difference(_yaw, yaw) / maxf(delta, 0.001), -14.0, 14.0) if delta > 0.0 else 0.0
	_yaw = yaw
	_turn = soft.call(_turn, clampf(rate * 0.12, -1.0, 1.0), 10.0)
	_roll = soft.call(_roll, clampf(- rate * 0.035, -0.45, 0.45) * clampf(v * 0.09, 0.0, 1.3) * (1.5 if slide or not on else 1.0), 9.0)
	var push: float = clampf((v - _was) / maxf(delta, 0.001) * 0.004, -0.22, 0.16) if delta > 0.0 else 0.0
	_was = v
	var want: float = -0.42 if s.get("surf", false) else 1.25 if s.get("belly", false) else -0.95 if slide else 0.85 if s.get("dive", false) else 0.45 if s.get("dash", false) else clampf(v * 0.015, 0.0, 0.3) + push + float(style["lean"]) * run if on else clampf(v * 0.01, 0.0, 0.22) - clampf(vel.y * 0.012, -0.2, 0.2)
	_lean = soft.call(_lean, want, 12.0)

	var goal: float = clampf(absf(vel.y) * 0.01, 0.0, 0.2) if not on else -0.1 if slide else 0.0
	var steps: int = clampi(ceili(delta / 0.008), 0, 12)
	for k: int in steps:
		var dt: float = delta / steps
		_sv += ((goal - _s) * 420.0 - _sv * 17.0) * dt
		_s = clampf(_s + _sv * dt, -0.42, 0.38)
	flip = minf(1.0, flip + delta * 2.5)
	_spin = _spin + delta * 24.0 if s.get("smash", false) else 0.0
	mat.set_shader_parameter("pose", Vector4(_pose, 0, 0, 0))
	mat.set_shader_parameter("air_pose", _air)
	mat.set_shader_parameter("lean", _lean)
	mat.set_shader_parameter("gait", Vector4(_go if run > 0.05 else run, _up, _slide, 0.0))
	mat.set_shader_parameter("flex", Vector4(_s, _turn, smoothstep(0.0, 1.0, _throw), _idle))
	var over: bool = flip < 1.0 and not s.get("smash", false) and not on
	mat.set_shader_parameter("tuck", smoothstep(0.0, 0.22, flip) * smoothstep(1.0, 0.72, flip) if over else 0.0)
	var b: = Basis(Vector3.UP, yaw + _spin + (sin(phase * 9.0) * 0.05 if slide else 0.0)) * Basis(Vector3.BACK, _roll)
	var at: = Vector3.ZERO
	if over:
		var a: float = TAU * float(style["flip"]) * (flip * 0.55 + 0.45 * (1.0 - pow(1.0 - flip, 2.6)))
		var mid: = Vector3(0, 0.75 * big, 0)
		b = b * Basis(Vector3.RIGHT, a)
		at = mid - b * mid
	body.position = at
	body.basis = b.scaled(Vector3.ONE * big)


func still() -> void:
	for k: String in ["air_pose", "lean", "tuck"]:
		mat.set_shader_parameter(k, 0.0)
	mat.set_shader_parameter("gait", Vector4.ZERO)
	mat.set_shader_parameter("flex", Vector4.ZERO)
	body.position = Vector3.ZERO
