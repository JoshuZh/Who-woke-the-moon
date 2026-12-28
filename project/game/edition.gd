class_name Edition
extends RefCounted


const DEMO_HEROES: PackedStringArray = ["goose", "knight"]
const DEMO_WEAPONS: PackedStringArray = ["honk", "spoon", "needles", "crackers", "cymbals", "banana"]
const DEMO_GADGETS: PackedStringArray = ["alarm", "umbrella", "duck", "slippers"]
const DEMO_LEVELS: int = 2

static var _demo: int = -1


static func demo() -> bool:
	if _demo < 0:
		_demo = int(OS.has_feature("demo") or OS.get_cmdline_user_args().has("--demo"))
	return _demo == 1


static func version() -> String:
	return str(ProjectSettings.get_setting("application/config/version")) + ("-demo" if demo() else "")


static func stages() -> int:
	return 1 if demo() else Db.STAGES.size()


static func has_hero(id: String) -> bool:
	return not demo() or DEMO_HEROES.has(id)


static func has_weapon(id: String) -> bool:
	return not demo() or DEMO_WEAPONS.has(id)


static func has_gadget(id: String) -> bool:
	return not demo() or DEMO_GADGETS.has(id)


static func has_level(i: int) -> bool:
	return not demo() or i < DEMO_LEVELS
