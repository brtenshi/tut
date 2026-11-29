extends RigidBody3D





func _on_area_3d_body_entered(body: Node3D) -> void:
		if body.has_method("grab_coin"):
			body.grab_coin()
			queue_free()
