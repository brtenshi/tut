extends RigidBody3D

signal died

@export var max_health = 2.0
var health = max_health
@export var speed = 6.0
@onready var enemy_model: Node3D = %enemy_model
@onready var target = get_node("/root/Game/main_tower")
var dead = false

func _physics_process(_delta):
	var direction = global_position.direction_to(target.global_position)
	#direction.y = 0.0
	linear_velocity = direction * speed
	enemy_model.rotation.y = Vector3.FORWARD.signed_angle_to(direction, Vector3.UP)
	#self.rotation.y = Vector3.FORWARD.signed_angle_to(direction, Vector3.UP)  

func _process(_delta):
		if dead and (%Timer.time_left <= (2 * %Timer.wait_time/3)):
			%HealthBar.disable()
			print("work")
		
#func _integrate_forces(delta):
	#var direction = global_position.direction_to(target.global_position)
	#direction.y = 0.0
	#linear_velocity = direction * speed

func get_dead():
	return dead

func take_damage(body):
	if health == 0:
		return
	enemy_model.hurt()
	health -= 1
	if health == 0:
		set_physics_process(false)
		gravity_scale = 1.0
		var direction = -1.0 * global_position.direction_to(body.global_position)
		var random_upward_force = Vector3.UP * randf_range(1.0, 5.0)
		apply_central_impulse(direction * 10 + random_upward_force)
		%Timer.start()
		lock_rotation = false
		spawn_coin()
		dead = true
#		set_collision_layer_value(2, false) #different implementation of dead if I want other things to not collide with it

func spawn_coin():
	const coin = preload("res://Currency/coin.tscn")
	var new_coin = coin.instantiate()
	var game = get_tree().get_first_node_in_group("Game")
	game.add_child(new_coin)
	new_coin.global_transform = self.global_transform
	new_coin.global_position.y += 0.2
	new_coin.linear_velocity.y = 5
	new_coin.linear_velocity.x = 10*randf()-5
	new_coin.linear_velocity.z = 10*randf()-5

func _on_timer_timeout():
	queue_free()
	died.emit()

func _on_body_entered(body: Node) -> void:
	if body.has_method("take_enemy_damage") and !dead:
		body.take_enemy_damage()
		queue_free()
