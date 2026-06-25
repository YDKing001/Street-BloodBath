# PostBox.gd — 邮箱交互（信剧情）
extends StaticBody2D

enum State { IDLE, MONOLOGUE, ENVELOPE_SHOWN, LETTER_SHOWN, DONE }

var _state: int = State.IDLE
var _player: Node2D = null
var _player_near: bool = false
var _dialog_box: Node = null
var _popup: Node = null


func _ready() -> void:
	if has_node("InteractArea"):
		$InteractArea.body_entered.connect(_on_body_entered)
		$InteractArea.body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_near = true
		_player = body


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_near = false


func _process(_delta: float) -> void:
	if not _player_near or _state == State.DONE:
		return

	if Input.is_action_just_pressed("interact"):
		match _state:
			State.IDLE:
				_start_monologue()
			State.MONOLOGUE:
				_show_envelope()


func _start_monologue() -> void:
	_state = State.MONOLOGUE
	_lock_player()
	var dlg := _new_dialog()
	dlg.dialogue_advanced.connect(func():
		_kill_dialog()
		_show_envelope()
	)
	dlg.show_dialog("神秘奇男子", "今天有人送信了，会是什么呢？", true)


func _show_envelope() -> void:
	_state = State.ENVELOPE_SHOWN
	_kill_dialog()
	_kill_popup()

	_popup = _new_popup()
	_popup.popup_closed.connect(func(): _popup = null)
	_popup.show_image("res://assets/sprites/envelope.png")

	await get_tree().create_timer(1.5).timeout

	var dlg := _new_dialog()
	dlg.option_selected.connect(_on_envelope_choice)
	dlg.show_choices("", ["打开", "算了"])


func _on_envelope_choice(index: int) -> void:
	_kill_dialog()
	if index == 0:
		_show_letter()
	else:
		_give_envelope()


func _show_letter() -> void:
	_state = State.LETTER_SHOWN
	_kill_popup()

	_popup = _new_popup()
	_popup.popup_closed.connect(func(): _popup = null)
	_popup.show_image("res://assets/sprites/letter.png")

	await get_tree().create_timer(1.5).timeout

	var lines: Array[Dictionary] = [
		{ "speaker": "信", "text": "看到这封信的人都会", "is_player": false },
		{ "speaker": "信", "text": "变得心想事成、好运连连、财源滚滚、精力充沛、事业顺利。", "is_player": false },
		{ "speaker": "神秘奇男子", "text": "作为坚定的唯物主义者。", "is_player": true },
		{ "speaker": "神秘奇男子", "text": "那我就勉为其难地相信一下吧。", "is_player": true },
	]
	_show_letter_line(lines, 0)


func _show_letter_line(lines: Array, idx: int) -> void:
	if idx < lines.size():
		var line: Dictionary = lines[idx]
		var dlg := _new_dialog()
		dlg.dialogue_advanced.connect(func():
			_kill_dialog()
			_show_letter_line(lines, idx + 1)
		)
		dlg.show_dialog(line["speaker"], line["text"], line.get("is_player", false))
	else:
		_finish_letter()


func _finish_letter() -> void:
	_kill_dialog()
	_kill_popup()
	_state = State.DONE

	var p := _player
	_unlock_player()

	var letter := load("res://resources/items/letter.tres") as ItemData
	if letter and p and p.has_method("_try_add_item"):
		p._try_add_item(letter, 1)
		NotificationManager.push(letter.item_name, letter.icon, 1, true, letter.rarity_color)


func _give_envelope() -> void:
	_kill_popup()
	_state = State.DONE

	var p := _player
	_unlock_player()

	var envelope := load("res://resources/items/envelope.tres") as ItemData
	if envelope and p and p.has_method("_try_add_item"):
		p._try_add_item(envelope, 1)


func _lock_player() -> void:
	if _player: _player.set_physics_process(false)


func _unlock_player() -> void:
	if _player: _player.set_physics_process(true)
	_player = null


func _new_dialog() -> Node:
	var scn := load("res://src/ui/DialogBox.tscn") as PackedScene
	_dialog_box = scn.instantiate()
	get_tree().root.add_child(_dialog_box)
	return _dialog_box


func _new_popup() -> Node:
	var scn := load("res://src/ui/LetterPopup.tscn") as PackedScene
	var popup := scn.instantiate()
	get_tree().root.add_child(popup)
	return popup


func _kill_dialog() -> void:
	if _dialog_box and is_instance_valid(_dialog_box):
		_dialog_box.hide_all()
		_dialog_box.queue_free()
	_dialog_box = null


func _kill_popup() -> void:
	if _popup and is_instance_valid(_popup):
		_popup.queue_free()
	_popup = null
