extends Node3D

var float_tween : Tween

@export var message: String

var can_click: bool = false
var label : Label3D

func _ready() -> void:
	float_tween = create_tween().set_loops()
	float_tween.set_trans(Tween.TRANS_SINE)
	float_tween.tween_property(self, "position:y", 0.1, 2.5)
	float_tween.tween_property(self, "position:y", 0, 2.5)
	var meshes : Array = get_children()
	for i in range(0, meshes.size()):
		if(meshes[i] is MeshInstance3D):
			var surface_count: int = meshes[i].get_surface_override_material_count()
			for j in range(0, surface_count):
				meshes[i].mesh.surface_get_material(j).diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
				meshes[i].mesh.surface_get_material(j).disable_receive_shadows = true
			
	set_process(false)
	if(message != ""):
		set_process(true)
		get_node("Label3D").text = message
		$Area3D.mouse_entered.connect(func(): can_click = true)
		$Area3D.mouse_exited.connect(func(): can_click = false)
		$Timer.timeout.connect(func(): $Label3D.hide())

func _process(delta: float) -> void:
	if(Input.is_action_just_pressed("mouse_left") and can_click):
		$Label3D.show()
		$Timer.start()
