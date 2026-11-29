@tool
extends DesktopIconBase

@export var error_popup_scene: PackedScene

func _ready() -> void :
	super._ready()
	program_ran.connect(_on_program_ran)


func _on_program_ran(app: Node) -> void:
	if (FlagHandler.is_flag_raised(GameFlags.Id.SOKOBAN_COMPLETED)) :
		app.queue_free()
		_run_failed_program()



func _run_failed_program() -> void :
	var error_popup = error_popup_scene.instantiate()
	var main_window := _get_main_window()

	main_window.add_child(error_popup)
	error_popup.run("Unexpected Error", "%s cannot be run." % icon_name)

	FlagHandler.raise_flag(GameFlags.Id.RERUN_THE_GAME)
