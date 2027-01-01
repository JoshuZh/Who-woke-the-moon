class_name SteamLink
extends RefCounted


const APP_ID: int = 480
const FULL_GAME_ID: int = 0

static var steam: Object = null
static var ready_ok: bool = false


static func start() -> void:
	if ready_ok or not Engine.has_singleton("Steam"):
		return
	steam = Engine.get_singleton("Steam")
	if steam.isSteamRunning() and int((steam.steamInitEx(APP_ID, true) as Dictionary).get("status", -1)) == 0:
		ready_ok = true



static func my_name() -> String:
	return str(steam.getPersonaName()) if ready_ok else str(Options.get_value("name"))



static func achieve(id: String) -> void:
	if ready_ok and APP_ID != 480 and not Edition.demo():
		steam.setAchievement(id)
		steam.storeStats()


static func sync(have: Dictionary, endless: bool = false) -> void:
	if not ready_ok or APP_ID == 480 or Edition.demo() or endless or not steam.has_method("getAchievement"):
		return
	var any: bool = false
	for id: String in have:
		var got: Variant = steam.getAchievement(id)
		if got is Dictionary and not bool((got as Dictionary).get("achieved", false)):
			steam.setAchievement(id)
			any = true
	if any:
		steam.storeStats()


static func nudge(id: String, have: int, need: int) -> void:
	if not ready_ok or APP_ID == 480 or Edition.demo() or have <= 0 or have >= need or not steam.has_method("indicateAchievementProgress"):
		return
	steam.indicateAchievementProgress(id, have, need)


static func store_page() -> void:
	if ready_ok and FULL_GAME_ID != 0:
		steam.activateGameOverlayToStore(FULL_GAME_ID, 0)
	else:
		OS.shell_open("https://store.steampowered.com/app/%d" % FULL_GAME_ID if FULL_GAME_ID != 0 else "https://store.steampowered.com/search/?term=Who+Woke+the+Moon")



static var _deck: int = -1
static var _input_up: bool = false


static func on_deck() -> bool:
	if _deck < 0:
		if OS.get_environment("SteamDeck") == "1":
			_deck = 1
		elif not ready_ok:
			return false
		else:
			_deck = int(steam.has_method("isSteamRunningOnSteamDeck") and bool(steam.isSteamRunningOnSteamDeck()))
	return _deck == 1


static func pad_type(dev: int) -> int:
	if not ready_ok or not steam.has_method("getInputTypeForHandle") or not steam.has_method("getControllerForGamepadIndex"):
		return -1
	if not _input_up and steam.has_method("inputInit"):
		_input_up = true
		steam.inputInit()
	var h: int = int(steam.getControllerForGamepadIndex(dev))
	return int(steam.getInputTypeForHandle(h)) if h != 0 else -1


static func keyboard(r: Rect2) -> void:
	if ready_ok and steam.has_method("showFloatingGamepadTextInput"):
		steam.showFloatingGamepadTextInput(0, int(r.position.x), int(r.position.y), int(r.size.x), int(r.size.y))
