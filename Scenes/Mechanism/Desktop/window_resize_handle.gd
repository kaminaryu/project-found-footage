class_name WindowResizeHandle
extends Control

@export var edge: DisplayServer.WindowResizeEdge = DisplayServer.WINDOW_EDGE_RIGHT


func _gui_input(event: InputEvent) -> void:
	if (
		event is InputEventMouseButton
		and event.button_index == MOUSE_BUTTON_LEFT
		and event.pressed
	):
		get_window().grab_focus()
		get_window().start_resize(edge)
		accept_event()
