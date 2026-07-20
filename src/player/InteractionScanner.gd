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
	# 场景加载时可能已有重叠的 body（body_entered 只在进入时触发）
	for body in get_overlapping_bodies():
		_on_body_entered(body)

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
		# 优先级：暗杀 > 对话/捡东西
		var mc := get_parent().get_node_or_null("MeleeController")
		if mc and mc.get("_assassin_target") != null:
			return  # 暗杀优先
		if nearest_interactable.has_method("interact"):
			nearest_interactable.interact()
