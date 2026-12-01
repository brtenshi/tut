extends RigidBody3D

var target = null
var speed = 0.0

func _physics_process(_delta):
	if target != null:
		var direction = global_position.direction_to(target.global_position)
		speed += 1.0
		linear_velocity = direction * speed

func absorb(body):
	target = body

func _on_area_3d_body_entered(body: Node3D) -> void:
		if body.has_method("grab_coin"):
			body.grab_coin()
			queue_free()
