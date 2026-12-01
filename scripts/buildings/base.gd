extends StaticBody2D

signal destroyed

#variables
var health : float = 10



func take_damage(amount : float) -> void:
	health -= amount
	if health <= 0:
		destroyed.emit()
