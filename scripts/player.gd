extends CharacterBody2D

@export var vie = 3
@export var dommage = 1


const SPEED = 130
const JUMP_VELOCITY = -300.0
var beerFull = preload("res://assets/images/helath_bar_but_berr.webp")
var beerEmpty = preload("res://assets/images/helath_bar_but_berr_but_broken.webp")

@onready var h_box_container: HBoxContainer = $"../CanvasLayer/vies/HBoxContainer"
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("move_left", "move_right")
	
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		

	#if direction > 0:
	#	animated_sprite_2d.flip_h = false
	#	
	#if direction < 0:
	#	animated_sprite_2d.flip_h = true
	
	if is_on_floor():
		if direction == 0:
			animated_sprite_2d.play("Idle")
		else:
			animated_sprite_2d.play("Walk")
	else:
		animated_sprite_2d.play("Jump")
	
	move_and_slide()
func takeDammage(degat)-> void:
	vie -= degat
	var hearts = h_box_container.get_children()
	for i in range(hearts.size()):
		if i < vie:
			hearts[i].texture = beerFull
		else:
			hearts[i].texture = beerEmpty
	if vie <= 0:
		get_tree().reload_current_scene()


func _on_area_2d_body_entered(body: Node2D) -> void:

	if body.is_in_group("enemy"):
		takeDammage(body.contact())
