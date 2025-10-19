extends Node3D

@onready var mask_1 : MeshInstance3D = $Masks/Mask1/Mask
@onready var mask_2 : MeshInstance3D = $Masks/Mask2/Mask
@onready var mask_3 : MeshInstance3D = $Masks/Mask3/Mask

var float_tween : Tween

func _ready() -> void:
	EventManager.player_created.connect(setup_masks)
	float_tween = create_tween().set_loops()
	float_tween.set_trans(Tween.TRANS_SINE)
	float_tween.tween_property($Masks, "position:y", 0.1, 2.5)
	float_tween.tween_property($Masks, "position:y", 0, 2.5)
	if(multiplayer.is_server()):
		EventManager.new_upvote.connect(get_mask_data)

func setup_masks():
	get_mask_data.rpc_id(1)
	
@rpc("any_peer")
func get_mask_data():
	var top_3_masks : Array[Dictionary] = MultiplayerManager.get_top_upvotes()
	set_mask_data.rpc(top_3_masks)
	
@rpc("any_peer")
func set_mask_data(top_3_masks : Array[Dictionary]):
	if(top_3_masks.size() > 0):
		update_mask_texture(top_3_masks[0], mask_1)
	if(top_3_masks.size() > 1):
		update_mask_texture(top_3_masks[1], mask_2)
	if(top_3_masks.size() > 2):
		update_mask_texture(top_3_masks[2], mask_3)

func update_mask_texture(image_data_tex: Dictionary, mask: MeshInstance3D):
	var image: Image = Image.new()
	image.data = image_data_tex
	var mask_tex = ImageTexture.create_from_image(image)
	var new_mask_mesh : ArrayMesh = mask.mesh.duplicate(true)
	var mask_mat_front: StandardMaterial3D = new_mask_mesh.surface_get_material(0)
	mask_mat_front.albedo_texture = mask_tex
	new_mask_mesh.surface_set_material(0, mask_mat_front)
	mask.mesh = new_mask_mesh
