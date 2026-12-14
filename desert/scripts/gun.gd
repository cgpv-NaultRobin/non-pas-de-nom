extends AnimatedSprite2D

const PROJECTILE = preload("res://desert/scripts/projectile.gd")

var max_shots = 6
var shots_fired = 0

@onready var muzzle = $Muzzle
@onready var eject = $Eject
@onready var player = get_parent().get_parent()

func _ready():
	animation_finished.connect(func(): play("idle"))
	play("idle")

func _process(_delta):
	if player.busy or animation != "idle":
		return
	if Input.is_action_just_pressed("d_shoot") and shots_fired < max_shots:
		shoot()
	elif Input.is_action_just_pressed("d_reload") and shots_fired > 0:
		reload()

func shoot():
	shots_fired += 1
	play("fire")
	var direction = Vector2.RIGHT.rotated(muzzle.global_rotation)
	spawn("res://desert/art/gun/bullet.png", muzzle.global_position, direction * 350.0, 0.0, 0.0, 2.0)

func reload():
	play("reload")
	await get_tree().create_timer(0.25).timeout
	for i in range(shots_fired):
		var velocity = Vector2(randf_range(-50, -15), randf_range(-110, -70))
		spawn("res://desert/art/gun/casing.png", eject.global_position, velocity, 450.0, 10.0, 0.6)
	shots_fired = 0

func spawn(image, from, velocity, gravity, spin, life):
	var thing = PROJECTILE.new()
	thing.texture = load(image)
	thing.velocity = velocity
	thing.gravity = gravity
	thing.spin = spin
	thing.life = life
	get_tree().current_scene.add_child(thing)
	thing.global_position = from
	thing.rotation = velocity.angle()
