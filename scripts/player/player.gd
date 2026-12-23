class_name Player extends CharacterBody2D

#Signals
signal storage_changed(new_amount : int, new_storage_cap_amount : int)

#Variables Movement
var cardinal_direction : Vector2 = Vector2.RIGHT
var direction : Vector2 = Vector2.ZERO
var move_speed : float = 200.0
var acceleration : float = 125.0

#Variables Shooting
var shoot_delay : float = 0.5
var shoot_cooldown : float = 0.0

#Variables Storage
var storage_capacity : int = 5
var storage_current : int = 0
var storage_levels : Array[int] = [5, 25, 50, 100, 250, 500, 1000]

#GhostBuildingTurret
var is_building : bool = false

#Variables scenes
var bullet_scene = preload("res://scenes/player/bullet.tscn")

@onready var sprite : Sprite2D = $Sprite2D


func _process(delta : float) -> void:
	SetDirection()
	if Input.is_action_pressed("Shoot") and shoot_cooldown <= 0 and not is_building: 
		Shoot()
		shoot_cooldown = shoot_delay
	
	shoot_cooldown -= delta

#movement
func _physics_process(delta : float) -> void:
	direction = Input.get_vector("Left", "Right", "Up", "Down")
	velocity = velocity.move_toward(direction * move_speed, acceleration * delta)
	move_and_slide()


#directions
func SetDirection() -> void:
	var new_dir : Vector2 = cardinal_direction
	if direction == Vector2.ZERO:
		return

	if direction.x < 0:
		new_dir = Vector2.LEFT
	elif direction.x > 0:
		new_dir = Vector2.RIGHT
	

	cardinal_direction = new_dir
	sprite.scale.x = -1 if cardinal_direction == Vector2.LEFT else 1


#Shooting
func Shoot() -> void:
	var bullet_copy = bullet_scene.instantiate()
	get_parent().add_child(bullet_copy)
	bullet_copy.global_position = global_position + cardinal_direction * 20
	bullet_copy.direction = cardinal_direction


func collect_ore() -> bool:
	if storage_current < storage_capacity:
		storage_current += 1
		storage_changed.emit(storage_current, storage_capacity)
		return true
	return false
	


func empty_player_storage(free_space : int) -> int:
	var amount : int = mini(storage_current, free_space)
	storage_current -= amount
	storage_changed.emit(storage_current, storage_capacity)
	return amount


func _on_turret_ghost_1_build_mode_changed(is_building_now: bool) -> void:
	is_building = is_building_now


#Upgrade Functions
func upgrade_shoot_delay() -> void:
	shoot_delay *= 0.95


func upgrade_storage_capacity(level : int) -> void:
	storage_capacity = storage_levels[level]
	storage_changed.emit(storage_current, storage_capacity)
