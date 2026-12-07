extends StaticBody3D


signal enemy_spawned(enemy)

@onready var marker_3d: Marker3D = %Marker3D
@onready var timer: Timer = %Timer
@onready var model: Node3D = %enemy_spawner_model
@onready var game = get_node("/root/Game")
@export var enemy_to_spawn: PackedScene = null
var active = false
var roundnum = 1.0
var round_relative = 0.0
var pause = true
@export var start_round = 1.0
@export var wait_time = 1.0
@export var speed_increase_threshhold = 2.0
@export var speed_increase = 0.5


func _ready():
	game.connect("new_round", _on_game_new_round)
	game.connect("round_start", _on_game_start_round)
	%Timer.wait_time = wait_time
	model.change_color(1, 1, 1)

func _physics_process(_delta):
	if active:
		model.change_color(1, 0, 0)

func _on_timer_timeout() -> void:
	if (roundnum >= start_round) and !active:
		active = true
		%activation.play()
	if active:
		model.change_color(1, 0, 0)
		if !pause:
			var new_enemy = enemy_to_spawn.instantiate()
			add_child(new_enemy)
			#enemy type chance logic
			if (randi() % 100 + 1) <= clamp(4 * roundnum, 1, 99): 
				if (randi() % 2) == 0:
					new_enemy.type = 1
					new_enemy.update_status(1)
				else:
					new_enemy.type = 2
					new_enemy.update_status(2)
			new_enemy.global_position = marker_3d.global_position
			enemy_spawned.emit(new_enemy)
			


func _on_game_new_round() -> void:
	roundnum = game.get_round()
	pause = true
	if active:
		round_relative += 1.0
		if (fmod(round_relative, speed_increase_threshhold) == 0):
			%Timer.wait_time *= speed_increase

func _on_game_start_round() -> void:
	pause = false
