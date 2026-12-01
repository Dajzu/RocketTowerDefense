extends CharacterBody2D

#variables
var health : float = 5
var direction : Vector2 = Vector2.LEFT
var move_speed : float = 100.0

#AttackVariables
var attack_damage : float = 1
var attack_delay : float = 1
var attack_cooldown : float = 0
var target = null


func _physics_process(delta: float) -> void:
	velocity = direction * move_speed
	move_and_slide()
	
	attack_cooldown -= delta
	if target != null and attack_cooldown <= 0:
		pass

func take_damage(amount : float) -> void:
	health -= amount
	if health <= 0:
		queue_free()
	


func _on_attack_range_body_entered(body: Node2D) -> void:
	target = body
	if target.has_method("take_damage"):
		target.take_damage(attack_damage)
