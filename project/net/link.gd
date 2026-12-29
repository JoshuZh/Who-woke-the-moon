class_name Link
extends Node



signal got(from: int, what: String, args: Array)
signal joined(id: int)
signal left(id: int)
signal ready_
signal lost(why: String)
signal invited(lobby_id: int)

const PORT: int = 24612
const MOST: int = 4
const FRIENDS_ONLY: int = 1

var status: String = ""
var lobby: int = 0
var _peer: MultiplayerPeer
var _hosting: bool = false


func _ready() -> void:
	multiplayer.peer_connected.connect(func(id: int) -> void: joined.emit(id))
	multiplayer.peer_disconnected.connect(func(id: int) -> void: left.emit(id))
	multiplayer.connected_to_server.connect(func() -> void: ready_.emit())
	multiplayer.connection_failed.connect(func() -> void: _gone("Nobody answered there"))
	multiplayer.server_disconnected.connect(func() -> void: _gone("The host has gone to bed"))
	if SteamLink.ready_ok:
		SteamLink.steam.lobby_created.connect(_made)
		SteamLink.steam.lobby_joined.connect(_entered)
		SteamLink.steam.join_requested.connect(func(id: int, _friend: int) -> void: invited.emit(id))



func on() -> bool:
	return _peer != null and _peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED


func is_host() -> bool:
	return _peer != null and multiplayer.is_server()


func me() -> int:
	return multiplayer.get_unique_id() if _peer != null else 1


func host() -> bool:
	close()
	var e: = ENetMultiplayerPeer.new()
	if e.create_server(PORT, MOST - 1) != OK:
		status = "This PC is hosting already"
		return false
	_take(e)
	status = "Friends on this network can join with %s" % address()
	ready_.emit()
	return true


func join(where: String) -> bool:
	close()
	var part: PackedStringArray = where.strip_edges().split(":")
	var e: = ENetMultiplayerPeer.new()
	if part[0].is_empty() or e.create_client(part[0], int(part[1]) if part.size() > 1 else PORT) != OK:
		status = "That is not an address"
		return false
	_take(e)
	status = "Knocking..."
	return true



static func address() -> String:
	for a: String in IP.get_local_addresses():
		if a.begins_with("192.168.") or a.begins_with("10.") or a.begins_with("172."):
			return a
	return "127.0.0.1"




func host_steam() -> bool:
	if not SteamLink.ready_ok:
		status = "Steam is not running"
		return false
	close()
	_hosting = true
	SteamLink.steam.createLobby(FRIENDS_ONLY, MOST)
	status = "Making the beds..."
	return true


func join_lobby(id: int) -> void:
	if not SteamLink.ready_ok or id == 0:
		return
	close()
	status = "Joining your friend..."
	SteamLink.steam.joinLobby(id)


func invite() -> void:
	if lobby != 0:
		SteamLink.steam.activateGameOverlayInviteDialog(lobby)



static func lobby_from(args: PackedStringArray) -> int:
	var i: int = args.find("+connect_lobby")
	return int(args[i + 1]) if i >= 0 and i + 1 < args.size() else 0


func _made(result: int, id: int) -> void:
	if result != 1:
		_gone("Steam could not make a lobby (%d)" % result)
		return
	lobby = id
	SteamLink.steam.setLobbyData(id, "game", "who_woke_the_moon")
	var p: MultiplayerPeer = ClassDB.instantiate("SteamMultiplayerPeer")
	if p == null or p.call("host_with_lobby", id) != OK:
		_gone("Steam could not host")
		return
	_take(p)
	status = "Only friends you invite can join"
	ready_.emit()


func _entered(id: int, _perms: int, _locked: bool, response: int) -> void:
	if _hosting:
		return
	if response != 1:
		_gone("The lobby is full or gone")
		return
	lobby = id
	var p: MultiplayerPeer = ClassDB.instantiate("SteamMultiplayerPeer")
	if p == null or p.call("connect_to_lobby", id) != OK:
		_gone("Steam could not connect")
		return
	_take(p)
	status = "Knocking..."




func _take(p: MultiplayerPeer) -> void:
	_peer = p
	multiplayer.multiplayer_peer = p


func _gone(why: String) -> void:
	close()
	status = why
	lost.emit(why)


func close() -> void:
	if lobby != 0 and SteamLink.ready_ok:
		SteamLink.steam.leaveLobby(lobby)
	lobby = 0
	_hosting = false
	if _peer != null:
		_peer.close()
	_peer = null
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()


func kick(id: int) -> void:
	if is_host():
		multiplayer.disconnect_peer(id)



func send(to: int, what: String, args: Array, sure: bool = true) -> void:
	if not on():
		return
	if to != 0 and not multiplayer.get_peers().has(to):
		return
	if sure:
		_sure.rpc_id(to, what, args)
	else:
		_quick.rpc_id(to, what, args)


@rpc("any_peer", "call_remote", "reliable", 1)
func _sure(what: String, args: Array) -> void:
	got.emit(multiplayer.get_remote_sender_id(), what, args)


@rpc("any_peer", "call_remote", "unreliable", 2)
func _quick(what: String, args: Array) -> void:
	got.emit(multiplayer.get_remote_sender_id(), what, args)
