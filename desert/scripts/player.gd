extends CharacterBody2D

const SPEED = 70.0
const JUMP_VELOCITY = -190.0
const GRAVITY = 600.0

var busy = false    # true while fishing

@onready var body = $Body
@onready var pivot = $ArmPivot
@onready var gun = $ArmPivot/Gun

func _ready():
	body.play("idle")

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	elif not busy and Input.is_action_just_pressed("d_jump"):
		velocity.y = JUMP_VELOCITY

	var direction = 0.0 if busy else Input.get_axis("d_left", "d_right")
	velocity.x = direction * SPEED
	move_and_slide()
	position.x = clamp(position.x, 8.0, 218.0)    # stay off the water

	var anim = "idle"
	if not is_on_floor():
		anim = "jump"
	elif direction != 0:
		anim = "walk"
	if body.animation != anim or anim != "jump":
		body.play(anim)

func _process(_delta):
	gun.visible = not busy
	if busy:
		# Face the water and reach for the rod
		body.flip_h = false
		pivot.position.x = 2
		pivot.scale.y = 1
		pivot.rotation = 0.9
		return

	var mouse = get_global_mouse_position()
	var facing_left = mouse.x < global_position.x
	body.flip_h = facing_left
	pivot.position.x = -2 if facing_left else 2
	pivot.scale.y = -1 if facing_left else 1
	pivot.rotation = (mouse - pivot.global_position).angle()
