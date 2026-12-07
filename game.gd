extends Node3D


@onready var round_timer: Timer = %round_timer
@onready var label = %Label
@onready var coin_counter: Label = %Coin_count
@onready var round_timer_label: Label = %round_timer_label
var player_score = 0
var roundnum = 1
var round_running = false
signal new_round
signal round_start

#func _ready() -> void:
	#round_timer.start()

func _process(_delta):
	if round_running:
		round_timer_label.text = "Round Time: " + str(snappedi(round_timer.time_left, 1))
	else:
		round_timer_label.text = "Next Round Time: " + str(snappedi(round_timer.wait_time, 1)) + " seconds"

func increase_score():
	player_score+=1
	coin_counter.text = "Score: " + str(player_score)
	
func update_coins(coins):
	coin_counter.text = "Coins: " + str(int(coins))

func get_round():
	return roundnum

#vfx example
#func _on_mob_spawner_3d_mob_spawned(mob: Variant) -> void:
	#mob.died.connect(func on_mob_died():
		#increase_score()
		#poof(mob.global_position)
		#)
	#poof(mob.global_position)
	#
#
#func poof(mob_global_position):
	#const SMOKE_PUFF = preload("uid://cjk3frr43yesb")
	#var poof = SMOKE_PUFF.instantiate()
	#add_child(poof)
	#poof.global_position = mob_global_position


func _on_killplane_body_entered(_body: Node3D) -> void:
	get_tree().reload_current_scene.call_deferred()


func _on_timer_timeout() -> void:
	roundnum += 1
	label.text = "Round: " + str(roundnum)
	new_round.emit()
	%round_timer.wait_time += 1.0#round timer scaling, could export
	round_running = false
	
func start_round():
	if !round_running:
		round_start.emit()
		round_timer.start()
		round_running = true
