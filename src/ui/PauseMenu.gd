# src/ui/PauseMenu.gd
extends CanvasLayer

signal menu_closed()

@onready var panel: Panel = $Panel
@onready var save_list: VBoxContainer = $Panel/SaveList
@onready var main_buttons: VBoxContainer = $Panel/MainButtons

var _esc_ready: bool = false

func _ready() -> void:
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS
	save_list.hide()

func _process(_delta: float) -> void:
	if not _esc_ready:
		_esc_ready = true
		return
	if Input.is_action_just_pressed("ui_cancel"):
		if visible:
			close_menu()
		else:
			open_menu()

func open_menu() -> void:
	show()
	get_tree().paused = true

func close_menu() -> void:
	hide()
	save_list.hide()
	main_buttons.show()
	get_tree().paused = false
	menu_closed.emit()

func _on_save_pressed() -> void:
	SaveManager.save_game()

func _on_load_pressed() -> void:
	if SaveManager.has_save():
		SaveManager.load_game()
		get_tree().paused = false
		get_tree().reload_current_scene()
	else:
		var label: Label = Label.new()
		label.text = "没有存档"
		label.add_theme_color_override("font_color", Color.RED)
		panel.add_child(label)
		await get_tree().create_timer(1.5).timeout
		label.queue_free()

func _on_quit_pressed() -> void:
	get_tree().quit()
