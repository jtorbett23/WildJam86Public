class_name Player extends CharacterBody3D

@export_group("Camera")
static var mouse_sense : float = 0.1
var camera_speed : float = 0.025
@onready var camera : Camera3D = $TwistPivot/PitchPivot/Camera3D
var camera_input_direction : Vector2 = Vector2.ZERO
var twist_input: float = 0.0
var pitch_input: float = 0.0
@onready var twist_pivot : Node3D = $TwistPivot
@onready var pitch_pivot : Node3D = $TwistPivot/PitchPivot

const SPEED = 5.0

@export var is_npc: bool = false
@export var rotation_speed : float = TAU * 2
var theta : float

@onready var mask : MeshInstance3D = $"Ghost/Mask"

@onready var model: Node3D = $Ghost

@export var username: String 

@export var upvotes: Array[String] = []

@export var player_id : int:
	set(id):
		player_id = id
		%InputSynchronizer.set_multiplayer_authority(id)

@export var image_data_tex : Dictionary
@export var mask_colour: Color
@onready var chat: Label3D = $Chat
@onready var chat_fade_timer: Timer = $ChatTimer
@onready var npc_move_timer: Timer = $NPCMoveTimer

var navigation_map : RID

var can_click: bool = false


func _ready() -> void:
	$Ghost/Ghost.mesh.surface_get_material(0).diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	$Ghost/Mask.mesh.surface_get_material(0).diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	$Ghost/Mask.mesh.surface_get_material(1).diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	EventManager.logout.connect(on_logout)
	if(NavigationServer3D.get_maps().size() > 0):
		navigation_map = NavigationServer3D.get_maps()[0]
	chat_fade_timer.timeout.connect(func(): chat.text = "")
	var float_tween = create_tween().set_loops()
	float_tween.set_trans(Tween.TRANS_SINE)
	float_tween.tween_property(model, "position:y", 0.1, 2.5)
	float_tween.tween_property(model, "position:y", 0, 2.5)
	if(not multiplayer.is_server()):
		var image: Image = Image.new()
		image.data = image_data_tex
		var mask_tex = ImageTexture.create_from_image(image)
		#var curr_mask_mat: StandardMaterial3D = mask.mesh.surface_get_material(0)
		var new_mask_mesh : ArrayMesh = mask.mesh.duplicate(true)
		var mask_mat_front: StandardMaterial3D = new_mask_mesh.surface_get_material(0)
		mask_mat_front.albedo_texture = mask_tex
		new_mask_mesh.surface_set_material(0, mask_mat_front)
		var mask_mat_back: StandardMaterial3D = new_mask_mesh.surface_get_material(1)
		mask_mat_back.albedo_color = mask_colour
		new_mask_mesh.surface_set_material(1, mask_mat_back)
		mask.mesh = new_mask_mesh
		if(player_id == multiplayer.get_unique_id()):
			camera.make_current()
		else:
			camera.hide()
	npc_move_timer.timeout.connect(set_new_npc_target)
	
	if(player_id == multiplayer.get_unique_id()):
		MultiplayerManager.local_player = self
		#Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		
	self.mouse_entered.connect(func(): can_click = true)
	self.mouse_exited.connect(func(): can_click = false)

@rpc("any_peer")
func assign():
	camera.make_current()
	%InputSynchronizer.set_physics_process(true)
	MultiplayerManager.local_player = self
	#Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	EventManager.player_created.emit()

var target: Vector3 

func make_npc():
	target = self.position
	is_npc = true

func set_new_npc_target():
	target = NavigationServer3D.map_get_random_point(navigation_map,1,false)

func npc_direction() -> Vector2:
	if(floor(self.position.x) == floor(target.x) and floor(self.position.z) == floor(target.z)):
		if(npc_move_timer.is_stopped()):
			npc_move_timer.start()
		return Vector2.ZERO
	var target_direction : Vector3 = self.position.direction_to(target)
	return Vector2(target_direction.x, target_direction.z)

func player_direction() -> Vector2:
	return %InputSynchronizer.input_dir

func _physics_process(delta: float) -> void:
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	if(multiplayer.is_server()):
		var input_dir : Vector2
		if(not is_npc):
			input_dir = player_direction()
			npc_move_timer.start()
		else:
			input_dir = npc_direction()
			
		#var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		var direction : Vector3 = Vector3.ZERO
		if (not is_npc):
			direction = (twist_pivot.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		else:
			direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if direction:
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
			theta = wrapf(atan2(direction.x, direction.z) - model.rotation.y, -PI, PI)
			model.rotation.y += clamp(rotation_speed * delta, 0, abs(theta)) * sign(theta)
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			velocity.z = move_toward(velocity.z, 0, SPEED)
		move_and_slide()

func _process(_delta: float) -> void:
	if(Input.is_action_just_pressed("mouse_left") and can_click):
		$UpvoteUI.visible = !$UpvoteUI.visible
	if(Input.is_action_pressed("camera_left")):
		twist_input = camera_speed
	elif(Input.is_action_pressed("camera_right")):
		twist_input = -camera_speed
	if(Input.is_action_pressed("mouse_right")):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if(multiplayer.get_unique_id() == player_id):
		twist_pivot.rotate_y(twist_input)
		pitch_pivot.rotate_x(pitch_input)
		pitch_pivot.rotation.x = clamp(
			pitch_pivot.rotation.x,
			deg_to_rad(-30),
			deg_to_rad(22)
		)
		twist_input = 0.0
		pitch_input = 0.0

func _unhandled_input(event: InputEvent) -> void:		
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		twist_input = - event.relative.x * mouse_sense / 100
		pitch_input = - event.relative.y * mouse_sense / 100

func on_logout():
	$UpvoteUI.hide()

func set_is_chatting(is_chatting: bool):
	%InputSynchronizer.is_chatting = is_chatting

func set_chat(message: String):
	chat.text = message
	chat_fade_timer.start()
