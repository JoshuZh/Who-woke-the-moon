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
	if ready_ok and APP_ID != 480:
		steam.setAchievement(id)
		steam.storeStats()


static func store_page() -> void:
	if ready_ok and FULL_GAME_ID != 0:
		steam.activateGameOverlayToStore(FULL_GAME_ID, 0)
	else:
		OS.shell_open("https://store.steampowered.com/app/%d" % FULL_GAME_ID if FULL_GAME_ID != 0 else "https://store.steampowered.com/search/?term=Who+Woke+the+Moon")
