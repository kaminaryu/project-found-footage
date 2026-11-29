@tool
class_name HudItem #One thing that can sit in the bottom-left inventory
extends Resource

@export var display_name: String = ""        #shown in "Press P to place ..."
@export var model: PackedScene                #the 3D model that spins in the slot
@export var model_rotation := Vector3.ZERO    #turn the model (in degrees) so it shows its best side
@export var show_flag: String = GameFlags.NONE_ID #the slot appears once this flag is raised
@export var place_flag: String = GameFlags.NONE_ID #P at the workbench raises this flag, and the slot disappears (empty = can't be placed)


func _validate_property(property: Dictionary) -> void:
	GameFlags.apply_editor_hint(property, ["show_flag", "place_flag"])
