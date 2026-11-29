extends Node

signal stage_changed(stage: int)

const SAVE_PATH := "user://save.json"
const SAVE_KEY := "ctf_flag_index"

var _stage := 0


func _ready() -> void:
	_stage = _read_stage()


func get_stage() -> int:
	return _stage


func set_stage(stage: int) -> void:
	stage = maxi(stage, 0)

	if stage == _stage:
		return

	_stage = stage
	_write_stage()
	stage_changed.emit(_stage)


func reset() -> void:
	set_stage(0)


func _read_stage() -> int:
	var saved := _read_save()
	return maxi(int(saved.get(SAVE_KEY, 0)), 0)


func _write_stage() -> void:
	var saved := _read_save()
	saved[SAVE_KEY] = _stage

	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return

	file.store_string(JSON.stringify(saved))
	file.close()


func _read_save() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return {}

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()

	return parsed if parsed is Dictionary else {}
