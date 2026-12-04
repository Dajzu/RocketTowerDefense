extends Node2D

#Variables
@onready var destroy_base_message = $CanvasLayer/Destroy_base_message

func _ready() -> void:
	pass 


func _process(_delta: float) -> void:
	pass


func _on_base_destroyed() -> void:
	destroy_base_message.visible = true
