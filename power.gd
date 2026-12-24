extends Area2D
@export var info: Powers

func _ready() -> void:
	$Sprite2D.texture = info.sprite
	$Timer.wait_time = info.time_life
	$Timer.start()
	var collision_range = CollisionShape2D.new()
	collision_range.shape = CircleShape2D.new()
	collision_range.shape.radius = info.power_range
	add_child(collision_range)
	
func _process(_delta: float) -> void:
	rotation_degrees += 1

func _on_timer_timeout() -> void:
	queue_free()

func _on_body_entered(body: Node2D) -> void:
	if info.power == "REGENERATION":
		if body.get_meta("ally") == 0:
			if body.has_method("take_regeneration"):
				body.take_regeneration()
