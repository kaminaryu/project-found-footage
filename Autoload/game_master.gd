extends Node

const SAVE_PATH := "user://save.json"

signal freezing_main_window(frozen: bool)
signal showing_hint(text: String)
signal collecting_scrap
signal freezeplayer(state: bool)


func freeze_player(state: bool) -> void:
	freezeplayer.emit(state)


func start_game() -> void:
	if not FlagHandler.is_flag_raised(GameFlags.Id.INTRO_COMPLETED):
		play_intro()


func play_intro() -> void:
	freeze_player(true)
	Dialogue.play("Intro")


func freeze_main_window(frozen: bool) -> void:
	freezing_main_window.emit(frozen)


func show_hint(text: String) -> void:
	showing_hint.emit(text)


func collect_scrap() -> void:
	collecting_scrap.emit()
	FlagHandler.raise_flag(GameFlags.Id.SCRAP_COLLECTED)


func start_new_game() -> void:
	_write_save({})
	CtfProgress.reset()
	FlagHandler.start_new_game()


func _write_save(saved: Dictionary) -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)

	if file == null:
		return

	file.store_string(JSON.stringify(saved))
	file.close()
