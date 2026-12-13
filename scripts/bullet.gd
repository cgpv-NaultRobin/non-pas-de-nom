extends Area2D

var degat = 1
var direction = 0;
var velocity = Vector2(200,0)
@onready var player: Node2D = get_tree().get_first_node_in_group("player")
func _process(delta: float) -> void:
	position += velocity.rotated(direction) * delta
	if abs(player.position.x - position.x) >= 1500 or abs(player.position.y - position.y) >= 1500:
		print("me go bye bye")
		self.queue_free()
	#print(position)
	



func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy"):
		body.Ouch(degat)
	self.queue_free()
