extends CharacterBody2D

@export var info: Characters
var health
var info_recibed: bool
var aggroing: bool
var attacking: bool
var cooldown: bool
var has_target: bool
var is_regenerating: bool
var has_shield: bool
var target
var enemies: Array
var hitbox: Array
var direction
var closest_enemy
var closest_enemy_distance: float = 9999
var proyectile = preload("res://mage_bullet.tscn")
var hit_audio = preload("res://HumanHit.mp3")
var proyectile_audio = preload("res://Bolt.mp3")
var shield_sprite
var shield = preload("res://shieldField.png")
var shield_health = 0
@onready var trash = get_node("/root/Game/Trash")

func _ready() -> void:
	$Sprite2D.texture = info.sprite
	health = info.max_hp
	var aggro_hitbox = CollisionShape2D.new()
	var attack_hitbox = CollisionShape2D.new()
	%Aggro.add_child(aggro_hitbox)
	%AttackRange.add_child(attack_hitbox)
	aggro_hitbox.shape = CircleShape2D.new()
	attack_hitbox.shape = CircleShape2D.new()
	aggro_hitbox.shape.radius = info.aggro
	attack_hitbox.shape.radius = info.attack_range

func _physics_process(_delta: float) -> void:
	if not attacking:
		update_animations()
	if attacking:
		velocity = Vector2(0,0)
	if is_regenerating:
		if %StartRegeneration.is_stopped():
			%StartRegeneration.start()
	move_and_slide()
	
	
func _on_move_timeout() -> void:
	if info and not aggroing and not attacking:
		%Move.wait_time = randf_range(0.3, 0.6)
		direction = Vector2(randi_range(-1, 1), randi_range(-1, 1))
		update_side(direction)
		velocity = direction * info.speed
	if aggroing:
		update_side(direction)
		velocity = direction * info.speed

func update_side(walking_direction):
	if walking_direction.x > 0:
		$Sprite2D.flip_h = true
		%Marker2D.position.x = 6.5
	elif walking_direction.x < 0:
		$Sprite2D.flip_h = false
		%Marker2D.position.x = -6.5
		
func update_animations():
	if velocity == Vector2(0,0) and not attacking:
		%Move.wait_time = 2
		%AnimationPlayer.play("RESET")
	elif velocity != Vector2(0,0):
		%AnimationPlayer.play("walk")
		%AnimationPlayer.speed_scale = info.speed * 0.1

func _on_attack_timeout() -> void:
	enemies = %Aggro.get_overlapping_bodies()
	closest_enemy = null
	closest_enemy_distance = 9999
	for enemy in enemies:
		if enemy:
			if global_position.distance_to(enemy.global_position) < closest_enemy_distance:
				closest_enemy_distance = global_position.distance_to(enemy.global_position)
				closest_enemy = enemy
				direction = global_position.direction_to(closest_enemy.global_position)
				aggroing = true
	if enemies.is_empty():
		aggroing = false

func _on_attacking_timeout() -> void:
	if info.damage_type == "MELEE":
		hitbox = %AttackRange.get_overlapping_bodies()
		for body in hitbox:
			target = closest_enemy
			if target.has_method("take_damage") and not cooldown:
				cooldown = true
				if $Sprite2D.flip_h == true:
					%AnimationPlayer.play_backwards("attack")
				else:
					%AnimationPlayer.play("attack")
				%AnimationPlayer.speed_scale = 1
				%Cooldown.start()
				target.take_damage(info.damage)
				attacking = true
		if hitbox.is_empty() and not cooldown:
			target = null
			attacking = false
	elif info.damage_type == "PROYECTILE":
		hitbox = %AttackRange.get_overlapping_bodies()
		for body in hitbox:
			target = closest_enemy
			if target.has_method("take_damage") and not cooldown:
					cooldown = true
					%AnimationPlayer.play("attack")
					Signals.hit.emit(proyectile_audio)
					var proyectile_clone = proyectile.instantiate()
					proyectile_clone.global_position = %Marker2D.global_position
					proyectile_clone.look_at(target.global_position)
					trash.add_child(proyectile_clone)
					%Cooldown.start()
					attacking = true
		if hitbox.is_empty() and not cooldown:
			target = null
			attacking = false

func _on_cooldown_timeout() -> void:
	cooldown = false

func take_damage(damage):
	if not has_shield:
		health -= damage
		var tween = get_tree().create_tween()
		tween.tween_property($Sprite2D, "modulate", Color.RED, 0.1)
		tween.tween_property($Sprite2D, "modulate", Color.WHITE, 0.1)
		Signals.hit.emit(hit_audio)
		update_health_bar()
		if health <= 0:
			queue_free()

func take_regeneration():
	%Regeneration.start()
	if not is_regenerating and health < info.max_hp:
		is_regenerating = true
		
func _on_regeneration_timeout() -> void:
	is_regenerating = false

func _on_start_regeneration_timeout() -> void:
	if not %Regeneration.is_stopped():
		if %Regeneration.time_left >= 1:
			if int(%Regeneration.time_left) % int(%Regeneration.time_left) == 0:
				if health < info.max_hp:
					var tween = get_tree().create_tween()
					tween.tween_property($Sprite2D, "modulate", Color.WEB_GREEN, 0.1)
					tween.tween_property($Sprite2D, "modulate", Color.WHITE, 0.1)
					health += 2
					update_health_bar()
				if health > info.max_hp:
					health = info.max_hp

func update_health_bar():
	var current_size = health * 100 / info.max_hp
	%HealthBar.value = current_size

func take_shield():
	if not has_shield:
		%Shield.start()
		has_shield = true
		shield_sprite = Sprite2D.new()
		add_child(shield_sprite)
		shield_sprite.texture = shield
		shield_sprite.self_modulate.a = 0.3

func _on_shield_timeout() -> void:
	shield_sprite.queue_free()
	has_shield = false
