@tool
extends Control

const CLICK_BUFFER_TIME_S := 0.3
const DEFAULT_TEXTURE := preload("res://Assets/UI/Desktop/Icons/DefaultIcon64.png")

@export_group("Configuration")
@export var icon_texture: Texture2D = DEFAULT_TEXTURE:
	set(value):
		icon_texture = value
		_apply_visuals()
@export var icon_name: String = "Application":
	set(value):
		icon_name = value
		_apply_visuals()
@export var text_color: Color = Color.WHITE:
	set(value):
		text_color = value
		_apply_visuals()
@export var application: PackedScene
@export_file("*.txt") var launch_file: String = ""
@export var photo_index := -1

@export_group("Stage Visibility")
@export var show_from_flag_stage: int = -1

@export_group("Unlock")
@export var unlock_game_flag: String = GameFlags.NONE_ID

@export_group("References")
@export var thumbnail: TextureButton
@export var name_label: Label

var click_counter := 0


func _ready() -> void :
	_apply_visuals()

	if Engine.is_editor_hint():
		set_process(false)
		return

	add_to_group("desktop_icon")
	refresh_visibility()


func _apply_visuals() -> void:
	if thumbnail == null or name_label == null:
		return

	thumbnail.texture_normal = icon_texture if icon_texture != null else DEFAULT_TEXTURE
	name_label.text = icon_name
	name_label.add_theme_color_override("font_color", text_color)


func _process(_delta: float) -> void :
	if Engine.is_editor_hint():
		return

	if (click_counter >= 2) :
		click_counter = 0
		_run_program()


func _run_program() -> void :
	if (not application) :
		return

	var app := application.instantiate()
	_get_desktop_window().add_child(app)
	_play_open_animation(app)

	if not launch_file.is_empty() and app.has_method("open_file"):
		app.call("open_file", launch_file)

	if photo_index != -1 and app.has_method("set_selected_photo") :
		app.set_selected_photo(photo_index)


func _play_open_animation(app: Node) -> void:
	var target_size = Vector2i(764,538);
	var size_delta = Vector2i(100,100);
	var sb = app.get_theme_stylebox('embedded_border')
	var tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT);
	if app.get_theme_stylebox('embedded_border') is StyleBoxTexture: tween.tween_property(sb,"modulate_color:a", 1.0, 0.3).from(0.0);
	tween.tween_property(app, "size", target_size, 0.3).from(target_size - size_delta) 
	tween.tween_property(app, "position", app.position - (size_delta / 2), 0.3);


func _get_desktop_window() -> Window:
	var node: Node = get_parent()
	while node != null:
		if node is DesktopWindow:
			return node
		node = node.get_parent()
	return get_window()


func reveal() -> void :
	_show_icon()
	get_tree().call_group("desktop_icon", "refresh_visibility")


func refresh_visibility() -> void:
	var saved_data := _load_save_data()
	var should_show := true

	if show_from_flag_stage > 0:
		var current_stage := int(saved_data.get("ctf_flag_index", 0)) + 1
		if current_stage < show_from_flag_stage:
			should_show = false

	var unlock_flag := GameFlags.from_id(unlock_game_flag)
	if unlock_flag != GameFlags.Id.NONE and not FlagHandler.is_flag_raised(unlock_flag):
		should_show = false

	if should_show:
		_show_icon()
	else:
		hide_icon()


func _show_icon() -> void :
	click_counter = 0
	visible = true
	set_process(true)


func hide_icon() -> void :
	click_counter = 0
	hide()
	set_process(false)


func _load_save_data() -> Dictionary:
	if not FileAccess.file_exists("user://save.json"):
		return {}

	var file := FileAccess.open("user://save.json", FileAccess.READ)
	if file == null:
		return {}

	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	return parsed if parsed is Dictionary else {}


func _on_thumbnail_pressed() -> void:
	if Engine.is_editor_hint():
		return

	click_counter += 1
	var timer = Timer.new()
	timer.wait_time = CLICK_BUFFER_TIME_S
	timer.timeout.connect(_click_no_longer_double_clicking_idk_what_to_name.bind(timer))
	timer.autostart = true
	timer.one_shot = true
	get_tree().root.add_child(timer)


func _click_no_longer_double_clicking_idk_what_to_name(timer: Timer) -> void :
	click_counter -= 1
	click_counter = max(click_counter, 0)
	timer.queue_free()


func _on_thumbnail_button_down() -> void:
	thumbnail.material.set_shader_parameter("flash_value", 0.5);


func _on_thumbnail_button_up() -> void:
	thumbnail.material.set_shader_parameter("flash_value", 0);


func _validate_property(property: Dictionary) -> void:
	GameFlags.apply_editor_hint(property, ["unlock_game_flag"])
