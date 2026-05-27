# src/dialogue/DialogueBubble.gd
extends Node2D
class_name DialogueBubble

signal dialogue_finished()

const BUBBLE_WIDTH: float = 200.0
const PADDING: float = 10.0
const ARROW_SIZE: float = 6.0
const OFFSET_X: float = -100.0
const OFFSET_Y: float = -45
const AUTO_ADVANCE: float = 2.0

var _lines: Array = []
var _current_index: int = 0
var _bg_color: Color = Color(0.05, 0.05, 0.1, 0.9)
var _timer: float = 0.0

@onready var text_label: Label = $BubbleText


func _ready() -> void:
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.size.x = BUBBLE_WIDTH - PADDING * 2
	process_mode = Node.PROCESS_MODE_ALWAYS


func start(lines: Array) -> void:
	_lines = lines
	_current_index = 0
	position = Vector2(OFFSET_X, OFFSET_Y)
	z_index = 10
	_show_line()


func _process(delta: float) -> void:
	if _timer > 0.0:
		_timer -= delta
		if _timer <= 0.0:
			advance()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE):
		if _timer > 0.0:
			advance()


func advance() -> void:
	_current_index += 1
	if _current_index >= _lines.size():
		_end()
		return
	_show_line()


func _show_line() -> void:
	if _current_index < 0 or _current_index >= _lines.size():
		_end()
		return

	var line: DialogueData = _lines[_current_index]
	text_label.text = line.text
	text_label.size.x = BUBBLE_WIDTH - PADDING * 2
	_timer = AUTO_ADVANCE
	await get_tree().process_frame
	if not is_inside_tree():
		return
	queue_redraw()


func _draw() -> void:
	var label_size: Vector2 = text_label.size
	var bg_height: float = maxf(label_size.y + PADDING * 2, 30.0)

	text_label.position = Vector2(PADDING, PADDING)

	draw_rect(Rect2(0.0, 0.0, BUBBLE_WIDTH, bg_height), _bg_color)

	var cx: float = BUBBLE_WIDTH * 0.5
	var pts: PackedVector2Array = PackedVector2Array([
		Vector2(cx - ARROW_SIZE, bg_height),
		Vector2(cx + ARROW_SIZE, bg_height),
		Vector2(cx, bg_height + ARROW_SIZE)
	])
	draw_colored_polygon(pts, _bg_color)

	# 气泡往上长，保持箭头贴着角色
	position.y = OFFSET_Y - bg_height


func _end() -> void:
	dialogue_finished.emit()
	queue_free()
