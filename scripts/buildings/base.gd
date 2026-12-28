extends StaticBody2D

#Signals
signal destroyed
signal storage_changed(new_amount : int,  new_storage_cap_amount : int)
signal player_near_base
signal player_left_base

#variables
var is_destroyed : bool = false
@onready var health_component : HealthComponent = $HealthComponent
#variables storage
var storage_capacity : int = 25
var storage_current : int = 0
var storage_levels : Array[int] = [25, 50, 100, 250, 500, 750, 1000]

func _ready():
	health_component.death.connect(_on_death)

func take_damage(amount : float, _direction : Vector2) -> void:
	if is_destroyed == false:
		health_component.take_damage(amount)
		print(health_component.health)

func _on_death() -> void:
	is_destroyed = true
	destroyed.emit()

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


func upgrade_base_storage_capacity(level : int) -> void:
	storage_capacity = storage_levels[level]
	storage_changed.emit(storage_current, storage_capacity)
