# src/level/TimeTint.gd — 时间色调连续渐变
extends CanvasLayer

@export var day_color: Color = Color(1.0, 1.0, 1.0, 0.0)
@export var night_color: Color = Color(0.15, 0.15, 0.4, 0.55)
@export var morning_color: Color = Color(1.0, 0.85, 0.6, 0.12)
@export var fade_speed: float = 0.5

@onready var rect: ColorRect = $ColorRect


func _ready() -> void:
	layer = 100
	if not TimeManager.time_changed.is_connected(_on_time_changed):
		TimeManager.time_changed.connect(_on_time_changed)
	_apply(TimeManager.game_minute)


func _on_time_changed(_day: int, _tod: int, minute: int) -> void:
	_apply(minute)


func _process(delta: float) -> void:
	rect.color = rect.color.lerp(_target, fade_speed * delta)


var _target: Color = Color.WHITE


func _apply(minute: int) -> void:
	# 18:00(1080) -> 24:00(1440): 日→夜渐变，t从0到1
	# 0:00(0) -> 6:00(360): 夜→晨渐变，t从1到0
	# 6:00(360) -> 8:00(480): 晨→日渐变，t从0到1（暖黄消退）
	# 8:00(480) -> 17:00(1020): 全日光
	# 17:00(1020) -> 18:00(1080): 日→夜起始

	if minute >= 480 and minute < 1020:
		_target = day_color
	elif minute >= 1020 and minute < 1440:
		var t: float = (minute - 1020) / 420.0  # 0→1
		_target = day_color.lerp(night_color, t)
	elif minute >= 0 and minute < 360:
		var t: float = (360 - minute) / 360.0   # 1→0
		_target = morning_color.lerp(night_color, t)
	elif minute >= 360 and minute < 480:
		var t: float = (minute - 360) / 120.0   # 0→1
		_target = morning_color.lerp(day_color, t)
