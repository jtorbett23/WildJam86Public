class_name InputSync extends MultiplayerSynchronizer

@export var input_dir: Vector2
var is_chatting: bool = false
var in_menu: bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if(get_multiplayer_authority() != multiplayer.get_unique_id()):
		set_physics_process(false)
	input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	EventManager.in_menu.connect(func(value): in_menu = value)

func _physics_process(_delta: float) -> void:
	if(not is_chatting and not in_menu):
		input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	else:
		input_dir = Vector2.ZERO
