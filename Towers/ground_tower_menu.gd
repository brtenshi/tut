extends Control
@onready var game = get_node("/root/Game")
@onready var player = get_node("/root/Game/Player")
@onready var tower = get_parent()


func _ready():
	update_labels()


func cancel():
	player.unpause()
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	self.hide()
	
func _on_cancel_pressed() -> void:
	player.unpause()
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	self.hide()

func update_labels():
	if tower.health == tower.max_health:
		%Heal.text = "Durability at max"
	else:
		%Heal.text = "Heal Durability (-" + str(int(tower.heal_cost)) + " coins)"
	if tower.health_up == false:
		%UpHealth.text = "Upgrade Durability (-" + str(int(tower.UpHealth_cost)) + " coins)"
	else:
		%UpHealth.text = "Upgraded Health"
	if tower.dmg_up == false:
		%UpDmg.text = "Upgrade Damage (-" + str(int(tower.UpDmg_cost)) + " coins)"
	else:
		%UpDmg.text = "Upgraded Damage"
	%Refund.text = "Refund (+" + str(int(tower.refund_price)) + " coins)"

func _on_heal_pressed() -> void:
	if player.get_coins() >= tower.heal_cost:
		tower.heal()
		player.coins -= tower.heal_cost
		player.unpause()
		tower.interacting = false
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		self.hide()
	else:
		%deny.play()


func _on_up_health_pressed() -> void:
	if player.get_coins() >= tower.UpHealth_cost and tower.health_up == false:
		tower.upHealth()
		player.coins -= tower.UpHealth_cost
		player.unpause()
		tower.interacting = false
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		self.hide()
	else:
		%deny.play()


func _on_up_dmg_pressed() -> void:
	if player.get_coins() >= tower.UpDmg_cost and tower.dmg_up == false:
		tower.upDmg()
		player.coins -= tower.UpDmg_cost
		player.unpause()
		tower.interacting = false
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		self.hide()
	else:
		%deny.play()


func _on_refund_pressed() -> void:
	tower.refund()
	player.unpause()
	tower.interacting = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	self.hide()
