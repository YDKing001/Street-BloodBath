# src/player/InteractionScanner.gd
extends Area2D

var nearest_interactable: Node2D = null
var label: Label = null

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	label = Label.new()
	label.hide()
	add_child(label)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("npc") or body.has_method("interact"):
		nearest_interactable = body
		if body.has_method("interact") and body.get("label"):
			body.get("label").show()

func _on_body_exited(body: Node2D) -> void:
	if body == nearest_interactable:
		if body.has_method("interact") and body.get("label"):
			body.get("label").hide()
		nearest_interactable = null

func _process(_delta: float) -> void:
	if nearest_interactable and Input.is_action_just_pressed("interact"):
		if nearest_interactable.has_method("interact"):
			nearest_interactable.interact()
