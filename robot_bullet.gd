extends Area2D

@export var info: Characters
var speed = 200
var max_travel = 800
var travelled = 0
var damage

func _ready() -> void:
	damage = info.damage
	
func _physics_process(delta: float) -> void:
	position += speed * transform.x * delta
	travelled += speed * delta
	if travelled > max_travel:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
