# src/managers/LogManager.gd — 全局日志管理器（Autoload）
extends Node

const LOG_DIR := "user://logs"


func _ready() -> void:
	print("[LogManager] 日志初始化完成")


static func info(message: String) -> void:
	_log("INFO", message)


static func warn(message: String) -> void:
	_log("WARN", message)


static func error(message: String) -> void:
	_log("ERROR", message)


static func _log(level: String, message: String) -> void:
	var ts := Time.get_time_string_from_system()
	var line := "[" + level + "] " + ts + " — " + message
	print(line)
	_write_file(line)


static func _write_file(line: String) -> void:
	var dt := Time.get_date_string_from_system()
	var dir := DirAccess.open(LOG_DIR)
	if not dir:
		DirAccess.make_dir_absolute(LOG_DIR)
	var path := LOG_DIR + "/game_" + dt + ".log"
	var f := FileAccess.open(path, FileAccess.READ_WRITE)
	if f:
		f.seek_end()
		f.store_line(line)
		f.close()
	_cleanup_logs()


static func _cleanup_logs() -> void:
	var dir := DirAccess.open(LOG_DIR)
	if not dir:
		return
	var cutoff := Time.get_unix_time_from_system() - 7 * 86400
	dir.list_dir_begin()
	var fn := dir.get_next()
	while fn != "":
		if fn.begins_with("game_") and fn.ends_with(".log"):
			var date_str := fn.substr(5, 10)
			var parts := date_str.split("-")
			if parts.size() == 3:
				var y := int(parts[0])
				var m := int(parts[1])
				var d := int(parts[2])
				var ds := str(y) + "-" + str(m).pad_zeros(2) + "-" + str(d).pad_zeros(2) + "T00:00:00"
				var ft := Time.get_unix_time_from_datetime_string(ds)
				if ft < cutoff:
					dir.remove(fn)
		fn = dir.get_next()
	dir.list_dir_end()
