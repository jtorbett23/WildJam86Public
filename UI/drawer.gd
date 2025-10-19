class_name Drawer extends ColorRect

@onready var texture_viewport : SubViewport = $".."

@onready var mask : MeshInstance3D = %Mask

@onready var clear_but : Button = %ClearButton
@onready var base_colour_but: Button = %BaseColourButton
@onready var base_colour_picker: ColorPicker = %BaseColourPicker
@onready var draw_colour_but: Button = %DrawColourButton
@onready var draw_colour_picker: ColorPicker = %DrawColourPicker
@onready var draw_colour_preview : ColorRect = %DrawColourPreview
@onready var base_colour_preview : ColorRect = %BaseColourPreview

@onready var guide: TextureRect = $"../Guide"

var can_draw : bool = false
var trigger_update_mask: bool = false

var draw_points : Dictionary[Vector2, Color] = {}

var viewport_tex : ViewportTexture

var viewport_img : Image

var mask_colour: Color = Color("#F2F0EF")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	mouse_entered.connect(func(): can_draw = true)
	mouse_exited.connect(func(): can_draw = false)
	clear_but.pressed.connect(func(): 
		draw_points = {}
		queue_redraw()
		await RenderingServer.frame_post_draw
		update_mask_front()
		)
	base_colour_but.pressed.connect(func(): 
		draw_colour_picker.visible = false
		base_colour_picker.visible = !base_colour_picker.visible
		)
	draw_colour_but.pressed.connect(func():
		base_colour_picker.visible = false
		draw_colour_picker.visible = !draw_colour_picker.visible
		)
	base_colour_picker.color_changed.connect(func(new_colour: Color):
		self.color = new_colour
		self.mask_colour = new_colour
		base_colour_preview.color = new_colour
		update_mask_base(new_colour)
		update_mask_front()
		)
	draw_colour_picker.color_changed.connect(func(new_colour: Color):
		draw_colour_preview.color = new_colour
		)
	draw_points = {}
	queue_redraw()
	var curr_mask_mat: StandardMaterial3D = mask.mesh.surface_get_material(0)
	curr_mask_mat.albedo_texture = null
	guide.hide()
	await RenderingServer.frame_post_draw
	viewport_tex = texture_viewport.get_texture()
	viewport_img = viewport_tex.get_image()
	viewport_img.resize(64,64)
	guide.show()

func update_mask_base(new_colour: Color):
	var curr_mask_mat_back: StandardMaterial3D = mask.mesh.surface_get_material(1)
	curr_mask_mat_back.albedo_color = new_colour

func update_mask_front():
	guide.hide()
	#await RenderingServer.frame_post_draw
	var curr_mask_mat: StandardMaterial3D = mask.mesh.surface_get_material(0)
	viewport_img = viewport_tex.get_image()
	viewport_img.resize(64,64)
	var resized_tex : ImageTexture = ImageTexture.create_from_image(viewport_img)
	curr_mask_mat.albedo_texture = resized_tex
	mask.mesh.surface_set_material(0, curr_mask_mat)
	guide.show()

func _draw() -> void:
	if(draw_points.size() > 0):
		for key in draw_points.keys():	
			draw_circle(key, 5, draw_points[key])

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if(can_draw and Input.is_action_pressed("mouse_left")):
		var mouse_pos : Vector2 = get_local_mouse_position()
		if(!draw_points.has(mouse_pos)):
			draw_points[mouse_pos] = draw_colour_picker.color
			queue_redraw()
			await RenderingServer.frame_post_draw
			update_mask_front()
