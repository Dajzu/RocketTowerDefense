extends CharacterBody2D

#variables
var health : float = 5
var direction : Vector2 = Vector2.LEFT
var move_speed : float = 0.0

#AttackVariables
var attack_damage : float = 1
var attack_delay : float = 1
var attack_cooldown : float = 0
var target = null

#FindingTargetVariables
var closest_building = null
var closest_distance : float = INF
var stop_distance : float = 120.0

#Variables scenes
var bullet_scene = preload("res://scenes/enemies/enemy_basic_bullet.tscn")


func _physics_process(delta: float) -> void:
	velocity = direction * move_speed
	attack_cooldown -= delta

	if closest_building != null:
		var distance = global_position.distance_to(closest_building.global_position)
		if distance <= stop_distance:
			velocity = Vector2.ZERO
			if attack_cooldown <= 0:
				shoot()
				attack_cooldown = attack_delay
	
	move_and_slide()


func take_damage(amount : float, _direction : Vector2) -> void:
	health -= amount
	if health <= 0:
		queue_free()


func _ready() -> void:
	print(find_closest_building())
	direction = (closest_building.global_position - global_position).normalized()


func find_closest_building() -> Node2D:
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
	bullet_copy.direction = (closest_building.global_position - global_position).normalized()
