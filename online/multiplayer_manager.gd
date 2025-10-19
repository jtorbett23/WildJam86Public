extends Node

const SERVER_PORT = 6069
const SERVER_ADDR = ""#SERVER ADDRESS

var player_spawner : Node3D
var player_spawn : Node3D
var local_player : Player 
var player_logins : Dictionary[String, Dictionary] = {}
var online_players: Dictionary[int, String] = {}
var player := preload("res://player.tscn")

func _ready() -> void:
	multiplayer.allow_object_decoding = true

func create_server():
	print("Creating server...")
	var server: WebSocketMultiplayerPeer = WebSocketMultiplayerPeer.new()
	server.create_server(SERVER_PORT)
	multiplayer.multiplayer_peer = server
	multiplayer.peer_connected.connect(func(id): print("Player %s joining..." % id))
	multiplayer.peer_disconnected.connect(remove_player_from_game)

func connect_to_server():
	print("Connecting to server...")
	var client: WebSocketMultiplayerPeer = WebSocketMultiplayerPeer.new()
	client.create_client(SERVER_ADDR)
	multiplayer.multiplayer_peer = client

func register(username: String, password: String, sender_id: int):
	if(player_logins.has(username)):
		return {"error": "Username is in use"}
	
	player_logins[username] = {"first_id": sender_id,
		"upvotes": [],
		"password": password,
		"is_online": true,
		"mask_base": Color.WHITE,
		"mask_front": {}
		}
	online_players[sender_id] = username
	return {}

func login(username: String, password:String, sender_id: int) -> Dictionary:
	if(!player_logins.has(username) or player_logins[username]["password"] != password):
		return {"error": "Incorrect login details"}
	
	if(player_logins[username]["is_online"]):
		return {"error": "User is already logged in"}
	
	online_players[sender_id] = username
	return {}

@rpc("any_peer")
func submit_mask_data(image_data: Dictionary, mask_colour: Color):
	var sender_id : int = multiplayer.get_remote_sender_id()
	var username : String = online_players[sender_id]
	player_logins[username]["mask_base"] = mask_colour
	player_logins[username]["mask_front"] = image_data

@rpc("any_peer")
func setup_local_player():
	var sender_id : int = multiplayer.get_remote_sender_id()
	var username : String = online_players[sender_id]
	var player_data : Dictionary = player_logins[username]
	if(player_spawner.has_node(str(player_data["first_id"]))):
		assign_existing_player(sender_id, username)
	else:
		add_player_to_game()
		
func add_player_to_game():
	var sender_id : int = multiplayer.get_remote_sender_id()
	var username : String = online_players[sender_id]
	var player_data : Dictionary = player_logins[username]
	var new_player : Player = player.instantiate()
	new_player.image_data_tex = player_logins[username]["mask_front"]
	new_player.username = username
	new_player.mask_colour = player_logins[username]["mask_base"]
	new_player.name = str(sender_id)
	new_player.player_id = sender_id
	new_player.position = player_spawn.position
	player_spawner.add_child(new_player, true)
	on_player_created.rpc_id(sender_id)

@rpc("any_peer")
func on_player_created():
	EventManager.player_created.emit()

func assign_existing_player(sender_id: int, username: String):
	var first_id : int = player_logins[username]["first_id"]
	var existing_player: Player = player_spawner.get_node(str(first_id))
	existing_player.is_npc = false
	existing_player.player_id = sender_id
	existing_player.assign.rpc_id(sender_id)

func remove_player_from_game(id:int):
	print("Player %s leaving..." % id)
	if(not online_players.has(id)):
		return
	var username : String = online_players[id]
	player_logins[username]["is_online"] = false
	var first_id : int = player_logins[username]["first_id"]
	# Update login data
	online_players.erase(id)
	if(player_logins[username]["mask_front"] == {}):
		player_logins.erase(username)
	#set player to npc
	if(player_spawner.has_node(str(first_id))):
		var player_leaving: Player = player_spawner.get_node(str(first_id))
		player_leaving.make_npc()


#player_logins[username] = {"first_id": sender_id,
		#"upvotes": [],
		#"is_online": true,
		#"mask_base": Color.WHITE,
		#"mask_front": {}
		#}
func sort_by_upvote(a, b):
	if a["upvote_count"] > b["upvote_count"]:
		return true
	return false

func get_top_upvotes():
	var upvotes_with_usernames : Array[Dictionary] = []
	for key in player_logins.keys():
		var upvotes: int = player_logins[key]["upvotes"].size()
		upvotes_with_usernames.append({"username": key, "upvote_count": upvotes})
	
	upvotes_with_usernames.sort_custom(sort_by_upvote)
	
	var top_3_users : Array = upvotes_with_usernames.slice(0,3)
	var top_3_image_data : Array[Dictionary] = []
	for users in top_3_users:
		top_3_image_data.append(player_logins[users["username"]]["mask_front"])
	
	return top_3_image_data
	
