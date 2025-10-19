extends Node3D

func _ready() -> void:
	EventManager.logout.connect(func(): 
		self.hide()
		$UI.hide())
	EventManager.player_created.connect(func(): 
		self.show()
		$UI.show())
