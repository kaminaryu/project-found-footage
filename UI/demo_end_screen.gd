extends Control

func _ready() -> void :
	hide()


func _process(delta: float) -> void :
	if (FlagHandler.is_flag_raised(GameFlags.Id.CTF_COMPLETED)) :
		show()
		GameMaster.freeze_main_window(true)

func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/Menu/main_menu.tscn")
