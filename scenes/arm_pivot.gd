extends Node2D

@onready var body = $"../AnimatedSprite2D"
@onready var character_body_2d: CharacterBody2D = $".."

func _process(_delta):
	var mouse = get_global_mouse_position()
	var aim = mouse - global_position
	rotation = aim.angle()
	var rotation2 = rotation


	var facing_left = aim.x < 0
	if rotation < -1.6 || rotation > -1.5 :
		if rotation < 1.5 || rotation > 1.6 :
			if rotation != rotation2:
				body.flip_h = facing_left
				
	
			if facing_left:
				position.x = -2
				scale.y = -1
			else:
				position.x = 2
				scale.y = 1
