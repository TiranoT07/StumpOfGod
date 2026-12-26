extends CharacterBody2D

@export var info: Characters
var health
var info_recibed: bool
var aggroing: bool
var attacking: bool
var cooldown: bool
var has_target: bool
var is_freezed: bool
var target
var enemies: Array
var hitbox: Array
var direction
var closest_enemy
var closest_enemy_distance: float = 9999
var proyectile = preload("res://robot_bullet.tscn")
var proyectile_audio = preload("res://Laser.mp3")
var stump_on_view: bool
var hit_audio = preload("res://MetalHit.mp3")
@onready var stump = get_tree().root.get_node("Game/Stump")
@onready var trash = get_node("/root/Game/Trash")

func _ready() -> void:
	health = info.max_hp
	$Sprite2D.texture = info.sprite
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
	if is_freezed:
		velocity = Vector2(0,0)
	move_and_slide()

func update_side(walking_direction):
	if walking_direction.x > 0:
		$Sprite2D.flip_h = true
		%Marker2D.position.x = 2.5
	elif walking_direction.x < 0:
		$Sprite2D.flip_h = false
		%Marker2D.position.x = -2.5
		
func update_animations():
	if velocity == Vector2(0,0):
		%Move.wait_time = 2
		%AnimationPlayer.play("RESET")
		$Sprite2D.rotation_degrees = 0
	elif velocity != Vector2(0,0):
		%AnimationPlayer.play("walk")
		%AnimationPlayer.speed_scale = info.speed * 0.1
		

func _on_attack_timeout() -> void:
	enemies = %Aggro.get_overlapping_bodies()
	closest_enemy = null
	closest_enemy_distance = 9999
	for enemy in enemies:
		if enemy:
			if global_position.distance_to(enemy.global_position) < closest_enemy_distance and not stump_on_view:
				closest_enemy_distance = global_position.distance_to(enemy.global_position)
				closest_enemy = enemy
				direction = global_position.direction_to(closest_enemy.global_position)
				aggroing = true
	if enemies.is_empty():
		aggroing = false

func _on_move_timeout() -> void:
	if info and not aggroing and not attacking:
		direction = global_position.direction_to(stump.global_position)
		update_side(direction)
		velocity = direction * info.speed
	if aggroing:
		update_side(direction)
		velocity = direction * info.speed

func take_damage(damage):
	health -= damage
	var tween = get_tree().create_tween()
	Signals.hit.emit(hit_audio)
	tween.tween_property($Sprite2D, "modulate", Color.RED, 0.1)
	tween.tween_property($Sprite2D, "modulate", Color.WHITE, 0.1)
	update_health()
	if health <= 0:
		queue_free()

func _on_attacking_timeout() -> void:
	if not is_freezed:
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
			if hitbox.is_empty() and not cooldown and not stump_on_view:
				target = null
				attacking = false
		elif info.damage_type == "PROYECTILE":
			hitbox = %AttackRange.get_overlapping_bodies()
			for body in hitbox:
				target = closest_enemy
				if target.has_method("take_damage") and not cooldown:
						cooldown = true
						if $Sprite2D.flip_h == true:
							%AnimationPlayer.play_backwards("attack")
						else:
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

func update_health():
	var current_size = health * 100 / info.max_hp
	%HealthBar.value = current_size

func take_freeze():
	if not is_freezed:
		is_freezed = true
		var tween = get_tree().create_tween()
		tween.tween_property($Sprite2D, "modulate", Color.CYAN, 1)
		%Freeze.start()
		
func _on_freeze_timeout() -> void:
	var tween = get_tree().create_tween()
	tween.tween_property($Sprite2D, "modulate", Color.WHITE, 0.1)
	is_freezed = false
