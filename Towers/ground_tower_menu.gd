extends Control
@onready var game = get_node("/root/Game")
@onready var player = get_node("/root/Game/Player")


#func _on_start_round_pressed() -> void:
	#game.start_round()
	#Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	#player.unpause()
	#self.hide()
#
#
#func _on_cancel_pressed() -> void:
	#player.unpause()
	#Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	#self.hide()


func _on_cancel_pressed() -> void:
	player.unpause()
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	self.hide()
