extends Camera2D

var mouse_position

func _physics_process(delta: float) -> void:
	mouse_position = get_global_mouse_position()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if event.is_action_pressed("camera"):
			position -= event.relative * zoom
