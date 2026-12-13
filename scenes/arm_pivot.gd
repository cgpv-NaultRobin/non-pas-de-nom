extends Node2D

@onready var body = $"../AnimatedSprite2D"
@onready var gun: AnimatedSprite2D = $Gun
@onready var texture_rect: TextureRect = $"../../CanvasLayer/TextureRect"

const bulle = preload("res://assets/images/empty_barrel.webp")
const bullet1 = preload("res://assets/images/1bullets.webp")
const bullet2 = preload("res://assets/images/2bullets.webp")
const bullet3 = preload("res://assets/images/3bullets.webp")
const bullet4 = preload("res://assets/images/4bullets.webp")
const bullet5 = preload("res://assets/images/5bullets.png")
const bullet6 = preload("res://assets/images/6bullets.webp")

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
			
		
	if Input.is_action_just_pressed("reload"):
		gun.play("Reload")
	
	if bullet == 0:
		texture_rect.texture = bulle
	if bullet == 1:
		texture_rect.texture = bullet1
	if bullet == 2:
		texture_rect.texture = bullet2
	if bullet == 3:
		texture_rect.texture = bullet3
	if bullet == 4:
		texture_rect.texture = bullet4
	if bullet == 5:
		texture_rect.texture = bullet5
	if bullet == 6:
		texture_rect.texture = bullet6


func _on_gun_animation_finished() -> void:
	if gun.animation == "Reload":
		bullet = 6
