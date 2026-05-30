# src/level/WindowLight.gd — 窗户灯/街灯，晚6到早6自动亮
extends PointLight2D

@export var pulse: bool = false
@export var cycle_colors: bool = false
@export var close_at_midnight: bool = false
@export var base_energy: float = 1.0

var _time: float = 0.0
var _base_color: Color


func _ready() -> void:
	enabled = false
	_base_color = color
	_update_light(TimeManager.game_minute)
	if not TimeManager.time_changed.is_connected(_on_time_changed):
		TimeManager.time_changed.connect(_on_time_changed)


func _process(delta: float) -> void:
	if not enabled:
		return
	_time += delta

	if pulse:
		energy = base_energy * (1.0 + sin(_time * 3.0 + position.x * 0.1) * 0.3)
	if cycle_colors:
		var hue: float = fmod(_time * 0.5, 1.0)
		color = Color.from_hsv(hue, 0.7, 1.0, 1.0)


func _on_time_changed(_day: int, _tod: int, minute: int) -> void:
	_update_light(minute)


func _update_light(minute: int) -> void:
	if close_at_midnight:
		enabled = (minute >= 1080 and minute < 1440)
	else:
		enabled = (minute >= 1080 or minute < 360)
