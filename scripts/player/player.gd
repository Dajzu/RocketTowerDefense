class_name Player extends CharacterBody2D

#Signals
signal storage_changed(new_amount : int, new_storage_cap_amount : int)

#Variables Movement
var cardinal_direction : Vector2 = Vector2.RIGHT
var direction : Vector2 = Vector2.ZERO
var move_speed : float = 200.0
var acceleration : float = 100.0
var boost : float = 15.0
var boost_acceleration : float = 135.0
var boost_heat : float = 0.0
var overheated : bool = false
var dash_speed : float = 100.0
var dash_acceleration : float = 200.0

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
	if Input.is_action_pressed("Shoot") and shoot_cooldown <= 0 and not is_building: 
		Shoot()
		shoot_cooldown = shoot_delay
	
	shoot_cooldown -= delta


#movement
func _physics_process(delta : float) -> void:
	look_at(get_global_mouse_position())
	
	direction = global_position.direction_to(get_global_mouse_position())
	
	if Input.is_action_pressed("Movement"):
		if Input.is_action_pressed("Boost") and boost_heat <= 2 and not overheated:
			velocity = velocity.move_toward(direction * move_speed * boost, boost_acceleration * delta)
			boost_heat += delta
		else:
			velocity = velocity.move_toward(direction * move_speed, acceleration * delta)
			boost_heat = maxf(boost_heat - delta, 0)
	else:
		velocity = velocity.lerp(Vector2.ZERO, 1.5 * delta) #Number inside makes you slow down
		boost_heat = maxf(boost_heat - delta, 0)
	
	if boost_heat >= 2:
		overheated = true
	elif boost_heat <= 0:
		overheated = false
	
	Dash(delta)
	move_and_slide()


#teleport = dash
func Dash(delta : float) -> void:
	if Input.is_action_just_pressed("Dash"):
		velocity = velocity.move_toward(direction * move_speed * boost, dash_acceleration * delta)

#Shooting
func Shoot() -> void:
	var bullet_copy = bullet_scene.instantiate()
	get_parent().add_child(bullet_copy)
	bullet_copy.global_position = global_position + direction * 20
	bullet_copy.direction = direction
	bullet_copy.speed += velocity.length()
	bullet_copy.max_speed += velocity.length()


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
