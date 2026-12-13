extends Area2D

var direction = 0;
var velocity = Vector2(0,0)

func _process(delta: float) -> void:
	velocity = Vector2(100,100)
	position += velocity * delta
	print('fire!')
