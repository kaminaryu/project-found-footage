@tool
class_name TodoSubtask
extends Resource
## One checklist row inside a TodoTask.

@export var text: String = ""
@export var flag: String = GameFlags.NONE_ID


func _validate_property(property: Dictionary) -> void:
	GameFlags.apply_editor_hint(property, ["flag"])
