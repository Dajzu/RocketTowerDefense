class_name Upgrade extends RefCounted

var current_level : int = 1
var max_level : int = 50
var current_cost : int = 3


func _init(start_cost : int, new_max_level : int) -> void:
	current_cost = start_cost
	max_level = new_max_level
