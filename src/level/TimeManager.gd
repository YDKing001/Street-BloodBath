# src/level/TimeManager.gd
extends Node

enum TimeOfDay { MORNING, NOON, EVENING }

var day: int = 1
var time_of_day: TimeOfDay = TimeOfDay.NOON
var game_minute: int = 480
var real_seconds_per_game_minute: float = 1.0
var time_scale: float = 1.0
var _accumulated: float = 0.0
var _paused: bool = false

signal time_changed(day: int, tod: TimeOfDay, minute: int)
signal day_changed(day: int)
signal time_period_changed(new_period: TimeOfDay)

func _ready() -> void:
	add_to_group("time_manager")
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(delta: float) -> void:
	if _paused:
		return
	_accumulated += delta * time_scale
	if _accumulated >= real_seconds_per_game_minute:
		_accumulated -= real_seconds_per_game_minute
		_advance_minute()

func _advance_minute() -> void:
	game_minute += 1
	if game_minute >= 1440:
		game_minute = 0
		day += 1
		day_changed.emit(day)

	var old_tod: TimeOfDay = time_of_day
	if game_minute >= 360 and game_minute < 720:
		time_of_day = TimeOfDay.MORNING
	elif game_minute >= 720 and game_minute < 1080:
		time_of_day = TimeOfDay.NOON
	else:
		time_of_day = TimeOfDay.EVENING

	if time_of_day != old_tod:
		time_period_changed.emit(time_of_day)
	time_changed.emit(day, time_of_day, game_minute)

func is_night() -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	if not tree:
		return false
	var tm: Node = tree.get_first_node_in_group("time_manager")
	if not tm:
		return false
	return tm.game_minute >= 0 and tm.game_minute < 360

func skip_minutes(minutes: int) -> void:
	for i in range(minutes):
		_advance_minute()
	time_changed.emit(day, time_of_day, game_minute)

func pause_time() -> void:
	_paused = true

func resume_time() -> void:
	_paused = false

func time_string() -> String:
	var h: int = int(floor(game_minute / 60.0))
	var m: int = game_minute % 60
	return "%02d:%02d" % [h, m]

func tod_string() -> String:
	match time_of_day:
		TimeOfDay.MORNING:
			return "早上"
		TimeOfDay.NOON:
			return "中午"
		TimeOfDay.EVENING:
			return "晚上"
	return ""
