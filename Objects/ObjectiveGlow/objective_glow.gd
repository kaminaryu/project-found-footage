@tool 
class_name ObjectiveGlow 
extends CPUParticles3D

@export var objectives: TodoData       
@export var steps: Array[String] = []   #glow while any of these steps still needs doing


func _ready() -> void:
	if Engine.is_editor_hint():
		return   

	FlagHandler.flag_raised.connect(_on_flag_raised)
	FlagHandler.flags_cleared.connect(_refresh)
	GameMaster.freezing_main_window.connect(_on_main_window_freezing)
	_refresh()


func _on_flag_raised(_flag: GameFlags.Id) -> void:
	_refresh()


func _refresh() -> void:
	emitting = _should_glow()


func _should_glow() -> bool:
	if not FlagHandler.is_flag_raised(GameFlags.Id.INTRO_COMPLETED):
		return false   #not while the intro is playing

	for step in steps:
		if objectives.needs(GameFlags.from_id(step)):
			return true

	return false


#Hide while the workbench, phone or desktop is open, so no squares float in front of them
func _on_main_window_freezing(frozen: bool) -> void:
	visible = not frozen


func _validate_property(property: Dictionary) -> void:
	if property.name == "steps":
		property.hint = PROPERTY_HINT_TYPE_STRING
		property.hint_string = "%d/%d:%s" % [TYPE_STRING, PROPERTY_HINT_ENUM, GameFlags.editor_hint()]
