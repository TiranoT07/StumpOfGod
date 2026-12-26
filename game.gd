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

const POWERS = {
	1: preload("res://regeneration.tres"),
	2: preload("res://freeze.tres"),
	3: preload("res://shield.tres")
}

@export var button_group: ButtonGroup
@export var enemies_to_spawn = 3
@export var stamina_increase = 4
@export var essence_increase = 4
@export var rounds = 0
var is_button_pressed
var ally = preload("res://ally.tscn")
var enemy = preload("res://enemy.tscn")
var power = preload("res://power.tscn")
var selected_ally: int
var selected_power: int
var mouse_position: Vector2
var dragging: bool = false
var enemy_warning: int

func _ready() -> void:
	Signals.hit.connect(func(audio):
		var sound_player = AudioStreamPlayer2D.new()
		add_child(sound_player)
		sound_player.stream = audio
		sound_player.pitch_scale = randf_range(0.8, 1)
		sound_player.volume_db = 20
		sound_player.play()
		sound_player.finished.connect(func(): sound_player.queue_free())
	)
	Signals.game_over.connect(func():
		%GameOver.visible = true
		%Highscore.text = "Round reached: " + str(rounds)
	)
	Signals.game_paused.connect(func():
		if not %Pause.visible:
			%Pause.visible = true
		else:
			$%Pause.visible = false
	)
	%SkeletonButton.pressed.connect(func(): 
		button_unit_select(%SkeletonButton)
	)
	%KnightButton.pressed.connect(func(): 
		button_unit_select(%KnightButton)
	)
	%MageButton.pressed.connect(func(): 
		button_unit_select(%MageButton)
	)
	%PaladianButton.pressed.connect(func(): 
		button_unit_select(%PaladianButton)
	)
	%Regeneration.pressed.connect(func(): 
		button_power_select(%Regeneration)
	)
	%Freeze.pressed.connect(func(): 
		button_power_select(%Freeze)
	)
	%Shield.pressed.connect(func(): 
		button_power_select(%Shield)
	)

	

func _physics_process(_delta: float) -> void:
	mouse_position = get_global_mouse_position()
	
	if Input.is_action_just_pressed("1"):
		%SkeletonButton.press()
	elif Input.is_action_just_pressed("2"):
		%KnightButton.press()
	elif Input.is_action_just_pressed("3"):
		%MageButton.press()
	elif Input.is_action_just_pressed("4"):
		%PaladianButton.press()
	elif Input.is_action_just_pressed("q"):
		%Regeneration.press()
	elif Input.is_action_just_pressed("w"):
		%Shield.press()
	elif Input.is_action_just_pressed("e"):
		%Freeze.press()
	
	if %Spawn.is_stopped():
		if %TrashTwo.get_children().is_empty():
			%Spawn.start()
	
	if %SkeletonButton.is_hovered():
		update_panel(%SkeletonButton)
		
	if %KnightButton.is_hovered():
		update_panel(%KnightButton)
		
	if %MageButton.is_hovered():
		update_panel(%MageButton)
		
	if %PaladianButton.is_hovered():
		update_panel(%PaladianButton)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("spawn"):
		if selected_ally != 0:
			is_button_pressed = button_group.get_pressed_button()
			if is_button_pressed:
				if Stats.stamina >= ALLYS[selected_ally].stamina_cost and Stats.essence >= ALLYS[selected_ally].essence_cost:
					Stats.stamina -= ALLYS[selected_ally].stamina_cost
					Stats.essence -= ALLYS[selected_ally].essence_cost
					update_stats()
					var ally_clone = ally.instantiate()
					ally_clone.info = ALLYS[selected_ally]
					ally_clone.position = mouse_position + Vector2(randf(), randf())
					%Trash.add_child(ally_clone)
		elif selected_power != 0:
			is_button_pressed = button_group.get_pressed_button()
			if is_button_pressed:
				if Stats.spell_use > 0:
					Stats.spell_use -= 1
					update_stats()
					var power_clone = power.instantiate()
					power_clone.info = POWERS[selected_power]
					power_clone.position = mouse_position + Vector2(randf(), randf())
					%Trash.add_child(power_clone)
	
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
	Signals.heal_stump.emit()
	rounds += 1
	if rounds % 2 == 0:
		enemies_to_spawn += 2
		stamina_increase += 0.5
		essence_increase += 0.5
	%Rounds.text = "Round: " + str(rounds)
	Stats.spell_use = 2
	if not Stats.stamina >= Stats.MAX_STAMINA:
		Stats.stamina += stamina_increase
	if not Stats.essence >= Stats.MAX_ESSENCE:
		Stats.essence += essence_increase
	if Stats.essence > Stats.MAX_ESSENCE:
		Stats.essence = Stats.MAX_ESSENCE
	if Stats.stamina > Stats.MAX_STAMINA:
		Stats.stamina = Stats.MAX_STAMINA
	update_stats()
	for i in range(enemies_to_spawn):
		var enemy_clone = enemy.instantiate()
		if rounds <= 3:
			%PathFollow2D.progress_ratio = randf()
			var selected_enemy = randi_range(1, 1)
			enemy_clone.info = ENEMIES[selected_enemy]
			enemy_clone.global_position = %PathFollow2D.global_position
			%TrashTwo.add_child(enemy_clone)
		elif rounds > 3 and rounds <= 10:
			if not enemy_warning >= 1:
				enemy_warning += 1
				%EnemyWarning.visible = true
				%Warning.start()
			%PathFollow2D.progress_ratio = randf()
			var selected_enemy = randi_range(1, 2)
			enemy_clone.info = ENEMIES[selected_enemy]
			enemy_clone.global_position = %PathFollow2D.global_position
			%TrashTwo.add_child(enemy_clone)
		elif rounds > 10:
			if not enemy_warning >= 2:
				enemy_warning += 1
				%Warning.start()
			%EnemyWarning.visible = true
			%Warning.start()
			%PathFollow2D.progress_ratio = randf()
			var selected_enemy = randi_range(1, 3)
			enemy_clone.info = ENEMIES[selected_enemy]
			enemy_clone.global_position = %PathFollow2D.global_position
			%TrashTwo.add_child(enemy_clone)

func update_stats():
	%StaminaLabel.text = str(int(Stats.stamina)) + "/10"
	%EssenceLabel.text = str(int(Stats.essence)) + "/20"
	%SpellUse.text = str(int(Stats.spell_use)) + "/2"

func _on_show_panel_timeout() -> void:
	%UnitPanel.visible = false

func update_panel(button: TextureButton):
	%ShowPanel.start()
	%UnitPanel.visible = true
	%UnitPanel.position.x = button.position.x + 26
	%UnitPanel.position.y = button.position.y
	%UnitName.text = button.get_meta("unit")
	%SValue.text = str(ALLYS[button.get_meta("unit_number")].stamina_cost)
	%EValue.text = str(ALLYS[button.get_meta("unit_number")].essence_cost)

func button_unit_select(button):
	selected_ally = button.get_meta("unit_number")
	selected_power = 0
	
func button_power_select(button):
	selected_power = button.get_meta("power_number")
	selected_ally = 0

func _on_warning_timeout() -> void:
	%EnemyWarning.visible = false
