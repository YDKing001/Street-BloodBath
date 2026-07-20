# src/ui/ItemPickupPopup.gd — 物品拾取弹窗（艾尔登法环风格）
extends Control

@onready var panel: Panel = $Panel
@onready var icon: TextureRect = $Panel/HBoxContainer/Icon
@onready var label: Label = $Panel/HBoxContainer/Label


func _ready() -> void:
	z_index = 100
	#print("[ItemPickupPopup] _ready")


func setup(tex: Texture2D, item_name: String, amount: int) -> void:
	#print("[ItemPickupPopup] setup: ", item_name, " x", amount)

	icon.self_modulate = Color.WHITE
	icon.modulate = Color.WHITE
	if tex:
		icon.texture = tex

	label.self_modulate = Color.WHITE
	label.modulate = Color.WHITE
	label.add_theme_color_override("font_color", Color.WHITE)
	label.text = item_name

	panel.self_modulate = Color(0, 0, 0, 0)
	var tw := create_tween()
	tw.tween_property(panel, "self_modulate", Color(0, 0, 0, 0.75), 0.2)
	tw.tween_interval(1.6)
	tw.tween_property(panel, "self_modulate", Color(0, 0, 0, 0), 0.2)
	tw.tween_callback(queue_free)

	#print("[ItemPickupPopup] icon.self_modulate=", icon.self_modulate, " label.self_modulate=", label.self_modulate)
