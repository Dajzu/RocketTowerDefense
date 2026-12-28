class_name Player extends CharacterBody2D

#Signals
signal storage_changed(new_amount : int, new_storage_cap_amount : int)


#Variables Movement
var cardinal_direction : Vector2 = Vector2.RIGHT
var direction : Vector2 = Vector2.ZERO
var move_speed : float = 175.0
var acceleration : float = 100.0

#Boost Variables
var boost : float = 10.0
var boost_acceleration : float = 135.0
var boost_heat : float = 0.0
var overheated : bool = false
var heat_limit : float = 2.0
@onready var boost_bar : ProgressBar = $CanvasLayer/BoostBar

#Dash Variables
var dash_speed : float = 250.0
var dash_duration : float = 0.1
var dash_time_left : float = 0.0
var dash_delay : float = 5.0
var dash_cooldown : float = 0.0
@onready var dash_bar : ProgressBar = $CanvasLayer/DashBar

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

#Health System
@onready var health_component : HealthComponent = $HealthComponent
@onready var health_bar : ProgressBar = $CanvasLayer/HealthBar
@onready var health_label : Label = $CanvasLayer/HealthBar/HealthLabel


func _process(delta : float) -> void:
	if Input.is_action_pressed("Shoot") and shoot_cooldown <= 0 and not is_building: 
		Shoot()
		shoot_cooldown = shoot_delay
	
	shoot_cooldown -= delta
	dash_cooldown -= delta
	dash_bar.value = dash_delay - dash_cooldown
	boost_bar.value = boost_heat
	
	boost_bar.modulate = Color.WHITE.lerp(Color.RED, boost_heat / heat_limit)

#movement
func _physics_process(delta : float) -> void:
	look_at(get_global_mouse_position())
	
	direction = global_position.direction_to(get_global_mouse_position())
	
	Dash(delta)
	if dash_time_left <= 0:
		if Input.is_action_pressed("Movement"):
			if Input.is_action_pressed("Boost") and boost_heat <= heat_limit and not overheated:
				velocity = velocity.move_toward(direction * move_speed * boost, boost_acceleration * delta)
				boost_heat += delta
			else:
				velocity = velocity.move_toward(direction * move_speed, acceleration * delta)
				boost_heat = maxf(boost_heat - delta, 0)
		else:
			velocity = velocity.lerp(Vector2.ZERO, 1.5 * delta) #Number inside makes you slow down
			boost_heat = maxf(boost_heat - delta, 0)
	
	if boost_heat >= heat_limit:
		overheated = true
	elif boost_heat <= 0:
		overheated = false
	
	move_and_slide()
	update_flame()


#Dash
func Dash(delta : float) -> void:
		if Input.is_action_just_pressed("Dash") and dash_cooldown <= 0:
			velocity += direction * dash_speed
			dash_time_left = dash_duration
			dash_cooldown = dash_delay
		elif dash_time_left > 0:
			dash_time_left -= delta
			if dash_time_left <= 0:
				velocity = velocity.limit_length(250)

#Shooting
func Shoot() -> void:
	var bullet_copy = bullet_scene.instantiate()
	get_parent().add_child(bullet_copy)
	bullet_copy.global_position = global_position + direction * 20
	bullet_copy.direction = direction
	bullet_copy.speed += velocity.length()
	bullet_copy.max_speed += velocity.length()


func _ready() -> void:
	#Health
	health_component.death.connect(_on_death)
	health_component.health_changed.connect(_on_health_changed)
	_on_health_changed(health_component.health, health_component.max_health)
	#Dash
	dash_bar.max_value = dash_delay
	#Boost
	boost_bar.max_value = heat_limit


func take_damage(amount : float, _direction : Vector2) -> void:
	health_component.take_damage(amount)
	take_damage_flash()


func _on_death() -> void:
	get_tree().reload_current_scene.call_deferred()

func _on_health_changed(new_health : float, max_health : float) -> void:
	health_bar.max_value = max_health
	health_bar.value = new_health
	health_label.text = "%d / %d" % [new_health, max_health]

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


func take_damage_flash() -> void:
	sprite.modulate = Color.RED
	create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.2)


#Upgrade Functions
func upgrade_shoot_delay() -> void:
	shoot_delay *= 0.95


func upgrade_storage_capacity(level : int) -> void:
	storage_capacity = storage_levels[level]
	storage_changed.emit(storage_current, storage_capacity)

#Animations
func update_flame():
	if Input.is_action_pressed("Movement"):
		$Flame.visible = true
		$Flame.play("fly")
	else:
		$Flame.visible = false
