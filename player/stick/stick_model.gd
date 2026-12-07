extends Node3D

@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var collision_shape_3d: CollisionShape3D = %CollisionShape3D
var dmg = 1.0

func _ready():
	collision_shape_3d.set_disabled(true) 

func swing():
	animation_player.play("swing")

func hit(melee_dmg):
	dmg = melee_dmg
	animation_player.play("hit")
	%swing.volume_db = randf() * 4 - 20
	%swing.pitch_scale = randf() * 0.3 - 0.15 + 1
	%swing.play()

func _on_stick_hitbox_body_entered(body: Node3D) -> void:
	if body.has_method("take_damage") and body.has_method("get_dead"):
		if !body.get_dead():
			body.take_damage(self, dmg)
