extends Control

@onready var username_input : LineEdit = $VBoxContainer/Username/LineEdit
@onready var password_input : LineEdit = $VBoxContainer/Password/LineEdit
@onready var login_but : Button = $VBoxContainer/HBoxContainer/Login
@onready var register_but : Button = $VBoxContainer/HBoxContainer/Register
@onready var mode_but : OptionButton = $VBoxContainer/Toggle/OptionButton
@onready var popup: MyPopUp = $PopUp
@onready var title : Label = $VBoxContainer/Title
var mask_create_scene : String = "res://UI/mask_maker.tscn"
var level_scene : String = "res://level.tscn"
var mode : String = "Login"

func _ready() -> void:
	mode_but.add_item("Login")
	mode_but.add_item("Register", 0)
	mode_but.item_selected.connect(mode_changed)
	login_but.pressed.connect(check_login)
	register_but.pressed.connect(check_login)
	multiplayer.connected_to_server.connect(execute_auth)

func mode_changed(index: int):
	var value : String = mode_but.get_item_text(index)
	get_node("VBoxContainer/HBoxContainer/%s" % mode).hide()
	mode = value
	title.text = mode
	get_node("VBoxContainer/HBoxContainer/%s" % mode).show()

func check_login():
	if(username_input.text == "" or password_input.text == ""):
		popup.popup("Username or Password is empty")
	else:
		MultiplayerManager.connect_to_server()

func execute_auth():
	if(mode == "Login"):
		attempt_login.rpc_id(1, username_input.text, password_input.text)
	elif(mode == "Register"):
		attempt_register.rpc_id(1, username_input.text, password_input.text)

# LOGIN
@rpc("any_peer")
func attempt_login(username: String, password: String):
	var sender_id : int = multiplayer.get_remote_sender_id()
	var login_result : Dictionary = MultiplayerManager.login(username, password, sender_id)
	login_response.rpc_id(sender_id, login_result)

@rpc("any_peer")
func login_response(response : Dictionary):
	if(response.has("error")):
		popup.popup(response["error"])
	else:
		SceneManager.transistion(
			func():
				MultiplayerManager.setup_local_player.rpc_id(1)
				self.queue_free()
		)


# REGISTER
@rpc("any_peer")
func attempt_register(username: String, password: String):
	var sender_id : int = multiplayer.get_remote_sender_id()
	var register_result : Dictionary = MultiplayerManager.register(username, password, sender_id)
	register_response.rpc_id(sender_id, register_result)

@rpc("any_peer")
func register_response(response : Dictionary):
	if(response.has("error")):
		popup.popup(response["error"])
	else:
		SceneManager.transistion(
			func():
				SceneManager.add_scene(mask_create_scene)
				self.queue_free()
		)
