extends StaticBody3D

var max_health = 10.0
var health = max_health


func take_enemy_damage():
	if health == 0:
		return
		
	#hurt animation here
	health -= 1
		
	if health == 0:
			get_tree().reload_current_scene.call_deferred()
