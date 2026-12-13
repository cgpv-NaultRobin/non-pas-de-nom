extends Area2D


var direction = 0;
var velocity = Vector2(200,0)

func _process(delta: float) -> void:
	position += velocity.rotated(direction) * delta
	#print(position)
	



func _on_body_entered(body: Node2D) -> void:
	body.queue_free()
	self.queue_free()
