extends StaticBody3D

@onready var player = get_node("/root/Game/Player")
@onready var ground_tower_menu: Control = %ground_tower_menu
@onready var model: Node3D = %Standard_tower_model
var radius = 30.0
@export var damage = 1.0
var target = null
var targetsList = Array([], TYPE_OBJECT, "Node", null)
var type = null
var active = false
@export var max_health = 25.0
var health = max_health
@export var heal_cost = 3
@export var UpHealth_cost = 5
@export var UpDmg_cost = 5
var cost = 5
var base_refund_price = floor(cost/2.0)
var refund_price = base_refund_price
var health_up = false 
@export var health_upgrade_factor = 2.0
var dmg_up = false
@export var dmg_upgrade_factor = 2.0
var interacting = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
#	%DetectionRadius.scale = (radius, radius, radius)
	disable_outline()
	ground_tower_menu.hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	enemy_search()
	if !active:
		%ring_model.global_position = global_position
	if target != null:
		look_at(target.global_position)
		if %BulletTimer.is_stopped():
			shoot_bullet()
			health -= 1
			if health == 0: #death
				if interacting:
					player.unpause()
					%ground_tower_menu.cancel()
					Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
				%despawn.play()
				%death_timer.start()
				%Standard_tower_model.visible = false
				%HealthBar.disable()

func activate():
	active = true
	update_status()
	for mesh in model.get_children():
		mesh.get_surface_override_material(0).transparency = 0
	%ring_model.visible = false
	disable_outline()


func enemy_search():
	#maybe put on timer to not target switch too fast?
	if targetsList != [] and active:
		for element in targetsList:
			if !element.get_dead(): #Shouldn't be possible to be added to targetsList without this method since has_method is checked when added
				if target == null:
					target = element
				elif global_position.distance_to(element.global_position) < global_position.distance_to(target.global_position):
					target = element
			else:
				target = null
	else:
		target = null

func shoot_bullet():
	const BULLET_3D = preload("uid://elhildpxvgrg")
	var new_bullet = BULLET_3D.instantiate()
	%Marker3D.add_child(new_bullet)
	new_bullet.damage = damage
	new_bullet.global_transform = %Marker3D.global_transform
	%shoot.volume_db = randf() * 4 - 15
	%shoot.pitch_scale = randf() * 0.3 - 0.15 + 1
	%shoot.play()
	%BulletTimer.start()


func _on_detection_radius_body_entered(body: Node3D) -> void:
	if body.has_method("take_damage") and body.has_method("get_dead"):
		if !body.get_dead():
			targetsList.append(body)

func _on_detection_radius_body_exited(body: Node3D) -> void:
	targetsList.erase(body)
	if targetsList == []:
		target = null


func enable_outline():
	for mesh in model.get_children():
		for outline_mesh in mesh.get_children():
			outline_mesh.visible = true

func disable_outline():
	for mesh in model.get_children():
		for outline_mesh in mesh.get_children():
			outline_mesh.visible = false

func change_color(r,g,b,a):
	for mesh in model.get_children():
		mesh.get_surface_override_material(0).albedo_color = Color(r, g, b, a)

func update_status():
	%snap.play()
	if health_up and dmg_up:
		%Golden.play()
		change_color(0.8,0.7,0.1,1.0)
		refund_price = 3 * base_refund_price
		#heal_cost increase?
	elif health_up:
		change_color(0.0,0.0,0.78,1.0)
		refund_price = 2 * base_refund_price
		heal_cost = ceil(heal_cost * 1.5)
		UpDmg_cost = floor(UpDmg_cost * 1.5)
	elif dmg_up:
		change_color(0.78,0.0,0.0,1.0)
		refund_price = 2 * base_refund_price
		heal_cost = ceil(heal_cost * 1.5) 
		UpHealth_cost = floor(UpHealth_cost * 1.5)
	else:
		change_color(0.78,0.0,0.78,1.0)
		refund_price = base_refund_price


func interact(body):
	if active:
		if body.has_method("pause"):
			body.pause()
		ground_tower_menu.update_labels()
		ground_tower_menu.show()
		Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED)
		interacting = true


func heal():
	health = max_health
	update_status()

func upHealth():
	health_up = true
	max_health *= health_upgrade_factor
	health = max_health
	update_status()

func upDmg():
	dmg_up = true
	damage *= dmg_upgrade_factor
	health = max_health
	update_status()

func refund():
	player.coins += refund_price
	queue_free()

func cancel():
	%ground_tower_menu.cancel()

func _on_death_timer_timeout() -> void:
	queue_free()
