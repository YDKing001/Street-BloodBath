# src/level/InteriorEntrance.gd
extends Area2D

@export var interior_scene: String = ""
@export var entrance_label: String = "进入 (按E)"

@onready var label: Label = $Label
var player_near: bool = false

func _ready() -> void:
	body_entered.connect(func(b: Node2D):
		if b.is_in_group("player"):
			player_near = true
			label.show()
	)
	body_exited.connect(func(b: Node2D):
		if b.is_in_group("player"):
			player_near = false
			label.hide()
	)
	label.text = entrance_label
	label.hide()

func _process(_delta: float) -> void:
	if player_near and Input.is_action_just_pressed("interact"):
		# 银行劫案进行中禁止进入建筑
		if BankRaidController.raid_active:
			return
		if interior_scene != "":
			if GameState:
				var player: Node = get_tree().get_first_node_in_group("player")
				if player:
					GameState.save_player(player)
					# 保存玩家进店前的位置，出来时回到这里下面
					GameState.last_entry_position = player.global_position
			if TimeManager:
				TimeManager.skip_minutes(30)
			get_tree().change_scene_to_file(interior_scene)
