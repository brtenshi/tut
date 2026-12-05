extends Area3D

const SPEED = 50.0
const RANGE = 40.0

var travelled_distance = 0.0
var damage = 1.0


func _physics_process(delta):
	position += -transform.basis.z * SPEED * delta
	travelled_distance += SPEED * delta
	if travelled_distance > RANGE:
		queue_free()


func _on_body_entered(body):
	if body.has_method("take_damage") and body.has_method("get_dead"):
		if !body.get_dead():
			body.take_damage(self, damage)
			queue_free()
