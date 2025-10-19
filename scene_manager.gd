extends Node

var main_scene : Node

var fade_tween: Tween
var fade_time: float = 0.5
@onready var fader: ColorRect = $CanvasLayer/Fader

func _ready() -> void:
	fade_from_black()

func add_scene(scene_path : String):
	var scene_load : PackedScene = load(scene_path)
	var scene_instance = scene_load.instantiate()
	main_scene.add_child(scene_instance)

func transistion(callback: Callable = Callable()):

	fade_to_black(func(): 
		callback.call()
		fade_from_black()
		)

func fade_from_black(callback: Callable = Callable()):
	if fade_tween:
		fade_tween.kill()
	fade_tween = create_tween()

	if callback:
		fade_tween.finished.connect(callback)
	fade_tween.finished.connect(
		func():
			fader.hide()
	)
	fade_tween.tween_property(fader, "color", Color(0,0,0,0), fade_time)
	

func fade_to_black(callback: Callable = Callable()):
	fader.show()
	if fade_tween:
		fade_tween.kill()
	fade_tween = create_tween()
	if callback:
		fade_tween.finished.connect(callback)
	fade_tween.tween_property(fader, "color", Color(0,0,0,1), fade_time)
