extends Area2D

var turret_scene = preload("res://scenes/buildings/turrets/turret1.tscn")
signal build_mode_changed(is_building : bool)


func _ready() -> void:
	visible = false
	
func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("Build_Turret_1"):
		visible = not visible
		build_mode_changed.emit(visible)
	
	global_position = get_global_mouse_position()

	if not get_overlapping_bodies().is_empty():
		modulate = Color(1, 0, 0, 0.5)
	else:
		modulate = Color(0, 1, 0, 0.5) 


	if visible == true and get_overlapping_bodies().is_empty() and Input.is_action_just_pressed("Shoot"):
		var turret_copy = turret_scene.instantiate()
		get_parent().add_child(turret_copy)
		turret_copy.global_position = global_position
