extends HSlider

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	value_changed.connect(on_value_changed)
	value = Player.mouse_sense

func on_value_changed(value:float):
	Player.mouse_sense = value
