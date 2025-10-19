extends Control

@onready var text_input : LineEdit = $LineEdit

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	EventManager.logout.connect(on_logout)
	EventManager.player_created.connect(on_player_created)
	text_input.focus_entered.connect(on_text_input_focused)
	text_input.focus_exited.connect(on_text_input_unfocused)

func on_player_created():
	self.show()

func on_logout():
	text_input.text = ""
	self.hide()

func on_text_input_focused():
	MultiplayerManager.local_player.set_is_chatting(true)

func on_text_input_unfocused():
	MultiplayerManager.local_player.set_is_chatting(false)

func _process(_delta: float) -> void:
	if(Input.is_action_just_pressed("send_chat")):
		MultiplayerManager.local_player.set_chat(text_input.text)
		text_input.text = ""
		text_input.release_focus()
