# src/level/BloodDecal.gd — 随机血泊贴图
extends Sprite2D

var _pool_textures: Array = [
	preload("res://assets/sprites/bloodTexture/bloodPool01.png"),
	preload("res://assets/sprites/bloodTexture/bloodPool02.png"),
	preload("res://assets/sprites/bloodTexture/bloodPool03.png"),
	preload("res://assets/sprites/bloodTexture/bloodPool04.png"),
	preload("res://assets/sprites/bloodTexture/bloodPool05.png"),
]

func _ready() -> void:
	texture = _pool_textures[randi() % _pool_textures.size()]
	rotation = randf_range(0, TAU)
