# src/dialogue/DialogueUI.gd
extends CanvasLayer

signal dialogue_finished()

@onready var panel: Panel = $Panel
@onready var speaker_label: Label = $Panel/SpeakerLabel
@onready var text_label: Label = $Panel/TextLabel
@onready var choices_container: VBoxContainer = $Panel/ChoicesContainer

var _dialogues: Array = []
var _current_index: int = 0

func _ready() -> void:
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS

func start_dialogue(lines: Array) -> void:
	_dialogues = lines
	_current_index = 0
	show()
	get_tree().paused = true
	_show_line(_current_index)

func _show_line(index: int) -> void:
	for child in choices_container.get_children():
		child.queue_free()

	if index < 0 or index >= _dialogues.size():
		_end_dialogue()
		return

	var line = _dialogues[index]
	speaker_label.text = line.speaker_name
	text_label.text = line.text

	if line.choices.size() > 0:
		for choice in line.choices:
			var btn: Button = Button.new()
			btn.text = choice["text"]
			btn.pressed.connect(_on_choice.bind(choice.get("next_id", -1)))
			choices_container.add_child(btn)
	else:
		var btn: Button = Button.new()
		btn.text = "继续"
		btn.pressed.connect(_on_choice.bind(line.next_id))
		choices_container.add_child(btn)

	if line.quest_flag_set != "" and GameState:
		GameState.set_flag(line.quest_flag_set)

func _on_choice(next_id: int) -> void:
	if next_id < 0:
		_end_dialogue()
	else:
		_show_line(next_id)

func _end_dialogue() -> void:
	hide()
	get_tree().paused = false
	_dialogues.clear()
	dialogue_finished.emit()
