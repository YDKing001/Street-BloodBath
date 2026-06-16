# src/level/RegionSwitch.gd
extends Area2D

@export var target_scene: String = ""
@export var label_text: String = "按 E 切换区域"

@onready var label: Label = $Label

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	label.text = label_text
	label.hide()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		label.show()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		label.hide()

func _process(_delta: float) -> void:
	if label.visible and Input.is_action_just_pressed("interact"):
		if target_scene != "":
			var player: Node = get_tree().get_first_node_in_group("player")
			if player and GameState:
				GameState.save_player(player)
				# 如果之前保存了入口位置（从商店出来），设标志恢复位置
				if GameState.last_entry_position != Vector2.ZERO:
					GameState.use_entry_position = true
			if TimeManager:
				TimeManager.skip_minutes(30)
			get_tree().change_scene_to_file(target_scene)
