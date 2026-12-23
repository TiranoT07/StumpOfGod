extends Node2D

const ALLYS = {
	1: preload("res://skeleton.tres"),
	2: preload("res://knight.tres"),
	3: preload("res://mage.tres"),
	4: preload("res://paladin.tres")
}

const ENEMIES = {
	1: preload("res://normal.tres"),
	2: preload("res://melee.tres"),
	3: preload("res://gunner.tres"),
}

func _ready() -> void:
	%SkeletonButton.pressed.connect(func(): selected_ally = 1)
	%KnightButton.pressed.connect(func(): selected_ally = 2)
	%MageButton.pressed.connect(func(): selected_ally = 3)
	%PaladianButton.pressed.connect(func(): selected_ally = 4)

	
@export var button_group: ButtonGroup
var is_button_pressed
var ally = preload("res://ally.tscn")
var enemy = preload("res://enemy.tscn")
var selected_ally
var mouse_position
var dragging: bool = false

func _physics_process(_delta: float) -> void:
	mouse_position = get_global_mouse_position()
	
	if %Spawn.is_stopped():
		if %TrashTwo.get_children().is_empty():
			%Spawn.start()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("spawn"):
		is_button_pressed = button_group.get_pressed_button()
		if is_button_pressed:
			var ally_clone = ally.instantiate()
			ally_clone.info = ALLYS[selected_ally]
			ally_clone.position = mouse_position + Vector2(randf(), randf())
			%Trash.add_child(ally_clone)
	
	if event is InputEventMouseMotion and dragging:
		if %Camera2D.global_position.x >= %Camera2D.get_limit(SIDE_RIGHT) - 160:
			%Camera2D.global_position.x = %Camera2D.get_limit(SIDE_RIGHT) - 160
		elif %Camera2D.global_position.x <= %Camera2D.get_limit(SIDE_LEFT) + 160:
			%Camera2D.global_position.x = %Camera2D.get_limit(SIDE_LEFT) + 160
		elif %Camera2D.global_position.y <= %Camera2D.get_limit(SIDE_TOP) + 90:
			%Camera2D.global_position.y = %Camera2D.get_limit(SIDE_TOP) + 90
		elif %Camera2D.global_position.y >= %Camera2D.get_limit(SIDE_BOTTOM) - 90:
			%Camera2D.global_position.y = %Camera2D.get_limit(SIDE_BOTTOM) - 90
		%Camera2D.global_position -= event.relative

	if event.is_action_pressed("camera"):
		dragging = true
	elif event.is_action_released("camera"):
		dragging = false

func _on_spawn_timeout() -> void:
	var enemies_to_spawn = 3
	for i in range(enemies_to_spawn - 1):
		var enemy_clone = enemy.instantiate()
		%PathFollow2D.progress_ratio = randf()
		var selected_enemy = randi_range(1, 3)
		enemy_clone.info = ENEMIES[selected_enemy]
		enemy_clone.global_position = %PathFollow2D.global_position
		%TrashTwo.add_child(enemy_clone)
