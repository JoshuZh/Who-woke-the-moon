class_name BiomeBoss
extends PathBoss




const MOVES: Dictionary = {
	"scarecrow": {
		"forks": ["lines", {"times": 3, "arms": 3, "spread": 0.42, "mark": 0}],
		"crows": ["call", {"foe": 66, "count": 12, "around": 11.0, "words": ["Caw", "The crows are here"]}],
		"hay": ["rain", {"count": 13, "every": 0.24, "bolt": 4, "r": 2.7, "far": 7.0}],
		"twirl": ["spiral", {"count": 46, "every": 0.1, "arms": 2, "speed": 10.0, "bolt": 3}],
		"lunge": ["rush", {"times": 2, "speed": 25.0, "secs": 0.8}]},
	"hotbottle": {
		"leak": ["rain", {"count": 9, "every": 0.32, "bolt": 0, "r": 2.7, "far": 7.0, "stay": 4.0, "mark": 1}],
		"steam": ["breath", {"bolt": 3, "count": 44, "speed": 15.0, "turn": 2.1, "mark": 1}],
		"flop": ["hops", {"times": 3, "hang": 1.3, "r": 6.2, "ring": 10, "bolt": 0}],
		"boil": ["bands", {"times": 4, "mark": 1}],
		"bunnies": ["call", {"foe": 69, "count": 16, "around": 9.0, "words": []}]},
	"toadlamp": {
		"hop": ["hops", {"times": 3, "hang": 1.4, "r": 6.8, "ring": 12, "bolt": 4}],
		"tongue": ["lines", {"times": 4, "arms": 1, "spread": 0.0, "mark": 3, "lead": 0.4}],
		"blink": ["rings", {"count": 5, "every": 0.75, "n": 22, "speed": 9.0, "bolt": 4, "gaps": 4}],
		"croak": ["bands", {"times": 4, "mark": 3}],
		"flies": ["call", {"foe": 71, "count": 9, "around": 12.0, "words": ["Dinner time", "She raised them all herself"]}]},
	"matryoshka": {
		"nested": ["bands", {"times": 5, "mark": 0}],
		"spin": ["spiral", {"count": 50, "every": 0.1, "arms": 3, "speed": 9.5, "bolt": 1}],
		"open": ["rings", {"count": 4, "every": 0.7, "n": 24, "speed": 10.0, "bolt": 4, "gaps": 4}],
		"planes": ["call", {"foe": 74, "count": 12, "around": 14.0, "words": ["One inside another", "And another. And another"]}],
		"glide": ["rush", {"times": 3, "speed": 24.0, "secs": 0.75, "sides": 4}]},
	"bigkettle": {
		"steam": ["breath", {"bolt": 3, "count": 48, "speed": 16.0, "turn": 2.4, "mark": 1}],
		"spill": ["rain", {"count": 11, "every": 0.26, "bolt": 0, "r": 2.6, "far": 8.0, "stay": 4.5, "mark": 1}],
		"whistle": ["rings", {"count": 6, "every": 0.55, "n": 20, "speed": 10.5, "bolt": 0, "gaps": 3}],
		"stomp": ["hops", {"times": 3, "hang": 1.25, "r": 6.0, "ring": 10, "bolt": 0}],
		"toasters": ["call", {"foe": 77, "count": 6, "around": 13.0, "words": []}],
		"jets": ["hands_", {"count": 15, "every": 0.3, "arms": 3, "mark": 1}]},
	"stork": {
		"parcels": ["rain", {"count": 20, "every": 0.18, "bolt": 5, "r": 2.9, "far": 9.0}],
		"swoop": ["rush", {"times": 4, "speed": 31.0, "secs": 0.8, "sides": 3}],
		"feathers": ["fans", {"count": 10, "every": 0.34, "n": 7, "wide": 1.3, "speed": 13.0, "bolt": 3}],
		"beak": ["cage", {"times": 4, "mark": 0}],
		"pigs": ["call", {"foe": 33, "count": 6, "around": 14.0, "words": ["Special delivery", "It is a pig. It is six pigs"]}]},
	"grandmoth": {
		"dust": ["fans", {"count": 12, "every": 0.28, "n": 9, "wide": 2.4, "speed": 9.0, "bolt": 3}],
		"flutter": ["rush", {"times": 4, "speed": 28.0, "secs": 0.75, "trail": 3}],
		"wind": ["gust", {"secs": 2.6, "bolt": 5}],
		"holes": ["cage", {"times": 4, "mark": 3}],
		"family": ["call", {"foe": 34, "count": 18, "around": 13.0, "words": ["Dinner", "All of them, at once"]}],
		"eyes": ["spiral", {"count": 44, "every": 0.12, "arms": 4, "speed": 8.5, "bolt": 0}]},
	"duke": {
		"waves": ["wall", {"times": 4, "mark": 2}],
		"flop": ["hops", {"times": 3, "hang": 1.4, "r": 6.8, "ring": 12, "bolt": 2}],
		"squeak": ["rings", {"count": 5, "every": 0.65, "n": 22, "speed": 9.5, "bolt": 4, "gaps": 4}],
		"bubbles": ["rain", {"count": 14, "every": 0.22, "bolt": 2, "r": 2.6, "far": 7.0}],
		"ducks": ["call", {"foe": 36, "count": 13, "around": 10.0, "words": ["Quack", "The whole family is in the bath"]}]},
	"crabtaps": {
		"hot": ["breath", {"bolt": 0, "count": 44, "speed": 15.0, "turn": 2.2, "mark": 1}],
		"cold": ["breath", {"bolt": 2, "count": 44, "speed": 12.0, "turn": -2.2, "mark": 2}],
		"pinch": ["cage", {"times": 3, "mark": 0}],
		"overflow": ["wall", {"times": 3, "mark": 2}],
		"scuttle": ["rush", {"times": 3, "speed": 23.0, "secs": 0.8, "sides": 2}],
		"drain": ["reel", {"r": 8.0, "bolt": 2, "words": "Somebody pulled the plug!"}]},
	"wardrobe": {
		"coats": ["fans", {"count": 9, "every": 0.38, "n": 7, "wide": 1.5, "speed": 12.0, "bolt": 5}],
		"slam": ["hops", {"times": 3, "hang": 1.35, "r": 6.4, "ring": 12, "bolt": 3}],
		"inside": ["reel", {"r": 8.5, "bolt": 5, "words": "It wants you inside!"}],
		"tongue": ["lines", {"times": 5, "arms": 1, "spread": 0.0, "mark": 0, "lead": 0.45}],
		"moths": ["call", {"foe": 82, "count": 15, "around": 11.0, "words": []}],
		"creak": ["hands_", {"count": 16, "every": 0.28, "arms": 2, "mark": 3}]},
	"rockhorse": {
		"gallop": ["rush", {"times": 4, "speed": 29.0, "secs": 0.8, "sides": 3}],
		"rock": ["bands", {"times": 5, "mark": 1}],
		"kick": ["fans", {"count": 7, "every": 0.45, "n": 9, "wide": 1.9, "speed": 13.0, "bolt": 4}],
		"vault": ["hops", {"times": 3, "hang": 1.35, "r": 6.6, "ring": 12, "bolt": 4}],
		"spiders": ["call", {"foe": 83, "count": 11, "around": 10.0, "words": []}]},
	"nutcracker": {
		"sabre": ["arc", {"times": 5, "mark": 0}],
		"nuts": ["rain", {"count": 18, "every": 0.2, "bolt": 0, "r": 2.7, "far": 8.0}],
		"march": ["wall", {"times": 5, "mark": 0}],
		"salute": ["lines", {"times": 4, "arms": 5, "spread": 0.36, "mark": 1}],
		"army": ["call", {"foe": 21, "count": 9, "around": 13.0, "words": ["Company, forward", "He winds them up himself"]}],
		"crack": ["cage", {"times": 4, "mark": 0}]},
	"yeti": {
		"snowballs": ["rain", {"count": 17, "every": 0.21, "bolt": 2, "r": 3.0, "far": 8.0, "stay": 2.0, "mark": 3}],
		"roar": ["breath", {"bolt": 2, "count": 56, "speed": 17.0, "turn": 2.6, "mark": 2}],
		"stamp": ["bands", {"times": 6, "mark": 2}],
		"pounce": ["hops", {"times": 4, "hang": 1.4, "r": 7.0, "ring": 14, "bolt": 2}],
		"slide": ["rush", {"times": 3, "speed": 27.0, "secs": 0.85, "trail": 2}],
		"penguins": ["call", {"foe": 42, "count": 9, "around": 13.0, "words": ["Belly down", "He taught them that"]}]},
	"claw": {
		"grab": ["cage", {"times": 4, "mark": 0}],
		"prizes": ["rain", {"count": 17, "every": 0.21, "bolt": 4, "r": 2.7, "far": 8.0}],
		"jackpot": ["rings", {"count": 6, "every": 0.55, "n": 22, "speed": 10.5, "bolt": 4, "gaps": 4}],
		"tilt": ["rush", {"times": 3, "speed": 25.0, "secs": 0.8, "sides": 4}],
		"reel": ["reel", {"r": 8.0, "bolt": 5, "words": "It has you! Run!"}],
		"next": ["call", {"foe": 57, "count": 9, "around": 13.0, "words": ["One more go", "A fish in every bag"]}]},
	"librarian": {
		"shush": ["bands", {"times": 6, "mark": 3}],
		"stamp": ["hops", {"times": 4, "hang": 1.4, "r": 7.0, "ring": 14, "bolt": 1}],
		"pages": ["fans", {"count": 11, "every": 0.3, "n": 9, "wide": 1.9, "speed": 13.0, "bolt": 3}],
		"shelves": ["wall", {"times": 5, "mark": 5}],
		"ink": ["rain", {"count": 16, "every": 0.22, "bolt": 5, "r": 2.8, "far": 8.0, "stay": 4.0, "mark": 3}],
		"books": ["call", {"foe": 59, "count": 16, "around": 13.0, "words": ["Shhhh", "Every one of them is overdue"]}],
		"index": ["hands_", {"count": 17, "every": 0.27, "arms": 3, "mark": 3}]},
	"underbed": {
		"reach": ["lines", {"times": 5, "arms": 4, "spread": 0.5, "mark": 3, "lead": 0.4}],
		"under": ["reel", {"r": 9.5, "bolt": 5, "words": "It is pulling you under!"}],
		"knock": ["bands", {"times": 6, "mark": 0}],
		"eyes": ["spiral", {"count": 54, "every": 0.1, "arms": 4, "speed": 10.0, "bolt": 5}],
		"pounce": ["hops", {"times": 4, "hang": 1.55, "r": 7.8, "ring": 16, "bolt": 5}],
		"lost": ["rain", {"count": 21, "every": 0.17, "bolt": 2, "r": 3.0, "far": 9.0, "stay": 2.5, "mark": 3}],
		"arms": ["cage", {"times": 5, "mark": 3}],
		"hands": ["call", {"foe": 61, "count": 11, "around": 13.0, "words": ["Hands", "They only want to hold on to something"]}],
		"breath": ["breath", {"bolt": 1, "count": 58, "speed": 17.0, "turn": 2.6, "mark": 0}]},
	"nightmare": {
		"gallop": ["rush", {"times": 3, "speed": 26.0, "secs": 0.8, "trail": 3}],
		"mane": ["fans", {"count": 6, "every": 0.5, "n": 7, "wide": 1.7, "speed": 11.0, "bolt": 5}],
		"rear": ["bands", {"times": 3, "mark": 3}],
		"vault": ["hops", {"times": 2, "hang": 1.3, "r": 6.2, "ring": 10, "bolt": 5}],
		"foals": ["call", {"foe": 98, "count": 10, "around": 12.0, "words": ["Her foals", "They take after their mother"]}]},
	"popup": {
		"fire": ["breath", {"bolt": 1, "count": 46, "speed": 15.0, "turn": 2.2, "mark": 1}],
		"unfold": ["cage", {"times": 3, "mark": 0}],
		"papercut": ["fans", {"count": 9, "every": 0.38, "n": 9, "wide": 1.8, "speed": 13.0, "bolt": 0}],
		"fold": ["wall", {"times": 4, "mark": 1}],
		"hop": ["hops", {"times": 3, "hang": 1.35, "r": 6.4, "ring": 12, "bolt": 0}],
		"cranes": ["call", {"foe": 99, "count": 10, "around": 13.0, "words": ["Fold, fold, fold", "Paper cranes, and all of them are angry"]}]},
	"washer": {
		"rinse": ["rings", {"count": 6, "every": 0.6, "n": 22, "speed": 10.0, "bolt": 2, "gaps": 3}],
		"hose": ["breath", {"bolt": 2, "count": 52, "speed": 16.0, "turn": 2.4, "mark": 2}],
		"shake": ["rush", {"times": 3, "speed": 25.0, "secs": 0.8, "trail": 2}],
		"suds": ["rain", {"count": 17, "every": 0.21, "bolt": 2, "r": 2.8, "far": 8.0, "stay": 3.0, "mark": 2}],
		"tumble": ["reel", {"r": 8.5, "bolt": 2, "words": "It wants to wash you! Run!"}],
		"thump": ["hops", {"times": 4, "hang": 1.4, "r": 7.0, "ring": 14, "bolt": 2}],
		"socks": ["call", {"foe": 24, "count": 12, "around": 13.0, "words": ["Every other sock", "It never gives back the pair"]}]},
	"gnome": {
		"rake": ["lines", {"times": 4, "arms": 5, "spread": 0.36, "mark": 1}],
		"cast": ["reel", {"r": 8.0, "bolt": 4, "words": "You are on the hook! Run!"}],
		"stomp": ["bands", {"times": 5, "mark": 0}],
		"bulbs": ["rain", {"count": 15, "every": 0.23, "bolt": 4, "r": 2.7, "far": 8.0}],
		"topple": ["hops", {"times": 3, "hang": 1.35, "r": 6.6, "ring": 12, "bolt": 0}],
		"mushrooms": ["call", {"foe": 103, "count": 10, "around": 12.0, "words": ["They came up overnight", "He has been watering them"]}]},
	"goldie": {
		"bubbles": ["fans", {"count": 11, "every": 0.3, "n": 8, "wide": 2.0, "speed": 9.5, "bolt": 2}],
		"round": ["rush", {"times": 4, "speed": 27.0, "secs": 0.8, "sides": 5}],
		"belly": ["hops", {"times": 3, "hang": 1.4, "r": 7.0, "ring": 14, "bolt": 2}],
		"gulp": ["reel", {"r": 8.5, "bolt": 2, "words": "She thinks you are food! Swim!"}],
		"ripples": ["bands", {"times": 5, "mark": 2}],
		"gravel": ["rain", {"count": 17, "every": 0.21, "bolt": 0, "r": 2.7, "far": 8.0}],
		"friends": ["call", {"foe": 108, "count": 10, "around": 12.0, "words": ["Oh, visitors!", "Oh! Visitors!"]}]},
	"queen": {
		"files": ["wall", {"times": 5, "mark": 5}],
		"bishops": ["lines", {"times": 5, "arms": 4, "spread": 0.785, "mark": 0, "lead": 0.4}],
		"glide": ["rush", {"times": 5, "speed": 33.0, "secs": 0.6, "sides": 4}],
		"court": ["rings", {"count": 6, "every": 0.55, "n": 24, "speed": 11.0, "bolt": 1, "gaps": 4}],
		"castling": ["cage", {"times": 4, "mark": 5}],
		"stamp": ["hops", {"times": 4, "hang": 1.45, "r": 7.2, "ring": 16, "bolt": 1}],
		"pawns": ["call", {"foe": 109, "count": 8, "around": 13.0, "words": ["Pawns, forward", "There are always more of them"]}]},
	"cow": {
		"leap": ["hops", {"times": 4, "hang": 1.7, "r": 8.0, "ring": 16, "bolt": 4}],
		"charge": ["rush", {"times": 4, "speed": 30.0, "secs": 0.8, "trail": 2}],
		"moo": ["rings", {"count": 6, "every": 0.6, "n": 22, "speed": 10.0, "bolt": 4, "gaps": 4}],
		"stars": ["rain", {"count": 20, "every": 0.18, "bolt": 4, "r": 2.8, "far": 9.0}],
		"bell": ["bands", {"times": 5, "mark": 1}],
		"tail": ["spiral", {"count": 48, "every": 0.1, "arms": 3, "speed": 10.0, "bolt": 3}],
		"dishes": ["call", {"foe": 110, "count": 10, "around": 13.0, "words": ["The dish is back", "It never got far, with those legs"]}]},
	"exam": {
		"redpen": ["lines", {"times": 5, "arms": 4, "spread": 0.45, "mark": 0, "lead": 0.4}],
		"papers": ["fans", {"count": 11, "every": 0.3, "n": 9, "wide": 1.9, "speed": 13.0, "bolt": 3}],
		"rows": ["wall", {"times": 5, "mark": 5}],
		"crosses": ["rain", {"count": 19, "every": 0.18, "bolt": 0, "r": 2.9, "far": 9.0, "stay": 2.0, "mark": 0}],
		"time": ["spiral", {"count": 50, "every": 0.1, "arms": 4, "speed": 10.0, "bolt": 1}],
		"pile": ["hops", {"times": 4, "hang": 1.5, "r": 7.4, "ring": 16, "bolt": 0}],
		"detention": ["cage", {"times": 4, "mark": 0}],
		"pencils": ["call", {"foe": 104, "count": 12, "around": 13.0, "words": ["Pencils up", "All of them are sharp"]}]},
}

var plan: Dictionary = {}
var p: Dictionary = {}
var _dir: = Vector3.FORWARD


func _setup() -> void:
	plan = MOVES[f()["id"]]


func _act(dt: float, to: Vector3, d: Vector3) -> void:
	if not plan.has(state):
		_idle(d, PackedStringArray(plan.keys()), 1.4)
		return
	p = plan[state][1]
	call("_" + str(plan[state][0]), dt, to, d)



func _more(x: float, each: float = 0.25) -> int:
	return int(x * (1.0 + phase * each))





func _hops(_dt: float, to: Vector3, d: Vector3) -> void:
	if t > 0.0:
		return
	if n >= int(p["times"]) + phase:
		_done(1.0)
		return
	n += 1
	var hang: float = p["hang"]
	var far: Vector3 = (soon(hang * [0.85, 0.45][n % 2]) - at).limit_length(22.0)
	far.y = 0.0
	_go(Vector3(far.x / hang, 26.0 * hang * 0.5, far.z / hang), d, 2)
	mark(at + far, p["r"], hang, 0.0, 0.0, 0)
	t = 3.0


func landed(where: Vector3) -> void:
	if not plan.has(state) or plan[state][0] != "hops":
		run.shake(0.8)
		Sfx.play_at("slam", where, 0.8, 5.0)
		run.fx.ring(where, 9.0, Color("ffe3c0"), 0.5)
		return
	p = plan[state][1]
	run.shake(0.6)
	Sfx.play_at("slam", where, 0.95, 3.0)
	run.fx.ring(where, p["r"], f()["blood"], 0.45)
	horde.burst(where, 0, 22, 10.0, Color(1, 0.95, 0.9, 0.85), 1.1, 0.6)
	mark(where, p["r"], 0.01, 0.0, dmg(0.95), 0)
	ring_of(_more(p["ring"], 0.3), p["bolt"], 10.0, where + Vector3(0, 0.9, 0), run.rng.randf())
	t = 0.55
	if n >= int(p["times"]) + phase:
		_done(1.6)



func _rush(_dt: float, to: Vector3, d: Vector3) -> void:
	if n % 2 == 0:
		_go(Vector3.ZERO, d)
		if t <= 0.0:
			if n >= (int(p["times"]) + phase) * 2:
				_done(1.6)
				return
			n += 1
			t = 0.85 - phase * 0.1
			d = ahead(float(p["speed"]), 0.9 if n % 4 == 1 else 0.6)
			_dir = d
			var long: float = float(p["speed"]) * float(p["secs"])
			_row(at, d, int(long / 2.6), 2.6, 1.8, 0.85, 0.0, 0.0, 0)
			Sfx.play_at("roar", at, 1.25, 3.0)
	elif t > 0.0:
		_go(Vector3.ZERO, _dir, 1)
	elif t > - float(p["secs"]):
		_dir = (_dir + to.normalized() * _dt * 0.5).normalized()
		_go(_dir * float(p["speed"]) * PACE, _dir, 2)
		burn -= _dt
		if burn <= 0.0:
			burn = 0.17
			if p.has("trail"):
				mark(at, 2.4, 0.75, 3.0, dmg(0.38), p["trail"])
			if p.has("sides"):
				for s: int in [-1, 1]:
					_throw(at + Vector3(0, 1.0, 0), _dir.cross(Vector3.UP) * s, 8.0, dmg(0.45), p["sides"], 0.38, 3.0)
	else:
		n += 1
		t = 0.45



func _rain(_dt: float, _to: Vector3, d: Vector3) -> void:
	_go(d * 1.6, d, 1)
	if t > 0.0:
		return
	t = float(p["every"]) * (1.0 - phase * 0.12)
	n += 1
	var w: float = p["far"]
	var q: Vector3 = around(n, w, 1.15 * WARN)
	_lob(at + Vector3(0, float(f()["height"]) * 0.8, 0), q, 1.15 * WARN, p["bolt"], p["r"])
	if p.has("stay"):
		mark(q, p["r"], 1.15 * WARN, p["stay"], dmg(0.35), p["mark"])
	if n >= _more(p["count"]):
		_done(1.5)


func _fans(_dt: float, _to: Vector3, d: Vector3) -> void:
	_go(d.cross(Vector3.UP) * 3.5, d, 1)
	if t > 0.0:
		return
	t = float(p["every"]) * (1.0 - phase * 0.1)
	n += 1
	_fan((ahead(p["speed"]) if n % 3 > 0 else d).rotated(Vector3.UP, 0.1 if n % 2 == 0 else -0.1), int(p["n"]) + phase, p["wide"], p["speed"], p["bolt"], 0.45)
	Sfx.busy("shoot", 0.7, -6.0, at)
	if n >= _more(p["count"], 0.15):
		_done(1.4)



func _rings(_dt: float, _to: Vector3, d: Vector3) -> void:
	_go(Vector3.ZERO, d, 1)
	if t > 0.0:
		return
	t = float(p["every"]) * (1.0 - phase * 0.1)
	n += 1
	var many: int = int(p["n"]) + phase * 4
	var gaps: int = p["gaps"]
	var turn: float = n * 0.31
	for k: int in many:
		if (k * gaps) % many >= gaps * 2:
			var a: float = TAU * k / many + turn
			_throw(at + Vector3(0, 1.0, 0), Vector3(sin(a), 0, cos(a)), float(p["speed"]), dmg(0.55), p["bolt"], 0.44, 7.0)
	Sfx.play_at("gong", at, 1.7, -6.0)
	run.fx.ring(at, 5.0, f()["blood"], 0.35)
	if n >= int(p["count"]) + phase:
		_done(1.4)


func _spiral(_dt: float, _to: Vector3, d: Vector3) -> void:
	_go(Vector3.ZERO, Vector3(sin(spin * 5.0), 0, cos(spin * 5.0)), 1)
	if t > 0.0:
		return
	t = p["every"]
	n += 1
	var arms: int = int(p["arms"]) + phase
	for k: int in arms:
		var a: float = n * 0.21 * (1.0 if n < int(p["count"]) / 2 else -1.0) + TAU * k / arms
		_throw(at + Vector3(0, 1.0, 0), Vector3(sin(a), 0, cos(a)), float(p["speed"]), dmg(0.5), p["bolt"], 0.42, 6.0)
	if n >= int(p["count"]):
		aim_ = d
		_done(1.5)



func _breath(_dt: float, _to: Vector3, d: Vector3) -> void:
	var turn: float = p["turn"]
	if n == 0:
		n = 1
		t = 0.95
		beam_a = atan2(d.x, d.z) - turn * 0.5
		Sfx.play_at("roar", at, 1.1, 3.0)
		for k: int in 7:
			var a: float = beam_a + turn * k / 6.0
			for r: int in 2:
				run.zone(at + Vector3(sin(a), 0, cos(a)) * (6.0 + r * 7.0), 2.2 + r, 0.95 / PACE, 0.0, 0.0, p["mark"])
	var many: int = _more(p["count"], 0.2)
	var now: float = beam_a + turn * (n - 1) / many
	_go(Vector3.ZERO, Vector3(sin(now), 0, cos(now)), 1)
	if t <= 0.0:
		t = 0.05
		n += 1
		for k: int in 2:
			var a: float = now + run.rng.randf_range(-0.16, 0.16)
			_throw(at + Vector3(sin(a) * 2.0, 1.1, cos(a) * 2.0), Vector3(sin(a), 0, cos(a)), float(p["speed"]) * run.rng.randf_range(0.85, 1.1), dmg(0.42), p["bolt"], 0.5, 1.5)
		if n > many:
			_done(1.6)



func _lines(_dt: float, _to: Vector3, d: Vector3) -> void:
	_go(Vector3.ZERO, _dir if n > 0 else d, 1)
	if t > 0.0:
		return
	if n >= int(p["times"]) + phase:
		_done(1.4)
		return
	n += 1
	t = 0.95 - phase * 0.1
	var aim: Vector3 = soon(0.72 * WARN + float(p.get("lead", 0.0)) * 0.5, [1.0, 0.45][n % 2]) - at
	_dir = Vector3(aim.x, 0, aim.z).normalized()
	var arms: int = p["arms"]
	for k: int in arms:
		_row(at + _dir * 2.0, _dir.rotated(Vector3.UP, (k - (arms - 1) * 0.5) * float(p["spread"])), 10, 2.7, 2.0, 0.72 * WARN, 0.025, 0.9, p["mark"])
	Sfx.play_at("swing", at, 0.6, 3.0)



func _arc(_dt: float, _to: Vector3, d: Vector3) -> void:
	_go(d * 3.0, d, 1)
	if t > 0.0:
		return
	if n >= int(p["times"]) + phase:
		_done(1.4)
		return
	n += 1
	t = 0.8 - phase * 0.1
	d = ahead(14.0)
	var s: float = 1.0 if n % 2 == 0 else -1.0
	for k: int in 11:
		var v: Vector3 = d.rotated(Vector3.UP, s * (k - 5) * 0.23)
		for r: int in 3:
			mark(at + v * (4.0 + r * 4.0), 2.1, 0.68 * WARN + k * 0.035, 0.0, dmg(0.85), p["mark"])
	Sfx.play_at("swing", at, 0.5, 4.0)



func _bands(_dt: float, _to: Vector3, d: Vector3) -> void:
	_go(Vector3.ZERO, d, 1)
	if t > 0.0:
		return
	if n >= int(p["times"]) + phase:
		_done(1.4)
		return
	n += 1
	t = 1.05 - phase * 0.1
	for b: int in 3:
		var r: float = 3.2 + (b * 2 + n % 2) * 4.2
		var many: int = maxi(5, int(TAU * r / 3.3))
		for k: int in many:
			var a: float = TAU * k / many
			mark(at + Vector3(sin(a), 0, cos(a)) * r, 2.1, 0.95 * WARN, 0.0, dmg(0.85), p["mark"])
	Sfx.play_at("slam", at, 1.4, 0.0)



func _hands_(_dt: float, _to: Vector3, d: Vector3) -> void:
	_go(Vector3.ZERO, d, 1)
	if n == 0:
		beam_a = atan2(d.x, d.z) + 0.9
	if t > 0.0:
		return
	t = float(p["every"]) - phase * 0.03
	n += 1
	beam_a -= 0.27
	var arms: int = int(p["arms"]) + phase
	for k: int in arms:
		var a: float = beam_a + TAU * k / arms
		_row(at + Vector3(sin(a), 0, cos(a)) * 4.0, Vector3(sin(a), 0, cos(a)), 7, 3.5, 1.9, 0.75 * WARN, 0.0, 0.8, p["mark"])
	if n >= int(p["count"]):
		_done(1.5)



func _cage(_dt: float, _to: Vector3, d: Vector3) -> void:
	_go(d * 2.0, d, 1)
	if t > 0.0:
		return
	if n >= int(p["times"]) + phase:
		_done(1.4)
		return
	n += 1
	t = 1.45 - phase * 0.15
	var mid: Vector3 = soon(0.75 * WARN, 0.8)
	var out: int = run.rng.randi() % 12
	for k: int in 12:
		if posmod(k - out, 12) > 2:
			var a: float = TAU * k / 12.0
			mark(mid + Vector3(sin(a), 0, cos(a)) * 7.0, 2.0, 0.75 * WARN, 0.9, dmg(0.7), p["mark"])
	mark(mid, 5.2, 1.25 * WARN, 0.0, dmg(), p["mark"])
	Sfx.play_at("warn", mid, 0.9, -2.0)



func _wall(_dt: float, _to: Vector3, d: Vector3) -> void:
	_go(Vector3.ZERO, d, 1)
	if t > 0.0:
		return
	if n >= int(p["times"]) + phase:
		_done(1.8)
		return
	n += 1
	t = 1.5 - phase * 0.18
	var side: Vector3 = d.cross(Vector3.UP)
	var gap: int = run.rng.randi_range(-3, 3)
	for k: int in range(-6, 7):
		if absi(k - gap) > 0:
			for r: int in 2:
				_throw(at + side * k * 2.5 - d * r * 1.1 + Vector3(0, 0.8, 0), d, 11.0, dmg(0.6), p["mark"], 0.75, 4.0)
	Sfx.play_at("splash", at, 0.6, 3.0)



func _gust(dt: float, _to: Vector3, d: Vector3) -> void:
	_go(Vector3.ZERO, d, 1)
	if n == 0:
		n = 1
		t = p["secs"]
		Sfx.play_at("whoosh", at, 0.5, 5.0)
		Sfx.play_at("steam", at, 0.45, 1.0)
	_tug(dt, 4.5 + phase)
	burn -= dt
	if burn <= 0.0:
		burn = 0.1 - phase * 0.015
		n += 1
		var a: float = atan2(d.x, d.z) + run.rng.randf_range(-0.9, 0.9)
		_throw(at + Vector3(sin(a) * 2.0, 1.0, cos(a) * 2.0), Vector3(sin(a), 0, cos(a)), run.rng.randf_range(11.0, 17.0), dmg(0.45), p["bolt"], 0.42, 3.5)
		horde.burst(at + d * 3.0 + Vector3(0, 1.5, 0), 0, 2, 12.0, Color(1, 0.95, 0.9, 0.7), 0.6, 0.6)
	if t <= 0.0:
		_done(1.5)



func _reel(dt: float, to: Vector3, d: Vector3) -> void:
	_go(Vector3.ZERO, d, 1)
	if n == 0:
		n = 1
		t = 2.0
		mark(at, p["r"], 2.0 / PACE, 0.0, dmg(1.2), 3)
		Sfx.play_at("roar", at, 0.9, 4.0)
		run.say(p["words"])
	elif n == 1:
		_tug(dt, - (6.0 + phase * 1.2))
		burn -= dt
		if burn <= 0.0:
			burn = 0.15
			run.fx.ring(at, 4.0 + t * 7.0, Color("9ff0ff") if int(p["bolt"]) == 2 else Color("d8a0ff"), 0.25)
		if t <= 0.0:
			n = 2
			t = 0.1
			run.shake(0.8)
			Sfx.play_at("slam", at, 1.1, 4.0)
			ring_of(18 + phase * 5, p["bolt"], 11.0, at + Vector3(0, 1, 0))
	elif t <= 0.0:
		_done(1.6)


func _call(_dt: float, _to: Vector3, d: Vector3) -> void:
	_go(Vector3.ZERO, d, 1)
	if n == 0:
		n = 1
		t = 1.3
		Sfx.play_at("roar", at, 0.9, 4.0)
		if not (p["words"] as Array).is_empty():
			run.shouted.emit(p["words"][0], p["words"][1])
		for k: int in _more(p["count"], 0.35):
			var q: Vector3 = run.ring_spot(p["around"], float(p["around"]) + 5.0)
			horde.burst(q, 0, 5, 5.0, Color(1, 0.95, 0.9, 0.8), 0.8, 0.4)
			run.add_foe(p["foe"], q, 1 + k % 5 if k % 9 == 8 else 0)
	elif t <= 0.0:
		_done(0.9)
