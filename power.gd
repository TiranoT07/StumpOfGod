extends Area2D
@export var info: Powers
var shield_given: bool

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
		var bodies = get_overlapping_bodies()
		for collision in bodies:
			var meta_list = collision.get_meta_list()
			if meta_list.has("ally"):
				if body.has_method("take_regeneration"):
					body.take_regeneration()
	elif info.power == "FREEZE":
		var bodies = get_overlapping_bodies()
		for collision in bodies:
			var meta_list = collision.get_meta_list()
			if meta_list.has("enemy"):
				if body.has_method("take_freeze"):
					body.take_freeze()
	elif info.power == "SHIELD":
		var meta_list = body.get_meta_list()
		if meta_list.has("ally"):
			if not shield_given:
				if body.has_method("take_shield"):
					shield_given = true
					body.take_shield()
