extends StaticBody2D

#Variables
var attack_delay : float = 1.0
var attack_cooldown : float = 0.0
var bullet_scene = preload("res://scenes/player/bullet.tscn")
var health : float = 5.0

func aim(target : Node2D) -> void:
	var direction = (target.global_position - global_position).normalized()
	$Gun.rotation = direction.angle() - TAU/4

func _physics_process(delta: float) -> void:
	attack_cooldown -= delta
	var target = find_closest_enemy()
	if target != null:
		aim(target)
		if attack_cooldown <= 0:
			shoot(target)
			attack_cooldown = attack_delay


func shoot(target : Node2D) -> void:
	var bullet_copy = bullet_scene.instantiate()
	get_parent().add_child(bullet_copy)
	bullet_copy.global_position = global_position
	bullet_copy.direction = (target.global_position - global_position).normalized()


func find_closest_enemy() -> Node2D:
	var closest_enemy = null
	var closest_distance : float = INF
	var enemies = $DetectionArea.get_overlapping_bodies()
	for enemy in enemies:
		var distance = global_position.distance_to(enemy.global_position)
		if distance < closest_distance:
			closest_enemy = enemy
			closest_distance = distance
	return closest_enemy


func take_damage(amount : float) -> void:
	health -= amount
	if health <= 0:
		queue_free()
