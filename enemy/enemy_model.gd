extends Node3D

@onready var animation_tree: AnimationTree = %AnimationTree


func hurt(color):
	var tween = get_tree().create_tween()
	tween.set_parallel()
	tween.tween_property(%Body.get_surface_override_material(0), "albedo_color", Color(1.0,0.37,0.3), 0.1).from(color)
	tween.tween_property(self, "scale", Vector3(1.2,1.2,1.2), 0.1).from_current()
	tween.tween_property(%Body.get_surface_override_material(0), "albedo_color", color, 0.1).set_delay(0.1)
	tween.tween_property(self, "scale", Vector3(1.0,1.0,1.0), 0.1).set_delay(0.1)
	#old method using animation, I'm using tweening now bc the enemy color can vary
		#animation_tree.set(
		#"parameters/OneShot/request",
		#AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE,
	#)

func change_color(r,g,b,a):
	print(%Body.get_surface_override_material(0).albedo_color)
	%Body.get_surface_override_material(0).albedo_color = Color(r, g, b, a)
	print(%Body.get_surface_override_material(0).albedo_color)
	#for mesh in get_children():
		#if mesh != %EyeR and mesh != %EyeL and mesh != %AnimationPlayer and mesh != %AnimationTree:
			#mesh.get_surface_override_material(0).albedo_color = Color(r, g, b, a)
