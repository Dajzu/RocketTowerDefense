extends Node2D

#Player
@onready var player = $Player
#Texts
@onready var destroy_base_message = $CanvasLayer/Destroy_base_message
@onready var base_storage_amount = $CanvasLayer/Base_storage
@onready var player_storage_amount = $CanvasLayer/Player_storage

#Panels
@onready var upgrade_panel = $CanvasLayer/Upgrade_panel

#Buttons
@onready var attack_speed_upgrade_button =$CanvasLayer/Attack_speed_button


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


func _on_base_player_near_base() -> void:
	upgrade_panel.visible = true
	attack_speed_upgrade_button.visible = true
	print("In base radius")

func _on_base_player_left_base() -> void:
	upgrade_panel.visible = false
	attack_speed_upgrade_button.visible = false
	print("Out of base radius")


func _on_attack_speed_button_pressed() -> void:
	player.upgrade_shoot_delay()
