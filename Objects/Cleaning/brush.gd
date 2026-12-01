class_name Brush
extends Node3D

const CLEAN_BUTTON := MOUSE_BUTTON_RIGHT
const CLEAN_RADIUS := 0.03
const RAY_LENGTH := 1000.0
const SURFACE_OFFSET := 0.01

var _cleaning := false
var _last_mouse_pos := Vector2(-1, -1)

@onready var _bristles: MeshInstance3D = $Bristles


func _ready() -> void :
	set_process(false)
	visible = false
	_apply_clean_radius()

func _unhandled_input(event: InputEvent) -> void :
	if (get_viewport().gui_get_hovered_control() != null) :
		return

	if (event is InputEventMouseButton) :
		var mouse_event := event as InputEventMouseButton

		if (mouse_event.button_index != CLEAN_BUTTON) :
			return

		_cleaning = mouse_event.pressed
		set_process(_cleaning)
		visible = _cleaning

		if (_cleaning) :
			_last_mouse_pos = mouse_event.position
			_clean_at(mouse_event.position)

		return


func _process(_delta: float) -> void :
	if (not Input.is_mouse_button_pressed(CLEAN_BUTTON)) :
		_stop_cleaning()
		return

	var mouse_pos := get_viewport().get_mouse_position()

	if (mouse_pos == _last_mouse_pos) :
		return

	_last_mouse_pos = mouse_pos
	_clean_at(mouse_pos)


func _stop_cleaning() -> void :
	_cleaning = false
	_last_mouse_pos = Vector2(-1, -1)
	set_process(false)
	visible = false


func _clean_at(mouse_pos: Vector2) -> void :
	var camera := get_viewport().get_camera_3d()

	if (camera == null) :
		return

	var from := camera.project_ray_origin(mouse_pos)
	var to := from + camera.project_ray_normal(mouse_pos) * RAY_LENGTH
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collide_with_areas = false
	query.collide_with_bodies = true

	var hit := get_world_3d().direct_space_state.intersect_ray(query)

	if (hit.is_empty()) :
		return

	var cleanable := _find_cleanable(hit.collider as Node)

	if (cleanable != null) :
		cleanable.erase_at(hit.position, CLEAN_RADIUS)

	global_position = hit.position + hit.normal * SURFACE_OFFSET


func _find_cleanable(node: Node) -> Cleanable :
	while (node != null) :
		if (node is Cleanable) :
			return node as Cleanable

		node = node.get_parent()

	return null


func _apply_clean_radius() -> void :
	var mesh := _bristles.mesh as CylinderMesh

	if (mesh == null or mesh.bottom_radius <= 0.0) :
		return
