extends Area2D

@export var info: Characters
var speed = 100
var damage

func _ready() -> void:
	damage = info.damage
	
func _physics_process(delta: float) -> void:
	position += speed * transform.x * delta

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
