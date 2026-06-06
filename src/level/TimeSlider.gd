# src/level/TimeSlider.gd — 时间滑动条（测试用）
extends CanvasLayer

# _dragging removed — unused

@onready var slider: HSlider = $Panel/Slider
@onready var label: Label = $Panel/Label
@onready var hide_btn: Button = $Panel/HideBtn


func _ready() -> void:
	layer = 200
	slider.min_value = 0
	slider.max_value = 1439
	slider.step = 1
	slider.value = TimeManager.game_minute
	slider.value_changed.connect(_on_slider_changed)
	hide_btn.pressed.connect(_toggle_slider)
	_update_label(TimeManager.game_minute)


func _on_slider_changed(value: float) -> void:
	var m: int = int(value)
	TimeManager.game_minute = m
	var tod: TimeManager.TimeOfDay = TimeManager.TimeOfDay.NOON
	if m >= 360 and m < 720:
		tod = TimeManager.TimeOfDay.MORNING
	elif m >= 720 and m < 1080:
		tod = TimeManager.TimeOfDay.NOON
	else:
		tod = TimeManager.TimeOfDay.EVENING
	TimeManager.time_of_day = tod
	TimeManager.time_period_changed.emit(tod)
	TimeManager.time_changed.emit(TimeManager.day, tod, m)
	_update_label(m)


func _update_label(minute: int) -> void:
	var h: int = int(minute / 60.0)
	var m: int = minute % 60
	var tod: String = "晚上"
	if minute >= 360 and minute < 720:
		tod = "早上"
	elif minute >= 720 and minute < 1080:
		tod = "中午"
	label.text = "%s %02d:%02d" % [tod, h, m]


func _toggle_slider() -> void:
	$Panel/Slider.visible = not $Panel/Slider.visible
	label.visible = not label.visible
