# CivilianSpawner.gd — 路人生成管理器，挂在场景空节点上
extends Node2D

@export var spawn_list: Array[Dictionary] = []

func _ready() -> void:
	for entry in spawn_list:
		var scene = load(entry["scene"])
		var npc = scene.instantiate()
		npc.global_position = entry["pos"]
		npc.npc_name = entry.get("name", "")
		npc.dialogue_lines = entry.get("dialogue", [])
		get_tree().current_scene.add_child(npc)
