extends Control

var _duration: float = 8.0
var _elapsed: float = 0.0
var _active: bool = false
var _icon: Texture2D

const CIRCLE_RADIUS := 36.0
const CIRCLE_THICKNESS := 4.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func start_timer(p_duration: float, p_icon: Texture2D) -> void:
	_duration = p_duration
	_elapsed = 0.0
	_active = true
	_icon = p_icon
	queue_redraw()


func _process(delta: float) -> void:
	if not _active:
		return
	_elapsed += delta
	var remaining: float = max(0.0, _duration - _elapsed)
	if has_node("CountdownLabel"):
		var label: Label = $CountdownLabel as Label
		label.text = str(int(remaining))
	queue_redraw()
	if remaining <= 0.0:
		_active = false
		queue_free()


func _draw() -> void:
	if not _active:
		return
	var center := Vector2(CIRCLE_RADIUS + 4, CIRCLE_RADIUS + 4)
	var progress: float = 1.0 - _elapsed / _duration

	# 背景圆环
	draw_arc(center, CIRCLE_RADIUS, 0, TAU, 64, Color(0.15, 0.15, 0.15, 0.55), CIRCLE_THICKNESS)

	# 进度弧（从顶部顺时针缩减）
	var angle_from: float = -PI / 2.0
	var angle_to: float = -PI / 2.0 + TAU * progress
	draw_arc(center, CIRCLE_RADIUS, angle_from, angle_to, 32, Color(1, 1, 1, 0.9), CIRCLE_THICKNESS)

	# 手雷图标
	if _icon:
		var icon_size := 24.0
		var icon_rect := Rect2(center - Vector2(icon_size / 2.0, icon_size / 2.0), Vector2(icon_size, icon_size))
		draw_texture_rect(_icon, icon_rect, false)
