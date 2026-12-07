extends StaticBody3D

var max_health = 10.0
var health = max_health
@onready var model: Node3D = %main_tower
@onready var game = get_node("/root/Game")
@onready var main_tower_menu: Control = %main_tower_menu

func _ready():
	disable_outline()
	main_tower_menu.hide()

func take_enemy_damage():
	%AudioStreamPlayer3D.play()
	if health == 0:
		return
		
	#hurt animation here
	health -= 1
		
	if health == 0:
			get_tree().reload_current_scene.call_deferred()

func enable_outline():
	for mesh in model.get_children():
		for outline_mesh in mesh.get_children():
			outline_mesh.visible = true

func disable_outline():
	for mesh in model.get_children():
		for outline_mesh in mesh.get_children():
			outline_mesh.visible = false

func interact(body):
	if body.has_method("pause"):
		body.pause()
	main_tower_menu.show()
	Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED)
	

func cancel():
	%main_tower_menu.cancel()

#func _on_mouse_entered() -> void:
	#enable_outline()
	#print("entered")
#
#
#func _on_mouse_exited() -> void:
	#disable_outline()
	#print("exit")
