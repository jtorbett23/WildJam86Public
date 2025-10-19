class_name UIMask extends Node3D

@export var rotation_speed : float = TAU 
var theta : float
var float_tween : Tween

func _ready() -> void:
	float_tween = create_tween().set_loops()
	float_tween.set_trans(Tween.TRANS_SINE)
	float_tween.tween_property(self, "position:y", 0.1, 2.5)
	float_tween.tween_property(self, "position:y", 0, 2.5)
	$Ghost.mesh.surface_get_material(0).diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	$Mask.mesh.surface_get_material(0).diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	$Mask.mesh.surface_get_material(1).diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	
func _process(delta: float) -> void:
	var input_dir: float = Input.get_axis("move_left", "move_right")
	if input_dir:
		rotation.y += clamp(rotation_speed * delta, 0, 2* PI) * input_dir
