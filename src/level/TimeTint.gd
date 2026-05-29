# src/level/TimeTint.gd — 时间色调叠加层
extends CanvasLayer

@export var morning_color: Color = Color(1.0, 0.85, 0.6, 0.15)
@export var noon_color: Color = Color(1.0, 1.0, 1.0, 0.0)
@export var evening_color: Color = Color(0.15, 0.15, 0.4, 0.6)
@export var tween_duration: float = 2.0

var _current_color: Color

@onready var rect: ColorRect = $ColorRect


func _ready() -> void:
	layer = 100
	_update_color(TimeManager.time_of_day)
	if not TimeManager.time_period_changed.is_connected(_on_period_changed):
		TimeManager.time_period_changed.connect(_on_period_changed)


func _on_period_changed(new_period: int) -> void:
	_tween_to(new_period)


func _update_color(period: int) -> void:
	match period:
		TimeManager.TimeOfDay.MORNING:
			_current_color = morning_color
		TimeManager.TimeOfDay.NOON:
			_current_color = noon_color
		TimeManager.TimeOfDay.EVENING:
			_current_color = evening_color
	rect.color = _current_color


func _tween_to(period: int) -> void:
	var target: Color
	match period:
		TimeManager.TimeOfDay.MORNING:
			target = morning_color
		TimeManager.TimeOfDay.NOON:
			target = noon_color
		TimeManager.TimeOfDay.EVENING:
			target = evening_color
	var t := create_tween()
	t.tween_property(rect, "color", target, tween_duration)
	_current_color = target
