class_name NightPages
extends RefCounted


const EDGE: = Color("c9a6ff")
const LADDER: = Color("ff9a5a")

var m: Menus


func _init(menus: Menus) -> void:
	m = menus


func _calm() -> bool:
	return Time.get_ticks_msec() - m._open_at < Menus.CALM


func _mid(l: Label) -> Label:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l




func wish() -> void:
	var night: Tonight = m.run.night
	var v: VBoxContainer = m._frame(Vector2(40, 30))
	Kit.push(v)
	var inside: VBoxContainer = m._tall(v, EDGE)
	_mid(Kit.shout(inside, "One wish before bed", 52, EDGE))
	_mid(Kit.text(inside, "It lasts until morning. Pick one", 18, Kit.SOFT))
	var row: VBoxContainer = Kit.col(inside, 8)
	for i: int in night.wishes.size():
		var d: Dictionary = Nights.wish(night.wishes[i])
		m._big_card(row, i, d["pic"], d["name"], "", [d["what"]] + ([Menus.CURSE + d["catch"]] if d.has("catch") else []), Db.DEVIL if d.has("catch") else Db.ANGEL, func() -> void:
			if _calm():
				return
			Sfx.play("card", 1.0, -2.0)
			night.make_wish(i)
			m.resume.emit())
	Kit.push(v)




func visit() -> void:
	var night: Tonight = m.run.night
	var d: Dictionary = night.visit
	var v: VBoxContainer = m._frame(Vector2(40, 30))
	Kit.push(v)
	var inside: VBoxContainer = m._tall(v, EDGE)
	inside.add_theme_constant_override("separation", 14)
	_mid(Kit.shout(inside, d["name"], 46, EDGE))
	var top: HBoxContainer = Kit.row(inside, 20)
	var slot: PanelContainer = Kit.panel(top, EDGE, Vector2(12, 12))
	slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	Kit.icon(slot, d["pic"], 144)
	var words: Label = Kit.wrap(top, d["words"] if night.answer.is_empty() else night.answer, 21)
	words.custom_minimum_size.x = 600
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if not night.answer.is_empty():
		m._first = Kit.button(inside, "Go on", func() -> void:
			if _calm():
				return
			night.leave()
			m.resume.emit(), true)
		m._first.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		Kit.push(v)
		return
	var list: VBoxContainer = Kit.col(inside, 8)
	var all: Array = night.choices()
	for i: int in all.size():
		_choice(list, all[i], func() -> void:
			if _calm():
				return
			night.choose(i)
			m.open("visit"))
	_mid(Kit.text(inside, "You have %d %s and %d health" % [int(m.run.coins), "coin" if int(m.run.coins) == 1 else "coins", ceili(m.run.hero.hp)], 16, Kit.SOFT))
	Kit.push(v)



func _choice(list: Node, c: Array, go: Callable) -> void:
	var b: Button = Kit.button(list, "", go)
	b.disabled = not c[2]
	b.custom_minimum_size = Vector2(780, 74)
	var v: VBoxContainer = Kit.col(b, -2)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 10)
	v.offset_left = 22
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	Kit.text(v, c[0], 20, Kit.PAPER if c[2] else Color(Kit.PAPER, 0.4))
	Kit.wrap(v, c[1], 16, Kit.GOLD if c[2] else Color(Kit.SOFT, 0.5)).add_theme_constant_override("line_spacing", -4)
	v.offset_right = -22
	var room: Callable = func() -> void: b.custom_minimum_size.y = maxf(74.0, v.get_combined_minimum_size().y + 22.0)
	v.minimum_size_changed.connect(room)
	room.call_deferred()
	if m._first == null and c[2]:
		m._first = b




func dream() -> void:
	var day: String = Nights.today()
	var d: Dictionary = Nights.daily(day)
	var who: Dictionary = Db.hero(d["hero"])
	var v: VBoxContainer = m._frame()
	m._head(v, "The Dream of the Day")
	var p: PanelContainer = Kit.panel(v, EDGE, Vector2(22, 16))
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	p.custom_minimum_size.x = 620
	var c: VBoxContainer = Kit.col(p, 9)
	var date: HBoxContainer = Kit.row(c, 12)
	Kit.shout(date, Nights.spoken(day), 40, EDGE)
	Kit.push(date).size_flags_vertical = Control.SIZE_FILL
	var left: int = 86400 - int(Time.get_unix_time_from_system()) % 86400
	Kit.text(date, "The next one comes in %d h %02d min" % [left / 3600, left / 60 % 60], 15, Kit.SOFT).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	Kit.wrap(c, "Everybody gets the same night today: the same places, the same hero, the same two rules.", 17)
	m._fact(c, who["id"], who["name"], "You dream you are somebody else. It does not matter if you own this one")
	for t: String in d["twists"]:
		var w: Dictionary = Nights.TWISTS[Db.at(Nights.TWISTS, t)]
		m._fact(c, w["pic"], w["name"], w["what"])
	Kit.text(c, "Nothing you bought with Zs counts here, and every item and place is open", 16, Kit.SOFT)
	var mine: HBoxContainer = Kit.row(c, 10)
	var best: int = int(m.progress.daily.get(day, 0))
	Kit.text(mine, "Your best today: %s" % (Kit.many(best) if best > 0 else "not dreamt yet, and worth %d Zs extra" % Nights.DAILY_ZS), 20, Kit.GOLD if best > 0 else Kit.TEAL, Kit.bold)
	var week: HBoxContainer = Kit.row(c, 8)
	var now: int = Time.get_unix_time_from_datetime_string(day)
	for k: int in 7:
		var one: String = Time.get_date_string_from_unix_time(now - (6 - k) * 86400)
		var cell: VBoxContainer = Kit.col(week, 0)
		var done: bool = m.progress.daily.has(one)
		var slot: PanelContainer = Kit.panel(cell, Kit.GOLD if done else Color("6a72b0"), Vector2(8, 6))
		var pic: TextureRect = Kit.icon(slot, "zed", 38)
		pic.modulate = Color.WHITE if done else Color(0.3, 0.28, 0.5, 0.6)
		_mid(Kit.text(cell, "Today" if k == 6 else str(int(one.right(2))), 14, Kit.SOFT))
	var row: int = Nights.dreamt_of_7(m.progress.daily, day)
	if row > 0:
		Kit.text(week, "Dreamt %d of the last 7 nights" % row, 20, Kit.GOLD).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	Kit.text(c, Nights.tomorrow(day), 17, Kit.SOFT)
	Kit.push(v)
	var low: HBoxContainer = Kit.row(v, 14)
	Kit.button(low, "Back", m.go_back).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	m._first = Kit.button(low, "Dream it", func() -> void: m.daily.emit(day), true)
	if m.progress.daily_first.has(day):
		m.copy_button(low, day)
	m.show_hero.emit(who["id"])
