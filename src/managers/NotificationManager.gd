# src/managers/NotificationManager.gd — 物品拾取通知队列管理器（Autoload）
# 多个物品弹窗按顺序显示，一个结束后才播下一个
extends Node

var _queue: Array[Dictionary] = []
var _playing: bool = false

const COMMON_POPUP: String = "res://src/ui/CommonItemPopup.tscn"
const RARE_POPUP: String = "res://src/ui/RareItemPopup.tscn"


func push(item_name: String, icon: Texture2D, amount: int, is_first_time: bool, rarity_color: Color = Color.GRAY) -> void:
	#print("[NotificationManager] push: ", item_name, " x", amount, " first=", is_first_time)
	_queue.append({
		"name": item_name,
		"icon": icon,
		"amount": amount,
		"first": is_first_time,
		"color": rarity_color
	})
	if not _playing:
		_play_next()


func _play_next() -> void:
	if _queue.is_empty():
		_playing = false
		#print("[NotificationManager] 队列已空")
		return

	_playing = true
	var data: Dictionary = _queue.pop_front()
	#print("[NotificationManager] 播放: ", data["name"])

	if data["first"]:
		_show_rare(data)
	else:
		_show_common(data)


func _show_rare(data: Dictionary) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 300
	get_tree().root.add_child(layer)
	var scene: PackedScene = load(RARE_POPUP)
	var popup: Control = scene.instantiate()
	popup.popup_closed.connect(_on_popup_closed.bind(layer))
	layer.add_child(popup)
	popup.setup(data["name"], data["icon"], data["color"])


func _show_common(data: Dictionary) -> void:
	var scene: PackedScene = load(COMMON_POPUP)
	var popup: Control = scene.instantiate()
	_popup_add_child(popup)
	popup.popup_closed.connect(_on_popup_closed)
	popup.setup(data["name"], data["icon"], data["amount"])


func _popup_add_child(popup: Control) -> void:
	var hud: CanvasLayer = get_tree().get_first_node_in_group("hud")
	if hud:
		hud.add_child(popup)
	else:
		get_tree().current_scene.add_child(popup)


func _on_popup_closed(layer: CanvasLayer = null) -> void:
	#print("[NotificationManager] popup closed")
	if layer:
		layer.queue_free()
	call_deferred("_play_next")
