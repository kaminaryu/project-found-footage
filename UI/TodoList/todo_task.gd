@tool
class_name TodoTask
extends Resource
## One objective. Set a flag for a single-step task, or add subtasks for a multi-step task.

@export var text: String = ""
@export var flag: String = GameFlags.NONE_ID
@export var subtasks: Array[TodoSubtask] = []


func _validate_property(property: Dictionary) -> void:
	GameFlags.apply_editor_hint(property, ["flag"])
