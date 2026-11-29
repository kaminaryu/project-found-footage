@tool
@abstract
class_name DesktopIconBase
extends Control

@export var desktop_icon_visuals: VBoxContainer

@export_group("Configuration")
@export var icon_texture: Texture2D :
	set(value):
		icon_texture = value
		update_visuals()


@export var icon_name: String = "Application" :
	set(value):
		icon_name = value
		update_visuals()

@export var font_color: Color = Color.WHITE :
	set(value):
		font_color = value
		update_visuals()

@export var program_to_run: PackedScene

@export_group("Visibility")
## Only display the icon after the given flag is raised
@export var display_when_flag_raised: String = GameFlags.NONE_ID

## Minimum number of accepted CTF flags required before this icon appears.
## 0 means there is no CTF requirement.
@export_range(0, 20, 1) var min_ctf_flags_solved: int = 0


signal program_ran(program: Node)

var _instantiated_prog: Node
var _warned_unknown_display_flag := false


@abstract func _on_program_ran(app: Node) -> void


# Make the export var have dropdown as input instead of raw string
func _validate_property(property: Dictionary) -> void:
	GameFlags.apply_editor_hint(property, ["display_when_flag_raised"])


func _ready() -> void :
	update_visuals()

	if Engine.is_editor_hint():
		return

	FlagHandler.flag_raised.connect(_on_flag_raised)
	FlagHandler.flags_cleared.connect(_refresh_visibility)
	CtfProgress.stage_changed.connect(_on_ctf_stage_changed)
	_refresh_visibility()


func update_visuals() -> void :
	if (desktop_icon_visuals == null) :
		return

	desktop_icon_visuals.update_thumbnail(icon_texture)
	desktop_icon_visuals.update_name(icon_name)
	desktop_icon_visuals.update_name_color(font_color)


func _gui_input(event: InputEvent) -> void :
	if (not event is InputEventMouseButton) :
		return

	if (event.double_click and event.button_index == MOUSE_BUTTON_LEFT) :
		_run_program()


func _run_program() -> void :
	if (program_to_run == null) :
		return
	
	if (Engine.is_editor_hint()) :
		return

	_instantiated_prog = program_to_run.instantiate()
	var main_window := _get_main_window()

	main_window.add_child(_instantiated_prog)
	program_ran.emit(_instantiated_prog)


func _get_main_window() -> DesktopWindow :
	var node = self

	while (not node is DesktopWindow) :
		node = node.get_parent()

		if (node == get_tree().root) :
			assert(false, "Icon is somehow not attached to any DesktopWindow node!!")

	return node


func _on_flag_raised(_flag: GameFlags.Id) -> void :
	_refresh_visibility()


func _on_ctf_stage_changed(_stage: int) -> void :
	_refresh_visibility()


func _refresh_visibility() -> void :
	if Engine.is_editor_hint():
		return

	var can_show := true
	var flag_id := display_when_flag_raised.strip_edges()

	if not (flag_id.is_empty() or flag_id == GameFlags.NONE_ID):
		var flag := GameFlags.from_id(flag_id)

		if flag == GameFlags.Id.NONE:
			if not _warned_unknown_display_flag:
				_warned_unknown_display_flag = true
				push_warning("DesktopIconBase: unknown display flag '%s' on '%s'. Hiding icon." % [display_when_flag_raised, name])
			can_show = false
		else:
			can_show = FlagHandler.is_flag_raised(flag)

	if can_show and min_ctf_flags_solved > 0:
		can_show = CtfProgress.get_stage() >= min_ctf_flags_solved

	visible = can_show
