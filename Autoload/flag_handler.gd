extends Node

signal flag_raised(flag: GameFlags.Id)
signal flags_cleared

const SAVE_PATH := "user://flags.json"
const SAVE_VERSION := 1

var _raised_flags: Dictionary = {}


func _ready() -> void:
	_load_flags()


func raise_flag(flag: GameFlags.Id) -> void:
	if flag == GameFlags.Id.NONE or _raised_flags.has(flag):
		return

	_raised_flags[flag] = true
	_save_flags()
	flag_raised.emit(flag)

func lower_flag(flag: GameFlags.Id) -> void:
	if not _raised_flags.has(flag):
		return
	
	_raised_flags.erase(flag)
	_save_flags()

func is_flag_raised(flag: GameFlags.Id) -> bool:
	return flag != GameFlags.Id.NONE and _raised_flags.has(flag)


func has_any_flag() -> bool:
	return not _raised_flags.is_empty()


func get_raised_flags() -> Array:
	var flags: Array = []

	for flag in _raised_flags.keys():
		flags.append(flag)

	return flags


func start_new_game() -> void:
	_raised_flags.clear()
	_save_flags()
	flags_cleared.emit()


func _load_flags() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()

	if not (parsed is Dictionary):
		return

	var saved_flags: Variant = parsed.get("flags", [])
	if not (saved_flags is Array):
		return

	for saved in saved_flags:
		if not (saved is String):
			continue

		var flag := GameFlags.from_id(saved)
		if flag != GameFlags.Id.NONE:
			_raised_flags[flag] = true


func _save_flags() -> void:
	var ids: Array[String] = []

	for flag in _raised_flags.keys():
		var id := GameFlags.to_id(flag)
		if id != GameFlags.NONE_ID:
			ids.append(id)

	ids.sort()

	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return

	file.store_string(JSON.stringify({"version": SAVE_VERSION, "flags": ids}, "    "))
	file.close()
