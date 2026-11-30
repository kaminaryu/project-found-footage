extends PanelContainer

@export_group("Button Appearance")
@export var continue_mode: Theme
@export var normal_mode: Theme


@export_group("Links")
@export var _game: Node2D
@export var _action_button: Button


func _ready() -> void:
	_game.state_changed.connect(_on_game_state_changed)
	_apply_state(false)


func _physics_process(delta: float) -> void :	
	_change_button_disability()


func _on_action_button_pressed() -> void:
	if _game.has_won():
		_game.next_level()
	else:
		_game.undo()


func _on_game_state_changed(is_won: bool) -> void:
	_apply_state(is_won)


func _apply_state(is_won: bool) -> void:
	_change_button_mode(is_won)


func _change_button_mode(is_won: bool) -> void :
	_action_button.text = "Continue" if (is_won) else "Undo"
	_action_button.theme = continue_mode if (is_won) else normal_mode


func _change_button_disability() -> void :
	_action_button.disabled = not _game.can_undo()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("move_forward") :
		_game.try_move(Vector2i.UP)
	elif event.is_action_pressed("move_left") :
		_game.try_move(Vector2i.LEFT)
	elif event.is_action_pressed("move_back") :
		_game.try_move(Vector2i.DOWN)
	elif event.is_action_pressed("move_right") :
		_game.try_move(Vector2i.RIGHT)
	else:
		return
	
	get_viewport().set_input_as_handled()
