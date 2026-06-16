# WorldItem.gd — 世界中的可拾取物品（通用）
extends Area2D

@export var item_data: ItemData
@export var item_qty: int = 1
@export var bob_height: float = 4.0
@export var bob_speed: float = 2.0
@export var sprite_scale: float = 0.3

var _near: bool = false
var _player: Node2D = null
var _base_y: float
var _t: float

func _ready() -> void:
	add_to_group("world_items")
	set_process_input(true)
	body_entered.connect(_on_enter)
	body_exited.connect(_on_exit)
	z_index = 10

	if item_data and item_data.icon:
		$Sprite2D.texture = item_data.icon
		$Sprite2D.scale = Vector2(sprite_scale, sprite_scale)

	if item_data and $Label.text == "":
		$Label.text = item_data.item_name

	$Label.hide()
	_base_y = position.y
	_t = randf() * TAU

func _process(delta: float) -> void:
	_t += delta * bob_speed
	position.y = _base_y + sin(_t) * bob_height

func _on_enter(body: Node2D) -> void:
	if body.is_in_group("player"):
		_near = true
		_player = body
		$Label.show()

func _on_exit(body: Node2D) -> void:
	if body.is_in_group("player"):
		_near = false
		_player = null
		$Label.hide()

func _input(event: InputEvent) -> void:
	if not _near or not _player:
		return
	if not event.is_action_pressed("interact"):
		return
	if not item_data:
		return

	# 尝试加入背包
	var given := 0
	if _player.has_method("_try_add_item"):
		for _i in range(item_qty):
			if _player._try_add_item(item_data, 1):
				given += 1
			else:
				break

	if given == 0:
		# 背包已满
		NotificationManager.push("Backpack Full", item_data.icon, 0, false, Color.GRAY)
		return

	# 拾取成功
	var is_first := false
	if GameState and not GameState.is_item_seen(item_data.resource_path):
		GameState.mark_item_seen(item_data.resource_path)
		is_first = true

	var color: Color = item_data.rarity_color

	NotificationManager.push(
		item_data.item_name,
		item_data.icon,
		given,
		is_first,
		color
	)

	# 拾取音效
	var sfx := AudioManager.get_node_or_null("pickup")
	if sfx:
		var ap := AudioStreamPlayer2D.new()
		ap.stream = sfx.stream if sfx is AudioStreamPlayer2D else null
		if ap.stream:
			ap.pitch_scale = randf_range(0.9, 1.1)
			ap.global_position = global_position
			get_tree().current_scene.add_child(ap)
			ap.play()
			ap.finished.connect(ap.queue_free)

	queue_free()
