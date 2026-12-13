extends CharacterBody2D
@export var vie = 6
@export var dommage = 2
const HIT_DISTANCE := 5.0 
const SPEED = 20.0
@onready var player: Node2D = get_tree().get_first_node_in_group("player")
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
const CHASE_RANGE = 350.0
const STOP_DISTANCE = 100.0

const FLEE_TIME := 1.5 

var flee_timer := 0.0
var collision = false
var direction := 0.0
func _physics_process(delta: float) -> void:
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	if player and is_instance_valid(player):
		var distance_x := player.global_position.x - global_position.x
		
		if absf(distance_x) <= HIT_DISTANCE:
			#print("Colliding with player!")
			collision = true
		if !collision:
			if absf(distance_x) <= CHASE_RANGE:
				direction = signf(distance_x)
		else:
			if absf(distance_x) >= STOP_DISTANCE:
				collision = false
	
	if direction == -1 :
		animated_sprite_2d.play("default")
	else: 
		animated_sprite_2d.play_backwards("default")
	
	velocity.x += direction * SPEED
	velocity.x /= 1.1
	animated_sprite_2d.speed_scale = velocity.x / 100 * direction
	move_and_slide()
	
	
func contact()-> float:
		return dommage
func Ouch(degat)-> void:
	vie -= degat
	if(vie <= 0):
		self.queue_free()
