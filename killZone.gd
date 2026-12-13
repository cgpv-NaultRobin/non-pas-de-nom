extends Area2D


# Called when the node enters the scene tree for the first time.
@export var damage: int = 1


func _on_body_entered(body: Node2D) -> void:

	if body.has_method("take_damage"):
		body.take_damage(damage)
