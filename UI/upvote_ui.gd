extends Node3D

@onready var area : Area3D = $Sprite3D/ButtonArea
@onready var upvote_text: Label = $Sprite3D/SubViewport/Control/HBoxContainer/VBoxContainer/Upvotes
@onready var upvote_button: Button = $Sprite3D/SubViewport/Control/HBoxContainer/VBoxContainer/Button

var is_clickable: bool = false

var has_upvoted: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var player: Player = get_parent()
	if(not multiplayer.is_server()):
		EventManager.player_created.connect(func():
			get_upvotes.rpc_id(1, player.username, MultiplayerManager.local_player.username)
			if(player.username == MultiplayerManager.local_player.username):
				has_upvoted = true
				upvote_button.hide())
		area.mouse_entered.connect(func(): is_clickable = true)
		area.mouse_exited.connect(func(): is_clickable = false)
		
@rpc("any_peer")
func set_upvotes(upvote_count: int):
	upvote_text.text = "Upvotes: %s" % str(upvote_count)

@rpc("any_peer")
func disable_upvotes():
	has_upvoted = true
	upvote_button.disabled = true
	upvote_button.text = "Upvoted"

@rpc("any_peer")
func get_upvotes(player_username: String, local_player_username: String):
	set_upvotes.rpc_id(multiplayer.get_remote_sender_id(), MultiplayerManager.player_logins[player_username]["upvotes"].size())
	if(MultiplayerManager.player_logins[player_username]["upvotes"].has(local_player_username)):
		disable_upvotes.rpc_id(multiplayer.get_remote_sender_id())

@rpc("any_peer")
func send_upvote(player_username: String, local_player_username: String):
	if(not MultiplayerManager.player_logins[player_username]["upvotes"].has(local_player_username)):
		MultiplayerManager.player_logins[player_username]["upvotes"].append(local_player_username)
		set_upvotes.rpc(MultiplayerManager.player_logins[player_username]["upvotes"].size())
		EventManager.new_upvote.emit()
	
func _process(_delta: float) -> void:
	if(Input.is_action_just_pressed("mouse_left") and is_clickable and not has_upvoted):
		has_upvoted = true
		upvote_button.disabled = true
		upvote_button.text = "Upvoted"
		var player: Player = get_parent()
		send_upvote.rpc_id(1, player.username, MultiplayerManager.local_player.username)
		
