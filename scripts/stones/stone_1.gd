extends StaticBody2D

#Variables
var ore_scene = preload("res://scenes/stones/stone_ore_1.tscn")


func _ready() -> void:
	pass 


func _process(_delta: float) -> void:
	pass


func take_damage(_amount : float, direction : Vector2) -> void:
	var roll : int = randi_range(1, 2)
	if roll == 1:
		#spawn ore
		var ore_copy = ore_scene.instantiate()
		get_parent().add_child(ore_copy)
		
		#spawn ore in different distance and angle
		var angle : float = randf_range(deg_to_rad(-45), deg_to_rad(45))
		var offset_direction : Vector2 = (-direction).rotated(angle)
		ore_copy.global_position = global_position + offset_direction * randi_range(40, 70)
		
		print("Ore dropped")
