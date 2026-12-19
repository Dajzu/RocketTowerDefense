extends Node2D

#Variables
var min_wait_time : float = 0.5

#Scenes
@onready var spawn_timer = $SpawnTimer
@onready var base = $"../Base"
var enemy_scene = preload("res://scenes/enemies/enemy_basic.tscn")


func get_spawn_position() -> Vector2:
	var angle = randf_range(0, TAU)
	var offset = Vector2.RIGHT.rotated(angle) * randi_range(1000, 1250)
	return base.global_position + offset

func spawn_enemy() -> void:
	var enemy_copy = enemy_scene.instantiate()
	enemy_copy.global_position = get_spawn_position()
	get_parent().add_child(enemy_copy)


func _on_spawn_timer_timeout() -> void:
	spawn_enemy()
	spawn_timer.wait_time = max(spawn_timer.wait_time * 0.99, min_wait_time)

func spawn_boss() -> void:
	var boss = enemy_scene.instantiate()
	boss.global_position = get_spawn_position()
	boss.scale = Vector2(3, 3)
	boss.health = 35
	boss.wander_speed = 40
	boss.attack_speed = 75
	get_parent().add_child(boss)

func _on_boss_timer_timeout() -> void:
	spawn_boss()
