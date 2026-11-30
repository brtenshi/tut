extends Area3D


func _on_body_entered(body: Node3D) -> void:
	if body.has_method("enable_outline"):
		body.enable_outline()


func _on_body_exited(body: Node3D) -> void:
	if body.has_method("disable_outline"):
		body.disable_outline()
