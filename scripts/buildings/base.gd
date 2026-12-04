extends StaticBody2D

signal destroyed

#variables
var health : float = 10
var is_destroyed : bool = false

func _ready():
	pass

func take_damage(amount : float) -> void:
	if is_destroyed == false:
		health -= amount
		if health <= 0:
			destroyed.emit()
			is_destroyed = true
		print(health)
