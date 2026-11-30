extends CharacterBody3D

@onready var game = get_node("/root/Game")
@export var starting_coins = 50
@export var tower_cost = 5
var coins = starting_coins
var interacting: Node3D
var paused = false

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
	const SPEED = 11.0
	
	if is_on_floor():
		var input_direction_2D = Input.get_vector(
			"move_left", "move_right", "move_forward", "move_back"
		)
		if paused:
			input_direction_2D = Vector2(0,0)
		var input_direction_3D = Vector3(
			input_direction_2D.x, 0.0, input_direction_2D.y
		)
		var direction = transform.basis * input_direction_3D
	
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	
	velocity.y -= 20.0 * delta
	
	if !paused:
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = 10.0
		elif Input.is_action_just_released("jump") and velocity.y > 0.0:
			velocity.y -= 3.0
	
	move_and_slide()
	
	if !paused:
		if Input.is_action_pressed("shoot") and %BulletTimer.is_stopped():
			shoot_bullet()
			
		if Input.is_action_just_pressed("place_turret"):
			place_turret()
		
		if Input.is_action_just_pressed("Interact") and interacting != null:
			interact(interacting)

func shoot_bullet():
	const BULLET_3D = preload("uid://elhildpxvgrg")
	var new_bullet = BULLET_3D.instantiate()
	%Marker3D.add_child(new_bullet)
	
	new_bullet.global_transform = %Marker3D.global_transform
	
	%BulletTimer.start()
	%AudioStreamPlayer.play()
	
func place_turret():
	const turret = preload("res://Towers/tower.tscn")
	if coins >= tower_cost:
		var new_turret = turret.instantiate()
		game.add_child(new_turret)
		new_turret.global_transform = %Marker3D.global_transform
		#need to check if turret actually spawned
		coins -= tower_cost
	
func grab_coin():
	coins+=1

func pause():
	paused = true
	%Reticle.visible = false

func unpause():
	paused = false
	%Reticle.visible = true

#interacting with objects
func _on_interactiondetection_body_entered(body: Node3D) -> void:
	if body.has_method("enable_outline"):
		body.enable_outline()
		interacting = body
func _on_interactiondetection_body_exited(body: Node3D) -> void:
	if body.has_method("disable_outline"):
		body.disable_outline()
		interacting = null
func interact(body: Node3D):
	if body.has_method("interact"):
		body.interact()
		pause()
