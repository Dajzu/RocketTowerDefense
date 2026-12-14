extends Node2D

#MainVariables
@onready var player = $Player
@onready var base = $Base

#Texts
@onready var destroy_base_message = $CanvasLayer/Destroy_base_message
@onready var base_storage_amount = $CanvasLayer/Base_storage
@onready var player_storage_amount = $CanvasLayer/Player_storage

#Panels
@onready var upgrade_panel = $CanvasLayer/Upgrade_panel

#Buttons
@onready var attack_speed_upgrade_button = $CanvasLayer/Attack_speed_button
@onready var player_capacity_increase_button = $CanvasLayer/Player_capacity_increase_button
@onready var base_storage_capacity_increase_button = $CanvasLayer/Base_storage_capacity_increase_button

#Upgrade variables
var attack_speed_upgrade = Upgrade.new(3, 50)
var player_storage_upgrade = Upgrade.new(5, 7)
var base_storage_upgrade = Upgrade.new(5, 7)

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
	player_capacity_increase_button.visible = true
	base_storage_capacity_increase_button.visible = true
	
	print("In base radius")

func _on_base_player_left_base() -> void:
	upgrade_panel.visible = false
	attack_speed_upgrade_button.visible = false
	player_capacity_increase_button.visible = false
	base_storage_capacity_increase_button.visible = false
	print("Out of base radius")


#Upgrade increasing players attack speed
func _on_attack_speed_button_pressed() -> void:
	if attack_speed_upgrade.current_level >= attack_speed_upgrade.max_level:
		return
	if base.storage_current < attack_speed_upgrade.current_cost:
		return
	
	base.storage_current -= attack_speed_upgrade.current_cost
	base.storage_changed.emit(base.storage_current, base.storage_capacity)
	
	attack_speed_upgrade.current_level += 1
	player.upgrade_shoot_delay()
	
	attack_speed_upgrade.current_cost =  ceili(attack_speed_upgrade.current_cost * 1.3)
	
	
	print(attack_speed_upgrade.current_cost)


#Upgrade increasing players storage capacity
func _on_player_capacity_increase_button_pressed() -> void:
	if player_storage_upgrade.current_level >= player_storage_upgrade.max_level:
		return
	if base.storage_current < player_storage_upgrade.current_cost:
		return
	
	base.storage_current -= player_storage_upgrade.current_cost
	base.storage_changed.emit(base.storage_current, base.storage_capacity)
	
	player_storage_upgrade.current_level += 1
	player.upgrade_storage_capacity(player_storage_upgrade.current_level - 1)
	
	player_storage_upgrade.current_cost =  ceili(player_storage_upgrade.current_cost * 2)
	
	print(player_storage_upgrade.current_cost)


func _on_base_storage_capacity_increase_button_pressed() -> void:
	if base_storage_upgrade.current_level >= base_storage_upgrade.max_level:
		return
	if base.storage_current < base_storage_upgrade.current_cost:
		return
	
	base.storage_current -= base_storage_upgrade.current_cost
	base.storage_changed.emit(base.storage_current, base.storage_capacity)
	
	base_storage_upgrade.current_level += 1
	base.upgrade_base_storage_capacity(base_storage_upgrade.current_level - 1)
	
	base_storage_upgrade.current_cost =  ceili(base_storage_upgrade.current_cost * 2)
	
	print(base_storage_upgrade.current_cost)
