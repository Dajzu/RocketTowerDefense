class_name HealthComponent extends Node

signal death
signal health_changed(new_health : float, max_health : float)

@export var max_health : float = 10
@onready var health : float = max_health

func take_damage(amount : float) -> void:
	health -= amount
	health_changed.emit(health, max_health)
	if health <= 0:
		death.emit()
