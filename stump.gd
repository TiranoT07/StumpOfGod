extends StaticBody2D

var max_hp = 200
var health = max_hp
var reset_count = 0
var game_over: bool
var game_paused: bool

func _ready() -> void:
	Signals.heal_stump.connect(func(): 
		if not health >= max_hp:
			health += 25
			update_health()
	)

func _process(_delta: float) -> void:
	if health > max_hp:
		health = max_hp
	
	if Input.is_action_just_pressed("pause") and not game_over and not game_paused:
		Signals.game_paused.emit()
		get_tree().paused = true
		game_paused = true
	elif Input.is_action_just_pressed("pause") and not game_over and game_paused:
		Signals.game_paused.emit()
		get_tree().paused = false
		game_paused = false
	
	if game_over:
		if Input.is_action_just_pressed("reset"):
			Stats.stamina = 0
			Stats.essence = 0
			get_tree().paused = false
			get_tree().reload_current_scene()
	elif not game_over:
		if Input.is_action_just_pressed("reset"):
			reset_count += 1
			if reset_count >= 3:
				Stats.stamina = 0
				Stats.essence = 0
				get_tree().reload_current_scene()

func take_damage(damage):
	health -= damage
	update_health()
	var tween = get_tree().create_tween()
	tween.tween_property($Sprite2D, "self_modulate", Color.SADDLE_BROWN, 0.1)
	tween.tween_property($Sprite2D, "self_modulate", Color.WHITE, 0.1)
	if health <= 0:
		Signals.game_over.emit()
		game_over = true
		get_tree().paused = true

func update_health():
	var current_size = health * 100 / max_hp
	%HealthBar.value = current_size
