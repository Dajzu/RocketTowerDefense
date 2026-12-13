extends StaticBody2D

#Signals
signal destroyed
signal storage_changed(new_amount : int,  new_storage_cap_amount : int)
signal player_near_base
signal player_left_base

#variables
var health : float = 10
var is_destroyed : bool = false

#variables storage
var storage_capacity : int = 8
var storage_current : int = 0

func _ready():
	pass

func take_damage(amount : float) -> void:
	if is_destroyed == false:
		health -= amount
		if health <= 0:
			destroyed.emit()
			is_destroyed = true
		print(health)


func _on_deposit_area_body_entered(body: Node2D) -> void:
	if body.has_method("empty_player_storage"):
		var free_space : int = storage_capacity - storage_current
		var amount : int = body.empty_player_storage(free_space)
		storage_current += amount
		storage_changed.emit(storage_current, storage_capacity)
		player_near_base.emit()
		print("Base storage: ", storage_current)


func _on_deposit_area_body_exited(body: Node2D) -> void:
	if body.has_method("empty_player_storage"):
		player_left_base.emit()
