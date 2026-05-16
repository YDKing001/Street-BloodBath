# src/npc/CivilianNPC.gd
extends CharacterBody2D

@export var dialogue_lines: Array = []
@export var npc_name: String = "路人"

@onready var sprite: Sprite2D = $Sprite2D
@onready var label: Label = $Label

func _ready() -> void:
	add_to_group("npc")
	label.text = npc_name
	label.hide()

func _process(_delta: float) -> void:
	var player: Node = get_tree().get_first_node_in_group("player")
	if not player:
		return
	var dist: float = global_position.distance_to(player.global_position)
	if dist < 50:
		label.show()
		if Input.is_action_just_pressed("interact"):
			interact()
	else:
		label.hide()

func interact() -> void:
	var lines: Array = dialogue_lines
	if lines.is_empty():
		var fallback: DialogueData = DialogueData.new()
		fallback.speaker_name = npc_name
		fallback.text = "你好，我只是个路人..."
		fallback.next_id = -1
		lines = [fallback]
	var ui: CanvasLayer = preload("res://src/dialogue/DialogueUI.tscn").instantiate()
	get_tree().current_scene.add_child(ui)
	ui.start_dialogue(lines)
	ui.dialogue_finished.connect(ui.queue_free)
