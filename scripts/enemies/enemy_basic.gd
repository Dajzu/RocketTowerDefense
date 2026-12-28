extends CharacterBody2D

#variables
var direction : Vector2 = Vector2.LEFT
var move_speed : float = 100.0

#MoveVariables
var wander_speed : float = 75.0
var attack_speed : float = 125.0

#AttackVariables
var attack_damage : float = 1
var attack_delay : float = 1
var attack_cooldown : float = 0
var target = null

#FindingTargetVariables
var closest_building = null
var closest_distance : float = INF
var stop_distance : float = 200.0

#States
var state : String = "Wander"

#Variables scenes
var bullet_scene = preload("res://scenes/enemies/enemy_basic_bullet.tscn")
@onready var health_component : HealthComponent = $HealthComponent

func _physics_process(delta: float) -> void:
	if state == "Attack" and not is_instance_valid(target):
		state = "Wander"
		target = null
		find_closest_building()
		direction = (closest_building.global_position - global_position).normalized()
	
	if state == "Wander":
		velocity = direction * wander_speed
	elif state == "Attack":
		direction = (target.global_position - global_position).normalized()
		velocity = direction * attack_speed
	
	attack_cooldown -= delta
	
	if target != null:
		var distance = global_position.distance_to(target.global_position)
		if distance <= stop_distance:
			velocity = Vector2.ZERO
			if attack_cooldown <= 0:
				shoot()
				attack_cooldown = attack_delay
	rotation = direction.angle()
	move_and_slide()


func take_damage(amount : float, _direction : Vector2) -> void:
	health_component.take_damage(amount)


func _ready() -> void:
	print(find_closest_building())
	direction = (closest_building.global_position - global_position).normalized()
	health_component.death.connect(queue_free)
	

func find_closest_building() -> Node2D:
	closest_distance = INF
	var buildings = get_tree().get_nodes_in_group("buildings")
	for building in buildings:
		var distance = global_position.distance_to(building.global_position)
		if distance < closest_distance:
			closest_building = building
			closest_distance = distance
	return closest_building


func _on_attack_range_body_entered(body: Node2D) -> void:
	target = body


func shoot() -> void:
	var bullet_copy = bullet_scene.instantiate()
	get_parent().add_child(bullet_copy)
	bullet_copy.global_position = global_position
	bullet_copy.direction = (target.global_position - global_position).normalized()


func _on_notice_range_body_entered(body: Node2D) -> void:
	if target != null:
		var new_distance = global_position.distance_to(body.global_position)
		var current_distance = global_position.distance_to(target.global_position)
		if new_distance >= current_distance:
			return

	print("Noticed: ", body.name)
	state = "Attack"
	target = body
	direction = (target.global_position - global_position).normalized()
