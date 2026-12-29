class_name Hud
extends Control


var run: Run
var cam: Camera3D
var _hp: Control
var _xp: Control
var _coins: Label
var _level: Label
var _clock: Label
var _kills: Label
var _mood: Control
var _gaze: Control
var _bag: Control
const SLOT: float = 40.0
var _stamped: Array = []
var _held: Array = []
var _boss: Control
var _boss_name: Label
var _boss_title: Label
var _hold: Label
var _team: Control
var _toys: Control
var _gauge: Control
var _cross: Control
var _big: Label
var _small: Label
var _toast: Label
var _toast_tw: Tween
var _tipbox: PanelContainer
var _tiptext: Label
var _tip_tw: Tween
var _prompt: PanelContainer
var _prompt_text: Label
var _prompt_key: Label
var _prompt_cost: Label
var _prompt_coin: TextureRect
var _skill: Control
var _goal: Label
var _more: Label
var _marks: Control
var _named: Array[Rect2] = []
var _drain: float = 1.0
var _boss_drain: float = 1.0
var _bossy: bool = false
var _who: String = ""
var _title: String = ""
var _shut: String = ""
var _halfway: bool = false
var _voice_tw: Tween
var _next: Array = []
var _loud_until: float = 0.0
var _hurt: ColorRect
var _rush: ColorRect
var _speed: Control
var _fast: float = 0.0
var _pop: float = 0.0
var _hops: int = 0
var _stir: float = 0.0
var _close: float = 0.0
var _shown: String = ""
var _cards: VBoxContainer
var _skill_pics: Array[Texture2D] = []


const PAINTS: Array[String] = [
	"shader_type canvas_item; uniform float k = 0.0; void fragment() { vec2 q = (floor(UV * vec2(96.0, 54.0)) + 0.5) / vec2(96.0, 54.0) - 0.5; float d = smoothstep(0.32, 0.72, length(q * vec2(1.0, 0.95))); COLOR = vec4(0.95, 0.12, 0.25, floor(d * 5.0) / 5.0 * k); }",
	"shader_type canvas_item; uniform float k = 0.0; float h(float x) { return fract(sin(x * 91.7) * 4375.5); } void fragment() { vec2 q = (floor(UV * vec2(320.0, 180.0)) + 0.5) / vec2(320.0, 180.0) - 0.5; q.x *= 1.6; float a = floor((atan(q.y, q.x) / 6.2832 + 0.5) * 150.0), s = floor(TIME * 18.0), r = length(q); float on = step(1.0 - 0.30 * k, h(a + s * 7.3)) * step(0.80 - 0.28 * k * h(a * 3.1 + s), r); COLOR = vec4(1.0, 1.0, 1.0, on * 0.42 * k); }"]
static var _paints: Array[Shader] = []


static func paint(i: int) -> ShaderMaterial:
	while _paints.size() < PAINTS.size():
		var s: = Shader.new()
		s.code = PAINTS[_paints.size()]
		_paints.append(s)
	var m: = ShaderMaterial.new()
	m.shader = _paints[i]
	return m


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_marks = _paint(_draw_marks)
	_marks.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_hurt = ColorRect.new()
	_hurt.mouse_filter = MOUSE_FILTER_IGNORE
	_hurt.material = paint(0)
	add_child(_hurt)
	_hurt.set_anchors_and_offsets_preset(PRESET_FULL_RECT)

	_rush = ColorRect.new()
	_rush.mouse_filter = MOUSE_FILTER_IGNORE
	_rush.material = paint(1)
	add_child(_rush)
	_rush.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_speed = _paint(_draw_speed)
	_put(_speed, PRESET_CENTER_BOTTOM, Vector2(-120, -82))
	_speed.size = Vector2(240, 54)

	_xp = _paint(_draw_xp)
	_xp.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	_xp.custom_minimum_size.y = 30
	_xp.offset_bottom = 30
	_level = Kit.text(self, "LV 1", 20, Kit.PAPER)
	_put(_level, PRESET_TOP_RIGHT, Vector2(-168, 1))
	_level.size.x = 156
	_level.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_edge(_level)

	_bag = _paint(_draw_bag)
	_bag.position = Vector2(10, 38)
	_bag.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_clock = Kit.text(self, "0:00", 38)
	_put(_clock, PRESET_CENTER_TOP, Vector2(-120, 30))
	_clock.size.x = 240
	_clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_edge(_clock)

	_mood = _paint(_draw_mood)
	_put(_mood, PRESET_TOP_RIGHT, Vector2(-290, 38))
	_mood.size = Vector2(280, 100)
	var tr: GridContainer = GridContainer.new()
	tr.columns = 2
	tr.mouse_filter = MOUSE_FILTER_IGNORE
	tr.add_theme_constant_override("v_separation", 0)
	add_child(tr)
	_put(tr, PRESET_TOP_RIGHT, Vector2(-212, 38))
	tr.offset_right = -112
	_kills = Kit.text(tr, "", 22)
	Kit.icon(tr, "sheep", 32)
	_coins = Kit.text(tr, "0", 22, Kit.GOLD)
	Kit.icon(tr, "coin", 32)
	for l: Label in [_kills, _coins]:
		l.size_flags_horizontal = SIZE_EXPAND_FILL
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_edge(l)
	_goal = Kit.text(self, "", 19, Kit.PAPER)
	_put(_goal, PRESET_TOP_RIGHT, Vector2(-412, 158))
	_goal.size.x = 400
	_goal.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_edge(_goal)
	_more = Kit.text(self, "", 17, Kit.GOLD)
	_put(_more, PRESET_TOP_RIGHT, Vector2(-412, 182))
	_more.size.x = 400
	_more.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_edge(_more)

	_gaze = _paint(_draw_gaze)
	_place_gaze(false)
	_hp = _paint(_draw_hp)
	_put(_hp, PRESET_BOTTOM_LEFT, Vector2(16, -52))
	_hp.size = Vector2(330, 36)

	_skill = _paint(_draw_skill)
	_put(_skill, PRESET_BOTTOM_RIGHT, Vector2(-272, -116))
	_skill.size = Vector2(260, 108)

	_boss = _paint(_draw_boss)
	_put(_boss, PRESET_CENTER_TOP, Vector2(-300, 112))
	_boss.size = Vector2(600, 22)
	_boss_name = Kit.text(self, "", 27, Kit.GOLD)
	_edge(_boss_name)
	_boss_title = Kit.text(self, "", 17, Kit.PAPER, Kit.bold)
	for l: Label in [_boss_name, _boss_title]:
		_put(l, PRESET_CENTER_TOP, Vector2(-300, 78 if l == _boss_name else 136))
		l.size.x = 600
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_edge(_boss_title)

	_big = Kit.shout(self, "", 58)
	_small = Kit.text(self, "", 22, Kit.GOLD)
	_edge(_small)
	for l: Label in [_big, _small]:
		_put(l, PRESET_CENTER_TOP, Vector2(-310, 168 if l == _big else 234))
		l.size.x = 620
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.modulate.a = 0.0
	_toast = Kit.text(self, "", 21, Kit.PAPER, Kit.bold)
	_put(_toast, PRESET_CENTER, Vector2(-330, 180))
	_toast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_toast.grow_vertical = GROW_DIRECTION_BEGIN
	_toast.size = Vector2(660, 58)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.modulate.a = 0.0
	_edge(_toast)
	_tipbox = PanelContainer.new()
	_tipbox.add_theme_stylebox_override("panel", Kit.box(Kit.GLASS, Kit.GOLD, 3, 0, Vector2(16, 10)))
	_tipbox.mouse_filter = MOUSE_FILTER_IGNORE
	_tiptext = Kit.wrap(_tipbox, "", 19, Kit.PAPER)
	_tipbox.custom_minimum_size.x = 400
	add_child(_tipbox)
	_put(_tipbox, PRESET_CENTER_LEFT, Vector2(24, -60))
	_tipbox.modulate.a = 0.0

	_hold = Kit.text(self, "", 34, Kit.GOLD, Kit.bold)
	_put(_hold, PRESET_CENTER, Vector2(-400, -60))
	_hold.size.x = 800
	_hold.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_edge(_hold)
	_team = _paint(_draw_team)
	_put(_team, PRESET_BOTTOM_LEFT, Vector2(16, -184))
	_team.size = Vector2(250, 126)
	_toys = _paint(_draw_toys)
	_put(_toys, PRESET_BOTTOM_LEFT, Vector2(16, -58 - 208))
	_toys.size = Vector2(310, 208)
	_toys.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_gauge = _paint(_draw_gauge)
	_cross = _paint(_draw_cross)
	_cross.set_anchors_and_offsets_preset(PRESET_FULL_RECT)

	_prompt = Kit.panel(self, Color(1, 1, 1, 0.2), Vector2(14, 7))
	_prompt.grow_horizontal = GROW_DIRECTION_BOTH
	_put(_prompt, PRESET_CENTER, Vector2(0, 160))
	var pr: HBoxContainer = Kit.row(_prompt, 10)
	_prompt_key = Kit.text(pr, "E", 20, Kit.GOLD, Kit.bold)
	_prompt_text = Kit.text(pr, "", 20, Kit.PAPER, Kit.bold)
	_prompt_coin = Kit.icon(pr, "coin", 26)
	_prompt_cost = Kit.text(pr, "", 20, Kit.GOLD, Kit.bold)

	_cards = Kit.col(self, 6)
	_put(_cards, PRESET_CENTER_RIGHT, Vector2(-330, -110))
	_cards.custom_minimum_size.x = 310



func _put(c: Control, where: LayoutPreset, off: Vector2) -> void:
	c.set_anchors_preset(where)
	c.offset_left = off.x
	c.offset_top = off.y
	c.offset_right = off.x
	c.offset_bottom = off.y


func _edge(l: Label) -> void:
	l.add_theme_constant_override("outline_size", 7)
	l.add_theme_color_override("font_outline_color", Kit.INK)


func _paint(f: Callable) -> Control:
	var c: = Control.new()
	c.mouse_filter = MOUSE_FILTER_IGNORE
	c.draw.connect(f)
	add_child(c)
	return c


func start(r: Run) -> void:
	run = r
	_shown = "-"
	_who = ""
	_next = []
	_loud_until = 0.0
	_shouted.clear()
	_shouted_in = -1
	_boss_drain = 1.0
	_drain = 1.0
	tip_off(true)
	var over: float = 0.0 if r.quirk.gauge().is_empty() else 60.0 if r.quirk.id == "ben" else 40.0
	_put(_gauge, PRESET_BOTTOM_LEFT, Vector2(16, -54 - over))
	_gauge.size = Vector2(310, 36)
	_put(_team, PRESET_BOTTOM_LEFT, Vector2(16, -184 - over))
	_team.size = Vector2(250, 126)
	_put(_toys, PRESET_BOTTOM_LEFT, Vector2(16, -58 - 208 - over))
	_toys.size = Vector2(310, 208)
	_skill_pics = [Kit.pic("s_" + str(r.hero.data["id"])), Kit.pic("t_" + str(r.hero.data["id"])), Kit.pic("smash")]
	for c: Node in _cards.get_children():
		c.queue_free()
	r.said.connect(func(w: String) -> void: toast(w))
	r.shouted.connect(shout)
	r.got_item.connect(item)
	r.stirred.connect(func() -> void: _stir = 1.0)
	r.hero.dodged.connect(func() -> void:
		_close = 0.7
		_pop = 1.0)
	r.paired.connect(func(p: Dictionary) -> void:
		card(p["a"], "Synergy: " + str(p["name"]), p["what"], Kit.GOLD, p["b"])
		Sfx.play("evolve", 1.25, -5.0))
	r.turned.connect(func(d: Dictionary) -> void:
		shout(d["name"], d["what"])
		Sfx.play("evolve", 0.9, -1.0))
	r.boss_gone.connect(func() -> void:
		if _who.is_empty():
			return
		shout("%s is asleep" % _boss_name.text, "\"%s\"" % Story.says(_who, 1) if not Story.says(_who, 1).is_empty() else "")
		_who = "")
	r.boss_came.connect(func(n: String, t: String) -> void:
		_who = Db.FOES[r.boss_kind]["id"]
		_halfway = false
		_title = t
		_boss_name.text = n
		_boss_title.text = t
		_boss_title.add_theme_font_size_override("font_size", 17)
		if r.met.has(_who):
			_voice(Story.says(_who, 2))
		_boss_drain = 1.0
		for l: Label in [_boss_name, _boss_title]:
			l.pivot_offset = Vector2(300, 16)
			l.scale = Vector2.ONE * (2.3 if l == _boss_name else 0.2)
			var tw: Tween = create_tween()
			tw.tween_interval(0.9 if l == _boss_name else 0.0)
			tw.tween_property(l, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))



func _voice(words: String) -> void:
	if words.is_empty():
		return
	_boss_title.text = "\"%s\"" % words
	_boss_title.modulate = Color("ffe48a")
	_boss_title.add_theme_font_size_override("font_size", 25)
	if _voice_tw != null:
		_voice_tw.kill()
	_voice_tw = create_tween()
	_voice_tw.tween_interval(5.5)
	_voice_tw.tween_callback(func() -> void:
		_boss_title.text = _title
		_boss_title.modulate = Color.WHITE
		_shut = "")


func _place_gaze(boss: bool) -> void:
	_put(_gaze, PRESET_CENTER_TOP, Vector2(-240, 168 if boss else 80))
	_gaze.size = Vector2(480, 96)



func _now() -> float:
	return run.time if is_instance_valid(run) else Time.get_ticks_msec() * 0.001


const DEMOTE: PackedStringArray = ["The stone sleeper woke up", "They heard you were good", "Somebody disagrees", "Three volunteers", "Somebody important", "They are playing your song", "Silence"]
var _shouted: Dictionary = {}
var _shouted_in: int = -1
func shout(words: String, small: String) -> void:
	if words in DEMOTE and is_instance_valid(run):
		if _shouted_in != run.stage_i + 100 * run.loops:
			_shouted_in = run.stage_i + 100 * run.loops
			_shouted.clear()
		_shouted[words] = int(_shouted.get(words, 0)) + 1
		if int(_shouted[words]) > 2:
			toast("%s. %s" % [words, small])
			return
	var now: float = _now()
	if now < _loud_until:
		_next = _next.filter(func(w: Array) -> bool: return w[0] != words)
		if _next.size() < 3:
			_next.append([words, small])
		else:
			_next[2] = [words, small]
		return
	_loud_until = now + 2.1
	_big.text = words
	_small.text = small
	var wide: float = Kit.fat.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 58).x
	_big.add_theme_font_size_override("font_size", int(58.0 * minf(1.0, 600.0 / maxf(wide, 1.0))))
	_small.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_small.size.x = minf(620.0, get_viewport_rect().size.x - 680.0)
	_small.position.x = get_viewport_rect().size.x * 0.5 - _small.size.x * 0.5
	for l: Label in [_big, _small]:
		l.modulate.a = 0.0
		var tw: Tween = create_tween()
		tw.tween_property(l, "modulate:a", 1.0, 0.15)
		tw.tween_interval(1.9)
		tw.tween_property(l, "modulate:a", 0.0, 0.5)
	_big.pivot_offset = Vector2(310, 34)
	_big.scale = Vector2.ONE * 1.35
	create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(_big, "scale", Vector2.ONE, 0.35)


func tip(words: String) -> void:
	_tiptext.text = words
	_tipbox.reset_size()
	if _tip_tw != null:
		_tip_tw.kill()
	_tip_tw = create_tween()
	_tip_tw.tween_property(_tipbox, "modulate:a", 1.0, 0.2)


func tip_off(now: bool = false) -> void:
	if _tip_tw != null:
		_tip_tw.kill()
	if now:
		_tipbox.modulate.a = 0.0
		return
	_tip_tw = create_tween()
	_tip_tw.tween_property(_tipbox, "modulate:a", 0.0, 0.3)


func toast(words: String, stay: float = 2.6) -> void:
	_toast.text = words
	_toast.modulate.a = 1.0
	if _toast_tw != null:
		_toast_tw.kill()
	var tw: Tween = create_tween()
	_toast_tw = tw
	tw.tween_interval(stay)
	tw.tween_property(_toast, "modulate:a", 0.0, 0.4)


func item(id: String) -> void:
	if run._drawing and DisplayServer.get_name() != "headless":
		await get_tree().create_timer(Run.DRAW, false).timeout
		if not is_instance_valid(run) or not run.items.has(id):
			return
	var d: Dictionary = Db.item(id)
	var twice: bool = int(run.items.get(id, 0)) > 1 and run.only.is_empty()
	card(id, d["name"] + (" x%d" % run.items[id] if twice else ""), Copies.words(id, int(run.items[id]) * (2 if run.fits(id) else 1), (int(run.items[id]) - 1) * (2 if run.fits(id) else 1)) if twice else run.words_of(id) + (". " + Menus.CURSE + d["curse"] if d.has("curse") else ""), Db.RARITY_COLOR[d["r"]], "", d["r"])


func card(pic: String, name_: String, what: String, c: Color, pic2: String = "", rare: int = -1) -> void:
	var p: PanelContainer = Kit.panel(_cards, c, Vector2(10, 6))
	if rare >= 0:
		p.add_theme_stylebox_override("panel", Kit.box(Color(Kit.fill(rare).darkened(0.25), 0.95), c, 3, 0, Vector2(10, 6)))
	var h: HBoxContainer = Kit.row(p, 10)
	Kit.icon(h, pic, 52)
	if not pic2.is_empty():
		Kit.icon(h, pic2, 52)
	var v: VBoxContainer = Kit.col(h, 0)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	var top: HBoxContainer = Kit.row(v, 10)
	Kit.wrap(top, name_, 20, c.lightened(0.3)).add_theme_font_override("font", Kit.bold)
	Kit.dots(top, rare)
	Kit.wrap(v, what, 16, Kit.PAPER)
	p.modulate.a = 0.0
	var tw: Tween = p.create_tween()
	tw.tween_property(p, "modulate:a", 1.0, 0.15)
	tw.tween_interval(4.2)
	tw.tween_property(p, "modulate:a", 0.0, 0.5)
	tw.tween_callback(p.queue_free)
	var many: int = 0
	for k: int in range(_cards.get_child_count() - 1, -1, -1):
		if not _cards.get_child(k).is_queued_for_deletion():
			many += 1
			if many > (3 if Options.get_value("words") == 0 else 2):
				_cards.get_child(k).queue_free()


func _process(delta: float) -> void:
	if run == null or not visible:
		return
	var hero: Hero = run.hero
	var part: float = hero.hp / run.stat["hp"]
	_drain = maxf(part, _drain - delta * 0.5)
	_coins.text = str(int(run.coins))
	_kills.text = Kit.many(run.kills)
	_level.text = "LV %d" % run.level
	_clock.text = Kit.clock(run.time)
	(_hurt.material as ShaderMaterial).set_shader_parameter("k", clampf((0.35 - part) * 1.6, 0.0, 0.5) + clampf(1.0 - hero.calm * 3.0, 0.0, 0.5 if not Options.get_value("calm") else 0.12))
	_goal.text = _what_now()
	_more.text = _what_more()
	_hold.text = _together(hero)
	var rush: float = clampf((hero.speed_now - 14.0) / 14.0, 0.0, 1.0) if Options.get_value("lines") else 0.0
	_hurt.visible = part < 0.36 or hero.calm < 0.34
	(_rush.material as ShaderMaterial).set_shader_parameter("k", rush)
	_rush.visible = rush > 0.01
	_fast = lerpf(_fast, hero.speed_now, 1.0 - exp(- delta * 14.0))
	if hero.hops > _hops:
		_pop = 1.0
	_hops = hero.hops
	_close = maxf(0.0, _close - delta)
	_stir = maxf(0.0, _stir - delta * 0.6)
	_mood.scale = Vector2.ONE * (1.0 + 0.12 * _stir * absf(sin(_stir * 9.0)))
	_mood.pivot_offset = Vector2(228, 118)
	_pop = maxf(0.0, _pop - delta * 5.0)
	var b: bool = run.boss != null
	_boss.visible = b
	_boss_name.visible = b
	_boss_title.visible = b
	if b != _bossy:
		_bossy = b
		_place_gaze(b)
	if not _next.is_empty() and _now() >= _loud_until:
		var w: Array = _next.pop_front()
		shout(w[0], w[1])
	if b and not _halfway and run.boss.hp() < 0.5:
		_halfway = true
		_voice(Story.says(_who, 0))
	if b and (_voice_tw == null or not _voice_tw.is_running()):
		var quiz: String = run.boss.own.asked
		var why: String = run.boss.shut_words() if quiz.is_empty() else quiz
		if why != _shut:
			_shut = why
			_boss_title.text = _title if why.is_empty() else why
			_boss_title.modulate = Color.WHITE if why.is_empty() else Color("b8ffd0") if quiz.is_empty() else Color("ffe08a")
		var big: int = 17 if why.is_empty() else 30 if quiz.is_empty() else 34
		if _boss_title.get_theme_font_size("font_size") != big:
			_boss_title.add_theme_font_size_override("font_size", big)
	if b:
		_boss_drain = maxf(run.boss.hp(), _boss_drain - delta * 0.12)
	_prompt.visible = not run.prompt.is_empty() and hero.alive
	if not _prompt.visible:
		_toast.position.y = minf(size.y * 0.5 + 238.0, size.y - 124.0) - _toast.size.y
	if _prompt.visible:
		var s: PackedStringArray = run.prompt.split("|")
		_prompt_text.text = s[0]
		_prompt_text.modulate = Color.WHITE if run.prompt_ok else Color(1, 1, 1, 0.55)
		_prompt_key.text = LocalInput.name_of("use")
		_prompt_key.visible = not s[0].begins_with("Waking")
		_prompt_cost.visible = s.size() > 1
		_prompt_coin.visible = s.size() > 1
		_prompt_cost.text = s[1] if s.size() > 1 else ""
		_prompt_cost.modulate = Color.WHITE if run.prompt_ok else Color(1, 0.5, 0.5)
		var long: bool = Kit.bold.get_string_size(s[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x > 560.0
		_prompt_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if long else TextServer.AUTOWRAP_OFF
		_prompt_text.custom_minimum_size.x = 560.0 if long else 0.0
		_prompt.reset_size()
		_prompt.position.y = minf(size.y * 0.5 + 204.0, size.y - 124.0) - _prompt.size.y
		_toast.position.y = _prompt.position.y - 8.0 - _toast.size.y
		_prompt.position.x = size.x * 0.5 - _prompt.size.x * 0.5
	_refill()
	for c: Control in [_hp, _xp, _mood, _gaze, _skill, _boss, _marks, _speed, _team, _toys, _gauge, _cross]:
		c.queue_redraw()


func _together(hero: Hero) -> String:
	if run.co == null:
		return ""
	if not hero.alive and run.co.count() > 1:
		var m: Mate = run.co.mates.get(run.co.watching) if run.co.watching != 0 else null
		if m == null or not is_instance_valid(m):
			return "Fast asleep. Friends can wake you"
		var more: int = run.co.mates.values().filter(func(x: Mate) -> bool: return is_instance_valid(x) and x.alive).size()
		return "Fast asleep. Watching %s\nFriends can wake you%s" % [m.name_, ". %s: next friend" % LocalInput.name_of("skill") if more > 1 else ""]

	return "Everybody leaves in %d" % ceili(run.co.leaving) if run.co.leaving > 0.0 else ""


func _what_now() -> String:
	if run.lesson:
		return ""
	if run.fight_left() > 0:
		return "Beat %d more for an item" % run.fight_left()
	if run.boss != null:
		return ""
	if run.gate.has("node"):
		return "The gate is open" if run.things.filter(func(t: Dictionary) -> bool: return t["kind"] == "gate" and t["shut"] == "").size() < 2 else "Pick a gate"
	return "Find the gong: it calls the boss" if not run.called else ""



func _what_more() -> String:
	if run.gate.has("node") or run.fight_left() > 0 or run.ways_open() < 2 or Edition.demo():
		return ""
	if run.boss != null:
		var left: int = ceili(run.fast_goal() - run.boss_time)
		return "Another gate opens if it falls in %d:%02d" % [left / 60, left % 60] if left > 0 else ""
	return "Another gate at %d / %d beaten" % [run.kills_here, run.crowd_need()] if not run.was_crowd() else "You earned another gate"


func _refill() -> void:
	var k: String = str(run.charms) + str(run.arms.slots.map(func(w: Dictionary) -> String: return "%s%d%s" % [w["id"], w["level"], w["evo"]])) + run.only + (str(run.items.get(run.only, 0)) if not run.only.is_empty() else "") + str(run.items.has("moonkey"))
	if k == _shown:
		return
	_shown = k
	_held = []
	for w: Dictionary in run.arms.slots:
		_held.append([w["id"], str(w["level"]), 3 if w["evo"] else -1, SLOT])
	for c: Dictionary in run.charms:
		_held.append([c["id"], str(c["level"]), -1, SLOT * 0.72])
	_stamped = [run.only, "x%d" % int(run.items.get(run.only, 0))] if not run.only.is_empty() else []
	_bag.size = Vector2(4.0 * SLOT, SLOT * (1.8 if _stamped.is_empty() else 3.1))
	_bag.queue_redraw()



func _draw_bag() -> void:
	var n: int = run.arms.slots.size() if run != null else 0
	for i: int in _held.size():
		var h: Array = _held[i]
		var w: float = h[3]
		var r: = Rect2(Vector2(i * w, 0) if i < n else Vector2((i - n) * w, SLOT + 2.0), Vector2(w, w)).grow(-2)
		if int(h[2]) >= 0:
			_bag.draw_circle(r.get_center(), w * 0.48, Color(Db.RARITY_COLOR[h[2]], 0.35))
			_bag.draw_arc(r.get_center(), w * 0.48, 0, TAU, 28, Color(Db.RARITY_COLOR[h[2]], 0.9), 2.0)
		_bag.draw_texture_rect(Kit.pic(h[0]), Rect2(r.position + Vector2(2, 3), r.size), false, Color(0.06, 0.06, 0.16, 0.55))
		_bag.draw_texture_rect(Kit.pic(h[0]), r, false)
		var at: Vector2 = r.position + Vector2(0, r.size.y)
		var fs: int = 20 if i < n else 16
		_bag.draw_string_outline(Kit.bold, at, h[1], HORIZONTAL_ALIGNMENT_RIGHT, r.size.x, fs, 6, Kit.INK)
		_bag.draw_string(Kit.bold, at, h[1], HORIZONTAL_ALIGNMENT_RIGHT, r.size.x, fs, Kit.PAPER)
		if int(h[2]) >= 0 and run.items.has("moonkey"):
			_bag.draw_texture_rect(Kit.pic("moonkey"), Rect2(r.position - Vector2(5, 5), Vector2(19, 19)), false)
	if not _stamped.is_empty():
		_draw_stamp(Vector2(2, SLOT * 1.8 + (6.0 if _held.size() > n else - SLOT * 0.7)))



func _draw_stamp(at: Vector2) -> void:
	var mid: Vector2 = at + Vector2(25, 25)
	_bag.draw_circle(mid, 24.0, Color(0.1, 0.06, 0.16, 0.55))
	for k: int in 9:
		_bag.draw_arc(mid, 23.0, k * TAU / 9.0 + 0.3, (k + 1) * TAU / 9.0 + 0.3 - [0.05, 0.22, 0.03, 0.12][k % 4], 6, Color("ff4a5e"), [3.5, 2.5, 4.0][k % 3])
	_bag.draw_arc(mid, 18.5, 0, TAU, 24, Color("ff4a5e", 0.55), 1.2)
	_bag.draw_texture_rect(Kit.pic(_stamped[0]), Rect2(mid - Vector2(16, 16), Vector2(32, 32)), false)
	_bag.draw_string_outline(Kit.bold, at + Vector2(52, 24), _stamped[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 6, Kit.INK)
	_bag.draw_string(Kit.bold, at + Vector2(52, 24), _stamped[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Kit.PAPER)
	_bag.draw_string_outline(Kit.bold, at + Vector2(52, 42), "and all to come", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 5, Kit.INK)
	_bag.draw_string(Kit.bold, at + Vector2(52, 42), "and all to come", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("ff9aa6"))



func _bar(c: Control, r: Rect2, part: float, was: float, col: Color) -> void:
	c.draw_rect(r.grow(5), Kit.INK)
	c.draw_rect(r.grow(3), Color("d8a83c"))
	c.draw_rect(Rect2(r.position - Vector2(3, 3), Vector2(r.size.x + 6, 1.5)), Color("ffe9a0"))
	c.draw_rect(r.grow(1), Kit.INK)
	c.draw_rect(r, Color("2a1c34"))
	c.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(was, 0, 1), r.size.y)), Color("ffe08a"))
	var w: float = r.size.x * clampf(part, 0, 1)
	c.draw_rect(Rect2(r.position, Vector2(w, r.size.y)), col)
	c.draw_rect(Rect2(r.position, Vector2(w, r.size.y * 0.25)), col.lightened(0.4))
	c.draw_rect(Rect2(r.position + Vector2(0, r.size.y * 0.75), Vector2(w, r.size.y * 0.25)), col.darkened(0.25))


func _words(c: Control, at: Vector2, w: float, words: String, size_: int, col: Color, f: Font = Kit.bold) -> void:
	c.draw_string_outline(f, at, words, HORIZONTAL_ALIGNMENT_CENTER, w, size_, 8, Kit.INK)
	c.draw_string(f, at, words, HORIZONTAL_ALIGNMENT_CENTER, w, size_, col)


func _draw_hp() -> void:
	if run == null:
		return
	var part: float = clampf(run.hero.hp / run.stat["hp"], 0.0, 1.0)
	var r: = Rect2(5, 5, 310, 24)
	if run.quirk.id == "ben":
		_shells()
		return
	_bar(_hp, r, part, _drain, Color("e0283c"))
	if run.hero.shield > 0.5:
		_hp.draw_rect(Rect2(r.position + Vector2(0, 18), Vector2(r.size.x * minf(1.0, run.hero.shield / run.stat["hp"]), 6)), Color("8fe0ff"))
	_words(_hp, Vector2(5, 26), 310, "%d / %d" % [ceili(run.hero.hp), roundi(maxf(run.stat["hp"], ceilf(run.hero.hp)))], 25, Kit.PAPER)


func _shells() -> void:
	var most: int = run.quirk.shells_most()
	var pic: Texture2D = Kit.pic("s_ben")
	for i: int in most:
		var r: = Rect2(12 + i * 58, -20, 54, 54)
		_hp.draw_texture_rect(pic, Rect2(r.position + Vector2(2, 3), r.size), false, Color(0.06, 0.06, 0.16, 0.55))
		_hp.draw_texture_rect(pic, r, false, Color.WHITE if i < run.quirk.shells() else Color(0.12, 0.09, 0.24, 0.85))



func _draw_gauge() -> void:
	if run == null or not run.hero.alive:
		return
	var g: Array = run.quirk.gauge()
	if g.is_empty():
		return
	var r: = Rect2(5, 22, 200, 9)
	_gauge.draw_rect(r.grow(3), Kit.INK)
	_gauge.draw_rect(r, Color(1, 1, 1, 0.15))
	_gauge.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(g[0], 0.0, 1.0), r.size.y)), g[1])
	_gauge.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(g[0], 0.0, 1.0), 3)), (g[1] as Color).lightened(0.4))
	_gauge.draw_string_outline(Kit.bold, Vector2(5, 15), g[2], HORIZONTAL_ALIGNMENT_LEFT, 305, 19, 7, Kit.INK)
	_gauge.draw_string(Kit.bold, Vector2(5, 15), g[2], HORIZONTAL_ALIGNMENT_LEFT, 305, 19, (g[1] as Color).lightened(0.35))



func _draw_cross() -> void:
	if run == null or cam == null or not run.hero.alive:
		return
	var q: Quirk = run.quirk
	var glass: bool = run.items.has("magnifier")
	if not q.gun and not glass:
		return
	var c: Vector2 = _cross.size * 0.5
	var on: bool = q.aim_id >= 0
	var col: Color = Color("ff5a4a") if on else Kit.PAPER
	if q.gun:
		var gap: float = 9.0 - 4.0 * q.streak + (3.0 if q.firing else 0.0)
		for k: int in 4:
			var d: Vector2 = Vector2.RIGHT.rotated(k * PI * 0.5)
			_cross.draw_line(c + d * gap, c + d * (gap + 11.0), Kit.INK, 7.0)
			_cross.draw_line(c + d * (gap + 1.5), c + d * (gap + 9.5), col, 3.0)
		if q.streak > 0.02:
			_cross.draw_arc(c, 27.0, - PI * 0.5, - PI * 0.5 + TAU * q.streak, 32, Kit.INK, 6.0)
			_cross.draw_arc(c, 27.0, - PI * 0.5, - PI * 0.5 + TAU * q.streak, 32, Kit.GOLD, 3.0)
	else:
		_cross.draw_circle(c, 4.0, Kit.INK)
		_cross.draw_circle(c, 2.0, col)
	for f: int in q.marks:
		if not run.horde.foe_alive(f) or cam.is_position_behind(run.horde.foe_pos(f)):
			continue
		var at: Vector2 = cam.unproject_position(run.horde.foe_pos(f)) * _cross.size / get_viewport_rect().size
		_cross.draw_arc(at, 13.0, 0, TAU, 20, Kit.INK, 7.0)
		_cross.draw_arc(at, 13.0, 0, TAU, 20, Kit.GOLD, 3.0)
		for k: int in 4:
			var d: Vector2 = Vector2.RIGHT.rotated(k * PI * 0.5)
			_cross.draw_line(at + d * 8.0, at + d * 18.0, Kit.GOLD, 3.0)



func _draw_speed() -> void:
	var flow: float = run.hero.flow if run != null else 0.0
	if run == null or _fast < 10.5 and _hops < 1 and flow < 0.03:
		return
	var k: float = clampf(_fast / 32.0, 0.0, 1.0)
	var c: Color = Color("8fe0ff").lerp(Color("ffd23e"), smoothstep(0.35, 0.65, k)).lerp(Color("ff5a5a"), smoothstep(0.7, 1.0, k))
	_speed.modulate.a = clampf(maxf((_fast - 9.5) * 0.6, flow * 8.0), 0.0, 1.0)
	for i: int in 16:
		var on: bool = i < int(k * 16.0 + 0.5)
		_speed.draw_rect(Rect2(i * 15 + 1, 38 - i * 0.6, 12, 10 + i * 0.6), Kit.INK)
		_speed.draw_rect(Rect2(i * 15 + 3, 40 - i * 0.6, 8, 6 + i * 0.6), c if on else Color(1, 1, 1, 0.15))
	var words: String = "%d m/s" % roundi(_fast) + ("   hop x%d" % _hops if _hops > 1 else "")
	if _close > 0.0:
		words = "Close one!"
		c = Kit.GOLD
	_speed.draw_rect(Rect2(1, 61, 238, 9), Kit.INK)
	_speed.draw_rect(Rect2(3, 63, 234, 5), Color(1, 1, 1, 0.15))
	_speed.draw_rect(Rect2(3, 63, 234.0 * flow, 5), Kit.GOLD if flow < 0.99 else Color("fff3b8"))
	if flow > 0.1:
		_words(_speed, Vector2(244, 70), 140, "attacks +%d%%" % roundi(flow * Hero.FLOW * 100.0), 18, Kit.GOLD)
	var fs: int = 26 + int(_pop * 6.0)
	_speed.draw_string_outline(Kit.bold, Vector2(0, 26), words, HORIZONTAL_ALIGNMENT_CENTER, 240, fs, 7, Kit.INK)
	_speed.draw_string(Kit.bold, Vector2(0, 26), words, HORIZONTAL_ALIGNMENT_CENTER, 240, fs, c)


func _draw_xp() -> void:
	if run == null:
		return
	var r: = Rect2(6, 6, _xp.size.x - 12, 18)
	_bar(_xp, r, run.xp / run.need(), 0.0, Color("2f6ae8"))



func _draw_gaze() -> void:
	if run == null or not run.moon.down():
		return
	var g: Gaze = run.moon
	var c: = Vector2(240, 34)
	var open: float = clampf(g.t / Gaze.YAWN, 0.0, 1.0) * 0.6 if g.state == "yawn" else 1.0
	var safe_: bool = g.napping
	var col: Color = Color("9ff0c0") if safe_ else Color("ff7a6a") if g.caught else Color("ffe48a").lerp(Color("ff9a5a"), g.noise)
	var lid: = PackedVector2Array()
	for k: int in 25:
		var x: float = lerpf(-46.0, 46.0, k / 24.0)
		lid.append(c + Vector2(x, -26.0 * open * (1.0 - x * x / 2116.0)))
	for k: int in range(24, -1, -1):
		var x: float = lerpf(-46.0, 46.0, k / 24.0)
		lid.append(c + Vector2(x, 26.0 * maxf(open, 0.12) * (1.0 - x * x / 2116.0)))
	_gaze.draw_colored_polygon(lid, Color("fff7e0"))
	var to: Vector2 = Vector2.ZERO
	if g.state == "look":
		var off: Vector3 = (g.at - run.hero.pos) * Basis(Vector3.UP, cam.rotation.y)
		to = Vector2(off.x, off.z).limit_length(20.0) * Vector2(1.0, 0.5)
	_gaze.draw_circle(c + to, 15.0 * open, Kit.INK)
	_gaze.draw_circle(c + to + Vector2(-4, -4) * open, 4.5 * open, Color.WHITE)
	lid.append(lid[0])
	_gaze.draw_polyline(lid, Kit.INK, 9.0)
	_gaze.draw_polyline(lid, col, 4.0)
	var left: float = 1.0 - clampf(g.t / (Gaze.YAWN if g.state == "yawn" else g._long), 0.0, 1.0)
	_gaze.draw_rect(Rect2(158, 64, 164, 8), Kit.INK)
	_gaze.draw_rect(Rect2(160, 66, 160 * left, 4), col)
	if _big.modulate.a > 0.1:
		return
	_words(_gaze, Vector2(0, 94), 480, "Lying still: it can not see you" if safe_ else "Caught! Lie still, or it gets worse" if g.caught else "The moon is waking up. Get ready to lie still" if g.state == "yawn" else "It hears you run. Lie still!" if g.noise > 0.6 else "Lie still, or stay out of the light", 22, col)


func _draw_mood() -> void:
	if run == null:
		return
	var m: float = run.mood()
	var c: = Vector2(228, 48)
	var k: float = clampf(m / 7.0, 0.0, 1.0)
	_mood.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_mood.draw_circle(c, 46, Kit.INK)
	_mood.draw_arc(c, 42, - PI / 2, - PI / 2 + TAU * fmod(m, 1.0), 40, Kit.GOLD.lerp(Kit.PINK, k), 5.0)
	var face: Color = Color("fbe9b0").lerp(Color("ff9a6a"), k)
	_mood.draw_circle(c, 36, face)
	_mood.draw_circle(c + Vector2(-18, -16), 6, face.darkened(0.14))
	_mood.draw_circle(c + Vector2(20, 14), 5, face.darkened(0.14))
	for s: float in [-1.0, 1.0]:
		var e: Vector2 = c + Vector2(13.0 * s, -3)
		if k < 0.08:
			_mood.draw_arc(e, 7, 0.2, PI - 0.2, 10, Kit.INK, 3.0)
		else:
			_mood.draw_circle(e, 9, Color.WHITE)
			if k > 0.55:
				_mood.draw_circle(e + Vector2(0, 1), 6.0, Color("ff5a5a"))
			_mood.draw_circle(e + Vector2(0, 1), 4.0 - k, Kit.INK)
			var lid: float = lerpf(8.0, -8.0, k)
			_mood.draw_rect(Rect2(e.x - 10, e.y - 10, 20, clampf(10.0 + lid, 0, 20)), face)
			_mood.draw_line(e + Vector2(-10, lid + k * 5.0 * s), e + Vector2(10, lid - k * 5.0 * s), Kit.INK, 3.0 + k)
	if k < 0.5:
		_mood.draw_circle(c + Vector2(0, 18), lerpf(3.0, 8.0, k), Kit.INK)
	else:
		_mood.draw_rect(Rect2(c.x - 14, c.y + 13, 28, 13), Kit.INK)
		for i: int in 4:
			_mood.draw_rect(Rect2(c.x - 11 + i * 5.8, c.y + 16, 4.4, 7), Color.WHITE)
	var n: String = run.mood_name() + (" +%d" % run.loops if run.loops > 0 else "")
	var col: Color = Kit.PAPER.lerp(Color("ff7a7a"), maxf(k, _stir))
	_words(_mood, Vector2(168, 116), 120, n, 24, col)



func _draw_skill() -> void:
	if run == null:
		return
	_ability(2, Rect2(12, 32, 48, 48), "smash")
	_ability(1, Rect2(88, 18, 62, 62), "skill2")
	_ability(0, Rect2(180, 12, 68, 68), "skill")
	if not run.gadget.id.is_empty():
		_gadget(Rect2(-86, 14, 66, 66))


const WORKS: = Color("6ff0c0")


func _working(mid: Vector2, wide: float, part: float, secs: float) -> void:
	_skill.draw_circle(mid, wide, Color(Kit.INK, 0.45))
	_skill.draw_arc(mid, wide, 0.0, TAU, 48, Kit.INK, 11.0)
	_skill.draw_arc(mid, wide, - PI / 2, - PI / 2 + TAU * part, 48, WORKS, 6.0)
	_words(_skill, mid + Vector2(-50, 13), 100, "%.1f" % secs if secs < 3.0 else str(ceili(secs)), 38, WORKS)



func _gadget(r: Rect2) -> void:
	var g: Gadget = run.gadget
	var mid: Vector2 = r.get_center()
	var ready_: bool = g.wait <= 0.0 or g.lasts() > 0.0
	var pic: Texture2D = Kit.pic("g_" + g.id)
	_skill.draw_circle(mid, 41.0, Kit.INK)
	_skill.draw_circle(mid, 38.5, Color("b48aff") if ready_ else Kit.RIM)
	_skill.draw_circle(mid, 34.5, Kit.INK)
	_skill.draw_circle(mid, 32.5, Color("6a4ab0") if ready_ else Color("23264a"))
	_skill.draw_texture_rect(pic, r.grow(-3), false, Color.WHITE if ready_ else Color(0.75, 0.75, 0.95, 0.55))
	if g.lasts() > 0.0:
		_working(mid, 38.0, g.lasts(), g.time_left())
	elif not ready_:
		_skill.draw_arc(mid, 36.5, - PI / 2, - PI / 2 + TAU * (1.0 - g.wait / g.secs()), 40, Color("b48aff"), 4.0)
		_words(_skill, r.position + Vector2(-10, r.size.y * 0.68), r.size.x + 20.0, str(ceili(g.wait)), 34, Kit.PAPER)
	_words(_skill, Vector2(r.position.x - 24.0, 105), r.size.x + 48.0, LocalInput.name_of("gadget"), 18, Kit.PAPER)


func _ability(k: int, r: Rect2, action: String) -> void:
	var h: Hero = run.hero
	var works: float = h.lasts(k) if k < 2 else 0.0
	var ready_: bool = h.left[k] > 0 or works > 0.0
	var part: float = clampf(h.waits[k] / h.cooldown(k), 0.0, 1.0) if h.left[k] < h.charges(k) else 0.0
	_skill.draw_rect(r.grow(6), Kit.INK)
	_skill.draw_rect(r.grow(4), Kit.GOLD if ready_ else Kit.RIM)
	_skill.draw_rect(r.grow(1), Kit.INK)
	_skill.draw_rect(r, Color("4a5096") if ready_ else Color("23264a"))
	_skill.draw_texture_rect(_skill_pics[k], r.grow(-3), false)
	if works > 0.0:
		_working(r.get_center(), r.size.x * 0.6, works, h.skill_on)
	elif part > 0.0:
		_skill.draw_rect(Rect2(r.position, Vector2(r.size.x, floorf(r.size.y * part / 4.0) * 4.0)), Color(Kit.INK, 0.72 if not ready_ else 0.35))
		if not ready_ and k < 2:
			_words(_skill, r.position + Vector2(-10, r.size.y * 0.68), r.size.x + 20.0, str(ceili(h.waits[k])), 38, Kit.PAPER)
	if h.charges(k) > 1:
		_words(_skill, r.position + Vector2(r.size.x - 20.0, 16), 28, str(h.left[k]), 22, Kit.GOLD)
	_words(_skill, Vector2(r.position.x - 24.0, 105), r.size.x + 48.0, LocalInput.name_of(action), 18, Kit.PAPER)


func _draw_boss() -> void:
	if run == null or run.boss == null:
		return
	_bar(_boss, Rect2(0, 0, 600, 18), run.boss.hp(), _boss_drain, Color("d8283c") if run.boss.shut_words().is_empty() else Color("6f8fc8"))
	if run.boss.second != null and run.boss.form == 0:
		var x: float = 600.0 * float(run.boss.second.def["at"])
		_boss.draw_rect(Rect2(x - 4, -9, 8, 36), Kit.INK)
		for k: int in 4:
			_boss.draw_rect(Rect2(x - 2, -7 + k * 9, 4, 5), Color("fff7e0"))



func _draw_team() -> void:
	if run == null or run.co == null:
		return
	var y: float = _team.size.y
	for m: Mate in run.co.mates.values():
		y -= 40.0
		var r: = Rect2(0, y, 34, 34)
		_team.draw_rect(r, Kit.INK)
		_team.draw_rect(r.grow(-2), m.color)
		_team.draw_rect(r.grow(-4), Color("2c3060"))
		_team.draw_texture_rect(Kit.pic(m.hero), r.grow(-4), false, Color.WHITE if m.alive else Color(0.5, 0.5, 0.8))
		var bar: = Rect2(44, y + 22, 150, 9)
		_team.draw_rect(bar.grow(2), Kit.INK)
		_team.draw_rect(bar, Color("2a1c34"))
		_team.draw_rect(Rect2(bar.position, Vector2(bar.size.x * (m.hp if m.alive else 0.0), bar.size.y)), Color("e0283c"))
		var words: String = "%s  Zzz" % m.name_ if not m.alive else "%s  choosing" % m.name_ if m.choosing else m.name_
		_team.draw_string_outline(Kit.bold, Vector2(44, y + 16), words, HORIZONTAL_ALIGNMENT_LEFT, 200, 19, 6, Kit.INK)
		_team.draw_string(Kit.bold, Vector2(44, y + 16), words, HORIZONTAL_ALIGNMENT_LEFT, 200, 19, m.color.lightened(0.3))



func _draw_toys() -> void:
	if run == null or run.toys == null:
		return
	var y: float = _toys.size.y - (40.0 * run.co.mates.size() if run.co != null else 0.0)
	for id: String in Toys.SIZE:
		var some: Array = run.toys.list.filter(func(o: Dictionary) -> bool: return o["id"] == id)
		if some.is_empty():
			continue
		var t: Dictionary = some[0]
		for o: Dictionary in some:
			if o["out"] > t["out"] or t["out"] <= 0.0 and o["hp"] < t["hp"]:
				t = o
		var x: float = 0.0
		y -= 28.0
		var out: float = t["out"]
		var pic: = Rect2(x, y, 25, 25)
		_toys.draw_rect(pic, Kit.INK)
		_toys.draw_rect(pic.grow(-1.5), Color("8a94d8") if out <= 0.0 else Color("5a5078"))
		_toys.draw_rect(pic.grow(-3), Color("2c3060"))
		_toys.draw_texture_rect(Kit.pic(t["id"]), pic.grow(-2), false, Color.WHITE if out <= 0.0 else Color(0.5, 0.5, 0.75))
		var bar: = Rect2(x + 32, y + 8, 110, 9)
		var part: float = float(t["hp"]) if out <= 0.0 else 0.0
		_toys.draw_rect(bar.grow(2), Kit.INK)
		_toys.draw_rect(bar, Color("2a1c34"))
		var c: Color = Color("8a80a8") if out > 0.0 else Color("58c878").lerp(Color("ff7a3a"), smoothstep(0.6, 0.25, part))
		_toys.draw_rect(Rect2(bar.position, Vector2(bar.size.x * part, bar.size.y)), c)
		_toys.draw_rect(Rect2(bar.position, Vector2(bar.size.x * part, 3)), c.lightened(0.35))
		if some.size() > 1:
			_words(_toys, Vector2(x + 146, y + 20), 44, "x%d" % some.size(), 18, Kit.GOLD)
		if out > 0.0:
			_words(_toys, Vector2(x + 32, y + 18), 110, "Broken", 14, Kit.PAPER)



func _draw_marks() -> void:
	if run == null or cam == null:
		return
	if run.co != null:
		for m: Mate in run.co.mates.values():
			var far: float = run.hero.pos.distance_to(m.pos)
			if not m.alive and (far > 14.0 or cam.is_position_behind(m.position)):
				_mark(m.position + Vector3(0, 3.6, 0), "zed", far, true, "Wake %s" % m.name_)
			elif far > 26.0 or cam.is_position_behind(m.position):
				_mark(m.position + Vector3(0, 3.6, 0), m.hero, far, true, m.name_)
	if not run.hero.alive:
		return
	for d: Dictionary in run.pests.all.values():
		var hot: bool = d["purse"] > 0.0 or d["kind"] == Pests.SNOOZER and d["since"] >= 0.0
		if hot:
			_mark(d["at"] + Vector3(0, 2.6, 0), Db.FOES[d["kind"]]["id"], run.hero.pos.distance_to(d["at"]), true)
	var gates: int = 0
	_named.clear()
	_put_.clear()
	var seen: Dictionary = {}
	for id: String in run.trail:
		if seen.has(id) or not run.choir.friends.has(id) or run.lesson:
			continue
		var at: = Vector2(get_viewport_rect().size.x - 46.0 - 32.0 * (seen.size() % 6), 186.0 + 32.0 * int(seen.size() / 6))
		seen[id] = true
		_marks.draw_texture_rect(Kit.pic("s_" + id), Rect2(at, Vector2(30, 30)), false, Color.WHITE)
	var close: Array = []
	for t: Dictionary in run.things:
		if not t["used"] and not t["kind"] in ["trampoline", "ware", "gong", "gate", "friend", "page", "moonchest"]:
			close.append(run.hero.pos.distance_squared_to(t["at"]))
	close.sort()
	var most: float = minf(45.0 * 45.0, close[2] if close.size() > 2 else INF) + 0.01 if run.boss == null else 0.0
	for t: Dictionary in run.things:
		if t["used"] or t["kind"] in ["trampoline", "ware"]:
			continue
		var d: float = run.hero.pos.distance_to(t["at"])
		var main_: bool = t["kind"] in ["gong", "gate"]
		if t["kind"] == "friend":
			if d > 3.0 and (d < 70.0 or run.stage_time > 60.0):
				_mark(t["at"] + Vector3(0, 3.2, 0), "s_" + run.here()["id"], d, d < 40.0)
			continue
		if t["kind"] == "page" and d < 90.0 and (d < 45.0 or run.stage_time > 45.0):
			_mark(t["at"] + Vector3(0, 2.6, 0), "page", d, d < 45.0)
			continue
		if t["kind"] == "moonchest" and d < 80.0:
			_mark(t["at"] + Vector3(0, 4.2, 0), "moonchest", d, true)
			continue
		if not main_ and d * d > most:
			continue
		if t["kind"] == "gong" and run.gate.has("node"):
			continue
		if t["kind"] == "gate":
			gates += 1
			if t["shut"] != "":
				if d < 40.0:
					_mark(t["at"] + Vector3(0, 6.5, 0), "gate", d, false, "Shut", gates % 2 == 0)
				continue
			_mark(t["at"] + Vector3(0, 6.5, 0), "gate", d, true, "Once more" if t["to"] == "again" else Db.STAGES[Db.stage_at(t["to"])]["name"], gates % 2 == 0)
			continue
		_mark(t["at"] + Vector3(0, 6.5 if main_ else 3.0, 0), t["kind"], d, main_)
	if run.moon != null and run.moon.looking() and not run.moon.napping:
		var eye: Vector3 = run.moon.at + Vector3(0, 1.5, 0)
		var at_: Vector2 = cam.unproject_position(eye)
		if cam.is_position_behind(eye) or not get_viewport_rect().grow(-40.0).has_point(at_):
			_mark(eye, "", run.hero.pos.distance_to(run.moon.at), true, "Its light")
	if run.boss != null and run.boss.own != null and not run.boss.own.goals.is_empty():
		var best: Array = []
		var least: float = INF
		for g: Array in run.boss.own.goals:
			var l: float = run.hero.pos.distance_to(g[0])
			if l < least:
				least = l
				best = g
		_point(best, least)
	elif run.boss != null:
		var far: float = run.hero.pos.distance_to(run.boss.at)
		var mid: Vector3 = run.boss.at + Vector3(0, 3, 0)
		if far > 40.0 or cam.is_position_behind(mid) or not get_viewport_rect().has_point(cam.unproject_position(mid)):
			_mark(run.boss.at + Vector3(0, 7.5, 0), "", far, true)



func _point(g: Array, far: float) -> void:
	var col: Color = Color("5dff9a") if g[3] else Color("ffd45a")
	if g[3] and Vector2(run.hero.pos.x - g[0].x, run.hero.pos.z - g[0].z).length() < float(g[1]) * 0.8:
		return
	var s: Vector2 = get_viewport_rect().size
	var at: Vector3 = g[0] + Vector3(0, 3.4, 0)
	var p: Vector2 = cam.unproject_position(at)
	var way: = Vector2.DOWN
	var safe: = Rect2(150, 215, s.x - 300, s.y - 215 - 190)
	if cam.is_position_behind(at):
		p = s - p
		p.y = s.y + 200.0
	if not cam.is_position_behind(at) and Rect2(Vector2(40, 20), s - Vector2(80, 60)).has_point(p):
		p = p.clamp(safe.position, safe.end) - Vector2(0, 8.0 + 6.0 * absf(sin(run.time * 5.0)))
	else:
		var c: Vector2 = safe.get_center()
		var v: Vector2 = p - c
		way = v.normalized()
		p = c + v * minf(safe.size.x * 0.5 / maxf(1.0, absf(v.x)), safe.size.y * 0.5 / maxf(1.0, absf(v.y)))
	var side: Vector2 = way.orthogonal()
	for k: int in 2:
		var w: float = 6.0 if k == 0 else 0.0
		_marks.draw_colored_polygon(PackedVector2Array([p + way * (26.0 + w * 1.5), p + side * (24.0 + w * 1.4) - way * (8.0 + w), p - way * (1.0 - w * 0.0 + w), p - side * (24.0 + w * 1.4) - way * (8.0 + w)]), Kit.INK if k == 0 else col)
	var words: String = str(g[2]) if far < 9.0 or way == Vector2.DOWN else "%s, %d m" % [g[2], int(far)]
	var to: = p + Vector2(-150, -20.0 if way.y > -0.5 else 48.0)
	_marks.draw_string_outline(Kit.bold, to, words, HORIZONTAL_ALIGNMENT_CENTER, 300, 28, 8, Kit.INK)
	_marks.draw_string(Kit.bold, to, words, HORIZONTAL_ALIGNMENT_CENTER, 300, 28, col)


var _put_: PackedVector2Array = []

func _mark(at: Vector3, pic: String, d: float, strong: bool, name_: String = "", over: bool = false) -> void:
	var s: Vector2 = get_viewport_rect().size
	var behind: bool = cam.is_position_behind(at)
	var p: Vector2 = cam.unproject_position(at)
	if behind:
		p = s - p
		p.y = s.y
	var pad: = Vector2(70, 130)
	var out: bool = behind or p.x < pad.x or p.x > s.x - pad.x or p.y < pad.y or p.y > s.y - 100.0
	if out and not strong:
		return
	var to_: = Vector2.ZERO
	if out:
		var c: Vector2 = s * 0.5
		var v: Vector2 = p - c
		var k: float = minf((c.x - pad.x) / maxf(1.0, absf(v.x)), (c.y - 130.0) / maxf(1.0, absf(v.y)))
		p = c + v * k
		var n: Vector2 = v.normalized()
		var box: Rect2 = Rect2(_bag.position, _bag.size).grow(36.0)
		if box.has_point(p):
			if box.end.x - p.x < box.end.y - p.y:
				p.x = box.end.x
			else:
				p.y = box.end.y
		if p.x < 340.0 and p.y > s.y - 270.0:
			p = Vector2(340.0, p.y) if n.y > 0.5 else Vector2(p.x, s.y - 270.0)
		to_ = n
	var r: float = 21.0 if strong else 14.0
	var a: float = 1.0 if strong else clampf(1.4 - d / 45.0, 0.25, 0.9) * (1.0 - clampf(run.loud * 1.6 - 0.4, 0.0, 1.0))
	if a < 0.03:
		return
	if run.boss != null and absf(p.x - s.x * 0.5) < 340.0 and p.y < 205.0:
		p.y = 205.0
	if p.x > s.x - 320.0 and p.y < 236.0:
		p = Vector2(p.x, 236.0) if s.x - p.x < 236.0 or p.y > 120.0 else Vector2(s.x - 320.0, p.y)
	if p.x > s.x - 420.0 and p.y > s.y - 176.0:
		p.y = s.y - 176.0
	if absf(p.x - s.x * 0.5) < 420.0 and p.y > s.y - 176.0:
		p.y = s.y - 176.0
	var mid_: Vector2 = s * 0.5
	if out and absf(p.x - mid_.x) < 250.0 and p.y > mid_.y - 40.0 and p.y < s.y:
		p.x = mid_.x + (250.0 if p.x >= mid_.x else -250.0)
	for c: Control in [_toast, _prompt, _gaze, _tipbox]:
		if c.visible and c.modulate.a > 0.05 and (c != _gaze or run.moon != null and run.moon.looking()) and (c != _toast or not _toast.text.is_empty()):
			var words_: Rect2 = Rect2(c.position, c.size)
			if c == _toast:
				var w: float = minf(c.size.x, Kit.bold.get_string_size(_toast.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x)
				words_ = Rect2(c.position.x + (c.size.x - w) * 0.5, c.position.y + c.size.y - _toast.get_line_count() * 28.0, w, _toast.get_line_count() * 28.0)
			if words_.grow_individual(r + 70.0, r + 34.0, r + 70.0, r + 26.0).has_point(p):
				p.y = words_.position.y - r - 30.0
	if not name_.is_empty() and _cards.get_child_count() > 0 and Rect2(_cards.position, _cards.size).grow_individual(130.0, 40.0, 60.0, 40.0).has_point(p):
		p.x = _cards.position.x - 150.0
	for k: int in 4:
		if not Array(_put_).any(func(o: Vector2) -> bool: return absf(o.x - p.x) < (54.0 if name_.is_empty() else 270.0) and absf(o.y - p.y) < (58.0 if name_.is_empty() else 66.0)):
			break
		p.y += -60.0 if name_.is_empty() and p.x < s.x - 320.0 else 68.0
	if strong:
		_put_.append(p)
	p = p.round()
	if out:
		_marks.draw_colored_polygon(PackedVector2Array([p + to_ * 38.0, p + to_.orthogonal() * 12.0 + to_ * 24.0, p - to_.orthogonal() * 12.0 + to_ * 24.0]), Kit.GOLD)
	_marks.draw_rect(Rect2(p, Vector2.ZERO).grow(r + 4.0), Color(Kit.INK, a))
	_marks.draw_rect(Rect2(p, Vector2.ZERO).grow(r + 2.0), Color(Kit.GOLD if strong else Kit.RIM, a))
	_marks.draw_rect(Rect2(p, Vector2.ZERO).grow(r), Color("4a5096" if pic != "" else "c2204a", a))
	if pic != "":
		_marks.draw_texture_rect(Kit.pic(pic), Rect2(p - Vector2(r, r) * 0.95, Vector2(r, r) * 1.9), false, Color(1, 1, 1, a))
	else:
		_marks.draw_string(Kit.fat, p + Vector2(-20, 10), "!", HORIZONTAL_ALIGNMENT_CENTER, 40, 28, Kit.PAPER)
	if strong:
		var mid: float = p.x
		var down: float = 0.0
		if not name_.is_empty():
			var w: float = Kit.bold.get_string_size("%s, %d m" % [name_, int(d)], HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
			mid = clampf(p.x, w * 0.5 + 12.0, s.x - w * 0.5 - 12.0)
			var plate: = Rect2(mid - w * 0.5, p.y + (- r - 30.0 if over else r + 4.0), w, 24.0)
			for k: int in 5:
				if not _named.any(func(o: Rect2) -> bool: return o.intersects(plate)):
					break
				plate.position.y += 25.0
				down += 25.0
			_named.append(plate)
		var words: String = "%d m" % int(d) if name_.is_empty() else "%s, %d m" % [name_, int(d)]
		var to: = Vector2(mid - 130.0, p.y + down + (- r - 12.0 if over else r + 22.0))
		_marks.draw_string_outline(Kit.bold, to, words, HORIZONTAL_ALIGNMENT_CENTER, 260, 21, 6, Kit.INK)
		_marks.draw_string(Kit.bold, to, words, HORIZONTAL_ALIGNMENT_CENTER, 260, 21, Kit.PAPER if name_.is_empty() else Kit.GOLD)
