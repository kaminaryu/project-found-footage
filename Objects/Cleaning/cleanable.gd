@tool
class_name Cleanable
extends Node3D

@export var clean_flag: String = GameFlags.NONE_ID


const CLEAN_HINT := "Floppy Disk is now cleaned."

var _dirt_textures: Array[DirtTexture] = []
var _done := false


func _validate_property(property: Dictionary) -> void:
	GameFlags.apply_editor_hint(property, ["clean_flag"])


func _ready() -> void :
	if (Engine.is_editor_hint()) :
		return

	_collect_dirt_textures(self)

	var flag := GameFlags.from_id(clean_flag)

	if (flag != GameFlags.Id.NONE and FlagHandler.is_flag_raised(flag)) :
		_done = true

		for dirt_texture in _dirt_textures :
			dirt_texture.set_cleaned_immediately()

		return

	for dirt_texture in _dirt_textures :
		dirt_texture.cleaned.connect(_on_dirt_texture_cleaned)

	_check_all_cleaned()


func _collect_dirt_textures(node: Node) -> void :
	for child in node.get_children() :
		if (child is DirtTexture) :
			_dirt_textures.append(child as DirtTexture)

		_collect_dirt_textures(child)

		
func erase_at(world_pos: Vector3, world_radius: float) -> bool :
	var erased := false

	for dirt_texture in _dirt_textures :
		if (dirt_texture.erase_world(world_pos, world_radius)) :
			erased = true

	return erased


func _on_dirt_texture_cleaned() -> void :
	_check_all_cleaned()


func _check_all_cleaned() -> void :
	if (_done) :
		return

	for dirt_texture in _dirt_textures :
		if (not dirt_texture.is_cleaned()) :
			return

	_finish()


func _finish() -> void :
	_done = true

	if (not CLEAN_HINT.is_empty()) :
		GameMaster.show_hint(CLEAN_HINT)

	var flag := GameFlags.from_id(clean_flag)

	if (flag != GameFlags.Id.NONE) :
		FlagHandler.raise_flag(flag)
