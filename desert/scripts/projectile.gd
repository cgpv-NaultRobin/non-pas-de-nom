extends Sprite2D

# Used for both bullets and empty casings
var velocity = Vector2.ZERO
var gravity = 0.0
var spin = 0.0
var life = 1.0

func _process(delta):
	velocity.y += gravity * delta
	position += velocity * delta
	rotation += spin * delta
	life -= delta
	if life <= 0:
		queue_free()
