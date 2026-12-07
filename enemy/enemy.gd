extends RigidBody3D

signal died
@export var max_health = 3.0
var health = max_health
@export var speed = 6.0
@export var blue_speed = 10.0
@export var blue_health = 2.0
@export var orange_health = 5.0
@export var orange_speed = 6.0
@onready var enemy_model: Node3D = %enemy_model
@onready var target = get_node("/root/Game/main_tower")
var dead = false
var color = Color(0.35,0.9,0.17,1.0)
@export var type = 0

func _ready():
	update_status(type)

func _physics_process(_delta):
	var direction = global_position.direction_to(target.global_position)
	#direction.y = 0.0
	linear_velocity = direction * speed
	enemy_model.rotation.y = Vector3.FORWARD.signed_angle_to(direction, Vector3.UP)
	#self.rotation.y = Vector3.FORWARD.signed_angle_to(direction, Vector3.UP)  
	#if !is_on_floor():
		#linear_velocity.y -= 10

func _process(_delta):
		if dead and (%Timer.time_left <= (2 * %Timer.wait_time/3)):
			%HealthBar.disable()
		
#func _integrate_forces(delta):
	#var direction = global_position.direction_to(target.global_position)
	#direction.y = 0.0
	#linear_velocity = direction * speed

func get_dead():
	return dead

func take_damage(body, damage):
	if health <= 0:
		return
	enemy_model.hurt(color)
	health -= damage
	if health <= 0: #death
		dead = true
		set_physics_process(false)
		gravity_scale = 1.0
		var direction = -1.0 * global_position.direction_to(body.global_position)
		var random_upward_force = Vector3.UP * randf_range(1.0, 5.0)
		apply_central_impulse(direction * randi_range(7, 25) + random_upward_force)
		%Timer.start()
		lock_rotation = false
		spawn_coin()
		if randf() * 2 <= 1.0:
			%death_1.volume_db = randf() * 4 - 20
			%death_1.play()
		else:
			%death_3.volume_db = randf() * 4 - 20
			%death_3.play()
#		set_collision_layer_value(2, false) #different implementation of dead if I want other things to not collide with it

func update_status(new_type):
	type = new_type
	if type == 0: #standard
		color = Color(0.35,0.9,0.17,1.0)
		enemy_model.change_color(0.35,0.9,0.17,1.0) #green
		health = max_health
	elif type == 1: #speedy
		color = Color(0.35,0.9,0.9,1.0)
		enemy_model.change_color(0.35,0.9,0.9,1.0) #cyan
		max_health = 2.0
		speed = blue_speed
		health = max_health
	elif type == 2: #beefy
		color = Color(1.0,0.55,0.2,1.0)
		enemy_model.change_color(1.0,0.55,0.2,1.0) #orange
		max_health = orange_health
		speed = orange_speed
		health = max_health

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

func change_color(r,g,b,a):
	enemy_model.change_color(r,g,b,a)
