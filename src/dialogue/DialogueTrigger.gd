# src/dialogue/DialogueTrigger.gd
extends Area2D

@export var dialogue_lines: Array = []
@export var trigger_once: bool = true

var _triggered: bool = false

@onready var label: Label = $Label

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	label.hide()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		label.show()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		label.hide()

func _process(_delta: float) -> void:
	if _triggered and trigger_once:
		return
	if label.visible and Input.is_action_just_pressed("interact"):
		_trigger_dialogue()

func _trigger_dialogue() -> void:
	_triggered = true
	var ui: CanvasLayer = preload("res://src/dialogue/DialogueUI.tscn").instantiate()
	get_tree().current_scene.add_child(ui)
	ui.start_dialogue(dialogue_lines)
	ui.dialogue_finished.connect(func():
		ui.queue_free()
		if _triggered and not trigger_once:
			_triggered = false
	)
