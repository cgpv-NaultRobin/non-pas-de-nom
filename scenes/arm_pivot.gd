extends Node2D

@onready var body = $"../AnimatedSprite2D"
@onready var gun: AnimatedSprite2D = $Gun
var bullet = 6
var sceneBullet ;
func _ready() -> void:
	sceneBullet = preload("res://scenes/bullet.tscn")

func _process(_delta):
	var mouse = get_global_mouse_position()
	var aim = mouse - global_position
	rotation = aim.angle()


	var facing_left = aim.x < 0
	
	if rotation < -1.6 || rotation > -1.5 :
		if rotation < 1.5 || rotation > 1.6 :
			body.flip_h = facing_left
				
	
			if facing_left:
				position.x = -2
				scale.y = -1
			else:
				position.x = 2
				scale.y = 1
				
	if Input.is_action_just_pressed("weapon"):
		if bullet > 0:
			gun.play("Fire")
			bullet -= 1
			var b = sceneBullet.instantiate()
			b.direction = rotation
			b.position = position
			add_sibling(b)
			print(b)
		else:
			gun.play("Reload")
			bullet = 6
		
	if Input.is_action_just_pressed("reload"):
		gun.play("Reload")
		bullet = 6
