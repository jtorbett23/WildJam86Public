extends Control

var login_scene : String = "res://UI/login.tscn"

@onready var toggle_but: TextureButton = $Toggle
@onready var settings: Control = $Settings
@onready var logout_but : Button = $Settings/HBoxContainer/VBoxContainer/Logout/Button

func _ready() -> void:
	toggle_but.pressed.connect(toggle)
	EventManager.player_created.connect(func(): 
		self.show()
		settings.hide()
		)
	if(get_parent().name != "UI"):
		logout_but.hide()
	else:
		logout_but.pressed.connect(logout)

func toggle():
	settings.visible = !settings.visible
	if(get_parent().name == "UI"):
		EventManager.in_menu.emit(settings.visible)

func logout():
		SceneManager.transistion(
			func():
				EventManager.logout.emit()
				SceneManager.add_scene(login_scene)
				multiplayer.multiplayer_peer.disconnect_peer(1)
		)
