extends CharacterBody3D

@onready var game = get_node("/root/Game")
@export var starting_coins = 50
@export var tower_cost = 5
@export var melee_dmg = 1.0
@export var airdash_speed = 20
var coins = starting_coins
var interacting: Node3D
var paused = false
var placingTurret = null
var can_airdash = false
var airdashing = false
var airdash_vector = transform.basis * Vector3(0, 0, -airdash_speed)
var airdash_direction = transform.basis

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _unhandled_input(event):
	if event is InputEventMouseMotion and !paused:
		rotation_degrees.y -= event.relative.x * 0.5
		%Camera3D.rotation_degrees.x -= event.relative.y * 0.2
		%Camera3D.rotation_degrees.x = clamp(
			%Camera3D.rotation_degrees.x, -80.0, 80.0
		)
	elif event.is_action_pressed("ui_cancel"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or Input.mouse_mode == Input.MOUSE_MODE_CONFINED:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		elif paused:
			Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED)
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _physics_process(delta):
	game.update_coins(coins)
	if is_on_floor():
		airdashing = false
		
	const SPEED = 11.0
	
	#if is_on_floor(): #for disabling aerial movement for jump commitment
	var input_direction_2D = Input.get_vector(
		"move_left", "move_right", "move_forward", "move_back"
	)
	if paused:
		input_direction_2D = Vector2(0,0)
	var input_direction_3D = Vector3(
		input_direction_2D.x, 0.0, input_direction_2D.y
	)
	var direction = transform.basis * input_direction_3D
	#for jump commitment, indent above

	velocity.x = direction.x * SPEED
	velocity.z = direction.z * SPEED
	
	velocity.y -= 20.0 * delta
	
	if !paused:
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = 10.0
			can_airdash = true
		elif Input.is_action_just_released("jump") and velocity.y > 0.0 and !airdashing:
			velocity.y -= 3.0
		if Input.is_action_just_pressed("jump") and !is_on_floor() and can_airdash:
			airdash()
			can_airdash = false
			airdashing = true
			%airdashTimer.start()
		if airdashing:
			airdash_vector = airdash_direction * Vector3(0, 0, -airdash_speed * (%airdashTimer.time_left/%airdashTimer.wait_time))
			velocity.x = airdash_vector.x 
			velocity.z = airdash_vector.z 

	
	move_and_slide()
	
	if !paused:
		if Input.is_action_just_pressed("shoot") and %BulletTimer.is_stopped() and placingTurret == null:
			%stick_model.hit(melee_dmg)
			%BulletTimer.start()
		if Input.is_action_just_pressed("place_turret") or (Input.is_action_just_pressed("shoot") and placingTurret != null):
			if placingTurret == null:
				place_turret()
				if interacting != null and interacting.has_method("disable_outline"):
					interacting.disable_outline()
				interacting = placingTurret
			else:
				set_turret(placingTurret)
				%stick_model.swing()
		if Input.is_action_just_pressed("cancel"):
			if placingTurret != null:
				cancel_turret(placingTurret)
			if interacting != null and interacting.has_method("cancel"):
				interacting.cancel()
				print(interacting)
				print("^ cancel from player")
		if Input.is_action_just_pressed("Interact") and interacting != null:
			interact(interacting)
	else:
		if Input.is_action_just_pressed("cancel"):
			if placingTurret != null:
				cancel_turret(placingTurret)
			if interacting != null and interacting.has_method("cancel"):
				interacting.cancel()
				print(interacting)
				print("^ cancel from player")
			elif interacting == null:
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
				paused = false
			print(interacting)


#input functions
#func shoot_bullet():
	#const BULLET_3D = preload("uid://elhildpxvgrg")
	#var new_bullet = BULLET_3D.instantiate()
	#%Marker3D.add_child(new_bullet)
	#new_bullet.global_transform = %Marker3D.global_transform
	#%BulletTimer.start()
	#%AudioStreamPlayer.play()

func place_turret():
	const turret = preload("res://Towers/tower.tscn")
	if placingTurret == null:
		if coins >= tower_cost:
			var new_turret = turret.instantiate()
			new_turret.cost = tower_cost
			%TurretSpawnPoint.add_child(new_turret)
			new_turret.global_transform = %TurretSpawnPoint.global_transform
			placingTurret = new_turret
			if new_turret.has_method("change_color"):
				new_turret.disable_outline()
				new_turret.change_color(0.78,0.78,0.78,0.4)
		else:
			%deny.play()

func set_turret(turret):
	if coins >= tower_cost: #one last check just in case
		#conditions for if turret can spawn (probably add an area to groundtower for collision and another for distance from other turrets and change its color to red and transparent if it is invalid)
		if turret.has_method("activate"):
			turret.activate()
			coins -= tower_cost
		turret.reparent(game, true)
		if placingTurret:
			placingTurret = null
	elif placingTurret:
		cancel_turret(placingTurret)

func cancel_turret(turret):
	turret.queue_free()


func airdash():
	airdash_vector = transform.basis * Vector3(0, 0, -airdash_speed)
	airdash_direction = transform.basis
	velocity.x += airdash_vector.x 
	velocity.z += airdash_vector.z 
	%airdash.volume_db = randf() * 4 - 25
	%airdash.pitch_scale = randf() * 0.5 - 0.25 + 1
	%airdash.play()


func grab_coin():
	coins+=1
	%collect_sound.volume_db = randf() * 4 - 20
	%collect_sound.play()

func get_coins():
	return coins

func pause():
	paused = true
	%Reticle.visible = false

func unpause():
	paused = false
	%Reticle.visible = true


#interacting with objects
func _on_interactiondetection_body_entered(body: Node3D) -> void:
	if body.has_method("enable_outline") and placingTurret == null:
		if interacting != null:
			interacting.disable_outline()
		body.enable_outline()
		interacting = body
func _on_interactiondetection_body_exited(body: Node3D) -> void:
	if body.has_method("disable_outline") and body == interacting:
		body.disable_outline()
		interacting = null
func interact(body: Node3D):
	if body.has_method("interact"):
		body.interact(self)


func _on_absorption_radius_body_entered(body: Node3D) -> void:
	if body.has_method("absorb"):
		body.absorb(self)
