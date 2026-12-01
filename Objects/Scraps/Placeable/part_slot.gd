@tool
class_name PartSlot
extends Node3D

signal part_attached(part: Node3D)

@export var accepted_type: StringName
@export var extraction_flag: String = GameFlags.NONE_ID
@export var required_flag: String = GameFlags.NONE_ID

var attached_part: Node3D
var attached_transform := Transform3D.IDENTITY


func _ready() -> void :
	if Engine.is_editor_hint():
		return

	attached_part = find_attached_part()

	if (attached_part != null) :
		attached_transform = attached_part.transform

	InventoryManager.removing_item.connect(_try_attach)
	child_entered_tree.connect(_on_child_entered)
	child_exiting_tree.connect(_on_child_exiting)


func find_attached_part() -> Node3D :
	for child in get_children() :
		if (child is Node3D and get_part_type(child as Node3D) == accepted_type) :
			return child

	return null


func _try_attach(mesh: Node3D) -> void :
	if (not is_owner_selected()) :
		return

	if (not can_accept(mesh)) :
		return


	mesh.remove_from_group("inventory_items")
	mesh.reparent(self, false)
	mesh.transform = attached_transform

	part_attached.emit(mesh)
	InventoryManager.successfully_remove_item.emit()


func is_owner_selected() -> bool :
	var node := get_parent()

	while (node != null) :
		if (node.is_in_group("selected_item")) :
			return true

		node = node.get_parent()

	return false


func can_accept(mesh: Node3D) -> bool :
	if (accepted_type == &"") :
		return false
	var needed := GameFlags.from_id(required_flag)
	if (needed != GameFlags.Id.NONE and not FlagHandler.is_flag_raised(needed)):
		return false

	if (attached_part != null and is_instance_valid(attached_part) and attached_part.get_parent() == self) :
		return false

	return get_part_type(mesh) == accepted_type


func get_part_type(mesh: Node3D) -> StringName :
	if (mesh is PlaceablePart) :
		return (mesh as PlaceablePart).part_type

	return StringName(mesh.get_meta("part_type", &""))


func _on_child_entered(node: Node) -> void :
	if (node is Node3D and get_part_type(node as Node3D) == accepted_type) :
		attached_part = node


func _on_child_exiting(node: Node) -> void :
	if (node != attached_part) :
		return

	attached_part = null

	var flag := GameFlags.from_id(extraction_flag)
	if (flag != GameFlags.Id.NONE and node.is_in_group("inventory_items")) :
		FlagHandler.raise_flag(flag)


func _validate_property(property: Dictionary) -> void:
	GameFlags.apply_editor_hint(property, ["extraction_flag", "required_flag"])
