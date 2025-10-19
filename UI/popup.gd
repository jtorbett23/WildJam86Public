class_name MyPopUp extends Control

@onready var label : Label = $ColorRect/Label
@onready var but : Button = $ColorRect/Button

func _ready() -> void:
	but.pressed.connect(func(): self.hide())

func popup(message: String):
	self.show()
	label.text = message
