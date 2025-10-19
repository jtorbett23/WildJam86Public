extends Node

var login_scene : String = "res://UI/login.tscn"
var level_scene : String = "res://level.tscn"

func _ready() -> void:
	SceneManager.main_scene = self
	var args = Array(OS.get_cmdline_args())
	# If server
	if args.has("-s"):
		MultiplayerManager.create_server()
		SceneManager.add_scene(login_scene)
		SceneManager.add_scene(level_scene)
		MultiplayerManager.player_spawner = get_node("Level").get_node("Players")
		MultiplayerManager.player_spawn = get_node("Level").get_node("Spawn")
	# If client
	else:
		multiplayer.server_disconnected.connect(on_client_disconnected_from_server)
		SceneManager.add_scene(login_scene)
		SceneManager.add_scene(level_scene)
		get_node("Level").hide()
		get_node("Level").get_node("UI").hide()
	
func on_client_disconnected_from_server():
	if(not has_node("Login")):
		SceneManager.add_scene(login_scene)
	if(has_node("MaskMaker")):
		get_node("MaskMaker").queue_free()
	if(has_node("Level")):
		get_node("Level").hide()
		get_node("Level").get_node("UI").hide()
