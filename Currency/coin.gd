extends RigidBody3D

var target = null
var speed = 0.0

func _ready():
	%blinkTimer.wait_time = %despawnTimer.wait_time * 0.25


func _physics_process(_delta):
	if target != null:
		var direction = global_position.direction_to(target.global_position)
		speed += 1.0
		linear_velocity = direction * speed
	#if !blinking:
		#blinking = true
		#%blinkTimer.wait_time = %despawnTimer.wait_time * 0.25
		#%blinkTimer.start()

func absorb(body):
	target = body
	%suck_sound.volume_db = randf() * 4 - 27
	%suck_sound.play()

func _on_area_3d_body_entered(body: Node3D) -> void:
		if body.has_method("grab_coin"):
			body.grab_coin()
			queue_free()


func _on_despawn_timer_timeout() -> void:
	#%blinkTimer.one_shot = true
	#%blinkTimer.wait_time = %despawnTimer.wait_time
	queue_free()


func _on_blink_timer_timeout() -> void:
	%blinkTimer.wait_time = clampf(%blinkTimer.wait_time * 0.5, 0.3, 40)
	%coin_model.blink()
