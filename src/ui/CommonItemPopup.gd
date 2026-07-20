# src/ui/CommonItemPopup.gd — 普通物品拾取弹窗（右下角偏上）
# 布局：物品名 → ×N → 缩小图标，不暂停游戏，自动淡入淡出
extends Control

signal popup_closed


func _ready() -> void:
	z_index = 150
	#print("[CommonItemPopup] _ready")

	# 弹出动画：0.2秒淡入 → 停留2秒 → 0.2秒淡出 → 通知完成 → queue_free
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.2)
	tw.tween_interval(2.0)
	tw.tween_property(self, "modulate:a", 0.0, 0.2)
	tw.tween_callback(_on_finished)


func setup(item_name: String, icon: Texture2D, amount: int) -> void:
	#print("[CommonItemPopup] setup: ", item_name, " x", amount)
	$HBox/ItemName.text = item_name
	$HBox/ItemCount.text = "×" + str(amount)
	$HBox/ItemIcon.texture = icon


func _on_finished() -> void:
	popup_closed.emit()
	queue_free()
