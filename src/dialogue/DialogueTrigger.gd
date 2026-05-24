# src/dialogue/DialogueTrigger.gd
extends Area2D

@export var dialogue_lines: Array = []
@export var trigger_once: bool = true

var _triggered: bool = false
var _bubble: Node2D = null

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
		if _bubble == null:
			_trigger_dialogue()
		else:
			_bubble.advance()

func _trigger_dialogue() -> void:
	_triggered = true
	_bubble = preload("res://src/dialogue/DialogueBubble.tscn").instantiate()
	add_child(_bubble)
	_bubble.start(dialogue_lines)
	_bubble.dialogue_finished.connect(_on_dialogue_finished)

func _on_dialogue_finished() -> void:
	_bubble = null
	if _triggered and not trigger_once:
		_triggered = false
