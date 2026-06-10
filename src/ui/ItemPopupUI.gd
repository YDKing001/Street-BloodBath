# src/ui/ItemPopupUI.gd — 物品拾取弹窗
extends CanvasLayer

var _dismiss_timer: float = 2.0
var _active: bool = false

@onready var panel: Panel = $Panel
@onready var icon: TextureRect = $Panel/Icon
@onready var label: Label = $Panel/Label


func _ready() -> void:
	layer = 100
	hide()
	panel.modulate = Color(1, 1, 1, 0)


func show_item(tex: Texture2D, item_name: String, amount: int) -> void:
	icon.texture = tex
	label.text = item_name + " +" + str(amount)
	show()
	_active = true
	_dismiss_timer = 2.0

	var tw := create_tween()
	tw.tween_property(panel, "modulate", Color(1, 1, 1, 1), 0.2)
	tw.tween_interval(1.6)
	tw.tween_property(panel, "modulate", Color(1, 1, 1, 0), 0.2)
	tw.tween_callback(_close)


func _close() -> void:
	_active = false
	queue_free()


func _process(_delta: float) -> void:
	if not _active:
		return
	if Input.is_anything_pressed():
		_close()
