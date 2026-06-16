# src/level/InArmShop.gd — 内部商店场景
extends Node2D


func _ready() -> void:
	# 摄像机边界 = 背景图尺寸
	var bg: Sprite2D = $Sprite2D
	var bg_size: Vector2 = bg.texture.get_size()
	var cam: Camera2D = $Camera2D
	cam.limit_left = int(bg.global_position.x - bg_size.x / 2)
	cam.limit_right = int(bg.global_position.x + bg_size.x / 2)
	cam.limit_top = int(bg.global_position.y - bg_size.y / 2)
	cam.limit_bottom = int(bg.global_position.y + bg_size.y / 2)
	cam.limit_smoothed = true

	# 玩家放到出生点
	if $Player:
		$Player.global_position = $PlayerSpawn.global_position
