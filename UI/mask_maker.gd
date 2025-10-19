extends Control

@onready var join_button : Button = %JoinButton
@onready var drawer: Drawer = %Drawer	
var level_scene : String = "res://level.tscn"

func _ready() -> void:
	join_button.pressed.connect(join_as_player)
	
func join_as_player():
	SceneManager.transistion(
		func():
			MultiplayerManager.submit_mask_data.rpc_id(1, drawer.viewport_img.data, drawer.mask_colour)
			MultiplayerManager.setup_local_player.rpc_id(1)
			self.queue_free()
	)
