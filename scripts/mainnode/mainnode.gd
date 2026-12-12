extends Node2D

#Variables
@onready var destroy_base_message = $CanvasLayer/Destroy_base_message
@onready var base_storage_amount = $CanvasLayer/Base_storage
@onready var player_storage_amount = $CanvasLayer/Player_storage

func _ready() -> void:
	pass 


func _process(_delta: float) -> void:
	pass


func _on_base_destroyed() -> void:
	destroy_base_message.visible = true


func _on_base_storage_changed(new_amount: int, new_storage_cap_amount : int) -> void:
	base_storage_amount.text = "Base Storage: " + str(new_amount) + "/" + str(new_storage_cap_amount)


func _on_player_storage_changed(new_amount: int, new_storage_cap_amount : int) -> void:
	player_storage_amount.text = "Player Storage: " + str(new_amount) + "/" + str(new_storage_cap_amount)
